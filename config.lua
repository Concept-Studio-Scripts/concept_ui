Config = {}

-- layout
-- Where each part appears. Scripts can still pass their own position per call.
Config.Layout = {
    notify   = 'top-right',    -- top-right | top-left | top | bottom-right | bottom-left | bottom | center-right | center-left
    textui   = 'left-center',  -- the [E] prompt: left-center | right-center | top | bottom
    progress = 'bottom',       -- progress bar: bottom | top
    circle   = 'middle',       -- round progress: middle | bottom
    context  = 'right',        -- context menu: right | left
    skill    = 'bottom',       -- skill check: bottom | middle
    chat     = 'top-left',     -- top-left | middle-left | bottom-left
    menu     = 'top-left',     -- list menu: top-left | top-right | bottom-left | bottom-right
}

-- concept_hud draws vitals top-left, money / ID top-right and the minimap bottom-left.
-- While it runs, these replace the matching Config.Layout entries so nothing overlaps.
-- Set Config.HudLayout = false to ignore the HUD.
Config.HudLayout = {
    notify = 'center-right',
    textui = 'bottom',
    chat   = 'middle-left',
    menu   = 'bottom-right',
}

-- Hide the chat, notifications, prompt and progress while the pause menu is open.
Config.HideOnPause = true

-- Hide them while concept_hud is blocked too (character select, clothing menus, cutscenes:
-- whatever calls exports.concept_hud:SetBlocked).
Config.FollowHud = true

-- look

-- UI size (1.0 = default). Players on 4K screens may want 1.15 or more.
Config.Scale = 1.0

-- Main colour: the [E] prompt, the progress bar, menus, dialogs and "primary" notifications.
-- Hex only. Default is Concept blue; try '#e11d48' or '#22c55e'.
Config.Accent = '#0055c4'

-- Theme: the starting look. Admins change it in game with /editui (saved to theme.json, which
-- then wins over this; delete theme.json to go back).
--   preset:     'default' (flat dark) | 'midnight' (black, sharp corners) | 'light'
--   background: panel colour, hex (optional)   opacity: 0.3 - 1 (optional)   radius: corners in px, 0 - 20 (optional)
Config.Theme = { preset = 'default' }

-- /editui: players with this ACE can save a look for everyone (add_ace group.admin concept_ui.edit allow).
Config.EditPermission = 'concept_ui.edit'

-- Every player may also open /editui and save a look just for themselves (kept on their PC).
-- Set to false to make /editui admin-only and everyone sees the server's look.
Config.PlayerThemes = true

-- Font Awesome icons (the names ox scripts use, like 'car' or 'fa-solid fa-house'), loaded from jsDelivr.
-- Off or offline: the built-in icon set is used.
Config.FontAwesome = true

-- Colours per notification type (hex). Leave primary out to use Config.Accent.
Config.Colors = {
    success = '#2ecc71',
    error   = '#eb4052',
    warning = '#ffbe1e',
    info    = '#3498ff',
    -- primary = '#a78bfa',
}

-- notifications

-- How long a notification stays on screen (ms) when the call gives no duration.
Config.Duration = 5000

-- How many notifications one corner shows at once. Older ones slide out.
Config.MaxVisible = 5

-- The same notification again while it is still on screen bumps a "x2" counter
-- and restarts its timer instead of stacking a copy.
Config.Stack = true

-- Short, quiet UI sounds. volume is 0 - 1 for all of them; each event is true, false or its own
-- volume (0 - 1, multiplied by volume). Set enabled = false to mute everything.
Config.Sound = {
    enabled = true,
    volume = 0.35,
    notify = true,    -- a notification
    error = true,     -- an error notification, a failed skill check, a form with missing fields
    open = true,      -- a menu or dialog opens
    close = true,     -- it closes
    move = 0.6,       -- moving between options
    select = true,    -- picking an option, confirming
}

-- progress

Config.Progress = {
    -- Key that cancels a cancellable progress bar (control 73 = X).
    cancelControl = 73,
    cancelKeyLabel = 'X',
}

-- radial menu
-- The ring menu scripts fill with AddRadialItem (ox_lib's addRadialItem goes here too).
Config.Radial = {
    enabled = true,
    key = 'z',                       -- players can rebind it in Settings > Key Bindings > FiveM
    hold = false,                    -- true: open while the key is held, pick on release
}

-- chat
-- Replaces FiveM's default chat and uses the same events, so other scripts keep working.
-- Scripts with dependency 'chat' in their fxmanifest need the default chat: keep it and set enabled = false.
-- It stays off while the default "chat" resource runs: remove "ensure chat" from
-- server.cfg to use this one. Set enabled = false if you use another chat script.
Config.Chat = {
    enabled = true,
    key = 't',                       -- players can rebind it in Settings > Key Bindings > FiveM
    -- fade:   new messages show for fadeSeconds, then fade (they all come back while typing)
    -- always: messages stay on screen
    -- hidden: messages show only while the chat is open
    mode = 'fade',
    -- Players switch mode with this command (saved per player). Set to false to turn it off.
    modeCommand = 'chatmode',
    fadeSeconds = 9,
    maxMessages = 100,
    cooldownMs = 600,                -- per player, between two messages (checked on the server)
    authorColor = { 0, 85, 196 },    -- name tag colour for player messages
    -- The name on a player's messages, always built on the server:
    --   'character' the RP name (ox_core, QBCore, Qbox or ESX, through concept_bridge when it runs)
    --   'player'    the FiveM name          'both'       "John Doe (Kristof)"
    --   'id'        "#12"                   'anonymous'  one word for everybody (the language file)
    names = 'character',
    -- When the chosen name is missing (no character loaded yet), these are tried in order: rp, player, id.
    fallback = { 'rp', 'player' },
    -- The name as shown. {name} is the one above; also {id}, {rp}, {player}, {steam}. Example: '[{id}] {name}'
    nameFormat = '{name}',
    -- /me, /do, /ooc and /looc. Off by default, so scripts of your own for these keep working.
    -- distance in metres; 0 = everyone on the server.
    commands = {
        me   = { enabled = false, distance = 20.0, color = { 194, 140, 255 } },
        ['do'] = { enabled = false, distance = 20.0, color = { 120, 190, 255 } },
        ooc  = { enabled = false, distance = 0, color = { 150, 156, 168 } },
        looc = { enabled = false, distance = 20.0, color = { 150, 156, 168 } },
    },
    -- txAdmin shows its announcements in its own window. true = put them in the chat as well.
    txAdminAnnouncements = false,
}

-- Language: en | hu | de | fr | es | it | pl | pt (files in locales/). Add your own file there to translate.
Config.Locale = 'en'

-- Change single words without editing the language file, for example:
-- Config.Text = { cancel = 'Nope', chatModes = { fade = 'Chat fades' } }
Config.Text = {}

-- /uitest notify | prompt | progress | circle | alert | input | context | skill shows each part.
-- Turn off on a live server.
Config.Debug = false

-- ox_lib: ox scripts call ox_lib, which draws its own UI. "cui_oxlib install" in the server console adds
-- one line to each of its UI functions so they come here instead (any ox_lib version; "cui_oxlib remove"
-- undoes it). With AutoPatch it happens on its own at start, also after an ox_lib update.
Config.OxLibAutoPatch = false
Config.OxLibHint = true      -- say so in the server console while ox_lib still draws its own UI
