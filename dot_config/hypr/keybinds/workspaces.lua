local vars      = require("vars")
local bind      = require("lib.bind")
local dbnc      = require("lib.debounce")

local mod       = vars.mainMod
local workspace = vars.scripts .. "/workspace.sh"

local ws_state  = dbnc.shared()
local ws_delay  = 100

-- Workspaces 1–10 (isolated per key, default delay)
for i = 1, 10 do
    local key = ("%s + %d"):format(mod, i % 10)
    hl.bind(key, dbnc.focus({ workspace = i }, ws_delay, ws_state), { description = "Workspace " .. i })
end

-- Navigation & scrolling (shared cooldown)
local binds = {
    { mod .. " + CTRL + right", dbnc.exec_cmd(workspace .. " next", ws_delay, ws_state), "Next workspace" },
    { mod .. " + CTRL + left",  dbnc.exec_cmd(workspace .. " prev", ws_delay, ws_state), "Previous workspace" },
    { mod .. " + TAB",          dbnc.exec_cmd(workspace .. " next", ws_delay, ws_state), "Workspace tabbing" },
    { mod .. " + CTRL + down",  dbnc.focus({ workspace = "empty" }, ws_delay, ws_state), "Open empty workspace" },
    { mod .. " + mouse_down",   dbnc.focus({ workspace = "e+1" }, ws_delay, ws_state),   "Scroll to next workspace" },
    { mod .. " + mouse_up",     dbnc.focus({ workspace = "e-1" }, ws_delay, ws_state),   "Scroll to previous workspace" },
}

bind.all(binds)
