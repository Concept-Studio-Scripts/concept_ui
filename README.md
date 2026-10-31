# Concept UI (`concept_ui`)

A free UI package for FiveM by Concept Studio: notifications, interaction prompts, progress bars (bar and circle), alert and input dialogs, context, list and radial menus, skill checks and a chat, plus a restyled ox_target eye. Flat, game-style design in the Concept Studio look, with three themes, any main colour and an in-game editor (`/editui`). Eight languages.

Standalone: no framework, no ox_lib, no database. Works on ESX, QBCore, Qbox, ox_core and standalone servers. The calls take the same options as ox_lib, so switching is mostly a rename.

## Requirements

None. FiveM server artifacts with Lua 5.4 (any recent build). Optional, detected on their own: ox_lib, ox_target, concept_hud, concept_bridge. Font Awesome icons load from jsDelivr (`Config.FontAwesome`).

## Install

1. Put the `concept_ui` folder in `resources`.
2. Add `ensure concept_ui` to `server.cfg`, before `concept_bridge` (so the bridge can pick it) and before the scripts that use it.
3. Remove `ensure chat` (FiveM's default chat) from `server.cfg` (see [Using concept_ui as your chat](#using-concept_ui-as-your-chat)). While the default chat runs, the Concept UI chat stays off on its own, so you never get two. If you use another chat script, set `Config.Chat.enabled = false`.
   A script with `dependency 'chat'` in its fxmanifest does not start without the default chat. If you run one, keep `ensure chat` and set `Config.Chat.enabled = false`: you get every other part of concept_ui and keep FiveM's chat.
4. On an ox_lib server, run `cui_oxlib install` once in the server console and restart, so ox scripts (ox_inventory, ox_doorlock, ...) use this UI too. See [Every ox_lib script at once](#every-ox_lib-script-at-once).
5. If you use ox_target, you can copy `extras/ox_target/web` over `ox_target/web` for the matching eye. See [ox_target](#ox_target).
6. `/editui` opens the theme editor in game. Players can save a look for themselves; to save one for everyone, give admins `add_ace group.admin concept_ui.edit allow`.
7. To see everything once, run `/cuidemo` in game (with `Config.Debug = true` or the edit permission).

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

## Using concept_ui as your chat

concept_ui's chat replaces FiveM's default `chat` resource and works like it, so scripts written for the default chat need no changes.

To use it:

1. Remove `ensure chat` from `server.cfg`. While FiveM's chat runs, concept_ui's chat stays off on its own, so you never get two.
2. Scripts with `dependency 'chat'` still start: concept_ui declares `provide 'chat'`.
3. If a script calls `exports.chat:...` (for example `exports.chat:addMessage` or `exports.chat:registerMessageHook`), also install `extras/chat`, a tiny resource called `chat` that passes those calls to concept_ui. Remove FiveM's own `chat` folder first, so the name is free (see `extras/chat/README.md`).

To keep FiveM's chat instead, set `Config.Chat.enabled = false` and leave `ensure chat` in `server.cfg`. Everything else in concept_ui keeps working.

Players open it with T (rebindable). Enter sends, Esc closes, Up / Down for history, Tab completes a command or switches the chat mode, PageUp / PageDown scroll. Typing `/` shows the commands the player may use, with their parameters. Three display modes: `fade`, `always` and `hidden` (`Config.Chat.mode`, players switch with `/chatmode`).

Names are built on the server, never sent by the client: `Config.Chat.names` (`character`, `player`, `both`, `id`, `anonymous`), `fallback` for when there is no character yet, and `nameFormat` with `{name}`, `{id}`, `{rp}`, `{player}` and `{steam}`. The character's name comes from ox_core, QBCore, Qbox or ESX (through concept_bridge when it runs), is cached per player and cleared on a character switch.

`/me`, `/do`, `/ooc` and `/looc` are in `Config.Chat.commands`, each with a distance, all off by default so your own scripts for them keep working.

```lua
TriggerClientEvent('chat:addMessage', -1, { color = { 255, 190, 30 }, args = { 'SERVER', 'Restart in 10 minutes' } })
exports.concept_ui:addMessage(source, { args = { 'Hello' } })          -- server; exports.chat:addMessage with extras/chat
exports.concept_ui:registerMessageHook(function(src, msg, hook)       -- server
    hook.updateMessage({ color = { 255, 0, 0 } })                       -- also hook.cancel(), hook.setSeObject(ace), hook.setRouting(id)
end)
exports.concept_ui:registerMode({ name = 'staff', displayName = 'Staff', color = '#e11d48', seObject = 'group.admin' })
exports.concept_ui:SetChatMode('always', true)                        -- client: fade | always | hidden, true = remember
```

### Compatibility with FiveM's default chat

| Feature | Supported |
| --- | --- |
| `chat:addMessage` with `args`, `color`, `multiline`, `template`, `templateId`, `params`, `mode` | Yes |
| `chatMessage` on the client (author, colour, text) | Yes |
| `chatMessage` on the server, `CancelEvent()` from other handlers | Yes |
| `_chat:messageEntered` on the server | Yes, same arguments; the name is rebuilt on the server |
| `chat:addSuggestion(s)`, `chat:removeSuggestion`, ACE-filtered command list, refreshed on resource start and stop | Yes |
| `chat:addTemplate`, `chat:clear`, `@default` in templates, the `print` template | Yes |
| `chat:init`, `chat:addMode`, `chat:removeMode` | Yes |
| Server `registerMessageHook` (updateMessage, cancel, setSeObject, setRouting) | Yes |
| Server `registerMode` / `unregisterMode` with `seObject` | Yes |
| Exports `addMessage`, `addSuggestion`, `removeSuggestion`, `addTemplate` (client), `addMessage` (server) | Yes, as `exports.concept_ui:*`, and as `exports.chat:*` with `extras/chat` |
| `dependency 'chat'` | Yes (`provide 'chat'`) |
| Colour codes `^0`-`^9`, `^*`, `^_`, `^~`, `^=`, `^r` | Yes |
| `say` from the server console | Yes |
| HTML in message text | No, it shows as text on purpose; only templates are HTML |
| Chat themes other resources add with `chat_theme` in their fxmanifest | No; use concept_ui's themes |

[`docs/CHAT_COMPAT.md`](docs/CHAT_COMPAT.md) is the checklist to test it, and `tests/chat_compat` sends every pattern in one command.

## Layout and visibility

Every part's place is set in `Config.Layout` (notifications, prompt, progress bar, circle, context menu, list menu, skill check, chat). Scripts can still pass their own position per call, and you can move parts at runtime:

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

## Themes and the UI editor

Three looks: `default` (flat dark panels, Concept blue), `midnight` (black, sharp corners) and `light`. On top of a theme you can set the main colour, the panel colour and opacity, the corner size and the UI size.

In game, `/editui` opens the editor with a live preview. Save for me keeps the look on the player's own PC (KVP, no database); Reset and then Save for me goes back to the server's look, and `Config.PlayerThemes = false` turns this off. Save for everyone is for players with the ACE in `Config.EditPermission` (for example `add_ace group.admin concept_ui.edit allow`): it stores the look in `theme.json` and sends it to every player at once. `editui reset` in the server console goes back to `config.lua`.

In `config.lua`: `Config.Theme = { preset = 'midnight', background = '#101216', opacity = 0.8, radius = 4 }` and `Config.Accent`.

From a script, for one player:

```lua
exports.concept_ui:SetTheme('light')                       -- or { preset, accent, background, opacity, radius, scale }
exports.concept_ui:SetTheme(nil)                            -- back to the server's theme
exports.concept_ui:GetTheme()
```

Icons: with `Config.FontAwesome = true` (default) any Font Awesome name works (`'car'`, `'fa-solid fa-house'`), loaded from jsDelivr. Without it, or offline, names are matched to the built-in icon set.

## Sounds

Short UI sounds are made in the page (no sound files): a notification, an error, a menu opening and closing, moving between options and picking one. `Config.Sound.volume` sets the volume for all of them, and each event is `true`, `false` or its own volume. Nothing plays while the UI is hidden.

## Controllers

With a gamepad, the d-pad, A and B work like the arrow keys, Enter and Esc in the list menu, the context menu and the alert, and the radial menu follows the left stick. The input dialog needs a keyboard for text. The loop that reads the controller only runs while one of these is open.

## Languages

`Config.Locale`: `en`, `hu`, `de`, `fr`, `es`, `it`, `pl` or `pt` (files in `locales/`). Missing words fall back to English. Change single words with `Config.Text`, for example `Config.Text = { cancel = 'Nope' }`. To add a language, copy `locales/en.lua`, translate it and set `Config.Locale` to its code.

## Concept HUD

While `concept_hud` runs, `Config.HudLayout` moves the parts that would sit on top of it: notifications go center-right (the HUD has money and ID top-right), the chat goes middle-left (vitals are top-left, the minimap bottom-left) and the prompt goes to the bottom. It switches back when the HUD stops. Set `Config.HudLayout = false` to ignore the HUD.

With `Config.FollowHud = true`, the passive parts also hide whenever the HUD is blocked (`exports.concept_hud:SetBlocked`), so character select, clothing menus and cutscenes stay clean.

## Concept Bridge

[Concept Bridge](https://github.com/Concept-Studio-Scripts/concept_bridge) picks `concept_ui` automatically for notifications, help text (`[E]` prompts), progress bars, menus and input dialogs when it is running, so every script that goes through the bridge uses this UI with no changes. To keep another UI for one of them, set its choice in the bridge's settings (`Notify`, `HelpText`, `ProgressBarSystem`, `MenuSystem`, `InputSystem`).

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
| `lib.registerMenu` / `lib.showMenu` | `exports.concept_ui:RegisterMenu` / `ShowMenu` |
| `lib.addRadialItem` / `lib.registerRadial` | `exports.concept_ui:AddRadialItem` / `RegisterRadial` |
| `ESX.ShowNotification(msg, type, ms)` / `QBCore.Functions.Notify(msg, type, ms)` | `exports.concept_ui:Notify(msg, type, ms)` |

### Every ox_lib script at once

Scripts you can't edit (ox_inventory, ox_banking, ox_doorlock, ...) call ox_lib, and ox_lib draws its own UI. In the **server console**:

```
cui_oxlib install   adds one line to each of ox_lib's UI functions; restart the server after
cui_oxlib status    says whether ox_lib still draws its own UI
cui_oxlib remove    takes the lines out again
```

Each line goes right after a function header in `ox_lib/resource/interface/client/` (notify, text UI, progress, alert, input, context, list and radial menus, skill check), so it works on any ox_lib version. While `concept_ui` runs it draws the UI; when it stops, ox_lib's own UI is back. Server-sent ox_lib notifications are covered too.

An ox_lib update replaces its files, so run `cui_oxlib install` again after updating, or set `Config.OxLibAutoPatch = true` to have it done at start. The server console says when ox_lib still draws its own UI (`Config.OxLibHint`).

## ox_target

`extras/ox_target/web` is ox_target's eye in this look: a small ring that fills with the main colour, and the options as slanted cards with Font Awesome icons. Copy it over `ox_target/web` (keep a copy of the original) and restart ox_target. It uses ox_target's own events, so nothing else changes. While `concept_ui` runs, the eye follows its theme (main colour, panels, corners, size), including changes from `/editui`; without it, it stays Concept blue.

## Config

`config.lua`, top to bottom: the layout and HUD layout, hiding on pause / with the HUD, UI scale, the main colour (`Config.Accent`, Concept blue by default), the theme and who may edit it, Font Awesome, colours per notification type, notification duration, count and `x2` stacking, sounds, the progress cancel key, the radial menu key, the chat (key, mode, mode command, fade time, rate limit, name colour), the language (`Config.Locale`, `Config.Text`), `Config.Debug` and the ox_lib patch options.

## Project layout

| Path | What it does |
| --- | --- |
| `shared/sanitize.lua` | Pure helpers: cleans every call's input, resolves the layout, text and theme. No natives, so tests load it. |
| `shared/oxlib_patch.lua` | The ox_lib patch as pure text work (tested in `test/oxlib_spec.lua`). |
| `locales/` | One file per language. |
| `client/nui.lua` | Message queue to the page, config push, NUI focus owners, safe cross-resource callbacks. |
| `client/layout.lua` | Layout, HUD awareness, pause / HUD / `SetHidden` visibility. |
| `client/notify.lua` | Notifications and the `[E]` prompt. |
| `client/progress.lua`, `dialog.lua`, `input.lua`, `context.lua`, `menu.lua`, `radial.lua`, `skillcheck.lua`, `chat.lua` | One file per part. |
| `client/theme.lua`, `server/theme.lua` | Themes, `SetTheme`, the `/editui` editor and `theme.json`. |
| `client/demo.lua` | `/uitest`, only with `Config.Debug`. |
| `server/main.lua`, `server/chat.lua` | Server notify export; chat relay, rate limit and command suggestions. |
| `server/oxlib.lua` | `cui_oxlib`, the auto patch and the console hint. |
| `extras/ox_target/` | ox_target's eye in this look (not loaded by concept_ui). |
| `extras/chat/` | Optional resource called `chat` for `exports.chat:*` (not loaded by concept_ui). |
| `tests/chat_compat/` | Test resource for the chat, not in the release zip. |
| `web/` | The page: plain HTML, CSS and JavaScript, no build step. `web/js/core.js` holds the pure helpers the tests cover. |

Client helpers live on one global table, `CUI`; nothing else is global.

## Performance

TODO Kristof: the measured resmon numbers go here (see `docs/TEST_MATRIX.md`).

The only loop that always runs is a 250 ms visibility check (pause menu, concept_hud blocked) in `client/layout.lua`. Menus and progress bars run a per-frame loop only while they are open; everything else waits for events. The in-game `resmon` numbers are tracked in [`docs/TEST_MATRIX.md`](docs/TEST_MATRIX.md).

## Reference

- [`docs/API.md`](docs/API.md): every export, event and command.
- [`docs/OX_LIB_COVERAGE.md`](docs/OX_LIB_COVERAGE.md): what each ox_lib function and option does here, and what is not covered.
- [`types/concept_ui.lua`](types/concept_ui.lua): type definitions for lua-language-server. Add the folder to `Lua.workspace.library`, then `---@type ConceptUI` on `local ui = exports.concept_ui`.
- `/cuidemo` plays every part once; with `Config.Debug`, `/uitest <part>` shows one.

## Tests

```bash
lua test/sanitize_spec.lua
lua test/oxlib_spec.lua
lua test/chat_spec.lua
node --test test/core.test.mjs
```

They also run on every push and pull request (`.github/workflows/test.yml`). The JavaScript tests check that the Lua and JavaScript layout tables match and that every file the manifest lists exists.

The in-game checklist and results are in [`docs/TEST_MATRIX.md`](docs/TEST_MATRIX.md).

The UI also runs in a normal browser: serve the `web` folder with any local web server (for example `python -m http.server -d web`) to get demo buttons for every part.

## Release

`tools/package-release.ps1` builds `dist/concept_ui-<version>.zip` (version from `fxmanifest.lua`) with one `concept_ui/` folder: the resource, `extras/`, the licences, README and CHANGELOG. Tests, CI, docs and tools stay out, and the script checks the zip before it finishes.

```powershell
powershell -ExecutionPolicy Bypass -File tools/package-release.ps1
```

## Credits

Made by Concept Studio. More scripts: [store.conceptstudio.store](https://store.conceptstudio.store). Support and updates: [Discord](https://discord.com/invite/HPTZzHHwe6).

## License

Code: MIT (see `LICENSE`). `extras/ox_target` is based on ox_target's page (MIT, Overextended). Fonts: Barlow, Barlow Condensed and Syne, SIL OFL 1.1. Font Awesome Free loads from jsDelivr when enabled (icons CC BY 4.0, fonts OFL). See `THIRD_PARTY_LICENSES.md`.
