-- Every screen at its preferred mode, laid out left to right, scaled automatically.
-- Hotaru Settings > Displays writes per-screen choices on top of this (ember/user.lua).
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

-- This machine's own fixed layout, if it has one: ember/monitors-local.lua
-- (kept out of the repo, so each PC can have its own)
pcall(require, "ember.monitors-local")
