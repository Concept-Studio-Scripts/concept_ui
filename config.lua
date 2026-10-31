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

-- Main colour: the [E] prompt, the progress bar and "primary" notifications.
-- Hex only, like '#3d8af0' or '#e11d48'.
Config.Accent = '#3d8af0'

-- Colours per notification type (hex). Leave primary out to use Config.Accent.
Config.Colors = {
    success = '#3ddc84',
    error   = '#ff5a6a',
    warning = '#ffb547',
    info    = '#4aa3ff',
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

-- Every player-facing word lives here.
Config.Text = {
    cancelled = 'Cancelled',
    cancelHint = 'to cancel',
}

-- /notifytest shows every element. Turn off on a live server.
Config.Debug = false
