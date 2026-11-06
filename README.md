# Concept UI

A free UI package for FiveM by Concept Studio. Notifications, interaction prompts, progress bars, dialogs, menus and skill checks in one flat, game-style look, with three themes and an in-game editor. The calls take the same options as ox_lib, so switching is mostly a rename, and `cui_oxlib install` moves every ox_lib script over without editing them.

![Concept UI: notifications, context menu, input dialog and radial menu](docs/images/preview.jpg)

English · [Magyar](docs/README.hu.md) · [Deutsch](docs/README.de.md) · [Español](docs/README.es.md) · [Français](docs/README.fr.md) · [Italiano](docs/README.it.md) · [Polski](docs/README.pl.md) · [Português](docs/README.pt.md)

## What is in it

- Notifications with stacking (`x2`), an interaction prompt with several keys, a progress bar and circle
- Alert and input dialogs, context menus with submenus, keyboard list menus, a radial menu and skill checks
- Three themes (default, midnight, light), any main colour, and `/editui` to change the look in game, for yourself or for the whole server
- Hand-over for scripts you cannot edit: ox_lib, QBCore and ESX notifications, plus an ox_target eye in the same look
- Scales with the screen resolution, text stays readable on any colour, eight languages, UI sounds and controller support
- `/cuidemo` shows every part once, `/cstest` tests everything in game

The chat is a separate free resource: [concept_chat](https://github.com/Concept-Studio-Scripts/concept_chat).

## Requirements

- [concept_bridge](https://github.com/Concept-Studio-Scripts/concept_bridge) 1.0.0 or newer (free). It needs ox_lib, oxmysql, OneSync and server artifacts 6116 or newer.
- A framework is optional: ox_core, Qbox, QBCore and ESX are found through the bridge.

## Install

1. Install concept_bridge.
2. Put the `concept_ui` folder in `resources` (keep the name) and add it to `server.cfg` after the bridge and before the scripts that use it:

   ```cfg
   ensure oxmysql
   ensure ox_lib
   # your framework and inventory here
   ensure concept_bridge
   ensure concept_ui
   add_ace group.admin concept_ui.edit allow
   ```

3. Run `cui_oxlib install` once in the server console and restart, so ox_lib scripts use this UI too.
4. Join and type `/cuidemo`.

## Use it in a script

```lua
exports.concept_ui:Notify({ title = 'Payment received', description = 'You were paid $1,250.', type = 'success' })

if exports.concept_ui:Progress({ label = 'Picking the lock', duration = 5000, canCancel = true }) then
    exports.concept_ui:ShowTextUI('Open the door', { key = 'E' })
end
```

Every part with examples: [docs/COMPONENTS.md](docs/COMPONENTS.md).

## Commands

| Command | Who | What it does |
| --- | --- | --- |
| `/editui` | players, admins | The theme editor. Save for me, or Save for everyone with `concept_ui.edit` |
| `/cuidemo` | `concept_ui.edit` | Shows every part once |
| `/cstest` | `concept_ui.edit` | Tests everything in game and writes a report |
| `cui_oxlib install` / `status` / `remove` | server console | Send every ox_lib script's UI here |
| `cui_framework install` / `status` / `uninstall` | server console | The same for QBCore and ESX notifications |
| `editui reset` | server console | Back to the look in `config.lua` |

## Documentation

| Page | What is in it |
| --- | --- |
| [Components](docs/COMPONENTS.md) | Notifications, prompt, progress, dialogs, menus, skill check, layout and hiding |
| [Themes](docs/THEMES.md) | Presets, `/editui`, theme values for scripts |
| [Switching](docs/SWITCHING.md) | From ox_lib, ESX or QBCore, ox_target, Concept Bridge and Concept HUD |
| [Configuration](docs/CONFIG.md) | Every setting in `config.lua`, languages, sounds, controllers, console |
| [Troubleshooting](docs/TROUBLESHOOTING.md) | Common problems |
| [API](docs/API.md) | Every export, event and command |
| [ox_lib coverage](docs/OX_LIB_COVERAGE.md) | What each ox_lib function and option does here |
| [Development](docs/DEVELOPMENT.md) | Code layout, tests, release zip |

## Support

Made by Concept Studio. More scripts: [store.conceptstudio.store](https://store.conceptstudio.store). Questions and updates: [Discord](https://discord.com/invite/HPTZzHHwe6).

## License

Free and open source. Code: MIT (see `LICENSE`). `extras/ox_target` is based on ox_target's page (MIT, Overextended). Fonts: Barlow, Barlow Condensed and Syne, SIL OFL 1.1. Font Awesome Free loads from jsDelivr when enabled (icons CC BY 4.0, fonts OFL). See `THIRD_PARTY_LICENSES.md`.
