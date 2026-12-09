#!/usr/bin/env bash
# Clipboard history picker (SUPER+V): text and images, newest first.
#   Enter        copy the entry again (and paste it with Ctrl+V)
#   Alt+Delete   delete the selected entry
#   Alt+Shift+Delete   wipe the whole history
# Copied images get a thumbnail, cached in ~/.cache/hotaru/clip/.
set -o pipefail
THUMBS="${XDG_CACHE_HOME:-$HOME/.cache}/hotaru/clip"
mkdir -p "$THUMBS"

# toggle: a second press closes it
if pgrep -x rofi >/dev/null; then pkill -x rofi; exit 0; fi

mapfile -t lines < <(cliphist list)
if (( ${#lines[@]} == 0 )); then
    notify-send -a Clipboard -i edit-paste "Clipboard history is empty"
    exit 0
fi

entries() {
    for line in "${lines[@]}"; do
        id=${line%%$'\t'*}
        text=${line#*$'\t'}
        if [[ $text =~ ^\[\[\ binary\ data\ .*(png|jpeg|jpg|webp|bmp).*\]\]$ ]]; then
            thumb="$THUMBS/$id.png"
            [[ -s $thumb ]] || printf '%s\t' "$id" | cliphist decode > "$thumb" 2>/dev/null
            size=$(grep -oE '[0-9]+x[0-9]+' <<<"$text" | head -1)
            printf '%s\t󰋩  Image %s\0icon\x1f%s\n' "$id" "$size" "$thumb"
        else
            # one line, collapsed whitespace, so long snippets stay readable
            printf '%s\t%s\n' "$id" "$(tr -s '[:space:]' ' ' <<<"$text" | cut -c1-160)"
        fi
    done
}

sel=$(entries | rofi -dmenu -i -p "󰅇 " -display-columns 2 -show-icons \
      -theme-str 'element-icon { size: 3em; } listview { lines: 9; }' \
      -kb-custom-1 "Alt+Delete" -kb-custom-2 "Alt+Shift+Delete" \
      -mesg "Enter: copy   ·   Alt+Del: delete entry   ·   Alt+Shift+Del: clear all")
code=$?
id=${sel%%$'\t'*}
case $code in
    0)  [[ -n $sel ]] && printf '%s\t\n' "$id" | cliphist decode | wl-copy ;;
    10) [[ -n $sel ]] && printf '%s\t\n' "$id" | cliphist delete && rm -f "$THUMBS/$id.png"
        exec "$0" ;;                                   # reopen with the entry gone
    11) cliphist wipe && rm -f "$THUMBS"/*.png \
        && notify-send -a Clipboard -i edit-clear "Clipboard history cleared" ;;
esac
# drop thumbnails of entries that are no longer in the history
find "$THUMBS" -name '*.png' -mtime +7 -delete 2>/dev/null
exit 0
