DelibNotifications = DelibNotifications or {}

local Api = {}
DelibNotifications.Api = Api

local ready = false

local function nowMs()
    if type(GetGameTimer) == 'function' then
        return GetGameTimer()
    end
    return math.floor(os.clock() * 1000)
end

local function wallClock()
    if type(GetCloudTimeAsInt) == 'function' then
        local ok, value = pcall(GetCloudTimeAsInt)
        if ok and type(value) == 'number' and value > 0 then
            return value * 1000
        end
    end
    return os.time() * 1000
end

function Api.SetReady(value)
    ready = value == true
end

function Api.IsAvailable()
    return ready and Config.Enabled ~= false
end

local function applyRuntimeConfig()
    if type(ApplyDelibNotificationConvars) == 'function' then
        ApplyDelibNotificationConvars()
    end
    Config.MaxVisible = DelibNotifications.Normalize.MaxVisible(Config.MaxVisible)
    Config.Scale = DelibNotifications.Normalize.Scale(Config.Scale)
    Config.DefaultMs = DelibNotifications.Normalize.DefaultMs(Config.DefaultMs)
    Config.HistoryMax = DelibNotifications.Normalize.HistoryMax(Config.HistoryMax)
    Config.Position = DelibNotifications.Normalize.Position(Config.Position)
    Config.HistoryKey = DelibNotifications.Normalize.HistoryKey(Config.HistoryKey)
    DelibNotifications.Store.Configure(Config.MaxVisible)
    DelibNotifications.History.Configure(Config.HistoryMax)
end

function Api.ApplyRuntimeConfig()
    applyRuntimeConfig()
end

function Api.Notify(title, message, toastType, durationMs)
    if not Api.IsAvailable() then
        return false
    end
    applyRuntimeConfig()

    local kind = DelibNotifications.Normalize.Type(toastType)
    title = title or ''
    message = message or ''
    if not DelibNotifications.Filter.Allows(title, message, kind, Config) then
        return false
    end

    local duration = DelibNotifications.Normalize.Duration(durationMs, Config.DefaultMs)
    local toast, refreshed, evicted = DelibNotifications.Store.Add(title, message, kind, duration, nowMs())
    DelibNotifications.History.Add({
        timestamp = wallClock(),
        type = kind,
        title = title,
        message = message,
        icon = toast.icon,
    })

    for i = 1, #evicted do
        DelibNotifications.Nui.Remove(evicted[i].id)
    end
    DelibNotifications.Nui.Notify(toast)
    DelibNotifications.Nui.RefreshHistory()
    return true, refreshed
end

function Api.Feed(raw, title, durationMs)
    if not Api.IsAvailable() then
        return false
    end
    local parsed = DelibNotifications.FeedParser.Parse(raw, title)
    if not parsed then
        return false
    end
    Api.Notify(parsed.title, parsed.message, parsed.type, durationMs)
    return true
end

function Api.Info(title, message, durationMs)
    return Api.Notify(title, message, 'info', durationMs)
end

function Api.Success(title, message, durationMs)
    return Api.Notify(title, message, 'success', durationMs)
end

function Api.Warning(title, message, durationMs)
    return Api.Notify(title, message, 'warning', durationMs)
end

function Api.Error(title, message, durationMs)
    return Api.Notify(title, message, 'error', durationMs)
end

function Api.Clear()
    DelibNotifications.Store.Clear()
    DelibNotifications.Nui.Clear()
end

function Api.GetHistory()
    return DelibNotifications.History.GetAll()
end

local lastHistoryToggle = 0

function Api.ToggleHistory()
    local now = type(GetGameTimer) == 'function' and GetGameTimer() or 0
    if now - lastHistoryToggle < 180 then
        return DelibNotifications.Nui.IsHistoryOpen()
    end
    lastHistoryToggle = now
    if DelibNotifications.Nui.IsHistoryOpen() then
        DelibNotifications.Nui.CloseHistory()
        return false
    end
    DelibNotifications.Nui.OpenHistory()
    return true
end

function Api.ClearHistory()
    DelibNotifications.History.Clear()
    DelibNotifications.Nui.RefreshHistory()
end

exports('IsAvailable', Api.IsAvailable)
exports('Notify', Api.Notify)
exports('Feed', Api.Feed)
exports('Info', Api.Info)
exports('Success', Api.Success)
exports('Warning', Api.Warning)
exports('Error', Api.Error)
exports('Clear', Api.Clear)
exports('GetHistory', Api.GetHistory)
exports('ToggleHistory', Api.ToggleHistory)
