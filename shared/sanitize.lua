-- Pure helpers shared by client and server (no natives here, so test/sanitize_spec.lua can load them).
-- Turns whatever a caller passed into clean tables the NUI can trust, and resolves the layout.

CUI = CUI or {}

local TYPES = { success = true, error = true, warning = true, info = true, primary = true }
local TYPE_ALIASES = {
    inform = 'info', information = 'info',
    danger = 'error', fail = 'error', failed = 'error', err = 'error',
    warn = 'warning',
    ok = 'success',
}

-- Valid places for each part of the UI. The first entry is the fallback.
local LAYOUT_CHOICES = {
    notify = { 'top-right', 'top-left', 'top', 'bottom-right', 'bottom-left', 'bottom', 'center-right', 'center-left' },
    textui = { 'left-center', 'right-center', 'top', 'bottom' },
    progress = { 'bottom', 'top' },
    circle = { 'middle', 'bottom' },
    context = { 'right', 'left' },
    skill = { 'bottom', 'middle' },
    chat = { 'top-left', 'middle-left', 'bottom-left' },
}
-- ox_lib / other UI libraries' names for the same places
local LAYOUT_ALIASES = {
    ['top-center'] = 'top',
    ['bottom-center'] = 'bottom',
    ['center'] = 'middle',
}

local MAX_TEXT = 400

local function text(v)
    if v == nil then return nil end
    v = tostring(v)
    if v == '' then return nil end
    if #v > MAX_TEXT then v = v:sub(1, MAX_TEXT) end
    return v
end

local function isChoice(part, value)
    for _, choice in ipairs(LAYOUT_CHOICES[part]) do
        if choice == value then return true end
    end
    return false
end

---@param t any
---@return 'success'|'error'|'warning'|'info'|'primary'
function CUI.Type(t)
    t = type(t) == 'string' and t:lower() or nil
    t = TYPE_ALIASES[t] or t
    return TYPES[t] and t or 'info'
end

--- A valid place for one part of the UI, or the fallback.
---@param part 'notify'|'textui'|'progress'|'circle'|'context'|'skill'|'chat'
---@param value any
---@param fallback string|nil
---@return string
function CUI.Place(part, value, fallback)
    local choices = LAYOUT_CHOICES[part]
    if not choices then error(('unknown layout part "%s"'):format(tostring(part)), 2) end
    if type(value) == 'string' then
        value = value:lower()
        value = LAYOUT_ALIASES[value] or value
        if isChoice(part, value) then return value end
    end
    if fallback and isChoice(part, fallback) then return fallback end
    return choices[1]
end

--- The layout in use: Config.Layout, then the HUD layout while concept_hud runs, then runtime changes.
---@param base table|nil Config.Layout
---@param hud table|false|nil Config.HudLayout
---@param hudRunning boolean
---@param overrides table|nil set at runtime through exports.concept_ui:SetLayout
---@return table
function CUI.ResolveLayout(base, hud, hudRunning, overrides)
    local out = {}
    for part in pairs(LAYOUT_CHOICES) do
        local value = base and base[part]
        if hudRunning and type(hud) == 'table' and hud[part] ~= nil then value = hud[part] end
        if overrides and overrides[part] ~= nil then value = overrides[part] end
        out[part] = CUI.Place(part, value)
    end
    return out
end

---@param d any
---@param fallback number|nil
---@return integer milliseconds, 1000-60000
function CUI.Duration(d, fallback)
    d = tonumber(d) or fallback or 5000
    if d < 1000 then d = 1000 end
    if d > 60000 then d = 60000 end
    return math.floor(d)
end

--- Normalise a notify call. Returns the table the NUI receives, or nil when there is nothing to show.
--- Accepts the ox_lib shape ({ title, description, type, duration, position, icon, id })
--- and the ESX / QB shapes (message, type, duration) / (title, message, type, duration).
---@return table|nil
function CUI.Build(a, b, c, d, defaults)
    defaults = defaults or {}
    local data
    if type(a) == 'table' then
        data = a
    elseif type(b) == 'string' and not TYPES[b:lower()] and not TYPE_ALIASES[b:lower()] then
        data = { title = a, description = b, type = c, duration = d }
    else
        data = { description = a, type = b, duration = c }
    end

    local color = data.iconColor or data.color
    local n = {
        id = text(data.id),
        title = text(data.title),
        message = text(data.description or data.message or data.text),
        type = CUI.Type(data.type),
        duration = CUI.Duration(data.duration or data.length or data.time, defaults.duration),
        position = CUI.Place('notify', data.position, defaults.position),
        icon = type(data.icon) == 'string' and data.icon:sub(1, 48) or nil,
        color = type(color) == 'string' and color:sub(1, 32) or nil,
    }
    if not n.title and not n.message then return nil end
    return n
end

--- "[E] - Open door" -> key "E", text "Open door". Plain text keeps key = nil.
---@param s any
---@return string|nil key
---@return string text
function CUI.SplitKey(s)
    s = text(s) or ''
    local key, rest = s:match('^%s*%[([^%]]+)%]%s*(.*)$')
    if key and #key <= 12 then
        -- drop a separator after the key: "-", ":" or an en dash
        rest = rest:gsub('^%-%s*', ''):gsub('^:%s*', ''):gsub('^\226\128\147%s*', '')
        return key, rest
    end
    return nil, s
end

CUI.CHAT_MODES = { fade = true, always = true, hidden = true }

return CUI
