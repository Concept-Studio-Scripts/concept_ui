# [FREE] [STANDALONE] Concept UI: notifications, menus, dialogs, chat and more

Concept UI is a free, open-source UI package for FiveM by Concept Studio. One resource gives your server one look for notifications, prompts, progress bars, dialogs, menus, skill checks and the chat. It is standalone, MIT licensed and has no build step.

## Preview

Upload these from `concept_ui_media` when posting, all recorded in the default theme:

![Notifications](concept_ui_notify.gif)
![Progress bar](concept_ui_progress.gif)
![Progress circle](concept_ui_circle.gif)
![Context menu](concept_ui_context.gif)
![List menu](concept_ui_menu.gif)
![Radial menu](concept_ui_radial.gif)
![Alert](concept_ui_alert.gif)
![Input dialog](concept_ui_input.gif)
![Skill check](concept_ui_skill.gif)
![Chat](concept_ui_chat.gif)
![Theme editor](concept_ui_editor.gif)

Full showcase video: `concept_ui_showcase.mp4`

TODO Kristof: replace the GIFs and video with your own in-game recordings if you make new ones.

## Performance

TODO Kristof: resmon numbers from `docs/TEST_MATRIX.md` (idle, and with several parts open).

## What's in it

- Notifications in four types with icons; a repeated message shows a `x2` counter instead of a second card.
- An `[E]` prompt, with several keys in one prompt when you need them.
- A progress bar and a progress circle with animations, props and control locks.
- Alert and input dialogs. The input dialog has every ox_lib field type: text, number, slider, checkbox, select, multi-select, date, time and colour.
- Context, list and radial menus. The list menu lets players keep walking, and the radial menu picks the wedge you point at.
- A skill check.
- A chat that replaces FiveM's default one and listens to the same events, with command hints and three display modes.
- Three themes (default, midnight, light) and any main colour. `/editui` changes the look in game: players save their own, admins save one for everyone.
- Quiet UI sounds you can switch per event, controller support in the menus, and eight languages.
- ox_lib compatible calls. `cui_oxlib install` sends every ox_lib script's UI to Concept UI, on any ox_lib version.
- An optional matching ox_target eye that follows the theme.
- Works next to Concept HUD and Concept Bridge, and needs neither.

## Install

1. Download the zip from GitHub Releases and put `concept_ui` in your `resources` folder.
2. Add `ensure concept_ui` to `server.cfg`, before the scripts that use it.
3. Remove `ensure chat` (FiveM's default chat). If a script on your server has `dependency 'chat'`, keep the default chat instead and set `Config.Chat.enabled = false`.
4. On an ox_lib server, run `cui_oxlib install` in the server console once and restart.
5. If you like, copy `extras/ox_target/web` over `ox_target/web` for the matching eye.
6. Give admins `add_ace group.admin concept_ui.edit allow` so they can save a theme for everyone.

## Links

GitHub: https://github.com/Concept-Studio-Scripts/concept_ui
Documentation: the README and the `docs` folder in the repository.
More scripts: https://store.conceptstudio.store
Support: https://discord.com/invite/HPTZzHHwe6

| | |
|---|---|
| Code is accessible | Yes |
| Subscription-based | No |
| Lines (approximately) | 7,500 |
| Requirements | None (ox_lib, ox_target, concept_hud and concept_bridge are optional) |
| Support | Yes (Discord) |
