-- Turns whatever a caller passed into one clean notification table.
-- Accepts the ox_lib shape ({ title, description, type, duration, position, icon, id })
-- and the ESX / QB shape (message, type, duration).

CNotify = CNotify or {}

local TYPES = { success = true, error = true, warning = true, info = true, primary = true }
local ALIASES = {
    inform = 'info', information = 'info',
    danger = 'error', fail = 'error', failed = 'error', err = 'error',
    warn = 'warning',
    ok = 'success',
}
local POSITIONS = {
    ['top-right'] = true, ['top-left'] = true, ['top'] = true,
    ['bottom-right'] = true, ['bottom-left'] = true, ['bottom'] = true,
    ['center-right'] = true, ['center-left'] = true,
}
-- ox_lib position names
local POSITION_ALIASES = { ['top-center'] = 'top', ['bottom-center'] = 'bottom' }

local MAX_TEXT = 400

local function text(v)
    if v == nil then return nil end
    v = tostring(v)
    if v == '' then return nil end
    if #v > MAX_TEXT then v = v:sub(1, MAX_TEXT) end
    return v
end

function CNotify.Type(t)
    t = type(t) == 'string' and t:lower() or nil
    t = ALIASES[t] or t
    return TYPES[t] and t or 'info'
end

function CNotify.Position(p, fallback)
    p = type(p) == 'string' and p:lower() or nil
    p = POSITION_ALIASES[p] or p
    if POSITIONS[p] then return p end
    return fallback or 'top-right'
end

function CNotify.Duration(d, fallback)
    d = tonumber(d) or fallback or 5000
    if d < 1000 then d = 1000 end
    if d > 60000 then d = 60000 end
    return math.floor(d)
end

--- Normalise a notify call. Returns the table the NUI receives.
function CNotify.Build(a, b, c, d, defaults)
    defaults = defaults or {}
    local data
    if type(a) == 'table' then
        data = a
    else
        -- Notify(message, type, duration) or Notify(title, message, type, duration)
        if type(b) == 'string' and not TYPES[b:lower()] and not ALIASES[b:lower()] then
            data = { title = a, description = b, type = c, duration = d }
        else
            data = { description = a, type = b, duration = c }
        end
    end

    local n = {
        id = text(data.id),
        title = text(data.title),
        message = text(data.description or data.message or data.text),
        type = CNotify.Type(data.type),
        duration = CNotify.Duration(data.duration or data.length or data.time, defaults.duration),
        position = CNotify.Position(data.position, defaults.position),
        icon = type(data.icon) == 'string' and data.icon:sub(1, 32) or nil,
        color = type(data.iconColor or data.color) == 'string' and (data.iconColor or data.color):sub(1, 32) or nil,
    }
    if not n.title and not n.message then return nil end
    return n
end

--- "[E] - Open door" -> key "E", text "Open door". Plain text keeps key = nil.
function CNotify.SplitKey(s)
    s = text(s) or ''
    local key, rest = s:match('^%s*%[([^%]]+)%]%s*(.*)$')
    if key and #key <= 12 then
        -- drop a separator after the key: "-", ":" or an en dash
        rest = rest:gsub('^%-%s*', ''):gsub('^:%s*', ''):gsub('^\226\128\147%s*', '')
        return key, rest
    end
    return nil, s
end

return CNotify
