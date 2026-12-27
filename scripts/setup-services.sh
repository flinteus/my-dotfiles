#!/usr/bin/env bash
set -Eeuo pipefail
[[ $EUID == 0 ]] || { echo 'Run with sudo.' >&2; exit 1; }
user=${1:?Usage: setup-services.sh USER [--switch-network]}
shift
switch=0
if [[ ${1:-} == --switch-network ]]; then switch=1; shift; fi
(( $# == 0 )) || exit 2
id "$user" >/dev/null
[[ $(id -u "$user") != 0 ]] || exit 1
[[ -d /etc/sv && -d /var/service ]] || { echo 'Run from a booted Void system.' >&2; exit 1; }
enable() {
  local name=$1
  [[ -d /etc/sv/$name ]] || { echo "Missing service: $name" >&2; return 1; }
  if [[ -L /var/service/$name ]]; then
    [[ $(readlink -f "/var/service/$name") == "/etc/sv/$name" ]] || { echo "Unexpected service link: $name" >&2; return 1; }
  elif [[ -e /var/service/$name ]]; then
    echo "Unexpected service entry: $name" >&2; return 1
  else
    ln -s "/etc/sv/$name" "/var/service/$name"
  fi
  for attempt in {1..30}; do
    [[ ! -p /var/service/$name/supervise/ok ]] || break
    sleep 1
  done
  sv -w 15 up "$name"
}
for group in network bluetooth video; do
  if getent group "$group" >/dev/null; then usermod -aG "$group" "$user"; fi
done
enable dbus
enable elogind
enable bluetoothd
conflicts=()
for path in /var/service/dhcpcd /var/service/dhcpcd-* /var/service/wpa_supplicant /var/service/wpa_supplicant-* /var/service/iwd /var/service/wicd /var/service/connmand; do
  [[ -e "$path" || -L "$path" ]] && conflicts+=("$path")
done
if (( ${#conflicts[@]} && ! switch )); then
  printf 'NetworkManager NOT enabled: existing services: %s\n' "${conflicts[*]}"
  echo 'At a local TTY rerun this script with --switch-network; network may disconnect.'
  exit 0
fi
for path in "${conflicts[@]}"; do
  [[ -L "$path" ]] || { echo "Not a symlink, inspect manually: $path"; exit 1; }
done
for path in "${conflicts[@]}"; do
  sv down "${path##*/}"
  rm -- "$path"
done
enable NetworkManager
echo 'Use nmtui to connect. Re-login or reboot for group membership.'
