DelibNotifications = DelibNotifications or {}

local Icons = {}
DelibNotifications.Icons = Icons

local function isWordChar(ch)
    return ch ~= '' and ch:match('[%w_]') ~= nil
end

local function hasWord(haystack, word)
    local start = 1
    while true do
        local i, j = haystack:find(word, start, true)
        if not i then
            return false
        end
        local before = i == 1 or not isWordChar(haystack:sub(i - 1, i - 1))
        local after = j == #haystack or not isWordChar(haystack:sub(j + 1, j + 1))
        if before and after then
            return true
        end
        start = i + 1
    end
end

local function tokenMatches(haystack, token)
    if token:sub(1, 2) == '\\b' and token:sub(-2) == '\\b' and #token > 4 then
        return hasWord(haystack, token:sub(3, -3))
    end
    return haystack:find(token, 1, true) ~= nil
end

local function ruleMatches(haystack, pattern)
    for token in string.gmatch(pattern, '([^|]+)') do
        if tokenMatches(haystack, token) then
            return true
        end
    end
    return false
end

--- Return the first matching contextual icon key, or nil to use the type glyph.
function Icons.Match(title, message)
    local haystack = ((title or '') .. ' ' .. (message or '')):lower()
    local rules = DelibNotifications.IconRules
    for i = 1, #rules do
        local rule = rules[i]
        if ruleMatches(haystack, rule.pattern) then
            return rule.icon
        end
    end
    return nil
end
