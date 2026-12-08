#!/usr/bin/env bash
# Clipboard history picker: Enter copies, Alt+Delete wipes history.
sel=$(cliphist list | rofi -dmenu -i -p "clipboard" -display-columns 2 \
      -kb-custom-1 "Alt+Delete" -mesg "Enter: copy · Alt+Del: clear history")
case $? in
    0)  [ -n "$sel" ] && printf '%s' "$sel" | cliphist decode | wl-copy ;;
    10) cliphist wipe && notify-send -a Clipboard "Clipboard history cleared" ;;
esac
