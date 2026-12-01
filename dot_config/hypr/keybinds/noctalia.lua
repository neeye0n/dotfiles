local vars      = require("vars")
local bind      = require("lib.bind")
local dbnc      = require("lib.debounce")

local mod       = vars.mainMod
local noct      = vars.noctalia
local launcher  = vars.scripts .. "/app-launcher.sh"
local ipc_delay = 100

local binds     = {
    { "SUPER_L",     dbnc.exec_cmd(launcher, ipc_delay),                   "Toggle launcher", { release = true } },
    { mod .. " + L", dbnc.exec_cmd(noct .. " session lock", ipc_delay),    "Lock screen" },
    { mod .. " + T", dbnc.exec_cmd(noct .. " settings-toggle", ipc_delay), "Toggle settings" },
}

bind.all(binds)
