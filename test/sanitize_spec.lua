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
eq(CUI.Place('menu', 'nowhere', 'bottom-right'), 'bottom-right', 'fallback used')
eq(CUI.Place('circle', 'center'), 'middle', 'center alias')
eq(pcall(CUI.Place, 'nope', 'x'), false, 'unknown part errors')
local base = { notify = 'top-right', menu = 'top-left', textui = 'left-center' }
local hud = { notify = 'center-right', menu = 'bottom-right' }
local l = CUI.ResolveLayout(base, hud, false, nil)
eq(l.notify, 'top-right', 'no hud keeps base')
eq(l.skill, 'bottom', 'missing part gets default')
l = CUI.ResolveLayout(base, hud, true, nil)
eq(l.notify, 'center-right', 'hud layout applies while hud runs')
eq(l.textui, 'left-center', 'parts the hud layout skips stay')
l = CUI.ResolveLayout(base, hud, true, { notify = 'bottom' })
eq(l.notify, 'bottom', 'runtime change wins')
l = CUI.ResolveLayout(base, false, true, nil)
eq(l.menu, 'top-left', 'HudLayout = false ignores the hud')
eq(CUI.Build({ description = 'x' }, nil, nil, nil, { position = 'center-right' }).position, 'center-right', 'notify default from layout')

-- input dialog rows
local rows = CUI.InputRows({ 'Name', { type = 'number', label = 'Amount', min = '1', max = 1 / 0, default = 5 },
    { type = 'nope', label = 'Bad type' }, 42, { type = 'select', options = { 'a', { value = 2, label = 'Two' }, { label = 'no value' } } },
    { type = 'multi-select', default = { 'a', {}, 3 } }, { icon = { 'fas', 'user' } } })
