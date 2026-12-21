local lu = ...
local Factory = assert(loadfile("tests/fixtures/legacy_scroll.lua"))()
local Observer = assert(loadfile("tests/fixtures/legacy_scroll_observer.lua"))()
local eq = lu.assertIs
local function check(value, message)
    lu.assertTrue(not not value, message)
end
local F = Factory.Bind({ eq = eq, check = check })
local T = {}

local function intendedFailure(body, marker)
    local ok, why = pcall(body)
    eq(ok, false, "ordinary ownership oracle rejects fault: " .. marker)
    check(tostring(why):find(marker, 1, true), tostring(why))
end

-- Check exact absent/inherited method slots as well as the complete hook tuple.
-- Factory.Restoring owns cleanup before any public callback is installed.
local function restored(f, body)
    local slots = {
        { f.collector, "Now" },
        { f.collector, "db" },
        { f.ui, "Layout" },
        { f.ui, "Lifecycle" },
        { f.ui, "StopBuild" },
        { f.ui.rowRange, "SetText" },
        { f.ui.rowRange, "hook" },
        { f.ui.frame.scripts, "OnUpdate" },
        { f.ns.Storage, "Check" },
        { f.ns.Storage, "Delete" },
        { f.env.UIParent, "GetWidth" },
        { f.env.C_ClassColor, "GetClassColor" },
        { f.ui.options, "character" },
    }
    for _, slot in ipairs(slots) do
        slot.value = rawget(slot[1], slot[2])
    end
    local hook, mask, count = debug.gethook()
    local ok, why = xpcall(body, debug.traceback)
    for _, slot in ipairs(slots) do
        eq(rawget(slot[1], slot[2]), slot.value, "exact raw ownership slot restored: " .. slot[2])
    end
    local actual, actualMask, actualCount = debug.gethook()
    eq(actual, hook, "ownership hook restored")
    eq(actualMask, mask, "ownership hook mask restored")
    eq(actualCount, count, "ownership hook count restored")
    if not ok then
        error(why, 0)
    end
end

local function recover(f)
    if not f.ui.frame.shown then
        f.ui.frame:Show()
    end
    f.ui:Refresh()
    f.settle()
    check(f.ui.completed and not f.ui.retained, "same-instance public recovery")
    f.ui:ScrollTo(0)
end

local function strictParity(ui)
    local fast = F.Surface(ui)
    check(ui:Render(), "strict recovery Render succeeds")
    F.Equivalent(F.Surface(ui), fast, "complete strict surface parity")
end

