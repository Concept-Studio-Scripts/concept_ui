-- One line in the server console at start, so a support question can begin with it:
--   [concept_ui] 1.0.0 | bridge: 1.1.1 | framework: qbx_core | chat: concept_chat | ox_lib: 3.39.0 (patched) | concept_hud: yes
-- With Config.Debug it also says what is missing and what that means.

local RES = GetCurrentResourceName()

local function started(name) return GetResourceState(name) == 'started' end

local function version(name)
    return GetResourceMetadata(name, 'version', 0) or '?'
end

-- the framework concept_bridge found
local function framework()
    local ok, name = pcall(function() return exports.concept_bridge:Framework().GetFrameworkName() end)
    if ok and type(name) == 'string' and name ~= '' then return name end
    return 'none (standalone)'
end

local function chat()
    if started('concept_chat') then return 'concept_chat' end
    if started('chat') then
        return GetResourceMetadata('chat', 'concept_chat', 0) == 'yes' and 'concept_chat' or 'default chat'
    end
    return 'none'
end

local function oxlib()
    if not started('ox_lib') then return 'no' end
    local raw = LoadResourceFile('ox_lib', 'resource/interface/client/notify.lua') or ''
    local patched = CUI.OxLibPatched(raw)
    return ('%s%s'):format(version('ox_lib'), patched and ' (patched)' or '')
end

--- The same facts as a table, for the self-test report.
function CUI.ServerInfo()
    return {
        version = version(RES),
        bridge = started('concept_bridge') and version('concept_bridge') or 'not running',
        framework = framework(),
        chat = chat(),
        oxlib = oxlib(),
        hud = started('concept_hud') and 'yes' or 'no',
    }
end

CreateThread(function()
    -- let the other resources in server.cfg start first
    Wait(2000)
    local hud = started('concept_hud')
    local bridge = started('concept_bridge') and version('concept_bridge') or 'not running'
    CUI.Log.always('%s | bridge: %s | framework: %s | chat: %s | ox_lib: %s | concept_hud: %s',
        version(RES), bridge, framework(), chat(), oxlib(), hud and 'yes' or 'no')

    if chat() == 'none' then
        CUI.Log.debug('no chat running. That is fine, /cuidemo just skips its chat step.')
    end
    if not hud then
        CUI.Log.debug('concept_hud not running, using Config.Layout as it is.')
    end
    if Config.OxLibAutoPatch and not started('ox_lib') then
        CUI.Log.warn('Config.OxLibAutoPatch is on but ox_lib is not running. Start ox_lib before concept_ui, or turn it off.')
    end
end)