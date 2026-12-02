local vars = require("vars")
local winRules = require("lib.windowrules")

local rgx = {
    noctSettings = { class = "^(dev\\.)?(noctalia\\.Noctalia(\\.Settings)?)$" },
    screenSharePicker = { class = "^hyprland-share-picker$" },
    gnomePolkitAuthAgent = { class = "^polkit-gnome-authentication-agent-1$" },
    portals = { class = "^org\\.freedesktop\\.impl\\.portal\\.desktop\\.(gtk|hyprland)$" },
    networkMgr = { class = "^nm-connection-editor$" },
}

-- Noctalia shell layers & settings
hl.layer_rule({
    name         = "noctalia",
    match        = { namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$" },
    no_anim      = true,
    ignore_alpha = 0.5,
    blur         = true,
    blur_popups  = true,
})

winRules.popup(
    rgx.noctSettings,
    "monitor_w*0.70",
    "monitor_h*0.70"
)

-- Hyprland screen-share picker
winRules.dialog(rgx.screenSharePicker)

-- System auth, portals & network editor (100% opaque)
winRules.opaque({
    rgx.screenSharePicker,
    rgx.gnomePolkitAuthAgent,
    rgx.portals,
    rgx.networkMgr,
})
