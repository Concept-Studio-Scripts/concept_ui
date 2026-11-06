# Concept UI

Darmowy pakiet UI do FiveM od Concept Studio. Powiadomienia, podpowiedzi interakcji, paski postępu, okna dialogowe, menu i testy zręczności w jednym płaskim, growym stylu, z trzema motywami i edytorem w grze. Wywołania przyjmują te same opcje co ox_lib, więc przejście to zwykle tylko zmiana nazwy, a `cui_oxlib install` przenosi tu wszystkie skrypty ox_lib bez ich edycji.

![Concept UI: powiadomienia, menu kontekstowe, okno wprowadzania i menu radialne](images/preview.jpg)

[English](../README.md) · [Magyar](README.hu.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Français](README.fr.md) · [Italiano](README.it.md) · Polski · [Português](README.pt.md)

## Co zawiera

- Powiadomienia z licznikiem (`x2`), podpowiedź interakcji z kilkoma klawiszami, pasek i koło postępu
- Okna alertu i wprowadzania, menu kontekstowe z podmenu, menu listy z klawiatury, menu radialne i testy zręczności
- Trzy motywy (default, midnight, light), dowolny kolor główny i `/editui` do zmiany wyglądu w grze, dla siebie albo dla całego serwera
- Przejęcie skryptów, których nie możesz edytować: powiadomienia ox_lib, QBCore i ESX, a także oko ox_target w tym samym stylu
- Skaluje się z rozdzielczością, tekst jest czytelny na każdym kolorze, osiem języków, dźwięki interfejsu i obsługa pada
- `/cuidemo` pokazuje każdą część raz, `/cstest` testuje wszystko w grze

Czat to osobny darmowy zasób: [concept_chat](https://github.com/Concept-Studio-Scripts/concept_chat).

## Wymagania

- [concept_bridge](https://github.com/Concept-Studio-Scripts/concept_bridge) 1.0.0 lub nowszy (darmowy). Potrzebuje ox_lib, oxmysql, OneSync i artefaktów serwera 6116 lub nowszych.
- Framework jest opcjonalny: ox_core, Qbox, QBCore i ESX są wykrywane przez bridge.

## Instalacja

1. Zainstaluj concept_bridge.
2. Wrzuć folder `concept_ui` do `resources` (nie zmieniaj nazwy) i dodaj go do `server.cfg` po bridge, a przed skryptami, które go używają:

   ```cfg
   ensure oxmysql
   ensure ox_lib
   # tutaj twój framework i ekwipunek
   ensure concept_bridge
   ensure concept_ui
   add_ace group.admin concept_ui.edit allow
   ```

3. Uruchom raz `cui_oxlib install` w konsoli serwera i zrestartuj, aby skrypty ox_lib też używały tego UI.
4. Wejdź na serwer i wpisz `/cuidemo`.

## Użycie w skrypcie

```lua
exports.concept_ui:Notify({ title = 'Payment received', description = 'You were paid $1,250.', type = 'success' })

if exports.concept_ui:Progress({ label = 'Picking the lock', duration = 5000, canCancel = true }) then
    exports.concept_ui:ShowTextUI('Open the door', { key = 'E' })
end
```

Każda część z przykładami (po angielsku): [COMPONENTS.md](COMPONENTS.md).

## Komendy

| Komenda | Kto | Co robi |
| --- | --- | --- |
| `/editui` | gracze, admini | Edytor motywu. Zapisz dla mnie, albo dla wszystkich z `concept_ui.edit` |
| `/cuidemo` | `concept_ui.edit` | Pokazuje każdą część raz |
| `/cstest` | `concept_ui.edit` | Testuje wszystko w grze i zapisuje raport |
| `cui_oxlib install` / `status` / `remove` | konsola serwera | UI każdego skryptu ox_lib trafia tutaj |
| `cui_framework install` / `status` / `uninstall` | konsola serwera | To samo dla powiadomień QBCore i ESX |
| `editui reset` | konsola serwera | Powrót do wyglądu z `config.lua` |

## Dokumentacja

Szczegółowy opis jest po angielsku: [Części](COMPONENTS.md) · [Motywy](THEMES.md) · [Przejście](SWITCHING.md) · [Konfiguracja](CONFIG.md) · [Rozwiązywanie problemów](TROUBLESHOOTING.md) · [API](API.md).

## Wsparcie

Stworzone przez Concept Studio. Więcej skryptów: [store.conceptstudio.store](https://store.conceptstudio.store). Pytania i aktualizacje: [Discord](https://discord.com/invite/HPTZzHHwe6).

## Licencja

Darmowe i open source, MIT (zobacz `LICENSE`). Czcionki: SIL OFL 1.1, szczegóły w `THIRD_PARTY_LICENSES.md`.
