-- French. Pick the language with Config.Locale; Config.Text overrides single words.
CUI = CUI or {}
CUI.Locales = CUI.Locales or {}
CUI.Locales['fr'] = {
    cancelled = 'Annulé',
    cancelHint = 'pour annuler',
    confirm = 'Confirmer',
    cancel = 'Annuler',
    back = 'Retour',
    close = 'Fermer',
    more = 'Plus',
    select = 'Choisir',
    search = 'Rechercher',
    chatPlaceholder = 'Écris quelque chose ou / pour les commandes',
    chatSay = 'DIRE',
    chatCommand = 'CMD',
    unknownCommand = 'Commande inconnue',
    chatModes = {
        fade = 'Chat : les messages s’effacent',
        always = 'Chat : toujours visible',
        hidden = 'Chat : seulement en écrivant',
    },
    editor = {
        title = 'Éditeur d’interface',
        theme = 'Thème',
        accent = 'Couleur principale',
        panel = 'Couleur des panneaux',
        opacity = 'Opacité des panneaux',
        radius = 'Coins',
        scale = 'Taille',
        preview = 'Aperçu',
        reset = 'Réinitialiser',
        save = 'Enregistrer pour tous',
        saved = 'Le thème a été enregistré pour tous les joueurs.',
        noAccess = 'Tu n’as pas le droit de modifier l’interface.',
        previewText = 'Voici à quoi ressemblent les notifications.',
        presets = {
            default = 'Par défaut',
            glass = 'Verre',
            midnight = 'Minuit',
            light = 'Clair',
        },
    },
}
