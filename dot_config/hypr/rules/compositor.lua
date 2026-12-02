local winRules = require("lib.windowrules")

-- Keep maximized/fullscreen windows 100% opaque
winRules.opaque({ fullscreen_state_internal = 1 })

-- Fix XWayland drag issues
hl.window_rule({
    name     = "fix-xwayland-drags",
    match    = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})

-- Keep screen awake only when a window/game is in true fullscreen
hl.window_rule({
    match        = { fullscreen = true },
    idle_inhibit = "fullscreen",
})
