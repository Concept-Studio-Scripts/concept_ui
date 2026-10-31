-- Alert dialog. Same options as ox_lib's alertDialog.

local current = nil -- promise of the open alert

--- Alert({ header, content, centered, cancel, size, labels = { confirm, cancel } }, timeout)
--- Blocks. Returns 'confirm' or 'cancel', or nil when the timeout (ms) runs out first.
local function Alert(data, timeout)
    data = type(data) == 'table' and data or {}
    if current then current:resolve('cancel') end
    local p = promise.new()
    current = p
    CUI.Focus('alert', true)
    CUI.Send({
        action = 'alert',
        show = true,
        header = data.header and tostring(data.header):sub(1, 120) or nil,
        content = data.content and tostring(data.content):sub(1, 2000) or nil,
        centered = data.centered ~= false,
        cancel = data.cancel ~= false,
        size = data.size,
        labels = type(data.labels) == 'table' and {
            confirm = data.labels.confirm and tostring(data.labels.confirm):sub(1, 40) or nil,
            cancel = data.labels.cancel and tostring(data.labels.cancel):sub(1, 40) or nil,
        } or nil,
    })
    timeout = tonumber(timeout)
    if timeout and timeout > 0 then
        SetTimeout(timeout, function()
            if current ~= p then return end
            current = nil
            CUI.Unfocus('alert')
            CUI.Send({ action = 'alert', show = false })
            p:resolve(false)
        end)
    end
    local result = Citizen.Await(p)
    if result == false then return nil end
    if current == p then
        current = nil
        CUI.Unfocus('alert')
    end
    return result
end
exports('Alert', Alert)

--- Close the open alert from code. It returns 'cancel'.
exports('CloseAlert', function()
    if not current then return end
    local p = current
    current = nil
    CUI.Send({ action = 'alert', show = false })
    CUI.Unfocus('alert')
    p:resolve('cancel')
end)

RegisterNUICallback('alertResult', function(data, cb)
    cb({})
    local p = current
    if not p then return end
    current = nil
    CUI.Unfocus('alert')
    p:resolve(data and data.result == 'confirm' and 'confirm' or 'cancel')
end)
