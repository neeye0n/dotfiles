local winRules = require("lib.windowrules")

local rgx = {
    Steam = { class = "^(.*[Ss]team.*)$", initial_class = "^[Ss]team$" },
    Browsers = { class = "^(.*brave-browser.*|.*brave-origin.*|.*[hH]elium.*)$" },
    GtkSettings = { class = "^nwg-look$" },
    DisplaySettings = { class = "^nwg-displays$" },
    Qt6Settings = { class = "^qt6ct$" },
    Ristretto = "^org\\.xfce\\.ristretto$",
    VolumeControl = { class = "^org\\.pulseaudio\\.pavucontrol$" },
    BluetoothMgr = { class = "^blueman-manager$" },
    Terminals = { class = "^(.*[kK]itty.*|.*[aA]lacritty.*)$" },
}

-- Utility & Terminal Popups
winRules.popup(rgx.VolumeControl, "1200", "600")
winRules.popup(rgx.BluetoothMgr, "600", "300")
winRules.popup(
    rgx.Terminals,
    "max(monitor_w, monitor_h)*0.34",
    "min(monitor_w, monitor_h)*0.40"
)

winRules.popup({
    rgx.Qt6Settings,
    rgx.GtkSettings,
    rgx.DisplaySettings,
})

-- Opaque-only apps (100% opaque)
winRules.opaque({
    rgx.Browsers,
    rgx.Steam,
    rgx.GtkSettings,
    rgx.Qt6Settings,
    rgx.DisplaySettings,
    rgx.Ristretto,
})

-- Browsers (start maximized)
hl.window_rule({
    match    = { rgx.Browsers },
    maximize = true,
})

-- For Browser Gaming
-- -- Helium browser background rendering
-- hl.window_rule({
--     match            = { class = "^(.*[hH]elium.*)$" },
--     render_unfocused = true,
-- })
