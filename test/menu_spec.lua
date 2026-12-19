-- lua test/menu_spec.lua (run from the resource root)
-- The list menu blocks some controls every frame: one loop, however many menus open after each other.
local threads, nui, api, calls = {}, {}, {}, 0
function CreateThread(fn)
    local co = coroutine.create(fn)
    threads[#threads + 1] = co
    assert(coroutine.resume(co))
end
function Wait() coroutine.yield() end
--- Run one frame. Returns how many loops were at work in it.
local function frame()
    calls = 0
    for _, co in ipairs({ table.unpack(threads) }) do
        if coroutine.status(co) ~= 'dead' then assert(coroutine.resume(co)) end
    end
    return calls
end
function DisablePlayerFiring() calls = calls + 1 end
function DisableControlAction() end
function PlayerId() return 0 end
function GetInvokingResource() return 'shop' end
function GetCurrentResourceName() return 'concept_ui' end
function AddEventHandler() end
function RegisterNUICallback(name, fn) nui[name] = fn end
function exports(name, fn) api[name] = fn end
CUI = { Log = { warn = function() end } }
function CUI.Cut(v) return tostring(v) end
function CUI.Place(_, v) return v end
function CUI.GetLayout() return {} end
function CUI.Send() end
function CUI.Focus() end
function CUI.Unfocus() end
function CUI.SafeCall(fn, ...)
    local args = table.pack(...)
    CreateThread(function() fn(table.unpack(args, 1, args.n)) end)
end
dofile('client/menu.lua')

local failed = 0
local function eq(got, want, what)
    if got ~= want then
        failed = failed + 1
        print(('FAIL %s: got %s, want %s'):format(what, tostring(got), tostring(want)))
    end
end

for i = 1, 4 do
    api.RegisterMenu({ id = 'm' .. i, options = { { label = 'Next' } } }, function() api.ShowMenu('m' .. i + 1) end)
end
api.RegisterMenu({ id = 'm5', options = { { label = 'End' } } })
api.ShowMenu('m1')
eq(frame(), 1, 'one loop for an open menu')
for i = 1, 4 do nui.menuSelect({ id = 'm' .. i, index = 1 }, function() end) end
eq(api.GetOpenMenu(), 'm5', 'the last menu is open')
eq(frame(), 1, 'still one loop after four menus in a row')
api.HideMenu()
frame()
eq(frame(), 0, 'no loop once the menu is closed')
api.ShowMenu('m1')
eq(frame(), 1, 'a menu opened later blocks the controls again')

if failed > 0 then
    print(failed .. ' failed')
    os.exit(1)
end
print('menu_spec: all passed')
