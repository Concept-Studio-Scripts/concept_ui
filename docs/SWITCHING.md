# Switching to concept_ui

[README](../README.md) · [Components](COMPONENTS.md) · [Themes](THEMES.md) · [Switching](SWITCHING.md) · [Config](CONFIG.md) · [Troubleshooting](TROUBLESHOOTING.md) · [API](API.md)

How to move scripts over from ox_lib, ESX or QBCore, including the ones you cannot edit.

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

### Framework notifications (QBCore, ESX, Qbox)

qb-core and es_extended show their own notifications, so a script that calls `QBCore.Functions.Notify` or `ESX.ShowNotification` (or `/ear` on QB) would not use concept_ui. In the **server console**:

```
cui_framework install     adds one line to QBCore.Functions.Notify and ESX.ShowNotification, and does cui_oxlib install
cui_framework status      says for qb-core, es_extended and ox_lib whether they come here
cui_framework uninstall   takes the lines out again
```

Restart the whole server after install or uninstall (these are core resources). Running install twice changes nothing. Before a file is changed, a copy goes to `concept_ui/backups`. The line only sends the call here while `concept_ui` is started, so if you stop it, the framework's own notifications come back. QB types are mapped (`primary`, `police`, `ambulance` become `info`), and the `{ text, caption }` form becomes description and title. Players with the ACE `command.cui_framework` can run it too.

A framework update replaces its files and with that the line. The server console tells you at start when a framework still shows its own notifications; run `cui_framework install` again then. Turn a framework off in `Config.Takeover` to leave it alone.

ESX: instead of the patch you can use `extras/esx_notify`, a stand-in for ESX's own `esx_notify` resource. Swap the folders and es_extended stays untouched, so updates don't undo it (see its README). `cui_framework status` shows ESX as covered then.

Qbox: qbx_core shows its notifications through ox_lib, so the ox_lib part covers it.

## ox_target

`extras/ox_target/web` is ox_target's eye in this look: a small ring that fills with the main colour, and the options as slanted cards with Font Awesome icons. Copy it over `ox_target/web` (keep a copy of the original) and restart ox_target. It uses ox_target's own events, so nothing else changes. While `concept_ui` runs, the eye follows its theme (main colour, panels, corners, size), including changes from `/editui`; without it, it stays Concept blue.

The eye asks concept_ui for its theme with a NUI callback. A server that turns on FiveM's strict NUI callbacks blocks that request; the eye then stays in the default Concept blue and everything else works.

## Concept Bridge

concept_ui needs [Concept Bridge](https://github.com/Concept-Studio-Scripts/concept_bridge) 1.0.0 or newer. The bridge tells concept_ui which framework runs (shown in the startup line and the `/cstest` report), so concept_ui itself has no framework code.

FiveM cannot check versions in `dependency`, so an older bridge is not caught at start. Use 1.0.0 or newer.

From the next bridge release, the bridge picks `concept_ui` automatically for notifications, help text (`[E]` prompts), progress bars, menus and input dialogs when it is running, so every script that goes through the bridge uses this UI with no changes. To keep another UI for one of them, set its choice in the bridge's settings (`Notify`, `HelpText`, `ProgressBarSystem`, `MenuSystem`, `InputSystem`).

## Concept HUD

While `concept_hud` runs, `Config.HudLayout` moves the parts that would sit on top of it: notifications go center-right (the HUD has money and ID top-right) and the prompt goes to the bottom. It switches back when the HUD stops. Set `Config.HudLayout = false` to ignore the HUD.

With `Config.FollowHud = true`, the passive parts also hide whenever the HUD is blocked (`exports.concept_hud:SetBlocked`), so character select, clothing menus and cutscenes stay clean.
