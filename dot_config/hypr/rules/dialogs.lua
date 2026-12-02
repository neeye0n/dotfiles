local winRules = require("lib.windowrules")

local rgx = {
    thunarModals = {
        class = "^(.*[Tt]hunar.*)$",
        title = "^(.*([Rr]ename|[Cc]onfirm|[Pp]roperties|[Pp]ermissions|File Operation Progress).*)$",
    },
    desktopPortal = { class = "^.*(xdg-desktop-portal).*$" },
    picture_in_picture = { title = "^([Pp]icture[-\\s]?[Ii]n[-\\s]?[Pp]icture)(.*)$" }
}

winRules.opaque({ rgx.desktopPortal, rgx.thunarModals })

winRules.dialog(
    rgx.desktopPortal,
    "max(monitor_w, monitor_h)*0.40",
    "min(monitor_w, monitor_h)*0.45"
)
winRules.dialog(rgx.thunarModals)

winRules.dialog(
    rgx.picture_in_picture,
    "max(monitor_w, monitor_h)*0.25",
    "min(monitor_w, monitor_h)*0.25",
    {
        keep_aspect_ratio = true,
        pin = true
    })
