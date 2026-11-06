# Development

[README](../README.md) · [Components](COMPONENTS.md) · [Themes](THEMES.md) · [Switching](SWITCHING.md) · [Config](CONFIG.md) · [Troubleshooting](TROUBLESHOOTING.md) · [API](API.md)

For people who change concept_ui itself: how the code is laid out, the tests and the release zip.

## Project layout

| Path | What it does |
| --- | --- |
| `shared/sanitize.lua` | Pure helpers: cleans every call's input, resolves the layout, text and theme. No natives, so tests load it. |
| `shared/oxlib_patch.lua` | The ox_lib patch as pure text work (tested in `test/oxlib_spec.lua`). |
| `locales/` | One file per language. |
| `client/nui.lua` | Message queue to the page, config push, NUI focus owners, safe cross-resource callbacks. |
| `client/layout.lua` | Layout, HUD awareness, pause / HUD / `SetHidden` visibility. |
| `client/notify.lua` | Notifications and the `[E]` prompt. |
| `client/progress.lua`, `dialog.lua`, `input.lua`, `context.lua`, `menu.lua`, `radial.lua`, `skillcheck.lua` | One file per part. |
| `client/theme.lua`, `server/theme.lua` | Themes, `SetTheme`, the `/editui` editor and `theme.json`. |
| `client/demo.lua` | `/uitest`, only with `Config.Debug`. |
| `server/main.lua` | Server notify export. |
| `server/oxlib.lua` | `cui_oxlib`, the auto patch and the console hint. |
| `extras/ox_target/` | ox_target's eye in this look (not loaded by concept_ui). |
| `web/` | The page: plain HTML, CSS and JavaScript, no build step. `web/js/core.js` holds the pure helpers the tests cover. |

Client helpers live on one global table, `CUI`; nothing else is global.

## Tests

```bash
lua test/sanitize_spec.lua
lua test/oxlib_spec.lua
node --test test/core.test.mjs
```

They also run on every push and pull request (`.github/workflows/test.yml`). The JavaScript tests check that the Lua and JavaScript layout tables match and that every file the manifest lists exists.

The in-game checklist and results are in [TEST_MATRIX.md](TEST_MATRIX.md).

The UI also runs in a normal browser: serve the `web` folder with any local web server (for example `python -m http.server -d web`) to get demo buttons for every part.

## Release

`tools/package-release.ps1` builds `dist/concept_ui-<version>.zip` (version from `fxmanifest.lua`) with one `concept_ui/` folder: the resource, `extras/`, `locales/`, the licences, README, CHANGELOG and the translated docs in `docs/`. Tests, CI, tools and files only meant for us (forum post, release notes) stay out, and the script checks the zip before it finishes.

```powershell
powershell -ExecutionPolicy Bypass -File tools/package-release.ps1
```

## Reference

- [API.md](API.md): every export, event and command.
- [OX_LIB_COVERAGE.md](OX_LIB_COVERAGE.md): what each ox_lib function and option does here, and what is not covered.
- [`types/concept_ui.lua`](../types/concept_ui.lua): type definitions for lua-language-server. Add the folder to `Lua.workspace.library`, then `---@type ConceptUI` on `local ui = exports.concept_ui`.
- `/cuidemo` plays every part once; with `Config.Debug`, `/uitest <part>` shows one.
