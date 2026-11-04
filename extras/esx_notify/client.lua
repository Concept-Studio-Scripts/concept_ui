-- Same export and event as the stock esx_notify, so es_extended needs no edits.
-- ESX.ShowNotification -> exports.esx_notify:Notify(type, length, message, title, position)

local function Notify(notifyType, length, message, title, position)
    return exports.concept_ui:NotifyESX(message, notifyType, length, title, position)
end

exports('Notify', Notify)
RegisterNetEvent('ESX:Notify', Notify)
