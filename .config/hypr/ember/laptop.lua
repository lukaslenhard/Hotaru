-- ── Laptop performance profile ───────────────────────────────────────────
-- Loaded by hyprland.lua only on machines with a battery (the vivobook,
-- Radeon 610M: 2 CUs). Keeps the glass look but drops the expensive parts.
-- The desktop never loads this file.

hl.config({
    decoration = {
        -- opaque inactive windows: no blur pass needed behind them
        inactive_opacity = 1.0,

        shadow = {
            range        = 10,
            render_power = 2,
            offset       = { 0, 3 },
        },
        glow = { enabled = false },

        blur = {
            variant   = 0,      -- plain kawase instead of acrylic (no refraction/aberration)
            size      = 6,
            passes    = 2,
            xray      = true,   -- blur only the wallpaper, cached: by far the biggest win
            vibrancy  = 0.0,
            vibrancy_darkness = 0.0,
            popups    = false,
            special   = false,
            new_optimizations = true,
        },
    },

    misc = {
        animate_manual_resizes       = false,
        animate_mouse_windowdragging = false,
    },
})

-- 8-bit output: the panel is 8-bit anyway, 10-bit only costs bandwidth
hl.monitor({
    output   = "eDP-1",
    mode     = "1920x1080@60.00",
    position = "0x0",
    scale    = 1.0,
    bitdepth = 8,
})

-- Snappier, shorter animations (fewer frames to render)
hl.animation({ leaf = "windows",     enabled = true, speed = 3.5, bezier = "emberOut" })
hl.animation({ leaf = "windowsIn",   enabled = true, speed = 3,   bezier = "emberOut", style = "popin 90%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 3,   bezier = "emberOut" })
hl.animation({ leaf = "workspaces",  enabled = true, speed = 3,   bezier = "emberOut", style = "slide" })
hl.animation({ leaf = "border",      enabled = false })

-- Workspaces: monitors.lua pins 1-5 to DP-3 and 6-10 to DP-2 (the desktop's
-- screens). The laptop only has eDP-1, so put them all there and start on 1.
for i = 1, 10 do
    hl.workspace_rule({
        workspace  = tostring(i),
        monitor    = "eDP-1",
        default    = (i == 1),
        persistent = (i <= 5),
    })
end
hl.on("hyprland.start", function()
    hl.exec_cmd("sleep 0.3 && hyprctl dispatch 'hl.dsp.focus({ workspace = \"1\" })'")
end)
