# Concept UI (`concept_ui`), deutsche Anleitung

[English README](../README.md) | Die API-Referenz gibt es nur auf Englisch: [API.md](API.md)

Ein kostenloses UI-Paket für FiveM von Concept Studio: Benachrichtigungen, `[E]`-Interaktionshinweis, Progressbar (Balken und Kreis), Alert- und Input-Dialog, Context-, List- und Radialmenü, Skillcheck und ein angepasstes ox_target-Auge. Drei Themes, jede Hauptfarbe, ein Editor im Spiel (`/editui`), acht Sprachen. Die Aufrufe nehmen dieselben Optionen wie ox_lib, ein Umstieg ist meist nur Umbenennen.

Der Chat ist eine eigene Resource: [concept_chat](https://github.com/Concept-Studio-Scripts/concept_chat). concept_ui läuft mit jedem Chat.

## Voraussetzungen

- [concept_bridge](https://github.com/Concept-Studio-Scripts/concept_bridge) 1.0.0 oder neuer, vor concept_ui gestartet. Das Manifest führt sie als Dependency, ohne sie startet concept_ui nicht.
- Was die Bridge braucht: Server-Artifacts 6116 oder neuer, OneSync, ox_lib und oxmysql (ab Bridge 1.1.0).
- Ein Framework ist optional. ox_core, Qbox, QBCore und ESX laufen über die Bridge, ein Server ohne Framework geht auch.
- Optional, wird selbst erkannt: ox_target, concept_hud, concept_chat.

## Installation

1. concept_bridge und ihre Voraussetzungen installieren.
2. Den Ordner `concept_ui` nach `resources` legen. Der Ordnername bleibt `concept_ui`.
3. Reihenfolge in der `server.cfg`:

   ```cfg
   ensure oxmysql
   ensure ox_lib
   # hier Framework und Inventar
   ensure concept_bridge
   ensure concept_ui
   # hier die Scripts, die concept_ui nutzen
   add_ace group.admin concept_ui.edit allow
   ```

4. Einmal in der Serverkonsole `cui_oxlib install` ausführen und den Server neu starten. Dann nutzen auch ox_lib-Scripts (ox_inventory, ox_doorlock, ...) diese UI.
5. Mit ox_target kannst du `extras/ox_target/web` über `ox_target/web` kopieren (vorher das Original sichern).
6. Im Spiel: `/cuidemo` zeigt jeden Teil einmal, `/cstest` testet alles und schreibt `selftest_results.md`.

## Konfiguration

Oben in der `config.lua` steht, was die meisten Server ändern: `Config.Locale` (en, hu, de, es, fr, it, pl, pt), `Config.Accent` (Hauptfarbe), `Config.Theme` (default, midnight, light), `Config.Scale` und `Config.Debug`. Darunter: Layout, HUD-Layout, Editor-Recht, Sounds, Dauer und Anzahl der Benachrichtigungen, der Demo-Befehl und die ox_lib-Patch-Optionen.

`/editui` ändert das Aussehen mit Live-Vorschau. Spieler speichern für sich, Admins (`concept_ui.edit`) auch für alle. Eine gespeicherte `theme.json` hat Vorrang vor der `config.lua`.

## Concept Bridge

Die Bridge sagt concept_ui, welches Framework läuft (zu sehen in der Startzeile und im `/cstest`-Bericht), daher hat concept_ui keinen eigenen Framework-Code. `dependency` in FiveM prüft keine Versionen, eine ältere Bridge fällt beim Start also nicht auf: Nimm 1.0.0 oder neuer. Ab dem nächsten Bridge-Release wählt die Bridge concept_ui von selbst für Benachrichtigungen, Helptext, Progressbar, Menüs und Input-Dialoge.

## Framework-Benachrichtigungen

`cui_framework install` in der Serverkonsole fügt eine Zeile am Anfang von `QBCore.Functions.Notify` und `ESX.ShowNotification` ein (und erledigt auch `cui_oxlib install`), damit diese Benachrichtigungen in concept_ui erscheinen. Danach den Server neu starten. `cui_framework status` zeigt, was abgedeckt ist, `cui_framework uninstall` macht es rückgängig. Vorher kommt eine Kopie der Dateien nach `backups`; nach einem Framework-Update erneut ausführen. Unter ESX geht statt des Patches auch `extras/esx_notify` anstelle des originalen `esx_notify`. `Config.Takeover` schaltet es pro Framework ab. Die ganze Oberfläche skaliert mit der Bildschirmauflösung (Basis 1920 × 1080).

## Kompatibilität

ox_core, Qbox, QBCore, ESX und Server ohne Framework, über die Bridge. ox_lib-Aufrufe: `cui_oxlib install`, auf jeder ox_lib-Version. ESX- und QBCore-Notify-Form: `exports.concept_ui:Notify(msg, type, ms)`. Details: [OX_LIB_COVERAGE.md](OX_LIB_COVERAGE.md).

## FAQ und Fehlerbehebung

- concept_ui startet nicht, die Konsole meldet `Could not find dependency concept_bridge`: Die Bridge fehlt, heißt anders oder ist mit einem Fehler gestoppt. Ordner `concept_bridge` nennen, `ensure concept_bridge` über `ensure concept_ui` setzen und die Fehler der Bridge prüfen (oft fehlen ox_lib, oxmysql oder OneSync).
- In der Startzeile steht `framework: none`: Die Bridge hat kein Framework gefunden. Auf einem Server ohne Framework ist das richtig, sonst das Framework vor der Bridge starten.
- ox-Scripts zeigen noch das ox_lib-Aussehen: `cui_oxlib install` und Neustart. Nach einem ox_lib-Update erneut, oder `Config.OxLibAutoPatch = true`.
- `/cuidemo` sagt kein Zugriff: `add_ace group.admin concept_ui.edit allow` und in dieser Gruppe sein, oder `Config.Demo.permission = false`.
- Icons sind Quadrate: Font Awesome lädt von jsDelivr. Ist das gesperrt, `Config.FontAwesome = false`.
- Nach Änderungen an `config.lua` sieht alles gleich aus: Die gespeicherte `theme.json` gewinnt. In der Serverkonsole `editui reset`.
- Ein Script meldet `No such export` für concept_ui: Es startet vor concept_ui. In der `server.cfg` weiter nach unten setzen.

## Support und Lizenz

Support: [Discord](https://discord.com/invite/HPTZzHHwe6). Weitere Scripts: [store.conceptstudio.store](https://store.conceptstudio.store). Code: MIT. Schriften: SIL OFL 1.1. Details in `THIRD_PARTY_LICENSES.md`.
