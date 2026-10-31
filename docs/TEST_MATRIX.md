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
| 8 | concept_chat, FiveM's default chat, or another chat next to concept_ui (no clash) | | | |
| 9 | ox_target with `extras/ox_target/web` | | | |
| 10 | concept_ui + concept_chat: `/editui` change shows in the chat too; `stop concept_ui` puts the chat back on its own config | | | |
| 11 | Startup line in the server console shows the right framework, chat, ox_lib and HUD; with `Config.Debug = false` no other concept_ui lines | | | |
| 12 | `/cuidemo` as admin plays every part incl. the chat step; as a normal player it says no access | | | |
| 13 | Unicode and long text: notify, prompt, progress, menu and input with `Árvíztűrő tükörfúrógép`, Cyrillic, Arabic, emoji and a 300 letter word. Nothing spills out of its box, no `�` at the cut, Arabic lines read right to left. Check at 1080p, 1440p, ultrawide and `Config.Scale` 0.8 / 1.2, with `Config.Locale = 'de'` | | | |

## Performance (`resmon`)

TODO Kristof: measure and fill in the Measured column.

The only always-running loop is the 250 ms visibility check in `client/layout.lua` (pause menu, concept_hud blocked). Menus and progress bars run a per-frame loop only while they are open.

| State | Target | Measured |
| --- | --- | --- |
| Nothing open | 0.00 ms | |
| Progress bar running | under 0.10 ms | |
| List menu open | under 0.10 ms | |
| Radial menu open | under 0.10 ms | |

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

## Themes and languages

- [ ] `/editui` as admin: each preset, colours, opacity, corners, size; **Save for everyone** reaches a second player at once; a rejoin keeps it.
- [ ] `/editui` as a player: **Save for me** only; kept after a rejoin; Reset + Save for me goes back to the server's look.
- [ ] `Config.PlayerThemes = false`: `/editui` refused for players.
- [ ] `editui reset` in the server console.
- [ ] `Config.Locale = 'hu'` (and one more language): every word translated.
- [ ] `Config.FontAwesome = false`: built-in icons only, nothing blank.

## Magyar tesztlap (játékon belül)

Kristóf, ezt menet közben töltsd ki. Minden sorhoz dátum, OK / hiba, és ha hiba, egy mondat arról, mit láttál.

### Előkészítés

1. `server.cfg`: `ensure concept_ui` a többi UI-t használó script előtt.
2. `config.lua`: `Config.Debug = true` a teszt idejére, utána vissza `false`-ra.
3. Szerver konzol: `restart concept_ui`, és nézd meg, hogy nincs piros hiba.
4. Játékban F8, ott `resmon 1` a mérésekhez.

### Felállások

Mindegyiknél futtasd le: `/cuidemo`, aztán `/uitest notify`, `/uitest progress`, `/uitest menu`, `/uitest radial`, `/uitest input`.

| Felállás | Hogyan | Dátum | Eredmény |
| --- | --- | --- | --- |
| concept_hud-dal | `ensure concept_hud` a concept_ui után. Az értesítések jobb középen, a prompt alul, semmi nem lóg rá a HUD-ra | | |
| concept_hud nélkül | `stop concept_hud`, majd `restart concept_ui`. Minden a `Config.Layout` szerinti helyre kerül | | |
| HUD menet közben leáll | concept_hud fut, aztán konzolban `stop concept_hud`. A részek visszaugranak az alap helyükre | | |
| ox_lib-bel, patch-csel | `cui_oxlib install`, szerver restart. ox_inventory vagy ox_doorlock értesítése már ebben a kinézetben jön | | |
| ox_lib-bel, patch nélkül | `cui_oxlib remove`, restart. Az ox scriptek az ox_lib saját UI-ját mutatják, a `/uitest` parancsok működnek | | |
| ox_lib nélkül | `stop ox_lib` vagy QBCore / ESX szerver. Nincs hiba a konzolban, a `/uitest` parancsok működnek | | |
| Kontroller | Csatlakoztatott gamepad. `/uitest menu`: fel / le lépked, A választ, B vissza. `/uitest radial` is, `/uitest input` mezők között lépked | | |
| Chat nyitva | concept_chat vagy más chat fut. T-vel nyisd meg a chatet, közben jöjjön egy `/uitest notify`. Az értesítés látszik, a chat gépelés nem akad meg, Esc után a menü nyitható | | |
| Szünet menü | Esc menü egy nyitott prompt vagy progress alatt. Eltűnik, visszalépés után újra látszik | | |
| Restart közben | `/uitest progress` prop-pal futó scriptből, közben konzol `restart concept_ui`. A prop eltűnik a kézből, a karakter mozog | | |

### resmon mérés

F8 konzol: `resmon 1`. Mindegyik állapotot legalább 30 másodpercig figyeld, és a concept_ui sor átlagát írd be (a csúcsot külön, ha nagyon kilóg).

| Állapot | Hogyan | Cél | concept_hud-dal | concept_hud nélkül |
| --- | --- | --- | --- | --- |
| Üresjárat | semmi nincs nyitva, sétálsz | 0.00 ms | | |
| Progress bar | `/uitest progress` | 0.10 ms alatt | | |
| Lista menü | `/uitest menu`, közben sétálsz | 0.10 ms alatt | | |
| Radiál menü | Z nyomva | 0.10 ms alatt | | |
| Input dialógus | `/uitest input` | 0.05 ms alatt | | |
| Chat nyitva | T, gépelés közben | 0.00 ms (a chat külön resource) | | |
| ox_lib patch | `cui_oxlib install` után üresjárat | 0.00 ms | | |

Ha valamelyik érték a cél fölött van, írd mellé, mi volt még nyitva, és melyik szerveren mérted.
