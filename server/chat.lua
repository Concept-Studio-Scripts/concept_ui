-- Chat, server side: relays messages and sends command suggestions.
-- Works like FiveM's default chat: other scripts can listen to the server event
-- 'chatMessage' (source, name, text) and CancelEvent() to stop the broadcast.

if not (Config.Chat and Config.Chat.enabled) then return end

local function defaultChatRunning()
    return GetResourceState('chat') == 'started'
end

local lastMessage = {}

-- The character's name from the framework, or nil. concept_bridge first (it knows every framework),
-- then the frameworks themselves.
local function characterName(src)
    local first, last
    local function try(fn)
        if first then return end
        local ok, a, b = pcall(fn)
        if ok and type(a) == 'string' and a ~= '' then first, last = a, type(b) == 'string' and b or nil end
    end
    if GetResourceState('concept_bridge') == 'started' then
        try(function() return exports.concept_bridge:Framework().GetPlayerName(src) end)
    end
    if GetResourceState('qbx_core') == 'started' then
        try(function()
            local c = exports.qbx_core:GetPlayer(src).PlayerData.charinfo
            return c.firstname, c.lastname
        end)
    elseif GetResourceState('qb-core') == 'started' then
        try(function()
            local c = exports['qb-core']:GetCoreObject().Functions.GetPlayer(src).PlayerData.charinfo
            return c.firstname, c.lastname
        end)
    end
    if GetResourceState('es_extended') == 'started' then
        try(function() return exports.es_extended:getSharedObject().GetPlayerFromId(src).getName() end)
    end
    if GetResourceState('ox_core') == 'started' then
        try(function()
            local p = exports.ox_core:GetPlayer(src)
            if type(p.get) == 'function' then return p.get('firstName'), p.get('lastName') end
            return p.firstName, p.lastName
        end)
    end
    if not first then return nil end
    return last and last ~= '' and (first .. ' ' .. last) or first
end

--- The name the chat shows for a player (Config.Chat.names: character, player or both).
local function chatName(src)
    local player = GetPlayerName(src) or ('#' .. src)
    local mode = Config.Chat.names or 'character'
    if mode == 'player' then return player end
    local rp = characterName(src)
    if not rp then return player end
    if mode == 'both' then return ('%s (%s)'):format(rp, player) end
    return rp
end

RegisterNetEvent('concept_ui:chatSend', function(text)
    local src = source
    if defaultChatRunning() or type(text) ~= 'string' then return end
    text = text:gsub('[%c]', ' '):gsub('^%s+', ''):gsub('%s+$', ''):sub(1, 256)
    if text == '' or text:sub(1, 1) == '/' then return end

    local now = GetGameTimer()
    if lastMessage[src] and now - lastMessage[src] < (Config.Chat.cooldownMs or 600) then return end
    lastMessage[src] = now

    local name = chatName(src)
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
    local name = chatName(src)
    TriggerEvent('chatMessage', src, name, '/' .. command)
    if not WasEventCanceled() then
        TriggerClientEvent('chat:addMessage', src, {
            args = { ('%s: /%s'):format(CUI.Text.unknownCommand or 'Unknown command', tostring(command):sub(1, 64)) },
            color = { 255, 90, 106 },
        })
    end
    CancelEvent()
end)

-- command suggestions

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
