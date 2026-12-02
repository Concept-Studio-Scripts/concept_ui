fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'concept_ui'
author 'Concept Studio'
description 'Notifications, prompts, progress bars, dialogs, input forms, context, list and radial menus and skill checks, ox_lib compatible. Needs concept_bridge. Free and open source.'
version '1.0.0' -- x-release-please-version
repository 'https://github.com/Concept-Studio-Scripts/concept_ui'

dependency 'concept_bridge' -- 1.0.0 or newer

ui_page 'web/index.html'

shared_scripts {
    'config.lua',
    'locales/*.lua',
    'shared/sanitize.lua',
    'shared/log.lua',
    'shared/selftest.lua',
}

client_scripts {
    'client/nui.lua',
    'client/gamepad.lua',
    'client/layout.lua',
    'client/theme.lua',
    'client/notify.lua',
    'client/framework.lua',
    'client/progress.lua',
    'client/dialog.lua',
    'client/input.lua',
    'client/context.lua',
    'client/menu.lua',
    'client/radial.lua',
    'client/skillcheck.lua',
    'client/demo.lua',
    'client/selftest.lua',
}

server_scripts {
    'server/main.lua',
    'shared/oxlib_patch.lua',
    'server/oxlib.lua',
    'shared/framework_patch.lua',
    'server/framework.lua',
    'server/theme.lua',
    'server/demo.lua',
    'server/startup.lua',
    'server/selftest.lua',
}

files {
    'web/index.html',
    'web/css/*.css',
    'web/js/*.js',
    'web/fonts/*',
}

-- Open source (GPL-3.0): keep every Lua file readable when uploaded to the Cfx portal.
escrow_ignore {
    '*.lua',
    'client/*.lua',
    'server/*.lua',
    'shared/*.lua',
    'locales/*.lua',
    'types/*.lua',
    'extras/esx_notify/*.lua',
}
