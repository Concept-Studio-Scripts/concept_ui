# Concept UI release

Developer notes for publishing. Not in the release zip.

## GitHub description

Free UI package for FiveM: notifications, prompts, progress, dialogs, context, list and radial menus, skill check, themes and an in-game editor. ox_lib compatible, needs Concept Bridge.

Website: https://store.conceptstudio.store (or leave it empty)

## GitHub topics

fivem, fivem-script, fivem-resource, gta5, lua, nui, ox-lib, ox-core, qbox, qbcore, esx, notifications, menu, ui

## Done in the release/1.0.0 branch

- [x] `dependency 'concept_bridge'` in fxmanifest.lua; the package script refuses to build without it.
- [x] README in English, plus docs/README.hu/de/es/fr/it/pl/pt.md with the same install steps.
- [x] CHANGELOG 1.0.0 lists the bridge requirement.
- [x] `powershell -ExecutionPolicy Bypass -File tools/package-release.ps1` builds `dist/concept_ui-1.0.0.zip` and checks it: LICENSE, THIRD_PARTY_LICENSES.md, README, CHANGELOG, every language file and README, no dev files (tests, tools, .git, dev docs).
- [x] Lua syntax, Lua specs and the JavaScript tests pass.

## Before you publish (Kristof)

- [ ] Concept Bridge: the pull request that adds the `concept_ui` notify provider to concept_bridge is merged and released, so the bridge sends its notifications through Concept UI by default.
- [ ] Concept Bridge 1.0.0 or newer is public with a release zip, because this resource does not start without it.
- [ ] On a test server with the bridge: `ensure concept_ui` starts with no warnings and the console shows `bridge: <version>`.
- [ ] Without concept_bridge: FiveM refuses to start concept_ui with `Could not find dependency concept_bridge`.
- [ ] `/cstest` in game: every line passes (run it on ox_core or Qbox and once on ESX if you can).
- [ ] `/cuidemo` once through in each theme, and `/editui` save as player and as admin.
- [ ] `cui_oxlib install`, restart, and a few ox_lib scripts (ox_inventory, ox_target, an ox_lib menu) use Concept UI.
- [ ] resmon: idle, with a notification, with a menu open. Write the numbers into README.md (Performance) and docs/FORUM_POST.md.

## Publishing (Kristof)

- [x] Set the date in CHANGELOG.md (2026-11-04). Change it if you publish on another day.
- [ ] Merge the stacked pull requests in this order, each into the one below it, with a merge commit: #2 (feature/release-1.0.0), #7, #8, #9, #10, #11, #12, #13 (cleanup/simplify), then #15 (release/1.0.0-rc) into release/1.0.0, then the release/1.0.0 pull request. When a branch is deleted after its merge, GitHub moves the next pull request to `main` by itself; check that the base says `main` before you merge it.
- [ ] On `main`, run `powershell -ExecutionPolicy Bypass -File tools/package-release.ps1` once more and check the zip name and version.
- [ ] After testing, make the repository public yourself (Settings, General, Danger Zone, Change visibility). It stays private until then.
- [ ] Set the description and topics from the top of this file (the gear next to About on the repo page).
- [ ] Create the GitHub release: tag `v1.0.0` on `main`, title `Concept UI 1.0.0`, text from the 1.0.0 part of CHANGELOG.md, attach `dist/concept_ui-1.0.0.zip`.
- [ ] Check that the release download works while logged out (a private window).
- [ ] Post the forum thread from docs/FORUM_POST.md in Releases, after rewriting it in your own words. Upload the GIFs, fill in resmon, delete the note at the top.
- [ ] Put the forum link into the other resource's forum post ("More from Concept Studio").
