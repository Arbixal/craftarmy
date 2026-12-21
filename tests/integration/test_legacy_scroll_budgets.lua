local lu = ...
local Factory = assert(loadfile("tests/fixtures/legacy_scroll.lua"))()
local Observer = assert(loadfile("tests/fixtures/legacy_scroll_observer.lua"))()
local eq = lu.assertIs
local function check(value, message)
    lu.assertTrue(not not value, message)
end
local F = Factory.Bind({ eq = eq, check = check })
local T = {}

local function fixture(count, path, mode)
    return F.New(count or 48, path or "legacy", mode)
end
local function guard(f)
    return F.Unchanged(f.root, f.collector.fresh, f.ui.rows)
end
local function bounds(s, paints, checks, widgets)
    eq(s.Render, paints, "actual paints")
    check(s.Check <= checks, "root certification budget")
    check(s.widget <= widgets, "widget budget")
    eq(s.Clock, paints, "one clock per legacy paint")
    check(s.Estimate <= 12 * paints, "bounded estimates")
    for _, name in ipairs({ "Active", "Read", "Heavy", "Build", "Sort", "Create" }) do
        eq(s[name], 0, "no " .. name)
    end
end
local function expectFailure(body, message)
    local ok, why = pcall(body)
    eq(ok, false, "expected intended failure")
    check(tostring(why):find(message, 1, true) ~= nil, tostring(why))
end
local function hookTuple()
    local hook, mask, count = debug.gethook()
    return { hook = hook, mask = mask, count = count }
end
local function sameHook(before)
    local after = hookTuple()
    eq(after.hook, before.hook, "hook identity restored")
    eq(after.mask, before.mask, "hook mask restored")
    eq(after.count, before.count, "hook count restored")
end
local function burst(f)
    local ui, before = f.ui, nil
    ui:ScrollTo(0)
    local verify = guard(f)
    local s = Observer.Capture(f).Work(function()
        for _ = 1, 5 do
            F.Wheel(ui)
        end
        before = ui.offset
        F.Frame(ui)
    end)
    eq(before, 0, "no pre-frame movement")
    eq(ui.offset, 15, "burst destination")
    bounds(s, 1, 64, 700)
    verify()
end
local function direct(f, setup)
    local ui = f.ui
    ui:ScrollTo(0)
    local verify = guard(f)
    local s = Observer.Capture(f).Work(function()
        ui:ScrollTo(3)
    end, setup)
    eq(ui.offset, 3, "direct destination")
    bounds(s, 1, 24, 700)
    verify()
end

for _, path in ipairs({ "legacy", "fallback" }) do
    for _, count in ipairs({ 48, 96 }) do
        T["testBurst_" .. path .. count] = function()
            burst(fixture(count, path))
        end
        T["testDirect_" .. path .. count] = function()
            direct(fixture(count, path))
        end
    end
    T["testCompleteWorkloadsAndExactSizeInvariance_" .. path] = function()
        local previous
        for _, count in ipairs({ 48, 96 }) do
            local f = fixture(count, path)
            local ui, verify, observer = f.ui, guard(f), Observer.Capture(f)
            local all = {}
            all.single = observer.Work(function()
                F.Wheel(ui)
                F.Frame(ui)
            end)
            bounds(all.single, 1, 24, 700)
            all.cold5 = observer.Work(function()
                for _ = 1, 5 do
                    F.Wheel(ui)
                    F.Frame(ui)
                end
            end)
            bounds(all.cold5, 5, 120, 3500)
            all.warm10 = observer.Work(function()
                for i = 1, 10 do
                    F.Wheel(ui, i % 2 == 1 and 1 or -1)
                    F.Frame(ui)
                end
            end)
            bounds(all.warm10, 10, 240, 7000)
            all.drag100 = observer.Work(function()
                for i = 1, 100 do
                    ui:QueueScroll(20 + i % 10)
                end
                F.Frame(ui)
            end)
            bounds(all.drag100, 1, 640, 700)
            eq(ui.offset, 20, "drag final destination")
            if previous then
                for name, stats in pairs(all) do
                    for category, value in pairs(stats) do
                        eq(value, previous[name][category], "exact size invariant " .. name .. "/" .. category)
                    end
                end
            end
            previous = all
            verify()
        end
    end
end

