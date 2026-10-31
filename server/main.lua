-- Server API: exports.concept_notify:Notify(source, data)
-- source -1 sends to everyone. data takes the same shapes as the client export.

local function Notify(target, a, b, c, d)
    target = tonumber(target)
    if not target then return false end
    if target ~= -1 and not GetPlayerName(target) then return false end
    TriggerClientEvent('concept_notify:notify', target, a, b, c, d)
    return true
end
exports('Notify', Notify)
