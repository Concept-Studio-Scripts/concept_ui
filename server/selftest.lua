-- /cuitest and /cstest. The client runs the steps; this file checks the ACE, adds the server facts,
-- writes selftest_results.md and .json into this resource's folder and prints the table to the console.
-- /cstest then hands the same player to concept_chat's test when it runs.

local RES = GetCurrentResourceName()
local ST = CUI.ST
local cfg = Config.Selftest or {}
local pending = {} -- src -> { token, combined, started }

local function allowed(src)
    local perm = cfg.permission
    if perm == nil then perm = 'concept_ui.edit' end
    return not perm or IsPlayerAceAllowed(src, perm)
end

local function newToken()
    return ('%x%x'):format(math.random(0, 0x7fffffff), GetGameTimer())
end

local function start(src, isCombined)
    if src == 0 then return print('[concept_ui] the self-test runs in game: type the command in chat.') end
    if not allowed(src) then
        TriggerClientEvent('concept_ui:notify', src, { description = CUI.Text.editor.noAccess, type = 'error' })
        return
    end
    local t = newToken()
    pending[src] = { token = t, combined = isCombined, started = os.time() }
    TriggerClientEvent('concept_ui:selftest', src, t, isCombined)
end

local function deps()
    local out = {}
    for _, name in ipairs({ 'ox_lib', 'concept_hud', 'concept_bridge', 'concept_chat', 'chat', 'ox_target' }) do
        local s = GetResourceState(name)
        if s ~= 'missing' then out[#out + 1] = ('%s %s (%s)'):format(name, GetResourceMetadata(name, 'version', 0) or '?', s) end
    end
    return #out > 0 and table.concat(out, ', ') or 'none'
end

--- Writes the md and json, returns the md text.
local function write(src, data)
    local info = CUI.ServerInfo and CUI.ServerInfo() or {}
    local results = ST.clean(data.results)
    local timings = {}
    for i, t in ipairs(type(data.timings) == 'table' and data.timings or {}) do
        if i > 30 then break end
        if type(t) == 'table' then
            timings[#timings + 1] = { label = ST.cut(t.label or '', 100), n = tonumber(t.n) or 0, avg = tonumber(t.avg) or 0, p95 = tonumber(t.p95) or 0, max = tonumber(t.max) or 0 }
        end
    end
    local client = type(data.client) == 'table' and data.client or {}
    local report = {
        title = 'concept_ui self-test',
        date = os.date('%Y-%m-%d %H:%M:%S'),
        resource = RES,
        version = info.version,
        server = {
            ['concept_bridge'] = info.bridge,
            framework = info.framework,
            chat = info.chat,
            ['ox_lib'] = info.oxlib,
            ['concept_hud'] = info.hud,
            dependencies = deps(),
            ['server build'] = GetConvar('version', '?'),
            ['game build'] = tostring(client.gameBuild or '?'),
            screen = ('%s, aspect %s'):format(tostring(client.resolution or '?'), tostring(client.aspect or '?')),
            language = tostring(client.language or Config.Locale),
            tester = GetPlayerName(src) or tostring(src),
            stopped = data.stopped and 'yes, part of the run was skipped' or 'no',
        },
        results = results,
        timings = timings,
        notes = {
            'Frame times are the whole game (GetFrameTime) on the tester PC, not only concept_ui. Compare "before" and "after": they should match.',
            'The ShowTextUI line is os.clock over 1000 calls, accurate to about 0.001 ms.',
            'For the resource alone use resmon: F8, "resmon 1", watch the concept_ui row for 30 s with nothing open (target 0.00 ms) and with a progress bar or menu open (under 0.10 ms).',
        },
    }
    local md = ST.markdown(report)
    report.summary = ST.summary(results)
    SaveResourceFile(RES, 'selftest_results.md', md, -1)
    SaveResourceFile(RES, 'selftest_results.json', json.encode(report, { indent = true }), -1)
    return md, results
end

RegisterNetEvent('concept_ui:selftestDone', function(token, data)
    local src = source
    local p = pending[src]
    if not p or p.token ~= token or type(data) ~= 'table' then return end
    pending[src] = nil
    local _, results = write(src, data)
    for _, line in ipairs(ST.consoleLines('concept_ui self-test', results)) do print(line) end
    print(('[concept_ui] saved resources/%s/selftest_results.md and .json'):format(RES))
    local lines = ST.chatLines('concept_ui', results)
    lines[#lines + 1] = 'File: ' .. RES .. '/selftest_results.md'
    TriggerClientEvent('concept_ui:selftestSummary', src, lines)

    if p.combined then
        if GetResourceState('concept_chat') == 'started' or (GetResourceState('chat') == 'started' and GetResourceMetadata('chat', 'concept_chat', 0) == 'yes') then
            TriggerEvent('concept_chat:selftestStart', src, { combined = true, ui = RES })
        else
            print('[concept_ui] /cstest: concept_chat is not running, its part was skipped.')
            TriggerClientEvent('concept_ui:selftestSummary', src, { 'concept_chat: SKIP, not running' })
        end
    end
end)

AddEventHandler('playerDropped', function() pending[source] = nil end)

if cfg.enabled ~= false then
    if cfg.command ~= false then
        RegisterCommand(cfg.command or 'cuitest', function(src) start(src, false) end, false)
    end
    if cfg.combined ~= false then
        RegisterCommand(cfg.combined or 'cstest', function(src) start(src, true) end, false)
    end
end

-- concept_chat registers /cstest too (for servers without concept_ui) and hands it here when we run,
-- so whichever registration wins, the run is the same
AddEventHandler('concept_ui:selftestCombined', function(src)
    if type(src) == 'number' and src > 0 then start(src, true) end
end)
