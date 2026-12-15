-- ── Window rules ─────────────────────────────────────────────────────────

hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({
    name  = "fix-xwayland-drags",
    match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})

-- Small utility windows float, centred
local floaters = {
    "org.pulseaudio.pavucontrol", "pavucontrol", "blueman-manager", "nm-connection-editor",
    "org.kde.kcalc", "org.kde.ark", "xdg-desktop-portal-gtk", "org.kde.polkit-kde-authentication-agent-1",
    "hyprland-share-picker", "hyprpolkitagent", "kcmshell6", "org.kde.kdeconnect.app",
}
for _, cls in ipairs(floaters) do
    hl.window_rule({
        name  = "float-" .. cls,
        match = { class = "^(" .. (cls:gsub("%.", "\\.")) .. ")$" },
        float = true,
        size  = "900 620",
        center = true,
    })
end

-- btop, opened by clicking the temperatures in the bar (~/.local/bin/hotaru-btop)
hl.window_rule({
    name   = "float-btop",
    match  = { class = "^dev\\.hotaru\\.btop$" },
    float  = true,
    size   = "1200 780",
    center = true,
})

-- File pickers / dialogs
hl.window_rule({
    name   = "float-dialogs",
    match  = { title = "^(Open File|Save File|Save As|Open Folder|Choose Files|File Upload|Select a File).*$" },
    float  = true,
    size   = "1100 700",
    center = true,
})

-- Picture-in-picture
hl.window_rule({
    name  = "pip",
    match = { title = "^(Picture-in-Picture|Bild-im-Bild)$" },
    float = true,
    pin   = true,
    keep_aspect_ratio = true,
    move  = "monitor_w-window_w-24 monitor_h-window_h-24",
    size  = "640 360",
})

-- Don't let the screen sleep under fullscreen video/games
hl.window_rule({
    name  = "inhibit-fullscreen",
    match = { fullscreen = true },
    idle_inhibit = "fullscreen",
})

-- Games: no blur/animations (saves GPU) and immediate presentation: lowest
-- input latency, may tear above the VRR range (needs general.allow_tearing)
hl.window_rule({
    name  = "games-no-blur",
    match = { class = "^(steam_app_.*|gamescope|cs2|.*\\.exe)$" },
    no_blur   = true,
    no_anim   = true,
    immediate = true,
})

-- Hotaru Hello's task terminals (installs, maintenance) float in the middle
hl.window_rule({
    name   = "float-hello-term",
    match  = { class = "^dev\\.hotaru\\.hello-term$" },
    float  = true,
    size   = "1000 640",
    center = true,
})

-- ── Layer rules: glass on the shell surfaces ─────────────────────────────
-- ignore_alpha keeps the blur clipped to the visible (non-transparent) parts,
-- waybar is here for the glass bar themes (Hotaru Settings > Bar); with a solid
-- theme ignore_alpha leaves nothing visible to blur.
local glass_layers = {
    { ns = "waybar",                     ignore = 0.10 },
    { ns = "rofi",                       ignore = 0.10 },
    { ns = "hotaru-flyout",              ignore = 0.10 },   -- bar flyouts (hotaru-flyout)
    { ns = "swaync-control-center",      ignore = 0.10 },
    { ns = "swaync-notification-window", ignore = 0.10 },
    { ns = "logout_dialog",              ignore = 0.0  },   -- wlogout
    { ns = "hotaru-shot",                ignore = 0.10 },   -- screenshot popup (hotaru-shot)
    { ns = "hotaru-overview",            ignore = 0.0  },   -- workspace overview (hotaru-overview)
    { ns = "hotaru-widgets",             ignore = 0.01 },   -- desktop widget cards (hotaru-desktop): blur up to the corners' soft edge
    { ns = "hotaru-keys",                ignore = 0.0  },   -- shortcut sheet, SUPER+H (hotaru-keys)
    { ns = "hotaru-wallpaper",           ignore = 0.0  },   -- wallpaper picker, SUPER+SHIFT+W (hotaru-wallpaper)
    { ns = "hotaru-bar-edit",            ignore = 0.50 },   -- bar edit mode: glass on the bar copy + card only, not the dimmed screen
    { ns = "hotaru-dock",                ignore = 0.10 },   -- app dock (hotaru-dock): glass behind the icons only
}
for _, l in ipairs(glass_layers) do
    hl.layer_rule({
        name  = "glass-" .. l.ns,
        match = { namespace = "^" .. l.ns .. "$" },
        blur  = true,
        blur_popups  = true,
        ignore_alpha = l.ignore,
    })
end

hl.layer_rule({
    name  = "flyout-anim",
    match = { namespace = "^hotaru-flyout$" },
    animation = "popin 92%",
})

hl.layer_rule({
    name  = "flyout-catcher-no-anim",
    match = { namespace = "^hotaru-flyout-catcher$" },
    no_anim = true,
})

-- the wallpaper picker animates itself; a plain fade keeps the compositor out of its way
hl.layer_rule({
    name  = "wallpaper-anim",
    match = { namespace = "^hotaru-wallpaper$" },
    animation = "fade",
})

-- the dock animates itself (magnify, hiding): the compositor only fades it in
hl.layer_rule({
    name  = "dock-anim",
    match = { namespace = "^hotaru-dock$" },
    animation = "fade",
})

-- desktop icons: no slide in from the edge, just fade
hl.layer_rule({
    name  = "desktop-anim",
    match = { namespace = "^hotaru-desktop$" },
    animation = "fade",
})

hl.layer_rule({
    name  = "desktop-edit-anim",
    match = { namespace = "^hotaru-desktop-edit$" },
    animation = "fade",
})

hl.layer_rule({
    name  = "bar-edit-anim",
    match = { namespace = "^hotaru-bar-edit$" },
    animation = "fade",
})

hl.layer_rule({
    name  = "rofi-anim",
    match = { namespace = "^rofi$" },
    animation = "popin 92%",
})

hl.layer_rule({
    name  = "keys-anim",
    match = { namespace = "^hotaru-keys$" },
    animation = "fade",
})

hl.layer_rule({
    name  = "logout-anim",
    match = { namespace = "^logout_dialog$" },
    animation = "fade",
})

-- Special workspace ("scratchpad") gets a bit more breathing room
hl.workspace_rule({ workspace = "special:scratch", gaps_out = 60 })

-- ── Hotaru extras ────────────────────────────────────────────────────────
-- Dropdown terminal (SUPER + the key left of 1): lives on its own special workspace
hl.window_rule({
    name   = "dropdown-terminal",
    match  = { class = "^hotaru-dropdown$" },
    float  = true,
    size   = "monitor_w*0.72 monitor_h*0.55",
    workspace = "special:dropdown silent",   -- opens parked; ember/dropdown.lua slides it in from the bar's edge
})

-- Pinned screenshots (hotaru-shot "Pin"): float on top of everything, everywhere
hl.window_rule({
    name  = "screenshot-pin",
    match = { class = "^dev\\.hotaru\\.Pin$" },
    float = true,
    pin   = true,
    no_initial_focus = true,
    move  = "monitor_w-window_w-24 70",
})

hl.window_rule({ name = "hotaru-update", match = { class = "^hotaru-update$" }, float = true,
    size = "monitor_w*0.55 monitor_h*0.65", center = true })
