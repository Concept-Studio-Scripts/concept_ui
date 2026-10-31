# Contributing

Thanks for helping. A few rules keep the code easy to read and safe to run on any server.

- Run the tests before you open a pull request: `lua test/sanitize_spec.lua`, `lua test/oxlib_spec.lua`, `lua test/chat_spec.lua` and `node --test test/core.test.mjs`. CI runs them too.
- Client helpers live on one global table, `CUI`. Keep everything else `local`.
- Anything that reaches the page goes through `shared/sanitize.lua` or a check in the file that sends it. Text is shown with `textContent`; the only HTML is a chat template a server script sent and the escaped alert markdown.
- Two tables live in Lua and JavaScript and must match: the layout choices (`LAYOUT_CHOICES` in `shared/sanitize.lua`, `LAYOUT` in `web/js/core.js`) and the themes (`CUI.THEME_LOOK`, `THEMES`). A test fails when they drift.
- Callbacks from other resources (`onSelect`, `onExit`, ...) run through `CUI.SafeCall`, so an error in them never breaks concept_ui.
- Focus goes through `CUI.Focus(owner, cursor, keepInput)` and `CUI.Unfocus(owner)`, never `SetNuiFocus` directly.
- Player-facing words go in `locales/`. Add the key to every language; a test checks they all have the same keys.
- Keep the page free of dependencies: plain HTML, CSS and JavaScript, no build step. Animate with transforms and opacity, and leave nothing running while the UI is idle.
