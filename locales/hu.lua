-- Hungarian. Pick the language with Config.Locale; Config.Text overrides single words.
CUI = CUI or {}
CUI.Locales = CUI.Locales or {}
CUI.Locales['hu'] = {
    cancelled = 'Megszakítva',
    cancelHint = 'a megszakításhoz',
    confirm = 'Megerősítés',
    cancel = 'Mégse',
    back = 'Vissza',
    close = 'Bezárás',
    more = 'Továbbiak',
    select = 'Kiválasztás',
    search = 'Keresés',
    radialKey = 'Körmenü',
    editor = {
        title = 'UI-szerkesztő',
        theme = 'Téma',
        accent = 'Fő szín',
        panel = 'Panel színe',
        opacity = 'Panel átlátszatlansága',
        radius = 'Sarkok',
        scale = 'Méret',
        preview = 'Előnézet',
        reset = 'Visszaállítás',
        save = 'Mentés mindenkinek',
        saveMine = 'Mentés magamnak',
        savedMine = 'A saját UI-kinézeted elmentve.',
        saved = 'A UI-téma minden játékosnak elmentve.',
        noAccess = 'Nincs jogod a UI szerkesztéséhez.',
        previewText = 'Így néznek ki az értesítések.',
        presets = {
            default = 'Alap',
            midnight = 'Éjfél',
            light = 'Világos',
        },
    },
}
