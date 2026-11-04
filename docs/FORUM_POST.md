> Note for Kristof: this is a draft. Rewrite it in your own words before posting, and post it yourself. Concept UI is free. The download is the GitHub release zip; the Cfx rules also allow Discord (support only) and YouTube links. The repo stays private until you have tested it and changed the visibility yourself. Delete this note.

# [FREE] Concept UI: notifications, menus, dialogs and more

Concept UI is a free, open-source UI package for FiveM by Concept Studio. One resource gives your server one look for notifications, prompts, progress bars, dialogs, menus and skill checks. MIT licensed, no build step.

Questions, ideas or help: our Discord, https://discord.com/invite/HPTZzHHwe6. You do not need it to download or run the script; the download is further down.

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
![Theme editor](concept_ui_editor.gif)

Full showcase video: `concept_ui_showcase.mp4`

TODO Kristof: replace the GIFs and video with your own in-game recordings if you make new ones.

## What's in it

- Notifications in four types with icons; a repeated message shows a `x2` counter instead of a second card.
- An `[E]` prompt, with several keys in one prompt when you need them.
- A progress bar and a progress circle with animations, props and control locks.
- Alert and input dialogs. The input dialog has every ox_lib field type: text, number, slider, checkbox, select, multi-select, date, time and colour.
- Context, list and radial menus. The list menu lets players keep walking, and the radial menu picks the wedge you point at.
- A skill check.
- Three themes (default, midnight, light) and any main colour. `/editui` changes the look in game: players save their own, admins save one for everyone.
- Quiet UI sounds you can switch per event, controller support in the menus, and eight languages.
- ox_lib compatible calls. `cui_oxlib install` sends every ox_lib script's UI to Concept UI, on any ox_lib version.
- An optional matching ox_target eye that follows the theme.
- Works on ox_core, Qbox, QBCore, ESX and servers with no framework, through Concept Bridge.
- Works next to Concept HUD and moves out of its way.

## Requirements

- Concept Bridge 1.0.0 or newer (free, GPL-3.0): https://github.com/Concept-Studio-Scripts/concept_bridge
- What the bridge needs: server artifacts 6116 or newer, OneSync, ox_lib and oxmysql.
- Optional: ox_target, Concept HUD, Concept Chat.

## Install

1. Install Concept Bridge and what it needs.
2. Download the zip below and put `concept_ui` in your `resources` folder.
3. In `server.cfg`, after the bridge and before the scripts that use it:

```
ensure oxmysql
ensure ox_lib
# your framework and inventory
ensure concept_bridge
ensure concept_ui
add_ace group.admin concept_ui.edit allow
```

4. Run `cui_oxlib install` in the server console once and restart, so ox_lib scripts use Concept UI too.
5. If you like, copy `extras/ox_target/web` over `ox_target/web` for the matching eye.
6. In game, `/cuidemo` shows every part and `/cstest` tests them.

The README is in English, Hungarian, German, Spanish, French, Italian, Polish and Portuguese.

## Performance

TODO Kristof: resmon numbers from `docs/TEST_MATRIX.md`.

| State | resmon |
| --- | --- |
| Idle | TODO |
| Progress bar | TODO |
| List menu open | TODO |
| Radial menu open | TODO |

## Download

Download (zip, free): https://github.com/Concept-Studio-Scripts/concept_ui/releases/latest
Source and docs: https://github.com/Concept-Studio-Scripts/concept_ui
Preview video: TODO Kristof: YouTube link
Support: https://discord.com/invite/HPTZzHHwe6

| | |
|---|---|
| Code is accessible | Yes |
| Subscription-based | No |
| Lines (approximately) | 8,000 (Lua, JavaScript, CSS and HTML, without tests) |
| Requirements | concept_bridge (which needs ox_lib and oxmysql) |
| Support | Yes (Discord) |

## More from Concept Studio

- Concept Chat, a chat in the same look, also free: TODO Kristof: link to the Concept Chat forum post once it is up. Download: https://github.com/Concept-Studio-Scripts/concept_chat/releases/latest
- Concept HUD and more on the store: https://store.conceptstudio.store
