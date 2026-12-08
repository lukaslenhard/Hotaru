#!/usr/bin/env bash
# Bluetooth flyout for the waybar bluetooth icon (rofi, ~/.config/rofi/flyout.rasi).
#   click a paired device  -> connect / disconnect
#   "Scan for devices"     -> 8 s discovery, then pick one to pair + trust + connect
# Clicking the bar icon while a flyout is open closes it. Esc closes it too.

THEME="flyout"
# Toggle: if a flyout is already open, close it and stop. Any other rofi
# (e.g. the app launcher) is closed so the flyout can take its place.
if pgrep -f "^rofi .*-theme $THEME" >/dev/null; then pkill -f "^rofi .*-theme $THEME"; exit 0; fi
pkill -x rofi 2>/dev/null
exec 2>>"${XDG_RUNTIME_DIR:-/tmp}/flyout.log"

esc() { local s=${1//&/&amp;}; s=${s//</&lt;}; s=${s//>/&gt;}; printf '%s' "$s"; }
dim() { printf "<span foreground='#8a8372' size='small'>%s</span>" "$1"; }
note() { notify-send -a Bluetooth -i bluetooth "$@"; }

# rofi wrapper: rows on stdin, prints the selected index (empty on Esc)
pick() { # $1 title, $2 message, $3 active rows (rofi -a)
    rofi -dmenu -i -markup-rows -no-custom -format i -theme "$THEME" \
         -p "$1" -mesg "$2" ${3:+-a "$3"}
}

dev_icon() {
    case "$1" in
        audio-headset|audio-headphones) echo "󰋋" ;;
        audio-card)    echo "󰓃" ;;
        input-mouse)   echo "󰍽" ;;
        input-keyboard) echo "󰌌" ;;
        input-gaming)  echo "󰊴" ;;
        phone)         echo "󰏲" ;;
        computer)      echo "󰟀" ;;
        *)             echo "󰂯" ;;
    esac
}

scan_and_pair() {
    note "Scanning for devices…" "8 seconds"
    bluetoothctl --timeout 8 scan on >/dev/null 2>&1
    local paired; paired=$(bluetoothctl devices Paired | awk '{print $2}')
    local macs=() rows=""
    while read -r _ mac name; do
        [[ -z $mac ]] && continue
        grep -qx "$mac" <<<"$paired" && continue
        # skip nameless beacons (name is just the MAC with dashes)
        [[ $name == "${mac//:/-}" ]] && continue
        local icon; icon=$(dev_icon "$(bluetoothctl info "$mac" | awk '/Icon:/{print $2}')")
        macs+=("$mac")
        rows+="$icon   $(esc "$name")  $(dim "$mac")"$'\n'
    done < <(bluetoothctl devices)

    if [[ ${#macs[@]} -eq 0 ]]; then
        note "No new devices found" "Put the device in pairing mode and scan again."
        return
    fi
    local i; i=$(printf '%s' "$rows" | pick "Pair a device" "Pick a device to pair and connect")
    [[ -z $i ]] && return
    local mac=${macs[$i]}
    note "Pairing…" "$mac"
    if bluetoothctl --timeout 25 pair "$mac" >/dev/null 2>&1; then
        bluetoothctl trust "$mac" >/dev/null 2>&1
        bluetoothctl --timeout 15 connect "$mac" >/dev/null 2>&1
        note "Paired" "$(bluetoothctl info "$mac" | awk -F': ' '/Alias:/{print $2}')"
    else
        note -u critical "Pairing failed" "$mac"
    fi
}

while :; do
    powered=$(bluetoothctl show | awk '/Powered:/{print $2}')
    actions=() rows="" active=""

    if [[ $powered == yes ]]; then
        rows+="󰂯   Bluetooth  $(dim 'on · click to turn off')"$'\n'; actions+=("power-off")
        n=1
        while read -r _ mac name; do
            [[ -z $mac ]] && continue
            info=$(bluetoothctl info "$mac")
            icon=$(dev_icon "$(awk '/Icon:/{print $2}' <<<"$info")")
            if grep -q 'Connected: yes' <<<"$info"; then
                bat=$(awk -F'[()]' '/Battery Percentage/{print $2}' <<<"$info")
                state="connected${bat:+ · ${bat}%}"
                active+="${active:+,}$n"
                actions+=("disconnect $mac")
            else
                state="paired"
                actions+=("connect $mac")
            fi
            rows+="$icon   $(esc "$name")  $(dim "$state")"$'\n'
            ((n++))
        done < <(bluetoothctl devices Paired)
        rows+="󰑐   Scan for devices"$'\n'; actions+=("scan")
        msg="$(bluetoothctl show | awk -F': ' '/Alias:/{print $2}') · $((n-1)) paired"
    else
        rows+="󰂲   Bluetooth  $(dim 'off · click to turn on')"$'\n'; actions+=("power-on")
        msg="Bluetooth is off"
    fi
    rows+="󰒓   Bluetooth settings"; actions+=("settings")

    i=$(printf '%s' "$rows" | pick "Bluetooth" "$(esc "$msg")" "$active")
    [[ -z $i ]] && exit 0

    read -r act mac <<<"${actions[$i]}"
    case $act in
        power-on)  bluetoothctl power on  >/dev/null ;;
        power-off) bluetoothctl power off >/dev/null ;;
        connect)
            bluetoothctl --timeout 15 connect "$mac" >/dev/null 2>&1 \
                || note -u critical "Could not connect" "Is the device on and in range?" ;;
        disconnect) bluetoothctl disconnect "$mac" >/dev/null 2>&1 ;;
        scan)      scan_and_pair ;;
        settings)  exec kcmshell6 kcm_bluetooth ;;
    esac
    sleep 0.3   # let bluez update before redrawing
done
