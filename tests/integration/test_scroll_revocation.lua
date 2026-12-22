-- Synthetic public-boundary revocation, not Retail/native latency evidence.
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
    local function replace(object, key, value)
        local own = rawget(object, key)
        restores[#restores + 1] = function()
            object[key] = own
        end
        object[key] = value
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
local function baseline(f)
    f.ui:Refresh()
    f.settle()
    f.ui:ScrollTo(0)
end
local function noCyan(f, marker)
    for _, widget in ipairs(f.ui.widgets) do
        check(not widget.cells[f.ns.ViewModel.index.Concentration].estimate.shown, marker)
    end
end
local function demoted(f, marker)
    for _, widget in ipairs(f.ui.widgets) do
        if widget.shown then
            check(not widget.cells[f.ns.ViewModel.index.Name].currentDot.shown, marker)
            check(not widget.cells[f.ns.ViewModel.index.Concentration].estimate.shown, marker)
        end
    end
end
local function cyan(f)
    f.ui.widgets[1].cells[f.ns.ViewModel.index.Concentration].estimate:Show()
end
local function cleanBindings(f, object, key)
    local bindings = {}
    local function capture(t, k)
        bindings[#bindings + 1] = { t, k, rawget(t, k), t[k] }
    end
    capture(object, key)
    capture(f.ui, "Render")
    capture(f.ui, "QueueScroll")
    capture(f.ui, "ScrollTo")
    for _, k in ipairs({ "Check", "Token", "Active", "Read" }) do
        capture(f.ns.Storage, k)
    end
    capture(f.collector, "Now")
    capture(table, "sort")
    local methods = getmetatable(f.env.UIParent).__index
    for k, v in pairs(methods) do
        if type(v) == "function" then
            capture(methods, k)
        end
    end
    return function()
        for _, binding in ipairs(bindings) do
            eq(rawget(binding[1], binding[2]), binding[3], "S03 raw cleanup " .. binding[2])
            eq(binding[1][binding[2]], binding[4], "S03 method cleanup " .. binding[2])
        end
    end
end

local function queue(f, mode, fault, reach)
    baseline(f)
    local ui = f.ui
    local verify = f.scroll.uiProof(ui, f.collector, f.root)
    local object, key = ui.rowRange, "SetText"
    if mode == "clock" then
        object, key = f.collector, "Now"
    end
    local clean = cleanBindings(f, object, key)
    scoped(function(replace)
        if fault == "lost" then
            local delegate = ui.QueueScroll
            replace(ui, "QueueScroll", function(self, target)
                delegate(self, target)
                if target == 17 then
                    reach.fault = true
                    delegate(self, 12) -- genuine wrong latest target, not a stats edit
                end
            end)
        end
        reach.paint = F.AtPaint(f, object, key, function()
            ui:QueueScroll(12)
            ui:QueueScroll(17)
            error("S03 intentional " .. mode .. " queue-then-throw")
        end, function()
            check(pcall(ui.ScrollTo, ui, 1), "S03 protected queue paint")
        end)
        check(reach.paint, "S03 queue paint reached")
        if mode == "native" then
            check(ui.retained, "S03 native retained")
            demoted(f, "S03 native demotion")
            eq(ui.offset, 1)
            if fault == "survived" then
                reach.fault = true
                ui:QueueScroll(17)
            end
            local stats = observe(f, function()
                frame(f)
            end)
            eq(stats.Render, 0, "S03 failed-paint queue cleared")
            eq(ui.offset, 1, "S03 failed-paint offset")
        else
            check(not ui.retained, "S03 protected clock not retained")
            eq(ui.widgets[1].row, ui.rows[2], "S03 observed destination row2")
            if fault == "cyan" then
                reach.fault = true
                cyan(f)
            end
            noCyan(f, "S03 failed clock no cyan")
            local stats = observe(f, function()
                frame(f)
            end)
            f.scroll.assertReadyStats(stats, 1)
            eq(ui.offset, 17, "S03 protected-clock latest queue survives")
        end
        verify()
    end)
    clean()
end
function T.testSameOwnerNativeSetTextAndProtectedClockDistinctQueues()
    for _, mode in ipairs({ "native", "clock" }) do
        queue(F.NewPlain(), mode, nil, {})
    end
end
for name, spec in pairs({
    NativeQueueSurvived = { "native", "survived", "S03 failed-paint queue cleared" },
    ClockQueueLost = { "clock", "lost", "S03 protected-clock latest queue survives" },
    UnsafeCyan = { "clock", "cyan", "S03 failed clock no cyan" },
}) do
    T["testQueueREDRestoredGREEN_" .. name] = function()
        local f, reach = F.NewPlain(), {}
        local clean = cleanBindings(f, f.ui.rowRange, "SetText")
        queue(f, spec[1], nil, {})
        red(spec[3], function()
            queue(f, spec[1], spec[2], reach)
        end)
        check(reach.paint and reach.fault, "S03 queue fault reached")
        clean()
        queue(f, spec[1], nil, {})
        clean()
    end
end

local drifts = {
    "detach",
    "replace-source",
    "root-directory",
    "options",
    "options-ref",
    "GUID",
    "fresh",
    "serial",
    "collector-revision",
    "storage-revision",
    "rows",
    "completed",
    "context",
}
local function drift(f, mode, fault, reach)
    baseline(f)
    local ui, c, S, C = f.ui, f.collector, f.ns.Storage, f.ns.Core
    local oldRows = ui.rows
    local clean = cleanBindings(f, S, "Check")
    scoped(function(replace)
        -- Restore test-owned drift inputs even when the ordinary assertion fails.
        for _, pair in ipairs({
            { c, "db" },
            { f.root, "characters" },
            { ui, "options" },
            { ui.options, "character" },
            { ui.options, "currentPlayerGUID" },
            { c, "fresh" },
            { c, "serial" },
            { c, "revision" },
            { ui, "rows" },
            { ui, "completed" },
            { ui.completed, "context" },
        }) do
            replace(pair[1], pair[2], pair[1][pair[2]])
        end
        if fault then
            local render = ui.Render
            replace(ui, "Render", function(...)
                local result = render(...)
                if fault == "obsolete" then
                    ui.rows = oldRows -- simulate erroneous old-owner rollback
                else
                    cyan(f) -- simulate accepting stale paint's physical estimate
                end
                reach.fault = true
                return result
            end)
        end
        reach.paint = F.AtPaint(f, S, "Check", function()
            if mode == "detach" then
                c.db = nil
            elseif mode == "replace-source" then
                c.db = S.New()
            elseif mode == "root-directory" then
                f.root.characters = {}
            elseif mode == "options" then
                ui.options.character = "no-match"
            elseif mode == "options-ref" then
                ui.options = assert(C.Copy(ui.options))
            elseif mode == "GUID" then
                ui.options.currentPlayerGUID = "other"
            elseif mode == "fresh" then
                c.fresh = {}
            elseif mode == "serial" then
                c.serial = c.serial + 1
            elseif mode == "collector-revision" then
                c.revision = c.revision + 1
            elseif mode == "storage-revision" then
                local token = S.Token(c.db, "own", 2906)
                f.refresh.write(c, "unspent", C.Observation("observed", 1, 201, "fixture"))
                check(S.Token(c.db, "own", 2906) ~= token, "S03 genuine Apply changed token")
            elseif mode == "rows" then
                ui.rows = {}
            elseif mode == "completed" then
                ui.completed = { rows = ui.rows, context = ui.completed.context }
            else
                ui.completed.context = { db = c.db }
            end
        end, function()
            ui:ScrollTo(1)
        end)
        check(reach.paint, "S03 drift reached " .. mode)
        demoted(f, "S03 drift demotion " .. mode)
        check(ui.retained or not ui.completed, "S03 no ready drift evidence " .. mode)
        if mode == "rows" then
            check(ui.rows ~= oldRows, "S03 obsolete rows never restored")
        end
    end)
    clean()
    baseline(f)
end
function T.testAllThirteenPaintTimeDriftsIncludingGenuineApply()
    for _, mode in ipairs(drifts) do
        drift(F.NewPlain(), mode, nil, {})
    end
end
for name, spec in pairs({
    AcceptedDrift = { "options-ref", "accepted", "S03 drift demotion options-ref" },
    ObsoleteRows = { "rows", "obsolete", "S03 obsolete rows never restored" },
}) do
    T["testDriftREDRestoredGREEN_" .. name] = function()
        local f, reach = F.NewPlain(), {}
        local clean = cleanBindings(f, f.ns.Storage, "Check")
        drift(f, spec[1], nil, {})
        red(spec[3], function()
            drift(f, spec[1], spec[2], reach)
        end)
        check(reach.paint and reach.fault, "S03 drift fault reached")
        clean()
        drift(f, spec[1], nil, {})
        clean()
    end
end

function T.testAllFourThrowBoundariesThenSafeRefresh()
    for _, boundary in ipairs({ "Check", "Token", "Clock", "Widget" }) do
        local f = F.NewPlain()
        local ui, V = f.ui, f.ns.ViewModel
        local verify = f.refresh.unchanged(f.root)
        local object, key = f.ns.Storage, boundary
        if boundary == "Clock" then
            object, key = f.collector, "Now"
        elseif boundary == "Widget" then
            object, key = ui.widgets[1].cells[V.index.Skill].label, "SetText"
        end
        local clean = cleanBindings(f, object, key)
        local reached = F.AtPaint(f, object, key, function()
            error("S03 intentional throw " .. boundary)
        end, function()
            check(pcall(ui.ScrollTo, ui, 1), "S03 ScrollTo protects delegate failure")
        end)
        check(reached, "S03 throwing boundary reached " .. boundary)
        clean()
        if boundary == "Clock" then
            check(not ui.retained, "S03 clock observed not retained")
            eq(ui.widgets[1].row, ui.rows[2], "S03 clock observed destination")
            noCyan(f, "S03 throwing clock no cyan")
        else
            check(ui.retained, "S03 throwing boundary retained")
            demoted(f, "S03 throwing boundary demotion")
        end
        ui:Refresh()
        demoted(f, "S03 failed evidence not borrowed")
        f.settle()
        verify()
        baseline(f)
        f.scroll.assertReadyStats(
            observe(f, function()
                ui:ScrollTo(3)
            end),
            1
        )
        clean()
    end
end

local function evidence(f, job, mode, fault, reach)
    baseline(f)
    local ui, S = f.ui, f.ns.Storage
    local clean = cleanBindings(f, S, "Token")
    local verify = f.scroll.uiProof(ui, f.collector, f.root)
    scoped(function(replace)
        if mode == "row-metadata" or mode == "missing-evidence" then
            -- Refresh publishes a new real job. The caller tracks it via NewBuildJob.
            local target = ui.rows[4]
            local record = job().scrollEvidence[target]
            check(record, "S03 genuine destination evidence")
            local records = job().scrollEvidence
            if mode == "row-metadata" then
                replace(record, "generation", 999)
            else
                replace(records, target, nil)
            end
            local render = ui.Render
            replace(ui, "Render", function(...)
                if fault then
                    reach.fault = true
                    -- Make the bad/missing evidence appear valid only to Render.
                    local bad, generation = records[target], record.generation
                    records[target], record.generation = record, target.generation
                    local result = render(...)
                    reach.paint = true
                    records[target], record.generation = bad, generation
                    return result
                end
                local result = render(...)
                reach.paint = true
                return result
            end)
            local stats = observe(f, function()
                ui:ScrollTo(3)
            end)
            check(reach.paint, "S03 evidence real Render reached")
            eq(stats.Render, 1, "S03 evidence one real paint")
            eq(stats.Active, 12, "S03 evidence genuine ordinary twelve Active")
        else
            local armed, reads, genuine = false, 0, nil
            local render, token = ui.Render, S.Token
            replace(ui, "Render", function(...)
                armed = true
                local result = render(...)
                armed = false
                return result
            end)
            replace(S, "Token", function(...)
                local result = token(...)
                genuine = result
                if armed then
                    reads = reads + 1
                    if reads == (mode == "before-token" and 1 or 2) then
                        reach.paint = true
                        return {}
                    end
                end
                return result
            end)
            if fault then
                local substituted = S.Token
                replace(S, "Token", function(...)
                    local result = substituted(...)
                    if result ~= genuine then
                        reach.fault = true
                        return genuine -- stale genuine token replay masks the changed token
                    end
                    return result
                end)
            end
            ui:ScrollTo(3)
            check(reach.paint, "S03 armed token read reached " .. mode)
            check(ui.retained, "S03 changed token retained")
            demoted(f, "S03 changed token demoted")
        end
        verify()
    end)
    clean()
    if mode == "before-token" or mode == "after-token" then
        ui:Refresh()
        demoted(f, "S03 substituted token cannot lend evidence")
        f.settle()
    end
    baseline(f)
end
local function richTracked()
    local current
    local f = F.NewRich(48, function(job)
        current = job
    end)
    -- Track subsequent genuine builds, while preserving exact raw ownership.
    return f, current
end
local function withTracked(body)
    local f, current = richTracked()
    scoped(function(replace)
        local delegate = f.ns.ViewModel.NewBuildJob
        replace(f.ns.ViewModel, "NewBuildJob", function(...)
            current = delegate(...)
            return current
        end)
        body(f, function()
            return current
        end)
    end)
end
function T.testAllFourTokenAndDestinationEvidenceModes()
    for _, mode in ipairs({ "before-token", "after-token", "row-metadata", "missing-evidence" }) do
        withTracked(function(f, job)
            evidence(f, job, mode, false, {})
        end)
    end
end
for _, mode in ipairs({ "before-token", "after-token", "row-metadata", "missing-evidence" }) do
    T["testEvidenceREDRestoredGREEN_" .. mode:gsub("-", "_")] = function()
        withTracked(function(f, job)
            local reach = {}
            local clean = cleanBindings(f, f.ns.Storage, "Token")
            evidence(f, job, mode, false, {})
            local marker = (mode == "before-token" or mode == "after-token") and "S03 changed token retained"
                or "S03 evidence genuine ordinary twelve Active"
            red(marker, function()
                evidence(f, job, mode, true, reach)
            end)
            check(reach.paint and reach.fault, "S03 evidence fault reached " .. mode)
            clean()
            evidence(f, job, mode, false, {})
            clean()
        end)
    end
end

function T.testAtPaintFailureCleanupAndExactInheritedReuse()
    local f = F.NewPlain()
    local ui = f.ui
    local render = ui.Render
    ui.Render = nil
    setmetatable(ui, { __index = { Render = render } })
    local label = ui.widgets[1].cells[f.ns.ViewModel.index.Skill].label
    eq(rawget(label, "SetText"), nil)
    local clean = cleanBindings(f, label, "SetText")
    local function green()
        baseline(f)
        check(
            F.AtPaint(f, label, "SetText", function() end, function()
                ui:ScrollTo(3)
            end),
            "S03 clean reused setter reached"
        )
        clean()
    end
    green()
    for _, mode in ipairs({ "setup", "partial", "body", "delegate" }) do
        scoped(function(replace)
            local reached, action = false, false
            if mode == "setup" then
                replace(label, "SetText", false)
            elseif mode == "partial" then
                local inherited = getmetatable(ui).__index
                replace(getmetatable(ui), "__index", function(_, key)
                    if key == "Render" and rawget(label, "SetText") ~= nil then
                        error("S03 intentional partial setup failure")
                    end
                    return inherited[key]
                end)
            elseif mode == "delegate" then
                local delegate = label.SetText
                replace(label, "SetText", function(...)
                    delegate(...)
                    error("S03 intentional delegated failure")
                end)
            end
            local trialClean = cleanBindings(f, label, "SetText")
            local ok, why = pcall(F.AtPaint, f, label, "SetText", function()
                action = true
            end, function()
                reached = true
                if mode == "body" then
                    error("S03 intentional body failure")
                end
                -- Direct call propagates a delegate error outside production pcall.
                label:SetText("trial")
            end)
            eq(ok, false)
            check(tostring(why):find(mode == "setup" and "AtPaint delegate" or "S03 intentional", 1, true))
            eq(reached, mode ~= "setup" and mode ~= "partial")
            eq(action, false, "S03 failure did not inject action")
            trialClean()
        end)
        clean()
        green()
    end
    scoped(function(replace)
        replace(label, "SetText", label.SetText)
        red("S03 raw cleanup SetText", clean)
    end)
    clean()
    green()
end

return T
