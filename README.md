# Concept Notify (`concept_notify`)

Free notifications, interaction prompts and progress bars for FiveM, by Concept Studio.

- **Notifications** in 8 positions, with five types (success, error, warning, info, primary), icons, a draining timer line and spring animations. The same message twice shows a `x2` counter instead of a second card.
- **Interaction prompt**: `[E] Open the garage` as a key chip plus a label.
- **Progress bar** with animation, props, control locks and cancel (X). Same options as ox_lib's `progressBar`.

Standalone: no framework, no ox_lib, no database. Works on ESX, QBCore, Qbox, ox_core and standalone servers.

## Install

1. Put the `concept_notify` folder in `resources`.
2. Add `ensure concept_notify` to `server.cfg`, before the scripts that use it.
3. Optional: set `Config.Debug = true` and run `/notifytest` in game to see everything.

## Client exports

```lua
-- ox_lib shape
exports.concept_notify:Notify({
    title = 'Payment received',
    description = 'You were paid $1,250.',
    type = 'success',          -- success | error | warning | info | primary (ox_lib's "inform" works too)
    duration = 5000,           -- ms
    position = 'top-right',    -- top-right | top-left | top | bottom-right | bottom-left | bottom | center-right | center-left
    icon = 'money',            -- optional: money, phone, car, lock, shield, message, user (Font Awesome names are matched too)
    id = 'paycheck',           -- optional: a later notify with the same id replaces this one
})

-- ESX / QBCore shape
exports.concept_notify:Notify('Saved', 'success', 3000)

-- Interaction prompt
exports.concept_notify:ShowTextUI('[E] Open the garage')
exports.concept_notify:ShowTextUI('Open the garage', { key = 'E', position = 'right-center' })
exports.concept_notify:HideTextUI()
local open, text = exports.concept_notify:IsTextUIOpen()

-- Progress bar: blocks, returns true when finished, false when cancelled
local ok = exports.concept_notify:Progress({
    label = 'Picking the lock',
    duration = 5000,
    canCancel = true,
    disable = { move = true, car = true, combat = true },
    anim = { dict = 'mp_arresting', clip = 'a_uncuff' },    -- or { scenario = 'PROP_HUMAN_BUM_BIN' }
    prop = { model = 'prop_tool_screwdvr01', bone = 57005, pos = vec3(0.1, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0) },
})
exports.concept_notify:IsProgressActive()
exports.concept_notify:CancelProgress()
```

## Server

```lua
exports.concept_notify:Notify(source, { title = 'Bank', description = 'Paid $50', type = 'success' })
exports.concept_notify:Notify(-1, 'Server restart in 5 minutes', 'warning')   -- everyone
TriggerClientEvent('concept_notify:notify', source, 'Saved', 'success')       -- same thing as an event
```

## Switching from ox_lib / ESX / QBCore

| You use | Replace with |
| --- | --- |
| `lib.notify(data)` | `exports.concept_notify:Notify(data)` |
| `lib.showTextUI(text)` / `lib.hideTextUI()` | `exports.concept_notify:ShowTextUI(text)` / `HideTextUI()` |
| `lib.progressBar(data)` | `exports.concept_notify:Progress(data)` |
| `ESX.ShowNotification(msg, type, ms)` | `exports.concept_notify:Notify(msg, type, ms)` |
| `QBCore.Functions.Notify(msg, type, ms)` | `exports.concept_notify:Notify(msg, type, ms)` |

## Config

`config.lua`: the main colour (`Config.Accent`: the [E] prompt, the progress bar and "primary" notifications), default position and duration, how many cards one corner shows, the `x2` stacking, UI scale, colours per type, sounds, prompt position, the cancel key and every player-facing word.

## Safety

Text is always shown as plain text, never as HTML, so a player name or chat message passed into a notification cannot inject markup. Only the server can send `concept_notify:notify` to a client.

## Tests

```bash
lua test/sanitize_spec.lua
node --test test/core.test.mjs
```

The UI also runs in a normal browser: open `web/index.html` through any local web server to get demo buttons.

## License

Code: MIT (see `LICENSE`). Fonts: see `THIRD_PARTY_LICENSES.md`.
