# Testing in game

The automated tests (`test/`) cover the pure Lua and JavaScript. This list is the in-game pass before a release. Write the date, server and result next to each line.

## Setup

- [ ] `ensure concept_ui` before the bridge and the scripts that use it, `ensure chat` removed.
- [ ] `Config.Debug = true` for `/uitest`.
- [ ] `add_ace group.admin concept_ui.edit allow` for `/editui`.

## Every part (`/uitest <part>`)

- [ ] `notify`: four types, `x2` stacking, the sound.
- [ ] `prompt` and `keys`: one key, three keys, hides cleanly.
- [ ] `progress` and `circle`: animation and prop, X cancels, ragdoll / death cancel.
- [ ] `alert`: mouse, Enter, Esc.
- [ ] `input`: every row type, required fields, Esc, numbers clamp.
- [ ] `context`: submenu, back, metadata, `onSelect` / event / serverEvent.
- [ ] `menu`: walk while open, left / right values, checkbox, Enter, Backspace / Esc, no phone or pause menu opening.
- [ ] `radial`: Z opens, the mouse picks a wedge, submenu and back, `keepOpen`, more than 8 items, the item goes away when its resource stops.
- [ ] `skill`: hits, misses, wrong key.
- [ ] Chat: T, `/` hints, history, colour codes, `/chatmode`, two players, rate limit.

## Themes

- [ ] `/editui` as admin: each preset, colours, opacity, corners, size; Save reaches a second player at once; a rejoin keeps it.
- [ ] `/editui` as a normal player: refused.
- [ ] `editui reset` in the console.
- [ ] `Config.Locale = 'hu'` (and one more language): every word translated.
- [ ] `Config.FontAwesome = false`: built-in icons only, nothing blank.

## With other resources

- [ ] With ox_lib, patched (`cui_oxlib install` + restart): ox_inventory notify, ox_doorlock prompt, an ox progress bar, an `inputDialog`, a `registerMenu`, an `addRadialItem` script.
- [ ] With ox_lib, `cui_oxlib remove` + restart: ox_lib's own UI is back, no errors.
- [ ] `stop concept_ui` while patched: ox_lib's own UI takes over, no errors.
- [ ] Without ox_lib (QBCore or ESX server): everything works, no console warnings.
- [ ] With Concept HUD: HUD layout used, hides with the HUD.
- [ ] With another HUD (for example ps-hud or jg-hud): nothing overlaps in the default layout.
- [ ] ox_target with `extras/ox_target/web`: eye, options, click, follows `/editui` colour.

## Performance

- [ ] `resmon`, nothing open: concept_ui 0.00 ms.
- [ ] `resmon`, list menu or radial open: under 0.10 ms.
- [ ] `resmon`, progress bar running: under 0.10 ms.

## Results

| Date | Server | Who | Result |
| --- | --- | --- | --- |
| | | | |
