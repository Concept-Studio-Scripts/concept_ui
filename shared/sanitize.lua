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
    menu = { 'top-left', 'top-right', 'bottom-left', 'bottom-right' },
}
-- ox_lib / other UI libraries' names for the same places
local LAYOUT_ALIASES = {
    ['top-center'] = 'top',
    ['bottom-center'] = 'bottom',
    ['center'] = 'middle',
}

local MAX_TEXT = 400

-- Cut a string to at most max characters (not bytes), never inside a UTF-8 sequence.
-- Broken bytes become U+FFFD, so the result is always valid UTF-8. Pure Lua, no utf8 lib needed.
local REPL = '\239\191\189'

local function seqLen(s, i, n)
    local c = s:byte(i)
    local len, lo, hi = 1, 0x80, 0xBF
    if c < 0x80 then return 1
    elseif c >= 0xC2 and c <= 0xDF then len = 2
    elseif c >= 0xE0 and c <= 0xEF then
        len = 3
        if c == 0xE0 then lo = 0xA0 elseif c == 0xED then hi = 0x9F end
    elseif c >= 0xF0 and c <= 0xF4 then
        len = 4
        if c == 0xF0 then lo = 0x90 elseif c == 0xF4 then hi = 0x8F end
    else return nil end
    if i + len - 1 > n then return nil end
    local b = s:byte(i + 1)
    if b < lo or b > hi then return nil end
    for k = i + 2, i + len - 1 do
        b = s:byte(k)
        if b < 0x80 or b > 0xBF then return nil end
    end
    return len
end

