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
