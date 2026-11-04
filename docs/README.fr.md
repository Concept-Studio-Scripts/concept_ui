# Concept UI (`concept_ui`), guide en français

[English README](../README.md) | La référence de l'API n'existe qu'en anglais : [API.md](API.md)

Un pack d'UI gratuit pour FiveM par Concept Studio : notifications, invite d'interaction `[E]`, barre de progression (barre et cercle), boîtes d'alerte et de saisie, menus context, list et radial, skill check et un œil ox_target redessiné. Trois thèmes, n'importe quelle couleur principale, un éditeur en jeu (`/editui`) et huit langues. Les appels prennent les mêmes options qu'ox_lib, donc passer de l'un à l'autre revient surtout à renommer.

Le chat est une ressource à part : [concept_chat](https://github.com/Concept-Studio-Scripts/concept_chat). concept_ui fonctionne avec n'importe quel chat.

## Prérequis

- [concept_bridge](https://github.com/Concept-Studio-Scripts/concept_bridge) 1.0.0 ou plus récent, démarré avant concept_ui. Le manifest le déclare en dépendance, donc concept_ui ne démarre pas sans lui.
- Ce que demande le bridge : artifacts serveur 6116 ou plus récents, OneSync, ox_lib et oxmysql (à partir du bridge 1.1.0).
- Le framework est facultatif. ox_core, Qbox, QBCore et ESX passent par le bridge, et un serveur sans framework marche aussi.
- Facultatif, détecté tout seul : ox_target, concept_hud, concept_chat.

## Installation

1. Installe concept_bridge et ce dont il a besoin.
2. Place le dossier `concept_ui` dans `resources`. Garde le nom `concept_ui`.
3. Ordre dans le `server.cfg` :

   ```cfg
   ensure oxmysql
   ensure ox_lib
   # ici ton framework et ton inventaire
   ensure concept_bridge
   ensure concept_ui
   # ici les scripts qui utilisent concept_ui
   add_ace group.admin concept_ui.edit allow
   ```

4. Lance une fois `cui_oxlib install` dans la console du serveur, puis redémarre. Les scripts ox_lib (ox_inventory, ox_doorlock, ...) utilisent alors aussi cette UI.
5. Avec ox_target, tu peux copier `extras/ox_target/web` par-dessus `ox_target/web` (garde une copie de l'original).
6. En jeu : `/cuidemo` montre chaque élément une fois, `/cstest` teste tout et écrit `selftest_results.md`.

## Configuration

Le début de `config.lua` contient ce que la plupart des serveurs changent : `Config.Locale` (en, hu, de, es, fr, it, pl, pt), `Config.Accent` (couleur principale), `Config.Theme` (default, midnight, light), `Config.Scale` et `Config.Debug`. Plus bas : disposition, disposition avec le HUD, permission de l'éditeur, sons, durée et nombre de notifications, la commande de démo et les options du patch ox_lib.

`/editui` change l'apparence avec un aperçu en direct. Un joueur enregistre la sienne, un admin (`concept_ui.edit`) une pour tout le monde. Un `theme.json` enregistré passe avant `config.lua`.

## Concept Bridge

Le bridge indique à concept_ui quel framework tourne (visible dans la ligne de démarrage et le rapport `/cstest`), c'est pourquoi concept_ui n'a pas de code framework à lui. `dependency` dans FiveM ne vérifie pas les versions, un bridge trop ancien n'est donc pas repéré au démarrage : utilise la 1.0.0 ou plus récente. À partir de la prochaine version du bridge, il choisit concept_ui tout seul pour les notifications, le help text, la barre de progression, les menus et les boîtes de saisie.

## Notifications du framework

`cui_framework install` dans la console du serveur ajoute une ligne au début de `QBCore.Functions.Notify` et `ESX.ShowNotification` (et fait aussi `cui_oxlib install`), pour que ces notifications s'affichent dans concept_ui. Redémarrez ensuite le serveur. `cui_framework status` indique ce qui est couvert et `cui_framework uninstall` annule. Une copie des fichiers va d'abord dans `backups` ; après une mise à jour du framework, relancez la commande. Sous ESX, au lieu du patch, vous pouvez utiliser `extras/esx_notify` à la place de l'`esx_notify` d'origine. `Config.Takeover` le désactive par framework. Toute l'interface s'adapte à la résolution de l'écran (base 1920 × 1080).

## Compatibilité

ox_core, Qbox, QBCore, ESX et serveurs sans framework, via le bridge. Appels ox_lib : `cui_oxlib install`, sur toutes les versions d'ox_lib. Format de notification ESX et QBCore : `exports.concept_ui:Notify(msg, type, ms)`. Détails : [OX_LIB_COVERAGE.md](OX_LIB_COVERAGE.md).

<!-- config-reference -->
## Référence de configuration

Chaque réglage de `config.lua`. Les commentaires du fichier donnent plus de détails.

| Clé | Défaut | Rôle |
|---|---|---|
| `Config.Locale` | `'en'` | Langue (en, hu, de, fr, es, it, pl, pt) |
| `Config.Accent` | `'#0055c4'` | Couleur principale, aussi pour concept_chat |
| `Config.Theme` | `{ preset = 'default' }` | Thème de départ : preset, background, opacity, radius |
| `Config.Scale` | `1.0` | Taille de l'UI |
| `Config.Debug` | `false` | Plus de lignes console et /uitest |
| `Config.Layout` | `see config` | Position de chaque partie (notify, textui, progress, circle, context, skill, menu) |
| `Config.HudLayout` | `see config` | Remplace Layout quand concept_hud tourne ; false = ignorer le HUD |
| `Config.HideOnPause` | `true` | Masquer pendant le menu pause |
| `Config.FollowHud` | `true` | Masquer quand concept_hud est bloqué |
| `Config.EditPermission` | `'concept_ui.edit'` | ACE qui peut enregistrer le style pour tous dans /editui |
| `Config.PlayerThemes` | `true` | Les joueurs gardent leur propre style ; false = /editui admin seulement |
| `Config.FontAwesome` | `true` | Charger les icônes Font Awesome (sinon icônes intégrées) |
| `Config.Colors` | `success, error, warning, info` | Couleur par type de notification (hex) ; sans primary, Accent |
| `Config.Duration` | `5000` | Durée en ms si l'appel n'en donne pas |
| `Config.MaxVisible` | `5` | Notifications visibles à la fois par coin |
| `Config.Stack` | `true` | Une répétition affiche un compteur x2 |
| `Config.Sound` | `enabled, volume, events` | Sons : enabled, volume et chaque événement (notify, error, open, close, move, select) |
| `Config.Progress` | `{ cancelControl = 73, cancelKeyLabel = 'X' }` | Touche qui annule la barre de progression et son libellé |
| `Config.Radial` | `{ enabled = true, key = 'z', hold = false }` | Menu radial on/off, touche, maintenir pour ouvrir |
| `Config.Text` | `{}` | Remplacer des mots du fichier de langue |
| `Config.Demo` | `{ command = 'cuidemo', permission = 'concept_ui.edit' }` | Commande /cuidemo et son ACE ; false la retire |
| `Config.Selftest` | `{ enabled = true, command = 'cuitest', combined = 'cstest', permission = 'concept_ui.edit' }` | Autotest /cuitest et /cstest, écrit selftest_results.md/.json |
| `Config.OxLibAutoPatch` | `false` | Lance cui_oxlib install au démarrage |
| `Config.OxLibHint` | `true` | Avis console tant que ox_lib dessine sa propre UI |
| `Config.Takeover` | `{ qb = true, esx = true, oxlib = true }` | Quelles UI de framework cui_framework reprend ; false = ne pas toucher |
<!-- /config-reference -->

## FAQ et dépannage

- concept_ui ne démarre pas et la console affiche `Could not find dependency concept_bridge` : le bridge manque, son dossier porte un autre nom ou il s'est arrêté sur une erreur. Nomme le dossier `concept_bridge`, mets `ensure concept_bridge` au-dessus de `ensure concept_ui` et regarde les erreurs du bridge (souvent ox_lib, oxmysql ou OneSync manquant).
- La ligne de démarrage indique `framework: none` : le bridge n'a trouvé aucun framework. Normal sur un serveur sans framework, sinon démarre le framework avant le bridge.
- Les scripts ox gardent l'apparence d'ox_lib : `cui_oxlib install` puis redémarrage. Après une mise à jour d'ox_lib, recommence, ou mets `Config.OxLibAutoPatch = true`.
- `/cuidemo` refuse l'accès : `add_ace group.admin concept_ui.edit allow` et être dans ce groupe, ou `Config.Demo.permission = false`.
- Les icônes sont des carrés : Font Awesome se charge depuis jsDelivr. S'il est bloqué, `Config.FontAwesome = false`.
- Rien ne change après avoir modifié `config.lua` : le `theme.json` enregistré gagne. Dans la console du serveur, `editui reset`.
- Un script affiche `No such export` pour concept_ui : il démarre avant concept_ui. Descends-le dans le `server.cfg`.

## Support et licence

Support : [Discord](https://discord.com/invite/HPTZzHHwe6). Autres scripts : [store.conceptstudio.store](https://store.conceptstudio.store). Code : MIT. Polices : SIL OFL 1.1. Détails dans `THIRD_PARTY_LICENSES.md`.
