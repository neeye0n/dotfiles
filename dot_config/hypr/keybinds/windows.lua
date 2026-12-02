local vars  = require("vars")
local bind  = require("lib.bind")

local mod   = vars.mainMod

local binds = {
    -- Window state
    { "ALT + F4",                       hl.dsp.window.close(),                                               "Close window" },
    { mod .. " + W",                    hl.dsp.window.float({ action = "toggle" }),                          "Toggle floating" },
    { mod .. " + F",                    hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }), "Toggle fullscreen" },
    { "ALT + tab",                      hl.dsp.window.cycle_next(),                                          "Cycle windows" },

    -- Resize
    { mod .. " + SHIFT + right",        hl.dsp.window.resize({ x = 30, y = 0, relative = true }),            "Resize window right" },
    { mod .. " + SHIFT + left",         hl.dsp.window.resize({ x = -30, y = 0, relative = true }),           "Resize window left" },
    { mod .. " + SHIFT + up",           hl.dsp.window.resize({ x = 0, y = -30, relative = true }),           "Resize window up" },
    { mod .. " + SHIFT + down",         hl.dsp.window.resize({ x = 0, y = 30, relative = true }),            "Resize window down" },

    -- Move / swap direction
    { mod .. " + SHIFT + CTRL + left",  hl.dsp.window.move({ direction = "left" }),                          "Move or swap window left" },
    { mod .. " + SHIFT + CTRL + right", hl.dsp.window.move({ direction = "right" }),                         "Move or swap window right" },
    { mod .. " + SHIFT + CTRL + up",    hl.dsp.window.move({ direction = "up" }),                            "Move or swap window up" },
    { mod .. " + SHIFT + CTRL + down",  hl.dsp.window.move({ direction = "down" }),                          "Move or swap window down" },

    -- Move to relative workspace
    { mod .. " + CTRL + ALT + right",   hl.dsp.window.move({ workspace = "r+1" }),                           "Move to next workspace" },
    { mod .. " + CTRL + ALT + left",    hl.dsp.window.move({ workspace = "r-1" }),                           "Move to previous workspace" },

    -- Move window to workspace 1–10
    { mod .. " + SHIFT + 1",            hl.dsp.window.move({ workspace = 1 }),                               "Move to workspace 1" },
    { mod .. " + SHIFT + 2",            hl.dsp.window.move({ workspace = 2 }),                               "Move to workspace 2" },
    { mod .. " + SHIFT + 3",            hl.dsp.window.move({ workspace = 3 }),                               "Move to workspace 3" },
    { mod .. " + SHIFT + 4",            hl.dsp.window.move({ workspace = 4 }),                               "Move to workspace 4" },
    { mod .. " + SHIFT + 5",            hl.dsp.window.move({ workspace = 5 }),                               "Move to workspace 5" },
    { mod .. " + SHIFT + 6",            hl.dsp.window.move({ workspace = 6 }),                               "Move to workspace 6" },
    { mod .. " + SHIFT + 7",            hl.dsp.window.move({ workspace = 7 }),                               "Move to workspace 7" },
    { mod .. " + SHIFT + 8",            hl.dsp.window.move({ workspace = 8 }),                               "Move to workspace 8" },
    { mod .. " + SHIFT + 9",            hl.dsp.window.move({ workspace = 9 }),                               "Move to workspace 9" },
    { mod .. " + SHIFT + 0",            hl.dsp.window.move({ workspace = 10 }),                              "Move to workspace 10" },

    -- Drag and resize via mouse
    { mod .. " + mouse:272",            hl.dsp.window.drag(),                                                "Drag window",               { mouse = true } },
    -- TODO: Verify how this fires
    -- { mod .. " + mouse:273",            hl.dsp.window.resize(),                                                "Resize window",           { release = true } },
}

bind.all(binds)
