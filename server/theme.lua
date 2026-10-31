-- The server-wide theme: /editui saves it to theme.json and sends it to every player.
-- Delete theme.json (or run `editui reset` in the server console) to go back to Config.Theme.

local RESOURCE = GetCurrentResourceName()
local FILE = 'theme.json'
local saved = nil

do
    local raw = LoadResourceFile(RESOURCE, FILE)
    if raw and raw ~= '' then
        local ok, t = pcall(json.decode, raw)
        if ok and type(t) == 'table' and next(t) then saved = CUI.Theme(t) end
    end
end

local function allowed(src)
    return src == 0 or IsPlayerAceAllowed(src, Config.EditPermission or 'concept_ui.edit')
end

RegisterNetEvent('concept_ui:themeRequest', function()
    if saved then TriggerClientEvent('concept_ui:theme', source, saved) end
end)

RegisterCommand('editui', function(src, args)
    if src == 0 then
        if args[1] == 'reset' then
            saved = nil
            SaveResourceFile(RESOURCE, FILE, '{}', -1)
            TriggerClientEvent('concept_ui:theme', -1, false)
            print('[concept_ui] theme reset to Config.Theme')
        else
            print('[concept_ui] /editui opens the editor in game. "editui reset" here goes back to Config.Theme.')
        end
        return
    end
    local admin = allowed(src)
    -- players without the permission can still pick a look for themselves (Config.PlayerThemes)
    if not admin and Config.PlayerThemes == false then
        TriggerClientEvent('concept_ui:notify', src, { description = CUI.Text.editor.noAccess, type = 'error' })
        return
    end
    TriggerClientEvent('concept_ui:openEditor', src, admin)
end, false)

RegisterNetEvent('concept_ui:saveTheme', function(t)
    local src = source
    if not allowed(src) then return end
    saved = CUI.Theme(t)
    SaveResourceFile(RESOURCE, FILE, json.encode(saved, { indent = true }), -1)
    TriggerClientEvent('concept_ui:theme', -1, saved)
    TriggerClientEvent('concept_ui:notify', src, { description = CUI.Text.editor.saved, type = 'success' })
    print(('[concept_ui] %s saved the UI theme'):format(GetPlayerName(src) or src))
end)
