-- Actual Dashboard callbacks with explicit host recipes, not native/API evidence.
local lu = ...
local F = assert(loadfile("tests/fixtures/ready_scroll.lua"))()
local T = {}
local function readyStats(s, paints)
    lu.assertEquals(s.Render, paints, "real paints")
    lu.assertEquals(s.Active, 0, "ready scroll does not expand Active")
    lu.assertEquals(s.Read, 0, "ready scroll has no Read")
    lu.assertEquals(s.heavy, 0, "no record/catalogue copies")
    lu.assertEquals(s.build, 0, "no build/iterator/row/sort")
    lu.assertEquals(s.identity, 0, "no identity queries")
    lu.assertTrue(s.Copy <= 3 * paints, "small options copies only")
    lu.assertEquals(s.Clock, paints, "one clock per paint")
    lu.assertTrue(s.Estimate <= 12 * paints, "bounded estimates")
    lu.assertTrue(s.Check <= 2 * s.widget + 256 * paints, "consolidated checks bounded by widget boundaries")
end
local function noAcquisition(f, body)
    local calls = 0
    F.Restoring(function(replace)
        for _, key in ipairs({ "Scan", "Request", "Context" }) do
            local old = f.collector[key]
            replace(f.collector, key, function(...)
                calls = calls + 1
                return old(...)
            end)
        end
        body()
    end)
    lu.assertEquals(calls, 0, "no acquisition, including protected/swallowed calls")
end
local function readonly(f)
    local verify = F.Unchanged({ f.root, f.collector.fresh, f.ui.rows })
    local tokens = {}
    for _, row in ipairs(f.ui.rows) do
        tokens[row] = f.ns.Storage.Token(f.collector.db, row.guid, row.id)
    end
    return function()
        verify()
        for row, token in pairs(tokens) do
            lu.assertIs(f.ns.Storage.Token(f.collector.db, row.guid, row.id), token, "same saved row token")
        end
    end
end

-- A: original 100-event domain, both frame/timer orders and complete ready budgets.
function T.testHundredSliderEventsOneOwnedPaintIncludingCoincidentTimer()
    for _, elapsed in ipairs({ 0, 30 }) do
        local f = F.Scroll()
        local ui = f.ui
        local verify = F.Proof(f)
        noAcquisition(f, function()
            for n = 1, 100 do
                ui.scrollbar.scripts.OnValueChanged(ui.scrollbar, 13 + n % 10)
            end
            lu.assertEquals(ui.offset, 0)
            local s = F.Observe(f, function()
                F.Frame(ui, elapsed)
            end)
            readyStats(s, 1)
            lu.assertEquals(ui.offset, 13)
            local idle = F.Observe(f, function()
                F.Frame(ui, 0)
            end)
            lu.assertEquals(idle.Render, 0, "timer consumed shared paint")
        end)
        verify()
    end
end

-- B: wheel cancels queued drag; qualification reentry owns the next destination.
function T.testWheelCancelsQueuedDragAndLatestReentrantTargetWins()
    local f = F.Scroll()
    local ui = f.ui
    local verify = F.Proof(f)
    noAcquisition(f, function()
        ui:QueueScroll(20)
        local s = F.Observe(f, function()
            F.Wheel(ui)
            F.Frame(ui)
        end)
        readyStats(s, 1)
        lu.assertEquals(ui.offset, 3)
        local fired = false
        F.WithHook(ui.frame, "IsShown", function(old)
            return function(w)
                if not fired then
                    fired = true
                    ui:QueueScroll(17)
                end
                return old(w)
            end
        end, function()
            ui:ScrollTo(9)
        end)
        lu.assertTrue(fired, "visibility reentry reached")
        lu.assertEquals(ui.offset, 3, "older scroll did not win")
        s = F.Observe(f, function()
            F.Frame(ui)
        end)
        readyStats(s, 1)
        lu.assertEquals(ui.offset, 17)
    end)
    verify()
end

