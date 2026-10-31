# Concept UI (`concept_ui`)

A free UI package for FiveM by Concept Studio: notifications, interaction prompts, progress bars (bar and circle), alert dialogs, input dialogs, context menus, skill checks and a chat. Flat, game-style design in the Concept Studio look (Concept blue, Syne titles), with one main colour you can change.

Standalone: no framework, no ox_lib, no database. Works on ESX, QBCore, Qbox, ox_core and standalone servers. The calls take the same options as ox_lib, so switching is mostly a rename.

## Install

1. Put the `concept_ui` folder in `resources`.
2. Add `ensure concept_ui` to `server.cfg`, before `concept_bridge` (so the bridge can pick it) and before the scripts that use it.
3. **Chat:** remove `ensure chat` (FiveM's default chat) from `server.cfg`. While the default chat runs, the Concept UI chat stays off on its own, so you never get two. If you use another chat script, set `Config.Chat.enabled = false`.
4. Optional: set `Config.Debug = true` and try `/uitest notify|prompt|progress|circle|alert|input|context|skill` in game.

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
- Three modes: `fade` (new messages show, then fade), `always` (stay on screen) and `hidden` (only while typing). The server picks the default in `Config.Chat.mode`; players switch with `/chatmode` (saved per player; `Config.Chat.modeCommand = false` turns it off).
- Server-side rate limit per player; player names come from the server, not the client.

```lua
TriggerClientEvent('chat:addMessage', source, { args = { 'SYSTEM', 'Welcome!' }, color = { 255, 190, 30 } })
exports.concept_ui:AddChatMessage({ args = { 'Hello' } })
exports.concept_ui:ClearChat()
exports.concept_ui:CloseChat()
exports.concept_ui:IsChatOpen()
exports.concept_ui:SetChatMode('always', true)   -- true = remember it for this player
exports.concept_ui:GetChatMode()
```

## Layout and visibility

Every part's place is set in `Config.Layout` (notifications, prompt, progress bar, circle, context menu, skill check, chat). Scripts can still pass their own position per call, and you can move parts at runtime:

```lua
exports.concept_ui:SetLayout({ notify = 'top-left', chat = 'bottom-left' })  -- false puts a part back to config.lua
exports.concept_ui:GetLayout()
```

Hide the passive parts (chat, notifications, prompt, progress) for a cutscene, a screenshot mode or a menu of your own. Dialogs and menus stay usable. Hides stack per resource and reason, and a resource that stops never leaves the UI hidden:

```lua
exports.concept_ui:SetHidden(true, 'cutscene')
exports.concept_ui:SetHidden(false, 'cutscene')
exports.concept_ui:IsHidden()
AddEventHandler('concept_ui:hiddenChanged', function(hidden) end)   -- client event
```

They also hide while the pause menu is open (`Config.HideOnPause`).

## Concept HUD

While `concept_hud` runs, `Config.HudLayout` moves the parts that would sit on top of it: notifications go center-right (the HUD has money and ID top-right), the chat goes middle-left (vitals are top-left, the minimap bottom-left) and the prompt goes to the bottom. It switches back when the HUD stops. Set `Config.HudLayout = false` to ignore the HUD.

With `Config.FollowHud = true`, the passive parts also hide whenever the HUD is blocked (`exports.concept_hud:SetBlocked`), so character select, clothing menus and cutscenes stay clean.

## Concept Bridge

[Concept Bridge](https://github.com/Concept-Studio-Scripts/concept_bridge) picks `concept_ui` automatically for notifications, help text (`[E]` prompts), progress bars and menus when it is running, so every script that goes through the bridge uses this UI with no changes. To keep another UI for one of them, set its choice in the bridge's settings (`Notify`, `HelpText`, `ProgressBarSystem`, `MenuSystem`).

## Switching from ox_lib / ESX / QBCore

| You use | Replace with |
| --- | --- |
| `lib.notify(data)` | `exports.concept_ui:Notify(data)` |
| `lib.showTextUI(text)` / `lib.hideTextUI()` | `exports.concept_ui:ShowTextUI(text)` / `HideTextUI()` |
| `lib.progressBar(data)` / `lib.progressCircle(data)` | `exports.concept_ui:Progress(data)` / `ProgressCircle(data)` |
| `lib.alertDialog(data)` | `exports.concept_ui:Alert(data)` |
| `lib.inputDialog(heading, rows, options)` | `exports.concept_ui:InputDialog(heading, rows, options)` |
| `lib.registerContext` / `lib.showContext` | `exports.concept_ui:RegisterContext` / `ShowContext` |
| `lib.skillCheck(difficulty, inputs)` | `exports.concept_ui:SkillCheck(difficulty, inputs)` |
| `ESX.ShowNotification(msg, type, ms)` / `QBCore.Functions.Notify(msg, type, ms)` | `exports.concept_ui:Notify(msg, type, ms)` |

### Every ox_lib script at once

Scripts you can't edit (ox_inventory, ox_banking, ox_doorlock, ...) call ox_lib, and ox_lib draws its own UI. To send all of it here:

- **ox_lib 3.39.0:** copy [`extras/ox_lib`](extras/ox_lib) over your ox_lib folder (see its README).
- **Other versions:** add one line at the top of each function below in `ox_lib/resource/interface/client/`.

While `concept_ui` runs it draws the UI; when it stops, ox_lib's own UI is back. Keep a copy of the original files: an ox_lib update overwrites the change. The server console says when ox_lib still draws its own UI (`Config.OxLibHint`).

Put this near the top of each of the seven files:

```lua
local function conceptUI() return GetResourceState('concept_ui') == 'started' end
```

| File | Function | First line |
| --- | --- | --- |
| `notify.lua` | `lib.notify(data)` | `if conceptUI() then return exports.concept_ui:Notify(data) end` |
| `textui.lua` | `lib.showTextUI(text, options)` | `if conceptUI() then return exports.concept_ui:ShowTextUI(text, options) end` |
| | `lib.hideTextUI()` | `if conceptUI() then exports.concept_ui:HideTextUI() end` |
| | `lib.isTextUIOpen()` | `if conceptUI() then return exports.concept_ui:IsTextUIOpen() end` |
| `progress.lua` | `lib.progressBar(data)` | `if conceptUI() then return exports.concept_ui:Progress(data) end` |
| | `lib.progressCircle(data)` | `if conceptUI() then return exports.concept_ui:ProgressCircle(data) end` |
| | `lib.cancelProgress()` | `if conceptUI() and exports.concept_ui:IsProgressActive() then return exports.concept_ui:CancelProgress() end` |
| | `lib.progressActive()` | `if conceptUI() and exports.concept_ui:IsProgressActive() then return true end` |
| `alert.lua` | `lib.alertDialog(data, timeout)` | `if conceptUI() then return exports.concept_ui:Alert(data) end` |
| | `lib.closeAlertDialog(reason)` | `if conceptUI() then exports.concept_ui:CloseAlert() end` |
| `input.lua` | `lib.inputDialog(heading, rows, options)` | `if conceptUI() then return exports.concept_ui:InputDialog(heading, rows, options) end` |
| | `lib.closeInputDialog()` | `if conceptUI() then exports.concept_ui:CloseInputDialog() end` |
| `context.lua` | `lib.registerContext(context)` | `if conceptUI() then exports.concept_ui:RegisterContext(context) end` (no `return`: ox_lib keeps a copy too) |
| | `lib.showContext(id)` | `if conceptUI() then return exports.concept_ui:ShowContext(id) end` |
| | `lib.hideContext(onExit)` | `if conceptUI() then exports.concept_ui:HideContext(onExit) end` |
| `skillcheck.lua` | `lib.skillCheck(difficulty, inputs)` | `if conceptUI() then return exports.concept_ui:SkillCheck(difficulty, inputs) end` |
| | `lib.cancelSkillCheck()` | `if conceptUI() and exports.concept_ui:SkillCheckActive() then return exports.concept_ui:CancelSkillCheck() end` |
| | `lib.skillCheckActive()` | `if conceptUI() and exports.concept_ui:SkillCheckActive() then return true end` |

Notifications sent from the server (`lib.notify(source, data)`, `TriggerClientEvent('ox_lib:notify', ...)`) go through `lib.notify` on the client, so they are covered too. ox_lib's list menu (`registerMenu`) and radial menu are not part of concept_ui yet and stay as they are.

## Config

`config.lua`, top to bottom: the layout and HUD layout, hiding on pause / with the HUD, UI scale, the main colour (`Config.Accent`, Concept blue by default), colours per notification type, notification duration, count and `x2` stacking, sounds, the progress cancel key, the chat (key, mode, mode command, fade time, rate limit, name colour) and every player-facing word (`Config.Text`), plus `Config.Debug` and `Config.OxLibHint`.

## Project layout

| Path | What it does |
| --- | --- |
| `shared/sanitize.lua` | Pure helpers: cleans every call's input, resolves the layout. No natives, so tests load it. |
| `client/nui.lua` | Message queue to the page, config push, NUI focus owners, safe cross-resource callbacks. |
| `client/layout.lua` | Layout, HUD awareness, pause / HUD / `SetHidden` visibility. |
| `client/notify.lua` | Notifications and the `[E]` prompt. |
| `client/progress.lua`, `dialog.lua`, `input.lua`, `context.lua`, `skillcheck.lua`, `chat.lua` | One file per part. |
| `client/demo.lua` | `/uitest`, only with `Config.Debug`. |
| `server/main.lua`, `server/chat.lua` | Server notify export; chat relay, rate limit and command suggestions. |
| `server/oxlib.lua` | The console hint when ox_lib still draws its own UI. |
| `extras/ox_lib/` | The ox_lib 3.39.0 drop-in (LGPL, not loaded by concept_ui). |
| `web/` | The page: plain HTML, CSS and JavaScript, no build step. `web/js/core.js` holds the pure helpers the tests cover. |

Client helpers live on one global table, `CUI`; nothing else is global.

## Tests

```bash
lua test/sanitize_spec.lua
node --test test/core.test.mjs
```

They also run on every push and pull request (`.github/workflows/test.yml`). The JavaScript tests check that the Lua and JavaScript layout tables match and that every file the manifest lists exists.

The UI also runs in a normal browser: serve the `web` folder with any local web server (for example `python -m http.server -d web`) to get demo buttons for every part.

## License

Code: MIT (see `LICENSE`). Fonts: Barlow, Barlow Condensed and Syne, SIL OFL 1.1 (see `THIRD_PARTY_LICENSES.md`).
