-- NUI bridge, focus owners, notifications and the interaction prompt.

local nuiReady = false
local pending = {}
local textUI = { open = false, text = nil }

function CUISend(msg)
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
        branding = Config.Branding ~= false,
        chat = Config.Chat and {
            fadeMs = (Config.Chat.fadeSeconds or 9) * 1000,
            maxMessages = Config.Chat.maxMessages,
            position = Config.Chat.position,
        } or nil,
    }
end

RegisterNUICallback('ready', function(_, cb)
    cb({ ok = true })
    if nuiReady then return end
    nuiReady = true
    SendNUIMessage(uiConfig())
    for i = 1, #pending do SendNUIMessage(pending[i]) end
    pending = {}
end)

-- Focus --------------------------------------------------------------------
-- Several parts (chat, alert, context menu, skill check) need NUI focus. Each one
-- takes it under its own name; the cursor goes away only when the last one lets go.

local focusOwners = {}

local function applyFocus()
    local any, cursor = false, false
    for _, wantsCursor in pairs(focusOwners) do
        any = true
        if wantsCursor then cursor = true end
    end
    SetNuiFocus(any, cursor)
    SetNuiFocusKeepInput(false)
end

function CUIFocus(owner, wantsCursor)
    focusOwners[owner] = wantsCursor and true or false
    applyFocus()
end

function CUIUnfocus(owner)
    if focusOwners[owner] == nil then return end
    focusOwners[owner] = nil
    applyFocus()
end

function CUIHasFocus(owner)
    if owner then return focusOwners[owner] ~= nil end
    return next(focusOwners) ~= nil
end

AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    if next(focusOwners) then SetNuiFocus(false, false) end
end)

-- Run a function from another resource without letting its error break ours.
function CUISafeCall(fn, ...)
    if fn == nil then return end
    local args = table.pack(...)
    CreateThread(function()
        local ok, err = pcall(fn, table.unpack(args, 1, args.n))
        if not ok then print(('^1[concept_ui] callback error: %s^0'):format(err)) end
    end)
end

-- Notifications ------------------------------------------------------------

local function playSound(kind)
    local s = Config.Sound
    if not s or not s.enabled then return end
    local pick = (kind == 'error' and s.error) or s.default
    if pick and pick.name then
        PlaySoundFrontend(-1, pick.name, pick.set or 'HUD_FRONTEND_DEFAULT_SOUNDSET', true)
    end
end

--- Notify({ title, description, type, duration, position, icon, id })
--- Notify(message, type, duration) / Notify(title, message, type, duration)
function CUINotify(a, b, c, d)
    local n = CUI.Build(a, b, c, d, { duration = Config.Duration, position = Config.Position })
    if not n then return nil end
    playSound(n.type)
    CUISend({ action = 'notify', data = n })
    return n.id
end
exports('Notify', CUINotify)

-- Only the server can send this to a client (see server/main.lua).
RegisterNetEvent('concept_ui:notify', function(a, b, c, d)
    CUINotify(a, b, c, d)
end)

-- Interaction prompt -------------------------------------------------------

--- ShowTextUI('[E] Open door') or ShowTextUI('Open door', { key = 'E', position = 'right-center' })
local function ShowTextUI(text, opts)
    opts = type(opts) == 'table' and opts or {}
    local key, label = CUI.SplitKey(text)
    key = opts.key and tostring(opts.key):sub(1, 12) or key
    if textUI.open and textUI.text == text and textUI.key == key then return end
    textUI.open, textUI.text, textUI.key = true, text, key
    CUISend({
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
    CUISend({ action = 'textui', show = false })
end
exports('HideTextUI', HideTextUI)

exports('IsTextUIOpen', function()
    return textUI.open, textUI.text
end)

-- Demo -----------------------------------------------------------------------

if Config.Debug then
    RegisterCommand('uitest', function(_, args)
        local what = args[1] or 'notify'
        if what == 'notify' then
            CUINotify({ title = 'Payment received', description = 'You were paid $1,250 for the delivery.', type = 'success' })
            Wait(300)
            CUINotify({ title = 'Inventory full', description = 'Drop something before picking this up.', type = 'error' })
            Wait(300)
            CUINotify('Police are on the way.', 'warning')
            CUINotify('Police are on the way.', 'warning')
        elseif what == 'prompt' then
            ShowTextUI('[E] Open the garage')
            Wait(4000)
            HideTextUI()
        elseif what == 'progress' then
            local ok = exports.concept_ui:Progress({ label = 'Picking the lock', duration = 5000, canCancel = true,
                anim = { dict = 'mp_arresting', clip = 'a_uncuff' }, disable = { move = true, combat = true } })
            CUINotify(ok and 'Lock picked.' or 'You stopped.', ok and 'success' or 'error')
        elseif what == 'circle' then
            local ok = exports.concept_ui:ProgressCircle({ label = 'Searching', duration = 4000, canCancel = true,
                anim = { scenario = 'PROP_HUMAN_BUM_BIN' }, disable = { move = true } })
            CUINotify(ok and 'Found $40.' or 'Stopped searching.', ok and 'success' or 'error')
        elseif what == 'alert' then
            local r = exports.concept_ui:Alert({ header = 'Sell vehicle', content = 'Sell the Sultan RS for $18,500?\nThis cannot be undone.' })
            CUINotify('You chose: ' .. tostring(r), 'info')
        elseif what == 'skill' then
            local ok = exports.concept_ui:SkillCheck({ 'easy', 'medium', 'hard' }, { 'w', 'a', 's', 'd' })
            CUINotify(ok and 'Skill check passed.' or 'Skill check failed.', ok and 'success' or 'error')
        elseif what == 'context' then
            exports.concept_ui:RegisterContext({
                { id = 'cui_demo', title = 'Legion Garage', options = {
                    { title = 'Sultan RS', description = 'Plate CNCPT 01 · Fuel 82%', icon = 'car', menu = 'cui_demo_car', progress = 82, colorScheme = '#3ddc84' },
                    { title = 'Vapid Dominator', description = 'Impounded', icon = 'car', disabled = true },
                    { title = 'Garage info', description = '12 of 20 slots used', icon = 'info', readOnly = true,
                      metadata = { { label = 'Owner', value = GetPlayerName(PlayerId()) }, { label = 'Rent', value = '$250 / week' } } },
                    { title = 'Buy a slot', description = '$5,000', icon = 'fa-solid fa-sack-dollar', iconColor = '#ffb547',
                      onSelect = function() CUINotify('You bought a slot.', 'success') end },
                } },
                { id = 'cui_demo_car', title = 'Sultan RS', menu = 'cui_demo', options = {
                    { title = 'Take out', icon = 'key', onSelect = function() CUINotify('Vehicle taken out.', 'success') end },
                    { title = 'Sell', icon = 'money', iconColor = '#ff5a6a', args = { price = '18,500' }, onSelect = function(args)
                        local r = exports.concept_ui:Alert({ header = 'Sell vehicle', content = ('Sell for $%s?'):format(args.price) })
                        if r == 'confirm' then CUINotify('Sold.', 'success') end
                    end },
                } },
            })
            exports.concept_ui:ShowContext('cui_demo')
        end
    end, false)
end
