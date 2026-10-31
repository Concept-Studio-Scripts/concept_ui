Config = {}

-- Where notifications appear unless a call asks for another place.
-- top-right, top-left, top, bottom-right, bottom-left, bottom, center-right, center-left
Config.Position = 'top-right'

-- How long a notification stays on screen (ms) when the call gives no duration.
Config.Duration = 5000

-- How many notifications one corner shows at once. Older ones slide out.
Config.MaxVisible = 5

-- The same notification again while it is still on screen bumps a "x2" counter
-- and restarts its timer instead of stacking a copy.
Config.Stack = true

-- UI size (1.0 = default). Players on 4K screens may want 1.15 or more.
Config.Scale = 1.0

-- Main colour: the [E] prompt, the progress bar, menus, dialogs and "primary" notifications.
-- Hex only. Default is Concept blue; try '#e11d48' or '#22c55e'.
Config.Accent = '#0055c4'

-- Small Concept Studio logo in the alert dialog and under context menus.
Config.Branding = true

-- Colours per notification type (hex). Leave primary out to use Config.Accent.
Config.Colors = {
    success = '#2ecc71',
    error   = '#eb4052',
    warning = '#ffbe1e',
    info    = '#3498ff',
    -- primary = '#a78bfa',
}

-- Short GTA frontend sound when a notification appears. Set enabled = false to mute.
Config.Sound = {
    enabled = true,
    default = { name = 'SELECT', set = 'HUD_FRONTEND_DEFAULT_SOUNDSET' },
    error   = { name = 'ERROR',  set = 'HUD_FRONTEND_DEFAULT_SOUNDSET' },
}

-- Interaction prompt ("[E] Open door").
-- left-center, right-center, top, bottom
Config.TextUIPosition = 'left-center'

Config.Progress = {
    -- Key that cancels a cancellable progress bar (control 73 = X).
    cancelControl = 73,
    cancelKeyLabel = 'X',
}

-- Chat. Replaces FiveM's default chat and uses the same events, so other scripts keep
-- working. It stays off while the default "chat" resource runs: remove "ensure chat"
-- from server.cfg to use this one. Set enabled = false if you use another chat script.
Config.Chat = {
    enabled = true,
    key = 't',                       -- players can rebind it in Settings > Key Bindings > FiveM
    position = 'top-left',           -- top-left or bottom-left
    fadeSeconds = 9,                 -- messages fade this long after arriving while the chat is closed
    maxMessages = 100,
    cooldownMs = 600,                -- per player, between two messages
    authorColor = { 61, 138, 240 },  -- name tag colour for player messages
}

-- Every player-facing word lives here.
Config.Text = {
    cancelled = 'Cancelled',
    cancelHint = 'to cancel',
    confirm = 'Confirm',
    cancel = 'Cancel',
    chatPlaceholder = 'Say something or type / for commands',
    chatSay = 'SAY',
    chatCommand = 'CMD',
    unknownCommand = 'Unknown command',
}

-- /uitest notify | prompt | progress | circle | alert | context | skill shows each part.
-- Turn off on a live server.
Config.Debug = false
