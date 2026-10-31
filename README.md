# Concept UI (`concept_ui`)

A free UI package for FiveM by Concept Studio: notifications, interaction prompts, progress bars (bar and circle), alert dialogs, context menus, skill checks and a chat. Flat, game-style design in the Concept Studio look (Concept blue, Syne titles), with one main colour you can change.

Standalone: no framework, no ox_lib, no database. Works on ESX, QBCore, Qbox, ox_core and standalone servers. The calls take the same options as ox_lib, so switching is mostly a rename.

## Install

1. Put the `concept_ui` folder in `resources`.
2. Add `ensure concept_ui` to `server.cfg`, before the scripts that use it.
3. **Chat:** remove `ensure chat` (FiveM's default chat) from `server.cfg`. While the default chat runs, the Concept UI chat stays off on its own, so you never get two. If you use another chat script, set `Config.Chat.enabled = false`.
4. Optional: set `Config.Debug = true` and try `/uitest notify|prompt|progress|circle|alert|context|skill` in game.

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

## Skill check

```lua
local ok = exports.concept_ui:SkillCheck({ 'easy', 'medium', { areaSize = 30, speedMultiplier = 2 } }, { 'w', 'a', 's', 'd' })
exports.concept_ui:CancelSkillCheck()
```

Press the shown key while the needle is inside the zone. Every round must hit; a wrong key or a miss fails.

## Chat

Replaces FiveM's default chat and listens to the same events, so other scripts keep working:
`chat:addMessage`, `chatMessage`, `chat:addSuggestion(s)`, `chat:removeSuggestion`, `chat:addTemplate`, `chat:clear`, and the server event `chatMessage` (other scripts can `CancelEvent()` it).

- T opens it (players can rebind it). Enter sends, Esc closes, Up / Down for history, Tab completes a command, PageUp / PageDown scroll.
- Typing `/` shows matching commands with their parameters; the one you are typing is highlighted.
- `^1`…`^9` colour codes work. Player text is always escaped, never run as HTML.
- Messages fade out after a few seconds while the chat is closed.
- Server-side rate limit per player; player names come from the server, not the client.

```lua
TriggerClientEvent('chat:addMessage', source, { args = { 'SYSTEM', 'Welcome!' }, color = { 255, 190, 30 } })
exports.concept_ui:AddChatMessage({ args = { 'Hello' } })
exports.concept_ui:ClearChat()
```

## Switching from ox_lib / ESX / QBCore

| You use | Replace with |
| --- | --- |
| `lib.notify(data)` | `exports.concept_ui:Notify(data)` |
| `lib.showTextUI(text)` / `lib.hideTextUI()` | `exports.concept_ui:ShowTextUI(text)` / `HideTextUI()` |
| `lib.progressBar(data)` / `lib.progressCircle(data)` | `exports.concept_ui:Progress(data)` / `ProgressCircle(data)` |
| `lib.alertDialog(data)` | `exports.concept_ui:Alert(data)` |
| `lib.registerContext` / `lib.showContext` | `exports.concept_ui:RegisterContext` / `ShowContext` |
| `lib.skillCheck(difficulty, inputs)` | `exports.concept_ui:SkillCheck(difficulty, inputs)` |
| `ESX.ShowNotification(msg, type, ms)` / `QBCore.Functions.Notify(msg, type, ms)` | `exports.concept_ui:Notify(msg, type, ms)` |

## Config

`config.lua`: the main colour (`Config.Accent`, Concept blue by default), the small Concept Studio logo in dialogs and menus (`Config.Branding`), colours per notification type, default position and duration, how many cards one corner shows, the `x2` stacking, UI scale, sounds, prompt position, the cancel key, the chat (key, position, fade time, rate limit, name colour) and every player-facing word.

## Tests

```bash
lua test/sanitize_spec.lua
node --test test/core.test.mjs
```

The UI also runs in a normal browser: serve the `web` folder with any local web server to get demo buttons for every part.

## License

Code: MIT (see `LICENSE`). Fonts: Barlow, Barlow Condensed and Syne, SIL OFL 1.1 (see `THIRD_PARTY_LICENSES.md`).
