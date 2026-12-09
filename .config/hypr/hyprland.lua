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

require("ember.monitors")
require("ember.env")
require("ember.look")      -- decoration, glass blur, animations
require("ember.input")
require("ember.rules")     -- window, layer and workspace rules
require("ember.binds")
require("ember.autostart")

-- Overrides from Hotaru Settings (generated, optional; loaded last so they win)
pcall(require, "ember.user")

-- Laptop (has a battery): lighter effects for the weak iGPU. Loaded after the
-- overrides so it wins.
local function has_battery()
    for _, b in ipairs({ "BAT0", "BAT1", "BATT" }) do
        local f = io.open("/sys/class/power_supply/" .. b .. "/type", "r")
        if f then f:close(); return true end
    end
    return false
end
if has_battery() then require("ember.laptop") end
