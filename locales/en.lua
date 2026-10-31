-- English. Pick the language with Config.Locale; Config.Text overrides single words.
CUI = CUI or {}
CUI.Locales = CUI.Locales or {}
CUI.Locales['en'] = {
    cancelled = 'Cancelled',
    cancelHint = 'to cancel',
    confirm = 'Confirm',
    cancel = 'Cancel',
    back = 'Back',
    close = 'Close',
    more = 'More',
    select = 'Select',
    search = 'Search',
    radialKey = 'Radial menu',
    editor = {
        title = 'UI editor',
        theme = 'Theme',
        accent = 'Main colour',
        panel = 'Panel colour',
        opacity = 'Panel opacity',
        radius = 'Corners',
        scale = 'Size',
        preview = 'Preview',
        reset = 'Reset',
        save = 'Save for everyone',
        saveMine = 'Save for me',
        savedMine = 'Your UI look was saved.',
        saved = 'The UI theme was saved for every player.',
        noAccess = 'You are not allowed to edit the UI.',
        previewText = 'This is how notifications look.',
        presets = {
            default = 'Default',
            midnight = 'Midnight',
            light = 'Light',
        },
    },
}
