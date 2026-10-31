-- /cuidemo plays every part once for the player who typed it. Who may run it: Config.Demo.
-- Config.Debug lets everyone run it, handy on a test server.

local demo = Config.Demo or {}

if demo.command ~= false then
    RegisterCommand(demo.command or 'cuidemo', function(src)
        if src == 0 then return print('[concept_ui] the demo runs in game.') end
        local perm = demo.permission
        if perm == nil then perm = 'concept_ui.edit' end
        if not Config.Debug and perm and not IsPlayerAceAllowed(src, perm) then
            TriggerClientEvent('concept_ui:notify', src, { description = CUI.Text.editor.noAccess, type = 'error' })
            return
        end
        TriggerClientEvent('concept_ui:demo', src)
    end, false)
end