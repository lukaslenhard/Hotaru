local S = os.getenv("HOME") .. "/.config/hypr/scripts/"

hl.on("hyprland.start", function()
    -- Session plumbing: portals, polkit and apps launched via D-Bus need the env
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE HYPRLAND_INSTANCE_SIGNATURE QT_QPA_PLATFORMTHEME")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    -- the power button opens the power menu (bind in binds.lua) instead of logind shutting down
    hl.exec_cmd("systemd-inhibit --what=handle-power-key --who=Hotaru --why='Power button opens the power menu' --mode=block sleep infinity")
    hl.exec_cmd("/usr/lib/pam_kwallet_init")   -- unlock KWallet with the login password (VS Code, Chrome, … store secrets there)
    -- XWayland has no primary output by default, so Wine/Proton games go fullscreen on the
    -- first one (the side monitor DP-2). Keep the main screen primary, also after hotplugs.
    hl.exec_cmd(S .. "xwayland-primary.sh")

    -- Shell
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd(S .. "wallpaper.sh restore")
    -- first login: draw the Hotaru icon theme in the palette and use it (once; a marker remembers)
    hl.exec_cmd("sh -c 'm=\"$HOME\"/.local/state/hotaru/icons-set; [ -e \"$m\" ] || { sleep 5; \"$HOME\"/.local/bin/hotaru-icons --use && mkdir -p \"${m%/*}\" && touch \"$m\"; }'")
    -- hotaru-bar writes waybar/bar.jsonc (position, item order) from desktop.json first
    hl.exec_cmd("sh -c '\"$HOME\"/.local/bin/hotaru-bar apply; exec waybar'")
    hl.exec_cmd("swaync")
    hl.exec_cmd(os.getenv("HOME") .. "/.local/bin/hotaru-flyout --daemon")   -- bar flyouts
    hl.exec_cmd(os.getenv("HOME") .. "/.local/bin/hotaru-gamemode")          -- performance profile while gaming
    hl.exec_cmd(os.getenv("HOME") .. "/.local/bin/hotaru-daemon")            -- battery warnings, slideshow, night light
    hl.exec_cmd(os.getenv("HOME") .. "/.local/bin/hotaru-widgets")           -- clock, calendar, stats on the desktop
    hl.exec_cmd(os.getenv("HOME") .. "/.local/bin/hotaru-desktop")           -- icons for ~/Desktop on the wallpaper
    hl.exec_cmd(os.getenv("HOME") .. "/.local/bin/hotaru-dock")              -- app dock at the bottom
    hl.exec_cmd(os.getenv("HOME") .. "/.local/bin/hotaru-rgb --daemon")      -- RGB lighting: presets + animations (OpenRGB)
    hl.exec_cmd("hypridle")
    hl.exec_cmd(os.getenv("HOME") .. "/.local/bin/hotaru-hello --autostart")    -- welcome app (off in its Welcome page)

    -- Clipboard history (text + images)
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
end)
