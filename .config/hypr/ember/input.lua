-- Keyboard layout: the system's (set in the installer, or with
-- "localectl set-x11-keymap de"), so every machine gets its own. "us" if unset.
local function system_xkb()
    local xkb = { layout = "us", variant = "", options = "" }
    local f = io.open("/etc/X11/xorg.conf.d/00-keyboard.conf", "r")
    if f then
        for line in f:lines() do
            local key, val = line:match('Option%s+"Xkb(%a+)"%s+"([^"]*)"')
            if key == "Layout" and val ~= "" then xkb.layout = val
            elseif key == "Variant" then xkb.variant = val
            elseif key == "Options" then xkb.options = val end
        end
        f:close()
    end
    return xkb
end
local xkb = system_xkb()

hl.config({
    input = {
        kb_layout  = xkb.layout,
        kb_variant = xkb.variant,
        kb_options = xkb.options,

        numlock_by_default = true,
        repeat_rate  = 35,
        repeat_delay = 280,

        follow_mouse = 1,
        sensitivity  = 0,
        accel_profile = "flat",

        touchpad = {
            natural_scroll       = true,
            tap_to_click         = true,
            disable_while_typing = true,
            clickfinger_behavior = true,   -- 2 fingers = right click, 3 = middle
            scroll_factor        = 0.7,
        },
    },

    gestures = {
        workspace_swipe_distance     = 500,
        workspace_swipe_cancel_ratio = 0.3,
        workspace_swipe_create_new   = false,
    },

    binds = {
        workspace_back_and_forth = true,
        allow_workspace_cycles   = true,
    },
})

-- ── Touchpad gestures (laptops; ignored without a touchpad) ──────────────
local overview = os.getenv("HOME") .. "/.local/bin/hotaru-overview"
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })     -- swipe between workspaces
hl.gesture({ fingers = 3, direction = "up",   action = function() hl.exec_cmd(overview) end })  -- overview
hl.gesture({ fingers = 3, direction = "down", action = "special", workspace_name = "scratch" })  -- scratchpad
