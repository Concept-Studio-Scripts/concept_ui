-- lua test/radial_stop_spec.lua (run from the resource root)
-- A stopped script takes its radial items along, also the ones in another script's submenu.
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

eq(#sent[#sent].items, 2, 'both items are in the submenu')
handlers.onResourceStop('addon')
eq(#sent[#sent].items, 1, 'the item of the stopped script is gone')
eq(sent[#sent].items[1].label, 'Clock in', 'the item of the owner stays')

if failed > 0 then
    print(failed .. ' failed')
    os.exit(1)
end
print('radial_stop_spec: all passed')
