DelibNotifications = DelibNotifications or {}

local Nui = {}
DelibNotifications.Nui = Nui

local historyOpen = false

local function send(payload)
    SendNUIMessage(payload)
end

function Nui.PushConfig()
    send({
        action = 'config',
        position = DelibNotifications.Normalize.Position(Config.Position),
        scale = DelibNotifications.Normalize.Scale(Config.Scale),
        maxVisible = DelibNotifications.Normalize.MaxVisible(Config.MaxVisible),
    })
end

function Nui.Notify(toast)
    send({
        action = 'notify',
        toast = {
            id = toast.id,
            title = toast.title,
            message = toast.message,
            type = toast.type,
            durationMs = toast.durationMs,
            icon = toast.icon,
        },
    })
end

function Nui.Remove(id)
    send({ action = 'remove', id = id })
end

function Nui.Clear()
    send({ action = 'clear' })
end

function Nui.SetPaused(paused)
    send({ action = 'paused', value = paused == true })
end

function Nui.IsHistoryOpen()
    return historyOpen
end

function Nui.OpenHistory()
    historyOpen = true
    SetNuiFocus(true, true)
    send({
        action = 'history',
        open = true,
        items = DelibNotifications.History.GetAll(),
    })
end

function Nui.CloseHistory()
    if not historyOpen then
        SetNuiFocus(false, false)
        return
    end
    historyOpen = false
    SetNuiFocus(false, false)
    send({
        action = 'history',
        open = false,
        items = {},
    })
end

function Nui.RefreshHistory()
    if not historyOpen then
        return
    end
    send({
        action = 'history',
        open = true,
        items = DelibNotifications.History.GetAll(),
    })
end

function Nui.ReleaseFocus()
    historyOpen = false
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)
    send({ action = 'history', open = false, items = {} })
    send({ action = 'clear' })
end
