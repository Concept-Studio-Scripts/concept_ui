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
    chatPlaceholder = 'Schreib etwas oder / für Befehle',
    chatSay = 'SAGEN',
    chatCommand = 'BEFEHL',
    unknownCommand = 'Unbekannter Befehl',
    chatModes = {
        fade = 'Chat: Nachrichten blenden aus',
        always = 'Chat: immer sichtbar',
        hidden = 'Chat: nur beim Schreiben',
    },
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
        saved = 'Das UI-Design wurde für alle Spieler gespeichert.',
        noAccess = 'Du darfst die UI nicht bearbeiten.',
        previewText = 'So sehen Benachrichtigungen aus.',
        presets = {
            default = 'Standard',
            glass = 'Glas',
            midnight = 'Mitternacht',
            light = 'Hell',
        },
    },
}
