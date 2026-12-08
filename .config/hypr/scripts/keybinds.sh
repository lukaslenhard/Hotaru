#!/usr/bin/env bash
# Show all keybinds that have a description (from binds.lua) in rofi.
hyprctl binds -j | python3 -c '
import json,sys
mods={1:"SHIFT",4:"CTRL",8:"ALT",64:"SUPER"}
for b in json.load(sys.stdin):
    d=b.get("description") or ""
    if not d: continue
    m=" + ".join(n for bit,n in sorted(mods.items(),key=lambda x:-x[0]) if b["modmask"] & bit)
    k=(m+" + " if m else "")+b["key"]
    print(f"{k:<28} {d}")
' | rofi -dmenu -i -p "keybinds" -theme-str 'window { width: 640px; } listview { lines: 16; }' >/dev/null
