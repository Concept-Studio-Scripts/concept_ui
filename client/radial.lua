-- Radial menu: the ring from ox_lib's addRadialItem / registerRadial. Scripts add items to the
-- global ring (or to a submenu); the player opens it with Config.Radial.key.

local items = {}      -- the global ring
local subMenus = {}   -- id -> { id, items, __resource }
local history = {}    -- submenus walked into: { id = parent id or false }
local current = nil   -- open submenu id, nil = the global ring
local isOpen = false
local disabled = false

local cfg = Config.Radial or {}

local function owner(given)
    return type(given) == 'string' and given or GetInvokingResource() or GetCurrentResourceName()
end

local function listOf(menuId)
    if menuId then return subMenus[menuId] and subMenus[menuId].items end
    return items
end

local function pageItems(list)
    local out = {}
    for i = 1, math.min(#list, 64) do
        local it = list[i]
        local icon = it.icon
        if type(icon) == 'table' then icon = icon[2] end
        out[i] = {
            label = CUI.Cut(it.label or '', 40),
            icon = type(icon) == 'string' and icon:sub(1, 64) or nil,
            iconColor = type(it.iconColor) == 'string' and it.iconColor or nil,
            menu = it.menu ~= nil,
        }
    end
    return out
end

local function render()
    local list = listOf(current) or {}
    -- the page has the keyboard while the ring is open, so it watches the radial key itself
    CUI.Send({ action = 'radial', show = true, items = pageItems(list), sub = current ~= nil, key = cfg.key or 'z', hold = cfg.hold == true })
end

local function hide()
    if not isOpen then return end
    isOpen = false
    current = nil
    history = {}
    CUI.Unfocus('radial')
    CUI.Send({ action = 'radial', show = false })
end

local function refresh()
    if not isOpen then return end
    if current and not subMenus[current] then current = nil; history = {} end
    if #(listOf(current) or {}) == 0 then return hide() end
    render()
end

--- AddRadialItem(item | { item, ... }, parentMenuId): items need an id; the same id replaces the old one.
local function AddRadialItem(list, parentMenuId, resource)
    local target = listOf(parentMenuId)
    if not target then
        CUI.Log.warn('no radial submenu with id "%s"', tostring(parentMenuId))
        return
    end
    if type(list) ~= 'table' then return end
    if list.id or list.label then list = { list } end
    local res = owner(resource)
    for i = 1, #list do
        local item = list[i]
        if type(item) == 'table' then
            item.__resource = res
            local replaced = false
            for j = 1, #target do
                if item.id ~= nil and target[j].id == item.id then target[j] = item; replaced = true; break end
            end
            if not replaced then target[#target + 1] = item end
        end
    end
    refresh()
end
exports('AddRadialItem', AddRadialItem)

exports('RemoveRadialItem', function(id, parentMenuId)
    local target = listOf(parentMenuId)
    if not target then return end
    for i = #target, 1, -1 do
        if target[i].id == id then table.remove(target, i) end
    end
    refresh()
end)

exports('ClearRadialItems', function()
    items = {}
    if not current then refresh() end
end)

--- RegisterRadial({ id, items }): a submenu that an item opens with menu = id.
exports('RegisterRadial', function(radial, resource)
    if type(radial) ~= 'table' or not radial.id then return end
    radial.items = type(radial.items) == 'table' and radial.items or {}
    radial.__resource = owner(resource)
    subMenus[radial.id] = radial
    if current == radial.id then refresh() end
end)

exports('HideRadial', hide)
exports('GetCurrentRadialId', function() return current end)
exports('IsRadialOpen', function() return isOpen end)

exports('DisableRadial', function(state)
    disabled = state == true
    if disabled then hide() end
end)

local function open()
    if disabled or isOpen or #items == 0 then return end
    if IsPauseMenuActive() or IsNuiFocused() or CUI.IsHidden() then return end
    isOpen = true
    current = nil
    history = {}
    render()
    CUI.Focus('radial', true)
    SetCursorLocation(0.5, 0.5)
    CreateThread(function()
        while isOpen do
            DisablePlayerFiring(PlayerId(), true)
            DisableControlAction(0, 1, true)   -- look
            DisableControlAction(0, 2, true)
            DisableControlAction(0, 142, true) -- melee
            DisableControlAction(2, 199, true) -- pause
            DisableControlAction(2, 200, true)
            Wait(0)
        end
    end)
end

if cfg.enabled ~= false then
    RegisterCommand('+cui_radial', function()
        if isOpen and not cfg.hold then return hide() end
        open()
    end, false)
    RegisterCommand('-cui_radial', function() end, false)
    RegisterKeyMapping('+cui_radial', CUI.Text.radialKey or 'Radial menu', 'keyboard', cfg.key or 'z')
end

-- NUI callbacks

RegisterNUICallback('radialClick', function(data, cb)
    cb({})
    if not isOpen then return end
    local list = listOf(current) or {}
    local index = math.floor(tonumber(data.index) or 0)
    local item = list[index]
    if not item then return end
    local fromMenu = current
    local res = (current and subMenus[current] and subMenus[current].__resource) or item.__resource

    if item.menu and subMenus[item.menu] then
        history[#history + 1] = { id = current or false }
        current = item.menu
        render()
    elseif not item.keepOpen then
        hide()
    end

    local onSelect = item.onSelect
    if type(onSelect) == 'string' then
        -- ox_lib style: the name of an export in the resource that added the item
        CreateThread(function()
            local ok, err = pcall(function() exports[res][onSelect](0, fromMenu, index) end)
            if not ok then CUI.Log.error('radial export %s:%s failed: %s', res, onSelect, err) end
        end)
    elseif onSelect then
        CUI.SafeCall(onSelect, fromMenu, index)
    end
end)

RegisterNUICallback('radialBack', function(_, cb)
    cb({})
    if not isOpen then return end
    local last = table.remove(history)
    if not last then return hide() end
    current = last.id or nil
    render()
end)

RegisterNUICallback('radialClose', function(_, cb)
    cb({})
    hide()
end)

-- Items and submenus added by a resource go away with it.
AddEventHandler('onResourceStop', function(name)
    for i = #items, 1, -1 do
        if items[i].__resource == name then table.remove(items, i) end
    end
    for id, sub in pairs(subMenus) do
        if sub.__resource == name then
            subMenus[id] = nil
        else
            -- its items in another script's submenu go too
            for i = #sub.items, 1, -1 do
                if sub.items[i].__resource == name then table.remove(sub.items, i) end
            end
        end
    end
    refresh()
end)
