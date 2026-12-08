-- Mirrors the Plasma layout: 1080p side monitor on the left, 1440p main on the right.
hl.monitor({
    output   = "DP-3",
    mode     = "2560x1440@359.98",
    position = "1920x0",
    scale    = 1,
    -- HDR is on in Plasma. Hyprland's HDR is still young; uncomment to try it:
    -- cm = "hdr", bitdepth = 10,
})

hl.monitor({
    output   = "DP-2",
    mode     = "1920x1080@239.76",
    position = "0x0",
    scale    = 1,
})

-- Anything else that gets plugged in
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

-- Workspaces 1-5 on the main screen, 6-10 on the side screen
for i = 1, 10 do
    hl.workspace_rule({
        workspace  = tostring(i),
        monitor    = (i <= 5) and "DP-3" or "DP-2",
        default    = (i == 1 or i == 6),
        persistent = (i <= 5),
    })
end
