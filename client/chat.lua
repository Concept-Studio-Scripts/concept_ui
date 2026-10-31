-- Chat. Works like FiveM's default chat resource, so scripts written for it keep working: the events
-- chat:addMessage, chatMessage, chat:addSuggestion(s), chat:removeSuggestion, chat:addTemplate,
-- chat:clear, chat:addMode and chat:removeMode, and the exports addMessage, addSuggestion,
-- removeSuggestion and addTemplate (also as exports.chat:* through extras/chat).
-- It stays off while FiveM's own `chat` resource runs.

if not (Config.Chat and Config.Chat.enabled) then return end

local active = false
local open = false
local lastSend = 0

-- FiveM's own chat: a started `chat` that is not our extras/chat and has the default chat's exports
-- (concept_ui answers to the name `chat` too, through provide).
local function defaultChatRunning()
    return GetResourceState('chat') == 'started'
        and GetResourceMetadata('chat', 'concept_ui_shim', 0) ~= 'yes'
        and pcall(function() return exports.chat.addMessage end)
end

local function send(op, data)
    if not active then return end
    data = data or {}
    data.action, data.op = 'chat', op
    CUI.Send(data)
end

local function addMessage(msg)
    if type(msg) == 'string' then msg = { args = { msg } } end
    if type(msg) ~= 'table' then return end
    local args = {}
    if type(msg.args) == 'table' then
        for i = 1, math.min(#msg.args, 10) do args[i] = tostring(msg.args[i]):sub(1, 512) end
    end
    local params
    if type(msg.params) == 'table' then
        params = {}
        local n = 0
        for k, v in pairs(msg.params) do
            n = n + 1
            if n > 20 then break end
            if type(k) == 'string' or type(k) == 'number' then params[tostring(k)] = tostring(v):sub(1, 512) end
        end
    end
    send('message', { msg = {
        args = args,
        color = type(msg.color) == 'table' and msg.color or nil,
        template = type(msg.template) == 'string' and msg.template:sub(1, 2000) or nil,
        templateId = type(msg.templateId) == 'string' and msg.templateId or nil,
        params = params,
        mode = type(msg.mode) == 'string' and msg.mode:sub(1, 32) or nil,
        multiline = msg.multiline ~= false,
    } })
end

local function setOpen(v)
    if v == open then return end
    open = v
    if v then
        CUI.Focus('chat', false)
        send('open')
    else
        CUI.Unfocus('chat')
        send('close')
    end
end

-- events used by FiveM's default chat

RegisterNetEvent('chat:addMessage', addMessage)

RegisterNetEvent('chatMessage', function(author, color, text)
    local args = { tostring(text or '') }
    if author and author ~= '' then table.insert(args, 1, tostring(author)) end
    addMessage({ args = args, color = color })
end)

RegisterNetEvent('chat:addSuggestion', function(name, help, params)
    send('suggestions', { list = { { name = name, help = help, params = params } } })
end)

RegisterNetEvent('chat:addSuggestions', function(list)
    if type(list) == 'table' then send('suggestions', { list = list }) end
end)

RegisterNetEvent('chat:removeSuggestion', function(name)
    send('removeSuggestion', { name = name })
end)

RegisterNetEvent('chat:addTemplate', function(id, html)
    send('template', { id = id, html = html })
end)

RegisterNetEvent('chat:clear', function()
    send('clear')
end)

-- chat modes from the server's registerMode (players switch with Tab)
RegisterNetEvent('chat:addMode', function(m)
    if type(m) ~= 'table' or type(m.name) ~= 'string' then return end
    send('addMode', { mode = { name = m.name, displayName = tostring(m.displayName or m.name), color = m.color } })
end)

RegisterNetEvent('chat:removeMode', function(name)
    send('removeMode', { name = name })
end)

-- the default chat's old print event
AddEventHandler('__cfx_internal:serverPrint', function(text)
    if type(text) == 'string' and text ~= '' then addMessage({ args = { text }, templateId = 'print' }) end
end)

-- mode: fade / always / hidden, saved per player

local MODE_KVP = 'concept_ui:chatMode'
local mode = nil

local function applyMode()
    send('mode', { mode = mode })
end

---@param m 'fade'|'always'|'hidden'
---@param save boolean|nil remember it for this player
local function setMode(m, save)
    if not CUI.CHAT_MODES[m] then return false end
    mode = m
    if save then SetResourceKvp(MODE_KVP, m) end
    applyMode()
    return true
end

do
    local saved = GetResourceKvpString(MODE_KVP)
    mode = CUI.CHAT_MODES[saved] and saved or (CUI.CHAT_MODES[Config.Chat.mode] and Config.Chat.mode or 'fade')
end

if Config.Chat.modeCommand then
    local order = { 'fade', 'always', 'hidden' }
    RegisterCommand(Config.Chat.modeCommand, function(_, args)
        local wanted = args[1] and args[1]:lower()
        if not CUI.CHAT_MODES[wanted] then
            -- no argument: go to the next mode
            for i, m in ipairs(order) do
                if m == mode then wanted = order[i % #order + 1] break end
            end
        end
        setMode(wanted, true)
        local labels = CUI.Text.chatModes or {}
        CUI.Notify(labels[wanted] or wanted, 'info', 2500)
    end, false)
end

-- exports

exports('AddChatMessage', addMessage)
-- the default chat's export names
exports('addMessage', addMessage)
exports('addSuggestion', function(name, help, params)
    send('suggestions', { list = { { name = name, help = help, params = params } } })
end)
exports('removeSuggestion', function(name) send('removeSuggestion', { name = name }) end)
exports('addTemplate', function(id, html) send('template', { id = id, html = html }) end)
exports('ClearChat', function() send('clear') end)
exports('IsChatOpen', function() return open end)
exports('CloseChat', function() setOpen(false) end)
--- Change the chat mode for this player: 'fade', 'always' or 'hidden'. save = remember it.
exports('SetChatMode', function(m, save) return setMode(m, save) end)
exports('GetChatMode', function() return mode end)

-- Open with T (players can rebind it under Settings > Key Bindings > FiveM) --

RegisterCommand('cui_chat', function()
    if not active or open then return end
    -- never open over the pause menu, a hidden UI, or another script's NUI that has focus
    if IsPauseMenuActive() or CUI.IsHidden() or CUI.HasFocus() or IsNuiFocused() then return end
    setOpen(true)
end, false)
RegisterKeyMapping('cui_chat', 'Open chat', 'keyboard', Config.Chat.key or 't')

-- Close the chat when the UI gets hidden (pause menu, cutscene, SetHidden).
AddEventHandler('concept_ui:hiddenChanged', function(isHidden)
    if isHidden then setOpen(false) end
end)

RegisterNUICallback('chatSubmit', function(data, cb)
    cb({})
    setOpen(false)
    local text = type(data.text) == 'string' and data.text:gsub('[%c]', ' '):gsub('^%s+', ''):gsub('%s+$', '') or ''
    if text == '' then return end
    text = text:sub(1, 256)
    if text:sub(1, 1) == '/' then
        ExecuteCommand(text:sub(2))
        return
    end
    local now = GetGameTimer()
    if now - lastSend < (Config.Chat.cooldownMs or 600) then return end
    lastSend = now
    -- same arguments as the default chat; the server builds the name itself and ignores these two
    local mode = type(data.mode) == 'string' and data.mode or '_global'
    TriggerServerEvent('_chat:messageEntered', GetPlayerName(PlayerId()), { 0, 0x99, 255 }, text, mode)
end)

-- Client commands as suggestions (server commands come from server/chat.lua).
local commandOwner = {} -- command name -> resource
local function refreshClientCommands()
    local list = {}
    for _, c in ipairs(GetRegisteredCommands()) do
        local n = c.name
        commandOwner[n] = c.resource
        if not n:find('^[%+%-_]') and n ~= 'cui_chat' and IsAceAllowed(('command.%s'):format(n)) then
            list[#list + 1] = { name = '/' .. n }
        end
    end
    send('suggestions', { list = list })
end

-- the commands of a stopped resource leave the suggestions
AddEventHandler('onClientResourceStop', function(res)
    if not active then return end
    for name, owner in pairs(commandOwner) do
        if owner == res then
            commandOwner[name] = nil
            send('removeSuggestion', { name = '/' .. name })
        end
    end
end)

local refreshQueued = false
AddEventHandler('onClientResourceStart', function()
    if not active or refreshQueued then return end
    refreshQueued = true
    SetTimeout(1000, function()
        refreshQueued = false
        refreshClientCommands()
    end)
end)

CreateThread(function()
    Wait(1000)
    if defaultChatRunning() then
        print('^3[concept_ui] FiveM\'s "chat" resource is running, so the concept_ui chat stays off. Remove "ensure chat" to use it.^0')
        return
    end
    active = true
    send('enabled', { enabled = true })
    applyMode()
    -- like the default chat: the server answers with the modes and commands this player may use
    TriggerServerEvent('chat:init')
    refreshClientCommands()
end)
