# Components

[README](../README.md) · [Components](COMPONENTS.md) · [Themes](THEMES.md) · [Switching](SWITCHING.md) · [Config](CONFIG.md) · [Troubleshooting](TROUBLESHOOTING.md) · [API](API.md)

Every part of concept_ui with a short example. The full option list of each call is in [API.md](API.md); what each ox_lib option does here is in [OX_LIB_COVERAGE.md](OX_LIB_COVERAGE.md).

## Notifications

```lua
exports.concept_ui:Notify({
    title = 'Payment received',
    description = 'You were paid $1,250.',
    type = 'success',          -- success | error | warning | info | primary (ox_lib's "inform" works too)
    duration = 5000,
    position = 'top-right',    -- top-right | top-left | top | bottom-right | bottom-left | bottom | center-right | center-left
    icon = 'money',            -- optional, Font Awesome names are matched too ('fa-solid fa-car')
    id = 'paycheck',           -- optional: a later notify with the same id replaces this one
})
exports.concept_ui:Notify('Saved', 'success', 3000)   -- ESX / QBCore style

-- server
exports.concept_ui:Notify(source, { title = 'Bank', description = 'Paid $50', type = 'success' })
exports.concept_ui:Notify(-1, 'Server restart in 5 minutes', 'warning')     -- everyone
```

The same message twice shows a `x2` counter instead of a second card.

## Interaction prompt

```lua
exports.concept_ui:ShowTextUI('[E] Open the garage')
exports.concept_ui:ShowTextUI('Open the garage', { key = 'E', position = 'right-center' })
exports.concept_ui:HideTextUI()
local open, text = exports.concept_ui:IsTextUIOpen()

-- several keys in one prompt: [E] Open  [G] Lock  [H] Knock
exports.concept_ui:ShowTextUI('[E] Open', { keys = { { key = 'G', label = 'Lock' }, { key = 'H', label = 'Knock' } } })
```

## Progress bar and circle

Both block and return `true` when finished, `false` when cancelled (X), or when the player dies, ragdolls, falls, swims or is cuffed (each can be allowed).

```lua
local ok = exports.concept_ui:Progress({
    label = 'Picking the lock',
    duration = 5000,
    canCancel = true,
    disable = { move = true, car = true, combat = true, mouse = false },
    anim = { dict = 'mp_arresting', clip = 'a_uncuff' },   -- or { scenario = 'PROP_HUMAN_BUM_BIN' }
    prop = { model = 'prop_tool_screwdvr01', bone = 57005, pos = vec3(0.1, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0) },
})
local ok = exports.concept_ui:ProgressCircle({ label = 'Searching', duration = 4000, position = 'bottom' }) -- 'middle' or 'bottom'
exports.concept_ui:IsProgressActive()
exports.concept_ui:CancelProgress()
```

## Alert dialog

```lua
local result = exports.concept_ui:Alert({
    header = 'Sell vehicle',
    content = 'Sell the Sultan RS for $18,500?\nThis cannot be undone.',
    cancel = true,                                -- show the Cancel button (Esc)
    size = 'md',                                  -- xs | sm | md | lg | xl
    labels = { confirm = 'Sell', cancel = 'Keep' },
})
if result == 'confirm' then ... end               -- 'confirm' or 'cancel'
exports.concept_ui:CloseAlert()
```

## Input dialog

Same rows and return values as ox_lib's `inputDialog`.

```lua
local values = exports.concept_ui:InputDialog('Give cash', {
    { type = 'number', label = 'Player ID', icon = 'user', required = true, min = 1 },
    { type = 'number', label = 'Amount', default = 500, min = 1, max = 100000 },
    { type = 'select', label = 'Account', default = 'cash',
      options = { { value = 'cash', label = 'Cash' }, { value = 'bank', label = 'Bank' } } },
    { type = 'checkbox', label = 'Send a receipt', checked = true },
}, { allowCancel = true, size = 'md' })
if not values then return end                    -- cancelled
local id, amount, account, receipt = values[1], values[2], values[3], values[4]
exports.concept_ui:CloseInputDialog()
```

Row types: `input` (`password`, `minLength`, `maxLength`), `textarea` (`autosize`), `number` and `slider` (`min`, `max`, `step`), `checkbox` (`checked`), `select` (`searchable`, `clearable`), `multi-select` (`maxSelectedValues`), `date` and `date-range` (`returnString`, `format` like `DD/MM/YYYY`), `time` and `color`. Every row takes `label`, `description`, `placeholder`, `icon`, `iconColor`, `default`, `required` and `disabled`. Empty fields return `nil`; Enter sends, Esc cancels.

## Context menu

