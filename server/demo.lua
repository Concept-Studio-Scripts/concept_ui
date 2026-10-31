-- /cuidemo plays every part once for the player who typed it. Allowed with Config.Debug,
-- or for players with the edit permission (Config.EditPermission).

RegisterCommand('cuidemo', function(src)
    if src == 0 then return print('[concept_ui] /cuidemo runs in game.') end
    if not Config.Debug and not IsPlayerAceAllowed(src, Config.EditPermission or 'concept_ui.edit') then
        TriggerClientEvent('concept_ui:notify', src, { description = CUI.Text.editor.noAccess, type = 'error' })
        return
    end
    TriggerClientEvent('concept_ui:demo', src)
end, false)
