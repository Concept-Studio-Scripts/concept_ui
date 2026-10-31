# Changelog

## 1.0.0 (unreleased)

First release.

### Parts

- Notifications (with `x2` stacking), the `[E]` interaction prompt (several keys in one prompt), progress bar and circle, alert dialog, input dialog (every ox_lib row type), context menu, list menu, radial menu, skill check and a chat that replaces FiveM's default one.
- The same options and return values as ox_lib, plus the ESX / QBCore notify shape.

### Look

- Flat, game-style design in the Concept Studio look.
- Four themes (default, glass, midnight, light), any main colour, panel colour and opacity, corners and size.
- `/editui`: an in-game editor with a live preview that saves the theme for every player (ACE `concept_ui.edit`).
- Font Awesome icons (optional, loaded from jsDelivr), with a built-in icon set as fallback.
- Eight languages: English, Hungarian, German, French, Spanish, Italian, Polish, Portuguese.

### Works with

- Concept HUD: its own layout while the HUD runs, and hides with it.
- Concept Bridge: picked for notify, help text, progress bar, menu and input.
- ox_lib: `cui_oxlib install` hands ox_lib's UI to concept_ui on any ox_lib version (`Config.OxLibAutoPatch` redoes it after updates).
- ox_target: a matching eye in `extras/ox_target` that follows the theme.
