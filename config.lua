Config = Config or {}

-- Preferred DELIB_Core resource name. Runtime detection also tries
-- 'DELIB_Core' and 'delib_core' so Linux/Windows casing never breaks integration.
Config.CoreResourceName = 'DELIB_Core'

-- Master switch. When false the resource loads but draws nothing.
Config.Enabled = true

-- true = hide ALL DELIB notifications (nothing shown, nothing stored).
Config.Silent = false

-- Hide whole kinds of notification.
Config.ShowInfo = true
Config.ShowSuccess = true
Config.ShowWarning = true
Config.ShowError = true

-- Hide any notification whose title or text contains one of these substrings
-- (case-insensitive). Example: { 'DELIB K9', 'Radar ON' }
Config.Hide = {}

-- TopCenter, BottomCenter, TopRight, TopLeft, BottomRight or BottomLeft
Config.Position = 'TopCenter'

-- Most toasts shown at once (clamped 1..8). Older ones are dropped first.
Config.MaxVisible = 4

-- How long a toast stays when the caller does not say (milliseconds).
Config.DefaultMs = 4000

-- Size multiplier (clamped 0.5..2.5).
Config.Scale = 1.0

-- Notification history ring buffer size.
Config.HistoryMax = 50

-- Letter/number key used with RegisterKeyMapping to toggle history.
-- Never use OEM or symbol keys.
Config.HistoryKey = 'U'

-- Enables /delib_notify_test for previewing types, icons, Feed parsing, and refresh.
Config.DevCommands = true

-- Optional DELIB_Core event hooks. Ignored when DELIB_Core is not started.
Config.CoreHooks = {
    Enabled = true,
    Duty = true,
    Availability = true,
    TrafficStop = true,
    Pursuit = true,
    Incident = true,
}

local function convarPresent(name)
    if type(GetConvar) ~= 'function' then
        return false
    end
    local value = GetConvar(name, '')
    return type(value) == 'string' and value ~= ''
end

local function readBoolConvar(name, current)
    if not convarPresent(name) then
        return current
    end
    local value = GetConvar(name, ''):lower()
    if value == '1' or value == 'true' or value == 'yes' or value == 'on' then
        return true
    end
    if value == '0' or value == 'false' or value == 'no' or value == 'off' then
        return false
    end
    return current
end

local function readStringConvar(name, current)
    if not convarPresent(name) then
        return current
    end
    return GetConvar(name, current)
end

local function readNumberConvar(name, current)
    if not convarPresent(name) then
        return current
    end
    local value = tonumber(GetConvar(name, ''))
    if value == nil then
        return current
    end
    return value
end

local function readHideConvar(current)
    if not convarPresent('delib_notifications_hide') then
        return current
    end
    local raw = GetConvar('delib_notifications_hide', '')
    local list = {}
    for token in string.gmatch(raw, '([^,]+)') do
        local trimmed = token:match('^%s*(.-)%s*$')
        if trimmed ~= '' then
            list[#list + 1] = trimmed
        end
    end
    return list
end

--- Apply replicated ConVar overrides on top of config.lua values.
function ApplyDelibNotificationConvars()
    Config.Enabled = readBoolConvar('delib_notifications_enabled', Config.Enabled)
    Config.Silent = readBoolConvar('delib_notifications_silent', Config.Silent)
    Config.ShowInfo = readBoolConvar('delib_notifications_show_info', Config.ShowInfo)
    Config.ShowSuccess = readBoolConvar('delib_notifications_show_success', Config.ShowSuccess)
    Config.ShowWarning = readBoolConvar('delib_notifications_show_warning', Config.ShowWarning)
    Config.ShowError = readBoolConvar('delib_notifications_show_error', Config.ShowError)
    Config.Hide = readHideConvar(Config.Hide)
    Config.Position = readStringConvar('delib_notifications_position', Config.Position)
    Config.MaxVisible = readNumberConvar('delib_notifications_max_visible', Config.MaxVisible)
    Config.DefaultMs = readNumberConvar('delib_notifications_default_ms', Config.DefaultMs)
    Config.Scale = readNumberConvar('delib_notifications_scale', Config.Scale)
    Config.HistoryMax = readNumberConvar('delib_notifications_history_max', Config.HistoryMax)
    Config.DevCommands = readBoolConvar('delib_notifications_dev_commands', Config.DevCommands)
end
