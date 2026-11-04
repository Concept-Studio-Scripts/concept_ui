-- Adds (and removes) the lines that make ox_lib hand its UI to concept_ui. Pure text work, no
-- natives, so it runs in the tests too. server/oxlib.lua reads and writes ox_lib's files with it.
--
-- Each line goes right after a `function lib.name(params)` header, so it works on any ox_lib
-- version that still has these functions. While concept_ui runs, the call goes here; when it
-- stops, ox_lib draws its own UI again.

CUI = CUI or {}

local HELPER = "local function cuiOn() return GetResourceState('concept_ui') == 'started' end -- added by concept_ui (cui_oxlib)\n"

-- {p} = the function's own parameter list
local function ret(export) return 'if cuiOn() then return exports.concept_ui:' .. export .. '({p}) end' end
local function also(export) return 'if cuiOn() then exports.concept_ui:' .. export .. '({p}) end' end

CUI.OXLIB_PATCH = {
    ['notify.lua'] = {
        { 'notify', ret('Notify') },
    },
    ['textui.lua'] = {
        { 'showTextUI', ret('ShowTextUI') },
        { 'hideTextUI', also('HideTextUI') },
        { 'isTextUIOpen', ret('IsTextUIOpen') },
    },
    ['progress.lua'] = {
        { 'progressBar', ret('Progress') },
        { 'progressCircle', ret('ProgressCircle') },
        { 'cancelProgress', 'if cuiOn() and exports.concept_ui:IsProgressActive() then return exports.concept_ui:CancelProgress() end' },
        { 'progressActive', 'if cuiOn() and exports.concept_ui:IsProgressActive() then return true end' },
    },
    ['alert.lua'] = {
        { 'alertDialog', ret('Alert') },
        { 'closeAlertDialog', also('CloseAlert') },
    },
    ['input.lua'] = {
        { 'inputDialog', ret('InputDialog') },
        { 'closeInputDialog', also('CloseInputDialog') },
    },
    ['context.lua'] = {
        -- kept in both, so a menu still opens when concept_ui starts or stops later
        { 'registerContext', 'if cuiOn() then exports.concept_ui:RegisterContext({p}, GetInvokingResource()) end' },
        { 'showContext', ret('ShowContext') },
        { 'hideContext', also('HideContext') },
        { 'getOpenContextMenu', 'if cuiOn() and exports.concept_ui:GetOpenContextMenu() then return exports.concept_ui:GetOpenContextMenu() end' },
    },
    ['skillcheck.lua'] = {
        { 'skillCheck', ret('SkillCheck') },
        { 'cancelSkillCheck', 'if cuiOn() and exports.concept_ui:SkillCheckActive() then return exports.concept_ui:CancelSkillCheck() end' },
        { 'skillCheckActive', 'if cuiOn() and exports.concept_ui:SkillCheckActive() then return true end' },
    },
    ['menu.lua'] = {
        { 'registerMenu', 'if cuiOn() then exports.concept_ui:RegisterMenu({p}, GetInvokingResource()) end' },
        { 'showMenu', ret('ShowMenu') },
        { 'hideMenu', also('HideMenu') },
        { 'setMenuOptions', also('SetMenuOptions') },
        { 'getOpenMenu', 'if cuiOn() and exports.concept_ui:GetOpenMenu() then return exports.concept_ui:GetOpenMenu() end' },
    },
    ['radial.lua'] = {
        -- radial items live only in concept_ui, so ox_lib's own key finds an empty ring and does nothing
        { 'registerRadial', 'if cuiOn() then return exports.concept_ui:RegisterRadial({p}, GetInvokingResource()) end' },
        { 'addRadialItem', 'if cuiOn() then return exports.concept_ui:AddRadialItem({p}, GetInvokingResource()) end' },
        { 'removeRadialItem', ret('RemoveRadialItem') },
        { 'clearRadialItems', ret('ClearRadialItems') },
        { 'hideRadial', also('HideRadial') },
        { 'disableRadial', also('DisableRadial') },
        { 'getCurrentRadialId', 'if cuiOn() then return exports.concept_ui:GetCurrentRadialId() end' },
    },
}

CUI.OXLIB_FILES = {}
for file in pairs(CUI.OXLIB_PATCH) do CUI.OXLIB_FILES[#CUI.OXLIB_FILES + 1] = file end
table.sort(CUI.OXLIB_FILES)

---@param src string
---@return boolean
function CUI.OxLibPatched(src)
    return type(src) == 'string' and src:find('local function cuiOn()', 1, true) ~= nil
end

--- Patch one of ox_lib's resource/interface/client files.
---@param src string the file's text
---@param file string its name, like 'notify.lua'
---@return string text, number added, string[] missing functions this ox_lib version does not have
function CUI.OxLibPatch(src, file)
    local entries = CUI.OXLIB_PATCH[file]
    if not entries or type(src) ~= 'string' or CUI.OxLibPatched(src) then return src, 0, {} end
    local added, missing = 0, {}
    for _, e in ipairs(entries) do
        local fn, template = e[1], e[2]
        local _, stop, params = src:find('function lib%.' .. fn .. '%(([^)]*)%)')
        if stop then
            local line = template:gsub('{p}', function() return params end)
            src = src:sub(1, stop) .. ' ' .. line .. src:sub(stop + 1)
            added = added + 1
        else
            missing[#missing + 1] = fn
        end
    end
    if added > 0 then src = HELPER .. src end
    return src, added, missing
end

--- Take the lines out again (exactly what OxLibPatch added).
---@param src string
---@return string
function CUI.OxLibUnpatch(src)
    if not CUI.OxLibPatched(src) then return src end
    local start = src:find(HELPER, 1, true)
    if start then src = src:sub(1, start - 1) .. src:sub(start + #HELPER) end
    src = src:gsub(' if cuiOn%(%).- end%f[^%w_]', '')
    return src
end

return CUI
