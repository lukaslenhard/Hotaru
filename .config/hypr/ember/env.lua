-- Cursor: same as Plasma
hl.env("XCURSOR_THEME", "Breeze_Light")
hl.env("XCURSOR_SIZE", "36")
hl.env("HYPRCURSOR_SIZE", "36")

-- Qt apps read kdeglobals through the KDE platform theme, so Dolphin & co.
-- keep the Ember colour scheme and icon theme outside Plasma.
hl.env("QT_QPA_PLATFORMTHEME", "kde")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")

-- GTK / Electron / Firefox on Wayland
hl.env("GDK_BACKEND", "wayland,x11,*")
-- GTK >= 4.24 sends an empty ext-background-effect for every surface, which
-- makes Hyprland skip its blur rules -> GTK4 apps/popups (swaync, Hotaru
-- flyouts and settings) would never get glass. Let Hyprland's rules decide.
hl.env("GDK_WAYLAND_DISABLE", "ext_background_effect_manager_v1")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("MOZ_ENABLE_WAYLAND", "1")

hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
