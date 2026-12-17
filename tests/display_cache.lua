-- U17b actual addon functions / private rich mocks. Not native CPU/FPS evidence.
local phaseSamples = {}
local function diagnostic(worker, kind, name, event, cpu, heapBefore, heapAfter)
    if kind == "phase" then
        if event == "BEGIN" then
            local cpuBefore = os.clock()
            local heap = collectgarbage("count")
            phaseSamples[worker .. ":" .. name] = { cpu = cpuBefore, heap = heap }
        elseif event == "END" then
            local cpuAfter = os.clock()
            heapAfter = collectgarbage("count")
            local key = worker .. ":" .. name
            local before = phaseSamples[key]
            cpu = cpuAfter - before.cpu
            heapBefore = before.heap
            phaseSamples[key] = nil
        end
    end
    io.stdout:write(string.format("[U17b diagnostic] worker=%s %s=%s %s", worker, kind, name, event))
    if cpu then
        io.stdout:write(
            string.format(
                " cpu_seconds=%.6f heap_before_KiB=%.3f heap_after_KiB=%.3f heap_delta_KiB=%+.3f",
                cpu,
                heapBefore,
                heapAfter,
                heapAfter - heapBefore
            )
        )
    end
    io.stdout:write("\n")
    io.stdout:flush()
end
io.stdout:write(
    "[U17b diagnostic] INFO CPU is process CPU seconds; "
        .. "heap is sampled Lua-managed KiB, not cumulative allocation or peak; "
        .. "END means runner returned, not PASS; CPU includes runner/logging overhead; logging may influence GC; "
        .. "compile phases now measure explicit worker preparation, not Lua compilation; "
        .. "last BEGIN identifies an interrupted phase/case, not its cause; flush is not fsync.\n"
)
io.stdout:flush()
local function wrapCase(originalCase, emit, worker)
    return function(name, fn)
        local cpuBefore = os.clock()
        local heapBefore = collectgarbage("count")
        emit(worker, "case", name, "BEGIN")
        originalCase(name, fn)
        local cpuAfter = os.clock()
        local heapAfter = collectgarbage("count")
        emit(worker, "case", name, "END", cpuAfter - cpuBefore, heapBefore, heapAfter)
    end
