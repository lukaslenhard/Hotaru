-- Every screen at its preferred mode, laid out left to right, scaled automatically.
-- Hotaru Settings > Displays writes per-screen choices on top of this (ember/user.lua).
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

-- A machine's own fixed layout, if it has one: ember/monitors-<hostname>.lua
local f = io.open("/etc/hostname", "r")
if f then
    local host = (f:read("*l") or ""):gsub("%s+", "")
    f:close()
    if host ~= "" then pcall(require, "ember.monitors-" .. host) end
end
