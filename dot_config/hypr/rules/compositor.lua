local wr = require("lib.windowrules")

wr.apply_all({
    -- Keep maximized/fullscreen windows 100% opaque
    {
        name  = "maximized-opaque",
        match = { fullscreen_state_internal = 1 },
        roles = { "opaque" },
    },

    -- Fix XWayland drag issues
    {
        name  = "fix-xwayland-drags",
        match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
        extra = { no_focus = true },
    },

    -- Keep screen awake only when a window/game is in true fullscreen
    {
        name  = "idle-inhibit-fullscreen",
        match = { fullscreen = true },
        extra = { idle_inhibit = "fullscreen" },
    },

    -- Ignoring Xwayland floating windows
    {
        name = "ignore-xwayland-floating-win",
        match = { float = true, title = ".*", xwayland = true },
        extra = { center = false }
    },
})
