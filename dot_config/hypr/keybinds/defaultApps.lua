local vars            = require("vars")
local bind            = require("lib.bind")
local dbnc            = require("lib.debounce")

local mod             = vars.mainMod
local terminal        = "kitty"
local backup_terminal = "alacritty"
local editor          = "code"
local browser         = vars.scripts .. "/browser-launcher.sh"
local file_manager    = "thunar"

local binds           = {
    { mod .. " + X",         dbnc.exec_cmd(terminal),        "Kitty" },
    { mod .. " + SHIFT + X", dbnc.exec_cmd(backup_terminal), "Alacritty" },
    { mod .. " + C",         dbnc.exec_cmd(editor),          "Code editor" },
    { mod .. " + B",         dbnc.exec_cmd(browser),         "Browser" },
    { mod .. " + E",         dbnc.exec_cmd(file_manager),    "File manager" },
}

bind.all(binds)
