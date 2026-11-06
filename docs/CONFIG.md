# Configuration

[README](../README.md) · [Components](COMPONENTS.md) · [Themes](THEMES.md) · [Switching](SWITCHING.md) · [Config](CONFIG.md) · [Troubleshooting](TROUBLESHOOTING.md) · [API](API.md)

`config.lua` explained. The comments in the file say the same in more detail.

## Config

`config.lua` starts with the settings most servers change: language, main colour, theme, size and `Config.Debug`. Below that: layout and HUD layout, hiding on pause and with the HUD, the editor permission and player themes, Font Awesome, colours per notification type, notification duration, count and `x2` stacking, sounds, the progress cancel key, the radial menu key, single-word text changes, the demo command and the ox_lib patch options.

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

## Languages

`Config.Locale`: `en`, `hu`, `de`, `fr`, `es`, `it`, `pl` or `pt` (files in `locales/`). Missing words fall back to English. Change single words with `Config.Text`, for example `Config.Text = { cancel = 'Nope' }`. All eight files have the same words (the Lua test checks it). `en` and `hu` are checked by us; the other six are not yet reviewed by native speakers, corrections are welcome. `pt` is Brazilian Portuguese, worded to read naturally in Portugal too where possible. To add a language, copy `locales/en.lua`, translate it and set `Config.Locale` to its code.

## Sounds

Short UI sounds are made in the page (no sound files): a notification, an error, a menu opening and closing, moving between options and picking one. `Config.Sound.volume` sets the volume for all of them, and each event is `true`, `false` or its own volume. Nothing plays while the UI is hidden.

## Controllers

With a gamepad, the d-pad, A and B work like the arrow keys, Enter and Esc in the list menu, the context menu and the alert, and the radial menu follows the left stick. The input dialog needs a keyboard for text. The loop that reads the controller only runs while one of these is open.

## Console and debug

At start the server console gets one line with the version and what concept_ui found:

```
[concept_ui] 1.0.0 | bridge: 1.1.1 | framework: qbx_core | chat: concept_chat | ox_lib: 3.39.0 (patched) | concept_hud: yes
```

Real problems (a menu id that does not exist, a callback that errors) always print as a yellow or red line. `Config.Debug = true` adds a few notes about missing optional resources and the `/uitest` command. With it off, nothing else is printed.

## Performance

The only loop that always runs is a 250 ms visibility check (pause menu, concept_hud blocked) in `client/layout.lua`. Menus and progress bars run a per-frame loop only while they are open; everything else waits for events. The in-game `resmon` numbers are tracked in [TEST_MATRIX.md](TEST_MATRIX.md).
