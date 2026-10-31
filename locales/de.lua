-- German. Pick the language with Config.Locale; Config.Text overrides single words.
CUI = CUI or {}
CUI.Locales = CUI.Locales or {}
CUI.Locales['de'] = {
    cancelled = 'Abgebrochen',
    cancelHint = 'zum Abbrechen',
    confirm = 'Bestätigen',
    cancel = 'Abbrechen',
    back = 'Zurück',
    close = 'Schließen',
    more = 'Mehr',
    select = 'Auswählen',
    search = 'Suchen',
    radialKey = 'Radialmenü',
    editor = {
        title = 'UI-Editor',
        theme = 'Design',
        accent = 'Hauptfarbe',
        panel = 'Panelfarbe',
        opacity = 'Panel-Deckkraft',
        radius = 'Ecken',
        scale = 'Größe',
        preview = 'Vorschau',
        reset = 'Zurücksetzen',
        save = 'Für alle speichern',
        saveMine = 'Für mich speichern',
        savedMine = 'Dein UI-Design wurde gespeichert.',
        saved = 'Das UI-Design wurde für alle Spieler gespeichert.',
        noAccess = 'Du darfst die UI nicht bearbeiten.',
        previewText = 'So sehen Benachrichtigungen aus.',
        presets = {
            default = 'Standard',
            midnight = 'Mitternacht',
            light = 'Hell',
        },
    },
}
