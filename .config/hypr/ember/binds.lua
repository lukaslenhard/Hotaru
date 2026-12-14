local look = require("ember.look")
local S    = os.getenv("HOME") .. "/.config/hypr/scripts/"

local BIN      = os.getenv("HOME") .. "/.local/bin/"
local terminal = BIN .. "hotaru-terminal open"   -- default terminal: Hotaru Settings > Terminal
local files    = "nautilus --new-window"
local browser  = "zen-browser"
local launcher = BIN .. "hotaru-launcher"

-- Shortcuts changed in Hotaru Settings > Shortcuts (generated ember/keys.lua):
--   K.remap["SUPER + Return"] = "SUPER + T"   (false = turned off),  K.custom = { {keys, cmd, desc} }
local ok, K = pcall(require, "ember.keys")
if not ok or type(K) ~= "table" then K = {} end
local remap = K.remap or {}

-- "SHIFT + SUPER + q" and "SUPER + SHIFT + q" are the same shortcut: one spelling as the id
local ORDER = { SUPER = 1, CTRL = 2, ALT = 3, SHIFT = 4 }
local function norm(keys)
    local mods, key = {}, ""
    for raw in keys:gmatch("[^+]+") do
        local part = raw:match("^%s*(.-)%s*$")
        if ORDER[part:upper()] then mods[#mods + 1] = part:upper() else key = part end
    end
    table.sort(mods, function(a, c) return ORDER[a] < ORDER[c] end)
    mods[#mods + 1] = key
    return table.concat(mods, " + ")
end

local M = "SUPER"
local function b(keys, dsp, opts)
    local new = remap[norm(keys)]
    if new == false then return end
    hl.bind(new or keys, dsp, opts)
end
local exec = hl.dsp.exec_cmd

-- ── Apps ─────────────────────────────────────────────────────────────────
b(M .. " + Return",      exec(terminal),                         { desc = "Terminal" })
b(M .. " + Space",       exec(launcher),                         { desc = "App launcher" })
b(M .. " + R",           exec("rofi -show run"),                 { desc = "Run command" })
b(M .. " + Tab",         exec("rofi -show window"),              { desc = "Window switcher" })
b(M .. " + A",           exec(BIN .. "hotaru-overview"), { desc = "Workspace overview" })
b(M .. " + E",           exec(files),                            { desc = "Files" })
b(M .. " + B",           exec(browser),                          { desc = "Browser" })
b(M .. " + V",           exec(S .. "clipboard.sh"),              { desc = "Clipboard history" })
b(M .. " + N",           exec("swaync-client -t -sw"),           { desc = "Notification centre" })
b(M .. " + X",           exec("wlogout -b 5 -T 400 -B 400"),     { desc = "Power menu" })
-- not "locked": while hyprlock is up the button does nothing (no menu waiting after unlocking)
b("XF86PowerOff",        exec("pgrep -x hyprlock >/dev/null || pkill -x wlogout || wlogout -b 5 -T 400 -B 400"), { desc = "Power button: power menu" })
b(M .. " + L",           exec("loginctl lock-session"),          { desc = "Lock" })
b(M .. " + SHIFT + C",   exec("hyprpicker -a"),                  { desc = "Colour picker" })
b(M .. " + SHIFT + B",   exec("pkill -SIGUSR1 waybar"),          { desc = "Toggle bar" })
b(M .. " + W",           exec(S .. "wallpaper.sh random"),       { desc = "Random wallpaper" })
b(M .. " + SHIFT + W",   exec(S .. "wallpaper.sh pick"),         { desc = "Pick wallpaper" })
b(M .. " + H",           exec(BIN .. "hotaru-keys"),             { desc = "Show all shortcuts" })
b(M .. " + I",           exec(BIN .. "hotaru-settings"), { desc = "Hotaru Settings" })

-- Glass: cycle blur variants live to compare them
b(M .. " + ALT + G",         function() look.cycle_blur(1)  end, { desc = "Next blur variant" })
b(M .. " + ALT + SHIFT + G", function() look.cycle_blur(-1) end, { desc = "Previous blur variant" })

-- ── Screenshots ──────────────────────────────────────────────────────────
local shot   = os.getenv("HOME") .. "/.local/bin/hotaru-shot "
local record = os.getenv("HOME") .. "/.local/bin/hotaru-record "
b("Print",               exec(shot .. "region"),       { desc = "Screenshot region" })
b("SHIFT + Print",       exec(shot .. "window"),       { desc = "Screenshot window" })
b("CTRL + Print",        exec(shot .. "output"),       { desc = "Screenshot monitor" })
b(M .. " + SHIFT + S",   exec(shot .. "region"),       { desc = "Screenshot region" })
b(M .. " + CTRL + S",    exec(shot .. "clip"),         { desc = "Region to clipboard only" })
b(M .. " + SHIFT + R",   exec(record .. "region"),     { desc = "Record region (again: stop)" })
b(M .. " + ALT + R",     exec(record .. "screen"),     { desc = "Record screen (again: stop)" })

-- ── Windows ──────────────────────────────────────────────────────────────
b(M .. " + Q",           hl.dsp.window.close(),                     { desc = "Close window" })
b(M .. " + F",           hl.dsp.window.fullscreen(),                { desc = "Fullscreen" })
b(M .. " + T",           hl.dsp.window.float({ action = "toggle" }),{ desc = "Toggle floating" })
b(M .. " + P",           hl.dsp.window.pseudo(),                    { desc = "Pseudo-tile" })
b(M .. " + J",           hl.dsp.layout("togglesplit"),              { desc = "Toggle split" })
b(M .. " + C",           hl.dsp.window.center(),                    { desc = "Centre floating window" })
b(M .. " + SHIFT + M",   hl.dsp.exit(), { desc = "Quit Hyprland" })

for key, dir in pairs({ left = "left", right = "right", up = "up", down = "down" }) do
    b(M .. " + " .. key,             hl.dsp.focus({ direction = dir }),       { desc = "Focus " .. dir })
    b(M .. " + SHIFT + " .. key,     hl.dsp.window.move({ direction = dir }), { desc = "Move window " .. dir })
end

-- Mouse: SUPER + drag to move / right-drag to resize
b(M .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
b(M .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- ── Workspaces ───────────────────────────────────────────────────────────
for i = 1, 10 do
    local key = i % 10
    b(M .. " + " .. key,           hl.dsp.focus({ workspace = i }),       { desc = "Workspace " .. i })
    b(M .. " + SHIFT + " .. key,   hl.dsp.window.move({ workspace = i }), { desc = "Move to workspace " .. i })
end
b(M .. " + mouse_down",  hl.dsp.focus({ workspace = "e+1" }))
b(M .. " + mouse_up",    hl.dsp.focus({ workspace = "e-1" }))
b(M .. " + CTRL + right", hl.dsp.focus({ workspace = "e+1" }), { desc = "Next workspace" })
b(M .. " + CTRL + left",  hl.dsp.focus({ workspace = "e-1" }), { desc = "Previous workspace" })

-- Scratchpad
b(M .. " + S",           hl.dsp.workspace.toggle_special("scratch"),           { desc = "Scratchpad" })
b(M .. " + ALT + S",     hl.dsp.window.move({ workspace = "special:scratch" }), { desc = "Send to scratchpad" })

-- Dropdown terminal on the key left of 1 (^ on German, ` on US keyboards).
-- Shown as a pinned float on the current workspace, parked on special:dropdown
-- when hidden: never opening the special workspace avoids its blur and dim.
local function dropdown()
    for _, w in ipairs(hl.get_windows()) do
        if w.class == "hotaru-dropdown" then
            local win = "address:" .. w.address
            if w.workspace and w.workspace.special then         -- hidden: bring it here
                local here = hl.get_active_workspace()
                if not here then return end
                hl.dispatch(hl.dsp.window.move({ workspace = here.id, follow = false, window = win }))
                hl.dispatch(hl.dsp.window.pin({ action = "enable", window = win }))
                hl.dispatch(hl.dsp.focus({ window = win }))
            elseif not w.active then                             -- shown but unfocused: focus it
                hl.dispatch(hl.dsp.focus({ window = win }))
            else                                                 -- shown and focused: hide it
                hl.dispatch(hl.dsp.window.pin({ action = "disable", window = win }))
                hl.dispatch(hl.dsp.window.move({ workspace = "special:dropdown", follow = false, window = win }))
            end
            return
        end
    end
    hl.exec_cmd(terminal .. " --class hotaru-dropdown")
end
b(M .. " + code:49",     dropdown,                                             { desc = "Dropdown terminal" })

-- ── Media / volume ───────────────────────────────────────────────────────
local L = { locked = true, repeating = true }
local osd = os.getenv("HOME") .. "/.local/bin/hotaru-osd "
b("XF86AudioRaiseVolume",  exec(osd .. "volume up"),       L)
b("XF86AudioLowerVolume",  exec(osd .. "volume down"),     L)
b("XF86AudioMute",         exec(osd .. "volume mute"),     { locked = true })
b("XF86AudioMicMute",      exec(osd .. "mic mute"),        { locked = true })
b("XF86MonBrightnessUp",   exec(osd .. "brightness up"),   L)
b("XF86MonBrightnessDown", exec(osd .. "brightness down"), L)
b("XF86KbdBrightnessUp",   exec(osd .. "kbd up"),          L)
b("XF86KbdBrightnessDown", exec(osd .. "kbd down"),        L)
b("XF86KbdLightOnOff",     exec(osd .. "kbd toggle"),      { locked = true })
b("XF86AudioNext",        exec("playerctl next"),       { locked = true })
b("XF86AudioPrev",        exec("playerctl previous"),   { locked = true })
b("XF86AudioPlay",        exec("playerctl play-pause"), { locked = true })
b("XF86AudioPause",       exec("playerctl play-pause"), { locked = true })

-- ── Your own shortcuts (Hotaru Settings > Shortcuts > Add) ───────────────
for _, c in ipairs(K.custom or {}) do
    if c.keys and c.cmd then b(c.keys, exec(c.cmd), { desc = c.desc or c.cmd }) end
end

-- Hotaru Settings records a new shortcut in this empty submap, so the keys reach
-- the app instead of running; it leaves again by itself (and after 15 s at the latest).
hl.define_submap("hotaru-capture", function()
    hl.bind("SUPER + CTRL + ALT + SHIFT + F24", hl.dsp.submap("reset"))
end)
