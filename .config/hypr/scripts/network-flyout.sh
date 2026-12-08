#!/usr/bin/env bash
# Network flyout for the waybar network icon (rofi, ~/.config/rofi/flyout.rasi).
# Shows wired links, Wi-Fi (radio toggle, nearby networks, connect with
# password) and VPN/WireGuard toggles, all through NetworkManager.
# Clicking the bar icon while a flyout is open closes it. Esc closes it too.

THEME="flyout"
# Toggle: if a flyout is already open, close it and stop. Any other rofi
# (e.g. the app launcher) is closed so the flyout can take its place.
if pgrep -f "^rofi .*-theme $THEME" >/dev/null; then pkill -f "^rofi .*-theme $THEME"; exit 0; fi
pkill -x rofi 2>/dev/null
exec 2>>"${XDG_RUNTIME_DIR:-/tmp}/flyout.log"

esc() { local s=${1//&/&amp;}; s=${s//</&lt;}; s=${s//>/&gt;}; printf '%s' "$s"; }
dim() { printf "<span foreground='#8a8372' size='small'>%s</span>" "$1"; }
note() { notify-send -a Network -i network-wireless "$@"; }
pick() { # $1 title, $2 message, $3 active rows
    rofi -dmenu -i -markup-rows -no-custom -format i -theme "$THEME" \
         -p "$1" -mesg "$2" ${3:+-a "$3"}
}
# Split one line of `nmcli -t` output (':' separated, '\:' escaped) into F[]
split() { local l=${1//\\:/$'\x01'}; IFS=: read -ra F <<<"$l"; F=("${F[@]//$'\x01'/:}"); }

wifi_icon() { local s=$1
    if   ((s >= 80)); then echo "󰤨"; elif ((s >= 60)); then echo "󰤥"
    elif ((s >= 40)); then echo "󰤢"; elif ((s >= 20)); then echo "󰤟"; else echo "󰤯"; fi; }

connect_wifi() { # $1 ssid, $2 security
    local ssid=$1 sec=$2
    if nmcli -t -f NAME connection show | grep -qxF "$ssid"; then
        note "Connecting…" "$ssid"
        nmcli connection up id "$ssid" >/dev/null 2>&1 && return
    fi
    if [[ -n $sec && $sec != "--" ]]; then
        local pw
        pw=$(rofi -dmenu -password -theme "$THEME" -p "Password" \
                  -mesg "$(esc "$ssid")" -theme-str 'listview { enabled: false; }' </dev/null)
        [[ -z $pw ]] && return
        note "Connecting…" "$ssid"
        nmcli device wifi connect "$ssid" password "$pw" >/dev/null 2>&1 \
            || note -u critical "Could not connect" "$ssid: wrong password or out of range"
    else
        note "Connecting…" "$ssid"
        nmcli device wifi connect "$ssid" >/dev/null 2>&1 \
            || note -u critical "Could not connect" "$ssid"
    fi
}

while :; do
    actions=() rows="" active="" n=0
    add() { rows+="$1"$'\n'; actions+=("$2"); ((n++)); }

    # ── wired ───────────────────────────────────────────────────────────
    summary=""
    while IFS= read -r line; do
        split "$line"; dev=${F[0]} type=${F[1]} state=${F[2]}
        [[ $type == ethernet ]] || continue
        if [[ $state == connected ]]; then
            ip=$(nmcli -g IP4.ADDRESS device show "$dev" | head -1); ip=${ip%/*}
            speed=$(cat "/sys/class/net/$dev/speed" 2>/dev/null)
            ((speed >= 1000)) && speed="$((speed / 1000)) Gb/s" || speed="${speed:+$speed Mb/s}"
            active+="${active:+,}$n"
            add "󰈀   Wired · $dev  $(dim "${ip:-no ip}${speed:+ · $speed}")" "info"
            summary="Online via $dev"
        else
            add "󰈂   Wired · $dev  $(dim "$state · click to connect")" "dev-up $dev"
        fi
    done < <(nmcli -t -f DEVICE,TYPE,STATE device)

    # ── wi-fi ───────────────────────────────────────────────────────────
    read -r wifi_hw wifi_on < <(nmcli -t -f WIFI-HW,WIFI radio | tr ':' ' ')
    if [[ $wifi_hw != enabled ]]; then
        add "󰤮   Wi-Fi  $(dim 'no adapter found')" "info"
    elif [[ $wifi_on != enabled ]]; then
        add "󰤮   Wi-Fi  $(dim 'off · click to turn on')" "wifi-on"
    else
        add "󰤨   Wi-Fi  $(dim 'on · click to turn off')" "wifi-off"
        declare -A seen=()
        while IFS= read -r line; do
            split "$line"; inuse=${F[0]} ssid=${F[1]} sig=${F[2]} sec=${F[3]}
            [[ -z $ssid || -n ${seen[$ssid]} ]] && continue
            seen[$ssid]=1
            lock=""; [[ -n $sec && $sec != "--" ]] && lock=" 󰌾"
            if [[ $inuse == "*" ]]; then
                active+="${active:+,}$n"
                add "$(wifi_icon "$sig")   $(esc "$ssid")$lock  $(dim "connected · $sig%")" "wifi-down	$ssid"
                summary="Online via $(esc "$ssid")"
            else
                add "$(wifi_icon "$sig")   $(esc "$ssid")$lock  $(dim "$sig%")" "wifi-up	$ssid	$sec"
            fi
        done < <(nmcli -t -f IN-USE,SSID,SIGNAL,SECURITY device wifi list --rescan auto \
                 | sort -t: -k3 -rn)
        unset seen
    fi

    # ── vpn / wireguard ─────────────────────────────────────────────────
    while IFS= read -r line; do
        split "$line"; name=${F[0]} type=${F[1]} act=${F[2]}
        [[ $type == vpn || $type == wireguard ]] || continue
        if [[ $act == yes ]]; then
            active+="${active:+,}$n"
            add "󰦝   $(esc "$name")  $(dim 'vpn · connected')" "con-down	$name"
        else
            add "󰦞   $(esc "$name")  $(dim 'vpn')" "con-up	$name"
        fi
    done < <(nmcli -t -f NAME,TYPE,ACTIVE connection show)

    add "󰒓   Network settings" "settings"

    i=$(printf '%s' "${rows%$'\n'}" | pick "Network" "${summary:-Offline}" "$active")
    [[ -z $i ]] && exit 0

    IFS=$'\t' read -r act arg1 arg2 <<<"${actions[$i]}"
    case $act in
        info)      continue ;;
        dev-up)    nmcli device connect "$arg1" >/dev/null 2>&1 ;;
        wifi-on)   nmcli radio wifi on ;;
        wifi-off)  nmcli radio wifi off ;;
        wifi-up)   connect_wifi "$arg1" "$arg2" ;;
        wifi-down) nmcli connection down id "$arg1" >/dev/null 2>&1 ;;
        con-up)    nmcli connection up id "$arg1" >/dev/null 2>&1 \
                       || note -u critical "VPN failed" "$arg1" ;;
        con-down)  nmcli connection down id "$arg1" >/dev/null 2>&1 ;;
        settings)  exec kcmshell6 kcm_networkmanagement ;;
    esac
    sleep 0.5
done
