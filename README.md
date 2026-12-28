# DELIB Notifications (FiveM)

Standalone toast stack and notification history drawer for FiveM, ported from Hanson's LSPDFR `DELIB_Notifications` plugin.

Navy cards, type accents, contextual icons, slide-in, countdown, duplicate refresh, and a `U` history drawer. Zero framework dependencies: no ESX, QBCore, `ox_lib`, or `ox_target`.

The full export, event, config, and `DELIB_Core` hook contract lives in [`docs/API_CONTRACT.md`](docs/API_CONTRACT.md).

## Installation

1. Place this folder in the FiveM server `resources/` directory. The resource name can be `DELIB_Notifications` or `delib_notifications`.
2. Add it to `server.cfg`:

```cfg
ensure DELIB_Notifications
```

3. Optional: start `DELIB_Core` / `delib_core` first if you want duty, traffic-stop, pursuit, and incident toasts. The resource works 100% standalone when core is absent.

## Configuration

Edit `config.lua` or override with replicated ConVars (`setr`):

| Config | ConVar | Default |
| --- | --- | --- |
| `Enabled` | `delib_notifications_enabled` | `true` |
| `Silent` | `delib_notifications_silent` | `false` |
| `ShowInfo` | `delib_notifications_show_info` | `true` |
| `ShowSuccess` | `delib_notifications_show_success` | `true` |
| `ShowWarning` | `delib_notifications_show_warning` | `true` |
| `ShowError` | `delib_notifications_show_error` | `true` |
| `Hide` | `delib_notifications_hide` | `{}` |
| `Position` | `delib_notifications_position` | `TopCenter` |
| `MaxVisible` | `delib_notifications_max_visible` | `4` |
| `DefaultMs` | `delib_notifications_default_ms` | `4000` |
| `Scale` | `delib_notifications_scale` | `1.0` |
| `HistoryMax` | `delib_notifications_history_max` | `50` |
| `DevCommands` | `delib_notifications_dev_commands` | `true` |

`HistoryKey` is `U` and is registered with `RegisterKeyMapping`. Use letter or number keys only.

Positions: `TopCenter`, `BottomCenter`, `TopRight`, `TopLeft`, `BottomRight`, `BottomLeft`.

## Usage

Press `U` to toggle the history drawer. `Escape` or `U` closes it. **Clear History** empties the ring buffer. NUI focus is released on close and on resource stop.

Developer preview (when `Config.DevCommands = true`):

```
/delib_notify_test
```

That command previews all four types, contextual icons, `Feed` parsing, and duplicate refresh.

### Client

```lua
exports['DELIB_Notifications']:Notify('Traffic Stop', 'Driver license requested.', 'info', 4000)
exports['DELIB_Notifications']:Feed('~y~DELIB K9~w~: no K9 deployed.')
exports['DELIB_Notifications']:Success('Custody', 'Suspect cuffed.')
```

### Server

```lua
exports['DELIB_Notifications']:Notify(source, 'Dispatch', 'Return to station.', 'info', 4000)
exports['DELIB_Notifications']:Notify(-1, 'Alert', 'Citywide notice.', 'warning', 5000)
exports['DELIB_Notifications']:NotifyDuty('Watch', 'Briefing in 5 minutes.', 'info', 4000, 'LSPD')
```

`target` may be a player source id, an array of source ids, or `-1` for broadcast.

## Tests

From the resource root:

```bash
luac5.4 -p config.lua fxmanifest.lua shared/*.lua client/*.lua server/*.lua tests/*.lua
lua5.4 tests/run_tests.lua
node --check html/app.js
```