end
diagnostic("cache", "phase", "sources", "BEGIN")
local Runtime = assert(loadfile("tests/fixtures/viewport_runtime.lua"))()
local Scroll = assert(loadfile("tests/fixtures/viewport_scroll.lua"))()
local Native = assert(loadfile("tests/fixtures/viewport_native.lua"))()
local function cacheWorker(worker)
    diagnostic(worker, "phase", "helpers", "BEGIN")
    local NS = Runtime.Modules()
    local harness = Runtime.NewHarness()
    local check, eq = harness.check, harness.eq
    local refreshBindings = Runtime.BindRefresh({ ns = NS, check = check, eq = eq })
    local refreshCore = refreshBindings.C
    local unchanged = refreshBindings.unchanged
    diagnostic(worker, "phase", "helpers", "END")
    local case = wrapCase(harness.case, diagnostic, worker)
    diagnostic(worker, "phase", "common-K09", "BEGIN")
    local Widgets = assert(loadfile("tests/fixtures/viewport_widgets.lua"))()
    local function widgets(e)
        Widgets.Legacy(e, eq)
    end
    local packs = Scroll.SeedPacks({ ns = NS, check = check, eq = eq })
    local scrollBindings = Scroll.Bind({
        refresh = refreshBindings,
        check = check,
        eq = eq,
        getPacks = function()
            return packs
        end,
        installWidgets = function(e)
            widgets(e)
        end,
    })
    local wheel = scrollBindings.wheel
    diagnostic(worker, "phase", "common-K09", "END")
    local legacyWidgets = widgets
    widgets = function(e)
        Widgets.Native(e, legacyWidgets, eq)
    end
    local nativeBindings = Native.Bind({
        check = check,
        eq = eq,
        getPacks = function()
            return packs
        end,
        installNativeWidgets = function(e)
            widgets(e)
        end,
        installLegacyWidgets = function(e)
            legacyWidgets(e)
        end,
    })
    local frame, private, newview, surface =
        nativeBindings.frame, nativeBindings.private, nativeBindings.newview, nativeBindings.surface
    case("U17b flat zero clock cached eight-row selection completes one existing sixteen-Step frame", function()
        local ui, e, _, _, _, _ = newview(8)
        e.debugprofilestop = function()
            return 0
        end
        local old = ui.rows
        ui:Refresh()
        local job = ui.buildJob
        check(job and job.status == "running")
        ui.buildDriver.scripts.OnUpdate(ui.buildDriver, 0.016)
        eq(job.status, "complete")
        eq(job.work.selectionHits, 1)
        check(job.steps <= 16)
        eq(ui.buildJob, nil)
        check(ui.rows ~= old)
        eq(#ui.rows, 8)
    end)
    local function equivalent(a, b)
        eq(type(a), type(b))
        if type(a) ~= "table" then
            eq(a, b)
            return
        end
        for k, v in pairs(a) do
            equivalent(v, b[k])
        end
        for k in pairs(b) do
            check(a[k] ~= nil)
        end
    end
    local function finish(job)
        local steps = 0
        while job.status == "running" do
            steps = steps + 1
            check(steps < 100000)
            job:Step()
        end
        eq(job.status, "complete", job.reason)
        return job
    end
    local modelCounts = assert(loadfile("tests/fixtures/display_counts.lua"))()
    local function resetCounts(s)
        for key in pairs(s) do
            s[key] = 0
        end
    end
    local function knownTree(root, guid, id, g)
        local index = assert(tonumber(guid:match("^native%-(%d+)$")))
        local input = packs[(index - 1) % 8 + 1][3]
        local found = false
        for key, observation in pairs(input) do
            if key:match("^tree:") and observation.value then
                local expected = observation.value
                local reference = root.characters[guid].professions[id].active.fields[key].last.value
                local cat = root.catalogs[reference.catalog]
                check(cat and cat.definition and #cat.definition.paths > 0, "referenced nonempty tree catalogue")
                local actual = g.fields[key].last.value
                for _, name in ipairs({ "id", "name", "root", "capacity", "purchased" }) do
                    eq(actual[name], expected[name], "known input tree " .. name)
                end
                eq(#actual.paths, #expected.paths)
                for n, path in ipairs(expected.paths) do
                    for _, name in ipairs({ "id", "name", "capacity", "purchased", "locked" }) do
                        eq(actual.paths[n][name], path[name], "known input path " .. name)
                    end
                    eq(actual.paths[n].available, path.node and path.node.isAvailable, "known input path availability")
                    equivalent(actual.paths[n].children, path.children)
                end
                found = true
            end
        end
        check(found, "known input tree exercised at Row boundary")
    end
    for _, count in ipairs({ 48, 96 }) do
        case("U17b actual repeated expansion and preparation rows=" .. count, function()
            local ui, _, c, st, root, ns = newview(count)
            local verify = unchanged({ root, c.fresh, ui.rows })
            local cache = ns.ViewModel.NewDisplayCache and ns.ViewModel.NewDisplayCache() or nil
            modelCounts(ns, function(s)
                finish(ns.ViewModel.NewBuildJob(c.db, c.fresh, ui.options, st.at, cache, "enUS"))
                resetCounts(s)
                local hot = finish(ns.ViewModel.NewBuildJob(c.db, c.fresh, ui.options, st.at, cache, "enUS"))
                eq(#hot.rows, count)
                print(
                    "U17b hot rows="
                        .. count
                        .. " expansion="
                        .. s.expanded
                        .. " Row="
                        .. s.Row
                        .. " directories="
                        .. s.directory
                )
                eq(s.expanded, 0, "hot source expansions")
                eq(s.Row, 0, "hot row preparation")
                eq(s.directory, 0, "selection directory")
                eq(s.requests, 0, "hot record requests")
            end)
            verify()
        end)
        case("U17b actual due timer no twelve selected reads rows=" .. count, function()
            local ui, _, _, st, _, ns = newview(count)
            local s = modelCounts(ns, function()
                st.at = 231
                ui.frame.scripts.OnUpdate(ui.frame, 30)
            end)
            print("U17b timer rows=" .. count .. " Active=" .. s.Active .. " Read=" .. s.Read)
            eq(s.Active, 0, "qualified timer selected expansions")
            eq(s.Read, 0, "qualified timer strict reads")
        end)
    end
    for _, count in ipairs({ 48, 96 }) do
        case("U17b cached jobs match strict complete projection at exact times and filters rows=" .. count, function()
            local function stage(name, event)
                if count == 96 then
                    diagnostic(worker, "phase", "case96." .. name, event)
                end
            end
            stage("fixture", "BEGIN")
            local ui, _, c, _, root, ns = newview(count, { positiveLetters = true })
            stage("fixture", "END")
            stage("cache", "BEGIN")
            local cache = ns.ViewModel.NewDisplayCache()
            stage("cache", "END")
            stage("instrumentation.setup", "BEGIN")
            modelCounts(ns, function(s)
                stage("instrumentation.setup", "END")
                local row = ns.ViewModel.Row
                local inspect = true
                local inspected = 0
                ns.ViewModel.Row = function(guid, character, id, g, ...)
                    if inspect then
                        knownTree(root, guid, id, g)
                        inspected = inspected + 1
                    end
                    return row(guid, character, id, g, ...)
                end
                resetCounts(s)
                stage("initial.cachedbuild", "BEGIN")
                local first = finish(ns.ViewModel.NewBuildJob(c.db, c.fresh, ui.options, 200, cache, "enUS"))
                stage("initial.cachedbuild", "END")
                stage("initial.assertions", "BEGIN")
                print(
                    "U17b bounds rows=" .. count .. " entries=" .. first.work.entries .. " units=" .. first.work.units
                )
                eq(first.work.entries, count)
                check(first.work.units <= 16 * 1024 * 1024)
                eq(s.directory, 1)
                eq(s.displayDirectories, 1)
                eq(s.strictDirectories, 0)
                eq(s.requests, count)
                eq(s.expanded, count)
                eq(s.Row, count)
                check(s.steps > 0)
                eq(s.records, count)
                check(s.catalogues > 0)
                eq(inspected, count)
                stage("initial.assertions", "END")
                resetCounts(s)
                inspected = 0
                stage("initial.strictbuild", "BEGIN")
                local strict = finish(ns.ViewModel.NewBuildJob(c.db, c.fresh, ui.options, 200))
                stage("initial.strictbuild", "END")
                eq(s.directory, 1)
                eq(s.strictDirectories, 1)
                eq(s.displayDirectories, 0)
                eq(s.requests, 0)
                check(s.steps > 0)
                eq(s.expanded, count)
                eq(s.Row, count)
                eq(inspected, count)
                inspect = false
                stage("initial.rows", "BEGIN")
                equivalent(first.rows, strict.rows)
                stage("initial.rows", "END")
                stage("initial.evidence", "BEGIN")
                for _, r in ipairs(first.rows) do
                    eq(first.scrollEvidence[r].token, ns.Storage.Token(c.db, r.guid, r.id))
                    local ev = first.scrollEvidence[r]
                    local se = strict.scrollEvidence[strict.rows[_]]
                    local token = ev.token
                    ev.token = nil
                    local old = se.token
                    se.token = nil
                    equivalent(ev, se)
                    ev.token = token
                    se.token = old
                end
                stage("initial.evidence", "END")
                for index, at in ipairs({ 201, 199, false }) do
                    local now = at
                    if at == false then
                        now = nil
                    end
                    resetCounts(s)
                    stage("time." .. index .. ".cachedbuild", "BEGIN")
                    local changed = finish(ns.ViewModel.NewBuildJob(c.db, c.fresh, ui.options, now, cache, "enUS"))
                    stage("time." .. index .. ".cachedbuild", "END")
                    stage("time." .. index .. ".assertions", "BEGIN")
                    eq(s.expanded, 0)
                    eq(s.Row, count)
                    check(changed.work.maxOperations <= 128)
                    eq(s.strictDirectories, 0)
                    eq(s.requests, 0)
                    stage("time." .. index .. ".assertions", "END")
                    stage("time." .. index .. ".strictbuild", "BEGIN")
                    local oracle = finish(ns.ViewModel.NewBuildJob(c.db, c.fresh, ui.options, now))
                    stage("time." .. index .. ".strictbuild", "END")
                    stage("time." .. index .. ".rows", "BEGIN")
                    equivalent(changed.rows, oracle.rows)
                    stage("time." .. index .. ".rows", "END")
                end
                local noMatchOptions = { character = "NO SUCH CHARACTER" }
                resetCounts(s)
                stage("no-match.cachedbuild", "BEGIN")
                local empty = finish(ns.ViewModel.NewBuildJob(c.db, c.fresh, noMatchOptions, 200, cache, "enUS"))
                stage("no-match.cachedbuild", "END")
                stage("no-match.assertions", "BEGIN")
                eq(#empty.rows, 0)
                eq(s.expanded, 0)
                eq(s.Row, 0)
                eq(s.requests, 0)
                stage("no-match.assertions", "END")
                for index, opts in ipairs({
                    { sort = "concentration" },
                    { sortColumn = 1, sortDescending = true, currentPlayerGUID = "native-9" },
                    { character = "native-12" },
                    { professionFamily = 13 },
                    { profession = "Alchemy" },
                    { attention = "Missing enchant" },
                }) do
                    stage("filter." .. index .. ".cachedbuild", "BEGIN")
                    local actual = finish(ns.ViewModel.NewBuildJob(c.db, c.fresh, opts, 200, cache, "enUS"))
                    stage("filter." .. index .. ".cachedbuild", "END")
                    stage("filter." .. index .. ".strictbuild", "BEGIN")
                    local oracle = finish(ns.ViewModel.NewBuildJob(c.db, c.fresh, opts, 200))
                    stage("filter." .. index .. ".strictbuild", "END")
                    stage("filter." .. index .. ".rows", "BEGIN")
                    equivalent(actual.rows, oracle.rows)
                    stage("filter." .. index .. ".rows", "END")
                end
                stage("instrumentation.restoration", "BEGIN")
            end)
            stage("instrumentation.restoration", "END")
        end)
    end
    case("U17b output mutations strict read mutations and same-pointer session changes are isolated", function()
        local _, _, c, _, _, ns = newview(48)
        local cache = ns.ViewModel.NewDisplayCache()
        local opts = {}
        local first = finish(ns.ViewModel.NewBuildJob(c.db, c.fresh, opts, 200, cache, "enUS"))
        first.rows[1].cells[1] = "POISON"
        first.rows[1].gear.tool.text = "POISON"
        first.scrollEvidence[first.rows[1]].provenance.quantity = -1
        local detached = assert(ns.Storage.Active(c.db, first.rows[1].guid, first.rows[1].id))
        detached.fields = {}
        local hit = finish(ns.ViewModel.NewBuildJob(c.db, c.fresh, opts, 200, cache, "enUS"))
        local strict = finish(ns.ViewModel.NewBuildJob(c.db, c.fresh, opts, 200))
        equivalent(hit.rows, strict.rows)
        for _, r in ipairs(hit.rows) do
            eq(hit.scrollEvidence[r].token, ns.Storage.Token(c.db, r.guid, r.id))
        end
        opts.character = "native-1"
        local filtered = finish(ns.ViewModel.NewBuildJob(c.db, c.fresh, opts, 200, cache, "enUS"))
        eq(#filtered.rows, 1)
        local r = filtered.rows[1]
        c.fresh[r.guid .. ":" .. r.id] = { generation = r.generation, fields = {} }
        finish(ns.ViewModel.NewBuildJob(c.db, c.fresh, opts, 200, cache, "enUS"))
        c.fresh[r.guid .. ":" .. r.id].fields.skill = true
        local changed = finish(ns.ViewModel.NewBuildJob(c.db, c.fresh, opts, 200, cache, "enUS"))
        equivalent(changed.rows, finish(ns.ViewModel.NewBuildJob(c.db, c.fresh, opts, 200)).rows)
    end)
    case("U17b one profession commit reuses unrelated expansion and locale Row identity only reprepare", function()
        local _, _, c, _, _, ns = newview(48)
        local cache = ns.ViewModel.NewDisplayCache()
        modelCounts(ns, function(s)
            finish(ns.ViewModel.NewBuildJob(c.db, c.fresh, {}, 200, cache, "enUS"))
            check(
                ns.Storage.Apply(
                    c.db,
                    { guid = "native-1", name = "Renamed", realm = "Realm", classToken = "MAGE" },
                    packs[1][2],
                    packs[1][3],
                    101,
                    "fixture"
                )
            )
            resetCounts(s)
            local changed = finish(ns.ViewModel.NewBuildJob(c.db, c.fresh, {}, 200, cache, "enUS"))
            eq(s.requests, 1)
            eq(s.expanded, 1)
            eq(s.Row, 1)
            equivalent(changed.rows, finish(ns.ViewModel.NewBuildJob(c.db, c.fresh, {}, 200)).rows)
            resetCounts(s)
            finish(ns.ViewModel.NewBuildJob(c.db, c.fresh, {}, 200, cache, "deDE"))
            eq(s.requests, 0)
            eq(s.expanded, 0)
            eq(s.Row, 48)
        end)
    end)
    case("U17b old Row and iterator callbacks never admit publish or erase newer cache owner", function()
        for _, mode in ipairs({ "Row", "iterator", "copy", "cancel" }) do
            local _, _, c, _, _, ns = newview(2)
            local cache = ns.ViewModel.NewDisplayCache()
            local newer, old
            local fired = false
            local target, key = ns.ViewModel, "Row"
            if mode == "iterator" then
                target, key = ns.Storage, "NewDisplayIterator"
            elseif mode == "copy" then
                target, key = ns.Core, "Copy"
            end
            local fn = target[key]
            target[key] = function(...)
                if old and not fired then
                    fired = true
                    if mode == "cancel" then
                        old:Cancel()
                    else
                        newer = finish(ns.ViewModel.NewBuildJob(c.db, c.fresh, {}, 200, cache, "enUS"))
                    end
                end
                return fn(...)
            end
            old = ns.ViewModel.NewBuildJob(c.db, c.fresh, {}, 200, cache, "enUS")
            while old.status == "running" do
                old:Step()
            end
            check(fired)
            check(old.status == "failed" or old.status == "cancelled")
            eq(old.rows, nil)
            eq(old.scrollEvidence, nil)
            if newer then
                local current = finish(ns.ViewModel.NewBuildJob(c.db, c.fresh, {}, 200, cache, "enUS"))
                eq(current.work.selectionHits, 1)
                equivalent(current.rows, newer.rows)
            end
        end
    end)
    local function findup(fn, name, seen)
        seen = seen or {}
        if type(fn) ~= "function" or seen[fn] then
            return
        end
        seen[fn] = true
        for i = 1, 100 do
            local key, v = debug.getupvalue(fn, i)
            if not key then
                break
            end
            if key == name then
                return v, fn, i
            end
        end
        for i = 1, 100 do
            local key, v = debug.getupvalue(fn, i)
            if not key then
                break
            end
            local a, b, c = findup(v, name, seen)
            if a ~= nil then
                return a, b, c
            end
        end
    end
    local function oracle(ns, db, fresh, opts, now)
        return finish(ns.ViewModel.NewBuildJob(db, fresh, opts or {}, now))
    end
    local function cached(ns, db, fresh, opts, now, cache, locale)
        return finish(ns.ViewModel.NewBuildJob(db, fresh, opts or {}, now, cache, locale))
    end
    case("U17b incremental selection emits at most one row and merges at most128operations per Step", function()
        local _, _, c, _, _, ns = newview(96)
        local cache = ns.ViewModel.NewDisplayCache()
        for pass = 1, 2 do
            local job = ns.ViewModel.NewBuildJob(c.db, c.fresh, {}, 200, cache, "enUS")
            while job.status == "running" do
                local emitted = job.work.emitted
                job:Step()
                check(job.work.emitted - emitted <= 1)
                check(job.work.maxOperations <= 128)
                if job.status == "running" then
                    eq(job.rows, nil)
                end
            end
            eq(job.status, "complete")
            eq(#job.rows, 96)
            if pass == 2 then
                eq(job.work.selectionHits, 1)
                eq(job.work.operations, 0)
                eq(job.work.expansions, 0)
                eq(job.work.prepared, 0)
            end
        end
    end)
    case("U17b OTHER profession Apply changes ALL character templates without unrelated record misses", function()
        local _, _, c, _, _, ns = newview(2)
        local cache = ns.ViewModel.NewDisplayCache()
        check(
            ns.Storage.Apply(
                c.db,
                { guid = "native-1", name = "Before", realm = "Old", classToken = "MAGE" },
                packs[2][2],
                packs[2][3],
                100,
                "fixture"
            )
        )
        cached(ns, c.db, c.fresh, {}, 200, cache, "enUS")
        check(
            ns.Storage.Apply(
                c.db,
                { guid = "native-1", name = "After", realm = "New", classToken = "WARRIOR" },
                packs[2][2],
                packs[2][3],
                101,
                "fixture"
            )
        )
        local changed = cached(ns, c.db, c.fresh, {}, 200, cache, "enUS")
        eq(changed.work.expansions, 1)
        eq(changed.work.prepared, 2)
        local names = 0
        for _, r in ipairs(changed.rows) do
            if r.guid == "native-1" then
                names = names + 1
                eq(r.name, "After")
                eq(r.realm, "New")
                eq(r.classToken, "WARRIOR")
            end
        end
        eq(names, 2)
        equivalent(changed.rows, oracle(ns, c.db, c.fresh, {}, 200).rows)
    end)
    case("U17b projection accounting and final-check callbacks cannot admit or erase a newer cache owner", function()
        for _, point in ipairs({ "displayProjection", "displayCost", "final-check" }) do
            for _, cancel in ipairs({ false, true }) do
                local _, _, c, _, _, ns = newview(2)
                local cache = ns.ViewModel.NewDisplayCache()
                local fn, t, k
                if point == "final-check" then
                    t = ns.Storage
                    k = "Check"
                    fn = t[k]
                else
                    fn, t, k = findup(ns.ViewModel.NewBuildJob, point)
                    check(fn)
                end
                local job, newer, fired
                local function replacement(...)
                    local result = fn(...)
                    if job and not fired and (point ~= "final-check" or job.phase == "verify-freshness") then
                        fired = true
                        if cancel then
                            job:Cancel()
                        else
                            newer = cached(ns, c.db, {}, nil, 200, cache, "enUS")
                        end
                    end
                    return result
                end
                if point == "final-check" then
                    t[k] = replacement
                else
                    debug.setupvalue(t, k, replacement)
                end
                job = ns.ViewModel.NewBuildJob(c.db, {}, nil, 200, cache, "enUS")
                while job.status == "running" do
                    job:Step()
                end
                if point == "final-check" then
                    t[k] = fn
                else
                    debug.setupvalue(t, k, fn)
                end
                check(fired)
                check(job.status == "failed" or job.status == "cancelled")
                eq(job.rows, nil)
                if newer then
                    local next = cached(ns, c.db, {}, nil, 200, cache, "enUS")
                    eq(next.work.selectionHits, 1)
                    equivalent(next.rows, newer.rows)
                end
            end
        end
    end)
    case("U17b callback retaining its returned Row cannot mutate the private template after preparation", function()
        local _, _, c, _, _, ns = newview(2)
        local cache = ns.ViewModel.NewDisplayCache()
        local row = ns.ViewModel.Row
        local returned = {}
        ns.ViewModel.Row = function(...)
            local r = row(...)
            returned[#returned + 1] = r
            return r
        end
        local first = cached(ns, c.db, {}, nil, 200, cache)
        for _, r in ipairs(returned) do
            r.cells[1] = "POISON"
            r.gear.tool.text = "POISON"
        end
        local hit = cached(ns, c.db, {}, nil, 200, cache)
        equivalent(hit.rows, first.rows)
        eq(hit.work.prepared, 0)
    end)
    case("U17b terminal cached jobs release private selection pins rather than retaining historical entries", function()
        for _, cancel in ipairs({ false, true }) do
            local _, _, c, _, _, ns = newview(2)
            local cache = ns.ViewModel.NewDisplayCache()
            cached(ns, c.db, {}, nil, 200, cache)
            local job = ns.ViewModel.NewBuildJob(c.db, {}, nil, 200, cache)
            if cancel then
                while job.phase ~= "selection" do
                    job:Step()
                end
                job:Step()
                job:Cancel()
            else
                finish(job)
            end
            eq(findup(job.Step, "selectionHit"), nil, "terminal cached selection must not pin evicted entries")
            eq(findup(job.Step, "selectionKey"), nil, "terminal cached key released")
            eq(
                cached(ns, c.db, {}, nil, 200, cache).work.selectionHits,
                1,
                "cleanup must not clear retained cache selection"
            )
        end
    end)
    case("U17b archive delete relearn recreate and handle rebind never resurrect membership", function()
        local _, _, c, _, _, ns = newview(3)
        local S, V = ns.Storage, ns.ViewModel
        local cache = V.NewDisplayCache()
        local id = packs[1][2].skillLineID
        cached(ns, c.db, {}, nil, 200, cache)
        check(S.Archive(c.db, "native-1", id, 201, "fixture"))
        local active = cached(ns, c.db, {}, nil, 202, cache)
        eq(#active.rows, 2)
        local archived = cached(ns, c.db, {}, { archived = true }, 202, cache)
        eq(#archived.rows, 1)
        check(archived.rows[1].archived)
        local oldGeneration = archived.rows[1].generation
        check(
            S.Apply(
                c.db,
                { guid = "native-1", name = "Relearn", realm = "R" },
                packs[1][2],
                packs[1][3],
                203,
                "fixture"
            )
        )
        active = cached(ns, c.db, {}, nil, 204, cache)
        eq(#active.rows, 3)
        local found
        for _, r in ipairs(active.rows) do
            if r.guid == "native-1" then
                found = r
            end
        end
        check(found.generation > oldGeneration)
        check(S.Delete(c.db, { guid = "native-1", id = id, generation = oldGeneration }, true))
        eq(#cached(ns, c.db, {}, { archived = true }, 205, cache).rows, 0)
        check(S.Delete(c.db, { guid = "native-1", character = true }, true))
        eq(#cached(ns, c.db, {}, nil, 205, cache).rows, 2)
        check(
            S.Apply(
                c.db,
                { guid = "native-1", name = "Recreate", realm = "R" },
                packs[1][2],
                packs[1][3],
                206,
                "fixture"
            )
        )
        local recreated = cached(ns, c.db, {}, nil, 207, cache)
        eq(#recreated.rows, 3)
        equivalent(recreated.rows, oracle(ns, c.db, {}, nil, 207).rows)
        local newdb = S.New()
        eq(#cached(ns, newdb, {}, nil, 207, cache).rows, 0)
        local again = cached(ns, c.db, {}, nil, 207, cache)
        eq(again.work.expansions, 3)
    end)
    case("U17b >128records and active plus archive LRU never truncate account views", function()
        local _, _, c, _, _, ns = newview(144)
        local cache = ns.ViewModel.NewDisplayCache()
        local large = cached(ns, c.db, {}, nil, 200, cache)
        eq(#large.rows, 144)
        eq(large.work.entries, 128)
        check(large.work.evictions >= 16)
        check(large.work.units <= 16 * 1024 * 1024)
        equivalent(large.rows, oracle(ns, c.db, {}, nil, 200).rows)
        for n = 1, 24 do
            check(ns.Storage.Archive(c.db, "native-" .. n, packs[(n - 1) % 8 + 1][2].skillLineID, 201, "fixture"))
        end
        local archive = cached(ns, c.db, {}, { archived = true }, 202, cache)
        eq(#archive.rows, 24)
        local active = cached(ns, c.db, {}, nil, 202, cache)
        eq(#active.rows, 120)
        check(active.work.entries <= 128)
        check(active.work.units <= 16 * 1024 * 1024)
        equivalent(active.rows, oracle(ns, c.db, {}, nil, 202).rows)
        equivalent(archive.rows, oracle(ns, c.db, {}, { archived = true }, 202).rows)
    end)
    case("U17b120source changes options and exact-time variants remain bounded with complete rows", function()
        local _, _, c, _, _, ns = newview(4)
        local cache = ns.ViewModel.NewDisplayCache()
        local peak = 0
        for n = 1, 120 do
            local index = (n - 1) % 4 + 1
            local p = packs[index]
            check(
                ns.Storage.Apply(
                    c.db,
                    { guid = "native-" .. index, name = "Name" .. n, realm = "R" },
                    p[2],
                    p[3],
                    200 + n,
                    "fixture"
                )
            )
            local opts =
                { sortColumn = n % 14 + 1, sortDescending = n % 2 == 0, currentPlayerGUID = "native-" .. index }
            local job = cached(ns, c.db, c.fresh, opts, 200 + n, cache, n % 2 == 0 and "enUS" or "deDE")
            eq(#job.rows, 4)
            eq(job.work.entries, 4)
            check(job.work.units <= 16 * 1024 * 1024)
            peak = math.max(peak, job.work.units)
            if n % 30 == 0 then
                equivalent(job.rows, oracle(ns, c.db, c.fresh, opts, 200 + n).rows)
            end
        end
        print("U17b120source/option/time churn peakUnits=" .. peak)
    end)
    case("U17b oversize prepared projection bypasses admission yet renders every row and no negative cache", function()
        local _, _, c, _, _, ns = newview(1)
        local cache = ns.ViewModel.NewDisplayCache()
        local row = ns.ViewModel.Row
        local extra = string.rep("x", 16 * 1024 * 1024)
        ns.ViewModel.Row = function(...)
            local r = row(...)
            r.extra = extra
            return r
        end
        for _ = 1, 2 do
            local job = cached(ns, c.db, {}, nil, 200, cache)
            eq(#job.rows, 1)
            eq(job.rows[1].extra, extra)
            eq(job.work.entries, 0)
            eq(job.work.expansions, 1)
            check(job.work.units <= 16 * 1024 * 1024)
        end
        ns.ViewModel.Row = row
        local good = cached(ns, c.db, {}, nil, 200, cache)
        eq(good.work.entries, 1)
    end)
    for _, bad in ipairs({ "cycle", "metatable", "function", "thread" }) do
        case("U17b unexpected prepared projection fails safely and never poisons reusable cache " .. bad, function()
            local _, _, c, _, _, ns = newview(1)
            local cache = ns.ViewModel.NewDisplayCache()
            local row = ns.ViewModel.Row
            cached(ns, c.db, {}, nil, 200, cache)
            ns.ViewModel.Row = function(...)
                local r = row(...)
                if bad == "cycle" then
                    r.extra = r
                elseif bad == "metatable" then
                    r.extra = setmetatable({}, {})
                elseif bad == "function" then
                    r.extra = function() end
                else
                    r.extra = coroutine.create(function() end)
                end
                return r
            end
            local failed = ns.ViewModel.NewBuildJob(c.db, {}, nil, 201, cache)
            while failed.status == "running" do
                failed:Step()
            end
            eq(failed.status, "failed")
            eq(failed.rows, nil)
            ns.ViewModel.Row = row
            local good = cached(ns, c.db, {}, nil, 200, cache)
            eq(good.work.expansions, 0)
            equivalent(good.rows, oracle(ns, c.db, {}, nil, 200).rows)
        end)
    end
    case(
        "U17b missing invalid handle and changed Row identity never silently fall back or reuse preparation",
        function()
            local _, _, c, _, _, ns = newview(2)
            local cache = ns.ViewModel.NewDisplayCache()
            eq(ns.ViewModel.NewBuildJob(c.db, {}, nil, 200, {}).status, "failed")
            cached(ns, c.db, {}, nil, 200, cache)
            local row = ns.ViewModel.Row
            ns.ViewModel.Row = function(...)
                return row(...)
            end
            local new = cached(ns, c.db, {}, nil, 200, cache)
            eq(new.work.expansions, 0)
            eq(new.work.prepared, 2)
        end
    )
    case("U17b missing freshness and same-pointer changes during admission prevent final publication", function()
        for _, mode in ipairs({ "edit", "add", "remove", "cancel", "newer", "source" }) do
            local _, _, c, _, _, ns = newview(2)
            local cache = ns.ViewModel.NewDisplayCache()
            local fresh = { x = { generation = 1, fields = { skill = true } } }
            local job
            local fired = false
            local row = ns.ViewModel.Row
            ns.ViewModel.Row = function(...)
                if not fired then
                    fired = true
                    if mode == "edit" then
                        fresh.x.fields.skill = false
                    elseif mode == "add" then
                        fresh.y = {}
                    elseif mode == "remove" then
                        fresh.x = nil
                    elseif mode == "cancel" then
                        job:Cancel()
                    elseif mode == "newer" then
                        cached(ns, c.db, {}, nil, 200, cache)
                    else
                        check(
                            ns.Storage.Apply(
                                c.db,
                                { guid = "native-1", name = "New", realm = "R" },
                                packs[1][2],
                                packs[1][3],
                                201,
                                "fixture"
                            )
                        )
                    end
                end
                return row(...)
            end
            job = ns.ViewModel.NewBuildJob(c.db, fresh, nil, 200, cache)
            while job.status == "running" do
                job:Step()
            end
            check(fired)
            check(job.status == "failed" or job.status == "cancelled")
            eq(job.rows, nil)
            eq(job.scrollEvidence, nil)
            ns.ViewModel.Row = row
            eq(#cached(ns, c.db, {}, nil, 201, cache).rows, 2)
        end
    end)
    case("U17b actual strict oversized expanded record bypasses cache without losing its row", function()
        local _, _, c, _, _, ns = newview(0)
        local S, C = ns.Storage, ns.Core
        local fields = {}
        local long = string.rep("s", 4096)
        for i = 1, 2200 do
            fields["slot" .. i] = C.Observation("unknown", nil, 100, long, long)
        end
        check(S.Apply(c.db, { guid = "oversize", name = "Oversize", realm = "R" }, packs[1][2], fields, 100, "fixture"))
        local cache = ns.ViewModel.NewDisplayCache()
        for _ = 1, 2 do
            local job = cached(ns, c.db, {}, nil, 200, cache)
            eq(#job.rows, 1)
            eq(job.work.entries, 0)
            eq(job.work.expansions, 1)
            equivalent(job.rows, oracle(ns, c.db, {}, nil, 200).rows)
        end
    end)
    case("U17b opaque token identity is preserved without trusting copying or costing its graph", function()
        local _, _, c, _, _, ns = newview(2)
        local cache = ns.ViewModel.NewDisplayCache()
        local token = ns.Storage.Token(c.db, "native-1", packs[1][2].skillLineID)
        token.self = token
        token.callback = function()
            error("opaque token graph must never be invoked")
        end
        cached(ns, c.db, {}, nil, 200, cache)
        local hit = cached(ns, c.db, {}, nil, 200, cache)
        eq(hit.work.selectionHits, 1)
        for _, r in ipairs(hit.rows) do
            if r.guid == "native-1" then
                eq(hit.scrollEvidence[r].token, token)
            end
        end
    end)
    case("U17b deterministic accounting includes bounded cache and selection metadata not only expansions", function()
        local _, _, c, _, _, ns = newview(0)
        local handle = ns.ViewModel.NewDisplayCache()
        local registry = findup(ns.ViewModel.NewDisplayCache, "displayCaches")
        local cache = registry[handle]
        local function cost()
            local seen = {}
            local opaque = { [c.db] = true }
            for _, entry in ipairs(cache.entries) do
                opaque[entry.descriptor.token] = true
            end
            local function visit(v)
                if type(v) == "string" then
                    return #v
                end
                if type(v) ~= "table" or opaque[v] or seen[v] then
                    return 0
                end
                seen[v] = true
                local units = 64
                for k, x in pairs(v) do
                    units = units + 32 + visit(k) + visit(x)
                end
                return units
            end
            return visit(cache)
        end
        cached(ns, c.db, {}, nil, 200, handle)
        check(cache.units >= cost(), "empty cache metadata undercount: " .. cache.units .. " < " .. cost())
        check(ns.Storage.Apply(c.db, { guid = "small", name = "S", realm = "R" }, packs[1][2], {}, 100, "fixture"))
        for _, now in ipairs({ 200, 201, 201 }) do
            cached(ns, c.db, {}, nil, now, handle)
            check(cache.units >= cost(), "full cache metadata undercount: " .. cache.units .. " < " .. cost())
            check(cache.units <= 16 * 1024 * 1024)
            check(#cache.entries <= 128)
            check(not cache.selection or #cache.selection.refs <= 128)
        end
    end)
    case(
        "U17b selected raw corruption ownership and catalogue drift on misses fail both paths independently",
        function()
            for _, mode in ipairs({ "counter", "owner", "generation", "field", "catalogue" }) do
                local _, _, c, _, root, ns = newview(1)
                local p = root.characters["native-1"].professions[packs[1][2].skillLineID]
                if mode == "counter" then
                    p.nextGeneration = p.nextGeneration + 1
                elseif mode == "owner" then
                    p.active = assert(ns.Core.Copy(p.active))
                elseif mode == "generation" then
                    p.active.generation = p.active.generation + 1
                elseif mode == "field" then
                    p.active.fields.skill.last.value.skillLevel = "invalid"
                else
                    local _, cat = next(root.catalogs)
                    check(cat)
                    cat.extra = "drift"
                end
                local job = ns.ViewModel.NewBuildJob(c.db, {}, nil, 200, ns.ViewModel.NewDisplayCache())
                while job.status == "running" do
                    job:Step()
                end
                eq(job.status, "failed")
                eq(job.rows, nil)
                local strict = ns.ViewModel.NewBuildJob(c.db, {}, nil, 200)
                while strict.status == "running" do
                    strict:Step()
                end
                eq(strict.status, "failed")
                eq(strict.rows, nil)
                check(not ns.Storage.Active(c.db, "native-1", packs[1][2].skillLineID))
            end
        end
    )
    local function strictRefresh(ui, ns, settle)
        local fn = ns.ViewModel.NewBuildJob
        ns.ViewModel.NewBuildJob = function(db, fresh, opts, now)
            return fn(db, fresh, opts, now)
        end
        ui:Refresh()
        settle()
        ns.ViewModel.NewBuildJob = fn
    end
    local function hoverSurface(ui, e)
        local out = {}
        for _, shift in ipairs({ false, true }) do
            e.IsShiftKeyDown = function()
                return shift
            end
            local group = {}
            out[#out + 1] = group
            for _, w in ipairs(ui.widgets) do
                if w.row then
                    local values = {}
                    group[#group + 1] = values
                    for _, cell in ipairs(w.cells) do
                        e.GameTooltip.link = nil
                        e.GameTooltip:ClearLines()
                        cell.scripts.OnEnter(cell)
                        values[#values + 1] =
                            { link = e.GameTooltip.link, lines = assert(refreshCore.Copy(e.GameTooltip.lines)) }
                        if cell.scripts.OnLeave then
                            cell.scripts.OnLeave(cell)
                        end
                    end
                    for _, b in ipairs(w.bars) do
                        if b.tree then
                            e.GameTooltip:ClearLines()
                            b.scripts.OnEnter(b)
                            values[#values + 1] = { lines = assert(refreshCore.Copy(e.GameTooltip.lines)) }
                            if b.scripts.OnLeave then
                                b.scripts.OnLeave(b)
                            end
                        end
                    end
                end
            end
        end
        return out
    end
    case(
        "U17b cached known and positive Tool letter icons quality enchants bars and "
            .. "both hover surfaces equal strict native oracle",
        function()
            local ui, e, c, _, _, ns, settle = newview(13, { professions = true, positiveLetters = true })
            -- Identical physical histories: legacy and native refresh legitimately keep
            -- different hidden tree widths. The oracle differs ONLY in strict build path.
            local old, oe, _, _, _, ons, osettle = newview(13, { professions = true, positiveLetters = true })
            ui:Refresh()
            settle()
            strictRefresh(old, ons, osettle)
            equivalent(surface(ui), surface(old))
            equivalent(hoverSurface(ui, e), hoverSurface(old, oe))
            local letter, quality, enchanted, knowledge = false, false, false, false
            for _, w in ipairs(ui.widgets) do
                local tool = w.cells[ns.ViewModel.index.Tool]
                letter = letter or tool.statLetter.shown
                quality = quality or tool.qualityFrame.shown
                enchanted = enchanted or tool.enchantBadge.shown
                for _, b in ipairs(w.bars) do
                    knowledge = knowledge or b.tree ~= nil
                end
            end
            check(letter and quality and knowledge)
            -- Explicit enchanted-tool fixture, independent of intrinsic-letter choice.
            local id = packs[1][2]
            local g = assert(ns.Storage.Active(c.db, "native-1", id.skillLineID))
            local tool = assert(ns.Core.Copy(g.fields.tool.last.value))
            tool.enchant = { status = "observed", present = true, id = 8005 }
            check(
                ns.Storage.Apply(
                    c.db,
                    { guid = "native-1", name = "Tool", realm = "R" },
                    id,
                    { tool = ns.Core.Observation("observed", tool, 201, "fixture") },
                    201,
                    "fixture"
                )
            )
            ui:Refresh()
            settle()
            for _, w in ipairs(ui.widgets) do
                if w.row.guid == "native-1" then
                    check(w.cells[ns.ViewModel.index.Tool].enchantBadge.shown)
                end
            end
        end
    )
    case(
        "U17b all seven evidenced Tool categories keep positive letters alongside "
            .. "quality enchant icon and Shift detail",
        function()
            local ui, e, c, _, _, ns, settle = newview(1, { positiveLetters = true })
            local id = packs[1][2]
            local cache = ns.ViewModel.NewDisplayCache()
            for _, spec in ipairs({
                { "Crafting Speed", "C" },
                { "Ingenuity", "I" },
                { "Multicraft", "M" },
                { "Resourcefulness", "R" },
                { "Deftness", "D" },
                { "Finesse", "F" },
                { "Perception", "P" },
            }) do
                local g = assert(ns.Storage.Active(c.db, "native-1", id.skillLineID))
                local tool = assert(ns.Core.Copy(g.fields.tool.last.value))
                tool.toolStat.value = spec[1]
                tool.enchant = { status = "observed", present = true, id = 8005 }
                check(
                    ns.Storage.Apply(
                        c.db,
                        { guid = "native-1", name = "Tool", realm = "R" },
                        id,
                        { tool = ns.Core.Observation("observed", tool, 201, "fixture") },
                        201,
                        "fixture"
                    )
                )
                local job = cached(ns, c.db, {}, nil, 220, cache)
                local row = job.rows[1]
                eq(row.gear.tool.toolLetter, spec[2])
                equivalent(job.rows, oracle(ns, c.db, {}, nil, 220).rows)
                ui:Refresh()
                settle()
                local cell = ui.widgets[1].cells[ns.ViewModel.index.Tool]
                eq(cell.statLetter.text, spec[2])
                check(
                    cell.statLetter.shown
                        and cell.itemIcon.shown
                        and cell.qualityFrame.shown
                        and cell.enchantBadge.shown
                )
                local h = hoverSurface(ui, e)
                check(#h == 2)
            end
        end
    )
    for _, state in ipairs({ "unknown", "empty", "not_applicable" }) do
        case("U17b hot cache preserves unknown empty N/A and stale full projection " .. state, function()
            local _, _, c, _, _, ns = newview(13, { professions = true, positiveLetters = true })
            local id = packs[1][2]
            local obs = ns.Core.Observation(state, nil, 201, "fixture")
            check(
                ns.Storage.Apply(
                    c.db,
                    { guid = "native-1", name = "State", realm = "R" },
                    id,
                    { tool = obs, concentration = ns.Core.Observation("unknown", nil, 201, "fixture") },
                    201,
                    "fixture"
                )
            )
            local cache = ns.ViewModel.NewDisplayCache()
            cached(ns, c.db, c.fresh, nil, 220, cache)
            local hit = cached(ns, c.db, c.fresh, nil, 220, cache)
            equivalent(hit.rows, oracle(ns, c.db, c.fresh, nil, 220).rows)
            for _, r in ipairs(hit.rows) do
                if r.guid == "native-1" then
                    check(r.concentrationState.stale)
                    check(not r.gear.tool.toolLetter)
                    eq(
                        r.concentrationValue.quantity,
                        assert(ns.Storage.Active(c.db, r.guid, r.id)).fields.concentration.last.value.quantity
                    )
                end
            end
        end)
    end
    local function timerCounts(_, e, c, ns, body)
        local s =
            { Active = 0, Read = 0, Copy = 0, heavy = 0, Clock = 0, Estimate = 0, Build = 0, Create = 0, Iterator = 0 }
        local restore = {}
        local function wrap(t, k, label, inspect)
            local fn = t[k]
            t[k] = function(...)
                s[label] = s[label] + 1
                if inspect then
                    inspect(...)
                end
                return fn(...)
            end
            restore[#restore + 1] = function()
                t[k] = fn
            end
        end
        for _, k in ipairs({ "Active", "Read" }) do
            wrap(ns.Storage, k, k)
        end
        wrap(ns.Core, "Copy", "Copy", function(v)
            if type(v) == "table" and (v.fields or v.generation or v.kind) then
                s.heavy = s.heavy + 1
            end
        end)
        wrap(c, "Now", "Clock")
        wrap(ns.ViewModel, "ConcentrationEstimate", "Estimate")
        wrap(ns.ViewModel, "NewBuildJob", "Build")
        wrap(ns.Storage, "NewDisplayIterator", "Iterator")
        wrap(e, "CreateFrame", "Create")
        local ok, why = xpcall(body, debug.traceback)
        for i = #restore, 1, -1 do
            restore[i]()
        end
        assert(ok, why)
        return s
    end
    for _, count in ipairs({ 48, 96 }) do
        case(
            "U17b qualified due and coincident timer stays scalar with one clock <=12estimates rows=" .. count,
            function()
                local ui, e, c, st, root, ns = newview(count)
                local verify = unchanged({ root, c.fresh, ui.rows })
                for _, move in ipairs({ false, true }) do
                    local s = timerCounts(ui, e, c, ns, function()
                        st.at = st.at + 30
                        if move then
                            wheel(ui)
                        end
                        ui.frame.scripts.OnUpdate(ui.frame, 30)
                    end)
                    for _, k in ipairs({ "Active", "Read", "heavy", "Build", "Create", "Iterator" }) do
                        eq(s[k], 0, k)
                    end
                    eq(s.Clock, 1)
                    check(s.Estimate <= 12)
                    check(s.Estimate > 0)
                end
                verify()
            end
        )
    end
    for _, mode in ipairs({ "nil", "backward", "nan", "string" }) do
        case(
            "U17b scalar timer invalid or backward clock clears cyan without inventing observations " .. mode,
            function()
                local ui, e, c, st, root, ns = newview(48)
                local verify = unchanged({ root, c.fresh, ui.rows })
                if mode == "nil" then
                    st.at = nil
                elseif mode == "backward" then
                    st.at = 0
                elseif mode == "nan" then
                    st.at = 0 / 0
                else
                    st.at = "invalid"
                end
                local s = timerCounts(ui, e, c, ns, function()
                    ui.frame.scripts.OnUpdate(ui.frame, 30)
                end)
                eq(s.Active, 0)
                eq(s.Read, 0)
                eq(s.Clock, 1)
                for _, w in ipairs(ui.widgets) do
                    check(not w.cells[ns.ViewModel.index.Concentration].estimate.shown)
                end
                verify()
            end
        )
    end
    local timerModes = { "missing", "wrongtoken", "GUID", "revision", "epoch", "dirty", "full", "pending", "repair" }
    for _, mode in ipairs(timerModes) do
        case(
            "U17b scalar timer qualification rejects missing provenance or retains strict unqualified path " .. mode,
            function()
                local ui, e, c, st, _, ns, _ = newview(48)
                local n = private(ui.Render, "native")
                local scope = findup(ui.Render, "readyScroll")
                check(scope)
                if mode == "missing" then
                    scope.evidence[ui.rows[1]] = nil
                elseif mode == "wrongtoken" then
                    scope.evidence[ui.rows[1]].token = {}
                elseif mode == "GUID" then
                    st.guid = "different"
                    ui.options.currentPlayerGUID = st.guid
                elseif mode == "revision" then
                    check(
                        ns.Storage.Apply(
                            c.db,
                            { guid = "native-1", name = "Changed", realm = "R" },
                            packs[1][2],
                            packs[1][3],
                            201,
                            "fixture"
                        )
                    )
                elseif mode == "epoch" then
                    n.epoch = -1
                elseif mode == "dirty" then
                    n.physicalDirty = true
                elseif mode == "pending" then
                    ui:Refresh()
                    check(ui.buildJob)
                elseif mode == "repair" then
                    n.physicalDirty = true
                    n.disabled = true
                end
                local s = timerCounts(ui, e, c, ns, function()
                    st.at = 230
                    if mode == "full" then
                        ui:Render()
                    else
                        ui.frame.scripts.OnUpdate(ui.frame, 30)
                    end
                end)
                if mode == "epoch" or mode == "dirty" or mode == "full" or mode == "repair" then
                    check(s.Active > 0, "strict selected audits retained")
                elseif mode == "pending" then
                    eq(s.Clock, 0)
                    eq(s.Active, 0)
                else
                    check(ui.retained or n.disabled or n.physicalDirty, "unsafe evidence/context rejected")
                    for _, w in ipairs(ui.widgets) do
                        if w.shown then
                            check(not w.cells[ns.ViewModel.index.Concentration].estimate.shown)
                        end
                    end
                end
            end
        )
    end
    case("U17b locale captured once missing stable invalid and throwing setup fails safely", function()
        for _, mode in ipairs({ "valid", "missing", "throw", "nil", "number", "empty", "reentry" }) do
            local ui, e, _, _, _, _, settle = newview(48)
            local calls = 0
            if mode ~= "missing" then
                e.GetLocale = function()
                    calls = calls + 1
                    if mode == "throw" then
                        error("locale unavailable")
                    elseif mode == "nil" then
                        return nil
                    elseif mode == "number" then
                        return 4
                    elseif mode == "empty" then
                        return ""
                    elseif mode == "reentry" then
                        ui:StopBuild()
                        return "enUS"
                    end
                    return "enUS"
                end
            end
            ui:Refresh()
            if mode == "valid" or mode == "missing" then
                settle()
                check(not ui.retained)
            else
                check(ui.retained)
                eq(ui.buildJob, nil)
            end
            eq(calls, mode == "missing" and 0 or 1)
        end
    end)
    case("U17b cached view is never strict confirmation scope or source authority", function()
        for _, mode in ipairs({ "wrong-generation", "wrong-profession", "raw-corrupt", "unconfirmed" }) do
            local ui, _, _, _, root, _, settle = newview(48)
            ui:Refresh()
            settle()
            local row = ui.rows[1]
            ui.selected = row
            ui:Lifecycle("delete")
            check(ui.confirmation)
            if mode == "wrong-generation" then
                ui.confirmation.scope.generation = row.generation + 100
            elseif mode == "wrong-profession" then
                ui.confirmation.scope.id = 1
            elseif mode == "raw-corrupt" then
                root.characters[row.guid].professions[row.id].active.fields.skill.last.value.skillLevel = "invalid"
            end
            local verify = unchanged(root)
            eq(ui:FinishConfirmation(mode ~= "unconfirmed"), false)
            verify()
        end
    end)
    case("U17b movement performs no cache construction lookup admission or directory work", function()
        local ui, e, c, _, _, ns = newview(96)
        local registry = findup(ns.ViewModel.NewDisplayCache, "displayCaches")
        local handle = next(registry)
        check(handle)
        eq(next(registry, handle), nil)
        local cache = registry[handle]
        local tick, units, entries = cache.tick, cache.units, #cache.entries
        local s = timerCounts(ui, e, c, ns, function()
            for _ = 1, 5 do
                wheel(ui)
                frame(ui)
            end
        end)
        eq(s.Build, 0)
        eq(s.Iterator, 0)
        eq(s.Active, 0)
        eq(s.Read, 0)
        eq(s.Clock, 0)
        eq(s.Create, 0)
        eq(cache.tick, tick)
        eq(cache.units, units)
        eq(#cache.entries, entries)
    end)
    case("U17b display iterator schedules private owners and one catalogue per Step", function()
        local ui, _, c, _, root, ns = newview(48)
        local verify = unchanged({ root, c.fresh, ui.rows })
        local it = ns.Storage.NewDisplayIterator(c.db, false)
        local seen = 0
        while it.status == "running" do
            local records, cats = it.work.records, it.work.catalogues
            it:Step()
            check(it.work.maxEdges <= 128)
            check(it.work.records - records + it.work.catalogues - cats <= 1)
            if it.item then
                seen = seen + 1
                local d = it.item
                local guid, id = d.guid, d.id
                eq(d.token, ns.Storage.Token(c.db, guid, id))
                d.guid = "attacker"
                d.id = 1
                d.generation = 999
                d.c.name = "edited"
                d.identity.skillLineID = 1
                check(it:RequestRecord())
                eq(it.record, nil, "request schedules ONLY")
                repeat
                    local before = it.work.catalogues
                    it:Step()
                    check(it.work.catalogues - before <= 1)
                    eq(it.status, "running", it.reason)
                until it.record
                eq(it.record.guid, guid)
                eq(it.record.id, id)
                equivalent(it.record.g, assert(ns.Storage.Active(c.db, guid, id)))
            end
        end
        eq(it.status, "complete")
        eq(seen, 48)
        eq(it.item, nil)
        eq(it.record, nil)
        verify()
    end)
    case("U17b display iterator cancellation duplicate requests revision and reentry clear outputs", function()
        for _, mode in ipairs({ "cancel", "duplicate", "revision", "copy-reentry" }) do
            local _, _, c, _, _, ns = newview(1)
            local it = ns.Storage.NewDisplayIterator(c.db, false)
            it:Step()
            check(it.item)
            check(it:RequestRecord())
            if mode == "cancel" then
                it:Cancel()
            elseif mode == "duplicate" then
                check(not it:RequestRecord())
            elseif mode == "revision" then
                check(
                    ns.Storage.Apply(
                        c.db,
                        { guid = "other", name = "Other", realm = "R" },
                        packs[1][2],
                        packs[1][3],
                        100,
                        "fixture"
                    )
                )
            else
                local copy = ns.Core.Copy
                local once = false
                ns.Core.Copy = function(...)
                    if not once then
                        once = true
                        it:Step()
                    end
                    return copy(...)
                end
            end
            it:Step()
            check(it.status == "cancelled" or it.status == "failed")
            eq(it.item, nil)
            eq(it.record, nil)
        end
    end)
    for _, alias in ipairs({ "input", "skill", "concentration", "gear", "metadata" }) do
        case("U17b F1 retained callback payload ownership survives changed-time and hot builds " .. alias, function()
            local _, _, c, _, root, ns = newview(2, { positiveLetters = true })
            local cache = ns.ViewModel.NewDisplayCache()
            local original = ns.ViewModel.Row
            local retained = {}
            ns.ViewModel.Row = function(guid, character, id, g, ...)
                local row = original(guid, character, id, g, ...)
                retained[#retained + 1] = { g = g, c = character, row = row }
                return row
            end
            local opts = { sort = "concentration", attention = "All" }
            cached(ns, c.db, {}, opts, 200, cache, "enUS")
            local saved = unchanged({ root, c.fresh })
            local tokens = {}
            for _, item in ipairs(retained) do
                local row = item.row
                tokens[row.guid] = ns.Storage.Token(c.db, row.guid, row.id)
                if alias == "input" then
                    item.g.fields.skill.last.value.skillLevel = 9999
                elseif alias == "skill" then
                    row.skill.skillLevel = 9999
                elseif alias == "concentration" then
                    row.concentrationValue.quantity = 9999
                elseif alias == "gear" then
                    check(row.gear.tool.value)
                    row.gear.tool.value.rarity = 4
                else
                    item.c.name = "CALLBACK POISON"
                    item.c.realm = "CALLBACK POISON"
                end
            end
            local changed = cached(ns, c.db, {}, opts, 201, cache, "enUS")
            local strict = oracle(ns, c.db, {}, opts, 201)
            equivalent(changed.rows, strict.rows)
            eq(changed.work.expansions, 0)
            for i, row in ipairs(changed.rows) do
                eq(changed.scrollEvidence[row].token, tokens[row.guid])
                equivalent(changed.scrollEvidence[row].provenance, strict.scrollEvidence[strict.rows[i]].provenance)
            end
            local hot = cached(ns, c.db, {}, opts, 201, cache, "enUS")
            eq(hot.work.selectionHits, 1)
            eq(hot.work.prepared, 0)
            eq(hot.work.expansions, 0)
            equivalent(hot.rows, strict.rows)
            saved()
        end)
    end
    for _, cancel in ipairs({ false, true }) do
        case("U17b F1 callback-facing input clone reentry is checked BEFORE Row cancel=" .. tostring(cancel), function()
            local _, _, c, _, _, ns = newview(2)
            local cache = ns.ViewModel.NewDisplayCache()
            local projection, owner, index = findup(ns.ViewModel.NewBuildJob, "displayProjection")
            local row = ns.ViewModel.Row
            local calls = 0
            local old, newer, fired, afterCallback
            ns.ViewModel.Row = function(...)
                calls = calls + 1
                return row(...)
            end
            debug.setupvalue(owner, index, function(value, ...)
                local result = projection(value, ...)
                if old and not fired and type(value) == "table" and value.g and value.g.fields and value.c then
                    fired = true
                    if cancel then
                        old:Cancel()
                    else
                        newer = cached(ns, c.db, {}, nil, 200, cache, "enUS")
                    end
                    afterCallback = calls
                end
                return result
            end)
            old = ns.ViewModel.NewBuildJob(c.db, {}, nil, 200, cache, "enUS")
            while old.status == "running" do
                old:Step()
            end
            debug.setupvalue(owner, index, projection)
            check(fired)
            check(old.status == "failed" or old.status == "cancelled")
            eq(old.rows, nil)
            eq(calls, afterCallback, "retired cloned input must not reach Row")
            if newer then
                eq(cached(ns, c.db, {}, nil, 200, cache, "enUS").work.selectionHits, 1)
            end
        end)
    end
    for _, populated in ipairs({ false, true }) do
        for _, extra in ipairs({ 0, 1 }) do
            case(
                "U17b F2 exact usable budget boundary still renders populated="
                    .. tostring(populated)
                    .. " extra="
                    .. extra,
                function()
                    local _, _, c, _, _, ns = newview(2)
                    local registry = findup(ns.ViewModel.NewDisplayCache, "displayCaches")
                    local reference = ns.ViewModel.NewDisplayCache()
                    cached(ns, c.db, {}, { character = "native-1" }, 200, reference, "enUS")
                    local entry = registry[reference].entries[1]
                    local variant = entry.cost - entry.expandedCost - 512
                    local cache = ns.ViewModel.NewDisplayCache()
                    if populated then
                        cached(ns, c.db, {}, { character = "native-2" }, 200, cache, "enUS")
                    end
                    local cost, owner, index = findup(ns.ViewModel.NewBuildJob, "displayCost")
                    check(cost)
                    local target = 16 * 1024 * 1024 - 1024 + extra
                    local injected = 0
                    debug.setupvalue(owner, index, function(value, ...)
                        if
                            type(value) == "table"
                            and value.fields
                            and value.identity
                            and value.identity.skillLineID == packs[1][2].skillLineID
                        then
                            injected = injected + 1
                            return target - variant - 512
                        end
                        return cost(value, ...)
                    end)
                    local job = ns.ViewModel.NewBuildJob(c.db, {}, { character = "native-1" }, 200, cache, "enUS")
                    while job.status == "running" do
                        job:Step()
                    end
                    debug.setupvalue(owner, index, cost)
                    eq(job.status, "complete", "near-budget records must bypass rather than fail")
                    eq(injected, 1)
                    eq(#job.rows, 1)
                    equivalent(job.rows, oracle(ns, c.db, {}, { character = "native-1" }, 200).rows)
                    check(registry[cache].units <= 16 * 1024 * 1024)
                    local found
                    for _, v in ipairs(registry[cache].entries) do
                        if v.descriptor.guid == "native-1" then
                            found = v
                        end
                    end
                    if extra == 0 then
                        check(found)
                        eq(found.cost, target)
                        eq(registry[cache].units, 16 * 1024 * 1024)
                    else
                        eq(found, nil)
                        if populated then
                            eq(#registry[cache].entries, 1, "impossible candidate must not evict unrelated entry")
                        end
                    end
                end
            )
        end
    end
    case(
        "U17b F3 FINAL selection cost reentry preserves newer completed identity accounting and next hot reuse",
        function()
            local _, _, c, _, _, ns = newview(2)
            local handle = ns.ViewModel.NewDisplayCache()
            local registry = findup(ns.ViewModel.NewDisplayCache, "displayCaches")
            local state = registry[handle]
            local cost, owner, index = findup(ns.ViewModel.NewBuildJob, "displayCost")
            local old, newer, selection, units, fired
            local newerOpts = { sortColumn = 1, sortDescending = true }
            debug.setupvalue(owner, index, function(value, ...)
                local result = cost(value, ...)
                if
                    old
                    and not fired
                    and old.phase == "verify-freshness"
                    and type(value) == "table"
                    and value.options
                    and value.sessions
                    and value.revision
                then
                    fired = true
                    newer = cached(ns, c.db, {}, newerOpts, 210, handle, "enUS")
                    selection = state.selection
                    units = state.units
                    check(selection)
                end
                return result
            end)
            old = ns.ViewModel.NewBuildJob(c.db, {}, nil, 200, handle, "enUS")
            while old.status == "running" do
                old:Step()
            end
            debug.setupvalue(owner, index, cost)
            check(fired)
            eq(old.status, "failed")
            eq(old.rows, nil)
            eq(state.selection, selection, "old final cost must not overwrite newer selection")
            eq(state.units, units)
            local hot = cached(ns, c.db, {}, newerOpts, 210, handle, "enUS")
            eq(hot.work.selectionHits, 1)
            eq(hot.work.expansions, 0)
            eq(hot.work.prepared, 0)
            equivalent(hot.rows, newer.rows)
        end
    )
    case("U17b F4 build-clock reentry leaves newer pending cache owner alive and next hot build reusable", function()
        local ui, _, c, _, _, ns, settle = newview(8)
        local now = c.Now
        local constructor = ns.ViewModel.NewBuildJob
        local replacement, fired
        local jobs = {}
        ns.ViewModel.NewBuildJob = function(...)
            local j = constructor(...)
            jobs[#jobs + 1] = j
            return j
        end
        c.Now = function(self)
            local info = debug.getinfo(2, "f")
            local setup = false
            if info and info.func then
                for i = 1, 100 do
                    local key = debug.getupvalue(info.func, i)
                    if not key then
                        break
                    end
                    if key == "displayCache" then
                        setup = true
                    end
                end
            end
            if setup and not fired then
                fired = true
                ui:Refresh()
                replacement = ui.buildJob
                check(replacement and replacement.status == "running")
            end
            return now(self)
        end
        ui:Refresh()
        c.Now = now
        ns.ViewModel.NewBuildJob = constructor
        check(fired)
        eq(ui.buildJob, replacement)
        eq(#jobs, 1, "retired outer setup must not construct another cache owner")
        settle()
        eq(replacement.status, "complete")
        check(not ui.retained)
        ui:Refresh()
        local hot = ui.buildJob
        settle()
        eq(hot.status, "complete")
        eq(hot.work.selectionHits, 1)
        eq(hot.work.prepared, 0)
    end)
    local passed, failed, checks = harness.counts()
    print(
        string.format(
            "U17b display cache: %d groups passed; %d failed; %d assertions (synthetic only)",
            passed,
            failed,
            checks
        )
    )
    return passed, failed, checks
end
diagnostic("cache", "phase", "sources", "END")
diagnostic("cache", "phase", "compile", "BEGIN")
local function runCache(worker)
    return cacheWorker(worker)
end
diagnostic("cache", "phase", "compile", "END")
diagnostic("cache", "phase", "execute", "BEGIN")
local p, f, n = runCache("cache")
diagnostic("cache", "phase", "execute", "END")
diagnostic("actual-producers", "phase", "sources", "BEGIN")
local function actualWorker(worker)
    diagnostic(worker, "phase", "helpers", "BEGIN")
    local Collection = assert(loadfile("tests/fixtures/collection_continuity.lua"))()
    local Widgets = assert(loadfile("tests/fixtures/viewport_widgets.lua"))()
    local collectorBindings = Collection.New({
        installWidgets = function(e, eq)
            Widgets.Native(e, function(env)
                Widgets.Legacy(env, eq)
            end, eq)
        end,
    })
    local S, V = collectorBindings.S, collectorBindings.V
    local check, eq = collectorBindings.check, collectorBindings.eq
    diagnostic(worker, "phase", "helpers", "END")
    local case = wrapCase(collectorBindings.case, diagnostic, worker)
    local setup, renew, indicators, noReset, unchanged =
        collectorBindings.setup,
        collectorBindings.renew,
        collectorBindings.indicators,
        collectorBindings.noReset,
        collectorBindings.unchanged
    local function same(a, b)
        eq(type(a), type(b))
        if type(a) ~= "table" then
            eq(a, b)
            return
        end
        for k, v in pairs(a) do
            same(v, b[k])
        end
        for k in pairs(b) do
            check(a[k] ~= nil)
        end
    end
    local function built(r, cache, now)
        local j = V.NewBuildJob(r.db, r.fresh, {}, now, cache, "enUS")
        local steps = 0
        while j.status == "running" do
            steps = steps + 1
            check(steps < 10000)
            j:Step()
        end
        eq(j.status, "complete")
        return j
    end
    case("U17b actual Commands handoff both frame and Scan orders retain frozen then coherent renewed cells", function()
        for _, first in ipairs({ "frame", "scan", "build" }) do
            local ui, r, st, _, root, cmd, scan, frame, finish, w, step = setup()
            indicators(w, true, true)
            noReset(w, function()
                ui:Refresh()
            end, true)
            cmd:Event("CURRENCY_DISPLAY_UPDATE", 777)
            if first == "frame" then
                noReset(w, frame, true)
            elseif first == "build" then
                noReset(w, step, true)
            end
            st.at = 210
            scan()
            indicators(w, true, false, "100/1000")
            frame()
            indicators(w, true, false, "100/1000")
            local verify = unchanged({ root, r.fresh })
            finish()
            verify()
            local cache = V.NewDisplayCache()
            built(r, cache, 210)
            same(built(r, cache, 210).rows, built(r, nil, 210).rows)
        end
    end)
    for _, mode in ipairs({ "observed", "error", "unknown", "closed" }) do
        case("U17b actual collector commits and nonobservations keep cache provenance honest " .. mode, function()
            local _, r, st, _, root, _, _, frame, finish, w = setup()
            local cache = V.NewDisplayCache()
            built(r, cache, 200)
            if mode == "closed" then
                st.ready = false
            else
                st.currencyError = mode == "error"
                st.currencyUnknown = mode == "unknown"
                st.quantity = 150
            end
            renew(r, st, 210, 220)
            if mode == "observed" then
                indicators(w, true, true, "~160/1000")
            elseif mode == "closed" then
                indicators(w, true, true)
            else
                indicators(w, true, false, "100/1000")
            end
            local changed = built(r, cache, 220)
            same(changed.rows, built(r, nil, 220).rows)
            check(changed.work.expansions <= 1)
            local verify = unchanged({ root, r.fresh })
            frame()
            finish()
            verify()
        end)
    end
    for _, mode in ipairs({ "success", "failure", "timeout" }) do
        case("U17b actual item retry or timeout invalidates affected expansion only " .. mode, function()
            local _, r, st, _, root, _, _, frame, finish, w, _, queue = setup()
            st.loading = true
            renew(r, st, 210, 220)
            indicators(w, true, true, "~110/1000")
            local cache = V.NewDisplayCache()
            built(r, cache, 220)
            local before = S.Active(r.db, "PRIVATE-GUID", 2913).fields.concentration.last.observedAt
            if mode == "timeout" then
                local q = table.remove(queue, 1)
                eq(q.delay, 5)
                q.fn()
            else
                st.loading = false
                r:ItemResult(st.itemID, mode == "success")
            end
            local job = built(r, cache, 220)
            check(job.work.expansions <= 1)
            same(job.rows, built(r, nil, 220).rows)
            eq(S.Active(r.db, "PRIVATE-GUID", 2913).fields.concentration.last.observedAt, before)
            indicators(w, true, true, "~110/1000")
            local verify = unchanged({ root, r.fresh })
            frame()
            finish()
            verify()
        end)
    end
    case("U17b actual collector unknown has no invented zero cyan sort attention or saved prediction", function()
        local ui, r, st, _, root, _, _, _, _, w = setup("unknown")
        local cache = V.NewDisplayCache()
        local j = built(r, cache, 200)
        local row
        for _, v in ipairs(j.rows) do
            if v.id == 2913 and v.guid == "PRIVATE-GUID" then
                row = v
            end
        end
        check(row and row.concentrationValue == nil and row.concentration == nil)
        indicators(w, true, false, "?")
        local verify = unchanged({ root, r.fresh, ui.rows, j.rows })
        st.at = 400
        ui.frame.scripts.OnUpdate(ui.frame, 30)
        verify()
        for _, currentWidget in ipairs(ui.widgets) do
            if currentWidget.row == row then
                check(not currentWidget.cells[V.index.Concentration].estimate.shown)
            end
        end
    end)
    return collectorBindings.counts()
end
diagnostic("actual-producers", "phase", "sources", "END")
diagnostic("actual-producers", "phase", "compile", "BEGIN")
local function runActual(worker)
    return actualWorker(worker)
end
diagnostic("actual-producers", "phase", "compile", "END")
diagnostic("actual-producers", "phase", "execute", "BEGIN")
local cp, cf, cn = runActual("actual-producers")
diagnostic("actual-producers", "phase", "execute", "END")
p, f, n = p + cp, f + cf, n + cn
print(string.format("U17b total: %d groups passed; %d failed; %d assertions (synthetic only)", p, f, n))
if f > 0 then
    os.exit(1)
end
