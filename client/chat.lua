-- Chat. Takes over the events of FiveM's default chat resource, so scripts that use
-- chat:addMessage, chatMessage, chat:addSuggestion(s) or chat:addTemplate keep working.
-- It only switches on when the default `chat` resource is NOT running.

if not (Config.Chat and Config.Chat.enabled) then return end

local active = false
local open = false
local lastSend = 0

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
    send('message', { msg = {
        args = args,
        color = type(msg.color) == 'table' and msg.color or nil,
        template = type(msg.template) == 'string' and msg.template:sub(1, 2000) or nil,
        templateId = type(msg.templateId) == 'string' and msg.templateId or nil,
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

-- Events used by FiveM's default chat --------------------------------------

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

-- Mode: fade / always / hidden, saved per player -------------------------------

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
        local labels = Config.Text.chatModes or {}
        CUI.Notify(labels[wanted] or wanted, 'info', 2500)
    end, false)
end

-- Exports ---------------------------------------------------------------------

exports('AddChatMessage', addMessage)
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
    TriggerServerEvent('concept_ui:chatSend', text)
end)

-- Client commands as suggestions (server commands come from server/chat.lua).
local function refreshClientCommands()
    local list = {}
    for _, c in ipairs(GetRegisteredCommands()) do
        local n = c.name
        if not n:find('^[%+%-]') and n ~= 'cui_chat' and IsAceAllowed(('command.%s'):format(n)) then
            list[#list + 1] = { name = '/' .. n }
        end
    end
    send('suggestions', { list = list })
end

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
    if GetResourceState('chat') == 'started' then
        print('^3[concept_ui] the default "chat" resource is running, so the concept_ui chat stays off. Remove "ensure chat" to use it.^0')
        return
    end
    active = true
    send('enabled', { enabled = true })
    applyMode()
    TriggerServerEvent('concept_ui:chatInit')
    refreshClientCommands()
end)
