DelibNotifications = DelibNotifications or {}

local Normalize = {}
DelibNotifications.Normalize = Normalize

local function trim(value)
    if type(value) ~= 'string' then
        return ''
    end
    return (value:match('^%s*(.-)%s*$')) or ''
end

function Normalize.Trim(value)
    return trim(value)
end

--- succ*/ok/good -> success; warn* -> warning; err*/bad/fail -> error; else info.
function Normalize.Type(toastType)
    local key = trim(tostring(toastType or '')):lower()
    if key:sub(1, 4) == 'succ' or key == 'ok' or key == 'good' then
        return 'success'
    end
    if key:sub(1, 4) == 'warn' then
        return 'warning'
    end
    if key:sub(1, 3) == 'err' or key == 'bad' or key == 'fail' then
        return 'error'
    end
    return 'info'
end

function Normalize.MaxVisible(value)
    local n = math.floor(tonumber(value) or 4)
    if n < 1 then
        n = 1
    elseif n > 8 then
        n = 8
    end
    return n
end

function Normalize.Scale(value)
    local n = tonumber(value) or 1.0
    if n < 0.5 then
        n = 0.5
    elseif n > 2.5 then
        n = 2.5
    end
    return n
end

function Normalize.HistoryMax(value)
    local n = math.floor(tonumber(value) or 50)
    if n < 1 then
        n = 1
    elseif n > 200 then
        n = 200
    end
    return n
end

function Normalize.DefaultMs(value)
    local n = math.floor(tonumber(value) or 4000)
    if n < 800 then
        n = 800
    elseif n > 30000 then
        n = 30000
    end
    return n
end

--- durationMs <= 0 or nil uses defaultMs; result is never below 800ms.
function Normalize.Duration(durationMs, defaultMs)
    defaultMs = Normalize.DefaultMs(defaultMs)
    local n = tonumber(durationMs)
    if n == nil or n <= 0 then
        n = defaultMs
    end
    n = math.floor(n)
    if n < 800 then
        n = 800
    end
    return n
end

function Normalize.Position(value)
    local raw = trim(tostring(value or 'TopCenter'))
    if raw == '' then
        return 'TopCenter'
    end
    local lower = raw:lower()
    for name in pairs(DelibNotifications.Positions) do
        if name:lower() == lower then
            return name
        end
    end
    return 'TopCenter'
end

function Normalize.HideList(hide)
    local list = {}
    if type(hide) == 'string' then
        for token in string.gmatch(hide, '([^,]+)') do
            local item = trim(token)
            if item ~= '' then
                list[#list + 1] = item
            end
        end
        return list
    end
    if type(hide) ~= 'table' then
        return list
    end
    for i = 1, #hide do
        local item = trim(tostring(hide[i] or ''))
        if item ~= '' then
            list[#list + 1] = item
        end
    end
    return list
end

function Normalize.HistoryKey(value)
    local key = trim(tostring(value or 'U')):upper()
    if key:match('^[A-Z0-9]$') then
        return key
    end
    return 'U'
end
