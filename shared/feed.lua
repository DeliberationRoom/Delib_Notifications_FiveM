DelibNotifications = DelibNotifications or {}

local Feed = {}
DelibNotifications.FeedParser = Feed

local function trim(value)
    return DelibNotifications.Normalize.Trim(value)
end

local function firstColorType(raw)
    local tag = raw:match('~([A-Za-z])~')
    if not tag then
        return 'info'
    end
    local letter = tag:lower()
    if letter == 'r' then
        return 'error'
    end
    if letter == 'g' then
        return 'success'
    end
    if letter == 'y' or letter == 'o' then
        return 'warning'
    end
    return 'info'
end

local function stripMarkup(raw)
    local text = raw:gsub('~[^~]*~', function(token)
        local inner = token:sub(2, -2)
        if #inner >= 1 and #inner <= 12 then
            return ''
        end
        return token
    end)
    text = text:gsub('<br>', ' ')
    text = text:gsub('<BR>', ' ')
    text = text:gsub('\r', '')
    return trim(text)
end

local function splitTitle(text)
    local colonStart, colonEnd = text:find(':%s+')
    if not colonStart then
        return nil, text
    end
    local candidate = text:sub(1, colonStart - 1)
    if candidate:find('[\n:]') then
        return nil, text
    end
    local length = #candidate
    if length < 2 or length > 32 then
        return nil, text
    end
    local message = trim(text:sub(colonEnd + 1))
    if message == '' then
        return nil, text
    end
    return trim(candidate), message
end

--- Parse GTA feed text into type, title, and message.
--- Returns nil when raw is missing or blank.
function Feed.Parse(raw, title)
    if type(raw) ~= 'string' or trim(raw) == '' then
        return nil
    end

    local toastType = firstColorType(raw)
    local text = stripMarkup(raw)
    local resolvedTitle = title
    if type(resolvedTitle) == 'string' then
        resolvedTitle = trim(resolvedTitle)
    else
        resolvedTitle = ''
    end

    if resolvedTitle == '' then
        local parsedTitle, parsedMessage = splitTitle(text)
        if parsedTitle then
            resolvedTitle = parsedTitle
            text = parsedMessage
        else
            resolvedTitle = 'DELIB'
        end
    end

    return {
        type = toastType,
        title = resolvedTitle,
        message = text,
    }
end
