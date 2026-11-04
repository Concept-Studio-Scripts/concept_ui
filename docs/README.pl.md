# Concept UI (`concept_ui`), instrukcja po polsku

[English README](../README.md) | Opis API jest tylko po angielsku: [API.md](API.md)

Darmowy pakiet UI do FiveM od Concept Studio: powiadomienia, podpowiedź interakcji `[E]`, pasek postępu (pasek i koło), okna alertu i wprowadzania danych, menu context, list i radial, skill check oraz przerobione oko ox_target. Trzy motywy, dowolny kolor główny, edytor w grze (`/editui`) i osiem języków. Wywołania przyjmują te same opcje co ox_lib, więc przejście to zwykle tylko zmiana nazwy.

Czat to osobny zasób: [concept_chat](https://github.com/Concept-Studio-Scripts/concept_chat). concept_ui działa z każdym czatem.

## Wymagania

- [concept_bridge](https://github.com/Concept-Studio-Scripts/concept_bridge) w wersji 1.0.0 lub nowszej, uruchomiony przed concept_ui. Manifest podaje go jako zależność, więc bez niego concept_ui się nie uruchomi.
- Czego potrzebuje bridge: artifacts serwera 6116 lub nowsze, OneSync, ox_lib i oxmysql (od bridge 1.1.0).
- Framework nie jest wymagany. ox_core, Qbox, QBCore i ESX działają przez bridge, serwer bez frameworka też.
- Opcjonalne, wykrywane same: ox_target, concept_hud, concept_chat.

## Instalacja

1. Zainstaluj concept_bridge i jego zależności.
2. Wgraj folder `concept_ui` do `resources`. Nazwa folderu zostaje `concept_ui`.
3. Kolejność w `server.cfg`:

   ```cfg
   ensure oxmysql
   ensure ox_lib
   # tutaj framework i ekwipunek
   ensure concept_bridge
   ensure concept_ui
   # tutaj skrypty, które używają concept_ui
   add_ace group.admin concept_ui.edit allow
   ```

4. Raz wpisz w konsoli serwera `cui_oxlib install` i zrestartuj serwer. Wtedy skrypty ox_lib (ox_inventory, ox_doorlock, ...) też używają tego UI.
5. Z ox_target możesz skopiować `extras/ox_target/web` w miejsce `ox_target/web` (najpierw zrób kopię oryginału).
6. W grze: `/cuidemo` pokazuje każdą część raz, `/cstest` testuje wszystko i zapisuje `selftest_results.md`.

## Konfiguracja

Na początku `config.lua` jest to, co zmienia większość serwerów: `Config.Locale` (en, hu, de, es, fr, it, pl, pt), `Config.Accent` (kolor główny), `Config.Theme` (default, midnight, light), `Config.Scale` i `Config.Debug`. Niżej: układ, układ z HUD-em, uprawnienie do edytora, dźwięki, czas i liczba powiadomień, komenda demo i opcje łatki ox_lib.

`/editui` zmienia wygląd z podglądem na żywo. Gracz zapisuje swój, admin (`concept_ui.edit`) także jeden dla wszystkich. Zapisany `theme.json` ma pierwszeństwo przed `config.lua`.

## Concept Bridge

Bridge mówi concept_ui, jaki framework działa (widać to w linii startowej i w raporcie `/cstest`), dlatego concept_ui nie ma własnego kodu frameworka. `dependency` w FiveM nie sprawdza wersji, więc starszy bridge nie zostanie wykryty przy starcie: użyj 1.0.0 lub nowszej. Od następnego wydania bridge sam wybierze concept_ui do powiadomień, help textu, paska postępu, menu i okien wprowadzania.

## Powiadomienia frameworka

`cui_framework install` w konsoli serwera dodaje jedną linię na początku `QBCore.Functions.Notify` i `ESX.ShowNotification` (i wykonuje też `cui_oxlib install`), żeby te powiadomienia pokazywały się w concept_ui. Potem zrestartuj serwer. `cui_framework status` pokazuje, co jest objęte, a `cui_framework uninstall` cofa zmiany. Najpierw kopia plików trafia do `backups`; po aktualizacji frameworka uruchom komendę ponownie. Na ESX zamiast łatki możesz użyć `extras/esx_notify` w miejsce oryginalnego `esx_notify`. `Config.Takeover` wyłącza to dla wybranego frameworka. Cały interfejs skaluje się z rozdzielczością ekranu (bazowo 1920 × 1080).

## Kompatybilność

ox_core, Qbox, QBCore, ESX i serwery bez frameworka, przez bridge. Wywołania ox_lib: `cui_oxlib install`, na każdej wersji ox_lib. Format powiadomień ESX i QBCore: `exports.concept_ui:Notify(msg, type, ms)`. Szczegóły: [OX_LIB_COVERAGE.md](OX_LIB_COVERAGE.md).

<!-- config-reference -->
## Opis konfiguracji

Każde ustawienie z `config.lua`. Komentarze w pliku opisują je dokładniej.

| Klucz | Domyślnie | Co robi |
|---|---|---|
| `Config.Locale` | `'en'` | Język (en, hu, de, fr, es, it, pl, pt) |
| `Config.Accent` | `'#0055c4'` | Główny kolor, także dla concept_chat |
| `Config.Theme` | `{ preset = 'default' }` | Motyw startowy: preset, background, opacity, radius |
| `Config.Scale` | `1.0` | Rozmiar UI |
| `Config.Debug` | `false` | Więcej linii w konsoli i /uitest |
| `Config.Layout` | `see config` | Położenie każdej części (notify, textui, progress, circle, context, skill, menu) |
| `Config.HudLayout` | `see config` | Zamiana Layout gdy działa concept_hud; false = ignoruj HUD |
| `Config.HideOnPause` | `true` | Ukryj w menu pauzy |
| `Config.FollowHud` | `true` | Ukryj gdy concept_hud jest zablokowany |
| `Config.EditPermission` | `'concept_ui.edit'` | ACE, które zapisuje wygląd dla wszystkich w /editui |
| `Config.PlayerThemes` | `true` | Gracze zapisują własny wygląd; false = /editui tylko admin |
| `Config.FontAwesome` | `true` | Ikony Font Awesome (wyłączone lub offline: wbudowane) |
| `Config.Colors` | `success, error, warning, info` | Kolor dla typu powiadomienia (hex); bez primary użyty Accent |
| `Config.Duration` | `5000` | Czas w ms, gdy wywołanie go nie podaje |
| `Config.MaxVisible` | `5` | Widoczne naraz powiadomienia na róg |
| `Config.Stack` | `true` | Powtórzenie dodaje licznik x2 |
| `Config.Sound` | `enabled, volume, events` | Dźwięki: enabled, volume i każde zdarzenie (notify, error, open, close, move, select) |
| `Config.Progress` | `{ cancelControl = 73, cancelKeyLabel = 'X' }` | Klawisz anulujący pasek postępu i jego etykieta |
| `Config.Radial` | `{ enabled = true, key = 'z', hold = false }` | Menu radialne wł/wył, klawisz, przytrzymanie |
| `Config.Text` | `{}` | Zmiana słów z pliku językowego |
| `Config.Demo` | `{ command = 'cuidemo', permission = 'concept_ui.edit' }` | Komenda /cuidemo i ACE; false ją usuwa |
| `Config.Selftest` | `{ enabled = true, command = 'cuitest', combined = 'cstest', permission = 'concept_ui.edit' }` | Autotest /cuitest i /cstest, zapisuje selftest_results.md/.json |
| `Config.OxLibAutoPatch` | `false` | Uruchamia cui_oxlib install przy starcie |
| `Config.OxLibHint` | `true` | Podpowiedź w konsoli, gdy ox_lib rysuje własne UI |
| `Config.Takeover` | `{ qb = true, esx = true, oxlib = true }` | Które UI frameworków przejmuje cui_framework; false = zostaw |
<!-- /config-reference -->

## FAQ i rozwiązywanie problemów

- concept_ui się nie uruchamia, a konsola pisze `Could not find dependency concept_bridge`: brakuje bridge, jego folder ma inną nazwę albo zatrzymał się z błędem. Nazwij folder `concept_bridge`, daj `ensure concept_bridge` nad `ensure concept_ui` i sprawdź błędy samego bridge (często brakuje ox_lib, oxmysql albo OneSync).
- Linia startowa pokazuje `framework: none`: bridge nie znalazł frameworka. Na serwerze bez frameworka to normalne, w innym razie uruchom framework przed bridge.
- Skrypty ox nadal mają wygląd ox_lib: `cui_oxlib install` i restart. Po aktualizacji ox_lib jeszcze raz albo `Config.OxLibAutoPatch = true`.
- `/cuidemo` mówi, że nie masz dostępu: `add_ace group.admin concept_ui.edit allow` i bycie w tej grupie, albo `Config.Demo.permission = false`.
- Ikony to kwadraty: Font Awesome ładuje się z jsDelivr. Jeśli jest zablokowany, `Config.FontAwesome = false`.
- Po zmianie `config.lua` nic się nie zmienia: wygrywa zapisany `theme.json`. W konsoli serwera `editui reset`.
- Skrypt zgłasza `No such export` dla concept_ui: startuje przed concept_ui. Przesuń go niżej w `server.cfg`.

## Wsparcie i licencja

Wsparcie: [Discord](https://discord.com/invite/HPTZzHHwe6). Więcej skryptów: [store.conceptstudio.store](https://store.conceptstudio.store). Kod: MIT. Czcionki: SIL OFL 1.1. Szczegóły w `THIRD_PARTY_LICENSES.md`.
