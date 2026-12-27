local wr = require("lib.windowrules")

wr.apply_all({
    {
        name  = "browsers",
        match = { class = "^(.*brave-browser.*|.*brave-origin.*|.*[hH]elium.*)$" },
        roles = { "opaque", "maximized" },
        -- For browser gaming, add: extra = { render_unfocused = true }
    },

    -- Steam
    {
        name  = "steam",
        match = { class = "^(.*[Ss]team.*)$", initial_class = "^[Ss]team$" },
        roles = { "popup", "opaque" },
    },

    -- Lutris
    {
        name  = "Lutris",
        match = { class = "^net\\.lutris\\.Lutris$", initial_class = "^net\\.lutris\\.Lutris$" },
        roles = { "popup", "opaque" },
        size  = wr.monitor(0.50, 0.70),
    },

    -- ProtonUp-Qt
    {
        name  = "ProtonUp-Qt",
        match = { class = "^net\\.davidotek\\.pupgui2$" },
        roles = { "popup", "opaque" },
    },


    -- Image viewer
    {
        name  = "ristretto",
        match = { class = "^org\\.xfce\\.ristretto$" },
        roles = { "opaque" },
    },

    -- Utility popups
    {
        name  = "pavucontrol",
        match = { class = "^org\\.pulseaudio\\.pavucontrol$" },
        roles = { "popup", "opaque" },
        size  = { 1200, 600 },
    },
    {
        name  = "blueman",
        match = { class = "^blueman-manager$" },
        roles = { "popup", "opaque" },
        size  = { 600, 300 },
    },

    -- Annotator
    {
        name  = "satty",
        match = { class = "^[sS]atty" },
        roles = { "popup", "opaque" },
        size  = wr.monitor(0.60, 0.60),
    },

    -- Terminals
    {
        name  = "terminals",
        match = { class = "^(.*[kK]itty.*|.*[aA]lacritty.*)$" },
        roles = { "popup" },
        size  = wr.scaled(0.34, 0.40),
    },

    -- Settings apps
    {
        name  = "nwg-look",
        match = { class = "^nwg-look$" },
        roles = { "popup", "opaque" },
    },
    {
        name  = "nwg-displays",
        match = { class = "^nwg-displays$" },
        roles = { "popup", "opaque" },
    },
    {
        name  = "qt5-6",
        match = { class = "^(qt6ct|qt5ct)$" },
        roles = { "popup", "opaque" },
        size  = wr.monitor(0.40, 0.70),
    },

    -- Others
    {
        name  = "spotify",
        match = { class = "^[Ss]potify$" },
        roles = { "popup" },
        size  = wr.monitor(0.50, 0.70),
    },

    -- Games
    {
        name  = "pdn",
        match = { class = "^projectduck_x64.exe$", title = "^Project Duck$" },
        roles = { "popup", "opaque" },
    },
})
