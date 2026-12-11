#!/bin/sh
# Keep DP-3 as XWayland's primary output, so Wine/Proton games go fullscreen on the
# main monitor instead of the first one listed (the side monitor DP-2).
# Hotplug events (monitor OSD changes like FreeSync, input switch, wake) reset the
# primary, so set it again whenever a monitor is added.
# set per machine in hypr/ember/monitors-<hostname>.lua; nothing to do without it
OUT=${XWAYLAND_PRIMARY:-}
[[ -n $OUT ]] || exit 0

set_primary() {
    for i in $(seq 20); do
        xrandr --output "$OUT" --primary 2>/dev/null && return
        sleep 1
    done
}

set_primary
SOCK="$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock"
socat -U - UNIX-CONNECT:"$SOCK" | while read -r line; do
    case "$line" in
        monitoradded*) sleep 1; set_primary ;;
    esac
done
