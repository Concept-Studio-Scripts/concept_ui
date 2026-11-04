-- lua test/oxlib_spec.lua (run from the resource root)
-- The ox_lib patcher on small stand-ins for ox_lib's files: one-line functions, a parameter
-- that starts with "end", a function this "version" does not have. Patched text must compile,
-- and removing the lines must give back the exact original.
local CUI = dofile('shared/oxlib_patch.lua')

local failed = 0
local function eq(got, want, what)
    if got ~= want then
        failed = failed + 1
        print(('FAIL %s: got %s, want %s'):format(what, tostring(got), tostring(want)))
    end
end

local FILES = {
    ['notify.lua'] = '--[[ licence ]]\nlocal settings = {}\nfunction lib.notify(data)\n    SendNUIMessage({ data = data })\nend\nRegisterNetEvent("ox_lib:notify", lib.notify)\n',
    ['context.lua'] = 'local open\nfunction lib.showContext(id)\n    open = id\nend\nfunction lib.registerContext(context)\nend\nfunction lib.getOpenContextMenu() return open end\nfunction lib.hideContext(onExit) open = nil end\n',
    ['progress.lua'] = 'function lib.progressBar(data, endTime)\n    return endTime\nend\nfunction lib.progressCircle(data)\nend\nfunction lib.cancelProgress()\nend\n',
    ['radial.lua'] = 'local items = {}\nfunction lib.addRadialItem(items, parentMenuId)\nend\nfunction lib.getCurrentRadialId()\n    return nil\nend\n',
}

lib = {}
for file, src in pairs(FILES) do
    local patched, added, missing = CUI.OxLibPatch(src, file)
    eq(CUI.OxLibPatched(patched), true, file .. ' marked as patched')
    eq(added > 0, true, file .. ' got lines')
    eq(load(patched) ~= nil, true, file .. ' still compiles')
    local again, addedAgain = CUI.OxLibPatch(patched, file)
    eq(addedAgain, 0, file .. ' is not patched twice')
    eq(again, patched, file .. ' unchanged by a second patch')
    eq(CUI.OxLibUnpatch(patched), src, file .. ' unpatch gives back the original')
    if file == 'progress.lua' then
        eq(#missing, 1, 'progress: progressActive missing in this version')
        eq(missing[1], 'progressActive', 'progress: missing name')
        eq(patched:find('exports.concept_ui:Progress(data, endTime)', 1, true) ~= nil, true, 'own parameter list is forwarded')
    end
end

local ctx = CUI.OxLibPatch(FILES['context.lua'], 'context.lua')
eq(ctx:find('function lib.getOpenContextMenu() if cuiOn()', 1, true) ~= nil, true, 'one-line function patched in place')
eq(ctx:find('RegisterContext(context, GetInvokingResource())', 1, true) ~= nil, true, 'owner passed for context menus')
eq(select(2, CUI.OxLibPatch('x', 'unknown.lua')), 0, 'unknown file left alone')
eq(CUI.OxLibUnpatch('plain'), 'plain', 'unpatch of a plain file')

-- every file in the table has entries
for _, file in ipairs(CUI.OXLIB_FILES) do eq(#CUI.OXLIB_PATCH[file] > 0, true, file .. ' has entries') end

-- optional: a real ox_lib folder (OXLIB=path/to/ox_lib/resource/interface/client lua test/oxlib_spec.lua)
local real = os.getenv('OXLIB')
if real then
    for _, file in ipairs(CUI.OXLIB_FILES) do
        local f = io.open(real .. '/' .. file, 'rb')
        if f then
            local src = f:read('a')
            f:close()
            if not CUI.OxLibPatched(src) then
                local patched, added, missing = CUI.OxLibPatch(src, file)
                eq(#missing, 0, 'real ' .. file .. ' has every function (' .. table.concat(missing, ',') .. ')')
                eq(added, #CUI.OXLIB_PATCH[file], 'real ' .. file .. ' fully patched')
                eq(CUI.OxLibUnpatch(patched), src, 'real ' .. file .. ' round trip')
            end
        end
    end
end

if failed > 0 then
    print(failed .. ' failed')
    os.exit(1)
end
print('oxlib_spec: all passed')
