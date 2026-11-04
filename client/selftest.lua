-- /cuitest: walks through every part, checks what code can check, asks Y/N for what only your eyes can,
-- measures frame time, then sends the results to the server, which writes selftest_results.md / .json.
-- Started only by the server (server/selftest.lua checks the ACE). Puts theme, size and language back at the end.

local RES = GetCurrentResourceName()
local ST = CUI.ST
local ui = exports[RES]

local running, abort = false, false
local rec, token, combined
local frames, idleFrames = {}, {}
local pong, state = {}, {}
local stepNo, STEPS = 0, 15

-- page probes -------------------------------------------------------------------------

local probeN = 0

RegisterNUICallback('selftestPong', function(data, cb)
    cb({})
    if type(data) == 'table' and data.n then pong[data.n] = GetGameTimer() end
end)

RegisterNUICallback('selftestState', function(data, cb)
    cb({})
    if type(data) == 'table' and data.n then state[data.n] = data end
end)

local function waitFor(t, n, ms)
    local deadline = GetGameTimer() + (ms or 2000)
    while t[n] == nil and GetGameTimer() < deadline do Wait(0) end
    local v = t[n]
    t[n] = nil
    return v
end

--- Round trip Lua -> page -> NUI callback. Returns the time in ms, or nil.
local function ping()
    probeN = probeN + 1
    local start = GetGameTimer()
    CUI.Send({ action = 'selftest', op = 'ping', n = probeN })
    local at = waitFor(pong, probeN)
    return at and (at - start) or nil
end

--- Ids of parts the page still shows as open.
local function openParts()
    probeN = probeN + 1
    CUI.Send({ action = 'selftest', op = 'state', n = probeN })
    local s = waitFor(state, probeN)
    return s and s.open or nil
end

local function click(target)
    probeN = probeN + 1
    CUI.Send({ action = 'selftest', op = 'click', target = target, n = probeN })
    local s = waitFor(state, probeN)
    return s and s.clicked == true
end

local function nav(key) CUI.Send({ action = 'nav', key = key }) end

-- captions and questions ----------------------------------------------------------------

local function step(title, text)
    stepNo = stepNo + 1
    CUI.Send({ action = 'selftest', op = 'step', index = stepNo, total = STEPS, title = title, text = text })
end

local function caption(text)
    CUI.Send({ action = 'selftest', op = 'step', index = stepNo, total = STEPS, title = '', text = text })
end

local Y, N, PAD_A, PAD_B = 246, 249, 201, 202

--- Y/N on the keyboard, A/B on a controller. No answer in 25 s counts as skipped.
local function ask(id, label, question, timeout)
    if abort then return rec.add(id, label, 'skip', 'stopped') end
    CUI.Send({ action = 'selftest', op = 'ask', question = question, keys = CUI.Text.selftestKeys or 'Y = yes, N = no (controller: A / B)' })
    local deadline = GetGameTimer() + (timeout or 25000)
    local answer = nil
    while not answer and GetGameTimer() < deadline and not abort do
        DisableControlAction(0, Y, true)
        DisableControlAction(0, N, true)
        if IsDisabledControlJustPressed(0, Y) then answer = 'yes'
        elseif IsDisabledControlJustPressed(0, N) then answer = 'no'
        elseif not IsUsingKeyboard(0) then
            if IsControlJustPressed(2, PAD_A) then answer = 'yes' elseif IsControlJustPressed(2, PAD_B) then answer = 'no' end
        end
        Wait(0)
    end
    CUI.Send({ action = 'selftest', op = 'ask', question = '' })
    return rec.add(id, label, answer or 'none', answer == 'no' and 'you answered no' or (answer == nil and 'no answer' or nil))
end

--- Runs fn in its own thread and waits for its return value.
local function async(fn, ...)
    local p = promise.new()
    local args = table.pack(...)
    CreateThread(function()
        local ok, a, b = pcall(fn, table.unpack(args, 1, args.n))
        p:resolve({ ok = ok, a = a, b = b })
    end)
    return p
end

local function await(p, ms)
    local deadline = GetGameTimer() + (ms or 15000)
    while not p.state or p.state == 0 do
        if GetGameTimer() > deadline then return nil end
        Wait(0)
    end
    return Citizen.Await(p)
end

