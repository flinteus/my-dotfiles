#!/usr/bin/env bash
set -Eeuo pipefail
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
dry=0; configs=0; extras=0; switch_network=0
for arg in "$@"; do
  case "$arg" in
    --dry-run) dry=1 ;;
    --configs-only) configs=1 ;;
    --extras) extras=1 ;;
    --switch-network) switch_network=1 ;;
    -h|--help) printf '%s\n' 'Usage: bash install.sh [--dry-run] [--configs-only] [--extras] [--switch-network]'; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; exit 2 ;;
  esac
done
if (( EUID == 0 )); then echo 'Run as your regular user, not root.' >&2; exit 1; fi
if (( configs && switch_network )); then echo '--switch-network requires normal installation.' >&2; exit 2; fi
if [[ ${XDG_CONFIG_HOME:-$HOME/.config} != "$HOME/.config" ]]; then
  echo 'This setup expects XDG_CONFIG_HOME=$HOME/.config.' >&2; exit 1
fi
readarray -t packages < <(awk '!/^#/ && NF {print $1}' "$repo/packages/void.txt")
if (( dry )); then
  printf 'Core packages: %s\n' "${packages[*]}"
  printf 'Install configs to %s/.config, scripts to %s/.local/bin, wallpapers to %s/Pictures/wallpapers.\n' "$HOME" "$HOME" "$HOME"
  echo 'Existing configs are moved to a private, timestamped backup. No changes in dry-run.'
  (( configs )) || echo 'Enable runit services (network switch only with --switch-network or no conflicting services).'
  (( extras == 0 )) || echo 'Install Oh My Zsh plugins from upstream Git repositories.'
  exit 0
fi
if (( ! configs )); then
  command -v xbps-install >/dev/null || { echo 'Void Linux required (or use --configs-only).'; exit 1; }
  [[ $(xbps-uhelper arch) == x86_64 ]] || { echo 'Expected Void x86_64 glibc.'; exit 1; }
  command -v sudo >/dev/null || { echo 'Install/configure sudo as root first.'; exit 1; }
  sudo xbps-install -S
  # Ensure unresolved package names are caught before modifying user files.
  sudo xbps-install -n "${packages[@]}"
  sudo xbps-install "${packages[@]}"
fi
# Avoid accidentally replacing a source directory if running from ~/.config.
case "$repo/" in "$HOME/.config/"*|"$HOME/.local/bin/"*|"$HOME/Pictures/wallpapers/"*)
  echo 'Clone this repository somewhere else (e.g. ~/my-dotfiles).' >&2; exit 1 ;;
esac
umask 077
backup=$(mktemp -d "$HOME/.dotfiles-backup.XXXXXXXX")
echo "Backup: $backup"
trap 'echo "Installation failed; inspect backup: $backup" >&2' ERR
deploy() {
  local src=$1 rel=$2 mode=${3:-}
  local dst="$HOME/$rel"
  mkdir -p "$(dirname "$dst")"
  if [[ -e "$dst" || -L "$dst" ]]; then
    mkdir -p "$backup/$(dirname "$rel")"
    mv -- "$dst" "$backup/$rel"
  fi
  if [[ -n "$mode" ]]; then
    install -m "$mode" "$src" "$dst"
  else
    cp -a -- "$src" "$dst"
  fi
}
for dir in bspwm sxhkd polybar picom rofi alacritty nvim; do
  deploy "$repo/$dir" ".config/$dir"
done
for name in change-wall random-wallpaper update-alacritty-pywal wifimenu powermenu bspwm-session screenshot; do
  deploy "$repo/bin/$name" ".local/bin/$name" 755
done
deploy "$repo/.zshrc" .zshrc 644
deploy "$repo/.xinitrc" .xinitrc 755
deploy "$repo/wallpapers" Pictures/wallpapers
chmod +x "$HOME/.config/bspwm/bspwmrc" "$HOME/.config/polybar/launch.sh"
# Use packaged examples, preserve prior overrides in the backup.
for source in /usr/share/examples/wireplumber/10-wireplumber.conf /usr/share/examples/pipewire/20-pipewire-pulse.conf; do
  if [[ -f "$source" ]]; then
    deploy "$source" ".config/pipewire/pipewire.conf.d/${source##*/}" 644
  elif (( ! configs )); then
    echo "Missing PipeWire example: $source; consult handbook." >&2; exit 1
  fi
done
if (( extras )); then bash "$repo/scripts/setup-zsh.sh"; fi
# Use original icon theme if restored; otherwise use bundled Papirus.
if [[ ! -d "$HOME/.icons/candy-icons" && ! -d "$HOME/.local/share/icons/candy-icons" && ! -d /usr/share/icons/candy-icons ]]; then
  sed -i 's/"candy-icons"/"Papirus"/g' "$HOME/.config/rofi/config.rasi" "$HOME/.config/rofi/launcher/style.rasi"
fi
command -v fc-cache >/dev/null && fc-cache -f || true
if (( ! configs )); then
  args=()
  (( ! switch_network )) || args+=(--switch-network)
  sudo bash "$repo/scripts/setup-services.sh" "$(id -un)" "${args[@]}"
fi
printf '\nDone. Backup: %s\n' "$backup"
echo 'Log out/reboot for groups and services, then run startx from TTY. Enable zsh with chsh -s "$(command -v zsh)" if desired.'
