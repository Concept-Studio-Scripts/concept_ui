# Contributing

Create a focused branch from `main` and use Conventional Commits for commits and PR titles. Preserve licenses, credits and the existing resource identity.

Organization members can merge a green PR without another approval. Resolve valid review findings before merging.

Keep the owner guide in [docs/guide.md](docs/guide.md) and update it in the same PR as the behavior it describes, along with the matching page in `docs/` that ships in the ZIP. Release ZIPs do not include the guide. [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md), [docs/TEST_MATRIX.md](docs/TEST_MATRIX.md) and [docs/RELEASE.md](docs/RELEASE.md) are developer notes.

Thanks for helping. A few rules keep the code easy to read and safe to run on any server.

- Run the tests before you open a pull request: `lua test/sanitize_spec.lua`, `lua test/oxlib_spec.lua` and `node --test test/core.test.mjs`. CI runs them too.
- Client helpers live on one global table, `CUI`. Keep everything else `local`.
- Anything that reaches the page goes through `shared/sanitize.lua` or a check in the file that sends it. Text is shown with `textContent`; the only HTML is the escaped alert markdown.
- Two tables live in Lua and JavaScript and must match: the layout choices (`LAYOUT_CHOICES` in `shared/sanitize.lua`, `LAYOUT` in `web/js/core.js`) and the themes (`CUI.THEME_LOOK`, `THEMES`). A test fails when they drift.
- Callbacks from other resources (`onSelect`, `onExit`, ...) run through `CUI.SafeCall`, so an error in them never breaks concept_ui.
- Focus goes through `CUI.Focus(owner, cursor, keepInput)` and `CUI.Unfocus(owner)`, never `SetNuiFocus` directly.
- Player-facing words go in `locales/`. Add the key to every language; a test checks they all have the same keys.
- Keep the page free of dependencies: plain HTML, CSS and JavaScript, no build step. Animate with transforms and opacity, and leave nothing running while the UI is idle.

## Checks

```sh
node tools/check-release.mjs
node --test test/release-workflow.test.mjs test/manual-changelog.test.mjs test/release-policy.test.mjs
lua test/sanitize_spec.lua
lua test/oxlib_spec.lua
lua test/framework_spec.lua
lua test/selftest_spec.lua
node --check web/js/selftest.js
node --test test/core.test.mjs
pwsh ./tools/package-release.ps1
```

## Releases

1. Write notes manually under `Unreleased` in `CHANGELOG.md`.
2. Release-please opens a version PR and updates `version.txt`, `fxmanifest.lua`, `README.md` and the release manifest. The workflow moves your `Unreleased` notes into that PR's dated version section, preserving their text and order. It never generates notes from commits.
3. Review the version and notes in the release PR. Keep editing notes through normal PRs to `main`; the bot refreshes its copy from there. The workflow keeps an existing section for the proposed version as written. Missing or empty notes block publishing. Do not edit the bot branch directly.
4. Merge the green release PR. The workflow checks the exact tagged source, packages it with `tools/package-release.ps1` and publishes the ZIP with the manual notes.

Automatic releases increment the patch number, including breaking-change commits. The first release-please release is 1.0.0. Actions uses `GITHUB_TOKEN` and must be allowed to create PRs. Run **Release** without a tag for a preview artifact, or with an existing tag to retry publishing. Normal releases do not need manually pushed tags.

CI validates resource ZIPs without uploading routine package copies. Explicit Release previews retain their Actions artifact for one day. Tagged releases attach the verified ZIP directly to the GitHub release, so publishing does not depend on Actions artifact storage.
