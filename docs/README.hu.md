# Concept UI

Ingyenes UI csomag FiveM-re a Concept Studiotól. Értesítések, interakciós promptok, progress barok, dialógusok, menük és skill checkek egy egységes, játékos stílusban, három témával és játékon belüli szerkesztővel. A hívások ugyanazokat az opciókat fogadják, mint az ox_lib, így az átállás többnyire csak átnevezés, a `cui_oxlib install` pedig minden ox_lib scriptet átküld ide, szerkesztés nélkül.

![Concept UI: értesítések, context menü, input dialógus és radiális menü](images/preview.jpg)

[English](../README.md) · Magyar · [Deutsch](README.de.md) · [Español](README.es.md) · [Français](README.fr.md) · [Italiano](README.it.md) · [Polski](README.pl.md) · [Português](README.pt.md)

## Mi van benne

- Értesítések halmozással (`x2`), interakciós prompt több gombbal, progress bar és kör
- Alert és input dialógus, context menük almenükkel, billentyűzetes lista menük, radiális menü és skill check
- Három téma (default, midnight, light), bármilyen fő szín, és `/editui` a kinézet állításához játékban, magadnak vagy az egész szervernek
- Átadás a nem szerkeszthető scripteknek: ox_lib, QBCore és ESX értesítések, plusz ox_target szem ugyanebben a stílusban
- A képernyő felbontásával skálázódik, a szöveg minden színen olvasható, nyolc nyelv, UI hangok és kontroller támogatás
- A `/cuidemo` minden részt megmutat egyszer, a `/cstest` mindent tesztel játékban

A chat külön ingyenes resource: [concept_chat](https://github.com/Concept-Studio-Scripts/concept_chat).

## Követelmények

- [concept_bridge](https://github.com/Concept-Studio-Scripts/concept_bridge) 1.0.0 vagy újabb (ingyenes). Ehhez kell az ox_lib, az oxmysql, a OneSync és 6116-os vagy újabb szerver artifact.
- Framework nem kötelező: az ox_core, Qbox, QBCore és ESX a bridge-en keresztül ismerhető fel.

## Telepítés

1. Telepítsd a concept_bridge-et.
2. Tedd a `concept_ui` mappát a `resources`-ba (a nevét ne változtasd), és vedd fel a `server.cfg`-be a bridge után, az őt használó scriptek elé:

   ```cfg
   ensure oxmysql
   ensure ox_lib
   # a frameworköd és az inventoryd ide
   ensure concept_bridge
   ensure concept_ui
   add_ace group.admin concept_ui.edit allow
   ```

3. Futtasd egyszer a `cui_oxlib install` parancsot a szerver konzolban, majd indítsd újra a szervert, így az ox_lib scriptek is ezt a UI-t használják.
4. Lépj be, és írd be: `/cuidemo`.

QBCore és ESX értesítésekhez: a szerver konzolban `cui_framework install`, utána teljes szerverújraindítás. A `cui_framework status` megmutatja, hogy a qb-core, az es_extended és az ox_lib értesítései ide jönnek-e, a `cui_framework uninstall` visszaállítja az eredetit (a másolat a `concept_ui/backups` mappában van). Framework frissítés után futtasd újra, induláskor a konzol szól, ha kell. ESX-en a patch helyett használhatod az `extras/esx_notify` mappát a gyári `esx_notify` helyére. Qboxon az ox_lib rész elég.

## Használat scriptben

```lua
exports.concept_ui:Notify({ title = 'Payment received', description = 'You were paid $1,250.', type = 'success' })

if exports.concept_ui:Progress({ label = 'Picking the lock', duration = 5000, canCancel = true }) then
    exports.concept_ui:ShowTextUI('Open the door', { key = 'E' })
end
```

Minden rész példákkal (angolul): [COMPONENTS.md](COMPONENTS.md).

## Parancsok

| Parancs | Ki | Mit csinál |
| --- | --- | --- |
| `/editui` | játékosok, adminok | A téma szerkesztő. Mentés magamnak, vagy mindenkinek a `concept_ui.edit` joggal |
| `/cuidemo` | `concept_ui.edit` | Minden részt megmutat egyszer |
| `/cstest` | `concept_ui.edit` | Mindent tesztel játékban és jelentést ír |
| `cui_oxlib install` / `status` / `remove` | szerver konzol | Minden ox_lib script UI-ja ide jön |
| `cui_framework install` / `status` / `uninstall` | szerver konzol | Ugyanez a QBCore és ESX értesítésekre |
| `editui reset` | szerver konzol | Vissza a `config.lua` kinézetéhez |

## Dokumentáció

A részletes leírás angolul van: [Részek](COMPONENTS.md) · [Témák](THEMES.md) · [Átállás](SWITCHING.md) · [Beállítások](CONFIG.md) · [Hibaelhárítás](TROUBLESHOOTING.md) · [API](API.md).

## Támogatás

A Concept Studio készítette. További scriptek: [store.conceptstudio.store](https://store.conceptstudio.store). Kérdések és frissítések: [Discord](https://discord.com/invite/HPTZzHHwe6).

## Licenc

Ingyenes és nyílt forráskódú, MIT (lásd `LICENSE`). Betűtípusok: SIL OFL 1.1, részletek a `THIRD_PARTY_LICENSES.md`-ben.
