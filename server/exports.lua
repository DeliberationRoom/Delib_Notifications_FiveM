DelibNotifications = DelibNotifications or {}

local Server = {}
DelibNotifications.Server = Server

local Events = DelibNotifications.Events

local function applyRuntimeConfig()
    if type(ApplyDelibNotificationConvars) == 'function' then
        ApplyDelibNotificationConvars()
    end
end

local function isBroadcast(target)
    return target == -1 or target == '-1'
end

local function collectTargets(target)
    if isBroadcast(target) then
        return -1
    end
    if type(target) == 'number' then
        return { target }
    end
    if type(target) == 'string' and tonumber(target) then
        return { tonumber(target) }
    end
    if type(target) ~= 'table' then
        return nil
    end
    local list = {}
    for i = 1, #target do
        local src = tonumber(target[i])
        if src then
            list[#list + 1] = src
        end
    end
    return list
end

local function emit(target, eventName, ...)
    local resolved = collectTargets(target)
    if resolved == nil then
        return false
    end
    if resolved == -1 then
        TriggerClientEvent(eventName, -1, ...)
        return true
    end
    for i = 1, #resolved do
        TriggerClientEvent(eventName, resolved[i], ...)
    end
    return true
end

function Server.Notify(target, title, message, toastType, durationMs)
    applyRuntimeConfig()
    return emit(target, Events.CLIENT_NOTIFY, title, message, toastType, durationMs)
end

function Server.Feed(target, raw, title, durationMs)
    applyRuntimeConfig()
    return emit(target, Events.CLIENT_FEED, raw, title, durationMs)
end

function Server.Info(target, title, message, durationMs)
    return Server.Notify(target, title, message, 'info', durationMs)
end

function Server.Success(target, title, message, durationMs)
    return Server.Notify(target, title, message, 'success', durationMs)
end

function Server.Warning(target, title, message, durationMs)
    return Server.Notify(target, title, message, 'warning', durationMs)
end

function Server.Error(target, title, message, durationMs)
    return Server.Notify(target, title, message, 'error', durationMs)
end

function Server.Clear(target)
    return emit(target, Events.CLIENT_CLEAR)
end

function Server.NotifyDuty(title, message, toastType, durationMs, dept)
    applyRuntimeConfig()
    local officers = DelibNotifications.ServerCore.GetOnDutyOfficers()
    if type(officers) ~= 'table' then
        -- Standalone fallback: no duty roster is available, so broadcast.
        return Server.Notify(-1, title, message, toastType, durationMs)
    end

    local wanted = type(dept) == 'string' and dept:upper() or nil
    local targets = {}
    for i = 1, #officers do
        local officer = officers[i]
        if type(officer) == 'table' and officer.source then
            local department = type(officer.department) == 'string' and officer.department:upper() or ''
            if not wanted or wanted == '' or department == wanted then
                targets[#targets + 1] = officer.source
            end
        end
    end
    if #targets == 0 then
        return true
    end
    return Server.Notify(targets, title, message, toastType, durationMs)
end

exports('Notify', Server.Notify)
exports('Feed', Server.Feed)
exports('Info', Server.Info)
exports('Success', Server.Success)
exports('Warning', Server.Warning)
exports('Error', Server.Error)
exports('Clear', Server.Clear)
exports('NotifyDuty', Server.NotifyDuty)
