-- Theme: Config.Theme, then the server's saved look (/editui), then a script's local change (SetTheme).

local serverTheme = nil
local localTheme = nil

---@return table
function CUI.GetTheme()
    return CUI.MergeTheme(CUI.MergeTheme(Config.Theme, serverTheme), localTheme)
end

local function push()
    CUI.Send({ action = 'theme', theme = CUI.GetTheme() })
end

--- SetTheme('glass') or SetTheme({ preset, accent, background, opacity, radius, scale }) for this player only.
--- SetTheme(nil) goes back to the server's theme.
exports('SetTheme', function(t)
    localTheme = t ~= nil and CUI.Theme(t) or nil
    if type(t) == 'table' and t.preset == nil and localTheme then localTheme.preset = nil end
    push()
end)
exports('GetTheme', CUI.GetTheme)

-- Only the server sends these (server/theme.lua).
RegisterNetEvent('concept_ui:theme', function(t)
    serverTheme = type(t) == 'table' and CUI.Theme(t) or nil
    push()
end)

CreateThread(function()
    TriggerServerEvent('concept_ui:themeRequest')
end)

-- ox_target's drop-in page (extras/ox_target) asks for the look when the eye opens.
RegisterNUICallback('targetTheme', function(_, cb)
    local t = CUI.GetTheme()
    cb({
        preset = t.preset,
        accent = t.accent or Config.Accent,
        background = t.background,
        opacity = t.opacity,
        radius = t.radius,
        scale = t.scale or Config.Scale,
    })
end)

-- Editor (/editui) ---------------------------------------------------------------

RegisterNetEvent('concept_ui:openEditor', function()
    if CUI.HasFocus('editor') then return end
    CUI.Focus('editor', true)
    CUI.Send({
        action = 'editor',
        show = true,
        theme = CUI.GetTheme(),
        base = CUI.MergeTheme(Config.Theme, nil),
        presets = CUI.THEME_PRESETS,
    })
end)

RegisterNUICallback('editorSave', function(data, cb)
    cb({})
    CUI.Unfocus('editor')
    TriggerServerEvent('concept_ui:saveTheme', CUI.Theme(data.theme))
end)

RegisterNUICallback('editorClose', function(_, cb)
    cb({})
    CUI.Unfocus('editor')
    push() -- drop the preview
end)
