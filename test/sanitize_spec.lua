-- lua test/sanitize_spec.lua (run from the resource root)
local CUI = dofile('shared/sanitize.lua')

local failed = 0
local function eq(got, want, what)
    if got ~= want then
        failed = failed + 1
        print(('FAIL %s: got %s, want %s'):format(what, tostring(got), tostring(want)))
    end
end

-- ox_lib shape
local n = CUI.Build({ title = 'Hi', description = 'There', type = 'inform', duration = 3000, position = 'top-center' })
eq(n.title, 'Hi', 'ox title')
eq(n.message, 'There', 'ox description')
eq(n.type, 'info', 'inform alias')
eq(n.duration, 3000, 'ox duration')
eq(n.position, 'top', 'top-center alias')

-- ESX / QB shape: message, type, duration
n = CUI.Build('Saved', 'success', 2500)
eq(n.message, 'Saved', 'esx message')
eq(n.title, nil, 'esx no title')
eq(n.type, 'success', 'esx type')
eq(n.duration, 2500, 'esx duration')

-- title, message, type
n = CUI.Build('Bank', 'Paid $50', 'success')
eq(n.title, 'Bank', 'title form')
eq(n.message, 'Paid $50', 'title form message')
eq(n.type, 'success', 'title form type')

-- defaults and clamps
n = CUI.Build({ description = 'x' }, nil, nil, nil, { duration = 4000, position = 'bottom-left' })
eq(n.duration, 4000, 'default duration')
eq(n.position, 'bottom-left', 'default position')
eq(n.type, 'info', 'unknown type -> info')
eq(CUI.Build({ description = 'x', duration = 10 }).duration, 1000, 'min duration')
eq(CUI.Build({ description = 'x', duration = 1e9 }).duration, 60000, 'max duration')
eq(CUI.Build({ description = 'x', position = 'nowhere' }).position, 'top-right', 'bad position')
eq(CUI.Build({}), nil, 'empty notify refused')
eq(#CUI.Build({ description = ('a'):rep(5000) }).message, 400, 'long text cut')
eq(CUI.Build({ description = 42 }).message, '42', 'numbers become text')

-- prompt key parsing
local k, t = CUI.SplitKey('[E] - Open door')
eq(k, 'E', 'key')
eq(t, 'Open door', 'key text')
k, t = CUI.SplitKey('[E] Open door')
eq(k, 'E', 'key no dash')
eq(t, 'Open door', 'text no dash')
k, t = CUI.SplitKey('[E] \226\130\172 price')
eq(t, '\226\130\172 price', 'multibyte text after key kept whole')
k, t = CUI.SplitKey('Open door')
eq(k, nil, 'no key')
eq(t, 'Open door', 'plain text')

-- layout
eq(CUI.Place('textui', 'top-center'), 'top', 'ox_lib top-center')
eq(CUI.Place('textui', 'nowhere'), 'left-center', 'bad textui falls back to first choice')
eq(CUI.Place('chat', 'nowhere', 'bottom-left'), 'bottom-left', 'fallback used')
eq(CUI.Place('circle', 'center'), 'middle', 'center alias')
eq(pcall(CUI.Place, 'nope', 'x'), false, 'unknown part errors')
local base = { notify = 'top-right', chat = 'top-left', textui = 'left-center' }
local hud = { notify = 'center-right', chat = 'middle-left' }
local l = CUI.ResolveLayout(base, hud, false, nil)
eq(l.notify, 'top-right', 'no hud keeps base')
eq(l.skill, 'bottom', 'missing part gets default')
l = CUI.ResolveLayout(base, hud, true, nil)
eq(l.notify, 'center-right', 'hud layout applies while hud runs')
eq(l.textui, 'left-center', 'parts the hud layout skips stay')
l = CUI.ResolveLayout(base, hud, true, { notify = 'bottom' })
eq(l.notify, 'bottom', 'runtime change wins')
l = CUI.ResolveLayout(base, false, true, nil)
eq(l.chat, 'top-left', 'HudLayout = false ignores the hud')
eq(CUI.Build({ description = 'x' }, nil, nil, nil, { position = 'center-right' }).position, 'center-right', 'notify default from layout')

if failed > 0 then
    print(failed .. ' failed')
    os.exit(1)
end
print('sanitize_spec: all passed')
