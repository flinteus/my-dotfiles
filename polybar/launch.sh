#!/usr/bin/env bash
set -euo pipefail
# One panel on the primary/first connected output, just like original bspwmrc.
pkill -u "$UID" -x polybar 2>/dev/null || true
for i in {1..20}; do
  pgrep -u "$UID" -x polybar >/dev/null || break
  sleep .1
done
export MONITOR
MONITOR=$(xrandr --query | awk '$2=="connected" {if (!first) first=$1; if ($3=="primary") primary=$1} END {print (primary?primary:first)}')
export BATTERY="" ADAPTER="" BACKLIGHT="" THERMAL_ZONE=0 BAR_RIGHT=""
for path in /sys/class/power_supply/*; do
  [[ -r "$path/type" ]] || continue
  case "$(cat "$path/type")" in
    Battery) [[ -n "$BATTERY" ]] || BATTERY=${path##*/} ;;
    Mains|USB|USB_C|USB_PD) [[ -n "$ADAPTER" ]] || ADAPTER=${path##*/} ;;
  esac
done
[[ -z "$BATTERY" || -z "$ADAPTER" ]] || BAR_RIGHT+="battery "
for path in /sys/class/backlight/*; do
  [[ -d "$path" ]] || continue
  BACKLIGHT=${path##*/}; BAR_RIGHT+="backlight "; break
done
for path in /sys/class/thermal/thermal_zone*; do
  [[ -r "$path/type" ]] || continue
  if [[ $(cat "$path/type") == x86_pkg_temp ]]; then THERMAL_ZONE=${path##*thermal_zone}; break; fi
done
BAR_RIGHT+="pulseaudio xkeyboard round-left time round-right space bluetooth wlan powermenu tray"
log_dir="${XDG_STATE_HOME:-$HOME/.local/state}/my-dotfiles"
mkdir -p "$log_dir"
exec polybar --reload top >>"$log_dir/polybar.log" 2>&1
