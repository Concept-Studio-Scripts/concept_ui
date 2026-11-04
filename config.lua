-- concept_ui settings. Most servers only touch the first block. Everything else works as it is.

Config = {}

-- the basics

-- Language: en | hu | de | fr | es | it | pl | pt (files in locales/). Add your own file there to translate.
Config.Locale = 'en'

-- Main colour: the [E] prompt, the progress bar, menus, dialogs and "primary" notifications.
-- Hex only. Default is Concept blue; try '#e11d48' or '#22c55e'. concept_chat uses it too.
Config.Accent = '#0055c4'

-- Theme: the starting look, shared with concept_chat when both run (see docs/THEMES.md).
-- Admins change it in game with /editui (saved to theme.json, which then wins over this;
-- delete theme.json to go back).
--   preset:     'default' (flat dark) | 'midnight' (black, sharp corners) | 'light'
--   background: panel colour, hex (optional)   opacity: 0.3 - 1 (optional)   radius: corners in px, 0 - 20 (optional)
Config.Theme = { preset = 'default' }

-- UI size (1.0 = default). Players on 4K screens may want 1.15 or more.
Config.Scale = 1.0

-- Extra console lines and the /uitest command. Leave off on a live server.
Config.Debug = false

-- layout
-- Where each part appears. Scripts can still pass their own position per call.
Config.Layout = {
    notify   = 'top-right',    -- top-right | top-left | top | bottom-right | bottom-left | bottom | center-right | center-left
    textui   = 'left-center',  -- the [E] prompt: left-center | right-center | top | bottom
    progress = 'bottom',       -- progress bar: bottom | top
    circle   = 'middle',       -- round progress: middle | bottom
    context  = 'right',        -- context menu: right | left
    skill    = 'bottom',       -- skill check: bottom | middle
    menu     = 'top-left',     -- list menu: top-left | top-right | bottom-left | bottom-right
}

-- concept_hud draws vitals top-left, money / ID top-right and the minimap bottom-left.
-- While it runs, these replace the matching Config.Layout entries so nothing overlaps.
-- Set Config.HudLayout = false to ignore the HUD.
Config.HudLayout = {
    notify = 'center-right',
    textui = 'bottom',
    menu   = 'bottom-right',
}

-- Hide notifications, prompt and progress while the pause menu is open.
Config.HideOnPause = true

-- Hide them while concept_hud is blocked too (character select, clothing menus, cutscenes:
-- whatever calls exports.concept_hud:SetBlocked).
Config.FollowHud = true

-- look and the editor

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

-- text

-- Change single words without editing the language file, for example:
-- Config.Text = { cancel = 'Nope', editor = { title = 'Theme' } }
Config.Text = {}

-- demo

-- /cuidemo shows every part once (and the chat demo when concept_chat runs).
-- permission: the ACE needed (add_ace group.admin concept_ui.edit allow), false = everyone.
-- command = false removes it. With Config.Debug on, everyone may run it.
-- Config.Debug also adds /uitest <part>: notify, prompt, keys, progress, circle, alert, input,
-- context, menu, radial, skill, chat.
Config.Demo = {
    command = 'cuidemo',
    permission = 'concept_ui.edit',
}

-- self-test

-- /cuitest walks through every part on its own, asks Y/N where only your eyes can tell, and writes
-- selftest_results.md and .json into this folder. /cstest runs it and then concept_chat's test.
-- Only for players with the ACE (add_ace group.admin concept_ui.edit allow). Nothing is saved for the
-- player, no money or items are touched. enabled = false removes both commands.
Config.Selftest = {
    enabled = true,
    command = 'cuitest',
    combined = 'cstest',
    permission = 'concept_ui.edit',
}

-- ox_lib: ox scripts call ox_lib, which draws its own UI. "cui_oxlib install" in the server console adds
-- one line to each of its UI functions so they come here instead (any ox_lib version; "cui_oxlib remove"
-- undoes it). With AutoPatch it happens on its own at start, also after an ox_lib update.
Config.OxLibAutoPatch = false
Config.OxLibHint = true      -- say so in the server console while ox_lib still draws its own UI

-- Frameworks: qb-core and es_extended draw their own notifications. "cui_framework install" in the server
-- console adds one line to QBCore.Functions.Notify and ESX.ShowNotification (and does the ox_lib part
-- above) so they come here while concept_ui runs. "cui_framework status" shows what is covered,
-- "cui_framework uninstall" undoes it. false = leave that one alone and don't warn about it at start.
Config.Takeover = {
    qb = true,
    esx = true,
    oxlib = true,
}
