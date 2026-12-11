-- ╭──────────────────────────────────────────────────────────╮
-- │  EMBER — Hyprland 0.57 (Lua config)                      │
-- │  Warm amber on near-black, glass everywhere.             │
-- │  Modules live in ./ember/, scripts in ./scripts/         │
-- ╰──────────────────────────────────────────────────────────╯

-- Make require("ember.x") resolve to ~/.config/hypr/ember/x.lua
local HYPR = os.getenv("HOME") .. "/.config/hypr"
if package and package.path then
    package.path = HYPR .. "/?.lua;" .. package.path
end

-- Fresh account (first login): the colour files hotaru-theme generates don't exist
-- yet, and waybar, rofi, swaync and this config import them. Write them now,
-- before anything starts (0.1 s); if that fails, borders use the default palette.
local function exists(p) local f = io.open(p, "r"); if f then f:close() end; return f ~= nil end
if not exists(HYPR .. "/ember/colors.lua") then
    os.execute("'" .. os.getenv("HOME") .. "/.local/bin/hotaru-theme' apply --no-reload >/dev/null 2>&1")
end
if not pcall(require, "ember.colors") then
    package.loaded["ember.colors"] = require("ember.colors-default")
end

require("ember.monitors")
require("ember.env")
require("ember.look")      -- decoration, glass blur, animations
require("ember.input")
require("ember.rules")     -- window, layer and workspace rules
require("ember.binds")
require("ember.autostart")

-- Laptop (has a battery): lighter effects for the weak iGPU.
local function has_battery()
    for _, b in ipairs({ "BAT0", "BAT1", "BATT" }) do
        local f = io.open("/sys/class/power_supply/" .. b .. "/type", "r")
        if f then f:close(); return true end
    end
    return false
end
if has_battery() then require("ember.laptop") end

-- Overrides from Hotaru Settings (generated, optional; loaded last so they win)
pcall(require, "ember.user")
