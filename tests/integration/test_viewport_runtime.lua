-- Independent small host contracts. No embedded rich registration or old-owner oracle.
local lu = ...
local Runtime = assert(loadfile("tests/fixtures/viewport_runtime.lua"))()
local Scroll = assert(loadfile("tests/fixtures/viewport_scroll.lua"))()
local Native = assert(loadfile("tests/fixtures/viewport_native.lua"))()
local Widgets = assert(loadfile("tests/fixtures/viewport_widgets.lua"))()
local Profession = assert(loadfile("tests/fixtures/profession_expansion.lua"))()
local Collection = assert(loadfile("tests/fixtures/collection_continuity.lua"))()
local Accounts = assert(loadfile("tests/fixtures/viewport_accounts.lua"))()
local T = {}
local function assertions()
    local failures, last = 0, nil
    local function check(ok, why)
        if not ok then
            failures, last = failures + 1, why
            error("contract assertion: " .. tostring(why), 0)
        end
    end
    return check,
        function(a, b, why)
            check(a == b, why)
        end,
        function()
            return failures, last
        end
end
local function refresh(ns, check, eq)
    return Runtime.BindRefresh({ ns = ns, check = check, eq = eq })
end
local function packs(ns, name)
    local out = {}
    for i = 1, 8 do
        out[i] = {
            { guid = "seed-" .. i, name = name or "Authored", realm = "Synthetic" },
            { skillLineID = 2913, parentID = 773, profession = 13, expansionID = 11 },
            {
                skill = ns.Core.Observation(
                    "observed",
                    { skillLevel = 80, maxSkillLevel = 100, skillModifier = 5 },
                    100,
                    "authored"
                ),
                concentration = ns.Core.Observation("observed", {
                    id = 777,
                    quantity = 500,
                    maxQuantity = 1000,
                    rechargingCycleDurationMS = 100000,
                    rechargingAmountPerCycle = 10,
                }, 100, "authored"),
            },
            100,
            "authored-build",
        }
    end
    return out
end

