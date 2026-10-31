# Contributing

Thanks for helping. A few rules keep the code easy to read and safe to run on any server.

- **Run the tests** before you open a pull request: `lua test/sanitize_spec.lua` and `node --test test/core.test.mjs`. CI runs them too.
- **One global.** Client helpers live on the `CUI` table. Keep everything else `local`.
- **Never trust input.** Anything that reaches the page goes through `shared/sanitize.lua` (or a check in the file that sends it). Text is shown with `textContent`; the only HTML is a chat template a server script sent.
- **Layout choices live in two places** that must match: `LAYOUT_CHOICES` in `shared/sanitize.lua` and `LAYOUT` in `web/js/core.js`. A test fails when they drift.
- **Other resources' callbacks** (`onSelect`, `onExit`, ...) run through `CUI.SafeCall`, so an error in them never breaks concept_ui.
- **Focus** goes through `CUI.Focus(owner, cursor)` / `CUI.Unfocus(owner)`, never `SetNuiFocus` directly.
- **Player-facing words** go in `Config.Text`.
- Keep the web page dependency-free: plain HTML, CSS and JavaScript, no build step.
