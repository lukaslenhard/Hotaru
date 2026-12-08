-- Ember palette (taken from ~/.local/share/color-schemes/Ember.colors)
-- Hex strings without '#', so they can be dropped into rgb()/rgba().
local C = {
    base     = "0b0a0f", -- window background
    mantle   = "121117", -- alternate background
    surface  = "1e1c24", -- buttons / raised
    overlay  = "26242c",
    text     = "e6dfcb", -- foreground
    subtext  = "8a8372", -- inactive foreground
    ember    = "d0a06a", -- accent / focus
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
