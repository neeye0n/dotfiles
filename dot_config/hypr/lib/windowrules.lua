local vars = require("vars")

local M = {}

-- ---------------------------------------------------------------------------
-- Types
-- ---------------------------------------------------------------------------

--- Name of a role defined in the `roles` table below.
--- @alias WindowRole "opaque"|"popup"|"dialog"|"maximized"|"dimmed"

--- Width and height as expression strings or pixel values, e.g. { "monitor_w*0.5", 600 }.
--- @alias WindowSize (string|number)[]

--- One app entry, turned into exactly one named window rule.
--- @class AppEntry
--- @field name string Unique id, used for the rule name ("app-<name>").
--- @field match table Hyprland match table. All fields must match (they are ANDed).
--- @field roles? WindowRole[] Roles applied in order. Later roles win on conflicting keys.
--- @field size? WindowSize { width, height }. Omit to let the app pick its own size.
--- @field extra? table Raw rule properties, applied last so they override roles.

-- ---------------------------------------------------------------------------
-- Roles: the ONLY place that defines what each kind of window gets.
-- A role is just a table of window-rule properties.
-- ---------------------------------------------------------------------------

--- @type table<WindowRole, table>
local roles = {
    opaque    = { opaque = true },
    popup     = { float = true, center = 1, focus_on_activate = true },
    dialog    = { float = true, focus_on_activate = true, border_size = vars.default_border_size + 1 },
    dimmed    = { dim_around = true },
    maximized = { maximize = true },
}

-- ---------------------------------------------------------------------------
-- Known keys. Typos in `match` / `extra` fail at reload instead of silently
-- doing nothing. Seeded from the keys your config already uses: extend as
-- needed when you use a new one.
-- ---------------------------------------------------------------------------

--- Turns a list of strings into a lookup set.
--- @param list string[]
--- @return table<string, boolean>
local function set(list)
    local s = {}
    for _, k in ipairs(list) do s[k] = true end
    return s
end

--- Keys accepted in an entry's `match` table.
local MATCH_KEYS = set {
    "class", "initial_class", "title", "xwayland", "float", "fullscreen",
    "pin", "fullscreen_state_internal",
    "initial_title", "fullscreen_state_client", "tag", "xdg_tag", "focus",
    "group", "modal", "workspace", "content",
}

--- Keys accepted in an entry's `extra` table.
local EXTRA_KEYS = set {
    "keep_aspect_ratio", "pin", "no_focus", "idle_inhibit", "render_unfocused",
    "float", "center", "size", "opacity", "no_blur", "border_size", "maximize",
    "tile", "move", "opaque", "force_rgbx", "no_anim", "no_dim", "dim_around",
    "decorate", "focus_on_activate", "no_follow_mouse", "immediate",
    "nearest_neighbor", "no_vrr", "no_xdg_drags", "confine_pointer", "workspace",
}

--- Raises an error if `tbl` contains a key that is not in `allowed`.
--- @param tbl table Table to validate.
--- @param allowed table<string, boolean> Lookup set of valid keys.
--- @param what string Label for the error message ("match" or "extra").
--- @param app string Entry name, for the error message.
local function check_keys(tbl, allowed, what, app)
    for k in pairs(tbl) do
        if not allowed[k] then
            error(("windowrules: unknown %s key '%s' in '%s'"):format(what, tostring(k), app), 0)
        end
    end
end

-- ---------------------------------------------------------------------------
-- Size helpers. Both return { width, height } as expression strings.
-- ---------------------------------------------------------------------------

--- Orientation-independent size: width = long edge * wf, height = short edge * hf.
--- Gives the same shape on a landscape or a rotated portrait monitor.
--- @param wf number Fraction of the monitor's long edge, e.g. 0.34.
--- @param hf number Fraction of the monitor's short edge, e.g. 0.40.
--- @return string[] size { width, height } expression strings.
function M.scaled(wf, hf)
    return {
        ("max(monitor_w, monitor_h)*%s"):format(wf),
        ("min(monitor_w, monitor_h)*%s"):format(hf),
    }
end

--- Plain monitor-relative size: width = monitor_w * wf, height = monitor_h * hf.
--- Follows the monitor's orientation, unlike `scaled`.
--- @param wf number Fraction of monitor width, e.g. 0.70.
--- @param hf number Fraction of monitor height, e.g. 0.70.
--- @return string[] size { width, height } expression strings.
function M.monitor(wf, hf)
    return {
        ("monitor_w*%s"):format(wf),
        ("monitor_h*%s"):format(hf),
    }
end

--- Converts every size component to a string, matching what the rule API received before.
--- @param size WindowSize
--- @return string[]
local function size_strings(size)
    return { tostring(size[1]), tostring(size[2]) }
end

-- ---------------------------------------------------------------------------
-- Apply
-- ---------------------------------------------------------------------------

--- Applies one app entry as a single named window rule.
--- Roles are merged in order, then `size`, then `extra` (so `extra` wins).
--- Raises an error on a missing name/match, an unknown role, or an unknown
--- key in `match` or `extra`.
--- @param app AppEntry
function M.apply(app)
    assert(app.name, "windowrules: entry is missing `name`")
    assert(app.match, "windowrules: entry '" .. app.name .. "' is missing `match`")

    check_keys(app.match, MATCH_KEYS, "match", app.name)
    check_keys(app.extra or {}, EXTRA_KEYS, "extra", app.name)

    --- Rule values are strings, booleans, numbers and tables, so don't let
    --- LuaLS infer the type from the first two fields.
    --- @type table<string, any>
    local rule = { name = "app-" .. app.name, match = app.match }

    for _, role in ipairs(app.roles or {}) do
        local props = roles[role]
        if not props then
            error(("windowrules: unknown role '%s' in '%s'"):format(tostring(role), app.name), 0)
        end
        for k, v in pairs(props) do rule[k] = v end
    end

    if app.size then rule.size = size_strings(app.size) end
    for k, v in pairs(app.extra or {}) do rule[k] = v end

    hl.window_rule(rule)
end

--- Applies a list of entries in order, one rule each.
--- Raises an error if two entries in the same list share a name.
--- Name uniqueness is only checked within one call, not across files.
--- @param apps AppEntry[]
function M.apply_all(apps)
    local seen = {}
    for _, app in ipairs(apps) do
        if app.name and seen[app.name] then
            error("windowrules: duplicate name '" .. app.name .. "'", 0)
        end
        if app.name then seen[app.name] = true end
        M.apply(app)
    end
end

return M
