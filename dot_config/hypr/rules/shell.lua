local wr = require("lib.windowrules")

-- Noctalia shell layers
hl.layer_rule({
    name         = "noctalia",
    match        = { namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$" },
    no_anim      = true,
    ignore_alpha = 0.5,
    blur         = true,
    blur_popups  = true,
})

wr.apply_all({
    {
        name  = "noctalia-settings",
        match = { class = "^(dev\\.)?(noctalia\\.Noctalia(\\.Settings)?)$" },
        roles = { "popup" },
        size  = wr.monitor(0.70, 0.70),
    },
    {
        name  = "screenshare-picker",
        match = { class = "^hyprland-share-picker$" },
        roles = { "dialog", "opaque" },
    },
    {
        name  = "polkit-agent",
        match = { class = "^polkit-gnome-authentication-agent-1$" },
        roles = { "dialog", "dimmed", "opaque" },
    },
    {
        name  = "network-editor",
        match = { class = "^nm-connection-editor$" },
        roles = { "opaque" },
    },
})
