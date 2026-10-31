-- Context menu. Same shape as ox_lib's registerContext / showContext.

local menus = {}
local openId = nil

local function text(v, max)
    if v == nil then return nil end
    return tostring(v):sub(1, max or 200)
end

local function metadataList(md)
    if type(md) ~= 'table' then return nil end
    local out = {}
    if md[1] ~= nil then
        for i = 1, math.min(#md, 12) do
            local m = md[i]
            if type(m) == 'table' then
                out[#out + 1] = { label = text(m.label, 60), value = text(m.value, 120) }
            else
                out[#out + 1] = { value = text(m, 120) }
            end
        end
    else
        for k, v in pairs(md) do
            if #out >= 12 then break end
            out[#out + 1] = { label = text(k, 60), value = text(v, 120) }
        end
    end
    return out
end

-- ox_lib allows options as an array or as a { [title] = option } map
local function optionList(options)
    if type(options) ~= 'table' then return {} end
    if options[1] ~= nil then return options end
    local list = {}
    for title, opt in pairs(options) do
        if type(opt) == 'table' then
            opt.title = opt.title or title
            list[#list + 1] = opt
        end
    end
    table.sort(list, function(a, b) return tostring(a.title) < tostring(b.title) end)
    return list
end

local function register(menu, owner)
    if type(menu) ~= 'table' or not menu.id then return end
    menu.options = optionList(menu.options)
    -- remember who registered it, so the menu goes away when that resource stops
    menu.__resource = owner
    menus[menu.id] = menu
end

--- RegisterContext(menu) or RegisterContext({ menu, menu, ... }). owner: the resource it belongs to
--- (ox_lib passes the script that called it; defaults to the caller).
local function RegisterContext(data, owner)
    if type(data) ~= 'table' then return end
    owner = type(owner) == 'string' and owner or GetInvokingResource() or GetCurrentResourceName()
    if data.id then
        register(data, owner)
    else
        for i = 1, #data do register(data[i], owner) end
    end
end
exports('RegisterContext', RegisterContext)

local function display(id)
    local menu = menus[id]
    if not menu then
        print(('^3[concept_ui] no context menu with id "%s"^0'):format(tostring(id)))
        return
    end
    local opts = {}
    for i, o in ipairs(menu.options) do
        opts[i] = {
            title = text(o.title, 120),
            description = text(o.description, 400),
            icon = type(o.icon) == 'string' and o.icon:sub(1, 64) or nil,
            iconColor = type(o.iconColor) == 'string' and o.iconColor or nil,
            disabled = o.disabled == true,
            readOnly = o.readOnly == true,
            arrow = o.arrow == true or o.menu ~= nil,
            progress = tonumber(o.progress),
            colorScheme = type(o.colorScheme) == 'string' and o.colorScheme or nil,
            image = type(o.image) == 'string' and (o.image:match('^https?://') or o.image:match('^nui://')) and o.image:sub(1, 300) or nil,
            metadata = metadataList(o.metadata),
        }
    end
    openId = id
    CUI.Focus('context', true)
    CUI.Send({
        action = 'context',
        show = true,
        id = id,
        title = text(menu.title, 80),
        canBack = menu.menu ~= nil,
        canClose = menu.canClose ~= false,
        options = opts,
    })
end

local function hide(runExit)
    if not openId then return end
    local menu = menus[openId]
    openId = nil
    CUI.Unfocus('context')
    CUI.Send({ action = 'context', show = false })
    if runExit and menu and menu.onExit then CUI.SafeCall(menu.onExit) end
end

exports('ShowContext', display)
exports('HideContext', function(runExit) hide(runExit) end)
exports('GetOpenContextMenu', function() return openId end)

RegisterNUICallback('contextSelect', function(data, cb)
    cb({})
    local menu = menus[openId]
    if not menu or data.id ~= openId then return end
    local o = menu.options[tonumber(data.index) or 0]
    if not o or o.disabled or o.readOnly then return end

    if o.menu then
        display(o.menu)
    elseif not o.keepOpen then
        hide(false)
    end
    if o.onSelect then CUI.SafeCall(o.onSelect, o.args) end
    if o.event then TriggerEvent(o.event, o.args) end
    if o.serverEvent then TriggerServerEvent(o.serverEvent, o.args) end
end)

RegisterNUICallback('contextBack', function(data, cb)
    cb({})
    local menu = menus[openId]
    if not menu or data.id ~= openId or not menu.menu then return end
    if menu.onBack then CUI.SafeCall(menu.onBack) end
    display(menu.menu)
end)

RegisterNUICallback('contextClose', function(data, cb)
    cb({})
    local menu = menus[openId]
    if not menu or data.id ~= openId or menu.canClose == false then return end
    hide(true)
end)

-- Menus registered by a resource go away with it.
AddEventHandler('onResourceStop', function(name)
    for id, menu in pairs(menus) do
        if menu.__resource == name then
            if openId == id then hide(false) end
            menus[id] = nil
        end
    end
end)

