-- Hotaru's default palette (kohaku), used until hotaru-theme has written colors.lua
-- (first login on a fresh account; hyprland.lua falls back to it).
-- Hex strings without '#', so they can be dropped into rgb()/rgba().
local C = {
    base     = "0b0a0f",
    mantle   = "121117",
    surface  = "1e1c24",
    overlay  = "26242c",
    text     = "e6dfcb",
    subtext  = "8a8372",
    ember    = "d0a06a",
    gold     = "e0b050",
    sand     = "c3b48d",
    rose     = "c08a9a",
    red      = "d0685a",
    sage     = "9db07a",
}

function C.rgba(hex, alpha)
    return string.format("rgba(%s%02x)", hex, math.floor(alpha * 255 + 0.5))
end

return C
