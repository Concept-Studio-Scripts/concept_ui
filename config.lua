Config = {}

-- Layout ---------------------------------------------------------------------
-- Where each part appears. Scripts can still pass their own position per call.
Config.Layout = {
    notify   = 'top-right',    -- top-right | top-left | top | bottom-right | bottom-left | bottom | center-right | center-left
    textui   = 'left-center',  -- the [E] prompt: left-center | right-center | top | bottom
    progress = 'bottom',       -- progress bar: bottom | top
    circle   = 'middle',       -- round progress: middle | bottom
    context  = 'right',        -- context menu: right | left
    skill    = 'bottom',       -- skill check: bottom | middle
    chat     = 'top-left',     -- top-left | middle-left | bottom-left
}

-- concept_hud draws vitals top-left, money / ID top-right and the minimap bottom-left.
-- While it runs, these replace the matching Config.Layout entries so nothing overlaps.
-- Set Config.HudLayout = false to ignore the HUD.
Config.HudLayout = {
    notify = 'center-right',
    textui = 'bottom',
    chat   = 'middle-left',
}

-- Hide the chat, notifications, prompt and progress while the pause menu is open.
Config.HideOnPause = true

-- Hide them while concept_hud is blocked too (character select, clothing menus, cutscenes:
-- whatever calls exports.concept_hud:SetBlocked).
Config.FollowHud = true

-- Look -------------------------------------------------------------------------

-- UI size (1.0 = default). Players on 4K screens may want 1.15 or more.
Config.Scale = 1.0

-- Main colour: the [E] prompt, the progress bar, menus, dialogs and "primary" notifications.
-- Hex only. Default is Concept blue; try '#e11d48' or '#22c55e'.
Config.Accent = '#0055c4'

-- Colours per notification type (hex). Leave primary out to use Config.Accent.
Config.Colors = {
    success = '#2ecc71',
    error   = '#eb4052',
    warning = '#ffbe1e',
    info    = '#3498ff',
    -- primary = '#a78bfa',
}

-- Notifications --------------------------------------------------------------------

-- How long a notification stays on screen (ms) when the call gives no duration.
Config.Duration = 5000

-- How many notifications one corner shows at once. Older ones slide out.
Config.MaxVisible = 5

-- The same notification again while it is still on screen bumps a "x2" counter
-- and restarts its timer instead of stacking a copy.
Config.Stack = true

-- Short GTA frontend sound when a notification appears. Set enabled = false to mute.
Config.Sound = {
    enabled = true,
    default = { name = 'SELECT', set = 'HUD_FRONTEND_DEFAULT_SOUNDSET' },
    error   = { name = 'ERROR',  set = 'HUD_FRONTEND_DEFAULT_SOUNDSET' },
}

-- Progress -------------------------------------------------------------------------

Config.Progress = {
    -- Key that cancels a cancellable progress bar (control 73 = X).
    cancelControl = 73,
    cancelKeyLabel = 'X',
}

-- Chat -------------------------------------------------------------------------------
-- Replaces FiveM's default chat and uses the same events, so other scripts keep working.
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
}

-- Every player-facing word lives here.
Config.Text = {
    cancelled = 'Cancelled',
    cancelHint = 'to cancel',
    confirm = 'Confirm',
    cancel = 'Cancel',
    select = 'Select',          -- input dialog: empty dropdown
    search = 'Search',          -- input dialog: dropdown search box
    chatPlaceholder = 'Say something or type / for commands',
    chatSay = 'SAY',
    chatCommand = 'CMD',
    unknownCommand = 'Unknown command',
    chatModes = {
        fade = 'Chat: messages fade',
        always = 'Chat: always visible',
        hidden = 'Chat: only while typing',
    },
}

-- /uitest notify | prompt | progress | circle | alert | input | context | skill shows each part.
-- Turn off on a live server.
Config.Debug = false

-- Print a hint in the server console when ox_lib still draws its own UI (see extras/ox_lib).
Config.OxLibHint = true
