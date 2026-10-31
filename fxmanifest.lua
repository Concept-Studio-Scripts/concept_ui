fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'concept_ui'
author 'Concept Studio'
description 'Notifications, prompts, progress bars, dialogs, input forms, context, list and radial menus, skill checks and chat. Standalone, works with every framework.'
version '1.0.0'

ui_page 'web/index.html'

-- scripts with dependency 'chat' start with concept_ui in place of FiveM's chat (see extras/chat for exports.chat)
provide 'chat'

shared_scripts {
    'config.lua',
    'locales/*.lua',
    'shared/sanitize.lua',
}

client_scripts {
    'client/nui.lua',
    'client/gamepad.lua',
    'client/layout.lua',
    'client/theme.lua',
    'client/notify.lua',
    'client/progress.lua',
    'client/dialog.lua',
    'client/input.lua',
    'client/context.lua',
    'client/menu.lua',
    'client/radial.lua',
    'client/skillcheck.lua',
    'client/chat.lua',
    'client/demo.lua',
}

server_scripts {
    'server/main.lua',
    'server/chat.lua',
    'shared/oxlib_patch.lua',
    'server/oxlib.lua',
    'server/theme.lua',
    'server/demo.lua',
}

files {
    'web/index.html',
    'web/css/*.css',
    'web/js/*.js',
    'web/fonts/*',
}
