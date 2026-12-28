DelibNotifications = DelibNotifications or {}

local Filter = {}
DelibNotifications.Filter = Filter

local function containsIgnoreCase(haystack, needle)
    if type(haystack) ~= 'string' or type(needle) ~= 'string' or needle == '' then
        return false
    end
    return haystack:lower():find(needle:lower(), 1, true) ~= nil
end

--- Returns true when a toast of this type/title/message should be shown.
function Filter.Allows(title, message, toastType, settings)
    settings = settings or Config or {}
    if settings.Silent then
        return false
    end

    local kind = DelibNotifications.Normalize.Type(toastType)
    if kind == 'info' and settings.ShowInfo == false then
        return false
    end
    if kind == 'success' and settings.ShowSuccess == false then
        return false
    end
    if kind == 'warning' and settings.ShowWarning == false then
        return false
    end
    if kind == 'error' and settings.ShowError == false then
        return false
    end

    local hide = DelibNotifications.Normalize.HideList(settings.Hide)
    local titleText = title or ''
    local messageText = message or ''
    for i = 1, #hide do
        local needle = hide[i]
        if containsIgnoreCase(titleText, needle) or containsIgnoreCase(messageText, needle) then
            return false
        end
    end
    return true
end