eq(#rows, 7, 'every row kept so values keep their index')
eq(rows[1].type, 'input', 'string row is a text input')
eq(rows[1].label, 'Name', 'string row label')
eq(rows[2].min, 1, 'numeric string min')
eq(rows[2].max, nil, 'infinite max dropped')
eq(rows[3].type, 'input', 'unknown type falls back to input')
eq(rows[4].label, '42', 'number row becomes a label')
eq(#rows[5].options, 2, 'option without value dropped')
eq(rows[5].options[1].value, 'a', 'string option')
eq(rows[5].options[2].value, 2, 'number option value kept as number')
eq(#rows[6].default, 2, 'multi-select default keeps strings and numbers only')
eq(rows[7].icon, 'user', 'ox_lib icon table')
eq(#CUI.InputRows(nil), 0, 'nil rows')
local many = {}
for i = 1, 50 do many[i] = 'r' .. i end
eq(#CUI.InputRows(many), 32, 'row cap')
eq(CUI.InputOptions(nil).allowCancel, true, 'cancel allowed by default')
eq(CUI.InputOptions({ allowCancel = false, size = 'huge' }).size, 'md', 'bad size falls back')
eq(CUI.InputOptions({ allowCancel = false }).allowCancel, false, 'allowCancel false')

-- ox_lib notify extras
local ox = CUI.Build({ description = 'x', icon = { 'fas', 'car' }, iconAnimation = 'spin', showDuration = false })
eq(ox.icon, 'car', 'notify icon table')
eq(ox.anim, 'spin', 'iconAnimation kept')
eq(ox.showDuration, false, 'showDuration false kept')
eq(CUI.Build({ description = 'x', iconAnimation = 'explode' }).anim, nil, 'unknown animation dropped')
eq(CUI.Build('x').showDuration, true, 'timer shown by default')

-- list menu layout part
eq(CUI.Place('menu', 'bottom-right'), 'bottom-right', 'menu place')
eq(CUI.Place('menu', 'middle'), 'top-left', 'bad menu place falls back')

-- theme
local th = CUI.Theme({ preset = 'midnight', accent = '#E11D48', background = 'red', opacity = 5, radius = -3, scale = '1.2' })
eq(th.preset, 'midnight', 'theme preset')
eq(th.accent, '#e11d48', 'theme accent lower-cased')
eq(th.background, nil, 'theme rejects non-hex colour')
eq(th.opacity, 1, 'theme opacity clamped')
eq(th.radius, 0, 'theme radius clamped')
eq(th.scale, 1.2, 'theme scale from string')
eq(CUI.Theme('nope').preset, 'default', 'unknown preset')
eq(CUI.Theme('light').preset, 'light', 'preset by name')
eq(CUI.Theme({ accent = '#abc' }).accent, '#abc', 'short hex')
local merged = CUI.MergeTheme({ preset = 'midnight', accent = '#111111', radius = 4 }, { accent = '#222222' })
eq(merged.preset, 'midnight', 'merge keeps preset when top has none')
eq(merged.accent, '#222222', 'merge: top wins')
eq(merged.radius, 4, 'merge keeps base values')
eq(CUI.MergeTheme({ preset = 'midnight' }, { preset = 'light' }).preset, 'light', 'merge: top preset wins')
eq(CUI.MergeTheme({ preset = 'midnight' }, nil).preset, 'midnight', 'merge with nil')
-- a player's own look keeps only what they set, so the server's other values still come through
local own = CUI.ThemeOverrides({ accent = '#AbCdEf', opacity = 5 })
eq(own.preset, nil, 'overrides: no preset unless set')
eq(own.accent, CUI.Theme({ accent = '#AbCdEf' }).accent, 'overrides: accent cleaned like Theme')
eq(own.opacity, 1, 'overrides: opacity clamped')
eq(CUI.MergeTheme({ preset = 'midnight', radius = 4 }, own).preset, 'midnight', 'overrides: server preset still wins')
eq(next(CUI.ThemeOverrides(nil)), nil, 'overrides: nil is empty')
eq(CUI.ThemeOverrides('light').preset, 'light', 'overrides: a preset name')
eq(CUI.Theme('glass').preset, 'default', 'an old saved glass theme falls back to default')
local panel = CUI.ThemePanel(CUI.Theme({ preset = 'light', background = '#000', opacity = 0.5 }))
eq(panel.bg, 'rgba(0, 0, 0, 0.5)', 'own panel colour and opacity')
eq(panel.bg2, 'rgba(18, 18, 18, 0.53)', 'second panel colour lifted')
eq(panel.radius, 12, 'light keeps its corners')
eq(panel.light, false, 'black panel is dark')
eq(CUI.ThemePanel(CUI.Theme('midnight')).radius, 0, 'midnight corners')
eq(CUI.ThemePanel(CUI.Theme('light')).bg2, 'rgba(242, 242, 242, 1)', 'light second panel is a little darker')
eq(CUI.ThemePanel(CUI.Theme('light')).light, true, 'light preset is light')

-- text: every language has every word of English, and overrides win
for _, code in ipairs({ 'en', 'hu', 'de', 'fr', 'es', 'it', 'pl', 'pt' }) do dofile('locales/' .. code .. '.lua') end
local function keys(t, prefix, out)
    out = out or {}
    for k, v in pairs(t) do
        if type(v) == 'table' then keys(v, prefix .. k .. '.', out) else out[prefix .. k] = true end
    end
    return out
end
local enKeys = keys(CUI.Locales.en, '')
for code, words in pairs(CUI.Locales) do
    local have = keys(words, '')
    for k in pairs(enKeys) do eq(have[k], true, code .. ' has ' .. k) end
    for k in pairs(have) do eq(enKeys[k], true, code .. ' has no extra word ' .. k) end
end
local text = CUI.ResolveText(CUI.Locales, 'hu', { cancel = 'Nem', editor = { title = 'X' } })
eq(text.cancel, 'Nem', 'override wins')
eq(text.confirm, CUI.Locales.hu.confirm, 'chosen language')
eq(text.editor.title, 'X', 'nested override')
eq(text.editor.theme, CUI.Locales.hu.editor.theme, 'nested keeps the rest')
eq(CUI.ResolveText(CUI.Locales, 'xx', nil).cancel, 'Cancel', 'unknown language falls back to English')

-- unicode: cuts land on character boundaries and the result is always valid UTF-8.
-- utf8.len is used to check (Lua 5.3+). CUI.Cut itself needs no utf8 lib, so it also runs on 5.1.
local MIXED = 'Árvíztűrő tükörfúrógép ő ű ñ ß ł ş Привет Γειά مرحبا שלום 你好世界 สวัสดี '
    .. '👍 👨‍👩‍👧 é e\204\129 <b>x</b> & "q" \'s\' ' .. ('a'):rep(300)
local function valid(s)
    if utf8 then return utf8.len(s) ~= nil end
    return true
end
for max = 1, 140 do
    local c = CUI.Cut(MIXED, max)
    eq(valid(c), true, 'valid utf8 at ' .. max)
    eq(CUI.Len(c) <= max, true, 'length at ' .. max)
    eq(MIXED:sub(1, #c), c, 'prefix at ' .. max)
    local e = CUI.Cut(MIXED, max, true)
    eq(valid(e), true, 'valid utf8 with ellipsis at ' .. max)
    eq(CUI.Len(e) <= max, true, 'ellipsis length at ' .. max)
end
eq(CUI.Cut('őőő', 2), 'őő', 'counts characters, not bytes')
eq(CUI.Cut('ab', 5, true), 'ab', 'short text untouched')
eq(CUI.Cut('abcdef', 4, true), 'abc\226\128\166', 'ellipsis')
eq(CUI.Cut('a\255b', 5), 'a\239\191\189b', 'broken byte replaced')
eq(CUI.Cut('\226\130', 5), '\239\191\189\239\191\189', 'cut-off sequence replaced')
eq(#CUI.Cut(('ő'):rep(5000), 400), 800, 'byte cap keeps 400 chars')
eq(CUI.Len(CUI.Build({ description = MIXED .. MIXED }).message), 400, 'notify text is 400 characters')
if utf8 then eq(CUI.Len(MIXED), utf8.len(MIXED), 'Len matches utf8.len') end

if failed > 0 then
    print(failed .. ' failed')
    os.exit(1)
end
print('sanitize_spec: all passed')
