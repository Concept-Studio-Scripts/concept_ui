-- ox_lib hand-over: ox scripts call ox_lib, and ox_lib draws its own UI. `cui_oxlib install`
-- (server console) adds one line to each of ox_lib's UI functions so they come here while
-- concept_ui runs. Works on any ox_lib version; `cui_oxlib remove` takes the lines out again.
-- Config.OxLibAutoPatch adds them by itself on start (again after an ox_lib update).

local DIR = 'resource/interface/client/'

local function oxLibThere()
    local state = GetResourceState('ox_lib')
    return state ~= 'missing' and state ~= 'unknown'
end

local function read(file)
    return LoadResourceFile('ox_lib', DIR .. file)
end

local function write(file, text)
    return SaveResourceFile('ox_lib', DIR .. file, text, -1)
end

--- Files that exist but are not patched yet.
local function unpatched()
    local list = {}
    for _, file in ipairs(CUI.OXLIB_FILES) do
        local src = read(file)
        if src and not CUI.OxLibPatched(src) then list[#list + 1] = file end
    end
    return list
end

local function install()
    local changed, notes = 0, {}
    for _, file in ipairs(unpatched()) do
        local text, added, missing = CUI.OxLibPatch(read(file), file)
        if added > 0 then
            if write(file, text) then changed = changed + 1 else notes[#notes + 1] = file .. ': could not write' end
        end
        if #missing > 0 then notes[#notes + 1] = ('%s: no %s in this ox_lib version'):format(file, table.concat(missing, ', ')) end
    end
    return changed, notes
end

local function remove()
    local changed = 0
    for _, file in ipairs(CUI.OXLIB_FILES) do
        local src = read(file)
        if src and CUI.OxLibPatched(src) and write(file, CUI.OxLibUnpatch(src)) then changed = changed + 1 end
    end
    return changed
end

-- cui_framework install / uninstall / status use the same steps
CUI.OxLibThere, CUI.OxLibInstall, CUI.OxLibRemove, CUI.OxLibUnpatched = oxLibThere, install, remove, unpatched

local function say(msg, colour) print(('%s[concept_ui] %s^0'):format(colour or '^5', msg)) end

RegisterCommand('cui_oxlib', function(src, args)
    if src ~= 0 then return end -- server console only
    if not oxLibThere() then return say('ox_lib is not on this server.', '^3') end
    local what = args[1] or 'status'
    local version = GetResourceMetadata('ox_lib', 'version', 0) or '?'
    if what == 'install' then
        local changed, notes = install()
        for i = 1, #notes do say(notes[i], '^3') end
        if changed > 0 then
            say(('ox_lib %s: patched %d file(s). Restart the server to use it.'):format(version, changed), '^2')
        else
            say('ox_lib already hands its UI to concept_ui.')
        end
    elseif what == 'remove' then
        say(('Removed the concept_ui lines from %d ox_lib file(s). Restart the server to go back.'):format(remove()), '^2')
    else
        local left = unpatched()
        if #left == 0 then
            say(('ox_lib %s hands its UI to concept_ui.'):format(version), '^2')
        else
            say(('ox_lib %s still draws its own UI (%s). Run "cui_oxlib install".'):format(version, table.concat(left, ', ')), '^3')
        end
    end
end, true)

local function onStart()
    if not oxLibThere() then return end
    local left = unpatched()
    if #left == 0 then return end
    if Config.OxLibAutoPatch then
        local changed, notes = install()
        for i = 1, #notes do say(notes[i], '^3') end
        if changed > 0 then say(('Patched ox_lib so its UI comes here (%d file(s)). Restart the server once to use it.'):format(changed), '^2') end
    elseif Config.OxLibHint ~= false and not (type(Config.Takeover) == 'table' and Config.Takeover.oxlib == false) then
        say(('ox_lib still draws its own UI for ox scripts (%s). Run "cui_oxlib install" in the server console to send it here, or set Config.OxLibAutoPatch = true. Config.OxLibHint = false hides this.')
            :format(table.concat(left, ', ')), '^3')
    end
end

CreateThread(onStart)

AddEventHandler('onResourceStart', function(name)
    if name == 'ox_lib' then onStart() end
end)
