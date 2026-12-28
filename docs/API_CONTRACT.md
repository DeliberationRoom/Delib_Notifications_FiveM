# DELIB Notifications Resource Communication Contract

This document is the `v1.0.0` contract for resources that talk to `DELIB_Notifications`. The resource is standalone Lua 5.4 with vanilla HTML/CSS/JS NUI. It has zero ESX, QBCore, `ox_lib`, or `ox_target` dependencies.

`DELIB_Notifications` owns the toast stack, GTA feed parsing, filtering, and the history drawer. `DELIB_Core` remains optional.

## Integration guide

1. `ensure DELIB_Notifications` (or `delib_notifications`).
2. Call client exports for local toasts, or server exports to target players.
3. Prefer `Feed` when you already have GTA-style `~y~` markup.
4. Optional: start `DELIB_Core` / `delib_core` to enable `NotifyDuty` roster lookup and `Config.CoreHooks`.
5. Do not depend on NUI internals. Use the exports and events below.

## Config

| Key | Default | Notes |
| --- | --- | --- |
| `Enabled` | `true` | Master switch. When false, `IsAvailable()` is false. |
| `Silent` | `false` | Hide and drop every notification. |
| `ShowInfo` / `ShowSuccess` / `ShowWarning` / `ShowError` | `true` | Per-type filters. |
| `Hide` | `{}` | Case-insensitive substrings checked against title and message. |
| `Position` | `TopCenter` | Also `BottomCenter`, `TopRight`, `TopLeft`, `BottomRight`, `BottomLeft`. |
| `MaxVisible` | `4` | Clamped `1..8`. Oldest toast is dropped first. |
| `DefaultMs` | `4000` | Used when duration is `nil` or `<= 0`. |
| `Scale` | `1.0` | Clamped `0.5..2.5`. |
| `HistoryMax` | `50` | History ring buffer size. |
| `HistoryKey` | `U` | Letter/number only. Bound with `RegisterKeyMapping`. |
| `DevCommands` | `true` | Enables `/delib_notify_test`. |
| `CoreHooks` | table | Optional `DELIB_Core` listeners. |
| `CoreResourceName` | `DELIB_Core` | Preferred core resource name. |

ConVar overrides use the `delib_notifications_*` names listed in `README.md`.

## Normalization, filtering, and duration

- Type strings: `succ*` / `ok` / `good` → `success`; `warn*` → `warning`; `err*` / `bad` / `fail` → `error`; everything else → `info`.
- Duration is never below `800ms`. `nil` or `<= 0` uses `Config.DefaultMs`.
- A matching `type|title|message` refreshes the existing toast start time and duration instead of stacking a duplicate.

## Feed parser

`Feed(raw, title, durationMs)`:

1. Reads the first GTA color tag: `~r~` error, `~g~` success, `~y~` / `~o~` warning, otherwise info.
2. Strips `~...~` tags and `<br>`.
3. When `title` is empty, parses a leading `Title: message` (2–32 characters before `:`).
4. Defaults the title to `DELIB`.

## Client exports

| Export | Arguments | Result |
| --- | --- | --- |
| `IsAvailable` | | boolean |
| `Notify` | `title, message, toastType, durationMs` | boolean |
| `Feed` | `raw, title, durationMs` | boolean |
| `Info` | `title, message, durationMs` | boolean |
| `Success` | `title, message, durationMs` | boolean |
| `Warning` | `title, message, durationMs` | boolean |
| `Error` | `title, message, durationMs` | boolean |
| `Clear` | | clears visible toasts |
| `GetHistory` | | history array, newest first |
| `ToggleHistory` | | boolean, true when opened |

History records store `timestamp`, `type`, `title`, `message`, and `icon`.

## Server exports

| Export | Arguments |
| --- | --- |
| `Notify` | `target, title, message, toastType, durationMs` |
| `Feed` | `target, raw, title, durationMs` |
| `Info` | `target, title, message, durationMs` |
| `Success` | `target, title, message, durationMs` |
| `Warning` | `target, title, message, durationMs` |
| `Error` | `target, title, message, durationMs` |
| `Clear` | `target` |
| `NotifyDuty` | `title, message, toastType, durationMs, dept` |

`target` accepts a player source id, an array of source ids, or `-1` for broadcast.

`NotifyDuty` sends to on-duty `DELIB_Core` officers, optionally filtered by department. When core is absent, it broadcasts to every client.

## Client events

These events may be fired locally with `TriggerEvent` or from the server with `TriggerClientEvent`:

| Event | Payload |
| --- | --- |
| `delib_notifications:client:notify` | `title, message, toastType, durationMs` |
| `delib_notifications:client:feed` | `raw, title, durationMs` |
| `delib_notifications:client:clear` | none |

## Contextual icons

The NUI picks the first matching keyword rule against `title .. " " .. message`:

`uncuff`, `cuff|arrest|detain`, `k9|sniff|dog`, `bodycam|recording`, `backup|dispatch|officer down|panic`, `pursuit|chase|fleeing`, `spike`, `perimeter|scene`, `field test|reagent|positive|negative`, `inventory|evidence|serial|stolen|trunk|gear|item|loot`, `citation|ticket|fine`, `warning issued|written warning`, `report`, `document|license|licence|registration|\bid\b|identification`, `medical|pulse|injur|ems|ambulance`, `search|frisk|pat`, `free to go|allow|leave|released|dismiss`, `back in the car|return|back seat|placed in`, `speed|radar|lidar|mph|traffic stop|pull over|pullover|vehicle|engine|driver`, `talk|says|conversation`, `tow`.

When no rule matches, the toast uses the type glyph: info `i`, success `✓`, warning `!`, error `✕`.

## DELIB_Core hooks

Runtime detection tries `Config.CoreResourceName`, `DELIB_Core`, and `delib_core`. Hooks are skipped when core is not started or when the matching `Config.CoreHooks` flag is false.

| Flag | Events | Local toast |
| --- | --- | --- |
| `Duty` | `delib_core:officerUpdated` (`duty_on`, `duty_off`) | On/off duty for the local officer |
| `Availability` | `delib_core:officerUpdated` (`availability_changed`) | Availability change for the local officer |
| `TrafficStop` | `trafficStopCreated` / `Updated` / `Ended` | Stops involving the local officer |
| `Pursuit` | `pursuitCreated` / `Updated` / `Ended` | Pursuits involving the local officer |
| `Incident` | `incidentCreated` / `Updated` / `Ended` | Incidents involving the local officer |

Broadcast core events are ignored unless the local player is the lead or a listed participant.

## Controls and NUI

- `U` toggles the history drawer.
- `Escape` or `U` closes the drawer.
- **Clear History** empties the ring buffer.
- NUI focus is released on close and on `onResourceStop`.
