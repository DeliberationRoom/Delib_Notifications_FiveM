DelibNotifications = DelibNotifications or {}

DelibNotifications.Version = '1.0.0'
DelibNotifications.ResourceName = 'DELIB_Notifications'

DelibNotifications.Types = {
    INFO = 'info',
    SUCCESS = 'success',
    WARNING = 'warning',
    ERROR = 'error',
}

DelibNotifications.Positions = {
    TopCenter = true,
    BottomCenter = true,
    TopRight = true,
    TopLeft = true,
    BottomRight = true,
    BottomLeft = true,
}

DelibNotifications.Events = {
    CLIENT_NOTIFY = 'delib_notifications:client:notify',
    CLIENT_FEED = 'delib_notifications:client:feed',
    CLIENT_CLEAR = 'delib_notifications:client:clear',
}

DelibNotifications.TypeColors = {
    info = '#54a4ff',
    success = '#60d08c',
    warning = '#f0ba50',
    error = '#ec5e5e',
}

DelibNotifications.TypeGlyphs = {
    info = 'i',
    success = '✓',
    warning = '!',
    error = '✕',
}

-- First matching rule wins. Patterns are case-insensitive substrings, except
-- \bid\b which requires a word boundary around "id".
DelibNotifications.IconRules = {
    { pattern = 'uncuff', icon = 'ped__uncuff' },
    { pattern = 'cuff|arrest|detain', icon = 'ped__arrest' },
    { pattern = 'k9|sniff|dog', icon = 'self__k9' },
    { pattern = 'bodycam|recording', icon = 'self__bodycam_start_recording' },
    { pattern = 'backup|dispatch|officer down|panic', icon = 'ped__request_backup' },
    { pattern = 'pursuit|chase|fleeing', icon = 'backup__pursuit' },
    { pattern = 'spike', icon = 'backup__spike_strips' },
    { pattern = 'perimeter|scene', icon = 'ped__set_scene_perimeter' },
    { pattern = 'field test|reagent|positive|negative', icon = 'trunk__field_test' },
    { pattern = 'inventory|evidence|serial|stolen|trunk|gear|item|loot', icon = 'trunk__evidence_inventory' },
    { pattern = 'citation|ticket|fine', icon = 'ped__hand_citation' },
    { pattern = 'warning issued|written warning', icon = 'ped__hand_warning' },
    { pattern = 'report', icon = 'ped__hand_report' },
    { pattern = 'document|license|licence|registration|\\bid\\b|identification', icon = 'ped__check_id' },
    { pattern = 'medical|pulse|injur|ems|ambulance', icon = 'ped__medical_check' },
    { pattern = 'search|frisk|pat', icon = 'ped__search' },
    { pattern = 'free to go|allow|leave|released|dismiss', icon = 'traffic_stop__allow_to_leave' },
    { pattern = 'back in the car|return|back seat|placed in', icon = 'ped__return_to_vehicle' },
    { pattern = 'speed|radar|lidar|mph|traffic stop|pull over|pullover|vehicle|engine|driver', icon = 'traffic_stop__vehicle' },
    { pattern = 'talk|says|conversation', icon = 'ped__talk' },
    { pattern = 'tow', icon = 'backup__tow' },
}

function DelibNotifications.CoreResourceCandidates()
    local seen = {}
    local list = {}
    local function add(name)
        if type(name) == 'string' and name ~= '' and not seen[name] then
            seen[name] = true
            list[#list + 1] = name
        end
    end
    add(Config and Config.CoreResourceName)
    add('DELIB_Core')
    add('delib_core')
    return list
end

function DelibNotifications.ResolveCoreResourceName(getState)
    getState = getState or (type(GetResourceState) == 'function' and GetResourceState or nil)
    local candidates = DelibNotifications.CoreResourceCandidates()
    if type(getState) == 'function' then
        for i = 1, #candidates do
            local name = candidates[i]
            local ok, state = pcall(getState, name)
            if ok and state == 'started' then
                return name
            end
        end
    end
    return nil
end
