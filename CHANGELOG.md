# Changelog

## 1.0.0 (YYYY-MM-DD)

<!-- TODO Kristof: set the release date. -->

### Added

- concept_bridge 1.0.0 or newer is required (`dependency 'concept_bridge'`). The framework name and data come from the bridge. The startup line and the `/cstest` report show the bridge version.
- The README in eight languages (`docs/README.<lang>.md`). The zip now has `docs/`.
- Everything scales with the screen resolution (1920 x 1080 base) times the theme size, so 1440p and 4K screens get a matching size without editing the theme.
- `cui_framework install | status | uninstall`: QBCore and ESX notifications (and ox_lib, same as `cui_oxlib`) show in concept_ui. One guarded line per framework, a backup in `backups/`, a warning at start while a framework is not covered (`Config.Takeover`). `extras/esx_notify` is a stand-in for ESX's own esx_notify, so ESX needs no edits at all.
- `/cuitest` and `/cstest`: one command tests every part in game with captions and yes / no questions, checks exports, ox_lib return values, focus and props, sweeps themes, sizes, languages and unicode, measures frame times, and writes `selftest_results.md` and `.json`. `/cstest` runs concept_chat's test too. Settings in `Config.Selftest`; docs/TEST_MATRIX.md is now four steps.
- Text limits count characters, not bytes. Long text is cut on a character boundary, so accents, Cyrillic or emoji never end in a broken `�` (`CUI.Cut`, `CUI.Len`).
- Enter is ignored while a Chinese, Japanese or Korean input method is still composing.
- Right-to-left text (Arabic, Hebrew) picks its own direction. Long words wrap instead of leaving the box, and long prompt labels end in `…`.
- The radial menu key name in the FiveM key settings is translated.
- Text stays readable in every theme and colour: it follows the panel's real brightness (a light panel picked in `/editui` gets dark text, a dark one on the light theme light text), the main colour as text is lightened or darkened until it reads on the panel, text on a light main colour (yellow) turns dark, secondary text gets stronger on mid-grey panels, and placeholders, the required star and the skill check letter read on light panels.
- Lighter under load: notifications that arrive together go in once per frame (one sound, one layout; a card pushed out at once is never drawn), and the progress bar and circle only rewrite their percent when the number changes. A burst of 50 notifications went from about 80 ms of page work to under 1 ms to queue plus one batch.
- A select list in the input dialog grows open and shrinks closed (about 0.2 s) instead of making the dialog jump; its arrow turns at once.
- One theme for concept_ui and concept_chat: the same presets and values, the `concept_ui:themeChanged` event and `GetSharedTheme` export, listed in docs/THEMES.md.
- `/cuidemo` now also shows the prompt and a chat step (any chat; concept_chat plays its own demo). Command name and ACE in `Config.Demo`.
- A startup line in the server console (version, framework, chat, ox_lib, concept_hud), a small logger, and debug notes with `Config.Debug`.
- Quick start and Troubleshooting in the README. config.lua starts with the settings most servers change.
- No chat in this package. The chat is its own resource, concept_chat, so concept_ui runs next to any chat.

- Notifications with `x2` stacking, the `[E]` prompt with one or several keys, progress bar and circle, alert and input dialogs, context, list and radial menus, and skill check.
- The same options and return values as ox_lib, plus the ESX and QBCore notify shape.
- Three themes (default, midnight, light) with any main colour, panel colour and opacity, corner size and UI size.
- `/editui`, an in-game editor with a live preview. Players save a look for themselves; admins save one for everyone.
- Short UI sounds made in the page, each one switchable with its own volume.
- Controller support for the list, context and radial menus and the alert.
- Eight languages: English, Hungarian, German, French, Spanish, Italian, Polish and Portuguese.
- `cui_oxlib install`, which hands ox_lib's UI to concept_ui on any ox_lib version, with an optional automatic patch after ox_lib updates.
- A matching ox_target eye in `extras/ox_target` that follows the theme.
- Concept HUD support (optional).
- `/cuidemo`, which plays every part once.
