# Test matrix

The automated tests (`test/`) cover the pure Lua and JavaScript: input cleaning, layout, themes, languages and the ox_lib patch (also against the real ox_lib 3.39.0 files). This page is the in-game pass before a release. Fill in date, result and notes.

> TODO Kristof: the in-game pass and the resmon numbers below are yours to fill in.

## Setups

| # | Setup | Date | Result | Notes |
| --- | --- | --- | --- | --- |
| 1 | ox_core + ox_lib **patched** (`cui_oxlib install`) + concept_hud | 2026-10-31 | Partly: notify, prompt, progress seen working | Full pass below still open |
| 2 | ox_lib **not patched** (ox scripts keep ox_lib's UI, concept_ui's own exports work) | | | |
| 3 | `cui_oxlib remove` + restart: ox_lib's own UI back, no errors | | | |
| 4 | `stop concept_ui` while patched: ox_lib's own UI takes over | | | |
| 5 | Without ox_lib (QBCore or ESX server) | | | |
| 6 | Without concept_hud (default layout) | | | |
| 7 | Another HUD running (nothing overlaps in the default layout) | | | |
| 8 | FiveM's default `chat` still running (concept_ui's chat stays off, no double chat) | | | |
| 9 | ox_target with `extras/ox_target/web` | | | |

## Performance (`resmon`)

TODO Kristof: measure and fill in the Measured column.

The only always-running loop is the 250 ms visibility check in `client/layout.lua` (pause menu, concept_hud blocked). Menus and progress bars run a per-frame loop only while they are open.

| State | Target | Measured |
| --- | --- | --- |
| Nothing open | 0.00 ms | |
| Progress bar running | under 0.10 ms | |
| List menu open | under 0.10 ms | |
| Radial menu open | under 0.10 ms | |
| Chat open | under 0.05 ms | |

## Every part (`Config.Debug = true`, then `/uitest <part>`)

- [ ] `notify`: four types, `x2` stacking, the sound.
- [ ] `prompt` and `keys`: one key, three keys, hides cleanly.
- [ ] `progress` and `circle`: animation and prop, X cancels, ragdoll / death cancel.
- [ ] `alert`: mouse, Enter, Esc.
- [ ] `input`: every row type, required fields, Esc, numbers clamp.
- [ ] `context`: submenu, back, metadata, `onSelect` / event / serverEvent.
- [ ] `menu`: walk while open, left / right values, checkbox, Enter, Backspace / Esc, the phone and pause menu do not open.
- [ ] `radial`: Z opens and closes, the mouse picks a wedge, submenu and back, `keepOpen`, more than 8 items, `hold = true` picks on release, items go away when their resource stops.
- [ ] `skill`: hits, misses, wrong key.
- [ ] Start a progress with a prop (`/uitest progress` holds none, use a script with `prop`), `restart concept_ui` mid-way: the prop is gone from the hand.
- [ ] Chat: T, `/` hints, history, colour codes, `/chatmode`, two players, rate limit, the character's name on messages (`Config.Chat.names`).

## Themes and languages

- [ ] `/editui` as admin: each preset, colours, opacity, corners, size; **Save for everyone** reaches a second player at once; a rejoin keeps it.
- [ ] `/editui` as a player: **Save for me** only; kept after a rejoin; Reset + Save for me goes back to the server's look.
- [ ] `Config.PlayerThemes = false`: `/editui` refused for players.
- [ ] `editui reset` in the server console.
- [ ] `Config.Locale = 'hu'` (and one more language): every word translated.
- [ ] `Config.FontAwesome = false`: built-in icons only, nothing blank.
