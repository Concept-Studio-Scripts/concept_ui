# Concept UI

Un pack d'interface gratuit pour FiveM par Concept Studio. Notifications, invites d'interaction, barres de progression, dialogues, menus et tests d'adresse dans un style plat de jeu, avec trois thèmes et un éditeur en jeu. Les appels prennent les mêmes options qu'ox_lib, donc passer de l'un à l'autre se résume souvent à renommer, et `cui_oxlib install` fait passer tous les scripts ox_lib sans les modifier.

![Concept UI : notifications, menu contextuel, dialogue de saisie et menu radial](images/preview.jpg)

[English](../README.md) · [Magyar](README.hu.md) · [Deutsch](README.de.md) · [Español](README.es.md) · Français · [Italiano](README.it.md) · [Polski](README.pl.md) · [Português](README.pt.md)

## Ce qu'il contient

- Notifications avec compteur (`x2`), invite d'interaction à plusieurs touches, barre et cercle de progression
- Dialogues d'alerte et de saisie, menus contextuels avec sous-menus, menus en liste au clavier, menu radial et tests d'adresse
- Trois thèmes (default, midnight, light), n'importe quelle couleur principale, et `/editui` pour changer le style en jeu, pour toi ou pour tout le serveur
- Reprise des scripts que tu ne peux pas modifier : notifications ox_lib, QBCore et ESX, plus un œil ox_target dans le même style
- S'adapte à la résolution, le texte reste lisible sur toute couleur, huit langues, sons d'interface et prise en charge de la manette
- `/cuidemo` montre chaque partie une fois, `/cstest` teste tout en jeu

Le chat est une ressource gratuite à part : [concept_chat](https://github.com/Concept-Studio-Scripts/concept_chat).

## Prérequis

- [concept_bridge](https://github.com/Concept-Studio-Scripts/concept_bridge) 1.0.0 ou plus récent (gratuit). Il demande ox_lib, oxmysql, OneSync et des artifacts serveur 6116 ou plus récents.
- Un framework est facultatif : ox_core, Qbox, QBCore et ESX sont détectés par le bridge.

## Installation

1. Installe concept_bridge.
2. Mets le dossier `concept_ui` dans `resources` (garde ce nom) et ajoute-le à `server.cfg` après le bridge et avant les scripts qui l'utilisent :

   ```cfg
   ensure oxmysql
   ensure ox_lib
   # ton framework et ton inventaire ici
   ensure concept_bridge
   ensure concept_ui
   add_ace group.admin concept_ui.edit allow
   ```

3. Lance une fois `cui_oxlib install` dans la console du serveur puis redémarre, pour que les scripts ox_lib utilisent aussi cette interface.
4. Connecte-toi et tape `/cuidemo`.

## L'utiliser dans un script

```lua
exports.concept_ui:Notify({ title = 'Payment received', description = 'You were paid $1,250.', type = 'success' })

if exports.concept_ui:Progress({ label = 'Picking the lock', duration = 5000, canCancel = true }) then
    exports.concept_ui:ShowTextUI('Open the door', { key = 'E' })
end
```

Chaque partie avec des exemples (en anglais) : [COMPONENTS.md](COMPONENTS.md).

## Commandes

| Commande | Qui | Ce qu'elle fait |
| --- | --- | --- |
| `/editui` | joueurs, admins | L'éditeur de thème. Enregistrer pour moi, ou pour tous avec `concept_ui.edit` |
| `/cuidemo` | `concept_ui.edit` | Montre chaque partie une fois |
| `/cstest` | `concept_ui.edit` | Teste tout en jeu et écrit un rapport |
| `cui_oxlib install` / `status` / `remove` | console du serveur | L'interface de chaque script ox_lib passe ici |
| `cui_framework install` / `status` / `uninstall` | console du serveur | Pareil pour les notifications QBCore et ESX |
| `editui reset` | console du serveur | Retour au style de `config.lua` |

## Documentation

La description détaillée est en anglais : [Parties](COMPONENTS.md) · [Thèmes](THEMES.md) · [Migration](SWITCHING.md) · [Configuration](CONFIG.md) · [Dépannage](TROUBLESHOOTING.md) · [API](API.md).

## Support

Fait par Concept Studio. Plus de scripts : [store.conceptstudio.store](https://store.conceptstudio.store). Questions et mises à jour : [Discord](https://discord.com/invite/HPTZzHHwe6).

## Licence

Gratuit et open source, MIT (voir `LICENSE`). Polices : SIL OFL 1.1, détails dans `THIRD_PARTY_LICENSES.md`.
