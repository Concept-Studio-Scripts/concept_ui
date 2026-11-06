# Concept UI

Ein kostenloses UI-Paket für FiveM von Concept Studio. Benachrichtigungen, Interaktions-Prompts, Fortschrittsbalken, Dialoge, Menüs und Skill-Checks in einem flachen Spiel-Look, mit drei Themes und einem Editor im Spiel. Die Aufrufe nehmen dieselben Optionen wie ox_lib, der Umstieg ist also meist nur ein Umbenennen, und `cui_oxlib install` holt jedes ox_lib-Script ohne Änderung herüber.

![Concept UI: Benachrichtigungen, Kontextmenü, Eingabedialog und Radialmenü](images/preview.jpg)

[English](../README.md) · [Magyar](README.hu.md) · Deutsch · [Español](README.es.md) · [Français](README.fr.md) · [Italiano](README.it.md) · [Polski](README.pl.md) · [Português](README.pt.md)

## Was drin ist

- Benachrichtigungen mit Zähler (`x2`), Interaktions-Prompt mit mehreren Tasten, Fortschrittsbalken und -kreis
- Alert- und Eingabedialog, Kontextmenüs mit Untermenüs, Listenmenüs per Tastatur, Radialmenü und Skill-Checks
- Drei Themes (default, midnight, light), jede Hauptfarbe und `/editui`, um den Look im Spiel zu ändern, für dich oder den ganzen Server
- Übernahme für Scripts, die du nicht ändern kannst: ox_lib-, QBCore- und ESX-Benachrichtigungen, dazu ein ox_target-Auge im selben Look
- Skaliert mit der Auflösung, Text bleibt auf jeder Farbe lesbar, acht Sprachen, UI-Sounds und Controller-Unterstützung
- `/cuidemo` zeigt jeden Teil einmal, `/cstest` testet alles im Spiel

Der Chat ist eine eigene kostenlose Ressource: [concept_chat](https://github.com/Concept-Studio-Scripts/concept_chat).

## Voraussetzungen

- [concept_bridge](https://github.com/Concept-Studio-Scripts/concept_bridge) 1.0.0 oder neuer (kostenlos). Sie braucht ox_lib, oxmysql, OneSync und Server-Artifacts 6116 oder neuer.
- Ein Framework ist optional: ox_core, Qbox, QBCore und ESX werden über die Bridge erkannt.

## Installation

1. Installiere concept_bridge.
2. Lege den Ordner `concept_ui` in `resources` (Name beibehalten) und trage ihn in `server.cfg` nach der Bridge und vor den Scripts ein, die ihn nutzen:

   ```cfg
   ensure oxmysql
   ensure ox_lib
   # dein Framework und Inventar hier
   ensure concept_bridge
   ensure concept_ui
   add_ace group.admin concept_ui.edit allow
   ```

3. Führe einmal `cui_oxlib install` in der Serverkonsole aus und starte neu, damit auch ox_lib-Scripts diese UI nutzen.
4. Betritt den Server und tippe `/cuidemo`.

## In einem Script nutzen

```lua
exports.concept_ui:Notify({ title = 'Payment received', description = 'You were paid $1,250.', type = 'success' })

if exports.concept_ui:Progress({ label = 'Picking the lock', duration = 5000, canCancel = true }) then
    exports.concept_ui:ShowTextUI('Open the door', { key = 'E' })
end
```

Jeder Teil mit Beispielen (Englisch): [COMPONENTS.md](COMPONENTS.md).

## Befehle

| Befehl | Wer | Was er tut |
| --- | --- | --- |
| `/editui` | Spieler, Admins | Der Theme-Editor. Für mich speichern, oder für alle mit `concept_ui.edit` |
| `/cuidemo` | `concept_ui.edit` | Zeigt jeden Teil einmal |
| `/cstest` | `concept_ui.edit` | Testet alles im Spiel und schreibt einen Bericht |
| `cui_oxlib install` / `status` / `remove` | Serverkonsole | Die UI jedes ox_lib-Scripts kommt hierher |
| `cui_framework install` / `status` / `uninstall` | Serverkonsole | Dasselbe für QBCore- und ESX-Benachrichtigungen |
| `editui reset` | Serverkonsole | Zurück zum Look aus `config.lua` |

## Dokumentation

Die ausführliche Beschreibung ist auf Englisch: [Teile](COMPONENTS.md) · [Themes](THEMES.md) · [Umstieg](SWITCHING.md) · [Konfiguration](CONFIG.md) · [Fehlerbehebung](TROUBLESHOOTING.md) · [API](API.md).

## Support

Von Concept Studio. Weitere Scripts: [store.conceptstudio.store](https://store.conceptstudio.store). Fragen und Updates: [Discord](https://discord.com/invite/HPTZzHHwe6).

## Lizenz

Kostenlos und Open Source, MIT (siehe `LICENSE`). Schriften: SIL OFL 1.1, Details in `THIRD_PARTY_LICENSES.md`.
