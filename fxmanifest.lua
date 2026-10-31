fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'concept_notify'
author 'Concept Studio'
description 'Notifications, interaction prompts and progress bars. Standalone, works with every framework.'
version '1.0.0'

ui_page 'web/index.html'

shared_scripts {
    'config.lua',
    'shared/sanitize.lua',
}

client_scripts {
    'client/main.lua',
    'client/progress.lua',
}

server_scripts {
    'server/main.lua',
}

files {
    'web/index.html',
    'web/style.css',
    'web/core.js',
    'web/app.js',
    'web/fonts/*',
}