function T.testHealthyNativeControl()
    for _, count in ipairs({ 48, 96 }) do
        local f = fixture(count, "native")
        local ui, verify = f.ui, guard(f)
        local before
        local s = Observer.Capture(f).Work(function()
            for _ = 1, 5 do
                F.Wheel(ui)
            end
            before = ui.offset
            F.Frame(ui)
        end)
        eq(before, 0, "native no pre-frame movement")
        eq(ui.offset, 15, "native burst destination")
        eq(s.Render, 0, "native has no Render")
        check(s.Check <= 24, "native Check budget")
        verify()
    end
end

local function rounded(f)
    local ui = f.ui
    ui:ScrollTo(0)
    F.Wheel(ui, -0.2)
    F.Wheel(ui, -0.2)
    F.Frame(ui)
    eq(ui.offset, math.min(2, math.max(0, #ui.rows - 12)), "round EACH accepted notch")
end
local function inputs(f)
    local ui, limit = f.ui, math.max(0, #f.ui.rows - 12)
    local verify = guard(f)
    for _, invalid in ipairs({ 0, 0 / 0, math.huge, -math.huge, false, "3" }) do
        F.Wheel(ui, invalid)
    end
    F.Frame(ui)
    eq(ui.offset, 0, "invalid wheel ignored")
    rounded(f)
    ui:ScrollTo(0)
    F.Wheel(ui, -10000)
    F.Wheel(ui, 1)
    F.Frame(ui)
    eq(ui.offset, math.max(0, limit - 3), "clamp EACH notch")
    ui:ScrollTo(0)
    ui:QueueScroll(limit)
    F.Wheel(ui)
    F.Frame(ui)
    eq(ui.offset, math.min(3, limit), "wheel replaces drag")
    F.Wheel(ui)
    ui:QueueScroll(limit)
    F.Frame(ui)
    eq(ui.offset, limit, "drag replaces wheel")
    ui:ScrollTo(0)
    F.Wheel(ui)
    F.Wheel(ui, 1)
    F.Frame(ui)
    eq(ui.offset, 0, "idle reversal cancelled")
    F.Wheel(ui)
    ui:ScrollTo(0)
    F.Frame(ui)
    eq(ui.offset, 0, "unchanged direct cancels wheel")
    if #ui.rows > 12 then
        local before
        local s = Observer.Capture(f).Work(function()
            F.Wheel(ui)
            before = ui.offset
            F.Frame(ui)
            F.Frame(ui)
        end)
        eq(before, 0, "drain awaits frame")
        eq(s.Render, 1, "one drain across two frames")
        eq(ui.offset, math.min(3, limit), "drain destination")
    end
    verify()
end
for _, path in ipairs({ "legacy", "fallback" }) do
    T["testRoundingClampsCancellationAllSizes_" .. path] = function()
        for _, count in ipairs({ 0, 1, 12, 13, 48, 96, 240 }) do
            inputs(fixture(count, path))
        end
    end
end

local function nextFrame(f, boundary)
    local ui, collector, ns = f.ui, f.collector, f.ns
    ui:ScrollTo(0)
    local fired, painted = false, false
    Factory.Restoring(function(replace)
        replace(ui.rowRange, "hook", function(_, key)
            if key == "SetText" then
                painted = true
            end
        end)
        local owner, key = collector, "Now"
        if boundary == "setter" then
            owner, key = ui.rowRange, "SetText"
        elseif boundary == "final" then
            owner, key = ns.Storage, "Check"
        end
        local original, nested
        original = owner[key]
        replace(owner, key, function(...)
            if not fired and (boundary ~= "final" or painted) then
                fired = true
                ui:QueueScroll(0)
                F.Frame(ui)
                nested = ui.offset
            end
            return original(...)
        end)
        F.Wheel(ui)
        F.Frame(ui)
        check(fired, "reentry boundary reached")
        eq(nested, 3, "no recursive drain")
        eq(ui.offset, 3, "queued target waits NEXT frame")
    end)
    F.Frame(ui)
    eq(ui.offset, 0, "queued target on NEXT frame")
end

for _, path in ipairs({ "legacy", "fallback" }) do
    T["testClockTimerAndPostcommitScheduling_" .. path] = function()
        for _, elapsed in ipairs({ 30, -1, false, 0 / 0, math.huge }) do
            local f = fixture(48, path)
            local verify = guard(f)
            local s = Observer.Capture(f).Work(function()
                F.Wheel(f.ui)
                F.Frame(f.ui, elapsed)
                F.Frame(f.ui)
            end)
            bounds(s, 1, 24, 700)
            eq(f.ui.offset, 3, "elapsed movement destination")
            verify()
        end
        for _, boundary in ipairs({ "clock", "setter", "final" }) do
            local f = fixture(48, path)
            local verify = guard(f)
            nextFrame(f, boundary)
            verify()
        end
        local f = fixture(48, path)
        local ui, fired, verify = f.ui, false, guard(f)
        Factory.Restoring(function(replace)
            replace(f.collector, "Now", function()
                if not fired then
                    fired = true
                    ui:QueueScroll(17)
                end
                error("protected clock failure")
            end)
            F.Wheel(ui)
            F.Frame(ui)
        end)
        check(fired, "throwing clock reached")
        eq(ui.offset, 3, "clock failure still commits destination")
        check(not ui.retained, "clock failure no retention")
        for _, widget in ipairs(ui.widgets) do
            check(not widget.cells[f.ns.ViewModel.index.Concentration].estimate.shown, "clock failure hides estimates")
        end
        F.Frame(ui)
        eq(ui.offset, 17, "throwing clock queue preserved")
        local s = Observer.Capture(f).Work(function()
            F.Frame(ui, 30)
        end)
        eq(s.Render, 1, "timer-only paint")
        eq(s.Active, 12, "timer-only full audit")
        check(s.Check > 24, "timer-only strict Check path")
        verify()
    end
end

function T.testImportAndBindAreInertAndDoNotRegister()
    local chunk = assert(loadfile("tests/fixtures/legacy_scroll.lua"))
    local observerChunk = assert(loadfile("tests/fixtures/legacy_scroll_observer.lua"))
    local before = {}
    for k, v in pairs(_G) do
        before[k] = v
    end
    Factory.Restoring(function(replace)
        replace(_G, "loadfile", function()
            error("import acquired runtime")
        end)
        local factory, observer = chunk(), observerChunk()
        eq(type(factory.Bind({ check = check, eq = eq }).New), "function")
        eq(type(observer.Capture), "function")
    end)
    for k, v in pairs(_G) do
        eq(v, before[k], "no global registration")
    end
    for k, v in pairs(before) do
        eq(rawget(_G, k), v, "global raw slot retained")
    end
end

function T.testFreshnessAllModesAndGenuineFallback()
    local previous
    for _, mode in ipairs({
        "rich",
        "zero",
        "full",
        "unknown",
        "empty",
        "not_applicable",
        "secondary",
        "stale",
        "archived",
    }) do
        local f = fixture(16, "fallback", mode)
        check(f.fallback.reached and f.fallback.failed and f.fallback.recovered, "genuine recovered fallback")
        eq(f.ui.viewport.kind, "Frame")
        eq(f.collector.serial, 1)
        eq(f.collector.revision, 1)
        eq(f.ns.Commands, nil, "no Commands")
        eq(f.ns.SelfTests, nil, "no SelfTests")
        if previous then
            for _, key in ipairs({ "ns", "ui", "env", "collector", "state", "root" }) do
                check(f[key] ~= previous[key], "fresh " .. key)
            end
            check(f.ui.rows ~= previous.ui.rows and f.collector.fresh ~= previous.collector.fresh, "fresh graphs")
        end
        previous = f
    end
    expectFailure(function()
        F.New(1, "other")
    end, "fixture path")
    expectFailure(function()
        F.New(-1, "legacy")
    end, "fixture count")
    expectFailure(function()
        F.New(1, "legacy", "other")
    end, "fixture mode")
end

function T.testEmptyWindowNeutralityAndOriginalRenderIdentity()
    local f = fixture()
    local observer, before = Observer.Capture(f), hookTuple()
    local render, rawRender = f.ui.Render, rawget(f.ui, "Render")
    local now, rawNow = f.collector.Now, rawget(f.collector, "Now")
    local ledger, epoch = observer.LedgerIdentity()
    check(observer.AssertLedger(), "initial ledger")
    local verify = guard(f)
    local s = observer.Work(function() end)
    for category, value in pairs(s) do
        eq(value, 0, "empty " .. category)
    end
    local afterLedger, afterEpoch = observer.LedgerIdentity()
    eq(afterLedger, ledger, "empty ledger identity")
    eq(afterEpoch, epoch, "empty epoch")
    eq(f.ui.Render, render)
    eq(rawget(f.ui, "Render"), rawRender)
    eq(f.collector.Now, now)
    eq(rawget(f.collector, "Now"), rawNow)
    sameHook(before)
    verify()
end

function T.testObservedAndUnobservedSameSequenceParity()
    for _, path in ipairs({ "legacy", "fallback" }) do
        local a, b = fixture(48, path), fixture(48, path)
        local observed = Observer.Capture(a)
        local aRows, bRows, aCompleted, bCompleted = a.ui.rows, b.ui.rows, a.ui.completed, b.ui.completed
        local aGuard, bGuard = guard(a), guard(b)
        local function sequence(f)
            for _ = 1, 5 do
                F.Wheel(f.ui)
            end
            F.Frame(f.ui)
            f.ui:ScrollTo(3)
            f.ui:QueueScroll(9)
            F.Frame(f.ui)
        end
        observed.Work(function()
            sequence(a)
        end)
        sequence(b)
        F.Equivalent(F.Surface(a.ui), F.Surface(b.ui), "observed/unobserved")
        eq(a.ui.rows, aRows)
        eq(b.ui.rows, bRows)
        eq(a.ui.completed, aCompleted)
        eq(b.ui.completed, bCompleted)
        eq(a.ui.offset, 9)
        eq(b.ui.offset, 9)
        eq(a.ui.retained, b.ui.retained)
        for _, f in ipairs({ a, b }) do
            for i, widget in ipairs(f.ui.widgets) do
                local row = f.ui.rows[f.ui.offset + i]
                eq(widget.row, row, "destination row identity")
                for n, bar in ipairs(widget.bars) do
                    eq(bar.tree, row and row.trees[n], "destination tree identity")
                end
            end
            check(Observer.Capture(f).AssertLedger(), "parity ledger valid")
        end
        aGuard()
        bGuard()
    end
end

function T.testKnownIdentityDeduplicationAndHeavyCopyClassification()
    local f = fixture()
    local observer, called = Observer.Capture(f), 0
    local function widget()
        called = called + 1
    end
    local s = observer.Work(function()
        widget()
        f.ns.Core.Copy(f.ui.options)
        f.ns.Core.Copy({})
        f.ns.Storage.Check(f.collector.db)
        f.collector:Now()
        table.sort({})
    end, function(replace)
        replace(f.env, "fixtureWidgets", { { first = widget, second = widget }, { repeated = widget } })
    end)
    eq(called, 1)
    eq(s.widget, 1, "identity deduplication")
    eq(s.Copy, 2)
    eq(s.Heavy, 1, "options Copy not heavy")
    eq(s.Check, 1)
    eq(s.Clock, 1)
    eq(s.Sort, 1)
    eq(s.Render, 0)
    local outside = function() end
    local ignored = observer.Work(function()
        outside()
    end, function(replace)
        replace(f.env, "notInOriginalRegistry", { child = { fn = outside } })
    end)
    eq(ignored.widget, 0, "do not expand original widget registry")
    expectFailure(function()
        observer.Work(function()
            error("ambiguous body should not execute")
        end, function(replace)
            replace(f.env, "fixtureWidgets", { { ambiguous = f.ns.Core.Copy } })
        end)
    end, "ambiguous counter category")
end

function T.testRawSlotsHooksAndErrorsAlwaysRestore()
    local f = fixture()
    local observer, before = Observer.Capture(f), hookTuple()
    local inherited = function() end
    local object = setmetatable({}, { __index = { inherited = inherited } })
    for _, stage in ipairs({ "setup", "body", "assertion" }) do
        expectFailure(function()
            observer.Work(function(replace)
                replace(object, "inherited", function() end)
                replace(object, "absent", true)
                if stage == "assertion" then
                    eq(1, 2, "intended assertion error")
                end
                error("intended body error")
            end, function(replace)
                replace(object, "inherited", function() end)
                replace(object, "absent", true)
                if stage == "setup" then
                    error("intended setup error")
                end
            end)
        end, "intended " .. stage .. " error")
        eq(rawget(object, "inherited"), nil)
        eq(object.inherited, inherited)
        eq(rawget(object, "absent"), nil)
        sameHook(before)
    end
    local function existing() end
    do
        debug.sethook(existing, "cr", 7)
        local expected, ran = hookTuple(), false
        local ok, why = pcall(function()
            observer.Work(function()
                ran = true
            end)
        end)
        local actual = hookTuple()
        debug.sethook(before.hook, before.mask, before.count)
        eq(ok, false)
        check(tostring(why):find("existing profiling hook", 1, true) ~= nil)
        eq(ran, false, "existing hook rejects before body")
        eq(actual.hook, expected.hook)
        eq(actual.mask, expected.mask)
        eq(actual.count, expected.count)
    end
    expectFailure(function()
        observer.Work(function()
            error("setup hook body should not execute")
        end, function(replace)
            replace(object, "absent", true)
            debug.sethook(function() end, "c", 0)
            error("setup hook error")
        end)
    end, "setup hook error")
    eq(rawget(object, "absent"), nil)
    sameHook(before)
    expectFailure(function()
        observer.Work(function(replace)
            replace(object, "absent", true)
            debug.sethook(function() end, "c", 0)
        end)
    end, "unexpected profiling hook replacement")
    eq(rawget(object, "absent"), nil)
    sameHook(before)
    expectFailure(function()
        observer.Work(function()
            observer.Work(function() end)
        end)
    end, "existing profiling hook")
    sameHook(before)
end

local function syntheticWitnesses()
    return {
        { "productionRender", function() end },
        { "sameOptions", function() end },
        { "flatEqual", function() end },
        { "readyScroll", {} },
        { "setterLedger", {} },
        { "writeEpoch", 0 },
    }
end
local function syntheticLedger()
    return {
        epoch = 3,
        valid = true,
        entries = 1,
        widgets = 1,
        settings = { [{}] = { SetText = { fn = function() end, n = 1, "text" } } },
    }
end
function T.testSyntheticWitnessAndBoundedLedgerRefusals()
    check(Observer.ValidateSyntheticWitnesses(syntheticWitnesses()))
    local slots = syntheticWitnesses()
    slots[6] = nil
    expectFailure(function()
        Observer.ValidateSyntheticWitnesses(slots)
    end, "missing direct Render witness")
    slots = syntheticWitnesses()
    slots[7] = slots[1]
    expectFailure(function()
        Observer.ValidateSyntheticWitnesses(slots)
    end, "duplicate direct Render witness")
    slots = syntheticWitnesses()
    slots[1][2] = {}
    expectFailure(function()
        Observer.ValidateSyntheticWitnesses(slots)
    end, "wrong direct Render witness type")
    slots = syntheticWitnesses()
    for i = 7, 100 do
        slots[i] = { "irrelevant", false }
    end
    expectFailure(function()
        Observer.ValidateSyntheticWitnesses(slots)
    end, "unterminated direct Render witnesses")
    eq(Observer.ValidateSyntheticLedger(nil, 3), false, "nil ledger")
    check(Observer.ValidateSyntheticLedger(syntheticLedger(), 3))
    local boundary = syntheticLedger()
    boundary.entries, boundary.widgets = 4096, 2048
    boundary.settings = {}
    for i = 1, 2048 do
        boundary.settings[i] = {
            SetText = { fn = function() end, n = 4, false, "x", 3, {} },
            Hide = { fn = function() end, n = 0 },
        }
    end
    check(Observer.ValidateSyntheticLedger(boundary, 3), "exact allowed ledger bounds")
    for _, fault in ipairs({
        { "epoch", 2, "ledger epoch" },
        { "valid", false, "ledger valid" },
        { "seen", {}, "ledger seen" },
        { "entries", 4097, "ledger entries bound" },
        { "widgets", 2049, "ledger widgets bound" },
        { "settings", false, "ledger settings container" },
    }) do
        local ledger = syntheticLedger()
        ledger[fault[1]] = fault[2]
        expectFailure(function()
            Observer.ValidateSyntheticLedger(ledger, 3)
        end, fault[3])
    end
    for _, fault in ipairs({ { "fn", false, "ledger setter function" }, { "n", 5, "ledger setter arity" } }) do
        local ledger = syntheticLedger()
        local _, values = next(ledger.settings)
        values.SetText[fault[1]] = fault[2]
        expectFailure(function()
            Observer.ValidateSyntheticLedger(ledger, 3)
        end, fault[3])
    end
    for _, domain in ipairs({ "widgets", "entries" }) do
        local ledger = syntheticLedger()
        ledger.settings = {}
        local values = {}
        if domain == "widgets" then
            for i = 1, 2049 do
                ledger.settings[i] = {}
            end
        else
            ledger.settings[1] = values
            for i = 1, 4097 do
                values[i] = { fn = function() end, n = 0 }
            end
        end
        expectFailure(function()
            Observer.ValidateSyntheticLedger(ledger, 3)
        end, domain == "widgets" and "ledger 2049th widget" or "ledger 4097th entry")
    end
    local ledger = syntheticLedger()
    ledger.settings[1] = false
    expectFailure(function()
        Observer.ValidateSyntheticLedger(ledger, 3)
    end, "ledger widget container")
    ledger = syntheticLedger()
    local _, values = next(ledger.settings)
    values.SetText = false
    expectFailure(function()
        Observer.ValidateSyntheticLedger(ledger, 3)
    end, "ledger entry container")
    expectFailure(function()
        Observer.ValidateSyntheticLedger(false, 3)
    end, "ledger container")
    ledger = setmetatable({}, { __index = syntheticLedger() })
    expectFailure(function()
        Observer.ValidateSyntheticLedger(ledger, 3)
    end, "ledger plain container")
end

function T.testSyntheticWitnessFunctionsMustBeDistinctLuaFunctions()
    for _, index in ipairs({ 1, 2, 3 }) do
        local slots = syntheticWitnesses()
        slots[index][2] = print
        expectFailure(function()
            Observer.ValidateSyntheticWitnesses(slots)
        end, "non-Lua direct Render witness: " .. slots[index][1])
    end
    for _, pair in ipairs({ { 2, 3 }, { 1, 2 }, { 1, 3 } }) do
        local slots = syntheticWitnesses()
        slots[pair[1]][2] = slots[pair[2]][2]
        expectFailure(function()
            Observer.ValidateSyntheticWitnesses(slots)
        end, "aliased direct Render function witnesses")
    end
    check(Observer.ValidateSyntheticWitnesses(syntheticWitnesses()), "distinct Lua witnesses accepted")
end

function T.testSyntheticLedgerAccountingAndPlainContainers()
    -- Inspector sensitivity only; no production evidence/ledger mutation.
    for _, field in ipairs({ "widgets", "entries" }) do
        for _, stored in ipairs({ 0, 2 }) do
            local ledger = syntheticLedger()
            ledger[field] = stored
            expectFailure(function()
                Observer.ValidateSyntheticLedger(ledger, 3)
            end, field == "widgets" and "ledger widget accounting" or "ledger entry accounting")
        end
    end
    local bothZero = syntheticLedger()
    bothZero.widgets, bothZero.entries = 0, 0
    expectFailure(function()
        Observer.ValidateSyntheticLedger(bothZero, 3)
    end, "ledger widget accounting")
    for _, kind in ipairs({ "ledger", "settings", "widget", "entry" }) do
        local ledger = syntheticLedger()
        local _, group = next(ledger.settings)
        local container = ({
            ledger = ledger,
            settings = ledger.settings,
            widget = group,
            entry = group.SetText,
        })[kind]
        setmetatable(container, {})
        expectFailure(function()
            Observer.ValidateSyntheticLedger(ledger, 3)
        end, kind == "ledger" and "ledger plain container" or "ledger plain " .. kind .. " container")
    end
    local empty = syntheticLedger()
    empty.widgets, empty.entries, empty.settings = 0, 0, {}
    check(Observer.ValidateSyntheticLedger(empty, 3), "empty accounting")
    empty.widgets, empty.settings = 1, { [{}] = {} }
    check(Observer.ValidateSyntheticLedger(empty, 3), "empty group counts as widget")
    check(Observer.ValidateSyntheticLedger(syntheticLedger(), 3), "one-entry accounting")
end

function T.testProductionLedgerAccountingAfterPublicPaints()
    for _, path in ipairs({ "legacy", "fallback" }) do
        for _, count in ipairs({ 48, 96 }) do
            local f = fixture(count, path)
            local observer, verify = Observer.Capture(f), guard(f)
            check(observer.AssertLedger(), "production initial ledger accounting")
            for _, target in ipairs({ 3, 15, 0, 3 }) do
                f.ui:ScrollTo(target)
                check(observer.AssertLedger(), "production painted ledger accounting")
            end
            verify()
        end
    end
end

function T.testAuditOrderingAndEvidenceFaultCleanup()
    for _, path in ipairs({ "legacy", "fallback" }) do
        for _, fails in ipairs({ false, true }) do
            local f = fixture(48, path)
            Observer.Capture(f).Audit(function()
                f.ui:ScrollTo(3)
            end, fails and function(replace)
                replace(f.collector, "Now", function()
                    error("protected audit clock failure")
                end)
            end or nil)
            check(not f.ui.retained)
        end
        for _, stage in ipairs({ "success", "assertion", "callback" }) do
            local f = fixture(48, path)
            local observer, before = Observer.Capture(f), hookTuple()
            local token, hook = rawget(f.ns.Storage, "Token"), rawget(f.ui.rowRange, "hook")
            local callbackReached = false
            local function run()
                observer.WithEvidenceFault(function()
                    f.ui:ScrollTo(3)
                    check(callbackReached, "evidence callback reached outside production pcall")
                    eq(observer.LedgerIdentity(), nil, "failed evidence retires ledger")
                    check(f.ui.retained or not f.ui.completed, "failed evidence retires view")
                    if stage == "assertion" then
                        eq(1, 2, "evidence intended assertion")
                    end
                end, function()
                    callbackReached = true
                    if stage == "callback" then
                        error("evidence callback error")
                    end
                end)
            end
            -- Production protects Token callback errors; boundary and restoration still
            -- must be witnessed outside it, not mistaken for an assertion kill.
            if stage == "assertion" then
                expectFailure(run, "evidence intended assertion")
            else
                run()
            end
            check(callbackReached)
            eq(rawget(f.ns.Storage, "Token"), token, "Token raw slot restored")
            eq(rawget(f.ui.rowRange, "hook"), hook, "setter hook raw slot restored")
            sameHook(before)
        end
    end
end

function T.testIntendedAssertionSensitivityAndSameInstanceRecovery()
    local probes = 0
    for _, path in ipairs({ "legacy", "fallback" }) do
        local f = fixture(48, path)
        local fired = false
        expectFailure(function()
            direct(f, function(replace)
                replace(f.ui.rowRange, "hook", function(_, key)
                    if key == "SetText" and not fired then
                        fired = true
                        f.ui:Render()
                    end
                end)
            end)
        end, "actual paints")
        check(fired, "genuine nested Render reached")
        direct(f)
        probes = probes + 1
        expectFailure(function()
            direct(f, function(replace)
                local original = f.collector.Now
                replace(f.collector, "Now", function(...)
                    for _ = 1, 25 do
                        f.ns.Storage.Check(f.collector.db)
                    end
                    return original(...)
                end)
            end)
        end, "root certification budget")
        direct(f)
        probes = probes + 1
        for _, premature in ipairs({ false, true }) do
            Factory.Restoring(function(replace)
                local original = f.ui.viewport.scripts.OnMouseWheel
                replace(f.ui.viewport.scripts, "OnMouseWheel", function(...)
                    if premature then
                        original(...)
                        F.Frame(f.ui)
                    end
                end)
                expectFailure(function()
                    burst(f)
                end, premature and "no pre-frame movement" or "burst destination")
            end)
            burst(f)
            probes = probes + 1
        end
        Factory.Restoring(function(replace)
            local original, calls = f.ui.viewport.scripts.OnMouseWheel, 0
            replace(f.ui.viewport.scripts, "OnMouseWheel", function(...)
                calls = calls + 1
                if calls % 2 == 1 then
                    original(...)
                end
            end)
            expectFailure(function()
                rounded(f)
            end, "round EACH accepted notch")
        end)
        rounded(f)
        probes = probes + 1
        Factory.Restoring(function(replace)
            local original = f.ui.QueueScroll
            replace(f.ui, "QueueScroll", function(self, target)
                return original(self, target == 0 and 1 or target)
            end)
            expectFailure(function()
                nextFrame(f, "clock")
            end, "queued target on NEXT frame")
        end)
        nextFrame(f, "clock")
        probes = probes + 1
    end
    eq(probes, 12, "intended assertion RED/restored GREEN probes")
end

return { TestLegacyScrollBudgets = T }
