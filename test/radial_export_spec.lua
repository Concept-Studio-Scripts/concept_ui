-- lua test/radial_export_spec.lua (run from the resource root)
-- onSelect can be the name of an export: it is called in the script that added the item.
CUI = { Text = {}, Log = { warn = function() end, error = function() end } }
Config = { Radial = {} }
local sent, called, handlers, nui, commands, api = {}, {}, {}, {}, {}, {}
local runThreads = false
function CUI.Cut(v) return tostring(v) end
function CUI.Send(msg) sent[#sent + 1] = msg end
function CUI.Focus() end
function CUI.Unfocus() end
function CUI.IsHidden() return false end
function CUI.SafeCall(fn, ...) fn(...) end
exports = setmetatable({}, {
    __call = function(_, name, fn) api[name] = fn end,
    __index = function(_, res)
        return setmetatable({}, { __index = function(_, name) return function() called[#called + 1] = res .. ':' .. name end end })
    end,
})
function GetInvokingResource() return nil end
function GetCurrentResourceName() return 'concept_ui' end
function AddEventHandler(name, fn) handlers[name] = fn end
function RegisterNUICallback(name, fn) nui[name] = fn end
function RegisterCommand(name, fn) commands[name] = fn end
function RegisterKeyMapping() end
function IsPauseMenuActive() return false end
function IsNuiFocused() return false end
function SetCursorLocation() end
function CreateThread(fn) if runThreads then fn() end end
dofile('client/radial.lua')

local failed = 0
local function eq(got, want, what)
    if got ~= want then
        failed = failed + 1
        print(('FAIL %s: got %s, want %s'):format(what, tostring(got), tostring(want)))
    end
end

-- police owns the submenu, addon puts an item into it
api.RegisterRadial({ id = 'duty', items = { { id = 'own', label = 'Clock in', onSelect = 'clockIn', keepOpen = true } } }, 'police')
api.AddRadialItem({ id = 'open', label = 'Duty', menu = 'duty' }, nil, 'police')
api.AddRadialItem({ id = 'extra', label = 'Extra', onSelect = 'extra', keepOpen = true }, 'duty', 'addon')
commands['+cui_radial']() -- (its key loop is a thread and does not run here)
nui.radialClick({ index = 1 }, function() end)
runThreads = true

nui.radialClick({ index = 1 }, function() end)
nui.radialClick({ index = 2 }, function() end)
eq(called[1], 'police:clockIn', 'an item of the submenu calls its owner')
eq(called[2], 'addon:extra', 'an added item calls the script that added it')

if failed > 0 then
    print(failed .. ' failed')
    os.exit(1)
end
print('radial_export_spec: all passed')
