# API reference

Every export, event and command in concept_ui. Examples for each part are in the [README](../README.md). Type definitions for lua-language-server are in [`types/concept_ui.lua`](../types/concept_ui.lua).

## Client exports

Call them as `exports.concept_ui:Name(...)`.

### Notifications and prompt

| Export | Returns | Notes |
| --- | --- | --- |
| `Notify(data)` / `Notify(message, type, duration)` / `Notify(title, message, type, duration)` | id or nil | `data`: `title`, `description`, `type`, `duration`, `position`, `icon`, `iconColor`, `iconAnimation`, `showDuration`, `id` |
| `ShowTextUI(text, options)` | | `options`: `key`, `keys`, `position`, `color`, `icon`, `iconColor`, `iconAnimation` |
| `HideTextUI()` | | |
| `IsTextUIOpen()` | open, text | |

### Progress

| Export | Returns | Notes |
| --- | --- | --- |
| `Progress(data)` | boolean | blocks; `label`, `duration`, `canCancel`, `position`, `useWhileDead`, `allowRagdoll`, `allowSwimming`, `allowCuffed`, `allowFalling`, `disable`, `anim`, `prop` |
| `ProgressCircle(data)` | boolean | same options, `position` = `middle` or `bottom` |
| `IsProgressActive()` | boolean | |
| `CancelProgress()` | | |

### Dialogs

| Export | Returns | Notes |
| --- | --- | --- |
| `Alert(data, timeout)` | `'confirm'`, `'cancel'` or nil (timeout) | blocks; `header`, `content` (`**bold**`, `*italic*`, `` `code` ``), `centered`, `cancel`, `size`, `labels` |
| `CloseAlert()` | | the open alert returns `'cancel'` |
| `InputDialog(heading, rows, options)` | values or nil | blocks; see the README for row types |
| `CloseInputDialog()` | | the open dialog returns nil |
| `IsInputDialogOpen()` | boolean | |

### Menus

| Export | Returns | Notes |
| --- | --- | --- |
| `RegisterContext(menu or menus, owner)` | | `owner` is optional (the resource the menu belongs to) |
| `ShowContext(id)` | | |
| `HideContext(runOnExit)` | | |
| `GetOpenContextMenu()` | id or nil | |
| `RegisterMenu(menu, cb, owner)` | | list menu |
| `ShowMenu(id, startIndex)` | | |
| `HideMenu(runOnClose)` | | |
| `SetMenuOptions(id, options, index)` | | one option with `index`, all without |
| `GetOpenMenu()` | id or nil | |
| `AddRadialItem(items, parentId, owner)` | | an item or a list; the same `id` replaces |
| `RemoveRadialItem(id, parentId)` | | |
| `ClearRadialItems()` | | the global ring |
| `RegisterRadial({ id, items }, owner)` | | a submenu |
| `HideRadial()` | | |
| `DisableRadial(state)` | | |
| `GetCurrentRadialId()` | id or nil | the open submenu |
| `IsRadialOpen()` | boolean | |

### Skill check

| Export | Returns | Notes |
| --- | --- | --- |
| `SkillCheck(difficulty, inputs)` | boolean | blocks |
| `SkillCheckActive()` | boolean | |
| `CancelSkillCheck()` | | |

### Layout, theme and visibility

| Export | Returns | Notes |
| --- | --- | --- |
| `SetLayout(changes)` | | moves parts for this player, e.g. `{ notify = 'top-left', textui = 'bottom' }`; `false` puts a part back to config.lua; an unknown part name is an error |
| `GetLayout()` | table | where every part is right now |
| `SetTheme(name or theme)` | | a preset name or `{ preset, accent, background, opacity, radius, scale }` for this player until they rejoin; `SetTheme(nil)` goes back to the server's theme |
| `GetTheme()` | table | the theme in use |
| `GetSharedTheme()` | table | the look as CSS-ready values, see [THEMES.md](THEMES.md) |
| `SetHidden(state, reason)` | | hides the passive parts (notifications, prompt, progress); each script and `reason` counts on its own, so two scripts don't undo each other |
| `IsHidden()` | boolean | |

