-- Controller support. The page only gets keyboard and mouse, so while a menu or dialog is open
-- and the player uses a gamepad, the d-pad, A and B are passed on as the arrow keys, Enter and
-- Esc, and the radial menu follows the left stick. (The input dialog needs a keyboard for text.)

local NAV = {
    [172] = 'ArrowUp', [173] = 'ArrowDown', [174] = 'ArrowLeft', [175] = 'ArrowRight',
    [176] = 'Enter', [177] = 'Escape',
}
local PARTS = { 'menu', 'context', 'alert', 'radial' }
local running = false

local function anyOpen()
    for i = 1, #PARTS do
        if CUI.HasFocus(PARTS[i]) then return true end
    end
    return false
end

local function pressed(control)
    return IsControlJustPressed(2, control) or IsDisabledControlJustPressed(2, control)
end

local function run()
    running = true
    local lastX, lastY = 0, 0
    while anyOpen() do
        -- only for the gamepad: the keyboard's arrows reach the page on their own
        if not IsUsingKeyboard(2) then
            for control, key in pairs(NAV) do
                if pressed(control) then CUI.Send({ action = 'nav', key = key }) end
            end
            if CUI.HasFocus('radial') then
                local x, y = GetDisabledControlNormal(2, 218), GetDisabledControlNormal(2, 219)
                if math.abs(x - lastX) + math.abs(y - lastY) > 0.05 then
                    lastX, lastY = x, y
                    CUI.Send({ action = 'radial', op = 'aim', x = x, y = y })
                end
            end
        end
        Wait(0)
    end
    running = false
end

--- Called by CUI.Focus: starts the loop when a menu or dialog opens. Nothing runs otherwise.
function CUI.GamepadWake()
    if not running and anyOpen() then CreateThread(run) end
end