-- Original 989: 2 paths x 3 boundaries x 5 successors x return/throw.
-- Capture successor refs before returning to the old continuation; assertions
-- and reached/return/throw evidence are all outside production protected calls.
local function successor(f, boundary, mode, throws, fault)
    local ui, c, ns = f.ui, f.collector, f.ns
    local observer = Observer.Capture(f)
    local fired, painted, returned, thrown = false, false, false, false
    local rows, completed, job, status, ledger
    local faultKey = ({ rows = "rows", completed = "completed", job = "buildJob", status = "presentation" })[fault]
    local faultBefore
    restored(f, function()
        local ok, why = pcall(function()
            Factory.Restoring(function(replace)
                local owner, key = c, "Now"
                if boundary == "setter" then
                    owner, key = ui.rowRange, "SetText"
                elseif boundary == "final" then
                    owner, key = ns.Storage, "Check"
                end
                local old = owner[key]
                replace(ui.rowRange, "hook", function(_, method)
                    painted = painted or method == "SetText"
                end)
                replace(owner, key, function(...)
                    if not fired and (boundary ~= "final" or painted) then
                        fired = true
                        if mode == "paint" then
                            ui:ScrollTo(9)
                        elseif mode == "queue" then
                            ui:QueueScroll(17)
                        elseif mode == "build" then
                            replace(ui.options, "character", "u19-3")
                            ui:Refresh()
                        elseif mode == "hide" then
                            ui.frame:Hide()
                            ui.frame.scripts.OnHide(ui.frame)
                        else
                            replace(c, "db", ns.Storage.New())
                            ui:Refresh()
                        end
                        rows, completed, job, status = ui.rows, ui.completed, ui.buildJob, ui.presentation
                        ledger = observer.LedgerIdentity()
                        if throws then
                            thrown = true
                            error("L04 old continuation")
                        end
                        returned = true
                    end
                    return old(...)
                end)
                if fault then
                    -- Faulty public frame facade resumes genuine work, then overwrites
                    -- the newer public state. No private binding or ledger changes.
                    local update = ui.frame.scripts.OnUpdate
                    replace(ui.frame.scripts, "OnUpdate", function(...)
                        update(...)
                        faultBefore = rawget(ui, faultKey)
                        if fault == "rows" then
                            replace(ui, "rows", {})
                        elseif fault == "completed" then
                            replace(ui, "completed", {})
                        elseif fault == "job" then
                            replace(ui, "buildJob", nil)
                        else
                            replace(ui, "presentation", "L04 stale presentation")
                        end
                    end)
                end
                F.Wheel(ui)
                F.Frame(ui)
                check(fired, "successor boundary reached: " .. boundary)
                eq(thrown, throws, "actual old continuation throw")
                eq(returned, not throws, "actual old continuation return")
                eq(ui.rows, rows, "newer rows reference survives")
                eq(ui.completed, completed, "newer completed reference survives")
                eq(ui.buildJob, job, "newer job reference survives")
                if mode ~= "queue" then
                    eq(ui.presentation, status, "newer presentation survives")
                end
                if mode == "paint" then
                    eq(ui.offset, 9, "successor paint destination")
                    eq(observer.LedgerIdentity(), ledger, "actual successor ledger survives")
                    check(not ui.retained, "successor paint not retained")
                    -- Reads the captured ledger NOW, not its epoch at callback time.
                    observer.AssertDirtyLedger(ledger)
                    ui:ScrollTo(12)
                    eq(ui.offset, 12, "dirty successor recovers at twelve")
                    check(not ui.retained, "dirty successor recovery not retained")
                    strictParity(ui)
                elseif mode == "queue" then
                    F.Frame(ui)
                    if throws and boundary ~= "clock" then
                        check(ui.retained, "throwing setter/final queue stays retained")
                        eq(ui.offset, 3, "throwing setter/final queue cannot paint seventeen")
                    else
                        eq(ui.offset, 17, "successor queue destination")
                        check(not ui.retained, "successor queue not retained")
                    end
                elseif mode == "build" or mode == "source" then
                    check(job, "successor started genuine build")
                    f.settle()
                    eq(ui.buildJob, nil, "successor build settles")
                    check(ui.completed and not ui.retained, "successor publication completes")
                else
                    check(not ui.frame.shown, "successor hide remains hidden")
                end
            end)
        end)
        if fault then
            eq(rawget(ui, faultKey), faultBefore, "faulty frame facade restores exact successor field")
        end
        if not ok then
            error(why, 0)
        end
    end)
end

-- Original 1082: each cancellation must discard the pending wheel, not just
-- hide its immediate effect. The retained five-wheel burst is deliberately strict.
local function cancellation(f, mode, revive)
    local ui = f.ui
    restored(f, function()
        Factory.Restoring(function(replace)
            if revive then
                local stop = ui.StopBuild
                replace(ui, "StopBuild", function(self, ...)
                    local result = stop(self, ...)
                    self:QueueScroll(3)
                    return result
                end)
            end
            F.Wheel(ui)
            if mode == "hide" then
                ui.frame:Hide()
                ui.frame.scripts.OnHide(ui.frame)
            elseif mode == "retain" then
                ui:Retain("L04 lifecycle")
            elseif mode == "stop" then
                ui:StopBuild()
            elseif mode == "drop" then
                ui:DropCompleted()
            elseif mode == "source" then
                replace(f.collector, "db", f.ns.Storage.New())
            else
                ui:Refresh()
                f.settle()
            end
            F.Frame(ui)
            eq(ui.offset, 0, "stale wheel cannot revive: " .. mode)
        end)
    end)
end

local function retainedBurst(f)
    f.ui:Retain("L04 strict retained burst")
    local stats = Observer.Capture(f).Work(function()
        for _ = 1, 5 do
            F.Wheel(f.ui)
        end
        eq(f.ui.offset, 0, "retained burst waits for frame")
        F.Frame(f.ui)
    end)
    eq(stats.Render, 1, "retained burst coalesces one Render")
    eq(f.ui.offset, 15, "retained burst destination")
    check(stats.Check > 64, "retained remains strict")
end

