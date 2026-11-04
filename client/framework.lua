-- What qb-core and es_extended hand over once `cui_framework install` has patched them
-- (see shared/framework_patch.lua). Turns their arguments into a normal Notify table.

local QB_TYPES = { primary = 'info', inform = 'info', police = 'info', ambulance = 'info' }

local function kind(t)
    if type(t) ~= 'string' then return 'info' end
    return QB_TYPES[t] or t
end

local function ms(n)
    n = tonumber(n)
    return n and n > 0 and n or nil
end

--- QBCore.Functions.Notify(text, texttype, length, icon). text can be { text, caption }.
exports('NotifyQB', function(text, texttype, length, icon)
    local data = { type = kind(texttype), duration = ms(length) }
    if type(text) == 'table' then
        data.title = text.caption
        data.description = text.text
    else
        data.description = text
    end
    if type(icon) == 'string' then data.icon = icon end
    return CUI.Notify(data)
end)

--- ESX.ShowNotification(message, notifyType, length, title, position)
exports('NotifyESX', function(message, notifyType, length, title, position)
    if type(message) == 'string' then message = message:gsub('~br~', '\n') end
    return CUI.Notify({
        type = kind(notifyType),
        duration = ms(length),
        description = message,
        title = type(title) == 'string' and title or nil,
    })
end)