### Framework hand-over

| Export | Notes |
| --- | --- |
| `NotifyQB(text, type, length, icon)` | what qb-core calls after `cui_framework install`; same arguments as `QBCore.Functions.Notify` |
| `NotifyESX(message, type, length, title, position)` | what es_extended calls after `cui_framework install`; same arguments as `ESX.ShowNotification` |

Turn a framework off in `Config.Takeover` (`qb`, `esx`, `oxlib`) to leave it alone.

## Server exports

| Export | Notes |
| --- | --- |
| `Notify(target, ...)` | `target` is a player id or `-1` for everyone, then the same arguments as the client export |

## Events

| Event | Side | Notes |
| --- | --- | --- |
| `concept_ui:notify` | client (net) | `TriggerClientEvent('concept_ui:notify', id, data)` |
| `concept_ui:hiddenChanged` | client (local) | `function(hidden)` when the passive parts hide or show |
| `concept_ui:themeChanged` | client (local) | `function(sharedTheme)` when the look changes, same table as `GetSharedTheme()` |

The `concept_ui:theme`, `concept_ui:openEditor`, `concept_ui:demo`, `concept_ui:saveTheme` and `concept_ui:themeRequest` events are internal.

## Commands

| Command | Who | Notes |
| --- | --- | --- |
| `/editui` | everyone (Save for me), ACE `concept_ui.edit` (Save for everyone) | theme editor |
| `editui reset` | server console | back to `Config.Theme` |
| `/cuidemo` | `Config.Debug` or ACE `concept_ui.edit` | plays every part once |
| `/uitest <part>` | `Config.Debug` | one part: notify, prompt, keys, progress, circle, alert, input, context, menu, radial, skill |
| `cui_oxlib install`, `status`, `remove` | server console | the ox_lib hand-over |
| `cui_framework install`, `status`, `uninstall` | server console | the qb-core and es_extended hand-over, backups go to `backups/` |
| `/cuitest`, `/cstest` | ACE `concept_ui.edit` (`Config.Selftest.permission`) | self-test, writes `selftest_results.md`; `/cstest` also runs concept_chat's test (`Config.Selftest`) |
| Radial key (Z) | everyone | `Config.Radial.key`, rebindable in Key Bindings |

<!-- config-reference -->
## Config reference

Every setting in `config.lua`. The comments in the file say the same in more detail.

| Key | Default | What it does |
|---|---|---|
| `Config.Locale` | `'en'` | Language (en, hu, de, fr, es, it, pl, pt) |
| `Config.Accent` | `'#0055c4'` | Main colour, shared with concept_chat |
| `Config.Theme` | `{ preset = 'default' }` | Starting theme: preset, background, opacity, radius |
| `Config.Scale` | `1.0` | UI size |
| `Config.Debug` | `false` | Extra console lines and /uitest |
| `Config.Layout` | `see config` | Position of each part (notify, textui, progress, circle, context, skill, menu) |
| `Config.HudLayout` | `see config` | Layout overrides while concept_hud runs; false = ignore the HUD |
| `Config.HideOnPause` | `true` | Hide while the pause menu is open |
| `Config.FollowHud` | `true` | Hide while concept_hud is blocked |
| `Config.EditPermission` | `'concept_ui.edit'` | ACE that may save a look for everyone in /editui |
| `Config.PlayerThemes` | `true` | Players may save their own look; false = /editui admin only |
| `Config.FontAwesome` | `true` | Load Font Awesome icons (built-in icons when off or offline) |
| `Config.Colors` | `success, error, warning, info` | Colour per notification type (hex); primary = Accent if left out |
| `Config.Duration` | `5000` | Notification time in ms when the call gives none |
| `Config.MaxVisible` | `5` | Notifications shown at once per corner |
| `Config.Stack` | `true` | Repeat of a visible notification adds an x2 counter |
| `Config.Sound` | `enabled, volume, events` | UI sounds: enabled, volume and each event (notify, error, open, close, move, select) |
| `Config.Progress` | `{ cancelControl = 73, cancelKeyLabel = 'X' }` | Key that cancels a cancellable progress bar and its label |
| `Config.Radial` | `{ enabled = true, key = 'z', hold = false }` | Radial menu on/off, key, hold to open |
| `Config.Text` | `{}` | Override single words of the language file |
| `Config.Demo` | `{ command = 'cuidemo', permission = 'concept_ui.edit' }` | /cuidemo command and its ACE; false removes it |
| `Config.Selftest` | `{ enabled = true, command = 'cuitest', combined = 'cstest', permission = 'concept_ui.edit' }` | /cuitest and /cstest self-test, writes selftest_results.md/.json |
| `Config.OxLibAutoPatch` | `false` | Run cui_oxlib install on its own at start |
| `Config.OxLibHint` | `true` | Console hint while ox_lib still draws its own UI |
| `Config.Takeover` | `{ qb = true, esx = true, oxlib = true }` | Which framework UIs cui_framework hands over; false = leave alone |
<!-- /config-reference -->

