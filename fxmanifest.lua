fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'concept_ui'
author 'Concept Studio'
description 'Notifications, prompts, progress bars, dialogs, input forms, context menus, skill checks and chat. Standalone, works with every framework.'
version '1.0.0'

ui_page 'web/index.html'

shared_scripts {
    'config.lua',
    'shared/sanitize.lua',
}

client_scripts {
    'client/nui.lua',
    'client/layout.lua',
    'client/notify.lua',
    'client/progress.lua',
    'client/dialog.lua',
    'client/input.lua',
    'client/context.lua',
    'client/skillcheck.lua',
    'client/chat.lua',
    'client/demo.lua',
}

server_scripts {
    'server/main.lua',
    'server/chat.lua',
    'server/oxlib.lua',
}

files {
    'web/index.html',
    'web/css/*.css',
    'web/js/*.js',
    'web/fonts/*',
}
