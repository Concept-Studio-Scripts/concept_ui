-- /uitest <part>: shows each part of the UI. Only registered with Config.Debug = true.

if Config.Debug then
    RegisterCommand('uitest', function(_, args)
        local what = args[1] or 'notify'
        if what == 'notify' then
            CUI.Notify({ title = 'Payment received', description = 'You were paid $1,250 for the delivery.', type = 'success' })
            Wait(300)
            CUI.Notify({ title = 'Inventory full', description = 'Drop something before picking this up.', type = 'error' })
            Wait(300)
            CUI.Notify('Police are on the way.', 'warning')
            CUI.Notify('Police are on the way.', 'warning')
        elseif what == 'prompt' then
            CUI.ShowTextUI('[E] Open the garage')
            Wait(4000)
            CUI.HideTextUI()
        elseif what == 'progress' then
            local ok = exports.concept_ui:Progress({ label = 'Picking the lock', duration = 5000, canCancel = true,
                anim = { dict = 'mp_arresting', clip = 'a_uncuff' }, disable = { move = true, combat = true } })
            CUI.Notify(ok and 'Lock picked.' or 'You stopped.', ok and 'success' or 'error')
        elseif what == 'circle' then
            local ok = exports.concept_ui:ProgressCircle({ label = 'Searching', duration = 4000, canCancel = true,
                anim = { scenario = 'PROP_HUMAN_BUM_BIN' }, disable = { move = true } })
            CUI.Notify(ok and 'Found $40.' or 'Stopped searching.', ok and 'success' or 'error')
        elseif what == 'alert' then
            local r = exports.concept_ui:Alert({ header = 'Sell vehicle', content = 'Sell the Sultan RS for $18,500?\nThis cannot be undone.' })
            CUI.Notify('You chose: ' .. tostring(r), 'info')
        elseif what == 'input' then
            local r = exports.concept_ui:InputDialog('Give cash', {
                { type = 'number', label = 'Player ID', icon = 'user', required = true, min = 1 },
                { type = 'number', label = 'Amount', icon = 'money', default = 500, min = 1, max = 100000 },
                { type = 'select', label = 'Account', options = { { value = 'cash', label = 'Cash' }, { value = 'bank', label = 'Bank' } }, default = 'cash' },
                { type = 'input', label = 'Note', placeholder = 'What for?' },
                { type = 'checkbox', label = 'Send a receipt', checked = true },
            })
            CUI.Notify(r and ('Sent: ' .. json.encode(r)) or 'Cancelled.', r and 'success' or 'error')
        elseif what == 'skill' then
            local ok = exports.concept_ui:SkillCheck({ 'easy', 'medium', 'hard' }, { 'w', 'a', 's', 'd' })
            CUI.Notify(ok and 'Skill check passed.' or 'Skill check failed.', ok and 'success' or 'error')
        elseif what == 'context' then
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
    end, false)
end