```lua
exports.concept_ui:RegisterContext({
    id = 'garage',
    title = 'Legion Garage',
    onExit = function() end,
    options = {
        { title = 'Sultan RS', description = 'Fuel 82%', icon = 'car', menu = 'garage_car', progress = 82, colorScheme = '#2ecc71' },
        { title = 'Garage info', readOnly = true, metadata = { { label = 'Slots', value = '12 / 20' } } },
        { title = 'Impounded', disabled = true },
        { title = 'Buy a slot', icon = 'money', iconColor = '#ffbe1e', onSelect = function(args) end, args = { price = 5000 } },
        { title = 'Call a mechanic', event = 'myscript:mechanic', serverEvent = 'myscript:server:mechanic', args = {} },
    },
})
exports.concept_ui:RegisterContext({ id = 'garage_car', title = 'Sultan RS', menu = 'garage', options = { ... } }) -- `menu` = back button target
exports.concept_ui:ShowContext('garage')
exports.concept_ui:HideContext(true)      -- true runs onExit
exports.concept_ui:GetOpenContextMenu()
```

Mouse or keyboard: arrows, Enter, Esc / Backspace to go back. Metadata shows when the option is hovered. While a menu is open, notifications on the right slide aside.

## List menu

The keyboard menu from ox_lib's `registerMenu`: the player keeps walking while it is open (unless `disableInput = true`).

```lua
exports.concept_ui:RegisterMenu({
    id = 'clothing',
    title = 'Clothing',
    position = 'top-left',                       -- top-left | top-right | bottom-left | bottom-right
    canClose = true,
    onSideScroll = function(selected, scrollIndex, args) end,
    onCheck = function(selected, checked, args) end,
    onSelected = function(selected, secondary, args) end,   -- moving between options
    onClose = function(keyPressed) end,                     -- 'Escape' | 'Backspace'
    options = {
        { label = 'Hat', icon = 'hat-cowboy', values = { 'None', 'Cap', 'Beanie' }, defaultIndex = 1 },
        { label = 'Glasses', values = { { label = 'Aviators', description = 'Gold frame' } } },
        { label = 'Mask on', checked = false },
        { label = 'Armour', progress = 60, colorScheme = '#2ecc71' },
        { label = 'Save outfit', description = 'Keeps it for later', args = { save = true }, close = false },
    },
}, function(selected, scrollIndex, args, checked) end)   -- Enter
exports.concept_ui:ShowMenu('clothing', 1)
exports.concept_ui:HideMenu(true)              -- true runs onClose
exports.concept_ui:SetMenuOptions('clothing', { label = 'Hat' }, 1)
exports.concept_ui:GetOpenMenu()
```

Up / Down move, Left / Right change a value, Enter picks (or ticks a checkbox), Backspace / Esc close.

## Radial menu

A ring the player opens with Z (`Config.Radial.key`, rebindable; `hold = true` picks on release). Scripts add items to it; the wedge in the mouse's direction is picked, like a game emote wheel. More than 8 items get a "More" wedge.

```lua
exports.concept_ui:AddRadialItem({
    { id = 'vehicle', label = 'Vehicle', icon = 'car', menu = 'vehicle_menu' },
    { id = 'show_id', label = 'Show ID', icon = 'id-card', onSelect = function(currentMenu, index) end },
})
exports.concept_ui:RegisterRadial({ id = 'vehicle_menu', items = {
    { label = 'Engine', icon = 'power-off', keepOpen = true, onSelect = function() end },
    { label = 'Trunk', icon = 'box-open', onSelect = 'myExport' },   -- an export of the calling resource
} })
exports.concept_ui:RemoveRadialItem('show_id')
exports.concept_ui:ClearRadialItems()
exports.concept_ui:HideRadial()
exports.concept_ui:DisableRadial(true)
exports.concept_ui:GetCurrentRadialId()
```

Items and submenus go away when the resource that added them stops.

## Skill check

```lua
local ok = exports.concept_ui:SkillCheck({ 'easy', 'medium', { areaSize = 30, speedMultiplier = 2 } }, { 'w', 'a', 's', 'd' })
exports.concept_ui:CancelSkillCheck()
```

Press the shown key while the needle is inside the zone. Every round must hit; a wrong key or a miss fails.

## Layout and visibility

Every part's place is set in `Config.Layout` (notifications, prompt, progress bar, circle, context menu, list menu, skill check). Scripts can still pass their own position per call, and you can move parts at runtime:

```lua
exports.concept_ui:SetLayout({ notify = 'top-left', textui = 'bottom' })  -- false puts a part back to config.lua
exports.concept_ui:GetLayout()
```

Hide the passive parts (notifications, prompt, progress) for a cutscene, a screenshot mode or a menu of your own. Dialogs and menus stay usable. Hides stack per resource and reason, and a resource that stops never leaves the UI hidden:

```lua
exports.concept_ui:SetHidden(true, 'cutscene')
exports.concept_ui:SetHidden(false, 'cutscene')
exports.concept_ui:IsHidden()
AddEventHandler('concept_ui:hiddenChanged', function(hidden) end)   -- client event
```

They also hide while the pause menu is open (`Config.HideOnPause`).
