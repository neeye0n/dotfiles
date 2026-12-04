local vars                = require("vars")
local bind                = require("lib.bind")

local mod                 = vars.mainMod
local noct                = vars.noctalia

local ss_filename_pattern = "screenshot-%Y%m%d-%H%M%S"
local screenshot_dir      = vars.home .. "/Pictures/Screenshots"
local save_flags          = ("--filename-pattern %s --directory %s"):format(ss_filename_pattern, screenshot_dir)
local annotator           = ("%s/annotator.sh %s"):format(vars.scripts, screenshot_dir)
local screen_recorder     = noct .. "plugin noctalia/screen_recorder:service all toggle "

local binds               = {
    -- Screenshots (clipboard)
    { "PRINT",                          hl.dsp.exec_cmd(noct .. "screenshot-fullscreen --no-save-to-file --copy-to-clipboard"), "Screenshot monitor to clipboard" },
    { "SHIFT + PRINT",                  hl.dsp.exec_cmd(noct .. "screenshot-window --no-save-to-file --copy-to-clipboard"),     "Screenshot window to clipboard" },

    -- Screenshots (save to file)
    { mod .. " + PRINT",                hl.dsp.exec_cmd(noct .. "screenshot-fullscreen " .. save_flags),                        "Screenshot monitor" },
    { mod .. " + SHIFT + PRINT",        hl.dsp.exec_cmd(noct .. "screenshot-window --copy-to-clipboard " .. save_flags),        "Screenshot window" },
    { mod .. " + A",                    hl.dsp.exec_cmd(annotator),                                                             "Regional screenshot annotate" },

    -- Screen recording
    { mod .. " + CTRL + PRINT",         hl.dsp.exec_cmd(screen_recorder .. "focused"),                                          "Screenrecord focused workspace" },
    { mod .. " + CTRL + SHIFT + PRINT", hl.dsp.exec_cmd(screen_recorder .. "portal"),                                           "Window-record" },
    { mod .. " + CTRL + A",             hl.dsp.exec_cmd(screen_recorder .. "region"),                                           "Regional screenrecord" },
}

bind.all(binds)
