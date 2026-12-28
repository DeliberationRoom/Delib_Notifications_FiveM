DelibNotifications = DelibNotifications or {}

local Core = {}
DelibNotifications.ServerCore = Core

local function callExport(core, exportName, ...)
    if not core then
        return nil, 'core_unavailable'
    end
    local fn = core[exportName]
    if type(fn) ~= 'function' then
        return nil, 'core_export_missing'
    end
    local args = { ... }
    local ok, result = pcall(fn, table.unpack(args))
    if not ok then
        local ok2, result2 = pcall(fn, core, table.unpack(args))
        if not ok2 then
            return nil, tostring(result2)
        end
        return result2, nil
    end
    return result, nil
end

local function unwrap(result)
    if type(result) == 'table' and result.ok ~= nil then
        if result.ok then
            return result.data
        end
        return nil
    end
    return result
end

function Core.Resolve()
    local name = DelibNotifications.ResolveCoreResourceName()
    if not name then
        return nil, nil
    end
    if type(exports) ~= 'table' then
        return nil, name
    end
    return exports[name], name
end

function Core.GetOnDutyOfficers()
    local core = Core.Resolve()
    if not core then
        return nil
    end
    local result = callExport(core, 'GetOnDutyOfficers')
    local data = unwrap(result)
    if type(data) ~= 'table' then
        return nil
    end
    return data
end
