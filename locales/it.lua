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
    select = 'Scegli',
    search = 'Cerca',
    chatPlaceholder = 'Scrivi qualcosa o / per i comandi',
    chatSay = 'DI',
    chatCommand = 'CMD',
    unknownCommand = 'Comando sconosciuto',
    chatModes = {
        fade = 'Chat: i messaggi svaniscono',
        always = 'Chat: sempre visibile',
        hidden = 'Chat: solo mentre scrivi',
    },
    editor = {
        title = 'Editor interfaccia',
        theme = 'Tema',
        accent = 'Colore principale',
        panel = 'Colore pannelli',
        opacity = 'Opacità pannelli',
        radius = 'Angoli',
        scale = 'Dimensione',
        preview = 'Anteprima',
        reset = 'Ripristina',
        save = 'Salva per tutti',
        saved = 'Il tema è stato salvato per tutti i giocatori.',
        noAccess = 'Non hai il permesso di modificare l’interfaccia.',
        previewText = 'Ecco come appaiono le notifiche.',
        presets = {
            default = 'Predefinito',
            glass = 'Vetro',
            midnight = 'Mezzanotte',
            light = 'Chiaro',
        },
    },
}
