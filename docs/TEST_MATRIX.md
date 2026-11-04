# Test matrix

One command tests concept_ui and concept_chat in game. It plays every part with captions, asks you a few yes / no questions, checks the code paths other scripts use, and writes the results to a file.

## Four steps

1. Put `concept_ui` (and `concept_chat`, renamed to `chat`) in `resources` and add them to `server.cfg`:

   ```cfg
   ensure concept_ui
   ensure chat
   add_ace group.admin concept_ui.edit allow
   add_ace group.admin concept_chat.demo allow
   ```

2. Join as an admin and type `/cstest` in chat.
3. Read the caption at the top and answer with Y or N (controller: A or B). Doing nothing for 25 seconds counts as skipped.
4. Send these files back: `resources/chat/selftest_all.md` (both parts in one), or `resources/concept_ui/selftest_results.md` and `resources/chat/selftest_results.md`. The `.json` next to them has the same data for scripts.

`/cuitest` runs only concept_ui and `/cchattest` only the chat. The result is also printed in chat and in the server console.

What it does: every export exists, every part opens and closes, Enter / arrows / clicks reach it, ox_lib style return values come back right (alert `confirm` / `cancel`, input values per field type, context `onSelect` arguments, menu callbacks), focus and the cursor are given back, props leave the hand, every theme preset, three sizes, every language with its longest strings, Hungarian, Cyrillic, CJK, Arabic, emoji and a 300 letter word. On the chat side: messages, colours, templates, modes, suggestions, history, hide / open / close, `chat:clear`, the `chatMessage` event, message hooks that change and cancel a message, the name cache, every name format and the proximity commands. Nothing is sent to other players, no money or items are touched, and your theme, size and language are put back at the end.

Timings: the file lists frame times before, during and after the run, and how long the hot calls take. Frame time is the whole game on your PC, so compare "before" with "after", not with another PC. For the resource alone use resmon (F8, `resmon 1`): concept_ui and chat should read 0.00 ms with nothing open.

Turn it off with `Config.Selftest.enabled = false` in either `config.lua`.

## What only you can check

Run `/cstest` again in each of these and send the file each time.

- [ ] With concept_hud: `ensure concept_hud` after concept_ui.
- [ ] Without concept_hud: `stop concept_hud`, then `restart concept_ui`.
- [ ] ox_lib patched: `cui_oxlib install` in the server console, restart the server.
- [ ] ox_lib not patched: `cui_oxlib remove`, restart. Then open an ox_inventory or ox_doorlock notification by hand: it is ox_lib's own look.
- [ ] Without ox_lib: comment out `ensure ox_lib` in `server.cfg` (only on a QBCore or ESX server, ox_core needs it), restart.
- [ ] Controller: plug in a gamepad before `/cstest`. The Controller step waits 12 seconds for a button.
- [ ] IME: switch Windows to a Japanese or Chinese input, open the chat with T, type a word and pick it. It appears whole, Enter sends it once.
- [ ] Screens: 1440p and an ultrawide if you have one. The file records the resolution.

## Magyarul

Egy parancs leteszteli a concept_ui-t és a concept_chatet játékon belül. Felirattal végigjátszik minden részt, feltesz pár igen / nem kérdést, ellenőrzi, amit más scriptek használnak, és fájlba írja az eredményt.

### Négy lépés

1. Tedd a `concept_ui`-t és a `chat` névre átnevezett `concept_chat`-et a `resources` mappába, és a `server.cfg`-be ezt:

   ```cfg
   ensure concept_ui
   ensure chat
   add_ace group.admin concept_ui.edit allow
   add_ace group.admin concept_chat.demo allow
   ```

2. Lépj be adminként, és írd be a chatbe: `/cstest`.
3. Olvasd a felső feliratot, és Y-nal vagy N-nel válaszolj (kontrolleren A vagy B). Ha 25 másodpercig nem nyomsz semmit, kihagyottnak számít.
4. Küldd el: `resources/chat/selftest_all.md` (benne van mindkettő), vagy külön a `resources/concept_ui/selftest_results.md` és a `resources/chat/selftest_results.md`.

Csak a UI: `/cuitest`. Csak a chat: `/cchattest`. Az eredmény a chatben és a szerver konzolban is megjelenik. A teszt más játékosnak nem küld semmit, pénzhez és tárgyhoz nem nyúl, a témát, méretet és nyelvet a végén visszaállítja. Kikapcsolás: `Config.Selftest.enabled = false`.

### Amit csak te tudsz megnézni

Mindegyiknél futtasd újra a `/cstest`-et, és küldd a fájlt.

- [ ] concept_hud-dal: `ensure concept_hud` a concept_ui után.
- [ ] concept_hud nélkül: `stop concept_hud`, aztán `restart concept_ui`.
- [ ] ox_lib patch-csel: konzolban `cui_oxlib install`, szerver restart.
- [ ] ox_lib patch nélkül: `cui_oxlib remove`, restart. Egy ox_inventory vagy ox_doorlock értesítés az ox_lib saját kinézetével jön.
- [ ] ox_lib nélkül: a `server.cfg`-ben kommenteld ki az `ensure ox_lib` sort (csak QBCore vagy ESX szerveren, az ox_core-nak kell), restart.
- [ ] Kontroller: a gamepad legyen bedugva a `/cstest` előtt. A Controller lépés 12 másodpercig vár egy gombra.
- [ ] IME: Windowsban válts japán vagy kínai bevitelre, T-vel nyisd a chatet, írj be egy szót és válaszd ki. Egyben jelenik meg, Enterre egyszer megy el.
- [ ] Képernyő: 1440p és ultrawide, ha van. A fájl rögzíti a felbontást.
