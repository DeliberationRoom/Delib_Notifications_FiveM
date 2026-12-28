DelibNotifications = DelibNotifications or {}

local Store = {}
DelibNotifications.Store = Store

local items = {}
local nextId = 1
local maxVisible = 4

local function toastKey(toastType, title, message)
    return tostring(toastType) .. '|' .. tostring(title or '') .. '|' .. tostring(message or '')
end

function Store.Reset()
    items = {}
    nextId = 1
end

function Store.Configure(visible)
    maxVisible = DelibNotifications.Normalize.MaxVisible(visible)
    while #items > maxVisible do
        table.remove(items, 1)
    end
end

function Store.GetMaxVisible()
    return maxVisible
end

function Store.Count()
    return #items
end

function Store.Clear()
    items = {}
end

--- Add or refresh a toast. Duplicate type|title|message refreshes start/duration.
--- Returns toast, refreshed(boolean), evicted(array).
function Store.Add(title, message, toastType, durationMs, now)
    title = title or ''
    message = message or ''
    toastType = DelibNotifications.Normalize.Type(toastType)
    durationMs = DelibNotifications.Normalize.Duration(durationMs, Config and Config.DefaultMs or 4000)
    now = tonumber(now) or 0

    local key = toastKey(toastType, title, message)
    for i = 1, #items do
        local existing = items[i]
        if existing.key == key then
            existing.start = now
            existing.durationMs = durationMs
            return existing, true, {}
        end
    end

    local toast = {
        id = nextId,
        key = key,
        title = title,
        message = message,
        type = toastType,
        start = now,
        durationMs = durationMs,
        icon = DelibNotifications.Icons.Match(title, message),
    }
    nextId = nextId + 1
    items[#items + 1] = toast

    local evicted = {}
    while #items > maxVisible do
        evicted[#evicted + 1] = table.remove(items, 1)
    end
    return toast, false, evicted
end

function Store.Snapshot(now)
    now = tonumber(now) or 0
    local kept = {}
    for i = 1, #items do
        local toast = items[i]
        if now - toast.start <= toast.durationMs then
            kept[#kept + 1] = toast
        end
    end
    items = kept
    local copy = {}
    for i = 1, #items do
        copy[i] = items[i]
    end
    return copy
end

function Store.GetById(id)
    for i = 1, #items do
        if items[i].id == id then
            return items[i]
        end
    end
    return nil
end
