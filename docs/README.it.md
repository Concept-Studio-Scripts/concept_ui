# Concept UI

Un pacchetto UI gratuito per FiveM di Concept Studio. Notifiche, prompt di interazione, barre di avanzamento, dialoghi, menu e skill check in uno stile piatto da gioco, con tre temi e un editor in gioco. Le chiamate accettano le stesse opzioni di ox_lib, quindi il passaggio è quasi sempre solo una rinomina, e `cui_oxlib install` porta qui tutti gli script ox_lib senza modificarli.

![Concept UI: notifiche, menu contestuale, dialogo di input e menu radiale](images/preview.jpg)

[English](../README.md) · [Magyar](README.hu.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Français](README.fr.md) · Italiano · [Polski](README.pl.md) · [Português](README.pt.md)

## Cosa contiene

- Notifiche con contatore (`x2`), prompt di interazione con più tasti, barra e cerchio di avanzamento
- Dialoghi di avviso e di input, menu contestuali con sottomenu, menu a lista da tastiera, menu radiale e skill check
- Tre temi (default, midnight, light), qualsiasi colore principale e `/editui` per cambiare l'aspetto in gioco, per te o per tutto il server
- Passaggio per gli script che non puoi modificare: notifiche di ox_lib, QBCore ed ESX, più un occhio di ox_target nello stesso stile
- Si adatta alla risoluzione, il testo resta leggibile su ogni colore, otto lingue, suoni dell'interfaccia e supporto al controller
- `/cuidemo` mostra ogni parte una volta, `/cstest` prova tutto in gioco

La chat è una risorsa gratuita separata: [concept_chat](https://github.com/Concept-Studio-Scripts/concept_chat).

## Requisiti

- [concept_bridge](https://github.com/Concept-Studio-Scripts/concept_bridge) 1.0.0 o successivo (gratuito). Richiede ox_lib, oxmysql, OneSync e artifact del server 6116 o successivi.
- Un framework è facoltativo: ox_core, Qbox, QBCore ed ESX vengono riconosciuti tramite il bridge.

## Installazione

1. Installa concept_bridge.
2. Metti la cartella `concept_ui` in `resources` (senza cambiarle nome) e aggiungila a `server.cfg` dopo il bridge e prima degli script che la usano:

   ```cfg
   ensure oxmysql
   ensure ox_lib
   # qui il tuo framework e inventario
   ensure concept_bridge
   ensure concept_ui
   add_ace group.admin concept_ui.edit allow
   ```

3. Esegui una volta `cui_oxlib install` nella console del server e riavvia, così anche gli script ox_lib usano questa UI.
4. Entra e scrivi `/cuidemo`.

## Usarlo in uno script

```lua
exports.concept_ui:Notify({ title = 'Payment received', description = 'You were paid $1,250.', type = 'success' })

if exports.concept_ui:Progress({ label = 'Picking the lock', duration = 5000, canCancel = true }) then
    exports.concept_ui:ShowTextUI('Open the door', { key = 'E' })
end
```

Ogni parte con esempi (in inglese): [COMPONENTS.md](COMPONENTS.md).

## Comandi

| Comando | Chi | Cosa fa |
| --- | --- | --- |
| `/editui` | giocatori, admin | L'editor del tema. Salva per me, o per tutti con `concept_ui.edit` |
| `/cuidemo` | `concept_ui.edit` | Mostra ogni parte una volta |
| `/cstest` | `concept_ui.edit` | Prova tutto in gioco e scrive un rapporto |
| `cui_oxlib install` / `status` / `remove` | console del server | La UI di ogni script ox_lib arriva qui |
| `cui_framework install` / `status` / `uninstall` | console del server | Lo stesso per le notifiche di QBCore ed ESX |
| `editui reset` | console del server | Torna all'aspetto di `config.lua` |

## Documentazione

La descrizione dettagliata è in inglese: [Parti](COMPONENTS.md) · [Temi](THEMES.md) · [Passaggio](SWITCHING.md) · [Configurazione](CONFIG.md) · [Risoluzione dei problemi](TROUBLESHOOTING.md) · [API](API.md).

## Supporto

Realizzato da Concept Studio. Altri script: [store.conceptstudio.store](https://store.conceptstudio.store). Domande e aggiornamenti: [Discord](https://discord.com/invite/HPTZzHHwe6).

## Licenza

Gratuito e open source, MIT (vedi `LICENSE`). Font: SIL OFL 1.1, dettagli in `THIRD_PARTY_LICENSES.md`.
