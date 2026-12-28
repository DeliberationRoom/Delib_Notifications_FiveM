DelibNotifications = DelibNotifications or {}

local Api = DelibNotifications.Api
local Nui = DelibNotifications.Nui

local function registerHistoryBind()
    local key = DelibNotifications.Normalize.HistoryKey(Config.HistoryKey)
    RegisterCommand('delib_notify_history', function()
        Api.ToggleHistory()
    end, false)
    RegisterKeyMapping('delib_notify_history', 'Toggle DELIB notification history', 'keyboard', key)
end

RegisterNetEvent(DelibNotifications.Events.CLIENT_NOTIFY, function(title, message, toastType, durationMs)
    Api.Notify(title, message, toastType, durationMs)
end)

RegisterNetEvent(DelibNotifications.Events.CLIENT_FEED, function(raw, title, durationMs)
    Api.Feed(raw, title, durationMs)
end)

RegisterNetEvent(DelibNotifications.Events.CLIENT_CLEAR, function()
    Api.Clear()
end)

RegisterNUICallback('closeHistory', function(_, cb)
    Nui.CloseHistory()
    cb({ ok = true })
end)

RegisterNUICallback('clearHistory', function(_, cb)
    Api.ClearHistory()
    cb({ ok = true, items = Api.GetHistory() })
end)

AddEventHandler('onClientResourceStart', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then
        return
    end

    Api.ApplyRuntimeConfig()
    DelibNotifications.Store.Reset()
    DelibNotifications.History.Reset()
    DelibNotifications.Store.Configure(Config.MaxVisible)
    DelibNotifications.History.Configure(Config.HistoryMax)

    if Config.Enabled == false then
        Api.SetReady(false)
        print('[DELIB_Notifications] Disabled in config.')
        return
    end

    Api.SetReady(true)
    Nui.PushConfig()
    registerHistoryBind()
    DelibNotifications.CoreHooks.Register()

    print(('[DELIB_Notifications] Loaded v%s'):format(DelibNotifications.Version))
    if not Config.Silent then
        Api.Success('DELIB Notifications', 'Ready', 2500)
    end
end)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then
        return
    end
    Api.SetReady(false)
    Nui.ReleaseFocus()
    DelibNotifications.Store.Clear()
end)

CreateThread(function()
    local lastPaused = false
    while true do
        Wait(200)
        if Api.IsAvailable() then
            local paused = type(IsPauseMenuActive) == 'function' and IsPauseMenuActive() or false
            if paused ~= lastPaused then
                lastPaused = paused
                Nui.SetPaused(paused)
            end
            DelibNotifications.Store.Snapshot(GetGameTimer())
        end
    end
end)

RegisterCommand('delib_notify_test', function()
    if type(ApplyDelibNotificationConvars) == 'function' then
        ApplyDelibNotificationConvars()
    end
    if not Config.DevCommands then
        return
    end
    CreateThread(function()
        Api.Info('Info', 'Plain information toast.', 3500)
        Wait(350)
        Api.Success('Custody', 'Suspect cuffed and detained.', 3500)
        Wait(350)
        Api.Warning('Dispatch', 'Backup requested. Officer down panic.', 3500)
        Wait(350)
        Api.Error('Radar', 'LIDAR speed 82 mph on this traffic stop.', 3500)
        Wait(350)
        Api.Notify('K9', 'K9 sniff of the trunk is underway.', 'info', 3500)
        Wait(350)
        Api.Notify('Bodycam', 'Bodycam recording started.', 'success', 3500)
        Wait(350)
        Api.Notify('Citation', 'Citation issued for the speeding violation.', 'warning', 3500)
        Wait(350)
        Api.Feed('~y~DELIB K9~w~: no K9 deployed.', nil, 3500)
        Wait(350)
        Api.Feed('~g~Search: subject is free to go.', nil, 3500)
        Wait(350)
        Api.Feed('~r~Tow requested for the abandoned vehicle.', 'DELIB', 3500)
        Wait(500)
        Api.Notify('Duplicate', 'This toast should refresh instead of stacking.', 'info', 4000)
        Wait(700)
        Api.Notify('Duplicate', 'This toast should refresh instead of stacking.', 'info', 4000)
    end)
end, false)
