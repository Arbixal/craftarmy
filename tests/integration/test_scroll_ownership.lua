-- Synthetic public-boundary ownership/continuity, not client or native evidence.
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
local function baseline(f)
    f.state.at = 200
    f.ui.options.character = nil
    f.ui.frame:Show()
    f.ui:Refresh()
    f.settle()
    f.ui:ScrollTo(0)
end
local function frame(f, elapsed)
    f.ui.frame.scripts.OnUpdate(f.ui.frame, elapsed or 0)
end
local function observe(f, body)
    return f.scroll.observe(f.ui, f.env, f.collector, body)
end
local function cleanBindings(f, object, key)
    local bindings = {}
    local function capture(t, k)
        bindings[#bindings + 1] = { t, k, rawget(t, k), t[k] }
    end
    capture(object, key)
    for _, k in ipairs({ "Render", "Refresh", "ScrollTo", "QueueScroll" }) do
        capture(f.ui, k)
    end
    for _, k in ipairs({ "Check", "Token", "Active", "Read" }) do
        capture(f.ns.Storage, k)
    end
    capture(f.collector, "Now")
    capture(table, "sort")
    local methods = getmetatable(f.env.UIParent).__index
    for k, value in pairs(methods) do
        if type(value) == "function" then
            capture(methods, k)
        end
    end
    return function()
        for _, b in ipairs(bindings) do
            eq(rawget(b[1], b[2]), b[3], "S04 raw cleanup " .. b[2])
            eq(b[1][b[2]], b[4], "S04 method cleanup " .. b[2])
        end
    end
end
local function boundaryTarget(f, boundary)
    if boundary == "Clock" then
        return f.collector, "Now"
    elseif boundary == "Widget" then
        return f.ui.widgets[1].cells[f.ns.ViewModel.index.Skill].label, "SetText"
    end
    return f.ns.Storage, boundary
end

local boundaries = { "Check", "Token", "Clock", "Widget" }
local successors = { "refresh", "paint", "queue", "hide", "source" }
local function successor(f, boundary, mode, fault, reach)
    baseline(f)
    local ui, c = f.ui, f.collector
    local object, key = boundaryTarget(f, boundary)
    local clean = cleanBindings(f, object, key)
    local nextJob, nextRows, nextCompleted, nextStatus
    scoped(function(replace)
        -- Restore only test-owned source/selection inputs, not obsolete published rows.
        replace(c, "db", c.db)
        replace(ui.options, "character", ui.options.character)
        if fault then
            local delegate, depth = ui.Render, 0
            replace(ui, "Render", function(...)
                depth = depth + 1
                local result = delegate(...)
                depth = depth - 1
                if depth == 0 and reach.action and not reach.fault then
                    reach.fault = true
                    if fault == "job" then
                        replace(ui, "buildJob", nil)
                    elseif fault == "rows" then
                        replace(ui, "rows", {})
                    elseif fault == "completed" then
                        replace(ui, "completed", nil)
                    elseif fault == "status" then
                        replace(ui, "presentation", "obsolete-owner")
                    elseif fault == "queue" then
                        ui:QueueScroll(12)
                    elseif fault == "offset" then
                        ui:ScrollTo(8)
                    else
                        ui.frame:Show()
                    end
                end
                return result
            end)
        end
        reach.paint = F.AtPaint(f, object, key, function()
            reach.action = true
            if mode == "refresh" then
                ui.options.character = "alt3"
                ui:Refresh()
            elseif mode == "paint" then
                ui:ScrollTo(9)
            elseif mode == "queue" then
                ui:QueueScroll(17)
            elseif mode == "hide" then
                ui.frame:Hide()
                ui.frame.scripts.OnHide(ui.frame)
            else
                c.db = f.ns.Storage.New()
                ui:Refresh()
            end
            nextJob, nextRows, nextCompleted, nextStatus = ui.buildJob, ui.rows, ui.completed, ui.presentation
        end, function()
            ui:ScrollTo(1)
        end)
        check(reach.paint, "S04 successor boundary reached " .. boundary .. "/" .. mode)
        eq(ui.buildJob, nextJob, "S04 successor job")
        eq(ui.rows, nextRows, "S04 successor rows")
        eq(ui.completed, nextCompleted, "S04 successor completed")
        eq(ui.presentation, nextStatus, "S04 successor presentation")
        if mode == "queue" then
            check(not ui.retained, "S04 queue not retained")
            frame(f)
            eq(ui.offset, 17, "S04 successor queue17")
        elseif mode == "paint" then
            eq(ui.offset, 9, "S04 successor direct9")
            check(not ui.retained, "S04 direct not retained")
        elseif mode == "hide" then
            f.refresh.fallen(ui)
            check(not ui.frame.shown, "S04 successor stays hidden")
        else
            check(nextJob, "S04 replacement pending")
            f.settle()
            eq(ui.buildJob, nil, "S04 replacement settles")
        end
    end)
    clean()
end
function T.testFourBoundariesByFiveSuccessors()
    for _, boundary in ipairs(boundaries) do
        for _, mode in ipairs(successors) do
            successor(F.NewPlain(), boundary, mode, nil, {})
        end
    end
end
for name, spec in pairs({
    Job = { "refresh", "job", "S04 successor job" },
    Rows = { "refresh", "rows", "S04 successor rows" },
    Completed = { "paint", "completed", "S04 successor completed" },
    Presentation = { "refresh", "status", "S04 successor presentation" },
    Queue = { "queue", "queue", "S04 successor queue17" },
    Offset = { "paint", "offset", "S04 successor direct9" },
    Hidden = { "hide", "hidden", "S04 successor stays hidden" },
}) do
    T["testSuccessorREDRestoredGREEN_" .. name] = function()
        local f, reach = F.NewPlain(), {}
        local clean = cleanBindings(f, f.ns.Storage, "Check")
        successor(f, "Check", spec[1], nil, {})
        red(spec[3], function()
            successor(f, "Check", spec[1], spec[2], reach)
        end)
        check(reach.paint and reach.action and reach.fault, "S04 successor fault reached")
        clean()
        successor(f, "Check", spec[1], nil, {})
        clean()
    end
end

local function wrapper(f, reenter, fault, reach)
    baseline(f)
    local ui = f.ui
    local clean = cleanBindings(f, ui, "Render")
    local newJob, newRows, newCompleted, newStatus
    scoped(function(replace)
        local delegate = ui.Render
        replace(ui, "Render", function(self)
            reach.wrapper = true
            if reenter then
                self.options.character = "alt3"
                self.Render = delegate
                self:Refresh()
                newJob, newRows, newCompleted, newStatus = self.buildJob, self.rows, self.completed, self.presentation
            end
            error("S04 intentional pre-entry wrapper throw")
        end)
        local ok, why = pcall(ui.ScrollTo, ui, 1)
        eq(ok, false, "S04 wrapper throw visible")
        check(tostring(why):find("S04 intentional pre-entry wrapper throw", 1, true), tostring(why))
    end)
    clean()
    if reenter then
        eq(ui.buildJob, newJob, "S04 wrapper newer job")
        eq(ui.rows, newRows, "S04 wrapper newer rows")
        eq(ui.completed, newCompleted, "S04 wrapper newer completed")
        eq(ui.presentation, newStatus, "S04 wrapper newer presentation")
        check(newJob, "S04 wrapper newer pending")
        f.settle()
    else
        f.refresh.fallen(ui)
        check(ui.retained, "S04 wrapper old retained")
        ui:Refresh()
        f.settle()
    end
    scoped(function(replace)
        if fault then
            local scroll, render = ui.ScrollTo, ui.Render
            replace(ui, "Render", function(self)
                reach.fault = true
                -- Route an unowned request through a genuine permitted scroll.
                self.Render = render
                return scroll(self, 3)
            end)
        end
        local stats = observe(f, function()
            reach.unowned = true
            ui:Render()
        end)
        check(stats.Active > 0, "S04 unowned Render Active")
    end)
    clean()
end
function T.testBothPreEntryWrapperThrowModes()
    for _, reenter in ipairs({ false, true }) do
        wrapper(F.NewPlain(), reenter, false, {})
    end
end
for name, reenter in pairs({ WithoutRefresh = false, WithRefresh = true }) do
    T["testUnownedPermissionREDRestoredGREEN_" .. name] = function()
        local f, reach = F.NewPlain(), {}
        local clean = cleanBindings(f, f.ui, "Render")
        wrapper(f, reenter, false, {})
        red("S04 unowned Render Active", function()
            wrapper(f, reenter, true, reach)
        end)
        check(reach.wrapper and reach.unowned and reach.fault, "S04 unowned fault reached")
        clean()
        wrapper(f, reenter, false, {})
        clean()
    end
end

local refusals = { "stop", "retain", "drop", "hide", "pending", "combat", "timer", "selection" }
function T.testAllEightRefusalModesExactActiveAndDemotion()
    for _, mode in ipairs(refusals) do
        local f = F.NewPlain()
        local ui = f.ui
        local clean = cleanBindings(f, ui, "Render")
        if mode == "stop" then
            ui:StopBuild()
        elseif mode == "retain" then
            ui:Retain("S04 explicit retention")
        elseif mode == "drop" then
            ui:DropCompleted()
        elseif mode == "hide" then
            ui.frame:Hide()
            ui.frame.scripts.OnHide(ui.frame)
        elseif mode == "pending" then
            ui:Refresh()
        elseif mode == "combat" then
            f.state.combat = true
        end
        local stats = observe(f, function()
            if mode == "timer" then
                frame(f, 30)
            elseif mode == "selection" then
                local cell = ui.widgets[1].cells[f.ns.ViewModel.index.Name]
                cell.scripts.OnMouseDown(cell, "LeftButton")
            else
                ui:ScrollTo(1)
            end
        end)
        if mode == "stop" or mode == "timer" or mode == "selection" then
            eq(stats.Active, 12, "S04 ordinary twelve Active " .. mode)
        else
            eq(stats.Active, 0, "S04 refused zero Active " .. mode)
            if mode == "combat" then
                ui:Refresh()
            end
            f.refresh.fallen(ui)
        end
        clean()
    end
end

local function continuity(f, fault, reach)
    baseline(f)
    local ui, c, C = f.ui, f.collector, f.ns.Core
    f.refresh.write(
        c,
        "tool",
        C.Observation("observed", {
            slot = 20,
            role = "tool",
            exists = true,
            metadataReady = true,
            itemID = 123,
            link = "item:123:0:0",
            icon = 123,
        }, 201, "S04 authored icon metadata")
    )
    ui:Refresh()
    f.settle()
    ui:ScrollTo(3)
    ui:ScrollTo(0)
    local dot, estimate, label = f.refresh.indicators(ui)
    check(dot.shown and estimate.shown, "S04 initial current dot/cyan")
    local gear = ui.widgets[1].cells[f.ns.ViewModel.index.Tool].label
    eq(gear:GetText(), nil, "S04 native icon-only nil text")
    local verify = f.refresh.unchanged({ f.root, c.fresh, ui.rows })
    local clean = cleanBindings(f, label, "SetText")
    scoped(function(replace)
        local delegate = ui.Refresh
        replace(ui, "Refresh", function(...)
            local result = delegate(...)
            reach.refresh = true
            if fault then
                reach.fault = true
                if fault == "dot" then
                    dot:ClearAllPoints()
                elseif fault == "estimate" then
                    estimate:SetSize(1, 1)
                else
                    label:SetText(label.text)
                end
            end
            return result
        end)
        f.refresh.frozenCalls(dot, estimate, label, function()
            ui:Refresh()
        end)
    end)
    clean()
    f.refresh.pending(ui)
    local text, steps, pendingSteps = label.text, 0, 0
    f.state.at = 300
    while ui.buildJob do
        steps = steps + 1
        check(steps < 10000, "S04 bounded pending driver")
        local job = ui.buildJob
        f.refresh.frozenCalls(dot, estimate, label, f.step, function()
            return ui.buildJob == job
        end)
        if ui.buildJob == job then
            pendingSteps = pendingSteps + 1
            f.refresh.pending(ui)
            eq(label.text, text, "S04 frozen label at300")
        end
    end
    check(pendingSteps > 0, "S04 still-pending steps exercised")
    f.refresh.pending(ui)
    verify()
    clean()
end
function T.testObservedIconOnlyNilAndFrozenPendingWholeCell()
    continuity(F.NewPlain(), nil, {})
end
for name, spec in pairs({
    Dot = { "dot", "no dot demotion/reset/query" },
    Estimate = { "estimate", "no estimate demotion/reset" },
    Label = { "label", "no approximate label reset" },
}) do
    T["testPendingResetREDRestoredGREEN_" .. name] = function()
        local f, reach = F.NewPlain(), {}
        local clean = cleanBindings(f, f.ui, "Refresh")
        continuity(f, nil, {})
        red(spec[2], function()
            continuity(f, spec[1], reach)
        end)
        check(reach.refresh and reach.fault, "S04 pending reset reached")
        clean()
        continuity(f, nil, {})
        clean()
    end
end

function T.testExactRawRestorationAcrossFailureModesAndSameFixtureReuse()
    local f = F.NewPlain()
    local ui, render = f.ui, f.ui.Render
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
            "S04 reused paint reached"
        )
        clean()
    end
    green()
    for _, mode in ipairs({ "setup", "partial", "body", "delegate" }) do
        scoped(function(replace)
            local entered, action = false, false
            if mode == "setup" then
                replace(label, "SetText", false)
            elseif mode == "partial" then
                local inherited = getmetatable(ui).__index
                replace(getmetatable(ui), "__index", function(_, key)
                    if key == "Render" and rawget(label, "SetText") ~= nil then
                        error("S04 intentional partial setup failure")
                    end
                    return inherited[key]
                end)
            elseif mode == "delegate" then
                local delegate = label.SetText
                replace(label, "SetText", function(...)
                    delegate(...)
                    error("S04 intentional delegated failure")
                end)
            end
            local trialClean = cleanBindings(f, label, "SetText")
            local ok, why = pcall(F.AtPaint, f, label, "SetText", function()
                action = true
            end, function()
                entered = true
                if mode == "body" then
                    error("S04 intentional body failure")
                end
                label:SetText("trial")
            end)
            eq(ok, false)
            check(tostring(why):find(mode == "setup" and "AtPaint delegate" or "S04 intentional", 1, true))
            eq(entered, mode ~= "setup" and mode ~= "partial")
            eq(action, false, "S04 failure action not reached")
            trialClean()
        end)
        clean()
        green()
    end
    scoped(function(replace)
        replace(label, "SetText", label.SetText)
        red("S04 raw cleanup SetText", clean)
    end)
    clean()
    green()
end

return T
