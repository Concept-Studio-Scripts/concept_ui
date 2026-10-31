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
    select = 'Escolher',
    search = 'Pesquisar',
    chatPlaceholder = 'Escreva algo ou / para comandos',
    chatSay = 'DIZER',
    chatCommand = 'CMD',
    unknownCommand = 'Comando desconhecido',
    chatModes = {
        fade = 'Chat: as mensagens somem',
        always = 'Chat: sempre visível',
        hidden = 'Chat: só enquanto digita',
    },
    editor = {
        title = 'Editor de interface',
        theme = 'Tema',
        accent = 'Cor principal',
        panel = 'Cor do painel',
        opacity = 'Opacidade do painel',
        radius = 'Cantos',
        scale = 'Tamanho',
        preview = 'Prévia',
        reset = 'Restaurar',
        save = 'Salvar para todos',
        saved = 'O tema foi salvo para todos os jogadores.',
        noAccess = 'Você não tem permissão para editar a interface.',
        previewText = 'É assim que as notificações aparecem.',
        presets = {
            default = 'Padrão',
            glass = 'Vidro',
            midnight = 'Meia-noite',
            light = 'Claro',
        },
    },
}
