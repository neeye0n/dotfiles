local vars  = require("vars")
local bind  = require("lib.bind")
local noct  = vars.noctalia

local binds = {
    { "XF86AudioPlay",        hl.dsp.exec_cmd(noct .. " media toggle"),   "Play or pause" },
    { "XF86AudioNext",        hl.dsp.exec_cmd(noct .. " media next"),     "Next track" },
    { "XF86AudioPrev",        hl.dsp.exec_cmd(noct .. " media previous"), "Previous track" },
    { "XF86AudioRaiseVolume", hl.dsp.exec_cmd(noct .. " volume-up 5%"),   "Volume up" },
    { "XF86AudioLowerVolume", hl.dsp.exec_cmd(noct .. " volume-down 5%"), "Volume down" },
    { "XF86AudioMute",        hl.dsp.exec_cmd(noct .. " volume-mute"),    "Volume mute" },

    -- Misc Controls
    -- { "XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"), "Volume up" },
    -- { "XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), "Volume down" },
    -- { "XF86AudioPlay",        hl.dsp.exec_cmd("playerctl play-pause"),                      "Play" },
    -- { "XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), "Volume mute" },
}

bind.all(binds)
