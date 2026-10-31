# Changelog

## 1.0.0 (YYYY-MM-DD)

<!-- TODO Kristof: set the release date. -->

### Added

- Notifications with `x2` stacking, the `[E]` prompt with one or several keys, progress bar and circle, alert and input dialogs, context, list and radial menus, skill check, and a chat that replaces FiveM's default one.
- The same options and return values as ox_lib, plus the ESX and QBCore notify shape.
- Chat messages show the character's name from ox_core, QBCore, Qbox or ESX, with name modes, a fallback order and a name format.
- The chat works as a drop-in for FiveM's default chat: `provide 'chat'`, `_chat:messageEntered`, message hooks, chat modes, `chat:init`, templates with params, and `extras/chat` for `exports.chat:*`.
- Optional `/me`, `/do`, `/ooc` and `/looc` with a distance each, off by default.
- Three themes (default, midnight, light) with any main colour, panel colour and opacity, corner size and UI size.
- `/editui`, an in-game editor with a live preview. Players save a look for themselves; admins save one for everyone.
- Short UI sounds made in the page, each one switchable with its own volume.
- Controller support for the list, context and radial menus and the alert.
- Eight languages: English, Hungarian, German, French, Spanish, Italian, Polish and Portuguese.
- `cui_oxlib install`, which hands ox_lib's UI to concept_ui on any ox_lib version, with an optional automatic patch after ox_lib updates.
- A matching ox_target eye in `extras/ox_target` that follows the theme.
- Concept HUD and Concept Bridge support. Neither is required.
- `/cuidemo`, which plays every part once.
