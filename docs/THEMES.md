# Themes

[README](../README.md) · [Components](COMPONENTS.md) · [Themes](THEMES.md) · [Switching](SWITCHING.md) · [Config](CONFIG.md) · [Troubleshooting](TROUBLESHOOTING.md) · [API](API.md)

## The UI editor (/editui)

Three looks: `default` (flat dark panels, Concept blue), `midnight` (black, sharp corners) and `light`. On top of a theme you can set the main colour, the panel colour and opacity, the corner size and the UI size. The UI size is relative to a 1920 x 1080 screen: on 1440p and 4K everything grows with the resolution, so the theme does not need a different size per monitor.

In game, `/editui` opens the editor with a live preview. Save for me keeps the look on the player's own PC (KVP, no database); Reset and then Save for me goes back to the server's look, and `Config.PlayerThemes = false` turns this off. Save for everyone is for players with the ACE in `Config.EditPermission` (for example `add_ace group.admin concept_ui.edit allow`): it stores the look in `theme.json` and sends it to every player at once. `editui reset` in the server console goes back to `config.lua`.

In `config.lua`: `Config.Theme = { preset = 'midnight', background = '#101216', opacity = 0.8, radius = 4 }` and `Config.Accent`.

concept_chat has its own colours, set in its `/editchat`, and does not follow this look. The preset names are the same, so set both the same to match them. The values are below.

From a script, for one player:

```lua
exports.concept_ui:SetTheme('light')                       -- or { preset, accent, background, opacity, radius, scale }
exports.concept_ui:SetTheme(nil)                            -- back to the server's theme
exports.concept_ui:GetTheme()
exports.concept_ui:GetSharedTheme()                         -- the look as CSS-ready values, see docs/THEMES.md
```

Icons: with `Config.FontAwesome = true` (default) any Font Awesome name works (`'car'`, `'fa-solid fa-house'`), loaded from jsDelivr. Without it, or offline, names are matched to the built-in icon set.

## Theme values for scripts

concept_ui's theme names and values. concept_chat has the same preset names but its own colours, set in its `/editchat`; it does not follow `/editui`. To match the two, set both the same.

## Presets

| Name | Look |
| --- | --- |
| `default` | flat dark panels, hard shadows, Concept blue |
| `midnight` | black panels, thin outlines in the main colour, square corners |
| `light` | white panels, soft shadows, round corners |

## Values

| Key | Type | Range | Notes |
| --- | --- | --- | --- |
| `preset` | string | one of the presets above | unknown names fall back to `default` |
| `accent` | hex string | `#rrggbb` or `#rgb` | the main colour |
| `background` | hex string | `#rrggbb` | panel colour, optional |
| `opacity` | number | 0.3 to 1 | panel opacity, optional |
| `radius` | number | 0 to 20 px | corners, optional |
| `scale` | number | 0.6 to 2 | size, optional |

There is no blur in any preset, on purpose (it costs frames in game).

## What concept_ui sends

For other scripts that want to match concept_ui. concept_ui fires a client event whenever the look changes (start, `/editui`, `SetTheme`), and the same table comes from an export:

```lua
AddEventHandler('concept_ui:themeChanged', function(t) end)
local t = exports.concept_ui:GetSharedTheme()
-- t = { preset, accent, background, background2, radius, light, scale }
```

`background` and `background2` are ready CSS colours (`rgba(...)`) with the opacity already applied, `radius` is in px before scaling, `light` is true for light panels.

## CSS variables

| Meaning | concept_ui | concept_chat |
| --- | --- | --- |
| main colour (r, g, b) | `--cn-accent` | `--cc-accent` |
| panel | `--cn-bg` | `--cc-bg` |
| raised panel | `--cn-bg-2` | `--cc-bg-2` |
| text | `--cn-text` | `--cc-text` |
| dim text | `--cn-dim` | `--cc-dim` |
| size | `--cn-scale` | `--cc-scale` |
| preset | `data-theme` on `<html>` | `data-theme` on `<html>` |