-- Standalone Lua 5.4 test runner for DELIB_Notifications v1.0.0

dofile('config.lua')
dofile('shared/constants.lua')
dofile('shared/normalize.lua')
dofile('shared/filter.lua')
dofile('shared/feed.lua')
dofile('shared/icons.lua')
dofile('shared/store.lua')
dofile('shared/history.lua')

local passed = 0
local failed = 0
local failures = {}

local function assertEqual(actual, expected, msg)
    if actual ~= expected then
        error(('%s (expected %s, got %s)'):format(
            msg or 'assertEqual failed',
            tostring(expected),
            tostring(actual)
        ), 2)
    end
end

local function assertTrue(cond, msg)
    if not cond then
        error(msg or 'assertTrue failed', 2)
    end
end

local function assertNil(value, msg)
    if value ~= nil then
        error(('%s (got %s)'):format(msg or 'assertNil failed', tostring(value)), 2)
    end
end

local function test(name, fn)
    local ok, err = xpcall(fn, debug.traceback)
    if ok then
        passed = passed + 1
        print(('[PASS] %s'):format(name))
    else
        failed = failed + 1
        failures[#failures + 1] = { name = name, err = err }
        print(('[FAIL] %s\n%s'):format(name, tostring(err)))
    end
end

local Normalize = DelibNotifications.Normalize
local Filter = DelibNotifications.Filter
local Feed = DelibNotifications.FeedParser
local Icons = DelibNotifications.Icons
local Store = DelibNotifications.Store
local History = DelibNotifications.History

test('normalizes success aliases', function()
    assertEqual(Normalize.Type('success'), 'success')
    assertEqual(Normalize.Type('SUCCESSFUL'), 'success')
    assertEqual(Normalize.Type('succ'), 'success')
    assertEqual(Normalize.Type('ok'), 'success')
    assertEqual(Normalize.Type('good'), 'success')
end)

test('normalizes warning aliases', function()
    assertEqual(Normalize.Type('warning'), 'warning')
    assertEqual(Normalize.Type('warn'), 'warning')
    assertEqual(Normalize.Type('WARNED'), 'warning')
end)

test('normalizes error aliases', function()
    assertEqual(Normalize.Type('error'), 'error')
    assertEqual(Normalize.Type('err'), 'error')
    assertEqual(Normalize.Type('bad'), 'error')
    assertEqual(Normalize.Type('fail'), 'error')
    assertEqual(Normalize.Type('failed'), 'info')
end)

test('normalizes unknown types to info', function()
    assertEqual(Normalize.Type(nil), 'info')
    assertEqual(Normalize.Type(''), 'info')
    assertEqual(Normalize.Type('info'), 'info')
    assertEqual(Normalize.Type('notice'), 'info')
end)

test('clamps duration and uses default', function()
    assertEqual(Normalize.Duration(nil, 4000), 4000)
    assertEqual(Normalize.Duration(0, 4000), 4000)
    assertEqual(Normalize.Duration(-10, 4000), 4000)
    assertEqual(Normalize.Duration(200, 4000), 800)
    assertEqual(Normalize.Duration(1500, 4000), 1500)
end)

test('clamps max visible, scale, and position', function()
    assertEqual(Normalize.MaxVisible(0), 1)
    assertEqual(Normalize.MaxVisible(4), 4)
    assertEqual(Normalize.MaxVisible(99), 8)
    assertEqual(Normalize.Scale(0.1), 0.5)
    assertEqual(Normalize.Scale(1.0), 1.0)
    assertEqual(Normalize.Scale(9), 2.5)
    assertEqual(Normalize.Position('bottomright'), 'BottomRight')
    assertEqual(Normalize.Position('nope'), 'TopCenter')
end)

test('history key accepts only letter or number', function()
    assertEqual(Normalize.HistoryKey('U'), 'U')
    assertEqual(Normalize.HistoryKey('u'), 'U')
    assertEqual(Normalize.HistoryKey('7'), '7')
    assertEqual(Normalize.HistoryKey('-'), 'U')
    assertEqual(Normalize.HistoryKey('OEM_PLUS'), 'U')
end)

test('filter respects silent and type flags', function()
    local settings = {
        Silent = false,
        ShowInfo = true,
        ShowSuccess = true,
        ShowWarning = false,
        ShowError = true,
        Hide = {},
    }
    assertTrue(Filter.Allows('A', 'B', 'info', settings))
    assertTrue(not Filter.Allows('A', 'B', 'warning', settings))
    settings.Silent = true
    assertTrue(not Filter.Allows('A', 'B', 'info', settings))
end)

test('filter hide list is case-insensitive on title and message', function()
    local settings = {
        Silent = false,
        ShowInfo = true,
        ShowSuccess = true,
        ShowWarning = true,
        ShowError = true,
        Hide = { 'Radar ON', 'k9' },
    }
    assertTrue(not Filter.Allows('Radar', 'radar on now', 'info', settings))
    assertTrue(not Filter.Allows('DELIB K9', 'ready', 'success', settings))
    assertTrue(Filter.Allows('Dispatch', 'Unit available', 'info', settings))
end)

test('feed parser reads color tags and strips markup', function()
    local parsed = Feed.Parse('~y~DELIB K9~w~: no K9 deployed.')
    assertEqual(parsed.type, 'warning')
    assertEqual(parsed.title, 'DELIB K9')
    assertEqual(parsed.message, 'no K9 deployed.')

    parsed = Feed.Parse('~r~Stop: vehicle fled.')
    assertEqual(parsed.type, 'error')
    assertEqual(parsed.title, 'Stop')
    assertEqual(parsed.message, 'vehicle fled.')

    parsed = Feed.Parse('~g~Done<br>and clear')
    assertEqual(parsed.type, 'success')
    assertEqual(parsed.title, 'DELIB')
    assertEqual(parsed.message, 'Done and clear')

    parsed = Feed.Parse('~o~Caution ahead')
    assertEqual(parsed.type, 'warning')
end)

test('feed parser keeps an explicit title and rejects blank raw', function()
    local parsed = Feed.Parse('~b~plain text', 'Radio')
    assertEqual(parsed.title, 'Radio')
    assertEqual(parsed.message, 'plain text')
    assertEqual(parsed.type, 'info')
    assertNil(Feed.Parse('   '))
    assertNil(Feed.Parse(nil))
end)

test('feed parser ignores titles outside 2..32 chars', function()
    local parsed = Feed.Parse('A: too short')
    assertEqual(parsed.title, 'DELIB')
    assertEqual(parsed.message, 'A: too short')

    local longTitle = string.rep('X', 33) .. ': message'
    parsed = Feed.Parse(longTitle)
    assertEqual(parsed.title, 'DELIB')
end)

test('store refreshes duplicates instead of stacking', function()
    Store.Reset()
    Store.Configure(4)
    local first = Store.Add('Title', 'Message', 'info', 4000, 1000)
    local second, refreshed = Store.Add('Title', 'Message', 'info', 2500, 1800)
    assertTrue(refreshed)
    assertEqual(Store.Count(), 1)
    assertEqual(second.id, first.id)
    assertEqual(second.start, 1800)
    assertEqual(second.durationMs, 2500)
end)

test('store evicts oldest toast when MaxVisible is exceeded', function()
    Store.Reset()
    Store.Configure(2)
    Store.Add('One', 'A', 'info', 4000, 1)
    Store.Add('Two', 'B', 'info', 4000, 2)
    local _, _, evicted = Store.Add('Three', 'C', 'info', 4000, 3)
    assertEqual(Store.Count(), 2)
    assertEqual(#evicted, 1)
    assertEqual(evicted[1].title, 'One')
    local snap = Store.Snapshot(3)
    assertEqual(snap[1].title, 'Two')
    assertEqual(snap[2].title, 'Three')
end)

test('store drops expired toasts on snapshot', function()
    Store.Reset()
    Store.Configure(4)
    Store.Add('Keep', 'later', 'info', 4000, 1000)
    Store.Add('Gone', 'soon', 'info', 800, 1000)
    local snap = Store.Snapshot(1900)
    assertEqual(#snap, 1)
    assertEqual(snap[1].title, 'Keep')
end)

test('history ring buffer keeps newest first and drops overflow', function()
    History.Reset()
    History.Configure(3)
    History.Add({ timestamp = 1, type = 'info', title = 'A', message = 'one', icon = nil })
    History.Add({ timestamp = 2, type = 'success', title = 'B', message = 'two', icon = 'ped__arrest' })
    History.Add({ timestamp = 3, type = 'warning', title = 'C', message = 'three', icon = nil })
    History.Add({ timestamp = 4, type = 'error', title = 'D', message = 'four', icon = nil })
    local items = History.GetAll()
    assertEqual(#items, 3)
    assertEqual(items[1].title, 'D')
    assertEqual(items[2].title, 'C')
    assertEqual(items[3].title, 'B')
    History.Clear()
    assertEqual(History.Count(), 0)
end)

test('keyword icon matching uses first rule and word boundary for id', function()
    assertEqual(Icons.Match('Custody', 'Suspect uncuffed'), 'ped__uncuff')
    assertEqual(Icons.Match('Custody', 'Suspect cuffed'), 'ped__arrest')
    assertEqual(Icons.Match('K9', 'Dog sniff started'), 'self__k9')
    assertEqual(Icons.Match('Unit', 'Bodycam recording'), 'self__bodycam_start_recording')
    assertEqual(Icons.Match('Dispatch', 'Officer down panic'), 'ped__request_backup')
    assertEqual(Icons.Match('Radio', 'Suspect fleeing pursuit'), 'backup__pursuit')
    assertEqual(Icons.Match('Unit', 'Spike strips deployed'), 'backup__spike_strips')
    assertEqual(Icons.Match('Scene', 'Set perimeter'), 'ped__set_scene_perimeter')
    assertEqual(Icons.Match('NIK', 'Field test positive'), 'trunk__field_test')
    assertEqual(Icons.Match('Trunk', 'Evidence item logged'), 'trunk__evidence_inventory')
    assertEqual(Icons.Match('Cite', 'Citation issued'), 'ped__hand_citation')
    assertEqual(Icons.Match('Stop', 'Written warning issued'), 'ped__hand_warning')
    assertEqual(Icons.Match('MDT', 'Report filed'), 'ped__hand_report')
    assertEqual(Icons.Match('Stop', 'Show ID please'), 'ped__check_id')
    assertEqual(Icons.Match('Stop', 'Check identification'), 'ped__check_id')
    assertNil(Icons.Match('Hidden', 'nothing relevant here'))
    assertEqual(Icons.Match('Aid', 'Medical pulse check'), 'ped__medical_check')
    assertEqual(Icons.Match('Contact', 'Frisk and search'), 'ped__search')
    assertEqual(Icons.Match('Stop', 'Driver is free to go'), 'traffic_stop__allow_to_leave')
    assertEqual(Icons.Match('Custody', 'Placed in the back seat'), 'ped__return_to_vehicle')
    assertEqual(Icons.Match('Radar', 'LIDAR speed 70 mph'), 'traffic_stop__vehicle')
    assertEqual(Icons.Match('Contact', 'Suspect says wait'), 'ped__talk')
    assertEqual(Icons.Match('Unit', 'Tow requested'), 'backup__tow')
end)

test('id word boundary does not match inside other words', function()
    assertNil(Icons.Match('Valid', 'hidden rapid'))
end)

test('icon rules cover all 21 contextual keys', function()
    assertEqual(#DelibNotifications.IconRules, 21)
end)

print(('=== DELIB_Notifications v1.0.0 Tests: %d passed, %d failed ==='):format(passed, failed))
if failed > 0 then
    os.exit(1)
end
