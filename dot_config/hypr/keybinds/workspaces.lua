local vars      = require("vars")
local bind      = require("lib.bind")
local dbnc      = require("lib.debounce")

local mod       = vars.mainMod
local workspace = vars.scripts .. "/workspace.sh"
local overview  = "quickshell ipc -c overview call overview toggle"

local ws_state  = dbnc.shared()
local ws_delay  = 100

-- Navigation & scrolling (shared cooldown)
local binds     = {
    { mod .. " + CTRL + right", dbnc.exec_cmd(workspace .. " next", ws_delay, ws_state), "Next workspace" },
    { mod .. " + CTRL + left",  dbnc.exec_cmd(workspace .. " prev", ws_delay, ws_state), "Previous workspace" },
    { mod .. " + TAB",          dbnc.exec_cmd(workspace .. " next", ws_delay, ws_state), "Workspace tabbing" },
    { mod .. " + CTRL + down",  dbnc.focus({ workspace = "empty" }, ws_delay, ws_state), "Open empty workspace" },
    { mod .. " + mouse_down",   dbnc.focus({ workspace = "e+1" }, ws_delay, ws_state),   "Scroll to next workspace" },
    { mod .. " + mouse_up",     dbnc.focus({ workspace = "e-1" }, ws_delay, ws_state),   "Scroll to previous workspace" },
    { mod .. " + GRAVE",        dbnc.exec_cmd(overview, ws_delay),                       "Launch Overview" },
}

-- Move to workspace 1–10;
for i = 1, 10 do
    local key = ("%s + %d"):format(mod, i % 10)
    table.insert(binds, {
        key,
        dbnc.focus({ workspace = i }, ws_delay, ws_state),
        "Move to workspace " .. i
    })
end

bind.all(binds)
