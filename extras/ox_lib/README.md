# ox_lib drop-in

ox_inventory, ox_banking, ox_doorlock and most other ox scripts call ox_lib, and ox_lib draws its own UI. These seven files send that UI to concept_ui instead: notifications, the `[E]` prompt, progress bars and circles, alerts, input dialogs, context menus and skill checks.

## Install

1. Keep a copy of your `ox_lib/resource/interface/client` folder.
2. Copy the `resource` folder from here over your `ox_lib` folder and replace the seven files.
3. Restart the server.

While `concept_ui` runs it draws the UI. When it stops, ox_lib's own UI is back. Server-sent ox_lib notifications are covered too.

## Version

Made from **ox_lib 3.39.0**. Each file is ox_lib's own with a few lines added at the top of each function (search for `conceptUI`). On another ox_lib version, don't copy these files: add the lines by hand instead (the table in concept_ui's README lists them). An ox_lib update overwrites the change, so add it again after updating.

`concept_ui` prints a hint in the server console when ox_lib still draws its own UI. Set `Config.OxLibHint = false` to turn it off.

## License

These files are modified copies of [ox_lib](https://github.com/overextended/ox_lib) by Linden and the Overextended contributors, licensed under LGPL-3.0 or later ([LICENSE](LICENSE)). They are not covered by concept_ui's MIT license.
