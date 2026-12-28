DelibNotifications = DelibNotifications or {}

local History = {}
DelibNotifications.History = History

local items = {}
local maxItems = 50

function History.Reset()
    items = {}
end

function History.Configure(limit)
    maxItems = DelibNotifications.Normalize.HistoryMax(limit)
    while #items > maxItems do
        table.remove(items)
    end
end

function History.GetMax()
    return maxItems
end

function History.Count()
    return #items
end

function History.Clear()
    items = {}
end

--- Newest entries are stored first. Oldest entries drop off the end.
function History.Add(entry)
    entry = entry or {}
    local record = {
        timestamp = entry.timestamp or 0,
        type = DelibNotifications.Normalize.Type(entry.type),
        title = entry.title or '',
        message = entry.message or '',
        icon = entry.icon,
    }
    table.insert(items, 1, record)
    while #items > maxItems do
        table.remove(items)
    end
    return record
end

function History.GetAll()
    local copy = {}
    for i = 1, #items do
        local src = items[i]
        copy[i] = {
            timestamp = src.timestamp,
            type = src.type,
            title = src.title,
            message = src.message,
            icon = src.icon,
        }
    end
    return copy
end
