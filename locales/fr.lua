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
    select = 'Sélectionner',
    search = 'Rechercher',
    radialKey = 'Menu radial',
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
        saveMine = 'Enregistrer pour moi',
        savedMine = 'Votre thème a été enregistré.',
        saved = 'Le thème a été enregistré pour tous les joueurs.',
        noAccess = 'Vous n’avez pas le droit de modifier l’interface.',
        previewText = 'Voici à quoi ressemblent les notifications.',
        presets = {
            default = 'Par défaut',
            midnight = 'Minuit',
            light = 'Clair',
        },
    },
}
