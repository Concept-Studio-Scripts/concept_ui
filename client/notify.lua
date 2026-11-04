-- Notifications and the interaction prompt.

local textUI = { open = false, text = nil, key = nil, position = nil }

local function playSound(kind)
    local s = Config.Sound
    if not s or not s.enabled then return end
    local pick = (kind == 'error' and s.error) or s.default
    if pick and pick.name then
        PlaySoundFrontend(-1, pick.name, pick.set or 'HUD_FRONTEND_DEFAULT_SOUNDSET', true)
    end
end

--- Notify({ title, description, type, duration, position, icon, iconColor, id })
--- Notify(message, type, duration) / Notify(title, message, type, duration)
---@return string|nil id
function CUI.Notify(a, b, c, d)
    local n = CUI.Build(a, b, c, d, { duration = Config.Duration, position = CUI.GetLayout().notify })
    if not n then return nil end
    if not CUI.IsHidden() then playSound(n.type) end
    CUI.Send({ action = 'notify', data = n })
    return n.id
end
exports('Notify', CUI.Notify)

-- Only the server can send this to a client (see server/main.lua).
RegisterNetEvent('concept_ui:notify', function(a, b, c, d)
    CUI.Notify(a, b, c, d)
end)

-- Interaction prompt -------------------------------------------------------

--- ShowTextUI('[E] Open door') or ShowTextUI('Open door', { key = 'E', position = 'right-center', color = '#e11d48' })
---@param text string
---@param opts table|nil
function CUI.ShowTextUI(text, opts)
    opts = type(opts) == 'table' and opts or {}
    local key, label = CUI.SplitKey(text)
    key = opts.key and tostring(opts.key):sub(1, 12) or key
    local position = opts.position and CUI.Place('textui', opts.position) or nil
    -- called every frame by many scripts: only talk to the page when something changed
    if textUI.open and textUI.text == text and textUI.key == key and textUI.position == position then return end
    textUI.open, textUI.text, textUI.key, textUI.position = true, text, key, position
    CUI.Send({
        action = 'textui',
        show = true,
        key = key,
        text = label,
        position = position,
        color = type(opts.color) == 'string' and opts.color or nil,
    })
end
exports('ShowTextUI', CUI.ShowTextUI)

function CUI.HideTextUI()
    if not textUI.open then return end
    textUI.open, textUI.text, textUI.key, textUI.position = false, nil, nil, nil
    CUI.Send({ action = 'textui', show = false })
end
exports('HideTextUI', CUI.HideTextUI)

---@return boolean open
---@return string|nil text
exports('IsTextUIOpen', function()
    return textUI.open, textUI.text
end)
