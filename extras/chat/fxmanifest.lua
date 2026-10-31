fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'chat'
author 'Concept Studio'
description 'concept_ui under the name of FiveM\'s chat: exports.chat:* calls go to concept_ui. Not FiveM\'s chat itself.'
version '1.0.0'

-- concept_ui reads this to tell this folder apart from FiveM's own chat
concept_ui_shim 'yes'

dependency 'concept_ui'

client_script 'client.lua'
server_script 'server.lua'
