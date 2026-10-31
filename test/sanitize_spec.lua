-- lua test/sanitize_spec.lua (run from the resource root)
local CNotify = dofile('shared/sanitize.lua')

local failed = 0
local function eq(got, want, what)
    if got ~= want then
        failed = failed + 1
        print(('FAIL %s: got %s, want %s'):format(what, tostring(got), tostring(want)))
    end
end

-- ox_lib shape
local n = CNotify.Build({ title = 'Hi', description = 'There', type = 'inform', duration = 3000, position = 'top-center' })
eq(n.title, 'Hi', 'ox title')
eq(n.message, 'There', 'ox description')
eq(n.type, 'info', 'inform alias')
eq(n.duration, 3000, 'ox duration')
eq(n.position, 'top', 'top-center alias')

-- ESX / QB shape: message, type, duration
n = CNotify.Build('Saved', 'success', 2500)
eq(n.message, 'Saved', 'esx message')
eq(n.title, nil, 'esx no title')
eq(n.type, 'success', 'esx type')
eq(n.duration, 2500, 'esx duration')

-- title, message, type
n = CNotify.Build('Bank', 'Paid $50', 'success')
eq(n.title, 'Bank', 'title form')
eq(n.message, 'Paid $50', 'title form message')
eq(n.type, 'success', 'title form type')

-- defaults and clamps
n = CNotify.Build({ description = 'x' }, nil, nil, nil, { duration = 4000, position = 'bottom-left' })
eq(n.duration, 4000, 'default duration')
eq(n.position, 'bottom-left', 'default position')
eq(n.type, 'info', 'unknown type -> info')
eq(CNotify.Build({ description = 'x', duration = 10 }).duration, 1000, 'min duration')
eq(CNotify.Build({ description = 'x', duration = 1e9 }).duration, 60000, 'max duration')
eq(CNotify.Build({ description = 'x', position = 'nowhere' }).position, 'top-right', 'bad position')
eq(CNotify.Build({}), nil, 'empty notify refused')
eq(#CNotify.Build({ description = ('a'):rep(5000) }).message, 400, 'long text cut')
eq(CNotify.Build({ description = 42 }).message, '42', 'numbers become text')

-- prompt key parsing
local k, t = CNotify.SplitKey('[E] - Open door')
eq(k, 'E', 'key')
eq(t, 'Open door', 'key text')
k, t = CNotify.SplitKey('[E] Open door')
eq(k, 'E', 'key no dash')
eq(t, 'Open door', 'text no dash')
k, t = CNotify.SplitKey('[E] \226\130\172 price')
eq(t, '\226\130\172 price', 'multibyte text after key kept whole')
k, t = CNotify.SplitKey('Open door')
eq(k, nil, 'no key')
eq(t, 'Open door', 'plain text')

if failed > 0 then
    print(failed .. ' failed')
    os.exit(1)
end
print('sanitize_spec: all passed')
