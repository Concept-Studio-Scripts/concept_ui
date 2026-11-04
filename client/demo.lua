-- Examples of every part. /cuidemo (server/demo.lua decides who may) plays them one after another;
-- with Config.Debug, /uitest <part> shows one: notify, prompt, keys, progress, circle, alert, input,
-- context, menu, radial, skill, chat.

local PARTS = {}

function PARTS.notify()
    CUI.Notify({ title = 'Payment received', description = 'You were paid $1,250 for the delivery.', type = 'success', icon = 'money' })
    Wait(300)
    CUI.Notify({ title = 'Inventory full', description = 'Drop something before picking this up.', type = 'error' })
    Wait(300)
    CUI.Notify('Police are on the way.', 'warning')
    CUI.Notify('Police are on the way.', 'warning')
end

function PARTS.prompt()
    CUI.ShowTextUI('[E] Open the garage')
    Wait(3000)
    CUI.HideTextUI()
end

function PARTS.keys()
    CUI.ShowTextUI('[E] Open', { keys = { { key = 'G', label = 'Lock' }, { key = 'H', label = 'Knock' } } })
    Wait(3000)
    CUI.HideTextUI()
end

function PARTS.progress()
    local ok = exports.concept_ui:Progress({ label = 'Picking the lock', duration = 4000, canCancel = true,
        anim = { dict = 'mp_arresting', clip = 'a_uncuff' }, disable = { move = true, combat = true } })
    CUI.Notify(ok and 'Lock picked.' or 'You stopped.', ok and 'success' or 'error')
end

function PARTS.circle()
    local ok = exports.concept_ui:ProgressCircle({ label = 'Searching', duration = 3500, canCancel = true,
        anim = { scenario = 'PROP_HUMAN_BUM_BIN' }, disable = { move = true } })
    CUI.Notify(ok and 'Found $40.' or 'Stopped searching.', ok and 'success' or 'error')
end

function PARTS.alert()
    local r = exports.concept_ui:Alert({ header = 'Sell vehicle', content = 'Sell the **Sultan RS** for $18,500?\nThis cannot be undone.' })
    CUI.Notify('You chose: ' .. tostring(r), 'info')
end

function PARTS.input()
    local r = exports.concept_ui:InputDialog('Give cash', {
        { type = 'number', label = 'Player ID', icon = 'user', required = true, min = 1 },
        { type = 'number', label = 'Amount', icon = 'money', default = 500, min = 1, max = 100000 },
        { type = 'select', label = 'Account', options = { { value = 'cash', label = 'Cash' }, { value = 'bank', label = 'Bank' } }, default = 'cash' },
        { type = 'input', label = 'Note', placeholder = 'What for?' },
        { type = 'checkbox', label = 'Send a receipt', checked = true },
    })
    CUI.Notify(r and ('Sent: ' .. json.encode(r)) or 'Cancelled.', r and 'success' or 'error')
end

function PARTS.skill()
    local ok = exports.concept_ui:SkillCheck({ 'easy', 'medium', 'hard' }, { 'w', 'a', 's', 'd' })
    CUI.Notify(ok and 'Skill check passed.' or 'Skill check failed.', ok and 'success' or 'error')
end

function PARTS.context()
    exports.concept_ui:RegisterContext({
        { id = 'cui_demo', title = 'Legion Garage', options = {
            { title = 'Sultan RS', description = 'Plate CNCPT 01 · Fuel 82%', icon = 'car', menu = 'cui_demo_car', progress = 82, colorScheme = '#3ddc84' },
            { title = 'Vapid Dominator', description = 'Impounded', icon = 'car', disabled = true },
            { title = 'Garage info', description = '12 of 20 slots used', icon = 'info', readOnly = true,
              metadata = { { label = 'Owner', value = GetPlayerName(PlayerId()) }, { label = 'Rent', value = '$250 / week' } } },
            { title = 'Buy a slot', description = '$5,000', icon = 'fa-solid fa-sack-dollar', iconColor = '#ffb547',
              onSelect = function() CUI.Notify('You bought a slot.', 'success') end },
        } },
        { id = 'cui_demo_car', title = 'Sultan RS', menu = 'cui_demo', options = {
            { title = 'Take out', icon = 'key', onSelect = function() CUI.Notify('Vehicle taken out.', 'success') end },
            { title = 'Sell', icon = 'money', iconColor = '#ff5a6a', args = { price = '18,500' }, onSelect = function(args)
                local r = exports.concept_ui:Alert({ header = 'Sell vehicle', content = ('Sell for $%s?'):format(args.price) })
                if r == 'confirm' then CUI.Notify('Sold.', 'success') end
            end },
        } },
    })
    exports.concept_ui:ShowContext('cui_demo')
