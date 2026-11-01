-- Polish. Pick the language with Config.Locale; Config.Text overrides single words.
CUI = CUI or {}
CUI.Locales = CUI.Locales or {}
CUI.Locales['pl'] = {
    cancelled = 'Anulowano',
    cancelHint = 'aby anulować',
    confirm = 'Potwierdź',
    cancel = 'Anuluj',
    back = 'Wstecz',
    close = 'Zamknij',
    more = 'Więcej',
    select = 'Wybierz',
    search = 'Szukaj',
    radialKey = 'Menu kołowe',
    editor = {
        title = 'Edytor interfejsu',
        theme = 'Motyw',
        accent = 'Kolor główny',
        panel = 'Kolor paneli',
        opacity = 'Krycie paneli',
        radius = 'Narożniki',
        scale = 'Rozmiar',
        preview = 'Podgląd',
        reset = 'Resetuj',
        save = 'Zapisz dla wszystkich',
        saveMine = 'Zapisz dla mnie',
        savedMine = 'Zapisano twój motyw.',
        saved = 'Zapisano motyw dla wszystkich graczy.',
        noAccess = 'Nie masz uprawnień do edycji interfejsu.',
        previewText = 'Tak wyglądają powiadomienia.',
        presets = {
            default = 'Domyślny',
            midnight = 'Północ',
            light = 'Jasny',
        },
    },
}
