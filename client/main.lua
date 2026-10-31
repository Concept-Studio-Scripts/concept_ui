-- NUI bridge, notifications and the interaction prompt.

local nuiReady = false
local pending = {}
local textUI = { open = false, text = nil }

function CNotifySend(msg)
    if nuiReady then
        SendNUIMessage(msg)
    else
        pending[#pending + 1] = msg
    end
end

local function uiConfig()
    return {
        action = 'config',
        accent = Config.Accent,
        colors = Config.Colors,
        maxVisible = Config.MaxVisible,
        stack = Config.Stack ~= false,
        scale = Config.Scale or 1.0,
        textUIPosition = Config.TextUIPosition,
        text = Config.Text,
        cancelKey = Config.Progress and Config.Progress.cancelKeyLabel or 'X',
    }
end

RegisterNUICallback('ready', function(_, cb)
    nuiReady = true
    SendNUIMessage(uiConfig())
    for i = 1, #pending do SendNUIMessage(pending[i]) end
    pending = {}
    cb('ok')
end)

local function playSound(kind)
    local s = Config.Sound
    if not s or not s.enabled then return end
    local pick = (kind == 'error' and s.error) or s.default
    if pick and pick.name then
        PlaySoundFrontend(-1, pick.name, pick.set or 'HUD_FRONTEND_DEFAULT_SOUNDSET', true)
    end
end

--- Show a notification.
--- Notify({ title, description, type, duration, position, icon, id })
--- Notify(message, type, duration) / Notify(title, message, type, duration)
local function Notify(a, b, c, d)
    local n = CNotify.Build(a, b, c, d, { duration = Config.Duration, position = Config.Position })
    if not n then return nil end
    playSound(n.type)
    CNotifySend({ action = 'notify', data = n })
    return n.id
end
exports('Notify', Notify)

-- Server-side notify (see server/main.lua). Only the server can send this to a client.
RegisterNetEvent('concept_notify:notify', function(a, b, c, d)
    Notify(a, b, c, d)
end)

-- Interaction prompt ---------------------------------------------------------

--- ShowTextUI('[E] Open door') or ShowTextUI('Open door', { key = 'E', position = 'right-center' })
local function ShowTextUI(text, opts)
    opts = type(opts) == 'table' and opts or {}
    local key, label = CNotify.SplitKey(text)
    key = opts.key and tostring(opts.key):sub(1, 12) or key
    if textUI.open and textUI.text == text and textUI.key == key then return end
    textUI.open, textUI.text, textUI.key = true, text, key
    CNotifySend({
        action = 'textui',
        show = true,
        key = key,
        text = label,
        position = opts.position,
        color = type(opts.color) == 'string' and opts.color or nil,
    })
end
exports('ShowTextUI', ShowTextUI)

local function HideTextUI()
    if not textUI.open then return end
    textUI.open, textUI.text, textUI.key = false, nil, nil
    CNotifySend({ action = 'textui', show = false })
end
exports('HideTextUI', HideTextUI)

exports('IsTextUIOpen', function()
    return textUI.open, textUI.text
end)

-- Demo -----------------------------------------------------------------------

if Config.Debug then
    RegisterCommand('notifytest', function()
        Notify({ title = 'Payment received', description = 'You were paid $1,250 for the delivery.', type = 'success' })
        Wait(400)
        Notify({ title = 'Inventory full', description = 'Drop something before picking this up.', type = 'error' })
        Wait(400)
        Notify({ description = 'Police are on the way.', type = 'warning' })
        Wait(400)
        Notify('New message from Lester', 'info')
        Wait(400)
        Notify('New message from Lester', 'info')
        ShowTextUI('[E] Open the garage')
        local ok = exports.concept_notify:Progress({ label = 'Picking the lock', duration = 5000, canCancel = true,
            anim = { dict = 'mp_arresting', clip = 'a_uncuff' }, disable = { move = true, combat = true } })
        HideTextUI()
        Notify({ description = ok and 'Lock picked.' or 'You stopped.', type = ok and 'success' or 'error' })
    end, false)
end