-- C: all four original setup failures, not merely a missing-API representative.
function T.testGenuineSetupFailuresChooseLegacyOnce()
    for _, control in ipairs({
        { createError = true },
        { missing = "GetScrollChild" },
        { offset = 0.5 },
        { range = 0 / 0 },
    }) do
        local f = F.Native(control)
        local ui, e = f.ui, f.env
        lu.assertTrue(ui.completed and not ui.retained)
        lu.assertEquals(ui.viewport.kind, "Frame")
        lu.assertEquals(#ui.widgets, 12)
        local verify, created, attempts = readonly(f), #e.nativeFrames, 0
        F.WithHook(e, "CreateFrame", function(old)
            return function(kind, ...)
                if kind == "ScrollFrame" then
                    attempts = attempts + 1
                end
                return old(kind, ...)
            end
        end, function()
            noAcquisition(f, function()
                ui:ScrollTo(3)
            end)
        end)
        lu.assertEquals(ui.offset, 3)
        lu.assertEquals(#e.nativeFrames, created, "no retry during movement")
        lu.assertEquals(attempts, 0, "not even a failed native creation retry")
        verify()
    end
end

-- D: all five runtime failures and observable physical-frame reuse.
function T.testRuntimeFailureMigratesSameTwelveExistingFrames()
    for _, mode in ipairs({ "method", "offset", "fractional", "range", "throw" }) do
        local f = F.Native()
        local ui, e = f.ui, f.env
        lu.assertEquals(ui.viewport.kind, "ScrollFrame", "runtime failure starts with genuine native publication")
        local verify = readonly(f)
        local pool = {}
        for _, w in ipairs(ui.widgets) do
            pool[w] = true
        end
        local sf = ui.viewport
        local throwReached = false
        F.Restoring(function(replace)
            if mode == "method" then
                replace(sf, "GetScrollChild", function()
                    return sf.child
                end)
            elseif mode == "offset" then
                replace(e.nativeControl, "offset", 10000)
            elseif mode == "fractional" then
                replace(e.nativeControl, "offset", 0.5)
            elseif mode == "range" then
                replace(e.nativeControl, "range", math.huge)
            else
                replace(e.nativeControl, "before", function(_, key)
                    if key == "SetVerticalScroll" then
                        throwReached = true
                        error("runtime API fault")
                    end
                end)
            end
            noAcquisition(f, function()
                ui:ScrollTo(3)
                F.Frame(ui)
                lu.assertEquals(ui.viewport.kind, "Frame", "real legacy migration " .. mode)
                lu.assertEquals(#ui.widgets, 12)
                local reused = 0
                for _, w in ipairs(ui.widgets) do
                    if pool[w] then
                        reused = reused + 1
                    end
                end
                lu.assertTrue(reused >= 8, "existing physical pool reused, not second allocation")
                local created, viewportAllocations = #e.nativeFrames, 0
                F.WithHook(e, "CreateFrame", function(old)
                    return function(kind, ...)
                        if kind == "ScrollFrame" or kind == "Frame" then
                            viewportAllocations = viewportAllocations + 1
                        end
                        return old(kind, ...)
                    end
                end, function()
                    ui:ScrollTo(6)
                end)
                lu.assertEquals(#e.nativeFrames, created)
                lu.assertEquals(viewportAllocations, 0, "later movement does not allocate a viewport")
            end)
        end)
        if mode == "throw" then
            lu.assertTrue(throwReached, "runtime SetVerticalScroll fault boundary reached")
        end
        verify()
    end
end

-- E: retain every qualification boundary on BOTH explicit legacy paths.
function T.testLegacyNumericVisibilitySourceRoundingAndCombatLatestWins()
    for _, path in ipairs({ "legacy", "fallback" }) do
        for _, boundary in ipairs({ "finite", "visibility", "source", "round", "combat" }) do
            local f = F.Legacy(path)
            local ui = f.ui
            local verify = readonly(f)
            local owner, key = f.ns.Core, "Finite"
            if boundary == "visibility" then
                owner, key = ui.frame, "IsShown"
            elseif boundary == "source" then
                owner, key = f.ns.Storage, "Check"
            elseif boundary == "round" then
                owner, key = math, "floor"
            elseif boundary == "combat" then
                owner, key = f.env, "InCombatLockdown"
            end
            local fired = false
            noAcquisition(f, function()
                if boundary == "combat" then
                    F.Wheel(ui)
                end
                F.WithHook(owner, key, function(old)
                    return function(...)
                        if not fired then
                            fired = true
                            ui:QueueScroll(17)
                        end
                        return old(...)
                    end
                end, function()
                    if boundary == "combat" then
                        F.Frame(ui, 30)
                    else
                        F.Wheel(ui)
                    end
                end)
                lu.assertTrue(fired, boundary .. " reentry reached")
                lu.assertEquals(ui.offset, 0, "older request cannot commit " .. boundary)
                F.Frame(ui)
                lu.assertEquals(ui.offset, 17, "replacement survives " .. boundary)
            end)
            verify()
        end
    end
end
function T.testLegacyThrowingVisibilityRevokesQueuedDragBeforeFailure()
    for _, path in ipairs({ "legacy", "fallback" }) do
        local f = F.Legacy(path)
        local ui, fired = f.ui, false
        local verify = readonly(f)
        noAcquisition(f, function()
            ui:QueueScroll(20)
            F.WithHook(ui.frame, "IsShown", function()
                return function()
                    fired = true
                    error("visibility unavailable")
                end
            end, function()
                F.Wheel(ui)
            end)
            lu.assertTrue(fired, "throwing visibility reached")
            F.Frame(ui)
            lu.assertEquals(ui.offset, 0, "accepted wheel revoked the older drag")
        end)
        verify()
    end
end
function T.testLegacyOldOffsetSupersedesEnteredDirectAndDequeuedMoves()
    for _, path in ipairs({ "legacy", "fallback" }) do
        for _, direct in ipairs({ false, true }) do
            local f = F.Legacy(path)
            local ui, fired = f.ui, false
            local verify = readonly(f)
            noAcquisition(f, function()
                if not direct then
                    F.Wheel(ui)
                end
                F.WithHook(ui.frame, "IsShown", function(old)
                    return function(...)
                        if not fired then
                            fired = true
                            ui:QueueScroll(0)
                        end
                        return old(...)
                    end
                end, function()
                    if direct then
                        ui:ScrollTo(3)
                    else
                        F.Frame(ui)
                    end
                end)
                lu.assertTrue(fired, "old-offset reentry reached")
                F.Frame(ui)
                lu.assertEquals(ui.offset, 0, "old-offset request preserved")
            end)
            verify()
        end
    end
end

-- F: this is also the ordinary scenario exercised unchanged by the fault probe.
local destinationMarker = "ready_scrolling:new-pretransaction-input-not-lost"
local function pretransaction(f, reached)
    local ui = f.ui
    ui:QueueScroll(3)
    F.WithHook(ui.frame, "hook", function()
        return function(_, key)
            if not reached.fired and key == "IsShown" then
                reached.fired = true
                ui:QueueScroll(9)
            end
        end
    end, function()
        F.Frame(ui)
    end)
    lu.assertTrue(reached.fired, "pretransaction IsShown reached")
    lu.assertEquals(ui.offset, 3, "one old destination this callback")
    reached.oldCommit = true
    F.Frame(ui)
    lu.assertEquals(ui.offset, 9, destinationMarker)
end
function T.testPretransactionInputSurvivesOlderSuccessfulCommit()
    local f = F.Native()
    local verify = readonly(f)
    noAcquisition(f, function()
        pretransaction(f, {})
    end)
    verify()
end

-- G: delegated production qualification, no private-state injection.
function T.testOlderQualificationCannotOverwriteReentrantNewerInput()
    local f = F.Native()
    local ui, fired = f.ui, false
    local verify = readonly(f)
    noAcquisition(f, function()
        F.WithHook(f.ns.Storage, "Check", function(old)
            return function(...)
                if not fired then
                    fired = true
                    ui:QueueScroll(9)
                end
                return old(...)
            end
        end, function()
            ui:QueueScroll(3)
        end)
        lu.assertTrue(fired, "qualification reentry reached")
        lu.assertEquals(ui.offset, 0)
        F.Frame(ui)
        lu.assertEquals(ui.offset, 9, "newer qualification input is authoritative")
    end)
    verify()
end

-- H: every incompatible source/options domain remains in normal coverage.
function T.testPretransactionAdoptionNeverCrossesChangedSourceOrGUIDOptions()
    for _, mode in ipairs({ "serial", "fresh", "guid" }) do
        local f = F.Native()
        local ui, c, fired = f.ui, f.collector, false
        local verify = F.Unchanged({ f.root, c.fresh })
        noAcquisition(f, function()
            ui:QueueScroll(3)
            F.WithHook(ui.frame, "hook", function()
                return function(_, key)
                    if fired or key ~= "IsShown" then
                        return
                    end
                    fired = true
                    ui:QueueScroll(9)
                    if mode == "serial" then
                        c.serial = c.serial + 1
                    elseif mode == "fresh" then
                        c.fresh = {}
                    else
                        ui.options.currentPlayerGUID = "different"
                    end
                end
            end, function()
                F.Frame(ui)
            end)
            lu.assertEquals(ui.offset, 0, "incompatible input cannot commit in first frame " .. mode)
            F.Frame(ui)
            lu.assertTrue(fired, mode .. " reentry reached")
            lu.assertEquals(ui.offset, 0, "incompatible input cannot be rebased " .. mode)
            lu.assertTrue(ui.retained or not ui.completed, "explicit retained/unavailable view " .. mode)
        end)
        verify()
    end
end

-- I: all entry kinds reserve input ownership before fallible numeric policy.
function T.testInputSerialPrecedesNativeNumericQualificationOnEveryEntry()
    for _, mode in ipairs({ "drag", "direct", "wheel" }) do
        local f = F.Native()
        local ui, fired = f.ui, false
        local verify = readonly(f)
        local value = mode == "wheel" and -1 or 3
        noAcquisition(f, function()
            F.WithHook(f.ns.Core, "Finite", function(old)
                return function(v, ...)
                    if not fired and v == value then
                        fired = true
                        ui:QueueScroll(9)
                    end
                    return old(v, ...)
                end
            end, function()
                if mode == "drag" then
                    ui:QueueScroll(3)
                elseif mode == "direct" then
                    ui:ScrollTo(3)
                else
                    F.Wheel(ui)
                end
            end)
            lu.assertTrue(fired, mode .. " earliest numeric qualification reached")
            F.Frame(ui)
            lu.assertEquals(ui.offset, 9, "newer input during earliest numeric qualification " .. mode)
        end)
        verify()
    end
end

function T.testQueueLossSensitivityFailsOnlyOrdinaryDestinationAssertionThenRestores()
    local f = F.Native()
    local original = f.ui.QueueScroll
    local reached, suppressed = {}, 0
    local ok, why = pcall(function()
        F.WithHook(f.ui, "QueueScroll", function(old)
            return function(self, offset, ...)
                if offset == 9 then
                    suppressed = suppressed + 1
                    return
                end
                return old(self, offset, ...)
            end
        end, function()
            pretransaction(f, reached)
        end)
    end)
    lu.assertFalse(ok, "queue-loss probe must be killed")
    lu.assertEquals(suppressed, 1, "only the newer public QueueScroll(9) request suppressed")
    lu.assertTrue(reached.fired and reached.oldCommit, "ordinary setup and old destination succeeded")
    lu.assertNotNil(tostring(why):find(destinationMarker, 1, true), "exact ordinary destination assertion failed")
    lu.assertStrContains(tostring(why), "expected: 9", "intended RED is not a setup/runtime exception")
    lu.assertStrContains(tostring(why), "actual: 3")
    lu.assertIs(f.ui.QueueScroll, original, "public request delegate restored after intended RED")
    f.ui:ScrollTo(0)
    F.Frame(f.ui)
    lu.assertEquals(f.ui.offset, 0, "reset through public movement before clean reuse")
    pretransaction(f, {})
    pretransaction(F.Native(), {})
end

function T.testRecipesKeepDistinctIdentityMetadataAndCompletedViewContracts()
    local scroll, native = F.Scroll(), F.Native()
    local legacy, fallback = F.Legacy("legacy"), F.Legacy("fallback")
    for _, f in ipairs({ scroll, native, legacy, fallback }) do
        lu.assertNil(f.ns.SelfTests)
        lu.assertNil(f.ns.Commands)
        lu.assertTrue(f.ui.completed and not f.ui.retained)
        lu.assertEquals(#f.ui.rows, 48)
        lu.assertEquals(#f.ui.widgets, 12)
        lu.assertEquals(f.state.at, 200)
        lu.assertFalse(f.state.combat)
    end
    lu.assertEquals(scroll.state.guid, "scroll-rich-1")
    lu.assertEquals(scroll.collector.reason, "private rich scroll fixture")
    lu.assertNil(scroll.env.C_ClassColor)
    lu.assertEquals(scroll.ui.viewport.kind, "Frame")
    lu.assertEquals(native.state.guid, "native-1")
    lu.assertEquals(native.collector.reason, "native fixture")
    lu.assertTrue(native.state.clocks > 0, "native clock/callback recipe retained")
    lu.assertEquals(native.ui.viewport.kind, "ScrollFrame")
    lu.assertEquals(legacy.state.guid, "u19-1")
    lu.assertEquals(legacy.collector.reason, "U19 private fixture")
    lu.assertEquals(legacy.ui.viewport.kind, "Frame")
    lu.assertEquals(fallback.ui.viewport.kind, "Frame")
    lu.assertTrue(fallback.publicationFaultReached)
    lu.assertEquals(fallback.collector.serial, 1)
    lu.assertEquals(fallback.collector.revision, 1)
    lu.assertNil(fallback.env.nativeControl.before, "publication fault delegate restored")
    local function firstFields(f)
        local row = f.ui.rows[1]
        return f.ns.Storage.Active(f.collector.db, row.guid, row.id).fields
    end
    for _, f in ipairs({ scroll, native }) do
        local fields = firstFields(f)
        lu.assertFalse(fields.tool.last.value.enchant.present, "no U19 enchant injected")
        lu.assertNil(fields.tool.last.value.toolStat, "no U19 stat injected")
        lu.assertNil(fields.tool.last.value.itemExpansion, "no U19 expansion injected")
        lu.assertNil(f.ui.rows[1].classToken, "no MAGE class injected")
    end
    local fields = firstFields(legacy)
    lu.assertTrue(fields.tool.last.value.enchant.present)
    lu.assertEquals(fields.tool.last.value.toolStat.value, "Multicraft")
    lu.assertEquals(fields.tool.last.value.itemExpansion.value, 11)
    lu.assertNotIs(scroll.ns.Core, native.ns.Core)
    lu.assertNotIs(legacy.ns.Storage, fallback.ns.Storage)
end

function T.testObserverAndGlobalDelegatesRestoreAfterAssertionAndSetupErrors()
    local f = F.Scroll()
    local sort, floor, render, active = table.sort, math.floor, f.ui.Render, f.ns.Storage.Active
    local methods = getmetatable(f.env.UIParent).__index
    local setText = methods.SetText
    local ok, why = pcall(F.Observe, f, function()
        lu.assertEquals(1, 2, "observer-body-failure")
    end)
    lu.assertFalse(ok)
    lu.assertStrContains(tostring(why), "observer-body-failure")
    lu.assertIs(table.sort, sort)
    lu.assertIs(f.ui.Render, render)
    lu.assertIs(f.ns.Storage.Active, active)
    lu.assertIs(methods.SetText, setText)
    F.Restoring(function(replace)
        replace(f.ns.Core, "Copy", false)
        local failed, err = pcall(F.Observe, f, function()
            error("body must not run")
        end)
        lu.assertFalse(failed)
        lu.assertStrContains(tostring(err), "Copy", "setup error, after earlier delegates were installed")
        lu.assertIs(f.ns.Storage.Active, active, "earlier setup delegation restored")
    end)
    ok, why = pcall(function()
        F.WithHook(math, "floor", function(old)
            return function(...)
                return old(...)
            end
        end, function()
            error("rounding-body-failure")
        end)
    end)
    lu.assertFalse(ok)
    lu.assertStrContains(tostring(why), "rounding-body-failure")
    lu.assertIs(math.floor, floor)
    local verify = F.Proof(f)
    local s = F.Observe(f, function()
        F.Wheel(f.ui)
        F.Frame(f.ui)
    end)
    readyStats(s, 1)
    lu.assertEquals(f.ui.offset, 3, "clean ordinary use after failed observer")
    verify()
end

return T
