-- Public-boundary work observations, not private setter counts or client latency.
local lu = ...
local Factory = assert(loadfile("tests/fixtures/scroll_performance.lua"))()
local eq = lu.assertIs
local function check(value, message)
    lu.assertTrue(not not value, message)
end
local F = Factory.Bind({ check = check, eq = eq })
local T = {}

local function scoped(body)
    local restores = {}
    local function replace(t, key, value)
        local own = rawget(t, key)
        restores[#restores + 1] = function()
            t[key] = own
        end
        t[key] = value
    end
    local ok, why = xpcall(function()
        body(replace)
    end, debug.traceback)
    for i = #restores, 1, -1 do
        restores[i]()
    end
    assert(ok, why)
end
local function red(marker, body)
    local ok, why = pcall(body)
    eq(ok, false, "intended assertion RED: " .. marker)
    check(tostring(why):find(marker, 1, true), tostring(why))
end
local function frame(f)
    f.ui.frame.scripts.OnUpdate(f.ui.frame, 0)
end
local function observe(f, body)
    return f.scroll.observe(f.ui, f.env, f.collector, body)
end
local function proof(f)
    return f.scroll.uiProof(f.ui, f.collector, f.root)
end
local function five(f, bounds)
    f.ui:ScrollTo(0)
    local verify, widgets = proof(f), { unpack(f.ui.widgets) }
    local deltas = {}
    local stats = observe(f, function(total)
        for i = 1, 5 do
            local before = {}
            for key, value in pairs(total) do
                before[key] = value
            end
            f.scroll.wheel(f.ui)
            frame(f)
            local delta = {}
            for key, value in pairs(total) do
                delta[key] = value - before[key]
            end
            deltas[i] = delta
        end
    end)
    -- Keep assertions outside production's protected widget/clock delegates.
    if bounds then
        for _, delta in ipairs(deltas) do
            f.scroll.assertReadyStats(delta, 1)
        end
        f.scroll.assertReadyStats(stats, 5)
    end
    eq(f.ui.offset, 15, "five actual wheel destinations")
    eq(#f.ui.widgets, 12)
    for i, widget in ipairs(widgets) do
        eq(f.ui.widgets[i], widget, "same twelve physical widgets")
        eq(widget.row, f.ui.rows[15 + i], "destination physical binding")
    end
    verify()
    return stats
end
local function duplicate(stats)
    check(stats.Check <= 24000, "S01 five-paint Check ceiling")
    check(stats.Check <= 2 * stats.widget + 1280, "S01 per-boundary Check ceiling")
end

function T.testRich48And96FivePaintsExactSizeInvariant()
    local previous
    for _, count in ipairs({ 48, 96 }) do
        local f = F.NewRich(count)
        local stats = five(f, true)
        duplicate(stats)
        if previous then
            for key, value in pairs(stats) do
                eq(value, previous[key], "48/96 identical " .. key)
            end
        end
        previous = stats
    end
end
function T.testIndependentFivePaintHeavyCopyGuard()
    eq(five(F.NewRich(48)).heavy, 0, "no heavy generation copies")
end
function T.testIndependentFivePaintDuplicateCheckGuard()
    duplicate(five(F.NewRich(48)))
end
function T.testExactly1000UnchangedOffsets()
    local f = F.NewRich(48)
    local verify = proof(f)
    local stats = observe(f, function()
        for _ = 1, 1000 do
            f.ui:ScrollTo(f.ui.offset)
        end
    end)
    for _, key in ipairs({ "Render", "Active", "Read", "heavy", "Clock" }) do
        eq(stats[key], 0, "unchanged offset " .. key)
    end
    verify()
end

local richIDs = { 2913, 2909, 2906, 2907, 2914, 2910, 2915, 2918 }
local families = { [2913] = 13, [2909] = 9, [2906] = 3, [2907] = 1, [2914] = 12, [2910] = 8, [2915] = 2, [2918] = 7 }
local allowed = {
    guid = true,
    id = true,
    generation = true,
    family = true,
    token = true,
    eligible = true,
    concentration = true,
    provenance = true,
}
local provenanceKeys = {
    status = true,
    generation = true,
    observedAt = true,
    source = true,
    build = true,
    attemptedStatus = true,
    attemptedAt = true,
    attemptedSource = true,
    id = true,
    quantity = true,
    maxQuantity = true,
    rechargingCycleDurationMS = true,
    rechargingAmountPerCycle = true,
}
local function evidence(f, job, expected)
    local included, count = {}, 0
    local owned = {}
    local function visit(value)
        if type(value) ~= "table" or owned[value] then
            return
        end
        owned[value] = true
        for key, child in pairs(value) do
            visit(key)
            visit(child)
        end
    end
    visit(f.root)
    visit(job.rows)
    for _, row in ipairs(job.rows) do
        included[row] = true
    end
    for row, entry in pairs(job.scrollEvidence) do
        count = count + 1
        check(included[row], "S01 row-reference ownership")
        local want = expected[row.guid]
        check(want, "explicit included character")
        eq(row.id, want.id, "fixture row profession")
        eq(row.generation, 1, "fixture first generation")
        eq(row.professionFamily, families[want.id], "fixture family")
        eq(entry.guid, row.guid, "fixture evidence character")
        eq(entry.id, want.id, "fixture evidence profession")
        eq(entry.generation, 1, "fixture evidence generation")
        eq(entry.family, families[want.id], "fixture evidence family")
        eq(entry.token, f.ns.Storage.Token(f.collector.db, row.guid, want.id), "public token identity")
        eq(entry.eligible, true, "rich active eligible")
        eq(entry.concentration, true, "rich concentration capable")
        check(
            entry ~= row and entry ~= f.root.characters[row.guid].professions[want.id].active,
            "S01 detached evidence ownership"
        )
        check(not owned[entry], "S01 detached evidence ownership")
        check(type(entry.provenance) == "table", "rich observed provenance")
        check(
            entry.provenance ~= row.concentrationValue and entry.provenance ~= row.concentrationState,
            "S01 detached provenance ownership"
        )
        check(not owned[entry.provenance], "S01 detached provenance ownership")
        local leaves = 0
        for key, value in pairs(entry) do
            check(allowed[key], "S01 evidence shape")
            if key == "provenance" then
                local fields = 0
                for name, scalar in pairs(value) do
                    check(provenanceKeys[name], "S01 provenance shape")
                    check(type(scalar) ~= "table", "scalar provenance")
                    fields, leaves = fields + 1, leaves + 1
                end
                check(fields <= 13, "thirteen provenance fields")
            elseif key ~= "token" then
                check(type(value) ~= "table", "scalar evidence")
                leaves = leaves + 1
            end
        end
        check(leaves <= 32, "compact scalar bound")
    end
    eq(count, #job.rows, "evidence only for included rows")
    local expectedCount = 0
    for _ in pairs(expected) do
        expectedCount = expectedCount + 1
    end
    eq(count, expectedCount, "explicit evidence cardinality")
end
local function expectedRich(count)
    local expected = {}
    for i = 1, count do
        expected["scroll-rich-" .. i] = { id = richIDs[(i - 1) % 8 + 1] }
    end
    return expected
end
local function finish(job)
    local steps = 0
    while job.status == "running" do
        steps = steps + 1
        check(steps < 20000, "bounded build")
        job:Step()
    end
    eq(job.status, "complete")
end
function T.testCompletedAndCharacterFilteredCompactEvidence()
    local job
    local f = F.NewRich(48, function(value)
        job = value
    end)
    eq(job.status, "complete")
    eq(job.rows, f.ui.rows)
    evidence(f, job, expectedRich(48))
    local filtered =
        f.ns.ViewModel.NewBuildJob(f.collector.db, f.collector.fresh, { character = "scroll-rich-1" }, f.state.at)
    finish(filtered)
    evidence(f, filtered, { ["scroll-rich-1"] = { id = 2913 } })
    check(#filtered.rows < 48, "real character filtering")
end
local function released(job, status)
    eq(job.status, status)
    eq(job.scrollEvidence, nil, "S01 released evidence")
    eq(job.rows, nil, "S01 released rows")
end
function T.testActiveArchiveNAAndCancelInterveningApplyRelease()
    local f = F.NewPlain()
    local S, V, r = f.ns.Storage, f.ns.ViewModel, f.refresh
    check(S.Archive(f.collector.db, "own", 2906, 201, "private archive"))
    for _, archived in ipairs({ false, true }) do
        local job = V.NewBuildJob(f.collector.db, f.collector.fresh, { archived = archived }, f.state.at)
        finish(job)
        eq(#job.rows, archived and 1 or 45, "distinct archive membership")
        local count = 0
        for row, entry in pairs(job.scrollEvidence) do
            count = count + 1
            eq(entry.eligible, not archived, "active/archive eligibility")
            eq(entry.concentration, not archived and (row.id == 2906 or row.id == 2913), "explicit N/A capability")
        end
        eq(count, #job.rows)
    end
    local job = V.NewBuildJob(f.collector.db, f.collector.fresh, {}, f.state.at)
    check(job.scrollEvidence)
    job:Cancel()
    released(job, "cancelled")
    job = V.NewBuildJob(f.collector.db, f.collector.fresh, {}, f.state.at)
    while job.phase ~= "rows" do
        job:Step()
    end
    check(
        S.Apply(
            f.collector.db,
            { guid = "own", name = "Fixture", realm = "Fixture" },
            r.identity(r.specs[1]),
            { unspent = f.ns.Core.Observation("observed", 1, 201, "fixture") },
            201,
            "fixture"
        )
    )
    job:Step()
    released(job, "failed")
end
function T.testEveryBuildStepUsesExistingSingleRowUnit()
    local f = F.NewRich(48)
    local S, V, calls = f.ns.Storage, f.ns.ViewModel, { Row = 0, Token = 0, Read = 0, Active = 0 }
    scoped(function(replace)
        for _, name in ipairs({ "Row", "Token", "Read", "Active" }) do
            local owner = name == "Row" and V or S
            local old = owner[name]
            replace(owner, name, function(...)
                calls[name] = calls[name] + 1
                return old(...)
            end)
        end
        local job = V.NewBuildJob(f.collector.db, f.collector.fresh, {}, f.state.at)
        local phases = { freshness = true, rows = true, sort = true, ["verify-freshness"] = true }
        while job.status == "running" do
            check(phases[job.phase], "only existing phases")
            local rows, tokens = calls.Row, calls.Token
            job:Step()
            check(calls.Row - rows <= 1, "one Row per Step")
            check(calls.Token - tokens <= 1, "one Token per Step")
            check(calls.Token - tokens <= calls.Row - rows, "no evidence-only Step")
        end
        eq(job.status, "complete")
        eq(calls.Row, 48)
        eq(calls.Token, 48)
        eq(calls.Read, 0)
        eq(calls.Active, 0)
        check(job.work.maxOperations <= 128, "merge-sort operation bound")
    end)
end

local function cold(f, job, inject)
    local verify = proof(f)
    local widgets = { unpack(f.ui.widgets) }
    local map, saved, destination = job.scrollEvidence, {}, {}
    for row, entry in pairs(map) do
        saved[row], map[row] = entry, nil
    end
    for i = 4, 15 do
        destination[f.ui.rows[i]] = true
    end
    local accesses, offscreen = 0, 0
    local oldMeta = getmetatable(map)
    setmetatable(map, {
        __index = function(_, row)
            accesses = accesses + 1
            if not destination[row] then
                offscreen = offscreen + 1
            end
            return saved[row]
        end,
    })
    local ok, why = xpcall(function()
        local stats = observe(f, function()
            if inject then
                inject(map, function()
                    f.ui:ScrollTo(3)
                end)
            else
                f.ui:ScrollTo(3)
            end
        end)
        eq(offscreen, 0, "S01 destination-only metadata")
        eq(accesses, 36, "exact cold twelve qualification and before/after lookups")
        f.scroll.assertReadyStats(stats, 1)
        eq(f.ui.offset, 3)
    end, debug.traceback)
    setmetatable(map, oldMeta)
    for row, entry in pairs(saved) do
        map[row] = entry
    end
    verify()
    for i, widget in ipairs(widgets) do
        eq(f.ui.widgets[i], widget, "cold same physical widgets")
        eq(widget.row, f.ui.rows[f.ui.offset + i], "cold destination physical binding")
    end
    assert(ok, why)
end
function T.testCold96MetadataOnlyDestination4Through15()
    local job
    local f = F.NewRich(96, function(value)
        job = value
    end)
    cold(f, job)
end

-- Ordinary workers above are also the RED oracles. The injected work calls real
-- public delegates; no manufactured counters or private observer is involved.
local faults = {
    Active = {
        marker = "ready scroll does not expand Active",
        run = function(f)
            f.ns.Storage.Active(f.collector.db, "scroll-rich-1", 2913)
        end,
    },
    Read = {
        marker = "ready scroll has no Read",
        run = function(f)
            f.ns.Storage.Read(f.collector.db, "scroll-rich-1", 2913)
        end,
    },
    Heavy = {
        marker = "no record/catalogue copies",
        run = function(f)
            f.ns.Core.Copy(f.ui.rows[1])
        end,
    },
    Build = {
        marker = "no build/iterator/row/sort",
        run = function(f)
            f.ns.ViewModel.NewBuildJob(f.collector.db, f.collector.fresh, {}, f.state.at)
        end,
    },
    Identity = {
        marker = "no identity queries",
        run = function(f)
            f.env.UnitGUID("player")
        end,
    },
    Clock = {
        marker = "one clock per paint",
        run = function(f)
            f.collector:Now()
        end,
    },
}
for name, fault in pairs(faults) do
    T["testRealForbiddenWorkREDRestoredGREEN_" .. name] = function()
        local f, reached = F.NewRich(48), false
        local function worker(inject)
            f.ui:ScrollTo(0)
            local stats = observe(f, function()
                if inject then
                    reached = F.AtPaint(f, f.collector, "Now", function()
                        fault.run(f)
                    end, function()
                        f.ui:ScrollTo(3)
                    end)
                else
                    f.ui:ScrollTo(3)
                end
            end)
            if inject and name == "Build" then
                eq(stats.build, 0, fault.marker)
            end
            f.scroll.assertReadyStats(stats, 1)
        end
        worker()
        red(fault.marker, function()
            worker(true)
        end)
        check(reached, "real paint boundary reached " .. name)
        worker()
    end
end
function T.testRealExcessiveCheckREDRestoredGREEN()
    local f, reached = F.NewRich(48), false
    duplicate(five(f))
    f.ui:ScrollTo(0)
    red("S01 five-paint Check ceiling", function()
        local stats
        reached = F.AtPaint(f, f.collector, "Now", function()
            for _ = 1, 24001 do
                f.ns.Storage.Check(f.collector.db)
            end
        end, function()
            stats = five(f)
        end)
        duplicate(stats)
    end)
    check(reached, "excessive Check boundary reached")
    duplicate(five(f))
end

local function bindings(f)
    local out = {}
    local function capture(object, key)
        out[#out + 1] = { object = object, key = key, own = rawget(object, key), method = object[key] }
    end
    for _, key in ipairs({ "Active", "Read", "Check", "NewIterator" }) do
        capture(f.ns.Storage, key)
    end
    capture(f.ns.Core, "Copy")
    for _, key in ipairs({ "ConcentrationEstimate", "NewBuildJob", "Row", "Build" }) do
        capture(f.ns.ViewModel, key)
    end
    capture(f.collector, "Now")
    capture(f.ui, "Render")
    capture(f.env, "UnitGUID")
    capture(table, "sort")
    local methods = getmetatable(f.env.UIParent).__index
    for key, value in pairs(methods) do
        if type(value) == "function" then
            capture(methods, key)
        end
    end
    return function()
        for _, binding in ipairs(out) do
            eq(rawget(binding.object, binding.key), binding.own, "S01 exact raw cleanup " .. binding.key)
            eq(binding.object[binding.key], binding.method, "S01 exact method cleanup " .. binding.key)
        end
    end
end
function T.testObserverPartialSetupBodyDelegateAndInheritedCleanupSameFixture()
    local f = F.NewRich(48)
    -- Production constructs an own closure. Model an ordinary inheriting public
    -- consumer without changing the delegate or its self/arguments.
    eq(getmetatable(f.ui), nil)
    local render = f.ui.Render
    f.ui.Render = nil
    setmetatable(f.ui, { __index = { Render = render } })
    eq(rawget(f.ui, "Render"), nil, "inherited Render baseline")
    local clean = bindings(f)
    local function green()
        f.ui:ScrollTo(0)
        local stats = observe(f, function()
            f.ui:ScrollTo(3)
        end)
        f.scroll.assertReadyStats(stats, 1)
        clean()
    end
    green()
    for _, mode in ipairs({ "partial", "body", "delegate" }) do
        scoped(function(replace)
            if mode == "partial" then
                replace(f.env, "UnitGUID", false) -- after table.sort was wrapped
            elseif mode == "delegate" then
                replace(f.collector, "Now", function()
                    error("intended observer delegated failure")
                end)
            end
            local trialClean = bindings(f)
            local reached = false
            local ok, why = pcall(function()
                observe(f, function()
                    reached = true
                    if mode == "body" then
                        error("intended observer body failure")
                    end
                    f.collector:Now()
                end)
            end)
            eq(ok, false, "observer failure propagated")
            check(
                tostring(why):find(mode == "partial" and "UnitGUID" or "intended observer", 1, true),
                "intended observer failure marker"
            )
            eq(reached, mode ~= "partial", "setup versus body reach")
            trialClean()
        end)
        clean()
        green()
    end
    -- Simulate an omitted inherited-binding cleanup; the same ordinary oracle
    -- must reject even an identical effective method left as an own shadow.
    scoped(function(replace)
        replace(f.ui, "Render", f.ui.Render)
        red("S01 exact raw cleanup Render", clean)
    end)
    clean()
    green()
    f.ui:ScrollTo(0)
    local label = f.ui.widgets[1].cells[f.ns.ViewModel.index.Skill].label
    local setter = label.SetText
    eq(rawget(label, "SetText"), nil, "selected setter inherited baseline")
    local reached = F.AtPaint(f, label, "SetText", function() end, function()
        f.ui:ScrollTo(3)
    end)
    check(reached, "inherited selected setter reached")
    eq(rawget(label, "SetText"), nil, "AtPaint selected raw absence restored")
    eq(label.SetText, setter)
    clean()
    local ok, why = pcall(F.AtPaint, f, label, "SetText", function() end, function()
        f.ui:ScrollTo(6)
        error("intended inherited AtPaint body failure")
    end)
    eq(ok, false)
    check(tostring(why):find("intended inherited AtPaint body failure", 1, true))
    eq(rawget(label, "SetText"), nil, "AtPaint selected raw absence after failure")
    eq(label.SetText, setter)
    clean()
    green()
end

function T.testAtPaintAfterDelegateOnceAritySelfAndExactScopedCleanup()
    local f = F.NewPlain()
    local clean = bindings(f)
    local calls, actions, delegated = 0, 0, false
    local selves, actionSelf, afterDelegate, actionTuple = {}, nil, false, nil
    local function pack(...)
        return { n = select("#", ...), ... }
    end
    scoped(function(replace)
        local now = f.collector.Now
        replace(f.collector, "Now", function(self, ...)
            selves[#selves + 1] = self
            calls = calls + 1
            local result = now(self, ...)
            delegated = true
            return result, nil, "tail", nil
        end)
        local trialClean = bindings(f)
        local function tuple(...)
            eq(select("#", ...), 4, "complete nil-hole arity")
            local a, b, c, d = ...
            eq(a, 200)
            eq(b, nil)
            eq(c, "tail")
            eq(d, nil)
        end
        local reached = F.AtPaint(f, f.collector, "Now", function(self)
            actionSelf, afterDelegate = self, delegated
            actions = actions + 1
            actionTuple = pack(f.collector:Now())
        end, function()
            tuple(f.collector:Now()) -- outside Render: never inject
            eq(actions, 0)
            f.ui:ScrollTo(3)
            f.ui:ScrollTo(6)
        end)
        check(reached, "AtPaint reached genuine Render")
        eq(actions, 1, "once, even with reentry and multiple paints")
        eq(actionSelf, f.collector, "action forwarded self")
        check(afterDelegate, "after genuine delegate")
        tuple(unpack(actionTuple, 1, actionTuple.n))
        for _, self in ipairs(selves) do
            eq(self, f.collector, "delegate forwarded self")
        end
        check(calls >= 4)
        trialClean()
        for _, mode in ipairs({ "setup", "body", "delegate" }) do
            scoped(function(inner)
                if mode == "setup" then
                    inner(f.collector, "Now", false)
                elseif mode == "delegate" then
                    inner(f.collector, "Now", function()
                        error("intended AtPaint delegate")
                    end)
                end
                local trial = bindings(f)
                local ok, why = pcall(F.AtPaint, f, f.collector, "Now", function() end, function()
                    if mode == "body" then
                        error("intended AtPaint body")
                    end
                    f.collector:Now()
                end)
                eq(ok, false)
                check(
                    tostring(why):find(mode == "setup" and "AtPaint delegate" or "intended AtPaint", 1, true),
                    "intended AtPaint failure"
                )
                trial()
            end)
            trialClean()
        end
    end)
    clean()
    f.ui:ScrollTo(0)
    f.scroll.assertReadyStats(
        observe(f, function()
            f.ui:ScrollTo(3)
        end),
        1
    )
    clean()
end
function T.testAtPaintRenderThrowCaughtByBodyDoesNotArmOutsideInvocation()
    local f = F.NewPlain()
    local clean = bindings(f)
    local actions, entered = 0, false
    scoped(function(replace)
        local render = f.ui.Render
        replace(f.ui, "Render", function(...)
            render(...)
            entered = true
            error("intended genuine Render return-boundary throw")
        end)
        local baseline = bindings(f)
        local reached = F.AtPaint(f, f.ui, "Toggle", function()
            actions = actions + 1
        end, function()
            local ok, why = pcall(f.ui.Render, f.ui)
            eq(ok, false, "Render throw remains visible")
            check(tostring(why):find("intended genuine Render return-boundary throw", 1, true))
            f.ui:Toggle() -- a real public delegate, but outside the failed Render
        end)
        check(entered, "genuine Render completed before wrapper throw")
        eq(reached, false, "no selected boundary inside Render")
        eq(actions, 0, "caught Render throw must disarm outside delegates")
        baseline()
    end)
    clean()
    f.ui:Toggle()
    f.settle()
    f.ui:ScrollTo(0)
    f.scroll.assertReadyStats(
        observe(f, function()
            f.ui:ScrollTo(3)
        end),
        1
    )
    clean()
end
function T.testEvidenceShapeOwnershipReleaseAndColdTrapREDRestoredGREEN()
    local job
    local f = F.NewRich(48, function(value)
        job = value
    end)
    local expected, row = expectedRich(48), f.ui.rows[1]
    local entry = job.scrollEvidence[row]
    evidence(f, job, expected)
    scoped(function(replace)
        replace(entry, "wholeRow", row)
        red("S01 evidence shape", function()
            evidence(f, job, expected)
        end)
    end)
    evidence(f, job, expected)
    scoped(function(replace)
        replace(entry, "provenance", row.concentrationValue)
        red("S01 detached provenance ownership", function()
            evidence(f, job, expected)
        end)
    end)
    evidence(f, job, expected)
    local function cancellation(inject)
        local j = f.ns.ViewModel.NewBuildJob(f.collector.db, f.collector.fresh, {}, f.state.at)
        scoped(function(replace)
            if inject then
                local old, retained = j.Cancel, j.scrollEvidence
                replace(j, "Cancel", function(...)
                    old(...)
                    j.scrollEvidence = retained
                end)
            end
            j:Cancel()
            released(j, "cancelled")
        end)
    end
    cancellation()
    red("S01 released evidence", function()
        cancellation(true)
    end)
    cancellation()
    local coldJob
    local g = F.NewRich(96, function(value)
        coldJob = value
    end)
    cold(g, coldJob)
    g.ui:ScrollTo(0)
    local reached = false
    red("S01 destination-only metadata", function()
        cold(g, coldJob, function(map, paint)
            reached = F.AtPaint(g, g.collector, "Now", function()
                local ignored = map[g.ui.rows[1]]
                check(ignored, "real offscreen entry exists")
            end, paint)
        end)
    end)
    check(reached, "cold metadata boundary reached")
    g.ui:ScrollTo(0)
    cold(g, coldJob)
end

function T.testLazyCompositionFreshNamespacesAndNamedPlainRecipe()
    local chunk = assert(loadfile("tests/fixtures/scroll_performance.lua"))
    setfenv(
        chunk,
        setmetatable({}, {
            __index = function(_, key)
                error("inert import read " .. key)
            end,
        })
    )
    eq(type(chunk()), "table")
    local a, b = F.NewPlain(), F.NewPlain()
    for _, key in ipairs({ "ns", "refresh", "scroll", "ui", "env", "collector", "state", "root" }) do
        check(a[key] ~= b[key], "fresh named " .. key)
    end
    eq(#a.ui.rows, 46)
    eq(#b.ui.rows, 46)
    check(a.ns.Storage.Check ~= b.ns.Storage.Check, "fresh production functions")
    eq(a.ns.Commands, nil, "plain recipe does not load Commands")
    eq(a.ns.SelfTests, nil, "no production test registry")
    a.ui:Refresh()
    check(a.ui.buildJob, "real pending plain build")
    a.step()
    a.settle()
    check(a.ui.completed)
end

return T