<!-- config-reference -->
## Config reference

Every setting in `config.lua`. The comments in the file say the same in more detail.

| Key | Default | What it does |
|---|---|---|
| `Config.Locale` | `'en'` | Language (en, hu, de, fr, es, it, pl, pt) |
| `Config.Accent` | `'#0055c4'` | Main colour |
| `Config.Theme` | `{ preset = 'default' }` | Starting theme: preset, background, opacity, radius |
| `Config.Scale` | `1.0` | UI size |
| `Config.Debug` | `false` | Extra console lines and /uitest |
| `Config.Layout` | `see config` | Position of each part (notify, textui, progress, circle, context, skill, menu) |
| `Config.HudLayout` | `see config` | Layout overrides while concept_hud runs; false = ignore the HUD |
| `Config.HideOnPause` | `true` | Hide while the pause menu is open |
| `Config.FollowHud` | `true` | Hide while concept_hud is blocked |
| `Config.EditPermission` | `'concept_ui.edit'` | ACE that may save a look for everyone in /editui |
| `Config.PlayerThemes` | `true` | Players may save their own look; false = /editui admin only |
| `Config.FontAwesome` | `true` | Load Font Awesome icons (built-in icons when off or offline) |
| `Config.Colors` | `success, error, warning, info` | Colour per notification type (hex); primary = Accent if left out |
| `Config.Duration` | `5000` | Notification time in ms when the call gives none |
| `Config.MaxVisible` | `5` | Notifications shown at once per corner |
| `Config.Stack` | `true` | Repeat of a visible notification adds an x2 counter |
| `Config.Sound` | `enabled, volume, events` | UI sounds: enabled, volume and each event (notify, error, open, close, move, select) |
| `Config.Progress` | `{ cancelControl = 73, cancelKeyLabel = 'X' }` | Key that cancels a cancellable progress bar and its label |
| `Config.Radial` | `{ enabled = true, key = 'z', hold = false }` | Radial menu on/off, key, hold to open |
| `Config.Text` | `{}` | Override single words of the language file |
| `Config.Demo` | `{ command = 'cuidemo', permission = 'concept_ui.edit' }` | /cuidemo command and its ACE; false removes it |
| `Config.Selftest` | `{ enabled = true, command = 'cuitest', combined = 'cstest', permission = 'concept_ui.edit' }` | /cuitest and /cstest self-test, writes selftest_results.md/.json |
| `Config.OxLibAutoPatch` | `false` | Run cui_oxlib install on its own at start |
| `Config.OxLibHint` | `true` | Console hint while ox_lib still draws its own UI |
| `Config.Takeover` | `{ qb = true, esx = true, oxlib = true }` | Which framework UIs cui_framework hands over; false = leave alone |
<!-- /config-reference -->
