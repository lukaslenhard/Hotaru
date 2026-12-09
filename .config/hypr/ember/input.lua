hl.config({
    input = {
        kb_layout  = "de",
        kb_variant = "",
        kb_options = "",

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
