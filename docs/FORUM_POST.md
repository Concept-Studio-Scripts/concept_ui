# [FREE] [STANDALONE] Concept UI: notifications, menus, dialogs, chat and more

A free, open-source UI package for FiveM by Concept Studio. One resource gives your server a matching look for notifications, prompts, progress bars, dialogs, menus, skill checks and the chat. Standalone, MIT licensed, no build step.

**Preview**

> GIF: notifications (`concept_ui_notify.gif`)
> GIF: list menu and radial menu
> GIF: progress bar and circle
> GIF: input dialog and alert
> GIF: context menu
> GIF: skill check
> GIF: chat
> GIF: theme editor (`/editui`)
> Video: full showcase (`concept_ui_showcase.mp4`)

## Features

- **Notifications** with four types, icons and `x2` stacking.
- **Interaction prompt** (`[E] Open`), several keys in one prompt.
- **Progress bar and circle** with animations, props and control locks.
- **Alert and input dialogs**: every input type (text, number, slider, checkbox, select, multi-select, date, time, colour).
- **Context menu, list menu and radial menu.**
- **Skill check.**
- **Chat** that replaces FiveM's default one and keeps the same events, with command hints and three display modes.
- **Themes:** default, glass, midnight and light, any main colour, panel colour, corners and size.
- **In-game editor** (`/editui`): admins save a look for everyone, players can save their own.
- **Eight languages:** English, Hungarian, German, French, Spanish, Italian, Polish, Portuguese.
- **ox_lib compatible:** the same options and return values. `cui_oxlib install` sends every ox_lib script's UI here, on any ox_lib version.
- **ox_target:** an optional matching eye that follows the theme.
- **Concept HUD and Concept Bridge** aware, but neither is required.

## Install

1. Download the zip from GitHub Releases and put `concept_ui` in `resources`.
2. `ensure concept_ui` early in `server.cfg`, before the scripts that use it.
3. Remove `ensure chat` (FiveM's default chat).
4. ox_lib servers: run `cui_oxlib install` in the server console once, then restart.
5. Optional: copy `extras/ox_target/web` over `ox_target/web`.
6. Optional: `add_ace group.admin concept_ui.edit allow` for `/editui`.

## Links

- GitHub: (link)
- Docs: the README in the repository
- Concept Studio store: https://store.conceptstudio.store
- Discord (support): https://discord.com/invite/HPTZzHHwe6

| | |
|---|---|
| Code is accessible | Yes |
| Subscription-based | No |
| Lines (approximately) | ~7,000 (Lua 2,800, JavaScript 2,500, CSS 1,600) |
| Requirements | None (ox_lib, ox_target, concept_hud, concept_bridge optional) |
| Support | Yes (Discord) |
