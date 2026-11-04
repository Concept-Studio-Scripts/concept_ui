-- lua test/framework_spec.lua (run from the resource root)
-- The qb-core / es_extended patcher on stand-ins shaped like the real functions. Patched text
-- must compile, a second patch must change nothing, and removing the line must give back the
-- exact original.
local CUI = dofile('shared/framework_patch.lua')

local failed = 0
local function eq(got, want, what)
    if got ~= want then
        failed = failed + 1
        print(('FAIL %s: got %s, want %s'):format(what, tostring(got), tostring(want)))
    end
end

local FILES = {
    qb = 'QBCore = { Functions = {} }\nfunction QBCore.Functions.Notify(text, texttype, length, icon)\n    SendNUIMessage({ text = text })\nend\nfunction QBCore.Functions.Progressbar(name, endTime)\nend\n',
    esx = 'ESX = {}\nfunction ESX.ShowNotification(message, notifyType, length, title, position)\n\treturn IsResourceFound("esx_notify") and exports["esx_notify"]:Notify(notifyType or "info", length or 5000, message, title, position)\nend\nRegisterNetEvent("esx:showNotification", ESX.ShowNotification)\n',
}

for key, src in pairs(FILES) do
    eq(CUI.FrameworkHasFn(src, key), true, key .. ' function found')
    local patched, changed = CUI.FrameworkPatch(src, key)
    eq(changed, true, key .. ' patched')
    eq(CUI.FrameworkPatched(patched), true, key .. ' marked as patched')
    eq(load(patched) ~= nil, true, key .. ' still compiles')
    eq(select(2, patched:gsub('\n', '')), select(2, src:gsub('\n', '')), key .. ' same number of lines')
    local again, changedAgain = CUI.FrameworkPatch(patched, key)
    eq(changedAgain, false, key .. ' not patched twice')
    eq(again, patched, key .. ' unchanged by a second patch')
    eq(CUI.FrameworkUnpatch(patched), src, key .. ' unpatch gives back the original')
end

local qb = CUI.FrameworkPatch(FILES.qb, 'qb')
eq(qb:find("exports.concept_ui:NotifyQB(text, texttype, length, icon) end", 1, true) ~= nil, true, 'qb forwards its own parameters')
eq(CUI.FrameworkPatch('function QBCore.Functions.Other() end', 'qb'), 'function QBCore.Functions.Other() end', 'no function, no change')
eq(CUI.FrameworkHandEdited('function ESX.ShowNotification(m) return exports.concept_ui:Notify(m) end'), true, 'hand edit seen')

-- the real framework files, when given: lua test/framework_spec.lua qb=path esx=path
for i = 1, #arg do
    local key, path = arg[i]:match('^(%w+)=(.+)$')
    local f = assert(io.open(path, 'rb'))
    local src = f:read('a')
    f:close()
    local patched, changed = CUI.FrameworkPatch(src, key)
    eq(changed, true, path .. ' patched')
    -- FiveM's Lua has extras (backtick hashes, +=) that plain Lua can't read; check only files it can
    if load(src) then eq(load(patched) ~= nil, true, path .. ' still compiles') end
    eq(CUI.FrameworkUnpatch(patched), src, path .. ' unpatch gives back the original')
end

if failed > 0 then
    print(failed .. ' failed')
    os.exit(1)
end
print('framework_spec: all passed')
