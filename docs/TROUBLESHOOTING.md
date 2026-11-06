# Troubleshooting

[README](../README.md) · [Components](COMPONENTS.md) · [Themes](THEMES.md) · [Switching](SWITCHING.md) · [Config](CONFIG.md) · [Troubleshooting](TROUBLESHOOTING.md) · [API](API.md)

Common problems and what to do about them.

- concept_ui does not start and the console says it could not find dependency concept_bridge: the bridge is missing, has another folder name, or failed to start. Name the folder `concept_bridge`, put `ensure concept_bridge` above `ensure concept_ui` and check the bridge's own errors (often ox_lib, oxmysql or OneSync missing).
- The startup line says `framework: none`: the bridge found no framework. That is fine on a standalone server; otherwise start the framework before the bridge.
- ox scripts still show ox_lib's look: run `cui_oxlib install` in the server console and restart. After an ox_lib update run it again, or set `Config.OxLibAutoPatch = true`.
- `/cuidemo` says no access: add `add_ace group.admin concept_ui.edit allow` to `server.cfg` and make sure you are in that group, or set `Config.Demo.permission = false`.
- Notifications sit under the HUD: set `Config.Layout.notify` to another corner. With concept_hud the `Config.HudLayout` entries win.
- Icons are squares or missing: Font Awesome loads from jsDelivr. If the server or players block it, set `Config.FontAwesome = false` and the built-in icons are used.
- The look did not change after editing `config.lua`: a saved `theme.json` wins. Run `editui reset` in the server console.
- A script errors with "No such export" on concept_ui: it starts before concept_ui. Move `ensure concept_ui` higher in `server.cfg`.
