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

### Chat

| Export | Returns | Notes |
| --- | --- | --- |
| `AddChatMessage(message)` | | the `chat:addMessage` shape |
| `ClearChat()` | | |
| `IsChatOpen()` | boolean | |
| `CloseChat()` | | |
| `SetChatMode(mode, save)` | boolean | `fade`, `always`, `hidden`; `save` keeps it for the player |
| `GetChatMode()` | mode | |
| `addMessage(message)`, `addSuggestion(name, help, params)`, `removeSuggestion(name)`, `addTemplate(id, html)` | | the default chat's export names, also `exports.chat:*` with `extras/chat` |

### Layout, visibility, theme

| Export | Returns | Notes |
| --- | --- | --- |
| `SetLayout(changes)` | | `{ notify = 'top-left', ... }`, `false` puts a part back |
| `GetLayout()` | table | |
| `SetHidden(state, reason)` | | stacks per resource and reason |
| `IsHidden()` | boolean | |
| `SetTheme(theme)` | | for this player until they rejoin; `nil` drops it |
| `GetTheme()` | table | `{ preset, accent, background, opacity, radius, scale }` |

## Server exports

| Export | Notes |
| --- | --- |
| `Notify(target, ...)` | `target` is a player id or `-1` for everyone, then the same arguments as the client export |
| `addMessage(target, message)` | a chat message to a player or `-1`; `addMessage(message)` goes to everyone |
| `registerMessageHook(fn)` | `fn(source, outMessage, hookRef)` for every player message; `hookRef.updateMessage(t)`, `cancel()`, `setSeObject(ace)`, `setRouting(target)` |
| `registerMode({ name, displayName, color, seObject, cb })` | a chat mode players pick with Tab; `cb` works like a hook for that mode |
| `unregisterMode(name)` | |

## Events

| Event | Side | Notes |
| --- | --- | --- |
| `concept_ui:notify` | client (net) | `TriggerClientEvent('concept_ui:notify', id, data)` |
| `concept_ui:hiddenChanged` | client (local) | `function(hidden)` when the passive parts hide or show |
| `chat:addMessage`, `chatMessage`, `chat:addSuggestion`, `chat:addSuggestions`, `chat:removeSuggestion`, `chat:addTemplate`, `chat:clear` | client | the default chat's events |
| `chatMessage` | server | the default chat's event; other scripts can `CancelEvent()` it |
| `_chat:messageEntered` | server | a player message (author, colour, text, mode), as the default chat sends it |
| `chat:init` | server | the client asks for its modes and commands once it runs |
| `chat:addMode`, `chat:removeMode` | client | the modes from `registerMode` |

The `concept_ui:theme`, `concept_ui:openEditor`, `concept_ui:demo`, `concept_ui:saveTheme` and `concept_ui:themeRequest` events are internal.

## Commands

| Command | Who | Notes |
| --- | --- | --- |
| `/editui` | everyone (Save for me), ACE `concept_ui.edit` (Save for everyone) | theme editor |
| `editui reset` | server console | back to `Config.Theme` |
| `/cuidemo` | `Config.Debug` or ACE `concept_ui.edit` | plays every part once |
| `/uitest <part>` | `Config.Debug` | one part: notify, prompt, keys, progress, circle, alert, input, context, menu, radial, skill |
| `/chatmode [mode]` | everyone | `Config.Chat.modeCommand` |
| `/me`, `/do`, `/ooc`, `/looc` | everyone, when on | `Config.Chat.commands`, off by default |
| `say <text>` | server console | a message from the console |
| `cui_oxlib install`, `status`, `remove` | server console | the ox_lib hand-over |
| Radial key (Z) | everyone | `Config.Radial.key`, rebindable in Key Bindings |
| Chat key (T) | everyone | `Config.Chat.key`, rebindable |
