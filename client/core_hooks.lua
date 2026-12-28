DelibNotifications = DelibNotifications or {}

local Hooks = {}
DelibNotifications.CoreHooks = Hooks

local registered = false

local function hooksEnabled(flag)
    local cfg = Config and Config.CoreHooks
    if type(cfg) ~= 'table' or cfg.Enabled == false then
        return false
    end
    if flag and cfg[flag] == false then
        return false
    end
    return DelibNotifications.ResolveCoreResourceName() ~= nil
end

local function localServerId()
    if type(PlayerId) ~= 'function' or type(GetPlayerServerId) ~= 'function' then
        return nil
    end
    return GetPlayerServerId(PlayerId())
end

local function officerLabel(snapshot)
    if type(snapshot) ~= 'table' then
        return 'Officer'
    end
    if snapshot.callsign and snapshot.callsign ~= '' then
        return snapshot.callsign
    end
    if snapshot.name and snapshot.name ~= '' then
        return snapshot.name
    end
    return 'Officer'
end

local function involvesLocalOfficer(snapshot)
    local src = localServerId()
    if not src or type(snapshot) ~= 'table' then
        return false
    end
    if snapshot.leadOfficerSource == src then
        return true
    end
    local lists = {
        snapshot.supportingOfficers,
        snapshot.participatingOfficers,
        snapshot.assignedOfficers,
    }
    for i = 1, #lists do
        local list = lists[i]
        if type(list) == 'table' then
            for j = 1, #list do
                local officer = list[j]
                if type(officer) == 'table' and officer.source == src then
                    return true
                end
                if officer == src then
                    return true
                end
            end
        end
    end
    local idLists = {
        snapshot.supportingOfficerIds,
        snapshot.participatingOfficerIds,
        snapshot.assignedOfficerIds,
    }
    -- Source comparison above is the reliable local check. Id lists are ignored
    -- unless a local officer snapshot is available.
    if type(LocalPlayer) == 'table' and LocalPlayer.state then
        local bag = LocalPlayer.state['delib:officer']
        if type(bag) == 'table' and bag.officerId then
            if snapshot.leadOfficerId == bag.officerId then
                return true
            end
            for i = 1, #idLists do
                local list = idLists[i]
                if type(list) == 'table' then
                    for j = 1, #list do
                        if list[j] == bag.officerId then
                            return true
                        end
                    end
                end
            end
        end
    end
    return snapshot.source == src
end

local function notify(title, message, toastType)
    DelibNotifications.Api.Notify(title, message, toastType, 0)
end

function Hooks.Register()
    if registered then
        return
    end
    registered = true

    RegisterNetEvent('delib_core:officerUpdated', function(snapshot, changeType)
        if not hooksEnabled() or type(snapshot) ~= 'table' then
            return
        end
        if snapshot.source ~= localServerId() then
            return
        end
        if changeType == 'duty_on' and hooksEnabled('Duty') then
            notify('Duty', ('%s is now on duty.'):format(officerLabel(snapshot)), 'success')
        elseif changeType == 'duty_off' and hooksEnabled('Duty') then
            notify('Duty', ('%s is now off duty.'):format(officerLabel(snapshot)), 'info')
        elseif changeType == 'availability_changed' and hooksEnabled('Availability') then
            notify('Availability', ('Status set to %s.'):format(tostring(snapshot.availability or 'unknown')), 'info')
        end
    end)

    RegisterNetEvent('delib_core:trafficStopCreated', function(snapshot)
        if hooksEnabled('TrafficStop') and involvesLocalOfficer(snapshot) then
            notify('Traffic Stop', 'Traffic stop initiated.', 'info')
        end
    end)

    RegisterNetEvent('delib_core:trafficStopUpdated', function(snapshot, changeType)
        if not hooksEnabled('TrafficStop') or not involvesLocalOfficer(snapshot) then
            return
        end
        if changeType == 'joined' then
            notify('Traffic Stop', 'Joined traffic stop as backup.', 'info')
        elseif snapshot and snapshot.status == 'stopped' then
            notify('Traffic Stop', 'Vehicle stopped. Driver contact ready.', 'success')
        end
    end)

    RegisterNetEvent('delib_core:trafficStopEnded', function(snapshot)
        if not hooksEnabled('TrafficStop') or not involvesLocalOfficer(snapshot) then
            return
        end
        local status = snapshot and snapshot.status or 'ended'
        if status == 'escalated' then
            notify('Traffic Stop', 'Traffic stop escalated to pursuit.', 'warning')
        elseif status == 'cancelled' then
            notify('Traffic Stop', 'Traffic stop cancelled.', 'warning')
        else
            notify('Traffic Stop', 'Traffic stop ended.', 'success')
        end
    end)

    RegisterNetEvent('delib_core:pursuitCreated', function(snapshot)
        if hooksEnabled('Pursuit') and involvesLocalOfficer(snapshot) then
            notify('Pursuit', 'Pursuit started. Suspect fleeing.', 'warning')
        end
    end)

    RegisterNetEvent('delib_core:pursuitUpdated', function(snapshot, changeType)
        if hooksEnabled('Pursuit') and involvesLocalOfficer(snapshot) and changeType == 'joined' then
            notify('Pursuit', 'Joined active pursuit.', 'warning')
        end
    end)

    RegisterNetEvent('delib_core:pursuitEnded', function(snapshot)
        if not hooksEnabled('Pursuit') or not involvesLocalOfficer(snapshot) then
            return
        end
        local status = snapshot and snapshot.status or 'ended'
        if status == 'lost' then
            notify('Pursuit', 'Pursuit lost.', 'error')
        elseif status == 'cancelled' then
            notify('Pursuit', 'Pursuit cancelled.', 'warning')
        else
            notify('Pursuit', 'Pursuit ended.', 'success')
        end
    end)

    RegisterNetEvent('delib_core:incidentCreated', function(snapshot)
        if hooksEnabled('Incident') and involvesLocalOfficer(snapshot) then
            local title = snapshot and snapshot.title or 'Incident'
            notify('Dispatch', ('Incident created: %s'):format(title), 'warning')
        end
    end)

    RegisterNetEvent('delib_core:incidentUpdated', function(snapshot, changeType)
        if hooksEnabled('Incident') and involvesLocalOfficer(snapshot) and changeType == 'joined' then
            notify('Dispatch', 'Joined incident.', 'info')
        end
    end)

    RegisterNetEvent('delib_core:incidentEnded', function(snapshot)
        if not hooksEnabled('Incident') or not involvesLocalOfficer(snapshot) then
            return
        end
        local status = snapshot and snapshot.status or 'closed'
        if status == 'cancelled' then
            notify('Dispatch', 'Incident cancelled.', 'warning')
        else
            notify('Dispatch', 'Incident resolved.', 'success')
        end
    end)
end
