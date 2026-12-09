local FONT      = "monospace"   -- must be an installed monospace family
local FONT_SIZE = 18
local WIDTH     = 70            -- fixed width in characters; longer lines are cut off

local TYPE_MS   = 60
local DELETE_MS = 25
local HOLD_MS   = 2500
local GAP_MS    = 500
local BLINK_MS  = 500

local lines   = {}
local idx     = 1
local lineStart = noctalia.nowMs()
local last    = nil

math.randomseed(noctalia.nowMs() % 2147483647)

local function shuffle(t)
  for i = #t, 2, -1 do
    local j = math.random(i)
    t[i], t[j] = t[j], t[i]
  end
end

-- advance through the shuffled list; reshuffle when it runs out
local function nextIndex()
  if idx >= #lines then
    local lastLine = lines[idx]
    shuffle(lines)
    if #lines > 1 and lines[1] == lastLine then
      lines[1], lines[#lines] = lines[#lines], lines[1]   -- no back-to-back repeat
    end
    idx = 1
  else
    idx += 1
  end
end

local function ascii(s)
  return (string.gsub(s, "[\128-\255]", "?"))
end

local function combo(modmask, key)
  local parts = {}
  if bit32.band(modmask, 64) ~= 0 then table.insert(parts, "SUPER") end
  if bit32.band(modmask, 4)  ~= 0 then table.insert(parts, "CTRL") end
  if bit32.band(modmask, 8)  ~= 0 then table.insert(parts, "ALT") end
  if bit32.band(modmask, 1)  ~= 0 then table.insert(parts, "SHIFT") end
  if #key == 1 then key = string.upper(key) end
  table.insert(parts, key)
  return table.concat(parts, " + ")
end

local function loadBinds()
  local ok = noctalia.runAsync({ "hyprctl", "binds", "-j" }, function(res)
    if res.exitCode ~= 0 then
      noctalia.log("remind-keybinds: hyprctl failed: " .. tostring(res.stderr))
      return
    end
    local data, err = noctalia.json.decode(res.stdout)
    if data == nil then
      noctalia.log("remind-keybinds: json error: " .. tostring(err))
      return
    end
    local out = {}
    for _, b in ipairs(data) do
      local key = b.key or ""
      if key ~= "" then
        local action
        if b.has_description and b.description and b.description ~= "" then
          action = b.description
        else
          action = (b.dispatcher or "") .. " " .. (b.arg or "")
        end
        local line = ascii(combo(b.modmask or 0, key) .. "  ->  " .. action)
        line = string.gsub(line, "%s+$", "")
        if #line > WIDTH - 1 then line = string.sub(line, 1, WIDTH - 1) end
        table.insert(out, line)
      end
    end
    shuffle(out)
    lines = out
    idx = 1
    lineStart = noctalia.nowMs()
    noctalia.log("remind-keybinds: loaded " .. #out .. " binds")
  end)
  if not ok then noctalia.log("remind-keybinds: could not start hyprctl") end
end

local function cycleOf(line)
  return #line * TYPE_MS + HOLD_MS + #line * DELETE_MS + GAP_MS
end

noctalia.log("remind-keybinds: script loaded")
noctalia.setUpdateInterval(50)
loadBinds()

function update()
  local now = noctalia.nowMs()
  local line = lines[idx]
  local shown = 0
  local full = ""

  if line ~= nil then
    local elapsed = now - lineStart
    if elapsed > 60000 then lineStart = now; elapsed = 0 end   -- after suspend etc.
    local cyc = cycleOf(line)
    while elapsed >= cyc do
      lineStart += cyc
      nextIndex()
      line = lines[idx]
      elapsed = now - lineStart
      cyc = cycleOf(line)
    end

    full = line
    local typeTotal   = #line * TYPE_MS
    local deleteTotal = #line * DELETE_MS
    if elapsed < typeTotal then
      shown = math.floor(elapsed / TYPE_MS)
    elseif elapsed < typeTotal + HOLD_MS then
      shown = #line
    elseif elapsed < typeTotal + HOLD_MS + deleteTotal then
      shown = #line - math.floor((elapsed - typeTotal - HOLD_MS) / DELETE_MS)
    else
      shown = 0
    end
  end

  local cursorOn = (math.floor(now / BLINK_MS) % 2) == 0
  local text = string.sub(full, 1, shown) .. (cursorOn and "_" or " ")
  text = text .. string.rep(" ", math.max(0, WIDTH - #text))

  if text == last then return end
  last = text

  desktopWidget.render(ui.label({
    text = text,
    fontSize = FONT_SIZE,
    fontWeight = "bold",
    fontFamily = FONT,
    color = "primary",
  }))
end

