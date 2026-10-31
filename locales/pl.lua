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
    chatPlaceholder = 'Napisz coś lub / aby użyć komend',
    chatSay = 'MÓW',
    chatCommand = 'KOMENDA',
    unknownCommand = 'Nieznana komenda',
    chatModes = {
        fade = 'Czat: wiadomości znikają',
        always = 'Czat: zawsze widoczny',
        hidden = 'Czat: tylko podczas pisania',
    },
    editor = {
        title = 'Edytor UI',
        theme = 'Motyw',
        accent = 'Kolor główny',
        panel = 'Kolor paneli',
        opacity = 'Krycie paneli',
        radius = 'Narożniki',
        scale = 'Rozmiar',
        preview = 'Podgląd',
        reset = 'Resetuj',
        save = 'Zapisz dla wszystkich',
        saved = 'Motyw UI zapisano dla wszystkich graczy.',
        noAccess = 'Nie masz uprawnień do edycji UI.',
        previewText = 'Tak wyglądają powiadomienia.',
        presets = {
            default = 'Domyślny',
            glass = 'Szkło',
            midnight = 'Północ',
            light = 'Jasny',
        },
    },
}
