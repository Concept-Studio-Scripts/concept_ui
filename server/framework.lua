-- Framework hand-over: qb-core and es_extended draw their own notifications. `cui_framework install`
-- (server console) adds one line to QBCore.Functions.Notify and ESX.ShowNotification so they come
-- here while concept_ui runs, and does the ox_lib part too (same as `cui_oxlib install`).
-- `cui_framework uninstall` takes it all out again. A copy of each file goes to concept_ui/backups.

local RES = GetCurrentResourceName()

local function there(name)
    local state = GetResourceState(name)
    return state ~= 'missing' and state ~= 'unknown'
end

local function enabled(key)
    return type(Config.Takeover) ~= 'table' or Config.Takeover[key] ~= false
end

local function backupName(t, file)
    return ('backups/%s__%s'):format(t.resource, file:gsub('/', '_'))
end

--- Our esx_notify from extras/ is running in place of the stock one.
local function esxShim()
    return there('esx_notify') and GetResourceMetadata('esx_notify', 'author', 0) == 'Concept Studio'
end

--- The file of this framework that has the function, and its text.
local function find(key)
    local t = CUI.FRAMEWORK_PATCH[key]
    for _, file in ipairs(t.files) do
        local src = LoadResourceFile(t.resource, file)
        if src and (CUI.FrameworkPatched(src) or CUI.FrameworkHasFn(src, key)) then return file, src end
    end
end

---@return string state 'missing'|'shim'|'patched'|'by hand'|'not patched'|'no function'
local function state(key)
    local t = CUI.FRAMEWORK_PATCH[key]
    if not there(t.resource) then return 'missing' end
    if key == 'esx' and esxShim() then return 'shim' end
    local _, src = find(key)
    if not src then return 'no function' end
    if CUI.FrameworkPatched(src) then return 'patched' end
    if CUI.FrameworkHandEdited(src) then return 'by hand' end
    return 'not patched'
end

local function say(src, msg, colour)
    if src == 0 then
        print(('%s[concept_ui] %s^0'):format(colour or '^5', msg))
    else
        TriggerClientEvent('chat:addMessage', src, { args = { 'concept_ui', msg } })
    end
end

local function install(key)
    local t = CUI.FRAMEWORK_PATCH[key]
    local now = state(key)
    if now ~= 'not patched' then return now end
    local file, src = find(key)
    local text, changed = CUI.FrameworkPatch(src, key)
    if not changed then return 'no function' end
    if not SaveResourceFile(RES, backupName(t, file), src, -1) then return 'could not write the backup' end
    if not SaveResourceFile(t.resource, file, text, -1) then return 'could not write ' .. file end
    return 'done'
end

local function uninstall(key)
    local t = CUI.FRAMEWORK_PATCH[key]
    if not there(t.resource) then return 'missing' end
    local file, src = find(key)
    if not src or not CUI.FrameworkPatched(src) then return 'not patched' end
    local text = CUI.FrameworkUnpatch(src)
    if CUI.FrameworkPatched(text) then
        text = LoadResourceFile(RES, backupName(t, file))
        if not text then return 'line was changed and there is no backup, take it out by hand' end
    end
    return SaveResourceFile(t.resource, file, text, -1) and 'done' or 'could not write ' .. file
end

local LABEL = { qb = 'qb-core', esx = 'es_extended' }

RegisterCommand('cui_framework', function(src, args)
    local what = args[1] or 'status'
    local restart = false
    for _, key in ipairs(CUI.FRAMEWORKS) do
        local name = LABEL[key]
        if what == 'install' then
            local r = enabled(key) and install(key) or 'off in Config.Takeover'
            if r == 'done' then restart = true end
            if r ~= 'missing' then say(src, ('%s: %s'):format(name, r == 'done' and 'patched' or r == 'patched' and 'already patched' or r), r == 'done' and '^2' or nil) end
        elseif what == 'uninstall' then
            local r = uninstall(key)
            if r == 'done' then restart = true end
            if r ~= 'missing' then say(src, ('%s: %s'):format(name, r == 'done' and 'back to its own notifications' or r), r == 'done' and '^2' or nil) end
        else
            local s = state(key)
            local colour = (s == 'patched' or s == 'shim' or s == 'missing') and '^2' or '^3'
            if s == 'shim' then s = 'covered by concept_ui esx_notify' elseif s == 'missing' then s = 'not on this server' end
            say(src, ('%s: %s'):format(name, s), colour)
        end
    end

    if CUI.OxLibThere() and (what ~= 'install' or enabled('oxlib')) then
        if what == 'install' then
            local changed, notes = CUI.OxLibInstall()
            for i = 1, #notes do say(src, 'ox_lib: ' .. notes[i], '^3') end
            if changed > 0 then restart = true end
            say(src, changed > 0 and ('ox_lib: patched %d file(s)'):format(changed) or 'ox_lib: already patched', changed > 0 and '^2' or nil)
        elseif what == 'uninstall' then
            local changed = CUI.OxLibRemove()
            if changed > 0 then restart = true end
            say(src, ('ox_lib: took the lines out of %d file(s)'):format(changed), '^2')
        else
            local left = CUI.OxLibUnpatched()
            say(src, #left == 0 and 'ox_lib: patched' or ('ox_lib: not patched (%s)'):format(table.concat(left, ', ')), #left == 0 and '^2' or '^3')
        end
    end

    if what ~= 'install' and what ~= 'uninstall' and what ~= 'status' then
        say(src, 'Use: cui_framework install | status | uninstall', '^3')
    elseif restart then
        say(src, 'Restart the server so the frameworks load the change.', '^2')
    end
end, true)

CreateThread(function()
    Wait(3000)
    local left = {}
    for _, key in ipairs(CUI.FRAMEWORKS) do
        if enabled(key) and state(key) == 'not patched' and GetResourceState(CUI.FRAMEWORK_PATCH[key].resource) == 'started' then
            left[#left + 1] = LABEL[key]
        end
    end
    if #left > 0 then
        say(0, ('%s still show their own notifications. Run "cui_framework install" in the server console, then restart the server. Turn it off per framework in Config.Takeover.')
            :format(table.concat(left, ' and ')), '^3')
    end
end)
