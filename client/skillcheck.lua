-- Skill check. Same call as ox_lib: SkillCheck(difficulty, inputs).

local current = nil -- { p, id }
local nextId = 0

--- SkillCheck('easy' | 'medium' | 'hard' | { areaSize, speedMultiplier } | { ...several... }, { 'e', 'w', ... })
--- Blocks. Returns true when every round was hit.
local function SkillCheck(difficulty, inputs)
    if current then return false end
    if difficulty == nil then difficulty = 'easy' end
    local keys = {}
    if type(inputs) == 'table' then
        for i = 1, math.min(#inputs, 10) do
            local k = tostring(inputs[i]):sub(1, 1):lower()
            if k:match('%w') then keys[#keys + 1] = k end
        end
    end
    nextId = nextId + 1
    local p = promise.new()
    current = { p = p, id = nextId }
    CUI.Focus('skill', false)
    CUI.Send({ action = 'skill', show = true, id = nextId, difficulty = difficulty, inputs = keys })
    local ok = Citizen.Await(p)
    return ok == true
end
exports('SkillCheck', SkillCheck)

local function finish(ok)
    local c = current
    if not c then return end
    current = nil
    CUI.Unfocus('skill')
    c.p:resolve(ok)
end

exports('SkillCheckActive', function() return current ~= nil end)

exports('CancelSkillCheck', function()
    if not current then return end
    CUI.Send({ action = 'skill', show = false })
    finish(false)
end)

RegisterNUICallback('skillResult', function(data, cb)
    cb({})
    if current and data.id == current.id then finish(data.ok == true) end
end)
