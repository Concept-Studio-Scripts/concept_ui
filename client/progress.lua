-- Progress bar with optional animation, prop and control locks.
-- Same option names as ox_lib's progressBar, so swapping is a rename.

local active = nil

local DISABLE = {
    move = { 21, 30, 31, 36 },
    car = { 63, 64, 71, 72, 75 },
    combat = { 24, 25, 37, 47, 58, 140, 141, 142, 143, 257, 263, 264 },
    mouse = { 1, 2, 106 },
}

local function loadAnimDict(dict)
    if HasAnimDictLoaded(dict) then return true end
    RequestAnimDict(dict)
    local deadline = GetGameTimer() + 3000
    while not HasAnimDictLoaded(dict) do
        if GetGameTimer() > deadline then return false end
        Wait(10)
    end
    return true
end

local function loadModel(model)
    model = type(model) == 'string' and joaat(model) or model
    if not IsModelValid(model) then return nil end
    RequestModel(model)
    local deadline = GetGameTimer() + 3000
    while not HasModelLoaded(model) do
        if GetGameTimer() > deadline then return nil end
        Wait(10)
    end
    return model
end

local function startAnim(ped, anim)
    if type(anim) ~= 'table' then return nil end
    if anim.scenario then
        TaskStartScenarioInPlace(ped, anim.scenario, 0, anim.playEnter ~= false)
        return { scenario = true }
    end
    if anim.dict and anim.clip and loadAnimDict(anim.dict) then
        TaskPlayAnim(ped, anim.dict, anim.clip, anim.blendIn or 3.0, anim.blendOut or 1.0, anim.duration or -1,
            anim.flag or 49, anim.playbackRate or 0, false, false, false)
        RemoveAnimDict(anim.dict)
        return { dict = anim.dict, clip = anim.clip }
    end
    return nil
end

local function stopAnim(ped, playing)
    if not playing then return end
    if playing.scenario then
        ClearPedTasks(ped)
    else
        StopAnimTask(ped, playing.dict, playing.clip, 1.0)
    end
end

local function attachProps(ped, prop)
    if type(prop) ~= 'table' then return {} end
    local list = prop.model and { prop } or prop
    local made = {}
    for i = 1, #list do
        local p = list[i]
        local model = p.model and loadModel(p.model)
        if model then
            local coords = GetEntityCoords(ped)
            local obj = CreateObject(model, coords.x, coords.y, coords.z, true, true, false)
            local pos, rot = p.pos or vec3(0, 0, 0), p.rot or vec3(0, 0, 0)
            AttachEntityToEntity(obj, ped, GetPedBoneIndex(ped, p.bone or 60309),
                pos.x, pos.y, pos.z, rot.x, rot.y, rot.z, true, true, false, true, p.rotOrder or 0, true)
            SetModelAsNoLongerNeeded(model)
            made[#made + 1] = obj
        end
    end
    return made
end

local function removeProps(props)
    for i = 1, #props do
        if DoesEntityExist(props[i]) then
            DetachEntity(props[i], true, true)
            DeleteEntity(props[i])
        end
    end
end

local function disableControls(disable)
    for kind, controls in pairs(DISABLE) do
        if disable[kind] then
            for i = 1, #controls do DisableControlAction(0, controls[i], true) end
        end
    end
end

--- Progress({ label, duration, canCancel, useWhileDead, allowRagdoll, allowSwimming, allowCuffed,
---            allowFalling, disable = { move, car, combat, mouse }, anim = { dict, clip, flag } | { scenario },
---            prop = { model, bone, pos, rot } | { {...}, {...} } })
--- Blocks until done. Returns true when it finished, false when cancelled or refused.
local function run(opts, style)
    if active then return false end
    opts = type(opts) == 'table' and opts or {}
    local duration = CUI.Duration(opts.duration, 5000)
    local ped = PlayerPedId()
    if not opts.useWhileDead and IsEntityDead(ped) then return false end

    active = { cancelled = false }
    local disable = type(opts.disable) == 'table' and opts.disable or {}
    local cancelControl = Config.Progress and Config.Progress.cancelControl or 73

    CUI.Send({
        action = 'progress', state = 'start', style = style,
        position = style == 'circle'
            and CUI.Place('circle', opts.position, CUI.GetLayout().circle)
            or CUI.Place('progress', opts.position, CUI.GetLayout().progress),
        label = opts.label and tostring(opts.label):sub(1, 120) or '',
        duration = duration,
        canCancel = opts.canCancel == true,
    })

    local playing = startAnim(ped, opts.anim)
    local props = attachProps(ped, opts.prop)
    active.props = props -- so a restart mid-way can take them out of the player's hand
    local endAt = GetGameTimer() + duration
    local reanimAt = GetGameTimer() + 1000

    while GetGameTimer() < endAt do
        if active.cancelled then break end
        disableControls(disable)
        if opts.canCancel and (IsControlJustPressed(0, cancelControl) or IsDisabledControlJustPressed(0, cancelControl)) then
            active.cancelled = true
            break
        end
        ped = PlayerPedId()
        if not opts.useWhileDead and IsEntityDead(ped) then active.cancelled = true break end
        if not opts.allowRagdoll and IsPedRagdoll(ped) then active.cancelled = true break end
        if not opts.allowCuffed and IsPedCuffed(ped) then active.cancelled = true break end
        if not opts.allowFalling and IsPedFalling(ped) then active.cancelled = true break end
        if not opts.allowSwimming and IsPedSwimming(ped) then active.cancelled = true break end
        -- other scripts sometimes clear the ped's tasks; restart a looping anim once a second
        if playing and playing.dict and GetGameTimer() > reanimAt then
            reanimAt = GetGameTimer() + 1000
            if not IsEntityPlayingAnim(ped, playing.dict, playing.clip, 3) then
                playing = startAnim(ped, opts.anim)
            end
        end
        Wait(0)
    end

    local ok = not active.cancelled
    stopAnim(PlayerPedId(), playing)
    removeProps(props)
    CUI.Send({ action = 'progress', style = style, state = ok and 'done' or 'cancel' })
    active = nil
    return ok
end
exports('Progress', function(opts) return run(opts, 'bar') end)

--- Same options, round. position = 'middle' or 'bottom' (default: Config.Layout.circle).
exports('ProgressCircle', function(opts) return run(opts, 'circle') end)

exports('IsProgressActive', function()
    return active ~= nil
end)

exports('CancelProgress', function()
    if active then active.cancelled = true end
end)

-- A restart while a progress runs: stop the animation and take the props out of the player's hand.
AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() or not active then return end
    ClearPedTasks(PlayerPedId())
    removeProps(active.props or {})
end)