--- Nothing of ours holds focus or shows on the page.
local function clean(id, label)
    Wait(400)
    local open = openParts()
    local focus = CUI.HasFocus() or IsNuiFocused()
    if open == nil then return rec.add(id, label .. ': cleaned up', 'fail', 'page did not answer') end
    local ok = #open == 0 and not focus
    rec.check(id, label .. ': closed, focus and cursor released', ok,
        (#open > 0 and ('still open: ' .. table.concat(open, ', ')) or '') .. (focus and ' focus still held' or ''))
end

local function safe(id, label, fn)
    if abort then return rec.add(id, label, 'skip', 'stopped') end
    local ok, err = pcall(fn)
    if not ok then rec.add(id, label, 'fail', 'error: ' .. tostring(err)) end
end

-- props on the player's hands
local function attachedProps(model)
    local ped, n = PlayerPedId(), 0
    for _, obj in ipairs(GetGamePool('CObject')) do
        if GetEntityModel(obj) == model and IsEntityAttachedToEntity(obj, ped) then n = n + 1 end
    end
    return n
end

-- the steps ---------------------------------------------------------------------------

local EXPORTS = {
    'Notify', 'ShowTextUI', 'HideTextUI', 'IsTextUIOpen', 'Progress', 'ProgressCircle', 'IsProgressActive', 'CancelProgress',
    'Alert', 'CloseAlert', 'InputDialog', 'CloseInputDialog', 'IsInputDialogOpen', 'RegisterContext', 'ShowContext',
    'HideContext', 'GetOpenContextMenu', 'RegisterMenu', 'ShowMenu', 'HideMenu', 'GetOpenMenu', 'SetMenuOptions',
    'RegisterRadial', 'AddRadialItem', 'RemoveRadialItem', 'ClearRadialItems', 'HideRadial', 'IsRadialOpen',
    'GetCurrentRadialId', 'DisableRadial', 'SkillCheck', 'SkillCheckActive', 'CancelSkillCheck', 'SetTheme', 'GetTheme',
    'GetSharedTheme', 'SetLayout', 'GetLayout', 'SetHidden', 'IsHidden',
}

local function hasExport(res, name)
    local found = nil
    -- the same lookup exports[res][name] does, without calling anything
    TriggerEvent(('__cfx_export_%s_%s'):format(res, name), function(fn) found = fn end)
    return found ~= nil
end

local function stepBasics()
    step('Basics', 'Exports, page round trip, languages')
    local missing = {}
    for _, name in ipairs(EXPORTS) do if not hasExport(RES, name) then missing[#missing + 1] = name end end
    rec.check('exports', ('%d exports registered'):format(#EXPORTS), #missing == 0, 'missing: ' .. table.concat(missing, ', '))
    local samples = {}
    for _ = 1, 5 do
        local t = ping()
        if t then samples[#samples + 1] = t end
    end
    rec.check('nui', 'NUI callbacks answer', #samples == 5, ('%d of 5 answered'):format(#samples))
    local st = ST.stats(samples)
    rec.timings[#rec.timings + 1] = { label = 'Lua -> page -> NUI callback round trip', n = st.n, avg = st.avg, p95 = st.p95, max = st.max }
    local open = openParts()
    rec.check('clean-start', 'nothing open at the start', open ~= nil and #open == 0, open and table.concat(open, ', ') or 'no answer')
    local en = CUI.Locales and CUI.Locales.en
    for lang, t in pairs(CUI.Locales or {}) do
        if lang ~= 'en' then
            local miss = ST.missingKeys(en, t)
            rec.check('locale-' .. lang, ('language %s has every key'):format(lang), #miss == 0,
                ('%d missing, English is used: %s'):format(#miss, table.concat(miss, ', ', 1, math.min(#miss, 6))))
        end
    end
end

local function stepNotify()
    step('Notifications', 'Every type, long text, mixed scripts, a 300 letter word')
    local ids = {}
    for _, t in ipairs({ 'success', 'error', 'warning', 'info', 'primary' }) do
        ids[#ids + 1] = ui:Notify({ title = 'Self-test ' .. t, description = 'Type ' .. t, type = t, duration = 6000 })
        Wait(150)
    end
    rec.check('notify-id', 'Notify returns an id (ox_lib shape)', #ids == 5 and type(ids[1]) == 'string', 'got ' .. type(ids[1]))
    ui:Notify({ title = 'Long text', description = ST.STRINGS.long, type = 'info', duration = 8000 })
    ui:Notify({ title = ST.STRINGS.hu, description = ST.STRINGS.mixed, type = 'primary', duration = 8000 })
    ui:Notify({ title = 'Long word', description = ST.STRINGS.longword, type = 'warning', duration = 8000 })
    local a = ui:Notify('Old style message', 'success', 6000)
    rec.check('notify-esx', 'Notify(message, type, duration) works', type(a) == 'string')
    rec.check('notify-bad', 'Notify(nil) is ignored, no error', ui:Notify(nil) == nil)
    Wait(1500)
    ask('notify-look', 'notifications look right', 'Five types, then long text, mixed scripts and a long word. Does every text stay inside its card, with no broken characters?')
end

local function stepPrompt()
    step('Prompt', 'One key, three keys, unicode label')
    ui:ShowTextUI('[E] ' .. ST.STRINGS.hu)
    local open, text = ui:IsTextUIOpen()
    rec.check('textui-open', 'IsTextUIOpen returns true and the text', open == true and type(text) == 'string')
    -- the per-frame path many scripts use: same text again and again
    local t0 = os.clock()
    for _ = 1, 1000 do ui:ShowTextUI('[E] ' .. ST.STRINGS.hu) end
    local per = (os.clock() - t0) -- seconds for 1000 calls = ms per call
    rec.timings[#rec.timings + 1] = { label = 'ShowTextUI with unchanged text (per call, the every-frame case)', n = 1000, avg = per, p95 = per, max = per }
    Wait(1500)
    ui:ShowTextUI('Open', { key = 'E', keys = { { key = 'G', label = 'Lock' }, { key = 'H', label = ST.STRINGS.cyrillic } } })
    Wait(1800)
    ui:ShowTextUI(ST.STRINGS.longword, { key = 'E' })
    Wait(1500)
    ui:HideTextUI()
    rec.check('textui-hide', 'HideTextUI closes it', ui:IsTextUIOpen() == false)
    ask('textui-look', 'prompt looks right', 'One key, then three keys, then a long label ending in "...". Did all of them look right?')
    clean('textui', 'prompt')
end

local PROP = 'prop_notepad_01'

local function stepProgress()
    step('Progress', 'Bar with a prop, the cancel path, the circle')
    local model = joaat(PROP)
    local p = async(function()
        return ui:Progress({ duration = 2500, label = 'Self-test ' .. ST.STRINGS.hu, canCancel = true,
            prop = { model = PROP, bone = 18905, pos = vec3(0.1, 0.02, 0.05), rot = vec3(10.0, 0.0, 0.0) } })
    end)
    Wait(800)
    rec.check('progress-active', 'IsProgressActive is true while running', ui:IsProgressActive() == true)
    local props = attachedProps(model)
    local r = await(p)
    rec.check('progress-done', 'Progress returns true when finished', r and r.ok and r.a == true, r and tostring(r.a))
    Wait(300)
    rec.check('progress-prop', 'prop removed from the hand', attachedProps(model) == 0, ('%d attached during, %d after'):format(props, attachedProps(model)))
    caption('Cancel path: the bar stops after one second')
    p = async(function()
        return ui:Progress({ duration = 6000, label = 'Cancel me', canCancel = true, prop = { model = PROP, bone = 18905 } })
    end)
    Wait(1000)
    ui:CancelProgress()
    r = await(p, 4000)
    rec.check('progress-cancel', 'CancelProgress makes Progress return false', r and r.ok and r.a == false, r and tostring(r.a) or 'did not return')
    Wait(300)
    rec.check('progress-cancel-prop', 'prop removed after cancel', attachedProps(model) == 0)
    rec.check('progress-inactive', 'IsProgressActive is false after', ui:IsProgressActive() == false)
    r = await(async(function() return ui:ProgressCircle({ duration = 2000, label = 'Circle', position = 'middle' }) end))
    rec.check('circle', 'ProgressCircle returns true', r and r.ok and r.a == true)
    ask('progress-look', 'progress looks right', 'Did the bar, its prop in the hand, the cancel and the circle look right?')
    clean('progress', 'progress')
end

local function stepAlert()
    step('Alert', 'Enter confirms, a timeout, closing from code')
    local p = async(function() return ui:Alert({ header = 'Self-test', content = ST.STRINGS.mixed .. '\n\n' .. ST.STRINGS.long }) end)
    Wait(1500)
    nav('Enter')
    local r = await(p, 4000)
    rec.check('alert-enter', 'Enter in the page returns "confirm"', r and r.a == 'confirm', r and tostring(r.a) or 'did not return')
    r = await(async(function() return ui:Alert({ header = 'Timeout', content = 'Closes on its own.' }, 1200) end), 4000)
    rec.check('alert-timeout', 'timeout returns nil', r and r.ok and r.a == nil)
    p = async(function() return ui:Alert({ header = 'Close from code', content = 'CloseAlert' }) end)
    Wait(800)
    ui:CloseAlert()
    r = await(p, 3000)
    rec.check('alert-close', 'CloseAlert returns "cancel"', r and r.a == 'cancel')
    clean('alert', 'alert')
end

local ROWS = {
    { type = 'input', label = 'Text ' .. ST.STRINGS.hu, default = ST.STRINGS.cyrillic, required = true },
    { type = 'textarea', label = 'Textarea', default = ST.STRINGS.arabic },
    { type = 'number', label = 'Number', default = 5, min = 0, max = 10 },
    { type = 'slider', label = 'Slider', default = 3, min = 0, max = 10 },
    { type = 'checkbox', label = 'Checkbox', checked = true },
    { type = 'select', label = 'Select', options = { { value = 'a', label = 'Alpha' }, { value = 'b', label = ST.STRINGS.cjk } }, default = 'b' },
    { type = 'multi-select', label = 'Multi select', options = { { value = 'x', label = 'X' }, { value = 'y', label = 'Y' } }, default = { 'x' } },
    { type = 'date', label = 'Date' },
    { type = 'date-range', label = 'Date range' },
    { type = 'time', label = 'Time' },
    { type = 'color', label = 'Colour', default = '#e11d48' },
}

local function stepInput()
    step('Input dialog', 'Every field type, then OK is pressed for you')
    local p = async(function() return ui:InputDialog('Self-test ' .. ST.STRINGS.hu, ROWS) end)
    Wait(800)
    rec.check('input-open', 'IsInputDialogOpen is true', ui:IsInputDialogOpen() == true)
    Wait(3500)
    local clicked = click('inputOk')
    local r = await(p, 4000)
    local v = r and r.a
    rec.check('input-submit', 'OK returns a table with one value per row', clicked and type(v) == 'table' and #v == #ROWS,
        ('clicked %s, got %s'):format(tostring(clicked), type(v)))
    if type(v) == 'table' then
        rec.check('input-values', 'defaults come back unchanged (text, number, checkbox, select)',
            v[1] == ST.STRINGS.cyrillic and tonumber(v[3]) == 5 and v[5] == true and v[6] == 'b',
            ('%s / %s / %s / %s'):format(tostring(v[1]), tostring(v[3]), tostring(v[5]), tostring(v[6])))
    end
    p = async(function() return ui:InputDialog('Close from code', { { type = 'input', label = 'x' } }) end)
    Wait(600)
    ui:CloseInputDialog()
    r = await(p, 3000)
    rec.check('input-close', 'CloseInputDialog returns nil', r and r.ok and r.a == nil)
    ask('input-look', 'input dialog looked right', 'Were all eleven fields there, readable, and did the long texts fit?')
    clean('input', 'input')
end

local function stepMenus()
    step('Context and list menu', 'Submenu, back, picking with the keyboard')
    local picked, listPicked = nil, nil
    ui:RegisterContext({
        { id = 'cui_selftest_main', title = 'Self-test ' .. ST.STRINGS.hu, options = {
            { title = 'Submenu', description = ST.STRINGS.mixed, menu = 'cui_selftest_sub' },
            { title = ST.STRINGS.longword, description = 'long title' },
        } },
        { id = 'cui_selftest_sub', title = 'Submenu', menu = 'cui_selftest_main', options = {
            { title = 'Pick me', onSelect = function(args) picked = args end, args = 42 },
        } },
    })
    ui:ShowContext('cui_selftest_main')
    Wait(700)
    rec.check('context-open', 'GetOpenContextMenu returns the id', ui:GetOpenContextMenu() == 'cui_selftest_main')
    nav('ArrowDown'); Wait(300); nav('Enter'); Wait(700)
    rec.check('context-sub', 'Enter opens the submenu', ui:GetOpenContextMenu() == 'cui_selftest_sub', tostring(ui:GetOpenContextMenu()))
    nav('Escape'); Wait(600)
    rec.check('context-back', 'Esc goes back to the parent', ui:GetOpenContextMenu() == 'cui_selftest_main', tostring(ui:GetOpenContextMenu()))
    nav('ArrowDown'); Wait(200); nav('Enter'); Wait(600)
    nav('ArrowDown'); Wait(200); nav('Enter'); Wait(700)
    rec.check('context-select', 'onSelect runs with its args', picked == 42, tostring(picked))
    ui:HideContext()
    Wait(300)
    rec.check('context-hide', 'HideContext closes it', ui:GetOpenContextMenu() == nil)

    ui:RegisterMenu({ id = 'cui_selftest_list', title = 'Self-test list', options = {
        { label = 'First' }, { label = ST.STRINGS.cyrillic }, { label = 'Values', values = { 'a', 'b' } }, { label = 'Check', checked = false },
    } }, function(selected) listPicked = selected end)
    ui:ShowMenu('cui_selftest_list')
    Wait(700)
    rec.check('menu-open', 'GetOpenMenu returns the id', ui:GetOpenMenu() == 'cui_selftest_list')
    nav('ArrowDown'); Wait(300); nav('Enter'); Wait(700)
    rec.check('menu-select', 'Enter picks the second row (cb gets 2)', listPicked == 2, tostring(listPicked))
    ui:HideMenu()
    Wait(300)
    rec.check('menu-hide', 'HideMenu closes it', ui:GetOpenMenu() == nil)
    clean('menus', 'menus')
end

local function stepSkill()
    step('Skill check', 'One cancelled from code, then one for you: press E in the zone')
    local p = async(function() return ui:SkillCheck('easy', { 'e' }) end)
    Wait(800)
    rec.check('skill-active', 'SkillCheckActive is true', ui:SkillCheckActive() == true)
    ui:CancelSkillCheck()
    local r = await(p, 3000)
    rec.check('skill-cancel', 'CancelSkillCheck makes it return false', r and r.ok and r.a == false)
    Wait(500)
    r = await(async(function() return ui:SkillCheck({ 'easy', 'easy' }, { 'e' }) end), 20000)
    rec.add('skill-play', 'skill check you played', r and r.a == true and 'pass' or 'skip', r and r.a ~= true and 'missed, that is fine' or nil)
    ask('skill-look', 'skill check looked right', 'Did the skill check react to your E key?')
    clean('skill', 'skill check')
end

local function stepRadial()
    step('Radial menu', 'Opened from code with two items, then closed')
    ui:AddRadialItem({ { id = 'cui_selftest_a', label = 'Self-test', icon = 'check' }, { id = 'cui_selftest_b', label = ST.STRINGS.hu, icon = 'star' } })
    ExecuteCommand('+cui_radial')
    Wait(1500)
    local opened = ui:IsRadialOpen()
    if opened then
        rec.check('radial-open', 'IsRadialOpen is true', true)
        ui:HideRadial()
        Wait(400)
        rec.check('radial-hide', 'HideRadial closes it', ui:IsRadialOpen() == false)
        ask('radial-look', 'radial looked right', 'Did the radial menu show both items with readable labels?')
    else
        rec.add('radial-open', 'radial menu opens', 'skip', 'radial switched off in config, or another menu was open')
    end
    ui:RemoveRadialItem('cui_selftest_a')
    ui:RemoveRadialItem('cui_selftest_b')
    clean('radial', 'radial')
end

local function stepController()
    step('Controller', 'Got a gamepad? Press down, then A on "Pick". No pad: wait 12 seconds.')
    local picked = false
    ui:RegisterContext({ id = 'cui_selftest_pad', title = 'Controller test', options = {
        { title = 'Pick', onSelect = function() picked = true end },
    } })
    ui:ShowContext('cui_selftest_pad')
    local deadline = GetGameTimer() + 12000
    while not picked and GetGameTimer() < deadline and not abort do Wait(100) end
    ui:HideContext()
    rec.add('pad', 'controller picks in the context menu', picked and 'pass' or 'skip', not picked and 'no pick in 12 s' or nil)
    if picked then ask('pad-hints', 'controller hints', 'Did the key hints switch to controller buttons?') end
    clean('pad', 'controller')
end

local function showcase(label)
    ui:Notify({ title = label, description = ST.STRINGS.hu .. ' ' .. ST.STRINGS.emoji, type = 'info', duration = 2500 })
    ui:ShowTextUI('[E] ' .. label)
    async(function() ui:Progress({ duration = 1500, label = label, canCancel = true }) end)
    Wait(1900)
    ui:HideTextUI()
end

local function stepThemes()
    step('Themes and sizes', 'default, midnight, light, then size 0.8, 1.0, 1.2')
    local events = 0
    local h = AddEventHandler('concept_ui:themeChanged', function() events = events + 1 end)
    for _, preset in ipairs({ 'default', 'midnight', 'light' }) do
        ui:SetTheme(preset)
        caption('Theme: ' .. preset)
        rec.check('theme-' .. preset, 'SetTheme("' .. preset .. '") applies', ui:GetTheme().preset == preset, tostring(ui:GetTheme().preset))
        showcase('Theme ' .. preset)
    end
    for _, scale in ipairs({ 0.8, 1.0, 1.2 }) do
        ui:SetTheme({ scale = scale })
        caption('Size: ' .. scale)
        local sh = ui:GetSharedTheme()
        rec.check('scale-' .. scale, 'size ' .. scale .. ' applies and is shared', math.abs((sh.scale or 0) - scale) < 0.001, tostring(sh.scale))
        showcase('Size ' .. scale)
    end
    RemoveEventHandler(h)
    rec.check('theme-event', 'concept_ui:themeChanged fires on every change', events >= 6, events .. ' events')
    ask('theme-look', 'themes and sizes readable', 'Was everything readable in all three themes and all three sizes?')
end

local function stepLocales()
    step('Languages', 'Every language with its longest words')
    local langs = {}
    for lang in pairs(CUI.Locales or {}) do langs[#langs + 1] = lang end
    table.sort(langs)
    for _, lang in ipairs(langs) do
        CUI.Text = CUI.ResolveText(CUI.Locales, lang, Config.Text)
        CUI.PushConfig()
        local long = ST.longest(CUI.Locales[lang], 3)
        caption(('Language: %s'):format(lang))
        ui:Notify({ title = long[1] and long[1].text or lang, description = long[2] and long[2].text or '', type = 'info', duration = 2500 })
        ui:ShowTextUI('[E] ' .. (long[3] and long[3].text or lang))
        async(function() ui:Progress({ duration = 1600, label = long[1] and long[1].text or lang, canCancel = true }) end)
        Wait(2000)
        ui:HideTextUI()
    end
    ask('locale-look', 'every language fits', 'Did the longest words of every language fit, including the cancel hint under the bar?')
end

local function stepUnicode()
    step('Unicode and overflow', 'Each script on its own, then everything at once')
    for _, k in ipairs(ST.ORDER) do
        ui:Notify({ title = k, description = ST.STRINGS[k], type = 'primary', duration = 4000 })
        Wait(250)
    end
    ui:ShowTextUI('[E] ' .. ST.STRINGS.mixed)
    rec.check('cut', 'CUI.Cut never splits a character', ST.len(CUI.Cut(ST.STRINGS.emoji, 9)) == 9 and CUI.Cut(ST.STRINGS.emoji, 9):find('[\192-\255]$') == nil)
    Wait(3000)
    ui:HideTextUI()
    ask('unicode-look', 'unicode and long text', 'Hungarian, Cyrillic, CJK, Arabic (right to left) and emoji: all shown, nothing out of its box, no "?" boxes?')
end

local function stepTimings()
    step('Timings', 'Standing still for 5 seconds, do not open anything')
    local samples = {}
    local deadline = GetGameTimer() + 5000
    while GetGameTimer() < deadline and not abort do
        samples[#samples + 1] = GetFrameTime() * 1000
        Wait(0)
    end
    local after = ST.stats(samples)
    local idle = ST.stats(idleFrames)
    local during = ST.stats(frames)
    rec.timings[#rec.timings + 1] = { label = 'frame time before the test (whole game)', n = idle.n, avg = idle.avg, p95 = idle.p95, max = idle.max }
    rec.timings[#rec.timings + 1] = { label = 'frame time during the test (whole game)', n = during.n, avg = during.avg, p95 = during.p95, max = during.max }
    rec.timings[#rec.timings + 1] = { label = 'frame time after the test (whole game)', n = after.n, avg = after.avg, p95 = after.p95, max = after.max }
    -- an idle UI should not cost frames: allow 15% or 1 ms of noise
    rec.check('idle-cost', 'frame time after the test is back to the start', idle.n == 0 or after.avg <= idle.avg * 1.15 + 1.0,
        ('before %.2f ms, after %.2f ms'):format(idle.avg, after.avg))
end

-- the run -----------------------------------------------------------------------------

local saved = {}

local function closeAll()
    pcall(function()
        ui:CancelProgress(); ui:CloseAlert(); ui:CloseInputDialog(); ui:CancelSkillCheck()
        ui:HideContext(); ui:HideMenu(); ui:HideRadial(); ui:HideTextUI()
        ui:RemoveRadialItem('cui_selftest_a'); ui:RemoveRadialItem('cui_selftest_b')
    end)
end

local function restore()
    closeAll()
    CUI.SetLocalTheme(saved.theme)
    CUI.Text = saved.text or CUI.Text
    CUI.PushConfig()
    CUI.Send({ action = 'selftest', op = 'hide' })
end

local function run()
    rec = ST.new()
    rec.timings = {}
    frames, idleFrames, stepNo = {}, {}, 0
    saved = { theme = CUI.GetLocalTheme(), text = CUI.Text }

    caption('Starting, stand still for 3 seconds')
    local deadline = GetGameTimer() + 3000
    while GetGameTimer() < deadline do idleFrames[#idleFrames + 1] = GetFrameTime() * 1000 Wait(0) end
    CreateThread(function()
        while running do frames[#frames + 1] = GetFrameTime() * 1000 Wait(0) end
    end)

    local steps = {
        { 'basics', 'Basics', stepBasics }, { 'notify', 'Notifications', stepNotify }, { 'prompt', 'Prompt', stepPrompt },
        { 'progress', 'Progress', stepProgress }, { 'alert', 'Alert', stepAlert }, { 'input', 'Input dialog', stepInput },
        { 'menus', 'Menus', stepMenus }, { 'skill', 'Skill check', stepSkill }, { 'radial', 'Radial', stepRadial },
        { 'pad', 'Controller', stepController }, { 'themes', 'Themes', stepThemes }, { 'locales', 'Languages', stepLocales },
        { 'unicode', 'Unicode', stepUnicode },
    }
    STEPS = #steps + 1
    for _, s in ipairs(steps) do
        safe(s[1], s[2], s[3])
        closeAll()
    end
    restore()
    safe('timings', 'Timings', stepTimings)
    CUI.Send({ action = 'selftest', op = 'hide' })
    running = false
end

RegisterNetEvent('concept_ui:selftest', function(t, isCombined)
    if running then
        abort = true
        return CUI.Notify({ description = 'Self-test stopping...', type = 'warning' })
    end
    if type(t) ~= 'string' then return end
    token, combined, running, abort = t, isCombined == true, true, false
    CreateThread(function()
        local ok, err = pcall(run)
        running = false
        if not ok then
            restore()
            rec.add('runner', 'self-test runner', 'fail', tostring(err))
        end
        TriggerServerEvent('concept_ui:selftestDone', token, {
            results = rec.list,
            timings = rec.timings,
            stopped = abort,
            client = {
                gameBuild = GetGameBuildNumber and GetGameBuildNumber() or nil,
                resolution = ('%dx%d'):format(GetActiveScreenResolution()),
                aspect = ('%.2f'):format(GetAspectRatio(false)),
                language = Config.Locale,
                controller = not IsUsingKeyboard(0),
            },
        })
    end)
end)

-- the server sends back the short table for chat
RegisterNetEvent('concept_ui:selftestSummary', function(lines)
    if type(lines) ~= 'table' then return end
    for i, line in ipairs(lines) do
        TriggerEvent('chat:addMessage', { args = { i == 1 and '[selftest]' or '', tostring(line) } })
    end
    CUI.Notify({ title = 'Self-test', description = tostring(lines[1] or ''), type = tostring(lines[1] or ''):find('PASS') and 'success' or 'error', duration = 8000 })
end)

AddEventHandler('onResourceStop', function(name)
    if name == RES and running then restore() end
end)
