-- lua test/notify_spec.lua (run from the resource root)
-- The interaction prompt: many scripts call ShowTextUI every frame, so the page only hears about changes.
CUI = dofile('shared/sanitize.lua')
Config = {}
local sent = {}
function CUI.Send(msg) sent[#sent + 1] = msg end
function CUI.GetLayout() return {} end
function exports() end
function RegisterNetEvent() end
dofile('client/notify.lua')

local failed = 0
local function eq(got, want, what)
    if got ~= want then
        failed = failed + 1
        print(('FAIL %s: got %s, want %s'):format(what, tostring(got), tostring(want)))
    end
end

CUI.ShowTextUI('[E] Open', { color = '#e11d48', icon = 'lock' })
CUI.ShowTextUI('[E] Open', { color = '#e11d48', icon = 'lock' })
eq(#sent, 1, 'the same prompt is sent once')
CUI.ShowTextUI('[E] Open', { color = '#16a34a', icon = 'lock' })
eq(#sent, 2, 'a new colour is sent')
eq(sent[#sent].color, '#16a34a', 'with the new colour')
CUI.ShowTextUI('[E] Open', { color = '#16a34a', icon = 'lock', iconColor = '#ffffff' })
eq(#sent, 3, 'a new icon colour is sent')
CUI.ShowTextUI('[E] Open', { icon = 'lock' })
eq(#sent, 4, 'a colour taken away is sent')
eq(sent[#sent].color, nil, 'without a colour')

if failed > 0 then
    print(failed .. ' failed')
    os.exit(1)
end
print('notify_spec: all passed')
