-- NUI bridge: message queue until the page is ready, the config push, focus owners
-- and a safe way to run callbacks that come from other resources.

local nuiReady = false
local pending = {}

--- Send a message to the page. Messages sent before the page is ready are queued.
---@param msg table
function CUI.Send(msg)
    if nuiReady then
        SendNUIMessage(msg)
    else
        pending[#pending + 1] = msg
    end
end

--- Everything the page needs from config.lua (plus the resolved layout).
function CUI.PushConfig()
    local chat = Config.Chat or {}
    CUI.Send({
        action = 'config',
        accent = Config.Accent,
        colors = Config.Colors,
        maxVisible = Config.MaxVisible,
        stack = Config.Stack ~= false,
        scale = Config.Scale or 1.0,
        layout = CUI.GetLayout(),
        text = CUI.Text,
        theme = CUI.GetTheme(),
        fontAwesome = Config.FontAwesome ~= false,
        sound = Config.Sound,
        cancelKey = Config.Progress and Config.Progress.cancelKeyLabel or 'X',
        chat = {
            fadeMs = (chat.fadeSeconds or 9) * 1000,
            maxMessages = chat.maxMessages,
        },
    })
end

RegisterNUICallback('ready', function(_, cb)
    cb({ ok = true })
    if nuiReady then return end
    nuiReady = true
    CUI.PushConfig()
    for i = 1, #pending do SendNUIMessage(pending[i]) end
    pending = {}
end)

-- focus
-- Several parts (chat, alert, menus, skill check) need NUI focus. Each one takes it
-- under its own name; the cursor goes away only when the last one lets go. The game
-- keeps its input (walking while a list menu is open) only while every owner allows it.

local focusOwners = {} -- owner -> { cursor, keepInput }

local function applyFocus()
    local any, cursor, keep = false, false, true
    for _, f in pairs(focusOwners) do
        any = true
        if f.cursor then cursor = true end
        if not f.keepInput then keep = false end
    end
    SetNuiFocus(any, cursor)
    SetNuiFocusKeepInput(any and keep)
end

---@param owner string
---@param wantsCursor boolean
---@param keepInput boolean|nil let the game keep keyboard and mouse input (moving) while focused
function CUI.Focus(owner, wantsCursor, keepInput)
    focusOwners[owner] = { cursor = wantsCursor == true, keepInput = keepInput == true }
    applyFocus()
    if CUI.GamepadWake then CUI.GamepadWake() end
end

---@param owner string
function CUI.Unfocus(owner)
    if focusOwners[owner] == nil then return end
    focusOwners[owner] = nil
    applyFocus()
end

--- Whether a part of concept_ui holds focus (any part when owner is nil).
---@param owner string|nil
---@return boolean
function CUI.HasFocus(owner)
    if owner then return focusOwners[owner] ~= nil end
    return next(focusOwners) ~= nil
end

AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    if next(focusOwners) then SetNuiFocus(false, false) end
end)

--- Run a function from another resource in its own thread, so an error or a Wait in it
--- never breaks ours.
---@param fn function|table|nil a function or a cross-resource function reference
function CUI.SafeCall(fn, ...)
    if fn == nil then return end
    local args = table.pack(...)
    CreateThread(function()
        local ok, err = pcall(fn, table.unpack(args, 1, args.n))
        if not ok then print(('^1[concept_ui] callback error: %s^0'):format(err)) end
    end)
end
