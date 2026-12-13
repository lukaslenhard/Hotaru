#!/usr/bin/env bash
# Ember wallpaper helper (awww).
#   wallpaper.sh restore      re-apply the last wallpaper (used at login)
#   wallpaper.sh random       random image from $WALLDIR (never the current one)
#   wallpaper.sh next|prev    step through $WALLDIR in name order
#   wallpaper.sh pick         choose one in hotaru-wallpaper (rofi if that's missing)
#   wallpaper.sh thumbs       (re)build the thumbnail cache
#   wallpaper.sh <file>       set a specific image
set -uo pipefail
# English desktop: ~/Pictures/Wallpapers; German laptop: ~/Bilder/Wallpaper
if [[ -z ${WALLDIR:-} ]]; then
    for d in "$HOME/Pictures/Wallpapers" "$(xdg-user-dir PICTURES 2>/dev/null)/Wallpaper" "$(xdg-user-dir PICTURES 2>/dev/null)/Wallpapers"; do
        [[ -d $d ]] && { WALLDIR=$d; break; }
    done
    WALLDIR=${WALLDIR:-$HOME/Pictures/Wallpapers}
fi
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/ember"
STATE="$CACHE/wallpaper"
THUMBS="$CACHE/wallpaper-thumbs"
mkdir -p "$CACHE" "$THUMBS"

list() { find -L "$WALLDIR" -path '*/.*' -prune -o -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' -o -iname '*.gif' \) -print | sort; }
current() { [[ -s $STATE ]] && cat "$STATE"; }

default() {
    local d="$HOME/Pictures/Wallpapers/wallhaven-yq2z7x_3840x2160.png"
    # fresh installs: the bundled Hotaru set (firefly-meadow first), else the first image found
    [[ -f $d ]] || d="$WALLDIR/Hotaru/firefly-meadow.jpg"
    [[ -f $d ]] || d="$(list | head -1)"
    printf '%s\n' "$d"
}

# one keypress at a time: spamming Super+W (or opening the picker twice) is ignored, not queued
exec 9>"$CACHE/wallpaper.lock"
flock -n 9 || exit 0

# wait for the daemon on login
for _ in {1..50}; do awww query &>/dev/null && break; sleep 0.1; done

apply() {
    [[ -f $1 ]] || { notify-send -a wallpaper "Wallpaper not found" "$1" 2>/dev/null; return 1; }
    awww img "$1" \
        --transition-type grow --transition-pos center \
        --transition-duration 1.2 --transition-fps 144 \
        --transition-bezier .16,1,.3,1 || return 1
    printf '%s\n' "$1" > "$STATE"
    # Hotaru: recolour the desktop from the new wallpaper (no-op if that's off in settings)
    [[ ${2:-} == restore ]] || "$HOME/.local/bin/hotaru-theme" apply --wallpaper >/dev/null 2>&1 9>&- &
}

# thumbnail path for an image; keyed by its path, rebuilt when the image is newer
thumb_of() { printf '%s/%s.jpg\n' "$THUMBS" "$(printf '%s' "$1" | md5sum | cut -d' ' -f1)"; }
make_thumbs() {
    local f t
    while IFS= read -r f; do
        t=$(thumb_of "$f")
        [[ -s $t && $t -nt $f ]] || printf '%s\0%s\0' "$f" "$t"
    done | xargs -0 -r -n2 -P"$(nproc)" sh -c 'vipsthumbnail "$1" --size 480x -o "$2[Q=85,strip]" 2>/dev/null \
        || magick "$1[0]" -thumbnail 480x "$2" 2>/dev/null' _
}

case "${1:-restore}" in
    restore)
        # first login (no saved wallpaper yet), or the saved one was deleted: use the default
        # (and build the palette from it)
        cur=$(current)
        if [[ -n $cur && -f $cur ]]; then apply "$cur" restore; else apply "$(default)"; fi
        # warm the picker's thumbnail cache in the background
        list | make_thumbs 9>&- & ;;
    random)
        cur=$(current)
        apply "$(list | grep -vxF -- "${cur:-//none//}" | shuf -n1)" ;;
    next|prev)
        mapfile -t files < <(list)
        (( ${#files[@]} )) || exit 1
        cur=$(current); i=-1
        for j in "${!files[@]}"; do [[ ${files[j]} == "$cur" ]] && { i=$j; break; }; done
        if [[ $1 == next ]]; then i=$(( (i + 1) % ${#files[@]} ))
        else i=$(( (i - 1 + ${#files[@]}) % ${#files[@]} )); fi
        apply "${files[i]}" ;;
    thumbs)
        list | make_thumbs ;;
    pick)
        mapfile -t files < <(list)
        (( ${#files[@]} )) || { notify-send -a wallpaper "No wallpapers" "$WALLDIR is empty" 2>/dev/null; exit 1; }
        printf '%s\n' "${files[@]}" | make_thumbs
        cur=$(current); sel=0
        # the animated picker (hotaru-wallpaper) applies via this script, so let go of the lock first
        if command -v hotaru-wallpaper >/dev/null || [[ -x $HOME/.local/bin/hotaru-wallpaper ]]; then
            flock -u 9; exec 9>&-
            exec "$(command -v hotaru-wallpaper || echo "$HOME/.local/bin/hotaru-wallpaper")" \
                --current "${cur:-}" -- "${files[@]}"
        fi
        for j in "${!files[@]}"; do [[ ${files[j]} == "$cur" ]] && { sel=$j; break; }; done
        # names stay searchable (typing filters), but only the thumbnails are drawn
        choice=$(for f in "${files[@]}"; do printf '%s\0icon\x1f%s\n' "$(basename "$f")" "$(thumb_of "$f")"; done \
            | rofi -dmenu -i -p "wallpaper" -show-icons -format i -selected-row "$sel" \
                -theme-str 'window { width: 1500px; }
                            listview { columns: 4; lines: 3; spacing: 10px; flow: horizontal; }
                            element { orientation: vertical; padding: 6px; children: [ element-icon ]; }
                            element-text { enabled: false; }
                            element-icon { size: 340px; margin: -80px 0px; }')
        # only apply on a real selection (Esc / closing rofi must not change anything)
        [[ $? -eq 0 && $choice =~ ^[0-9]+$ ]] || exit 0
        apply "${files[$choice]}" ;;
    -h|--help|help)
        sed -n '2,8s/^# \{0,1\}//p' "$0" ;;
    *) apply "$1" ;;
esac
