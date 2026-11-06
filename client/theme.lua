-- Theme layers, lowest first: Config.Theme, the server's saved look (/editui, "Save for everyone"),
-- the player's own look (/editui, "Save for me", kept on their PC with KVP), a script's SetTheme.

local KVP = 'concept_ui:theme'

local serverTheme = nil
local playerTheme = nil
local localTheme = nil

do
    local raw = GetResourceKvpString(KVP)
    if raw and raw ~= '' then
        local ok, t = pcall(json.decode, raw)
        if ok and type(t) == 'table' then playerTheme = CUI.ThemeOverrides(t) end
    end
end

--- The server's look, without the player's own.
local function serverLook()
    return CUI.MergeTheme(Config.Theme, serverTheme)
end

---@return table
function CUI.GetTheme()
    local t = serverLook()
    if Config.PlayerThemes ~= false then t = CUI.MergeTheme(t, playerTheme) end
    return CUI.MergeTheme(t, localTheme)
end

--- The look in the shape concept_chat (and any other script) can use. See docs/THEMES.md.
local function shared(t)
    t = t or CUI.GetTheme()
    local panel = CUI.ThemePanel(t)
    return {
        preset = t.preset,
        accent = t.accent or Config.Accent,
        background = panel.bg,
        background2 = panel.bg2,
        radius = panel.radius,
        light = panel.light,
        scale = t.scale or Config.Scale or 1.0,
    }
end

local function push()
    local t = CUI.GetTheme()
    CUI.Send({ action = 'theme', theme = t })
    TriggerEvent('concept_ui:themeChanged', shared(t))
end

exports('GetSharedTheme', function() return shared() end)

--- SetTheme('midnight') or SetTheme({ preset, accent, background, opacity, radius, scale }) for this player,
--- until they rejoin. SetTheme(nil) drops it.
exports('SetTheme', function(t)
    localTheme = t ~= nil and CUI.Theme(t) or nil
    if type(t) == 'table' and t.preset == nil and localTheme then localTheme.preset = nil end
    push()
end)
exports('GetTheme', CUI.GetTheme)

-- the self-test puts a script's look back the way it found it
function CUI.GetLocalTheme() return localTheme end
function CUI.SetLocalTheme(t)
    localTheme = t
    push()
end

-- Only the server sends these (server/theme.lua).
RegisterNetEvent('concept_ui:theme', function(t)
    serverTheme = type(t) == 'table' and CUI.Theme(t) or nil
    push()
end)

CreateThread(function()
    TriggerServerEvent('concept_ui:themeRequest')
    -- tell a chat that started before us
    push()
end)

-- ox_target's page (extras/ox_target) asks for the look when the eye opens.
RegisterNUICallback('targetTheme', function(_, cb)
    local t = CUI.GetTheme()
    local panel = CUI.ThemePanel(t)
    cb({
        preset = t.preset,
        accent = t.accent or Config.Accent,
        panel = panel.bg,
        radius = panel.radius,
        light = panel.light,
        scale = t.scale or Config.Scale,
    })
end)

-- editor (/editui)

local editorAdmin = false

-- admin = may save for everyone (the server checked the ACE)
RegisterNetEvent('concept_ui:openEditor', function(admin)
    if CUI.HasFocus('editor') then return end
    editorAdmin = admin == true
    CUI.Focus('editor', true)
    CUI.Send({
        action = 'editor',
        show = true,
        theme = CUI.GetTheme(),
        -- Reset goes back to config.lua for admins, to the server's look for players
        base = editorAdmin and CUI.MergeTheme(Config.Theme, nil) or serverLook(),
        presets = CUI.THEME_PRESETS,
        admin = editorAdmin,
        personal = Config.PlayerThemes ~= false,
    })
end)

RegisterNUICallback('editorSave', function(data, cb)
    cb({})
    CUI.Unfocus('editor')
    local theme = CUI.Theme(data.theme)
    if data.scope == 'all' then
        if not editorAdmin then return push() end
        -- the server checks the permission again
        playerTheme = nil
        DeleteResourceKvp(KVP)
        TriggerServerEvent('concept_ui:saveTheme', theme)
        return
    end
    if Config.PlayerThemes == false then return push() end
    -- only what the player changed: the rest keeps following the server's look
    theme = CUI.ThemeOverrides(data.theme)
    if data.same or next(theme) == nil then
        -- same as the server's look: keep following it
        playerTheme = nil
        DeleteResourceKvp(KVP)
    else
        playerTheme = theme
        SetResourceKvp(KVP, json.encode(theme))
    end
    push()
    CUI.Notify({ description = CUI.Text.editor.savedMine, type = 'success' })
end)

RegisterNUICallback('editorClose', function(_, cb)
    cb({})
    CUI.Unfocus('editor')
    push() -- drop the preview
end)