-- Original 1117. Reentry is the real stimulus: never reset rows/job to make
-- an oracle pass. Even action-only in-place option drift schedules a genuine job.
local function guarded(f, boundary, fault)
    local ui, e, ns = f.ui, f.env, f.ns
    local fired, deletes, confirmation = false, 0, nil
    local rows, job
    restored(f, function()
        Factory.Restoring(function(replace)
            local owner, key = e.UIParent, "GetWidth"
            if boundary == "class" then
                owner, key = e.C_ClassColor, "GetClassColor"
            elseif boundary == "action" then
                owner, key = ui.rowRange, "SetText"
            end
            local deleting, old = ns.Storage.Delete, owner[key]
            replace(ns.Storage, "Delete", function(...)
                deletes = deletes + 1
                return deleting(...)
            end)
            if fault then
                local lifecycle = ui.Lifecycle
                replace(ui, "Lifecycle", function(self, ...)
                    local result = lifecycle(self, ...)
                    if fault == "delete" then
                        -- A faulty public action facade bypasses certification.
                        ns.Storage.Delete()
                    else
                        replace(self, "confirmation", {})
                    end
                    return result
                end)
            end
            replace(owner, key, function(...)
                if not fired then
                    fired = true
                    if boundary == "action" then
                        replace(ui.options, "character", "no-match")
                        ui.selected = ui.rows[1]
                        ui:Lifecycle("delete", false)
                        confirmation = ui.confirmation
                    else
                        replace(ui.options, "character", "u19-3")
                        ui:Refresh()
                    end
                    rows, job = ui.rows, ui.buildJob
                end
                return old(...)
            end)
            ui:ScrollTo(3)
        end)
        check(fired, "guard callback reached: " .. boundary)
        eq(deletes, 0, "stale action never calls Delete")
        eq(confirmation, nil, "stale action never requests confirmation")
        eq(ui.confirmation, nil, "no delayed unsafe confirmation")
        eq(ui.rows, rows, "guard preserves newer rows")
        eq(ui.buildJob, job, "guard preserves newer job")
        check(job, "guard starts genuine successor job")
    end)
end

-- Original 1165-1232. Public Layout draw effects exercise actual tuple caching;
-- no private setter calls, injected ledger entries, or serialized graph oracle.
local function mileage(f, fault)
    local ui, e, ns = f.ui, f.env, f.ns
    local verify = F.Unchanged(f.root, f.collector.fresh, ui.rows)
    local observer = Observer.Capture(f)
    local base = observer.Work(function()
        ui:ScrollTo(3)
    end)
    local probe = e.CreateFrame("Frame")
    local writes, args, method = 0, { n = 1, "same" }, "SetTexture"
    local slots = {}
    for _, key in ipairs({ "SetTexture", "SetAtlas", "Show", "SetShown" }) do
        slots[key] = rawget(probe, key)
    end
    restored(f, function()
        local ok, why = pcall(function()
            Factory.Restoring(function(replace)
                local function setter()
                    writes = writes + 1
                    return true
                end
                for _, key in ipairs({ "SetTexture", "SetAtlas", "Show", "SetShown" }) do
                    replace(probe, key, setter)
                end
                local layout = ui.Layout
                replace(ui, "Layout", function(self, draw, guard)
                    layout(self, draw, guard)
                    for _ = 1, 100 do
                        draw(probe, "SetSize", 10, 14)
                        if fault == "rootScans" then
                            ns.Storage.Check(f.collector.db)
                        end
                    end
                    local n = args.n
                    if fault == "arity" then
                        n = 1 -- Faulty public draw adapter drops explicit trailing nil.
                    end
                    if fault == "alias" and method == "SetAtlas" then
                        -- Faulty public draw adapter records the old texture tuple,
                        -- then changes its physical alias outside the draw ledger.
                        draw(probe, "SetTexture", unpack(args, 1, n))
                        probe:SetAtlas(unpack(args, 1, n))
                    else
                        draw(probe, method, unpack(args, 1, n))
                    end
                end)
                local stats = observer.Work(function()
                    ui:ScrollTo(6)
                end)
                eq(stats.Check, base.Check, "100 extra effects no extra root scans")
                check(stats.widget > base.widget + 90, "100 additional widget effects observed")
                local before = writes
                if fault == "reuse" then
                    args = { n = 1, "changed by faulty public adapter" }
                end
                ui:ScrollTo(9)
                eq(writes, before, "successful tuple reuse")
                args = { n = 2, "same", nil }
                ui:ScrollTo(12)
                eq(writes, before + 1, "arity exact including trailing nil")
                method = "SetAtlas"
                ui:ScrollTo(15)
                eq(writes, before + 2, "texture alias exact")
                method = "SetTexture"
                ui:ScrollTo(18)
                eq(writes, before + 3, "alias invalidates prior texture")
                replace(probe, "SetTexture", function()
                    writes = writes + 1
                    return fault == "falseRetry" -- Faulty success claim caches a refused write.
                end)
                ui:ScrollTo(21)
                ui:ScrollTo(24)
                eq(writes, before + 5, "false setter retries twice")
                replace(probe, "SetTexture", setter)
                for i = 1, 120 do
                    ui:ScrollTo((i * 3) % 85)
                end
                check(observer.AssertLedger(), "bounded actual flat mileage ledger")
                eq(ui.offset, 20, "all 120 mileage moves complete")
                eq(ui.widgets[1].row, ui.rows[21], "mileage final physical row binding")
            end)
        end)
        for _, key in ipairs({ "SetTexture", "SetAtlas", "Show", "SetShown" }) do
            eq(rawget(probe, key), slots[key], "all probe setter raw slots restored")
        end
        verify()
        if not ok then
            error(why, 0)
        end
        strictParity(ui)
    end)
