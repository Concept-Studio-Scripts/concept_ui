-- Says so in the console when ox_lib still draws its own UI, so ox scripts skip concept_ui.
-- The fix is the drop-in in extras/ox_lib (or the lines in the README for other versions).

local FILES = { 'notify', 'textui', 'progress', 'alert', 'context', 'skillcheck', 'input' }
local DROP_IN_VERSION = '3.39.0'

local function check()
    if Config.OxLibHint == false then return end
    local state = GetResourceState('ox_lib')
    if state == 'missing' or state == 'unknown' then return end

    local plain = {}
    for i = 1, #FILES do
        local src = LoadResourceFile('ox_lib', ('resource/interface/client/%s.lua'):format(FILES[i]))
        if src and not src:find('concept_ui', 1, true) then plain[#plain + 1] = FILES[i] .. '.lua' end
    end
    if #plain == 0 then return end

    local version = GetResourceMetadata('ox_lib', 'version', 0) or '?'
    local how = version == DROP_IN_VERSION
        and 'Copy concept_ui/extras/ox_lib over your ox_lib folder'
        or ('The files in concept_ui/extras/ox_lib are for ox_lib %s, so add the lines from the README by hand'):format(DROP_IN_VERSION)
    print(('^3[concept_ui] ox_lib %s still draws its own UI for ox scripts (%s). %s to send it here. Config.OxLibHint = false hides this.^0')
        :format(version, table.concat(plain, ', '), how))
end

CreateThread(check)

AddEventHandler('onResourceStart', function(name)
    if name == 'ox_lib' then check() end
end)