end

function PARTS.menu()
    exports.concept_ui:RegisterMenu({
        id = 'cui_demo_menu', title = 'Clothing', position = 'top-left',
        onSideScroll = function(i, scroll) CUI.Notify(('Option %d: %d'):format(i, scroll), 'info', 1500) end,
        onCheck = function(i, checked) CUI.Notify(('Option %d %s'):format(i, checked and 'on' or 'off'), 'info', 1500) end,
        options = {
            { label = 'Hat', icon = 'hat-cowboy', values = { 'None', 'Cap', 'Beanie', 'Cowboy' }, description = 'Left / right to change' },
            { label = 'Glasses', icon = 'glasses', values = { { label = 'None' }, { label = 'Aviators', description = 'Gold frame' } } },
            { label = 'Mask on', icon = 'masks-theater', checked = false },
            { label = 'Armour', icon = 'shield', progress = 60 },
            { label = 'Save outfit', icon = 'floppy-disk', args = { save = true } },
        },
    }, function(selected, scroll)
        CUI.Notify(('Picked %d (%s)'):format(selected, tostring(scroll)), 'success')
    end)
    exports.concept_ui:ShowMenu('cui_demo_menu')
end

function PARTS.radial()
    exports.concept_ui:RegisterRadial({ id = 'cui_demo_car', items = {
        { label = 'Engine', icon = 'power-off', onSelect = function() CUI.Notify('Engine toggled', 'info') end },
        { label = 'Doors', icon = 'door-open', keepOpen = true, onSelect = function() CUI.Notify('Doors', 'info') end },
        { label = 'Trunk', icon = 'box-open' },
    } })
    exports.concept_ui:AddRadialItem({
        { id = 'cui_demo_car', label = 'Vehicle', icon = 'car', menu = 'cui_demo_car' },
        { id = 'cui_demo_emote', label = 'Emotes', icon = 'face-smile' },
        { id = 'cui_demo_walk', label = 'Walk style', icon = 'person-walking' },
        { id = 'cui_demo_id', label = 'Show ID', icon = 'id-card', onSelect = function() CUI.Notify('You showed your ID.', 'info') end },
        { id = 'cui_demo_phone', label = 'Phone', icon = 'phone' },
        { id = 'cui_demo_house', label = 'Property', icon = 'house' },
    })
    CUI.Notify('Radial items added. Press ' .. ((Config.Radial or {}).key or 'Z'):upper() .. ' to open.', 'info')
end

-- Any chat that understands chat:addMessage shows the first line. With concept_chat it also plays
-- its own short demo (colours, templates, names).
local function conceptChat()
    if GetResourceState('concept_chat') == 'started' then return true end
    return GetResourceState('chat') == 'started' and GetResourceMetadata('chat', 'concept_chat', 0) == 'yes'
end

function PARTS.chat()
    if GetResourceState('chat') ~= 'started' and not conceptChat() then
        CUI.Notify('No chat running, skipping the chat step.', 'info')
        return
    end
    TriggerEvent('chat:addMessage', { args = { 'concept_ui', 'This line came in through chat:addMessage.' } })
    if conceptChat() then
        Wait(600)
        TriggerEvent('concept_chat:demo')
        Wait(4000)
    end
end

local TOUR = { 'notify', 'prompt', 'keys', 'progress', 'circle', 'alert', 'input', 'context', 'menu', 'skill', 'chat', 'radial' }
local touring = false

-- Only the server sends this, after its permission check (server/demo.lua).
RegisterNetEvent('concept_ui:demo', function()
    if touring then return end
    touring = true
    for _, name in ipairs(TOUR) do
        PARTS[name]()
        -- the menus do not block: wait until the player closes them
        while exports.concept_ui:GetOpenContextMenu() or exports.concept_ui:GetOpenMenu() do Wait(200) end
        Wait(700)
    end
    touring = false
end)

if Config.Debug then
    RegisterCommand('uitest', function(_, args)
        local part = PARTS[args[1] or 'notify']
        if part then part() else CUI.Notify('Parts: notify, prompt, keys, progress, circle, alert, input, context, menu, radial, skill, chat', 'info') end
    end, false)
end
