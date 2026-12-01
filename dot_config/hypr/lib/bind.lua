--- Batch keybind registration helper for `{ key, handler, description, opts? }` tables.
--- Merges optional group defaults with per-bind flags before calling `hl.bind`.
---@class BindHelper
local M = {}

---@param binds table[]
---@param defaults? table
function M.all(binds, defaults)
    for _, b in ipairs(binds) do
        local opts = {}
        if defaults then
            for k, v in pairs(defaults) do opts[k] = v end
        end
        if b[4] then
            for k, v in pairs(b[4]) do opts[k] = v end
        end
        opts.description = b[3]
        hl.bind(b[1], b[2], opts)
    end
end

return M
