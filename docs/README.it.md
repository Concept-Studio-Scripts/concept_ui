# Concept UI (`concept_ui`), guida in italiano

[English README](../README.md) | Il riferimento delle API è solo in inglese: [API.md](API.md)

Un pacchetto UI gratuito per FiveM di Concept Studio: notifiche, prompt di interazione `[E]`, progress bar (barra e cerchio), finestre di avviso e di input, menu context, list e radial, skill check e un occhio di ox_target ridisegnato. Tre temi, qualsiasi colore principale, un editor in gioco (`/editui`) e otto lingue. Le chiamate accettano le stesse opzioni di ox_lib, quindi passare a concept_ui di solito è solo un cambio di nome.

La chat è una resource separata: [concept_chat](https://github.com/Concept-Studio-Scripts/concept_chat). concept_ui funziona con qualsiasi chat.

## Requisiti

- [concept_bridge](https://github.com/Concept-Studio-Scripts/concept_bridge) 1.0.0 o successivo, avviato prima di concept_ui. Il manifest lo dichiara come dipendenza, quindi senza di esso concept_ui non parte.
- Cosa chiede il bridge: artifact del server 6116 o successivi, OneSync, ox_lib e oxmysql (dal bridge 1.1.0).
- Il framework è facoltativo. ox_core, Qbox, QBCore ed ESX passano dal bridge, e funziona anche un server senza framework.
- Facoltativi, riconosciuti da soli: ox_target, concept_hud, concept_chat.

## Installazione

1. Installa concept_bridge e quello che richiede.
2. Metti la cartella `concept_ui` in `resources`. Il nome resta `concept_ui`.
3. Ordine nel `server.cfg`:

   ```cfg
   ensure oxmysql
   ensure ox_lib
   # qui il tuo framework e l'inventario
   ensure concept_bridge
   ensure concept_ui
   # qui gli script che usano concept_ui
   add_ace group.admin concept_ui.edit allow
   ```

4. Esegui una volta `cui_oxlib install` nella console del server e riavvia. Così anche gli script ox_lib (ox_inventory, ox_doorlock, ...) usano questa UI.
5. Con ox_target puoi copiare `extras/ox_target/web` sopra `ox_target/web` (prima fai una copia dell'originale).
6. In gioco: `/cuidemo` mostra ogni parte una volta, `/cstest` prova tutto e scrive `selftest_results.md`.

## Configurazione

All'inizio di `config.lua` c'è quello che quasi tutti i server cambiano: `Config.Locale` (en, hu, de, es, fr, it, pl, pt), `Config.Accent` (colore principale), `Config.Theme` (default, midnight, light), `Config.Scale` e `Config.Debug`. Più sotto: layout, layout con l'HUD, permesso dell'editor, suoni, durata e numero delle notifiche, il comando demo e le opzioni della patch di ox_lib.

`/editui` cambia l'aspetto con anteprima dal vivo. Ogni giocatore salva il proprio, gli admin (`concept_ui.edit`) uno per tutti. Un `theme.json` salvato ha la precedenza su `config.lua`.

## Concept Bridge

Il bridge dice a concept_ui quale framework è in uso (si vede nella riga di avvio e nel report di `/cstest`), per questo concept_ui non ha codice framework proprio. `dependency` in FiveM non controlla le versioni, quindi un bridge vecchio non viene segnalato all'avvio: usa la 1.0.0 o successiva. Dalla prossima versione del bridge, il bridge sceglie da solo concept_ui per notifiche, help text, progress bar, menu e finestre di input.

## Notifiche del framework

`cui_framework install` nella console del server aggiunge una riga all'inizio di `QBCore.Functions.Notify` e `ESX.ShowNotification` (e fa anche `cui_oxlib install`), così quelle notifiche appaiono in concept_ui. Poi riavvia il server. `cui_framework status` mostra cosa è coperto e `cui_framework uninstall` annulla. Prima viene salvata una copia dei file in `backups`; dopo un aggiornamento del framework eseguilo di nuovo. Su ESX, al posto della patch puoi usare `extras/esx_notify` invece dell'`esx_notify` originale. `Config.Takeover` lo disattiva per framework. Tutta l'interfaccia si adatta alla risoluzione dello schermo (base 1920 × 1080).

## Compatibilità

ox_core, Qbox, QBCore, ESX e server senza framework, tramite il bridge. Chiamate ox_lib: `cui_oxlib install`, su qualsiasi versione di ox_lib. Formato notifica di ESX e QBCore: `exports.concept_ui:Notify(msg, type, ms)`. Dettagli: [OX_LIB_COVERAGE.md](OX_LIB_COVERAGE.md).

<!-- config-reference -->
## Riferimento configurazione

Ogni impostazione di `config.lua`. I commenti nel file la spiegano meglio.

| Chiave | Predefinito | Cosa fa |
|---|---|---|
| `Config.Locale` | `'en'` | Lingua (en, hu, de, fr, es, it, pl, pt) |
| `Config.Accent` | `'#0055c4'` | Colore principale, anche per concept_chat |
| `Config.Theme` | `{ preset = 'default' }` | Tema iniziale: preset, background, opacity, radius |
| `Config.Scale` | `1.0` | Dimensione UI |
| `Config.Debug` | `false` | Più righe in console e /uitest |
| `Config.Layout` | `see config` | Posizione di ogni parte (notify, textui, progress, circle, context, skill, menu) |
| `Config.HudLayout` | `see config` | Sostituisce Layout con concept_hud attivo; false = ignora l'HUD |
| `Config.HideOnPause` | `true` | Nascondi nel menu di pausa |
| `Config.FollowHud` | `true` | Nascondi quando concept_hud è bloccato |
| `Config.EditPermission` | `'concept_ui.edit'` | ACE che può salvare l'aspetto per tutti in /editui |
| `Config.PlayerThemes` | `true` | I giocatori salvano il proprio aspetto; false = /editui solo admin |
| `Config.FontAwesome` | `true` | Carica le icone Font Awesome (altrimenti quelle integrate) |
| `Config.Colors` | `success, error, warning, info` | Colore per tipo di notifica (hex); senza primary vale Accent |
| `Config.Duration` | `5000` | Durata in ms se la chiamata non la indica |
| `Config.MaxVisible` | `5` | Notifiche visibili insieme per angolo |
| `Config.Stack` | `true` | Una ripetizione mostra un contatore x2 |
| `Config.Sound` | `enabled, volume, events` | Suoni: enabled, volume e ogni evento (notify, error, open, close, move, select) |
| `Config.Progress` | `{ cancelControl = 73, cancelKeyLabel = 'X' }` | Tasto che annulla la barra di avanzamento e la sua etichetta |
| `Config.Radial` | `{ enabled = true, key = 'z', hold = false }` | Menu radiale on/off, tasto, tieni premuto |
| `Config.Text` | `{}` | Cambiare parole del file di lingua |
| `Config.Demo` | `{ command = 'cuidemo', permission = 'concept_ui.edit' }` | Comando /cuidemo e ACE; false lo rimuove |
| `Config.Selftest` | `{ enabled = true, command = 'cuitest', combined = 'cstest', permission = 'concept_ui.edit' }` | Autotest /cuitest e /cstest, scrive selftest_results.md/.json |
| `Config.OxLibAutoPatch` | `false` | Esegue cui_oxlib install all'avvio |
| `Config.OxLibHint` | `true` | Avviso in console finché ox_lib usa la sua UI |
| `Config.Takeover` | `{ qb = true, esx = true, oxlib = true }` | Quali UI dei framework prende cui_framework; false = lascia stare |
<!-- /config-reference -->

## Domande frequenti e problemi

- concept_ui non parte e la console dice `Could not find dependency concept_bridge`: il bridge manca, la sua cartella ha un altro nome o si è fermato per un errore. Chiama la cartella `concept_bridge`, metti `ensure concept_bridge` sopra `ensure concept_ui` e guarda gli errori del bridge (spesso mancano ox_lib, oxmysql o OneSync).
- La riga di avvio dice `framework: none`: il bridge non ha trovato un framework. Su un server senza framework va bene, altrimenti avvia il framework prima del bridge.
- Gli script ox hanno ancora l'aspetto di ox_lib: `cui_oxlib install` e riavvio. Dopo un aggiornamento di ox_lib rifallo, oppure `Config.OxLibAutoPatch = true`.
- `/cuidemo` dice che non hai accesso: `add_ace group.admin concept_ui.edit allow` ed essere in quel gruppo, oppure `Config.Demo.permission = false`.
- Le icone sono quadratini: Font Awesome si carica da jsDelivr. Se è bloccato, `Config.FontAwesome = false`.
- Ho modificato `config.lua` e non cambia nulla: vince il `theme.json` salvato. Nella console del server, `editui reset`.
- Uno script dà `No such export` su concept_ui: parte prima di concept_ui. Spostalo più in basso nel `server.cfg`.

## Supporto e licenza

Supporto: [Discord](https://discord.com/invite/HPTZzHHwe6). Altri script: [store.conceptstudio.store](https://store.conceptstudio.store). Codice: MIT. Font: SIL OFL 1.1. Dettagli in `THIRD_PARTY_LICENSES.md`.
