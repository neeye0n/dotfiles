local vars = require("vars")

local M = {}

local OPAQUE = "1 override 1 override 1 override"

local function extend(base, extra)
    local out = {}
    for k, v in pairs(base) do out[k] = v end
    if extra then
        for k, v in pairs(extra) do out[k] = v end
    end
    return out
end

-- Normalizes:
--   1. A single class string        -> { { class = "..." } }
--   2. A single match dictionary    -> { { class = "...", initial_class = "..." } }
--   3. A mixed list of strings/dicts -> { { class = "..." }, { class = "...", ... } }
local function normalize_matches(target)
    if type(target) == "string" then
        return { { class = target } }
    elseif type(target) == "table" and target[1] ~= nil then
        local matches = {}
        for _, entry in ipairs(target) do
            if type(entry) == "string" then
                table.insert(matches, { class = entry })
            else
                table.insert(matches, entry)
            end
        end
        return matches
    end
    return { target }
end

-- Allows calling popup(target, extra) directly when w and h are omitted,
-- as well as popup(target, w, h, extra) or popup(target, nil, nil, extra).
local function parse_size_args(w, h, extra)
    if type(w) == "table" then
        return nil, w
    end
    local size = (w and h) and { w, h } or nil
    return size, extra
end

--- Forces 100% solid opacity on one or more targets (class strings or match tables).
--- @param target string|table
function M.opaque(target)
    for _, match in ipairs(normalize_matches(target)) do
        hl.window_rule({ match = match, opacity = OPAQUE })
    end
end

--- Creates floating, centered, 100% opaque utility windows for one or more targets.
--- Omit w and h to let the application determine its own default window size.
--- @param target string|table
--- @param w? string|table Width expression/pixels, or extra table if w/h omitted.
--- @param h? string Height expression/pixels.
--- @param extra? table Optional additional window rule properties.
function M.popup(target, w, h, extra)
    local size, opts = parse_size_args(w, h, extra)
    for _, match in ipairs(normalize_matches(target)) do
        hl.window_rule(extend({
            match  = match,
            float  = true,
            center = 1,
            size   = size,
        }, opts))
    end
end

--- Creates unblurred, 100% opaque floating dialogs using native toolkit placement.
--- Omit w and h to let the application determine its own default window size.
--- @param target string|table
--- @param w? string|table Width expression/pixels, or extra table if w/h omitted.
--- @param h? string Height expression/pixels.
--- @param extra? table Optional additional window rule properties.
function M.dialog(target, w, h, extra)
    local size, opts = parse_size_args(w, h, extra)
    for _, match in ipairs(normalize_matches(target)) do
        hl.window_rule(extend({
            match       = match,
            float       = true,
            no_blur     = true,
            size        = size,
            border_size = vars.default_border_size + 1
        }, opts))
    end
end

return M