function T.testInertImportsExactHarnessAndBindWithoutConstruction()
    for _, name in ipairs({
        "viewport_runtime",
        "viewport_scroll",
        "viewport_native",
        "profession_expansion",
        "collection_continuity",
    }) do
        local chunk = assert(loadfile("tests/fixtures/" .. name .. ".lua"))
        setfenv(
            chunk,
            setmetatable({}, {
                __index = function(_, key)
                    error("import read " .. key)
                end,
                __newindex = function(_, key)
                    error("import write " .. key)
                end,
            })
        )
        lu.assertEquals(type(chunk()), "table")
    end
    local output = {}
    local chunk = assert(loadfile("tests/fixtures/viewport_runtime.lua"))
    local ambientPrint = print
    setfenv(
        chunk,
        setmetatable({
            print = function(line)
                output[#output + 1] = line
            end,
        }, { __index = _G })
    )
    local h = chunk().NewHarness()
    lu.assertEquals({ h.counts() }, { 0, 0, 0 })
    h.case("success", function()
        h.check(true)
        local t = {}
        h.eq(t, t)
    end)
    h.case("reference failure", function()
        h.eq({}, {}, "distinct")
    end)
    h.case("continuation", function()
        h.check(true)
    end)
    lu.assertEquals({ h.counts() }, { 2, 1, 4 })
    lu.assertEquals(output[1], "PASS R02 success")
    lu.assertStrContains(output[2], "FAIL R02 reference failure: ")
    lu.assertStrContains(output[2], "distinct:")
    lu.assertStrContains(output[2], "stack traceback:")
    lu.assertEquals(output[3], "PASS R02 continuation")
    lu.assertIs(print, ambientPrint, "scoped output stub never mutates ambient binding")
    local check, eq = assertions()
    local ns = {
        Core = {},
        Storage = {
            New = function()
                error("bind constructed DB")
            end,
        },
        ViewModel = {},
    }
    local r = refresh(ns, check, eq)
    local s = Scroll.Bind({
        refresh = r,
        check = check,
        eq = eq,
        getPacks = function()
            error("bind read packs")
        end,
        installWidgets = function()
            error("bind installed widgets")
        end,
    })
    local n = Native.Bind({
        check = check,
        eq = eq,
        getPacks = function()
            error("bind read native packs")
        end,
    })
    lu.assertEquals(type(s.rich), "function")
    lu.assertEquals(type(n.newview), "function")
    lu.assertEquals(#output, 3, "bind does not register cases")
    local original = function() end
    local object = { method = original }
    lu.assertFalse(pcall(r.withHook, object, "method", function()
        error("setup fault")
    end, function() end))
    lu.assertIs(object.method, original)
    lu.assertFalse(pcall(r.withHook, object, "method", function()
        return function() end
    end, function()
        error("body fault")
    end))
    lu.assertIs(object.method, original)
end

function T.testK09DelegationSuccessOnlyCopiesAndExactRestoration()
    local check, eq = assertions()
    local ns = Runtime.Modules()
    local original, copy, new = ns.Core.Apply, ns.Core.Copy, ns.Collectors.New
    local calls, copies, dbSeen = 0, 0, nil
    ns.Core.Apply = function(db, ...)
        calls = calls + 1
        lu.assertEquals(db.schema, 1)
        if dbSeen then
            lu.assertIs(db, dbSeen)
        else
            dbSeen = db
        end
        return original(db, ...)
    end
    local incoming = ns.Core.Apply
    ns.Core.Copy = function(value, ...)
        if type(value) == "table" and value[1] and value[2] and value[3] and value[4] == 100 then
            copies = copies + 1
        end
        return copy(value, ...)
    end
    local seedChecks = 0
    local result = Scroll.SeedPacks({
        ns = ns,
        check = function(...)
            seedChecks = seedChecks + 1
            check(...)
        end,
        eq = function(...)
            seedChecks = seedChecks + 1
            eq(...)
        end,
    })
    lu.assertEquals(#result, 8)
    lu.assertEquals(calls, 8, "one shared schema1 scan per profession")
    lu.assertEquals(copies, 8)
    lu.assertEquals(seedChecks, 2, "availability and eight-pack assertions only; API equalities are uncounted")
    lu.assertIs(ns.Core.Apply, incoming)
    ns.Core.Apply, ns.Core.Copy = original, copy

    -- Mock only the collector boundary here to check forwarding/rejection explicitly;
    -- the success path above and the topology oracle use genuine scans.
    local generation, reason, delegated = {}, "authored reason", false
    local forwarded, mockCopies = nil, 0
    ns.Core.Apply = function(db, who, id, obs, at, build)
        lu.assertEquals(db.schema, 1)
        lu.assertEquals(at, 100)
        lu.assertEquals(build, "build")
        forwarded = { who, id, obs, at, build }
        delegated = true
        return generation, reason
    end
    incoming = ns.Core.Apply
    ns.Core.Copy = function(value)
        mockCopies = mockCopies + 1
        lu.assertTrue(delegated, "copy only after delegation")
        for i = 1, 5 do
            lu.assertIs(value[i], forwarded[i], "exact forwarded capture input")
        end
        return copy(value)
    end
    ns.Collectors.New = function(env, db)
        return {
            Scan = function()
                delegated = false
                local g, why = ns.Core.Apply(db, { guid = env.UnitGUID("player") }, {}, {}, 100, "build")
                lu.assertIs(g, generation)
                lu.assertEquals(why, reason)
                return true
            end,
        }
    end
    lu.assertEquals(#Accounts.K09Packs(ns, eq), 8)
    lu.assertIs(ns.Core.Apply, incoming)
    generation = nil
    lu.assertEquals(#Accounts.K09Packs(ns, eq), 0, "rejected delegation is not captured")
    lu.assertEquals(mockCopies, 8, "no copy after rejected delegation")
    lu.assertIs(ns.Core.Apply, incoming)
    ns.Core.Apply, ns.Core.Copy, ns.Collectors.New = original, copy, new

    for _, mode in ipairs({ "delegated", "api", "copy", "assertion", "rejection" }) do
        local apiEq = eq
        ns.Core.Apply = function(...)
            if mode == "delegated" then
                error("intended delegated fault")
            end
            if mode == "rejection" then
                return nil, "intended rejection"
            end
            return original(...)
        end
        incoming = ns.Core.Apply
        if mode == "copy" then
            ns.Core.Copy = function(value, ...)
                if type(value) == "table" and value[4] == 100 and value[5] then
                    error("intended capture copy fault")
                end
                return copy(value, ...)
            end
        elseif mode == "api" then
            ns.Collectors.New = function(env, db)
                env.GetServerTime = function()
                    error("intended api fault")
                end
                return new(env, db)
            end
        elseif mode == "assertion" then
            apiEq = function()
                error("intended assertion fault")
            end
        end
        lu.assertFalse(pcall(Accounts.K09Packs, ns, apiEq), mode)
        lu.assertIs(ns.Core.Apply, incoming, mode .. " exact incoming binding")
        ns.Core.Apply, ns.Core.Copy, ns.Collectors.New = original, copy, new
        lu.assertEquals(#Accounts.K09Packs(ns, eq), 8, mode .. " clean same-namespace reuse")
    end
end

function T.testSeedRequiresAnAvailableProducerRatherThanAnEmbeddedRegistry()
    local chunk = assert(loadfile("tests/fixtures/viewport_scroll.lua"))
    setfenv(
        chunk,
        setmetatable({
            loadfile = function(path)
                lu.assertEquals(path, "tests/fixtures/viewport_accounts.lua")
                return function()
                    return {}
                end
            end,
        }, { __index = _G })
    )
    local check, eq = assertions()
    local ok, why = pcall(chunk().SeedPacks, { ns = {}, check = check, eq = eq })
    lu.assertFalse(ok)
    lu.assertStrContains(why, "eight-pack producer available")
end

local function disjoint(a, b)
    local seen, visited = {}, {}
    local function visit(v, record)
        if type(v) ~= "table" or record[v] then
            return
        end
        record[v] = true
        if record == visited then
            lu.assertNil(seen[v], "no mutable table alias between graphs")
        end
        for k, x in next, v do
            visit(k, record)
            visit(x, record)
        end
        visit(getmetatable(v), record)
    end
    visit(a, seen)
    visit(b, visited)
end

function T.testNineModuleNamespacesAndProfessionBindingsAreFresh()
    local a, b = Runtime.Modules(), Runtime.Modules()
    for _, key in ipairs({
        "Core",
        "Storage",
        "Data",
        "Knowledge",
        "Collectors",
        "KnowledgeCheck",
        "Details",
        "ViewModel",
        "Dashboard",
    }) do
        lu.assertEquals(type(a[key]), "table", key)
        lu.assertNotIs(a[key], b[key], key)
        for name, fn in pairs(a[key]) do
            if type(fn) == "function" then
                lu.assertNotIs(fn, b[key][name], key .. "." .. name)
            end
        end
    end
    lu.assertNil(a.SelfTests)
    lu.assertNil(a.Commands)
    lu.assertNil(b.SelfTests)
    lu.assertNil(b.Commands)
    local check, eq = assertions()
    local x = Profession.Bind({ ns = a, check = check, eq = eq })
    local y = Profession.Bind({ ns = b, check = check, eq = eq })
    disjoint(x.specs, y.specs)
    for i, spec in ipairs(x.specs) do
        local env, state = x.api(spec)
        local otherEnv, otherState = y.api(y.specs[i])
        disjoint({ env, state }, { otherEnv, otherState })
        lu.assertEquals(state.at, 100)
        lu.assertFalse(state.staged)
        lu.assertFalse(state.loading)
        lu.assertEquals(state.reads, {})
        lu.assertEquals(state.link, "item:90023:8033:0:0")
        lu.assertEquals(state.slots, i == 4 and { 27, 26 } or i == 5 and { 28, 29, 30 } or { 25, 23, 24 })
        lu.assertFalse(pcall(env.C_TradeSkillUI.GetConcentrationCurrencyID))
        lu.assertEquals(state.concReads, 1)
        lu.assertFalse(pcall(env.C_TooltipInfo.GetInventoryItem, "player", 1))
        for _, schema in ipairs({ 1, 2 }) do
            local values = { x.scan(spec, schema) }
            lu.assertEquals(#values, 5)
            local e, st, collector, g, db = unpack(values)
            lu.assertIs(collector.db, db)
            lu.assertEquals(g.identity, {
                skillLineID = spec[1],
                parentID = spec[2],
                profession = spec[3],
                expansionID = 11,
                name = "Fixture profession",
                expansionName = "Midnight",
            }, "complete identity collected from the fixture API")
            lu.assertEquals(e.GetServerTime(), 100)
            lu.assertNil(st.concReads, "N/A API not queried by scan")
            for _, slot in ipairs(st.reads) do
                lu.assertNotEquals(slot, 1)
            end
            if schema == 1 then
                lu.assertEquals(db.schema, 1)
                lu.assertIs(g, db.characters["PRIVATE-GUID"].professions[spec[1]].active)
            else
                lu.assertNotNil(g)
                lu.assertTrue(a.Storage.IsHandle(db))
                local reopened = a.Storage.Active(db, "PRIVATE-GUID", spec[1])
                lu.assertEquals(g, reopened)
                lu.assertNotIs(g, reopened, "schema2 returns caller-owned projection")
                g.fields.skill.last.value.skillLevel = 99
                lu.assertEquals(a.Storage.Active(db, "PRIVATE-GUID", spec[1]).fields.skill.last.value.skillLevel, 1)
                g.fields.skill.last.value.skillLevel = 1
            end
            local verify = x.unchanged({ db, g })
            verify()
        end
    end
end

function T.testProfessionHarnessCountsAndPcallOutput()
    local output = {}
    local chunk = assert(loadfile("tests/fixtures/profession_expansion.lua"))
    setfenv(
        chunk,
        setmetatable({
            print = function(line)
                output[#output + 1] = line
            end,
        }, { __index = _G })
    )
    local h, other = chunk().NewHarness(), Profession.NewHarness()
    h.case("success", function()
        h.check(true)
        h.eq(1, 1)
    end)
    h.case("failure", function()
        h.eq({}, {}, "distinct")
    end)
    h.case("continuation", function()
        h.check(true)
    end)
    lu.assertEquals({ h.counts() }, { 2, 1, 4 })
    lu.assertEquals({ other.counts() }, { 0, 0, 0 })
    lu.assertEquals(output[1], "PASS P01 success")
    lu.assertStrContains(output[2], "FAIL P01 failure:")
    lu.assertNil(output[2]:find("stack traceback:", 1, true), "pcall, not xpcall")
    lu.assertEquals(output[3], "PASS P01 continuation")
end

function T.testCollectorTupleWidgetsQueueHandoffAndPrivateSessionIsolation()
    for _, native in ipairs({ false, true }) do
        local installs = 0
        local function install(env, equal)
            installs = installs + 1
            lu.assertEquals(type(env.CreateFrame), "nil", "installer before construction")
            if native then
                Widgets.Native(env, function(e)
                    Widgets.Legacy(e, equal)
                end, equal)
            else
                Widgets.Legacy(env, equal)
            end
        end
        local b, other = Collection.New({ installWidgets = install }), Collection.New({ installWidgets = install })
        lu.assertNotIs(b.NS.Commands.New, other.NS.Commands.New)
        lu.assertNil(b.NS.SelfTests)
        lu.assertEquals({ b.counts() }, { 0, 0, 0 })
        lu.assertEquals({ other.counts() }, { 0, 0, 0 })
        local values = { b.setup() }
        lu.assertEquals(#values, 12)
        local ui, r, st, env, root, cmd, scan, frame, finish, w, step, queue = unpack(values)
        lu.assertEquals(installs, 1)
        lu.assertEquals(#ui.rows, 46)
        lu.assertEquals(#ui.widgets, 12)
        lu.assertEquals(ui.viewport.kind, native and "ScrollFrame" or "Frame")
        lu.assertEquals(w.row.guid, "PRIVATE-GUID")
        lu.assertEquals(w.row.id, 2913)
        lu.assertIs(cmd.collector, r)
        lu.assertIs(cmd.dashboard, ui)
        local function scannedWidget()
            local found
            for index, widget in ipairs(ui.widgets) do
                lu.assertIs(widget.row, ui.rows[ui.offset + index], "current published physical binding")
                if widget.row.guid == "PRIVATE-GUID" and widget.row.id == 2913 then
                    lu.assertNil(found, "exactly one visible scanned profession")
                    found = widget
                end
            end
            lu.assertNotNil(found, "scanned profession remains in the current viewport")
            return found
        end
        lu.assertIs(scannedWidget(), w, "setup returns the initial scanned widget")
        local initialRows = ui.rows
        local verifyInitialRows = b.unchanged(initialRows)
        b.indicators(w, true, true)
        ui:Refresh()
        cmd:Event("CURRENCY_DISPLAY_UPDATE", 777)
        lu.assertTrue(#queue > 0)
        b.noReset(w, frame, true)
        b.noReset(w, step, true)
        st.at = 210
        scan()
        b.indicators(w, true, false, "100/1000")
        finish()
        lu.assertNotIs(ui.rows, initialRows, "finished build publishes new rows")
        verifyInitialRows()
        -- A completed publication may assign different native pool slots. The
        -- setup-time widget belongs to the initial paint, not all future paints.
        w = scannedWidget()
        b.indicators(w, true, false, "100/1000")
        local start = r.StartLoads
        b.renew(r, st, 220, 230)
        lu.assertIs(r.StartLoads, start)
        lu.assertNotNil(ui.buildJob, "renewed scan starts a pending handoff")
        lu.assertTrue(ui.retained, "renewal retains the preceding completed paint")
        b.indicators(w, true, true, "~110/1000")
        local pendingJob = ui.buildJob
        local verifyFaultGraph = b.unchanged({ root, r.fresh, ui.rows })
        local read = r.Scan
        r.Scan = function()
            error("intended renew fault")
        end
        local renewed, fault = pcall(b.renew, r, st, 240, 250)
        r.Scan = read
        lu.assertFalse(renewed)
        lu.assertStrContains(tostring(fault), "intended renew fault")
        lu.assertIs(r.StartLoads, start)
        lu.assertIs(ui.buildJob, pendingJob, "failed renewal never publishes or replaces the handoff")
        b.indicators(w, true, true, "~110/1000")
        verifyFaultGraph()
        local value = env.GetServerTime
        lu.assertFalse(pcall(b.hook, env, "GetServerTime", function()
            return function() end
        end, function()
            error("intended hook fault")
        end))
        lu.assertIs(env.GetServerTime, value)
        local again, separate = { b.setup() }, { other.setup("unknown") }
        disjoint({ env, st, root, queue }, { again[4], again[3], again[5], again[12] })
        disjoint({ env, st, root, queue }, { separate[4], separate[3], separate[5], separate[12] })
        other.indicators(separate[10], true, false, "?")
        local prior = { other.counts() }
        b.check(true)
        lu.assertEquals({ other.counts() }, prior)
        lu.assertEquals(installs, 3)
    end
end

function T.testRefreshTupleCountersIsolationAndRealSettleCallback()
    local check, eq = assertions()
    local a, b = Runtime.Modules(), Runtime.Modules()
    lu.assertNotIs(a.Core.Copy, b.Core.Copy)
    local r, other = refresh(a, check, eq), refresh(b, check, eq)
    local values = { r.fixture() }
    lu.assertEquals(#values, 7)
    local ui, e, c, state, root, settle, step = unpack(values)
    local second = { other.fixture(true) }
    disjoint({ root, c.db, ui.rows, e, state }, { second[5], second[3].db, second[1].rows, second[2], second[4] })
    lu.assertEquals(#ui.rows, 46)
    lu.assertEquals(#ui.widgets, 12)
    lu.assertEquals(ui.rows[1].guid, "own")
    lu.assertEquals(ui.rows[2].guid, "own")
    lu.assertEquals(root.characters.own.name, "Fixture2")
    lu.assertNil(second[1].rows[1].concentrationValue, "noConcentration recipe")
    local clocks, guids = state.clockReads, state.guidReads
    state.at = 211
    lu.assertEquals(c:Now(), 211)
    lu.assertEquals(state.clockReads, clocks + 1)
    lu.assertEquals(e.UnitGUID(), "own")
    lu.assertEquals(state.guidReads, guids + 1)
    lu.assertFalse(pcall(c.Scan))
    ui:Refresh()
    local callbacks = 0
    settle(function()
        callbacks = callbacks + 1
    end)
    lu.assertTrue(callbacks > 0)
    lu.assertNil(ui.buildJob)
    ui:Refresh()
    lu.assertNotNil(ui.buildJob, "returned step requires an active build")
    step()
    settle()
    lu.assertNil(ui.buildJob)
    lu.assertTrue(ui.completed and not ui.retained)
    local token = a.Storage.Token(c.db, "own", 2906)
    local verify = r.unchanged({ root, c.fresh, ui.rows })
    verify()
    lu.assertIs(a.Storage.Token(c.db, "own", 2906), token)
    local old = root.characters.own.name
    root.characters.own.name = "changed"
    lu.assertFalse(pcall(verify))
    root.characters.own.name = old
    verify()
    local later = { r.fixture() }
    lu.assertEquals(later[5].characters.own.name, "Fixture2")
    disjoint(root, later[5])
end

function T.testLatePacksInstallersClockWorkSurfaceAndSameInstanceFaultRestoration()
    local check, eq, failures = assertions()
    local ns = Runtime.Modules()
    local r = refresh(ns, check, eq)
    local live = packs(ns)
    local installer = function(e)
        Widgets.Legacy(e, eq)
    end
    local s = Scroll.Bind({
        refresh = r,
        check = check,
        eq = eq,
        getPacks = function()
            return live
        end,
        installWidgets = function(e)
            installer(e)
        end,
    })
    live = packs(ns, "Rebound")
    local rich, re, rc, rs, rr = s.rich(16)
    lu.assertEquals(rich.rows[1].name, "Rebound")
    lu.assertEquals(rich.viewport.kind, "Frame")
    lu.assertNil(rs.clocks)
    rs.at = 219
    lu.assertEquals(rc:Now(), 219)
    lu.assertNil(rs.clocks, "rich clock has no native counter")
    local legacy = installer
    installer = function(e)
        Widgets.Native(e, legacy, eq)
    end
    local originalWidgets = installer
    local setters = 0
    installer = function(e)
        originalWidgets(e)
        local m = getmetatable(e.UIParent).__index
        local set = m.SetText
        m.SetText = function(...)
            setters = setters + 1
            return set(...)
        end
    end
    local nativeRich = s.rich(16)
    lu.assertEquals(nativeRich.viewport.kind, "ScrollFrame", "rich consults replacement installer")
    lu.assertTrue(setters > 0, "transaction-style wrapper sees initial publication")
    installer = originalWidgets
    local n = Native.Bind({
        check = check,
        eq = eq,
        getPacks = function()
            return live
        end,
        installNativeWidgets = function(e)
            installer(e)
        end,
        installLegacyWidgets = legacy,
    })
    local ui, e, c, state, root, viewNS, settle = n.newview(12)
    local old, oe, oc, os, oldRoot, oldNS = n.newview(12, nil, true)
    lu.assertNil(viewNS.SelfTests)
    lu.assertNil(viewNS.Commands)
    lu.assertNil(oldNS.SelfTests)
    lu.assertNil(oldNS.Commands)
    lu.assertEquals(type(settle), "function")
    lu.assertNotIs(viewNS.Core.Copy, oldNS.Core.Copy)
    disjoint({ root, c.db, ui.rows, e, state }, { oldRoot, oc.db, old.rows, oe, os })
    lu.assertEquals(ui.viewport.kind, "ScrollFrame")
    lu.assertEquals(old.viewport.kind, "Frame")
    lu.assertTrue(n.clipped(ui, ui.widgets[1]))
    local clocks = state.clocks
    state.at = 212
    lu.assertEquals(c:Now(), 212)
    lu.assertEquals(state.clocks, clocks + 1)
    n.equivalent(n.surface(ui), n.surface(old))
    lu.assertFalse(pcall(n.private, function() end, "native"), "private is immediate, not recursive")
    local function red(label, inject, restore, worker)
        local before = failures()
        local ok, why = xpcall(function()
            inject()
            local success, reason = pcall(worker)
            lu.assertFalse(success)
            local count, last = failures()
            lu.assertEquals(count, before + 1)
            lu.assertStrContains(last, label)
            lu.assertStrContains(tostring(reason), "contract assertion:")
        end, debug.traceback)
        restore()
        if not ok then
            error(why, 0)
        end
        worker()
        lu.assertEquals(failures(), before + 1, "same instance restored GREEN")
    end
    local binding = rich.widgets[1].row
    local function bindings()
        for i, w in ipairs(rich.widgets) do
            eq(w.row, rich.rows[rich.offset + i], "exact binding")
        end
    end
    red("exact binding", function()
        rich.widgets[1].row = rich.rows[2]
    end, function()
        rich.widgets[1].row = binding
    end, bindings)
    local stats = s.observe(rich, re, rc, function()
        s.wheel(rich)
        rich.frame.scripts.OnUpdate(rich.frame, 0)
    end)
    s.assertReadyStats(stats, 1)
    red("one clock per paint", function()
        stats.Clock = 2
    end, function()
        stats.Clock = 1
    end, function()
        s.assertReadyStats(stats, 1)
    end)
    local before = n.surface(ui)
    local part = ui.widgets[1].cells[1].label
    local width = part.width
    red("surface", function()
        part.width = width + 1
    end, function()
        part.width = width
    end, function()
        n.equivalent(n.surface(ui), before)
    end)
    local sort, copy, now, render = table.sort, ns.Core.Copy, rc.Now, rich.Render
    lu.assertFalse(pcall(s.observe, rich, re, rc, function()
        error("intended observer body fault")
    end))
    lu.assertIs(table.sort, sort)
    lu.assertIs(ns.Core.Copy, copy)
    lu.assertIs(rc.Now, now)
    lu.assertIs(rich.Render, render)
    s.uiProof(rich, rc, rr)()
end

return T
