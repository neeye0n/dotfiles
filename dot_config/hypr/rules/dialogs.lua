local wr = require("lib.windowrules")

wr.apply_all({

    -- Portals
    {
        name  = "portals",
        match = {
            class = "^(org\\.freedesktop\\.impl\\.portal\\.desktop\\.(gtk|hyprland)|.*xdg-desktop-portal.*)$",
        },
        roles = { "dialog", "opaque", "dimmed" },
        size  = wr.scaled(0.40, 0.45),
    },

    -- Thunar modals
    {
        name  = "thunar-modals",
        match = {
            class = "^(.*[Tt]hunar.*)$",
            title = "^(.*([Rr]ename|[Cc]onfirm|[Pp]roperties|[Pp]ermissions|File Operation Progress).*)$",
        },
        roles = { "dialog", "opaque" },
        extra = {
            move = { "cursor_x - (window_w * 0.5)", "cursor_y - (window_h * 0.5)" }
        }
    },

    -- FileRoller
    {
        name  = "file-roller",
        match = {
            class = "^org\\.gnome\\.FileRoller$",
            title = "^(.*([Ee]xtract).*)$",
        },
        roles = { "dialog", "opaque" },
        extra = {
            move = { "cursor_x - (window_w * 0.5)", "cursor_y - (window_h * 0.5)" }
        }
    },

    -- Picture-in-picture
    {
        name  = "picture-in-picture",
        match = { title = "^([Pp]icture[-\\s]?[Ii]n[-\\s]?[Pp]icture)(.*)$" },
        roles = { "dialog" },
        size  = wr.scaled(0.25, 0.25),
        extra = { keep_aspect_ratio = true, pin = true },
    },

    -- Cheetsheet
    {
        name  = "Cheetsheet",
        match = { class = "^[kK]eybinds-[pP]opup$", title = "^[kK]eybinds" },
        roles = { "dialog" },
        size  = wr.monitor(0.55, 0.67),
    },

})
