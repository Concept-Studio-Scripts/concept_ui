-- Input dialog. Same call as ox_lib: InputDialog(heading, rows, options).

local current = nil -- { p, id }
local nextId = 0

local function finish(values)
    local c = current
    if not c then return end
    current = nil
    CUI.Unfocus('input')
    c.p:resolve(values)
end

--- InputDialog('Give cash', { { type = 'number', label = 'Amount', min = 1, required = true } }, { allowCancel = true })
--- Row types: input, number, checkbox, select, slider, multi-select, date, date-range, time, textarea, color.
--- Blocks. Returns the values in row order, or nil when cancelled (or when another dialog is open).
---@return table|nil
local function InputDialog(heading, rows, options)
    if current then return nil end
    local list = CUI.InputRows(rows)
    if #list == 0 then return nil end
    local o = CUI.InputOptions(options)
    nextId = nextId + 1
    local p = promise.new()
    current = { p = p, id = nextId }
    CUI.Focus('input', true)
    CUI.Send({
        action = 'input',
        show = true,
        id = nextId,
        heading = heading and tostring(heading):sub(1, 120) or nil,
        rows = list,
        allowCancel = o.allowCancel,
        size = o.size,
    })
    return Citizen.Await(p)
end
exports('InputDialog', InputDialog)

--- Close the open dialog from code. It returns nil.
exports('CloseInputDialog', function()
    if not current then return end
    CUI.Send({ action = 'input', show = false })
    finish(nil)
end)

exports('IsInputDialogOpen', function() return current ~= nil end)

RegisterNUICallback('inputResult', function(data, cb)
    cb({})
    if not current or data.id ~= current.id then return end
    finish(type(data.values) == 'table' and data.values or nil)
end)
