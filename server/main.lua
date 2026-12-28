DelibNotifications = DelibNotifications or {}

AddEventHandler('onResourceStart', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then
        return
    end
    if type(ApplyDelibNotificationConvars) == 'function' then
        ApplyDelibNotificationConvars()
    end
    local coreName = DelibNotifications.ResolveCoreResourceName()
    print(('[DELIB_Notifications] Server ready v%s (core=%s)'):format(
        DelibNotifications.Version,
        coreName or 'standalone'
    ))
end)
