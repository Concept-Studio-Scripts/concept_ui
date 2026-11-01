-- Italian. Pick the language with Config.Locale; Config.Text overrides single words.
CUI = CUI or {}
CUI.Locales = CUI.Locales or {}
CUI.Locales['it'] = {
    cancelled = 'Annullato',
    cancelHint = 'per annullare',
    confirm = 'Conferma',
    cancel = 'Annulla',
    back = 'Indietro',
    close = 'Chiudi',
    more = 'Altro',
    select = 'Seleziona',
    search = 'Cerca',
    radialKey = 'Menu radiale',
    editor = {
        title = 'Editor dell’interfaccia',
        theme = 'Tema',
        accent = 'Colore principale',
        panel = 'Colore pannelli',
        opacity = 'Opacità pannelli',
        radius = 'Angoli',
        scale = 'Dimensione',
        preview = 'Anteprima',
        reset = 'Ripristina',
        save = 'Salva per tutti',
        saveMine = 'Salva per me',
        savedMine = 'Il tuo tema è stato salvato.',
        saved = 'Il tema è stato salvato per tutti i giocatori.',
        noAccess = 'Non hai il permesso di modificare l’interfaccia.',
        previewText = 'Ecco come appaiono le notifiche.',
        presets = {
            default = 'Predefinito',
            midnight = 'Mezzanotte',
            light = 'Chiaro',
        },
    },
}
