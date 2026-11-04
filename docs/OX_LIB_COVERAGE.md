# ox_lib coverage

What concept_ui does with each ox_lib UI function and option. `cui_oxlib install` sends the functions in this list to concept_ui; everything else in ox_lib keeps working as before.

## Covered

| ox_lib | concept_ui | Notes |
| --- | --- | --- |
| `lib.notify`, `lib.defaultNotify`, the `ox_lib:notify` event | `Notify` | `title`, `description`, `type`, `duration`, `position`, `icon` (string or `{ prefix, name }`), `iconColor`, `iconAnimation`, `showDuration`, `id` |
| `lib.showTextUI`, `hideTextUI`, `isTextUIOpen` | `ShowTextUI`, `HideTextUI`, `IsTextUIOpen` | `position`, `icon`, `iconColor`, `iconAnimation`; `[E]` in the text becomes a keycap |
| `lib.progressBar`, `progressCircle`, `cancelProgress`, `progressActive` | `Progress`, `ProgressCircle`, `CancelProgress`, `IsProgressActive` | every option, including `anim`, `prop` (one or a list) and `disable` |
| `lib.alertDialog`, `closeAlertDialog`, the `ox_lib:alertDialog` event | `Alert`, `CloseAlert` | `timeout`; `content` markdown: bold, italic, code, line breaks |
| `lib.inputDialog`, `closeInputDialog` | `InputDialog`, `CloseInputDialog` | every row type and option, the same return values |
| `lib.registerContext`, `showContext`, `hideContext`, `getOpenContextMenu` | `RegisterContext`, `ShowContext`, `HideContext`, `GetOpenContextMenu` | `menu`, `onExit`, `onBack`, `canClose`, `options` as list or map, `onSelect`, `event`, `serverEvent`, `args`, `metadata`, `progress`, `colorScheme`, `arrow`, `disabled`, `readOnly`, `image` |
| `lib.registerMenu`, `showMenu`, `hideMenu`, `setMenuOptions`, `getOpenMenu` | `RegisterMenu`, `ShowMenu`, `HideMenu`, `SetMenuOptions`, `GetOpenMenu` | `values`, `checked`, `progress`, `colorScheme`, `defaultIndex`, `close`, `args`, `disableInput`, `canClose`, `position`, every callback |
| `lib.addRadialItem`, `removeRadialItem`, `clearRadialItems`, `registerRadial`, `hideRadial`, `disableRadial`, `getCurrentRadialId` | `AddRadialItem`, `RemoveRadialItem`, `ClearRadialItems`, `RegisterRadial`, `HideRadial`, `DisableRadial`, `GetCurrentRadialId` | `menu`, `onSelect` (function or export name), `keepOpen` |
| `lib.skillCheck`, `cancelSkillCheck`, `skillCheckActive` | `SkillCheck`, `CancelSkillCheck`, `SkillCheckActive` | difficulty names, `{ areaSize, speedMultiplier }`, lists, `inputs` |

## Not covered

| ox_lib | What happens |
| --- | --- |
| `style` on notify, text UI and progress | Ignored. Use the theme (`/editui`) or `color` instead. |
| `alignIcon` on notify and text UI | Ignored; icons sit in the coloured block. |
| `iconWidth` / `iconHeight` on radial items | Ignored; every icon has the same size. |
| `iconAnimation` on menu and context options | Ignored. |
| Alert `overflow` | Long texts wrap; the card does not scroll. |
| Markdown beyond bold, italic, code and line breaks in alerts | Shown as plain text (links, lists, headings). |
| `lib.setClipboard`, `lib.getLocales` and the rest of ox_lib | Not UI; ox_lib keeps doing it. |

Icons: with `Config.FontAwesome = true` any Font Awesome name works. Without it, names are matched to the built-in set by keyword, and names it does not know show no icon.
