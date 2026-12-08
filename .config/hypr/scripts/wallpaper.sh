#!/usr/bin/env bash
# Ember wallpaper helper (awww).
#   wallpaper.sh restore      re-apply the last wallpaper (used at login)
#   wallpaper.sh random       random image from $WALLDIR
#   wallpaper.sh pick         choose one with rofi (thumbnails)
#   wallpaper.sh <file>       set a specific image
set -euo pipefail
WALLDIR="${WALLDIR:-$HOME/Pictures/Wallpapers}"
STATE="${XDG_CACHE_HOME:-$HOME/.cache}/ember/wallpaper"
DEFAULT="$HOME/Pictures/Wallpapers/wallhaven-yq2z7x_3840x2160.png"
mkdir -p "$(dirname "$STATE")"

# wait for the daemon on login
for _ in {1..50}; do awww query &>/dev/null && break; sleep 0.1; done

apply() {
    awww img "$1" \
        --transition-type grow --transition-pos center \
        --transition-duration 1.2 --transition-fps 144 \
        --transition-bezier .16,1,.3,1
    printf '%s\n' "$1" > "$STATE"
    # Hotaru: recolour the desktop from the new wallpaper (no-op if that's off in settings)
    [[ ${2:-} == restore ]] || "$HOME/.local/bin/hotaru-theme" apply --wallpaper >/dev/null 2>&1 &
}

list() { find -L "$WALLDIR" -path '*/.*' -prune -o -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' -o -iname '*.gif' \) -print; }

case "${1:-restore}" in
    restore) apply "$(cat "$STATE" 2>/dev/null || echo "$DEFAULT")" restore ;;
    random)  apply "$(list | shuf -n1)" ;;
    pick)
        choice=$(list | sort | while read -r f; do printf '%s\0icon\x1f%s\n' "$(basename "$f")" "$f"; done \
            | rofi -dmenu -i -p "wallpaper" -show-icons -theme-str 'element-icon { size: 6em; } listview { columns: 3; lines: 3; }' -format i) || exit 0
        apply "$(list | sort | sed -n "$((choice + 1))p")" ;;
    *) apply "$1" ;;
esac
