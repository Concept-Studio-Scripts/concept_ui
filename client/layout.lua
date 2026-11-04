-- Layout and visibility: where each part sits, and when the passive parts
-- (chat, notifications, prompt, progress) are hidden.

local HUD = 'concept_hud'

local overrides = {}      -- set at runtime through SetLayout
local hiddenReasons = {}  -- SetHidden(true, reason) from other resources
local hidden = false      -- what the page currently shows
local layout = nil

local function hudRunning()
    return GetResourceState(HUD) == 'started'
end

local function resolve()
    layout = CUI.ResolveLayout(Config.Layout, Config.HudLayout, hudRunning(), overrides)
end

--- The layout in use (Config.Layout, the HUD layout while concept_hud runs, runtime changes).
---@return table
function CUI.GetLayout()
    if not layout then resolve() end
    return layout
end

local function relayout()
    resolve()
    CUI.Send({ action = 'layout', layout = layout })
end

--- Move parts at runtime, e.g. SetLayout({ notify = 'top-left', chat = 'bottom-left' }).
--- A part set to false goes back to config.lua.
---@param changes table
exports('SetLayout', function(changes)
    if type(changes) ~= 'table' then return end
    for part, value in pairs(changes) do
        if value == false then
            overrides[part] = nil
        else
            -- CUI.Place errors on an unknown part name, which tells the caller about a typo
            overrides[part] = CUI.Place(part, value)
        end
    end
    relayout()
end)

exports('GetLayout', function()
    return CUI.GetLayout()
end)

-- Visibility -----------------------------------------------------------------

local function hudBlocked()
    if not Config.FollowHud or not hudRunning() then return false end
    local ok, blocked = pcall(function() return exports[HUD]:IsBlocked() end)
    return ok and blocked == true
end

--- Whether the passive parts are hidden right now.
---@return boolean
function CUI.IsHidden()
    return hidden
end

local function refreshHidden()
    local h = next(hiddenReasons) ~= nil
        or (Config.HideOnPause ~= false and IsPauseMenuActive())
        or hudBlocked()
    if h == hidden then return end
    hidden = h
    CUI.Send({ action = 'hidden', hidden = h })
    TriggerEvent('concept_ui:hiddenChanged', h)
end

--- Hide the chat, notifications, prompt and progress (dialogs and menus stay usable).
--- Hides stack per resource and reason; show again with the same reason.
---@param state boolean
---@param reason string|nil
exports('SetHidden', function(state, reason)
    local key = ('%s:%s'):format(GetInvokingResource() or GetCurrentResourceName(), tostring(reason or 'default'))
    hiddenReasons[key] = state and true or nil
    refreshHidden()
end)

exports('IsHidden', function()
    return hidden
end)

-- A resource that hid the UI and then stopped must not leave it hidden.
AddEventHandler('onClientResourceStop', function(name)
    local prefix = name .. ':'
    for key in pairs(hiddenReasons) do
        if key:sub(1, #prefix) == prefix then hiddenReasons[key] = nil end
    end
    if name == HUD then relayout() end
    refreshHidden()
end)

AddEventHandler('onClientResourceStart', function(name)
    if name == HUD then relayout() end
end)

-- Pause menu and HUD blocks have no events, so check them a few times a second.
CreateThread(function()
    while true do
        refreshHidden()
        Wait(250)
    end
end)
