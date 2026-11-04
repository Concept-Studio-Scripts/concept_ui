# Concept UI (`concept_ui`), magyar leírás

[English README](../README.md) | Az API leírás csak angolul van: [API.md](API.md)

Ingyenes UI csomag FiveM-re a Concept Studiótól: értesítések, `[E]` interakciós jelzés, progress bar (sáv és kör), alert és input ablak, context, list és radial menü, skill check, és egy átszabott ox_target szem. Három téma, bármilyen fő szín, játékon belüli szerkesztő (`/editui`), nyolc nyelv. A hívások ugyanazokat az opciókat várják, mint az ox_lib, így az átállás többnyire csak átnevezés.

A chat külön resource: [concept_chat](https://github.com/Concept-Studio-Scripts/concept_chat). A concept_ui bármelyik chattel működik.

## Követelmények

- [concept_bridge](https://github.com/Concept-Studio-Scripts/concept_bridge) 1.0.0 vagy újabb, a concept_ui előtt elindítva. A manifest függőségként jelöli, ezért nélküle a concept_ui el sem indul.
- Amit a bridge kér: 6116-os vagy újabb szerver artifact, OneSync, ox_lib és oxmysql (bridge 1.1.0-tól).
- Framework nem kötelező. Az ox_core, Qbox, QBCore és ESX a bridge-en keresztül megy, framework nélküli szerveren is működik.
- Opcionális, magától felismeri: ox_target, concept_hud, concept_chat.

## Telepítés

1. Telepítsd a concept_bridge-et és amit kér.
2. Tedd a `concept_ui` mappát a `resources` mappába. A mappa neve maradjon `concept_ui`.
3. A `server.cfg` sorrendje:

   ```cfg
   ensure oxmysql
   ensure ox_lib
   # ide jön a framework és az inventory
   ensure concept_bridge
   ensure concept_ui
   # ide jönnek a scriptek, amik a concept_ui-t használják
   add_ace group.admin concept_ui.edit allow
   ```

4. A szerver konzolban egyszer futtasd: `cui_oxlib install`, aztán indítsd újra a szervert. Így az ox_lib-es scriptek (ox_inventory, ox_doorlock, ...) is ezt a UI-t használják.
5. Ha ox_target van, az `extras/ox_target/web` mappát másold az `ox_target/web` helyére (az eredetiről csinálj másolatot).
6. Játékban: `/cuidemo` egyszer végigjátszik mindent, a `/cstest` mindent letesztel és megírja a `selftest_results.md` fájlt.

## Beállítás

A `config.lua` elején van az, amit a legtöbb szerver állít: `Config.Locale` (en, hu, de, es, fr, it, pl, pt), `Config.Accent` (fő szín), `Config.Theme` (default, midnight, light), `Config.Scale` és `Config.Debug`. Lejjebb: elrendezés, HUD elrendezés, szerkesztő jog, hangok, értesítések ideje és száma, a demo parancs és az ox_lib patch beállításai.

Az `/editui` élő előnézettel állítja a kinézetet. A játékos magának menthet, adminnak (`concept_ui.edit`) mindenkinek is. A mentett `theme.json` erősebb a `config.lua`-nál.

## Concept Bridge

A bridge mondja meg a concept_ui-nak, melyik framework fut (látszik az indulási sorban és a `/cstest` jelentésben), így a concept_ui-ban nincs saját framework kód. A FiveM `dependency` nem tud verziót ellenőrizni, ezért régebbi bridge-et nem fog meg induláskor: 1.0.0 vagy újabb kell. A bridge következő kiadásától a bridge magától a concept_ui-t választja értesítésre, help textre, progress barra, menüre és input ablakra.

## Keretrendszer értesítések

A szerver konzolban a `cui_framework install` egy sort tesz a `QBCore.Functions.Notify` és az `ESX.ShowNotification` elejére (és elvégzi a `cui_oxlib install` lépést is), így ezek az értesítések is a concept_ui-ban jelennek meg. Utána indítsd újra a szervert. A `cui_framework status` megmutatja, mi jön ide, a `cui_framework uninstall` visszaállítja. Az eredeti fájlok másolata a `backups` mappába kerül; keretrendszer frissítés után futtasd újra. ESX-en a patch helyett az `extras/esx_notify` is használható a gyári `esx_notify` helyett. A `Config.Takeover` keretrendszerenként kikapcsolja. Az egész felület a képernyő felbontásával méreteződik (1920 × 1080 az alap).

## Kompatibilitás

ox_core, Qbox, QBCore, ESX és framework nélküli szerverek, a bridge-en át. ox_lib hívások: `cui_oxlib install`, bármelyik ox_lib verzión. ESX és QBCore értesítés formátum: `exports.concept_ui:Notify(msg, type, ms)`. Részletek: [OX_LIB_COVERAGE.md](OX_LIB_COVERAGE.md).

<!-- config-reference -->
## Beállítások áttekintése

A `config.lua` minden beállítása. A fájlban lévő megjegyzések részletesebben leírják.

| Kulcs | Alapérték | Mit csinál |
|---|---|---|
| `Config.Locale` | `'en'` | Nyelv (en, hu, de, fr, es, it, pl, pt) |
| `Config.Accent` | `'#0055c4'` | Fő szín, a concept_chat is használja |
| `Config.Theme` | `{ preset = 'default' }` | Kezdő téma: preset, background, opacity, radius |
| `Config.Scale` | `1.0` | UI méret |
| `Config.Debug` | `false` | Több konzol sor és /uitest |
| `Config.Layout` | `see config` | Az egyes elemek helye (notify, textui, progress, circle, context, skill, menu) |
| `Config.HudLayout` | `see config` | Layout felülírások amíg a concept_hud fut; false = HUD figyelmen kívül |
| `Config.HideOnPause` | `true` | Elrejtés a szünet menü alatt |
| `Config.FollowHud` | `true` | Elrejtés amíg a concept_hud blokkolva van |
| `Config.EditPermission` | `'concept_ui.edit'` | ACE, amivel az /editui-ban mindenkinek menthető kinézet |
| `Config.PlayerThemes` | `true` | A játékosok saját kinézetet menthetnek; false = /editui csak adminnak |
| `Config.FontAwesome` | `true` | Font Awesome ikonok (kikapcsolva vagy offline a beépítettek) |
| `Config.Colors` | `success, error, warning, info` | Szín értesítés típusonként (hex); primary nélkül az Accent |
| `Config.Duration` | `5000` | Értesítés ideje ms-ban, ha a hívás nem ad meg |
| `Config.MaxVisible` | `5` | Egyszerre látható értesítések sarkonként |
| `Config.Stack` | `true` | Ismételt látható értesítés x2 számlálót kap |
| `Config.Sound` | `enabled, volume, events` | UI hangok: enabled, volume és eseményenként (notify, error, open, close, move, select) |
| `Config.Progress` | `{ cancelControl = 73, cancelKeyLabel = 'X' }` | A megszakítható progress bar billentyűje és felirata |
| `Config.Radial` | `{ enabled = true, key = 'z', hold = false }` | Radiál menü be/ki, billentyű, nyomva tartás |
| `Config.Text` | `{}` | A nyelvi fájl egyes szavainak felülírása |
| `Config.Demo` | `{ command = 'cuidemo', permission = 'concept_ui.edit' }` | /cuidemo parancs és ACE; false eltávolítja |
| `Config.Selftest` | `{ enabled = true, command = 'cuitest', combined = 'cstest', permission = 'concept_ui.edit' }` | /cuitest és /cstest önteszt, selftest_results.md/.json fájlt ír |
| `Config.OxLibAutoPatch` | `false` | A cui_oxlib install automatikusan fut induláskor |
| `Config.OxLibHint` | `true` | Konzol figyelmeztetés amíg az ox_lib saját UI-t rajzol |
| `Config.Takeover` | `{ qb = true, esx = true, oxlib = true }` | Mely keretrendszer UI-kat vegye át a cui_framework; false = hagyja |
<!-- /config-reference -->

## Gyakori kérdések és hibák

- A concept_ui nem indul, a konzol szerint `Could not find dependency concept_bridge`: hiányzik a bridge, más a mappa neve, vagy hibával állt le. A mappa neve legyen `concept_bridge`, az `ensure concept_bridge` legyen az `ensure concept_ui` felett, és nézd meg a bridge saját hibáit (gyakran hiányzik az ox_lib, az oxmysql vagy a OneSync).
- Az indulási sorban `framework: none` áll: a bridge nem talált frameworköt. Framework nélküli szerveren ez rendben van, máskor a framework induljon a bridge előtt.
- Az ox scriptek még az ox_lib kinézetét mutatják: `cui_oxlib install` és újraindítás. ox_lib frissítés után újra, vagy `Config.OxLibAutoPatch = true`.
- A `/cuidemo` szerint nincs jogod: `add_ace group.admin concept_ui.edit allow`, és legyél abban a csoportban, vagy `Config.Demo.permission = false`.
- Az ikonok helyén négyzet van: a Font Awesome a jsDelivr-ről töltődik. Ha blokkolva van, `Config.FontAwesome = false`.
- A `config.lua` módosítás után nem változott a kinézet: a mentett `theme.json` nyer. Szerver konzolban: `editui reset`.
- Egy script `No such export` hibát dob a concept_ui-ra: előbb indul, mint a concept_ui. Tedd lejjebb a `server.cfg`-ben.

## Támogatás és licenc

Támogatás: [Discord](https://discord.com/invite/HPTZzHHwe6). További scriptek: [store.conceptstudio.store](https://store.conceptstudio.store). Kód: MIT. Betűtípusok: SIL OFL 1.1. Részletek: `THIRD_PARTY_LICENSES.md`.
