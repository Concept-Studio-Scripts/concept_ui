-- List menu: the keyboard menu from ox_lib's registerMenu / showMenu (arrows, Enter, Backspace).
-- The player keeps walking while it is open unless the menu sets disableInput = true.

local menus = {}
local open = nil -- the open menu table
local blocking = false -- the key loop in ShowMenu runs

-- weapons, melee, phone arrows, pause and frontend back: the menu owns those keys while open
local BLOCKED = { 24, 25, 37, 140, 141, 142, 143, 257, 263, 264, 172, 173, 174, 175, 176, 177, 194, 199, 200, 202, 322 }

local function text(v, max)
    if v == nil then return nil end
    return CUI.Cut(v, max or 200)
end

local function pageOption(o)
    if type(o) ~= 'table' then return { label = text(o, 120) or '' } end
    local values
    if type(o.values) == 'table' then
        values = {}
        for i = 1, math.min(#o.values, 100) do
            local v = o.values[i]
            if type(v) == 'table' then
                values[i] = { label = text(v.label, 80) or '', description = text(v.description, 300) }
            else
                values[i] = { label = text(v, 80) or '' }
            end
        end
    end
    local checked = nil
    if type(o.checked) == 'boolean' then checked = o.checked end
    local icon = o.icon
    if type(icon) == 'table' then icon = icon[2] end
    return {
        label = text(o.label, 120) or '',
        description = text(o.description, 300),
        icon = type(icon) == 'string' and icon:sub(1, 64) or nil,
        iconColor = type(o.iconColor) == 'string' and o.iconColor or nil,
        progress = tonumber(o.progress),
        colorScheme = type(o.colorScheme) == 'string' and o.colorScheme or nil,
        values = values,
        defaultIndex = tonumber(o.defaultIndex),
        checked = checked, -- false must stay false: it marks an unticked checkbox
    }
end

--- RegisterMenu({ id, title, options, position, canClose, disableInput, onClose, onSelected, onSideScroll, onCheck }, cb)
--- cb(selected, scrollIndex, args, checked) runs on Enter.
local function RegisterMenu(data, cb, owner)
    if type(data) ~= 'table' or not data.id then error('RegisterMenu needs a table with an id', 2) end
    if type(data.options) ~= 'table' then error(('menu "%s" has no options'):format(tostring(data.id)), 2) end
    data.cb = cb or data.cb
    data.__resource = type(owner) == 'string' and owner or GetInvokingResource() or GetCurrentResourceName()
    menus[data.id] = data
end
exports('RegisterMenu', RegisterMenu)

local function close()
    if not open then return nil end
    local menu = open
    open = nil
    CUI.Unfocus('menu')
    CUI.Send({ action = 'menu', show = false })
    return menu
end

--- ShowMenu(id, startIndex)
local function ShowMenu(id, startIndex)
    local menu = menus[id]
    if not menu then
        CUI.Log.warn('no list menu with id "%s"', tostring(id))
        return
    end
    if #menu.options == 0 then return end
    open = menu

    local options = {}
    for i = 1, math.min(#menu.options, 200) do options[i] = pageOption(menu.options[i]) end

    CUI.Focus('menu', false, menu.disableInput ~= true)
    CUI.Send({
        action = 'menu',
        show = true,
        id = menu.id,
        title = text(menu.title, 80) or '',
        position = CUI.Place('menu', menu.position, CUI.GetLayout().menu),
        canClose = menu.canClose ~= false,
        options = options,
        start = math.max(1, math.min(#options, math.floor(tonumber(startIndex) or 1))),
    })

    -- a menu opened from another menu's callback finds the loop still running
    if blocking then return end
    blocking = true
    CreateThread(function()
        while open do
            DisablePlayerFiring(PlayerId(), true)
            for i = 1, #BLOCKED do DisableControlAction(0, BLOCKED[i], true) end
            Wait(0)
        end
        blocking = false
    end)
end
exports('ShowMenu', ShowMenu)

--- HideMenu(runOnClose)
exports('HideMenu', function(runOnClose)
    local menu = close()
    if menu and runOnClose and menu.onClose then CUI.SafeCall(menu.onClose) end
end)

exports('GetOpenMenu', function() return open and open.id end)

--- SetMenuOptions(id, options) replaces all options; SetMenuOptions(id, option, index) replaces one.
exports('SetMenuOptions', function(id, options, index)
    local menu = menus[id]
    if not menu or type(options) ~= 'table' then return end
    if index then menu.options[index] = options else menu.options = options end
end)

-- NUI callbacks

local function current(data)
    if not open or data.id ~= open.id then return nil end
    local index = math.floor(tonumber(data.index) or 0)
    local option = open.options[index]
    if not option then return nil end
    return open, index, option
end

local function argsOf(option)
    return type(option) == 'table' and option.args or nil
end

RegisterNUICallback('menuSelect', function(data, cb)
    cb({})
    local menu, index, option = current(data)
    if not menu then return end
    if type(option) ~= 'table' or option.close ~= false then close() end
    if menu.cb then CUI.SafeCall(menu.cb, index, tonumber(data.scroll), argsOf(option), data.checked) end
end)

RegisterNUICallback('menuMove', function(data, cb)
    cb({})
    local menu, index, option = current(data)
    if not menu or not menu.onSelected then return end
    -- ox_lib passes the scroll index or the checkbox state, and marks which one in args
    local args = {}
    if type(argsOf(option)) == 'table' then for k, v in pairs(option.args) do args[k] = v end end
    local second
    if data.scroll ~= nil then second = tonumber(data.scroll); args.isScroll = true
    elseif data.checked ~= nil then second = data.checked == true; args.isCheck = true end
    CUI.SafeCall(menu.onSelected, index, second, args)
end)

RegisterNUICallback('menuScroll', function(data, cb)
    cb({})
    local menu, index, option = current(data)
    if menu and menu.onSideScroll then CUI.SafeCall(menu.onSideScroll, index, tonumber(data.scroll), argsOf(option)) end
end)

RegisterNUICallback('menuCheck', function(data, cb)
    cb({})
    local menu, index, option = current(data)
    if menu and menu.onCheck then CUI.SafeCall(menu.onCheck, index, data.checked == true, argsOf(option)) end
end)

RegisterNUICallback('menuClose', function(data, cb)
    cb({})
    if not open or data.id ~= open.id or open.canClose == false then return end
    local menu = close()
    local key = (data.key == 'Escape' or data.key == 'Backspace') and data.key or nil
    if menu and menu.onClose then CUI.SafeCall(menu.onClose, key) end
end)

-- Menus registered by a resource go away with it.
AddEventHandler('onResourceStop', function(name)
    for id, menu in pairs(menus) do
        if menu.__resource == name then
            if open == menu then close() end
            menus[id] = nil
        end
    end
end)