end

for _, path in ipairs({ "legacy", "fallback" }) do
    for _, boundary in ipairs({ "clock", "setter", "final" }) do
        for _, mode in ipairs({ "paint", "queue", "build", "hide", "source" }) do
            for _, throws in ipairs({ false, true }) do
                local name = "testSuccessor_" .. path .. "_" .. boundary .. "_" .. mode
                T[name .. (throws and "_throw" or "_return")] = function()
                    successor(F.New(48, path), boundary, mode, throws)
                end
            end
        end
    end
    for _, mode in ipairs({ "hide", "retain", "stop", "drop", "source", "publication" }) do
        T["testCancellation_" .. path .. "_" .. mode] = function()
            cancellation(F.New(48, path), mode)
        end
    end
    T["testRetainedStrictBurst_" .. path] = function()
        retainedBurst(F.New(48, path))
    end
    for _, boundary in ipairs({ "layout", "class", "action" }) do
        T["testGuard_" .. path .. "_" .. boundary] = function()
            guarded(F.New(48, path), boundary)
        end
    end
    T["testFlatLedgerMileage_" .. path] = function()
        mileage(F.New(96, path))
    end
    T["testSuccessorFaultSensitivity_" .. path] = function()
        local f = F.New(48, path)
        local markers = {
            rows = "newer rows reference survives",
            completed = "newer completed reference survives",
            job = "newer job reference survives",
            status = "newer presentation survives",
        }
        for _, fault in ipairs({ "rows", "completed", "job", "status" }) do
            intendedFailure(function()
                successor(f, "clock", "build", false, fault)
            end, markers[fault])
            recover(f)
            successor(f, "clock", "build", false)
            recover(f)
        end
    end
    T["testCancellationFaultSensitivity_" .. path] = function()
        local f = F.New(48, path)
        intendedFailure(function()
            cancellation(f, "stop", true)
        end, "stale wheel cannot revive: stop")
        recover(f)
        cancellation(f, "stop")
    end
    T["testActionFaultSensitivity_" .. path] = function()
        local f = F.New(48, path)
        for _, fault in ipairs({ "delete", "confirmation" }) do
            intendedFailure(function()
                guarded(f, "action", fault)
            end, fault == "delete" and "stale action never calls Delete" or "stale action never requests confirmation")
            eq(f.ui.confirmation, nil, "action fault restores exact public confirmation")
            recover(f)
            guarded(f, "action")
            recover(f)
        end
    end
    T["testTupleAndRootWorkFaultSensitivity_" .. path] = function()
        local f = F.New(96, path)
        local markers = {
            reuse = "successful tuple reuse",
            arity = "arity exact including trailing nil",
            alias = "alias invalidates prior texture",
            falseRetry = "false setter retries twice",
            rootScans = "100 extra effects no extra root scans",
        }
        for _, fault in ipairs({ "reuse", "arity", "alias", "falseRetry", "rootScans" }) do
            intendedFailure(function()
                mileage(f, fault)
            end, markers[fault])
            recover(f)
            mileage(f)
            recover(f)
        end
    end
    T["testDirtyLedgerObserverRejectsCleanSuccessor_" .. path] = function()
        local f = F.New(48, path)
        local observer = Observer.Capture(f)
        f.ui:ScrollTo(9)
        local ledger = observer.LedgerIdentity()
        check(observer.AssertLedger(), "clean ledger positive control")
        intendedFailure(function()
            observer.AssertDirtyLedger(ledger)
        end, "old continuation dirties physical reuse")
        -- Inspector refusal only, not a production-mutation fault claim.
        recover(f)
        successor(f, "clock", "paint", false)
    end
end

return { TestLegacyScrollOwnership = T }
