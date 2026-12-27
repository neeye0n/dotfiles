local vars       = require("vars")
local bind       = require("lib.bind")
local dbnc       = require("lib.debounce")

local mod        = vars.mainMod
local windowkill = vars.scripts .. "/killwindow.sh"

local binds      = {
    -- Window state
    { "ALT + F4",           hl.dsp.window.close(),                                                "Close window" },
    { mod .. " + W",        hl.dsp.window.float({ action = "toggle" }),                           "Toggle floating" },
    { mod .. " + F",        hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }),  "Toggle maximized" },
    { mod .. "+ SHIFT + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }), "Toggle fullscreen" },
    { "ALT + tab", function()
        hl.dispatch(hl.dsp.window.cycle_next())
        hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top" }))
    end, "Cycle windows" },

    -- Resize
    { mod .. " + SHIFT + right",        hl.dsp.window.resize({ x = 30, y = 0, relative = true }),  "Resize window right" },
    { mod .. " + SHIFT + left",         hl.dsp.window.resize({ x = -30, y = 0, relative = true }), "Resize window left" },
    { mod .. " + SHIFT + up",           hl.dsp.window.resize({ x = 0, y = -30, relative = true }), "Resize window up" },
    { mod .. " + SHIFT + down",         hl.dsp.window.resize({ x = 0, y = 30, relative = true }),  "Resize window down" },

    -- Move / swap direction
    { mod .. " + SHIFT + CTRL + left",  hl.dsp.window.move({ direction = "left" }),                "Move or swap window left" },
    { mod .. " + SHIFT + CTRL + right", hl.dsp.window.move({ direction = "right" }),               "Move or swap window right" },
    { mod .. " + SHIFT + CTRL + up",    hl.dsp.window.move({ direction = "up" }),                  "Move or swap window up" },
    { mod .. " + SHIFT + CTRL + down",  hl.dsp.window.move({ direction = "down" }),                "Move or swap window down" },

    -- Move to relative workspace
    { mod .. " + CTRL + ALT + right",   hl.dsp.window.move({ workspace = "r+1" }),                 "Move to next workspace" },
    { mod .. " + CTRL + ALT + left",    hl.dsp.window.move({ workspace = "r-1" }),                 "Move to previous workspace" },

    -- Drag and resize via mouse
    { mod .. " + mouse:272",            hl.dsp.window.drag(),                                      "Drag window",               { mouse = true } },
    -- TODO: Verify how this fires
    -- { mod .. " + mouse:273",            hl.dsp.window.resize(),                                          "Resize window",           { release = true } },

    -- Terminate Active Window
    { mod .. " + mouse:274",            dbnc.exec_cmd(windowkill),                                 "Teminate Window" }
}

-- Move window to workspace 1–10;
for i = 1, 10 do
    local key = ("%s + SHIFT + %d"):format(mod, i % 10)
    table.insert(binds, {
        key,
        hl.dsp.window.move({ workspace = i }),
        "Move window to workspace " .. i
    })
end

bind.all(binds)
