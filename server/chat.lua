-- Chat, server side: relays messages and sends command suggestions.
-- Works like FiveM's default chat: other scripts can listen to the server event
-- 'chatMessage' (source, name, text) and CancelEvent() to stop the broadcast.

if not (Config.Chat and Config.Chat.enabled) then return end

local function defaultChatRunning()
    return GetResourceState('chat') == 'started'
end

local lastMessage = {}

RegisterNetEvent('concept_ui:chatSend', function(text)
    local src = source
    if defaultChatRunning() or type(text) ~= 'string' then return end
    text = text:gsub('[%c]', ' '):gsub('^%s+', ''):gsub('%s+$', ''):sub(1, 256)
    if text == '' or text:sub(1, 1) == '/' then return end

    local now = GetGameTimer()
    if lastMessage[src] and now - lastMessage[src] < (Config.Chat.cooldownMs or 600) then return end
    lastMessage[src] = now

    local name = GetPlayerName(src) or ('#' .. src)
    print(('[chat] %s: %s'):format(name, text))
    TriggerEvent('chatMessage', src, name, text)
    if WasEventCanceled() then return end
    TriggerClientEvent('chatMessage', -1, name, Config.Chat.authorColor, text)
end)

AddEventHandler('playerDropped', function()
    lastMessage[source] = nil
end)

-- A command nobody registered: give old scripts that read '/cmd' from chatMessage a
-- chance, otherwise tell only the player who typed it.
AddEventHandler('__cfx_internal:commandFallback', function(command)
    if defaultChatRunning() then return end
    local src = source
    local name = GetPlayerName(src) or ('#' .. src)
    TriggerEvent('chatMessage', src, name, '/' .. command)
    if not WasEventCanceled() then
        TriggerClientEvent('chat:addMessage', src, {
            args = { ('%s: /%s'):format(Config.Text.unknownCommand or 'Unknown command', tostring(command):sub(1, 64)) },
            color = { 255, 90, 106 },
        })
    end
    CancelEvent()
end)

-- Command suggestions ----------------------------------------------------------

local function commandsFor(src)
    local list = {}
    for _, c in ipairs(GetRegisteredCommands()) do
        local n = c.name
        if not n:find('^[%+%-]') and IsPlayerAceAllowed(src, ('command.%s'):format(n)) then
            list[#list + 1] = { name = '/' .. n }
        end
    end
    return list
end

RegisterNetEvent('concept_ui:chatInit', function()
    local src = source
    TriggerClientEvent('chat:addSuggestions', src, commandsFor(src))
end)

local refreshQueued = false
AddEventHandler('onServerResourceStart', function()
    if refreshQueued then return end
    refreshQueued = true
    SetTimeout(1500, function()
        refreshQueued = false
        if defaultChatRunning() then return end
        for _, id in ipairs(GetPlayers()) do
            local src = tonumber(id)
            TriggerClientEvent('chat:addSuggestions', src, commandsFor(src))
        end
    end)
end)
