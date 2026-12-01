--- Leading-edge debounce wrapper for Hyprland binds.
--- Fires immediately on the first trigger and ignores subsequent calls until the delay elapses.
---@class Debounce
local M = {}

local DEFAULT_DELAY = 250

---@class DebounceState
---@field active boolean

---@return DebounceState
local function new_state()
    return { active = false }
end

local function wrap(fn, delay, shared)
    local effective_delay = (delay == nil) and DEFAULT_DELAY or delay
    if type(effective_delay) ~= "number" or effective_delay <= 0 then
        return fn
    end

    local state = shared or new_state()

    return function(...)
        if state.active then
            return
        end

        state.active = true
        fn(...)

        hl.timer(function()
            state.active = false
        end, { timeout = effective_delay, type = "oneshot" })
    end
end

--- Creates a shared debounce state across multiple binds (e.g., next/prev workspace).
---@return DebounceState
function M.shared()
    return new_state()
end

--- Wraps an `hl.dsp.*` action payload with leading-edge debounce protection.
---@param action any Return value from `hl.dsp.<command>(...)`
---@param delay? number|boolean
---@param shared? DebounceState
---@return function
function M.dsp(action, delay, shared)
    assert(action ~= nil, "debounce.dsp: expected an hl.dsp action")

    return wrap(function()
        hl.dispatch(action)
    end, delay, shared)
end

--- Shorthand to debounce an `hl.dsp.exec_cmd` command.
---@param cmd string
---@param delay? number|boolean
---@param shared? DebounceState
---@return function
function M.exec_cmd(cmd, delay, shared)
    assert(type(cmd) == "string" and cmd ~= "", "debounce.exec_cmd: expected non-empty string")

    return M.dsp(hl.dsp.exec_cmd(cmd), delay, shared)
end

--- Shorthand to debounce an `hl.dsp.focus` command.
---@param tbl table
---@param delay? number|boolean
---@param shared? DebounceState
---@return function
function M.focus(tbl, delay, shared)
    assert(type(tbl) == "table" and next(tbl) ~= nil, "debounce.focus: expected a non-empty action table")

    return M.dsp(hl.dsp.focus(tbl), delay, shared)
end

return M
