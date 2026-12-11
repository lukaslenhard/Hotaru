#!/usr/bin/env bash
# Ember wallpaper helper (awww).
#   wallpaper.sh restore      re-apply the last wallpaper (used at login)
#   wallpaper.sh random       random image from $WALLDIR
#   wallpaper.sh pick         choose one with rofi (thumbnails)
#   wallpaper.sh <file>       set a specific image
set -euo pipefail
# English desktop: ~/Pictures/Wallpapers; German laptop: ~/Bilder/Wallpaper
if [[ -z ${WALLDIR:-} ]]; then
    for d in "$HOME/Pictures/Wallpapers" "$(xdg-user-dir PICTURES 2>/dev/null)/Wallpaper" "$(xdg-user-dir PICTURES 2>/dev/null)/Wallpapers"; do
        [[ -d $d ]] && { WALLDIR=$d; break; }
    done
    WALLDIR=${WALLDIR:-$HOME/Pictures/Wallpapers}
fi
STATE="${XDG_CACHE_HOME:-$HOME/.cache}/ember/wallpaper"
DEFAULT="$HOME/Pictures/Wallpapers/wallhaven-yq2z7x_3840x2160.png"
# fresh installs: the bundled Hotaru set (firefly-meadow first), else the first image found
[[ -f $DEFAULT ]] || DEFAULT="$WALLDIR/Hotaru/firefly-meadow.jpg"
[[ -f $DEFAULT ]] || DEFAULT="$(find -L "$WALLDIR" -maxdepth 2 -type f \( -iname "*.png" -o -iname "*.jpg" \) | sort | head -1)"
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
    restore)
        # first login (no saved wallpaper yet): set the default and build the palette from it
        if [[ -s $STATE ]]; then apply "$(cat "$STATE")" restore; else apply "$DEFAULT"; fi ;;
    random)  apply "$(list | shuf -n1)" ;;
    pick)
        mapfile -t files < <(list | sort)
        choice=$(for f in "${files[@]}"; do printf '%s\0icon\x1f%s\n' "$(basename "$f")" "$f"; done \
            | rofi -dmenu -i -p "wallpaper" -show-icons -format i \
                -theme-str 'window { width: 1500px; }
                            listview { columns: 4; lines: 3; spacing: 10px; flow: horizontal; }
                            element { orientation: vertical; padding: 6px; children: [ element-icon ]; }
                            element-text { enabled: false; }
                            element-icon { size: 340px; margin: -80px 0px; }')
        status=$?
        # only apply on a real selection (Esc / closing rofi must not change anything)
        [[ $status -eq 0 && $choice =~ ^[0-9]+$ ]] || exit 0
        apply "${files[$choice]}" ;;
    *) apply "$1" ;;
esac
