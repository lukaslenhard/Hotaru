-- Dropdown terminal (bound in binds.lua, window rule in rules.lua).
--
-- Shown as a pinned float on the current workspace and parked on the never-opened
-- special:dropdown when hidden: opening a special workspace would blur and dim the
-- whole screen (decoration.blur.special / dim_special).
-- It slides in from, and back out to, the screen edge the bar sits on.

local M = {}

local CLASS   = "hotaru-dropdown"
local GAP     = 17     -- space between the bar and the terminal
local SLIDE   = 320    -- ms the slide-out runs before the window is parked
local BAR_CFG = os.getenv("HOME") .. "/.config/waybar/bar.jsonc"

local pending  -- timer of a running slide-out, so a quick re-toggle can cancel it

local function xy(v)
    if type(v) == "table" then return v.x or v[1] or 0, v.y or v[2] or 0 end
    return 0, 0
end

-- The bar's edge: waybar's "position" (Hotaru Settings > Bar writes it), else top.
local function bar_edge()
    local f = io.open(BAR_CFG, "r")
    if f then
        local pos = f:read("a"):match('"position"%s*:%s*"(%a+)"')
        f:close()
        if pos == "top" or pos == "bottom" or pos == "left" or pos == "right" then return pos end
    end
    return "top"
end

-- Where the window rests (tx, ty) and where it slides from/to (sx, sy), in layout coordinates.
local function geometry(w, mon)
    local edge   = bar_edge()
    local scale  = mon.scale or 1
    local mx, my = mon.x, mon.y
    local mw, mh = mon.width / scale, mon.height / scale
    local ww, wh = xy(w.size)
    local r      = mon.reserved or {}
    local res    = (tonumber(r[edge]) or 0) + GAP

    local tx, ty, sx, sy
    if edge == "bottom" then
        tx, ty = mx + (mw - ww) / 2, my + mh - wh - res
        sx, sy = tx, my + mh
    elseif edge == "left" then
        tx, ty = mx + res, my + (mh - wh) / 2
        sx, sy = mx - ww, ty
    elseif edge == "right" then
        tx, ty = mx + mw - ww - res, my + (mh - wh) / 2
        sx, sy = mx + mw, ty
    else
        tx, ty = mx + (mw - ww) / 2, my + res
        sx, sy = tx, my - wh
    end

    -- Another monitor on that side: sliding off this one would cross onto it. Just fade.
    local other = hl.get_monitor_at(sx + ww / 2, sy + wh / 2)
    if other and other.name ~= mon.name then sx, sy = tx, ty end

    return math.floor(tx), math.floor(ty), math.floor(sx), math.floor(sy)
end

local function find()
    for _, w in ipairs(hl.get_windows()) do
        if w.class == CLASS then return w end
    end
end

local function cancel_pending()
    if pending then pending:set_enabled(false); pending = nil end
end

function M.show(w)
    cancel_pending()
    local mon  = hl.get_active_monitor()
    local here = mon and hl.get_active_workspace(mon)
    if not here then return end
    local win = "address:" .. w.address
    local tx, ty, sx, sy = geometry(w, mon)

    hl.dispatch(hl.dsp.window.move({ workspace = here.id, follow = false, window = win }))
    hl.dispatch(hl.dsp.window.move({ x = sx, y = sy, window = win }))
    hl.dispatch(hl.dsp.window.pin({ action = "enable", window = win }))
    hl.dispatch(hl.dsp.focus({ window = win }))
    hl.dispatch(hl.dsp.window.move({ x = tx, y = ty, window = win }))
end

function M.hide(w)
    local mon = w.monitor or hl.get_active_monitor()
    local win = "address:" .. w.address
    local _, _, sx, sy = geometry(w, mon)

    hl.dispatch(hl.dsp.window.move({ x = sx, y = sy, window = win }))
    cancel_pending()
    pending = hl.timer(function()
        pending = nil
        hl.dispatch(hl.dsp.window.pin({ action = "disable", window = win }))
        hl.dispatch(hl.dsp.window.move({ workspace = "special:dropdown", follow = false, window = win }))
    end, { timeout = SLIDE, type = "oneshot" })
end

function M.toggle(terminal)
    local w = find()
    if not w then
        hl.exec_cmd(terminal .. " --class " .. CLASS)   -- opens parked; window.open below slides it in
    elseif pending or (w.workspace and w.workspace.special) then
        M.show(w)                                       -- hidden, or on its way out: bring it back
    elseif not w.active then
        hl.dispatch(hl.dsp.focus({ window = "address:" .. w.address }))
    else
        M.hide(w)
    end
end

hl.on("window.open", function(w)
    if w and w.class == CLASS then M.show(w) end
end)

return M
