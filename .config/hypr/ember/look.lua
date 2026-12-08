local C = require("ember.colors")

-- ── Glass ────────────────────────────────────────────────────────────────
-- Your KWin Better Blur DX settings, translated:
--   BlurStrength=3            -> size 8, passes 3
--   Contrast=120              -> contrast 1.2
--   RefractionStrength=30     -> acrylic.refraction 30 (px of lens displacement)
--   RefractionEdgeSize=30     -> acrylic.bulb 30       (width of the curved edge)
--   RefractionRGBFringing=30  -> acrylic.aberration 0.3 (chromatic separation)
--
-- Hyprland 0.57 blur variants, in the order the binary lists them:
--   0 kawase  1 frost  2 ripple  3 drops  4 water  5 fluid_jar
--   6 prism   7 heat_shimmer  8 acrylic  9 aurora  10 haze
-- If the look is wrong on first login, cycle variants live with SUPER+ALT+G.
local GLASS_VARIANT = 8

hl.config({
    general = {
        gaps_in     = 6,
        gaps_out    = 14,
        border_size = 2,
        col = {
            active_border   = { colors = { C.rgba(C.ember, 0.95), C.rgba(C.rose, 0.55), C.rgba(C.gold, 0.85) }, angle = 135 },
            inactive_border = C.rgba(C.surface, 0.6),
        },
        resize_on_border = true,
        allow_tearing    = true,    -- games marked "immediate" (rules.lua) may tear for lowest latency
        layout           = "dwindle",
        snap = { enabled = true },
    },

    decoration = {
        rounding       = 14,
        rounding_power = 2.6,   -- squircle-ish corners

        active_opacity   = 1.0,
        inactive_opacity = 0.94,
        fullscreen_opacity = 1.0,

        dim_inactive = false,
        dim_special  = 0.35,

        shadow = {
            enabled        = true,
            range          = 28,
            render_power   = 3,
            color          = C.rgba("000000", 0.55),
            color_inactive = C.rgba("000000", 0.30),
            offset         = { 0, 6 },
        },

        -- faint amber halo around the focused window
        glow = {
            enabled        = true,
            range          = 10,
            render_power   = 3,
            color          = C.rgba(C.ember, 0.18),
            color_inactive = C.rgba(C.ember, 0.0),
        },

        blur = {
            enabled           = true,
            variant           = GLASS_VARIANT,
            size              = 8,
            passes            = 3,
            new_optimizations = true,
            xray              = false,
            ignore_opacity    = true,
            noise             = 0.0,
            contrast          = 1.2,
            brightness        = 1.0,
            vibrancy          = 0.22,
            vibrancy_darkness = 0.15,
            special           = true,
            popups            = true,
            popups_ignorealpha = 0.2,

            acrylic = {
                refraction = 30,
                bulb       = 30,
                clarity    = 0.0,
                aberration = 0.25,
                tint       = C.rgba(C.base, 0.18),
            },
            glass = {   -- used by the "frost"/"prism" style variants
                refraction = 20,
                size       = 30,
                roughness  = 0.35,
            },
        },
    },

    animations = { enabled = true },

    dwindle = {
        preserve_split = true,
        smart_split    = false,
    },

    master = { new_status = "master" },

    render = {
        direct_scanout = 2,   -- auto: fullscreen games skip compositing (less latency)
    },

    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo   = true,
        disable_splash_rendering = true,
        background_color        = "rgb(" .. C.base .. ")",
        vrr                     = 2,   -- FreeSync/VRR for fullscreen apps (games), off on the desktop
        focus_on_activate       = true,
        animate_manual_resizes  = true,
        animate_mouse_windowdragging = true,
        middle_click_paste      = false,
    },

    layers = {
        allow_new_top_layers_over_existing_fullscreen = true,
    },

    cursor = {
        inactive_timeout = 6,
    },
})

-- ── Animations ───────────────────────────────────────────────────────────
-- Springy windows, smooth slide between workspaces, soft fades on layers.
hl.curve("emberOut",  { type = "bezier", points = { {0.16, 1},    {0.3, 1}    } })
hl.curve("emberIO",   { type = "bezier", points = { {0.65, 0.05}, {0.36, 1}   } })
hl.curve("linear",    { type = "bezier", points = { {0, 0},       {1, 1}      } })
hl.curve("softFade",  { type = "bezier", points = { {0.5, 0.5},   {0.75, 1}   } })
hl.curve("ember",     { type = "spring", mass = 1, stiffness = 210, damping = 23 })

hl.animation({ leaf = "global",        enabled = true, speed = 10,  bezier = "default" })
hl.animation({ leaf = "windows",       enabled = true, speed = 4.8, spring = "ember" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 4.2, spring = "ember",  style = "popin 85%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 1.6, bezier = "linear", style = "popin 85%" })
hl.animation({ leaf = "windowsMove",   enabled = true, speed = 4.8, spring = "ember" })
hl.animation({ leaf = "border",        enabled = true, speed = 6,   bezier = "emberOut" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 2,   bezier = "softFade" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 1.6, bezier = "softFade" })
hl.animation({ leaf = "fade",          enabled = true, speed = 3,   bezier = "emberOut" })
hl.animation({ leaf = "layers",        enabled = true, speed = 3.8, bezier = "emberOut" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 4,   bezier = "emberOut", style = "slide" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 1.6, bezier = "linear",   style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 1.8, bezier = "softFade" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.4, bezier = "softFade" })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 4.5, bezier = "emberIO", style = "slidefade 12%" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 4, bezier = "emberOut", style = "slidevert" })

-- ── Live blur-variant cycler (bound to SUPER+ALT+G in binds.lua) ─────────
local VARIANTS = { [0] = "kawase", "frost", "ripple", "drops", "water", "fluid_jar",
                   "prism", "heat_shimmer", "acrylic", "aurora", "haze" }
local current = GLASS_VARIANT

local M = {}
function M.cycle_blur(step)
    current = (current + (step or 1)) % 11
    hl.config({ decoration = { blur = { variant = current } } })
    hl.notification.create({
        text     = string.format("blur variant %d · %s", current, VARIANTS[current]),
        duration = 1800,
        color    = "rgb(" .. C.ember .. ")",
    })
end

return M
