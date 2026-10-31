-- Spanish. Pick the language with Config.Locale; Config.Text overrides single words.
CUI = CUI or {}
CUI.Locales = CUI.Locales or {}
CUI.Locales['es'] = {
    cancelled = 'Cancelado',
    cancelHint = 'para cancelar',
    confirm = 'Confirmar',
    cancel = 'Cancelar',
    back = 'Atrás',
    close = 'Cerrar',
    more = 'Más',
    select = 'Elegir',
    search = 'Buscar',
    chatPlaceholder = 'Escribe algo o / para comandos',
    chatSay = 'DECIR',
    chatCommand = 'CMD',
    unknownCommand = 'Comando desconocido',
    chatModes = {
        fade = 'Chat: los mensajes se desvanecen',
        always = 'Chat: siempre visible',
        hidden = 'Chat: solo al escribir',
    },
    editor = {
        title = 'Editor de interfaz',
        theme = 'Tema',
        accent = 'Color principal',
        panel = 'Color del panel',
        opacity = 'Opacidad del panel',
        radius = 'Esquinas',
        scale = 'Tamaño',
        preview = 'Vista previa',
        reset = 'Restablecer',
        save = 'Guardar para todos',
        saved = 'El tema se guardó para todos los jugadores.',
        noAccess = 'No tienes permiso para editar la interfaz.',
        previewText = 'Así se ven las notificaciones.',
        presets = {
            default = 'Predeterminado',
            glass = 'Cristal',
            midnight = 'Medianoche',
            light = 'Claro',
        },
    },
}