---@param s any
---@param max integer characters
---@param ellipsis? boolean add "…" when something was cut
---@return string
function CUI.Cut(s, max, ellipsis)
    s = tostring(s)
    local n = #s
    -- bytes past 4 per character can never be kept, so skip them up front
    if n > max * 4 + 4 then s = s:sub(1, max * 4 + 4); n = #s end
    local out, count, i = {}, 0, 1
    local limit = (ellipsis and max > 1) and max - 1 or max
    local keepEnd
    while i <= n do
        if count == limit and not keepEnd then keepEnd = #out end
        if count == max then break end
        local len = seqLen(s, i, n)
        out[#out + 1] = len and s:sub(i, i + len - 1) or REPL
        i = i + (len or 1)
        count = count + 1
    end
    if i > n then return table.concat(out) end
    if ellipsis and max > 1 then return table.concat(out, '', 1, keepEnd or #out) .. '\226\128\166' end
    return table.concat(out)
end

--- Number of characters in a string (broken bytes count as one each).
function CUI.Len(s)
    s = tostring(s)
    local n, i, count = #s, 1, 0
    while i <= n do
        i = i + (seqLen(s, i, n) or 1)
        count = count + 1
    end
    return count
end

local cut = CUI.Cut

local function text(v)
    if v == nil then return nil end
    v = tostring(v)
    if v == '' then return nil end
    v = cut(v, MAX_TEXT)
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
---@param part 'notify'|'textui'|'progress'|'circle'|'context'|'skill'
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
    local icon = data.icon
    if type(icon) == 'table' then icon = icon[2] end -- ox_lib's { prefix, name }
    local n = {
        id = text(data.id),
        title = text(data.title),
        message = text(data.description or data.message or data.text),
        type = CUI.Type(data.type),
        duration = CUI.Duration(data.duration or data.length or data.time, defaults.duration),
        position = CUI.Place('notify', data.position, defaults.position),
        icon = type(icon) == 'string' and icon:sub(1, 48) or nil,
        color = type(color) == 'string' and color:sub(1, 32) or nil,
        anim = CUI.IconAnimation(data.iconAnimation),
        showDuration = data.showDuration ~= false,
    }
    if not n.title and not n.message then return nil end
    return n
end

local ICON_ANIMATIONS = {
    spin = true, spinPulse = true, spinReverse = true, pulse = true, beat = true,
    fade = true, beatFade = true, bounce = true, shake = true,
}

--- ox_lib's iconAnimation names, or nil.
function CUI.IconAnimation(a)
    return ICON_ANIMATIONS[a] and a or nil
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

-- input dialog

local INPUT_TYPES = {
    input = true, number = true, checkbox = true, select = true, slider = true, ['multi-select'] = true,
    date = true, ['date-range'] = true, time = true, textarea = true, color = true,
}
local INPUT_SIZES = { xs = true, sm = true, md = true, lg = true, xl = true }
local MAX_ROWS, MAX_OPTIONS = 32, 100

local function finite(v)
    v = tonumber(v)
    if v and v == v and v ~= math.huge and v ~= -math.huge then return v end
    return nil
end

local function short(v, max)
    if v == nil then return nil end
    v = tostring(v)
    if v == '' then return nil end
    return cut(v, max)
end

local function optionValue(v)
    if type(v) == 'number' then return v end
    return cut(v, 120)
end

local function inputOptions(list)
    if type(list) ~= 'table' then return nil end
    local out = {}
    for i = 1, math.min(#list, MAX_OPTIONS) do
        local o = list[i]
        if type(o) == 'table' and o.value ~= nil then
            out[#out + 1] = { value = optionValue(o.value), label = short(o.label, 120) or cut(o.value, 120) }
        elseif type(o) == 'string' or type(o) == 'number' then
            out[#out + 1] = { value = optionValue(o), label = cut(o, 120) }
        end
    end
    return out
end

local function defaultValue(v)
    local t = type(v)
    if t == 'string' then return cut(v, 2000) end
    if t == 'number' then return finite(v) end
    if t == 'boolean' then return v end
    if t == 'table' then
        local out = {}
        for i = 1, math.min(#v, MAX_OPTIONS) do
            local x = v[i]
            if type(x) == 'string' or type(x) == 'number' then out[#out + 1] = x end
        end
        return out
    end
    return nil
end

--- ox_lib inputDialog rows -> clean rows for the page. Plain strings become text inputs.
--- Every row is kept (bad ones turn into a plain text input) so values keep their index.
---@param rows any
---@return table
function CUI.InputRows(rows)
    local out = {}
    if type(rows) ~= 'table' then return out end
    for i = 1, math.min(#rows, MAX_ROWS) do
        local r = rows[i]
        if type(r) ~= 'table' then r = { label = r } end
        local icon = r.icon
        if type(icon) == 'table' then icon = icon[2] end -- ox_lib's { prefix, name }
        out[i] = {
            type = INPUT_TYPES[r.type] and r.type or 'input',
            label = short(r.label, 80),
            description = short(r.description, 240),
            placeholder = short(r.placeholder, 80),
            icon = type(icon) == 'string' and icon:sub(1, 64) or nil,
            iconColor = type(r.iconColor) == 'string' and r.iconColor:sub(1, 32) or nil,
            default = defaultValue(r.default),
            checked = r.checked == true,
            disabled = r.disabled == true,
            required = r.required == true,
            password = r.password == true,
            min = finite(r.min),
            max = finite(r.max),
            step = finite(r.step),
            minLength = finite(r.minLength),
            maxLength = finite(r.maxLength),
            autosize = r.autosize == true,
            options = inputOptions(r.options),
            clearable = r.clearable == true,
            searchable = r.searchable == true,
            maxSelectedValues = finite(r.maxSelectedValues),
            returnString = r.returnString == true,
            format = short(r.format, 32),
        }
    end
    return out
end

--- ox_lib inputDialog options -> { allowCancel, size }.
---@param o any
---@return table
function CUI.InputOptions(o)
    o = type(o) == 'table' and o or {}
    return { allowCancel = o.allowCancel ~= false, size = INPUT_SIZES[o.size] and o.size or 'md' }
end

-- text

local function deepMerge(base, top)
    local out = {}
    if type(base) == 'table' then for k, v in pairs(base) do out[k] = v end end
    if type(top) == 'table' then
        for k, v in pairs(top) do
            if type(v) == 'table' and type(out[k]) == 'table' then out[k] = deepMerge(out[k], v)
            elseif type(v) == 'string' or type(v) == 'table' then out[k] = v end
        end
    end
    return out
end

--- English, then the chosen language, then Config.Text: every word always has a value.
---@param locales table|nil CUI.Locales
---@param lang string|nil Config.Locale
---@param overrides table|nil Config.Text
---@return table
function CUI.ResolveText(locales, lang, overrides)
    locales = type(locales) == 'table' and locales or {}
    local out = deepMerge(locales.en, locales[lang])
    return deepMerge(out, overrides)
end

-- theme

-- Panel colour, opacity and corners of each theme. Same table as THEMES in web/js/core.js
-- (test/core.test.mjs checks they match).
CUI.THEME_LOOK = {
    default = { bg = { 16, 18, 22 }, opacity = 0.95, radius = 6 },
    midnight = { bg = { 0, 0, 0 }, opacity = 0.92, radius = 0 },
    light = { bg = { 255, 255, 255 }, opacity = 0.97, radius = 12 },
}
CUI.THEME_PRESETS = { 'default', 'midnight', 'light' }
local PRESETS = {}
for _, p in ipairs(CUI.THEME_PRESETS) do PRESETS[p] = true end

local function hex(v)
    if type(v) ~= 'string' then return nil end
    v = v:match('^%s*(#%x%x%x%x%x%x)%s*$') or v:match('^%s*(#%x%x%x)%s*$')
    return v and v:lower() or nil
end

local function clamp(v, lo, hi)
    v = finite(v)
    if not v then return nil end
    return math.max(lo, math.min(hi, v))
end

--- Any theme input -> { preset, accent, background, opacity, radius, scale }. A string is a preset name.
--- Missing or bad values are nil, so the preset's own look shows through.
---@param t any
---@return table
function CUI.Theme(t)
    if type(t) == 'string' then t = { preset = t } end
    if type(t) ~= 'table' then t = {} end
    return {
        preset = PRESETS[t.preset] and t.preset or 'default',
        accent = hex(t.accent),
        background = hex(t.background),
        opacity = clamp(t.opacity, 0.3, 1),
        radius = clamp(t.radius, 0, 20),
        scale = clamp(t.scale, 0.6, 2),
    }
end

--- Only the theme values `t` sets, cleaned: a player's own look on top of the server's.
--- Values it leaves out keep following the server.
---@return table
function CUI.ThemeOverrides(t)
    if type(t) == 'string' then t = { preset = t } end
    if type(t) ~= 'table' then return {} end
    local full, out = CUI.Theme(t), {}
    for _, k in ipairs({ 'preset', 'accent', 'background', 'opacity', 'radius', 'scale' }) do
        if t[k] ~= nil and full[k] ~= nil then out[k] = full[k] end
    end
    return out
end

local function round2(v) return math.floor(v * 100 + 0.5) / 100 end

--- A theme's panel colours and corners as CSS values: { bg, bg2, radius, light }.
--- Same result as CNCore.themePanel in web/js/core.js.
---@param t table|nil a theme from CUI.Theme
---@return table
function CUI.ThemePanel(t)
    t = t or {}
    local look = CUI.THEME_LOOK[t.preset] or CUI.THEME_LOOK.default
    local r, g, b = look.bg[1], look.bg[2], look.bg[3]
    local h = type(t.background) == 'string' and t.background:match('^#(%x+)$')
    if h and #h == 3 then h = h:gsub('.', '%0%0') end
    if h and #h == 6 then r, g, b = tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16) end
    local op = (t.opacity and t.opacity > 0) and math.max(0.3, math.min(1, t.opacity)) or look.opacity
    -- light: dark text reads better on it than white (luminance above 0.179), as in web/js/core.js.
    -- Judged on what the player sees: the panel over a dark game scene at its opacity.
    local function lin(v) v = v / 255 return v <= 0.03928 and v / 12.92 or ((v + 0.055) / 1.055) ^ 2.4 end
    local function seen(v, s) return v * op + s * (1 - op) end
    local light = 0.2126 * lin(seen(r, 24)) + 0.7152 * lin(seen(g, 26)) + 0.0722 * lin(seen(b, 30)) > 0.179
    local function lift(v) return math.floor((light and v * 0.95 or v + (255 - v) * 0.07) + 0.5) end
    return {
        bg = ('rgba(%d, %d, %d, %g)'):format(r, g, b, round2(op)),
        bg2 = ('rgba(%d, %d, %d, %g)'):format(lift(r), lift(g), lift(b), round2(math.min(1, op + 0.03))),
        radius = t.radius and math.max(0, math.min(20, t.radius)) or look.radius,
        light = light,
    }
end

--- Two themes on top of each other: values set in `top` win.
function CUI.MergeTheme(base, top)
    local out = CUI.Theme(base)
    if type(top) ~= 'table' then return out end
    local t = CUI.Theme(top)
    if top.preset ~= nil then out.preset = t.preset end
    for _, k in ipairs({ 'accent', 'background', 'opacity', 'radius', 'scale' }) do
        if t[k] ~= nil then out[k] = t[k] end
    end
    return out
end

if Config then CUI.Text = CUI.ResolveText(CUI.Locales, Config.Locale, Config.Text) end

return CUI
