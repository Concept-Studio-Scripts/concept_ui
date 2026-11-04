-- Portuguese. Pick the language with Config.Locale; Config.Text overrides single words.
CUI = CUI or {}
CUI.Locales = CUI.Locales or {}
CUI.Locales['pt'] = {
    cancelled = 'Cancelado',
    cancelHint = 'para cancelar',
    confirm = 'Confirmar',
    cancel = 'Cancelar',
    back = 'Voltar',
    close = 'Fechar',
    more = 'Mais',
    select = 'Selecionar',
    search = 'Pesquisar',
    radialKey = 'Menu radial',
    editor = {
        title = 'Editor de interface',
        theme = 'Tema',
        accent = 'Cor principal',
        panel = 'Cor do painel',
        opacity = 'Opacidade do painel',
        radius = 'Cantos',
        scale = 'Tamanho',
        preview = 'Visualizar',
        reset = 'Restaurar',
        save = 'Salvar para todos',
        saveMine = 'Salvar para mim',
        savedMine = 'Seu tema foi salvo.',
        saved = 'O tema foi salvo para todos os jogadores.',
        noAccess = 'Você não tem permissão para editar a interface.',
        previewText = 'É assim que as notificações aparecem.',
        presets = {
            default = 'Padrão',
            midnight = 'Meia-noite',
            light = 'Claro',
        },
    },
}
