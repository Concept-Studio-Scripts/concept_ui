-- Adds (and removes) the one line that makes qb-core and es_extended show their notifications
-- with concept_ui. Pure text work, no natives, so the tests can run it. server/framework.lua
-- reads and writes the framework files with it.
--
-- The line goes right after the function header, on the same line, so line numbers in error
-- messages stay the same. While concept_ui runs, the call goes here; when it stops, the
-- framework shows its own notification again.

CUI = CUI or {}

local MARK = '--[[concept_ui]]'

CUI.FRAMEWORK_PATCH = {
    qb = {
        resource = 'qb-core',
        files = { 'client/functions.lua' },
        fn = 'QBCore.Functions.Notify',
        export = 'NotifyQB',
    },
    esx = {
        resource = 'es_extended',
        -- newer es_extended keeps it in a module, older builds in client/functions.lua
        files = { 'client/modules/ui/notifications.lua', 'client/functions.lua' },
        fn = 'ESX.ShowNotification',
        export = 'NotifyESX',
    },
}
CUI.FRAMEWORKS = { 'qb', 'esx' }

local function header(fn)
    return 'function ' .. fn:gsub('%.', '%%.') .. '%(([^)]*)%)'
end

local function line(t, params)
    return (" %s if GetResourceState('concept_ui') == 'started' then return exports.concept_ui:%s(%s) end")
        :format(MARK, t.export, params)
end

---@return boolean
function CUI.FrameworkPatched(src)
    return type(src) == 'string' and src:find(MARK, 1, true) ~= nil
end

--- True when the file has the function at all.
function CUI.FrameworkHasFn(src, key)
    return type(src) == 'string' and src:find(header(CUI.FRAMEWORK_PATCH[key].fn)) ~= nil
end

--- Someone already sends it to concept_ui by hand (an older copy-paste edit).
function CUI.FrameworkHandEdited(src)
    return type(src) == 'string' and not CUI.FrameworkPatched(src) and src:find('exports.concept_ui:', 1, true) ~= nil
end

---@param src string the file's text
---@param key 'qb'|'esx'
---@return string text, boolean changed
function CUI.FrameworkPatch(src, key)
    local t = CUI.FRAMEWORK_PATCH[key]
    if not t or type(src) ~= 'string' or CUI.FrameworkPatched(src) then return src, false end
    local _, stop, params = src:find(header(t.fn))
    if not stop then return src, false end
    return src:sub(1, stop) .. line(t, params) .. src:sub(stop + 1), true
end

--- Take the line out again (exactly what FrameworkPatch added).
---@return string
function CUI.FrameworkUnpatch(src)
    if not CUI.FrameworkPatched(src) then return src end
    for _, key in ipairs(CUI.FRAMEWORKS) do
        local t = CUI.FRAMEWORK_PATCH[key]
        local _, _, params = src:find(header(t.fn))
        if params then
            local added = line(t, params)
            local start = src:find(added, 1, true)
            if start then return src:sub(1, start - 1) .. src:sub(start + #added) end
        end
    end
    return src
end

return CUI
