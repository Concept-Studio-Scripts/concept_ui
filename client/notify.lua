-- Notifications and the interaction prompt.

local textUI = { open = false, text = nil, key = nil, position = nil }

--- Notify({ title, description, type, duration, position, icon, iconColor, id })
--- Notify(message, type, duration) / Notify(title, message, type, duration)
---@return string|nil id
function CUI.Notify(a, b, c, d)
    local n = CUI.Build(a, b, c, d, { duration = Config.Duration, position = CUI.GetLayout().notify })
    if not n then return nil end
    CUI.Send({ action = 'notify', data = n })
    return n.id
end
exports('Notify', CUI.Notify)

-- Only the server can send this to a client (see server/main.lua).
RegisterNetEvent('concept_ui:notify', function(a, b, c, d)
    CUI.Notify(a, b, c, d)
end)

-- interaction prompt

--- ShowTextUI('[E] Open door') or ShowTextUI('Open door', { key = 'E', position = 'right-center', color = '#e11d48' })
--- More keys in one prompt: ShowTextUI('[E] Open', { keys = { { key = 'G', label = 'Lock' }, { key = 'H', label = 'Knock' } } })
---@param text string
---@param opts table|nil
function CUI.ShowTextUI(text, opts)
    opts = type(opts) == 'table' and opts or {}
    local key, label = CUI.SplitKey(text)
    key = opts.key and CUI.Cut(opts.key, 12) or key
    local position = opts.position and CUI.Place('textui', opts.position) or nil
    local icon = opts.icon
    if type(icon) == 'table' then icon = icon[2] end
    icon = type(icon) == 'string' and icon:sub(1, 64) or nil
    local iconColor = type(opts.iconColor) == 'string' and opts.iconColor or nil
    local color = type(opts.color) == 'string' and opts.color or nil
    local anim = CUI.IconAnimation(opts.iconAnimation)
    local extra, sig = nil, table.concat({ icon or '', iconColor or '', color or '', tostring(anim or ''), '' }, '\0')
    if type(opts.keys) == 'table' then
        extra = {}
        for i = 1, math.min(#opts.keys, 4) do
            local k = opts.keys[i]
            if type(k) == 'table' and k.key then
                extra[#extra + 1] = { key = CUI.Cut(k.key, 12), label = CUI.Cut(k.label or '', 60) }
                sig = sig .. extra[#extra].key .. '\0' .. extra[#extra].label .. '\0'
            end
        end
    end
    -- called every frame by many scripts: only talk to the page when something changed
    if textUI.open and textUI.text == text and textUI.key == key and textUI.position == position and textUI.sig == sig then return end
    textUI.open, textUI.text, textUI.key, textUI.position, textUI.sig = true, text, key, position, sig
    CUI.Send({
        action = 'textui',
        show = true,
        key = key,
        text = label,
        keys = extra,
        icon = icon,
        iconColor = iconColor,
        anim = anim,
        position = position,
        color = color,
    })
end
exports('ShowTextUI', CUI.ShowTextUI)

function CUI.HideTextUI()
    if not textUI.open then return end
    textUI.open, textUI.text, textUI.key, textUI.position, textUI.sig = false, nil, nil, nil, nil
    CUI.Send({ action = 'textui', show = false })
end
exports('HideTextUI', CUI.HideTextUI)

---@return boolean open
---@return string|nil text
exports('IsTextUIOpen', function()
    return textUI.open, textUI.text
end)
