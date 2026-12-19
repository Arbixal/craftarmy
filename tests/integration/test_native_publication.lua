local lu = ...
local H = assert(loadfile("tests/fixtures/cooking_enchant.lua"))()
local F = assert(loadfile("tests/fixtures/core_validation.lua"))()
local Repair = assert(loadfile("tests/fixtures/viewport_repair.lua"))()
local function check(v, why)
    lu.assertTrue(not not v, why)
end
local function eq(a, b, why)
    if type(a) == "table" or type(b) == "table" then
        lu.assertIs(a, b, why)
    else
        lu.assertEquals(a, b, why)
    end
end
local B, T = Repair.Bind({ check = check, eq = eq }), {}
local function saved(f, s)
    lu.assertIs(f.ui.rows, s.rows, "successor rows")
    lu.assertIs(f.ui.completed, s.completed, "successor completed")
    lu.assertIs(f.ui.completed.context, s.context, "successor context")
    lu.assertIs(f.ui.selected, s.selected, "successor selection")
    lu.assertEquals(f.collector.reason, s.raw, "successor raw status")
    lu.assertEquals(f.ui.reason.text, s.status, "successor visible status")
    lu.assertIs(f.ui.presentation, s.presentation, "successor presentation reference")
end
local function physical(f)
    check(f.ui:ActionsReady(), "reconciled publication ready")
    lu.assertEquals(f.ui.viewport.kind, "Frame", "regular fallback ancestor")
    local visible, originals = {}, {}
    for _, w in ipairs(f.originals) do
        originals[w] = true
    end
    for i, w in ipairs(f.ui.widgets) do
        visible[w] = true
        check(originals[w], "current physical rows reuse original pool")
        check(B.Effective(w), "effectively visible current row")
        lu.assertIs(w.row, f.ui.rows[f.ui.offset + i], "physical row binding")
        check(w.nativeSlot.legacy, "legacy physical membership")
    end
    lu.assertEquals(#f.originals, 16, "all sixteen physical originals captured")
    for _, w in ipairs(f.originals) do
        if not visible[w] then
            check(not B.Effective(w), "inert original pool")
        end
    end
end
local function hover(f)
    local tool = f.ui.widgets[1].cells[f.ns.ViewModel.index.Tool]
    tool.scripts.OnEnter(tool)
    check(f.env.GameTooltip.shown and f.env.GameTooltip.link, "owned item hover functional")
    local name = f.ui.widgets[1].cells[f.ns.ViewModel.index.Name]
    name.scripts.OnMouseDown(name, "LeftButton")
    lu.assertIs(f.ui.selected, f.ui.widgets[1].row, "actual selection functional")
end
local function resume(place, throws, hooks)
    B.Scope(function(set)
        local f = B.New(48)
        f.set = set
        local s
        local reached = B.Resume(f, set, place, throws, function()
            s = B.Successor(f, 9)
        end)
        f.ui:ScrollTo(3)
        B.Frame(f, hooks)
        check(reached(), "resumed physical boundary reached")
        saved(f, s)
        local falseReady = false
        if f.ui:ActionsReady() then
            local cell = f.ui.widgets[1].cells[f.ns.ViewModel.index.Tool]
            cell.scripts.OnEnter(cell)
            falseReady = not f.env.GameTooltip.shown
        else
            check(f.ui:DisplayStatus():find("viewport unavailable", 1, true), "honest unavailable status")
        end
        local unchanged = F.Unchanged(lu, { f.root, f.collector.fresh, f.ui.rows })
        local builds, original = 0, f.ns.ViewModel.NewBuildJob
        set(f.ns.ViewModel, "NewBuildJob", function(...)
            builds = builds + 1
            return original(...)
        end)
        B.Frame(f, hooks)
        lu.assertEquals(f.ui.offset, 9, "new queued request retained")
        lu.assertEquals(builds, 0, "physical recovery has zero builds")
        saved(f, s)
        check(not falseReady, "no false ready hover")
        physical(f)
        hover(f)
        unchanged()
    end)
end
local function last(hooks)
    B.Scope(function(set)
        local f = B.New(48)
        B.AtLast(f, set, false, function()
            f.ui:QueueScroll(9)
        end, function()
            f.ui:QueueScroll(3)
            B.Frame(f, hooks)
        end)
        lu.assertEquals(f.ui.offset, 3, "one native commit this callback")
        B.Frame(f, hooks)
        lu.assertEquals(f.ui.offset, 9, "newest LAST input next callback")
    end)
end
function T.test_last_compatible()
    last()
end
for _, location in ipairs({ "canvas", "viewport", "slot", "alternative" }) do
    for _, throwing in ipairs({ false, true }) do
        local place, throws = location, throwing
        T["test_resumed_" .. place .. "_" .. tostring(throws)] = function()
            resume(place, throws)
        end
    end
end
for _, incompatible in ipairs({ "serial", "fresh", "guid", "publication" }) do
    local mode = incompatible
    T["test_last_incompatible_" .. mode] = function()
        B.Scope(function(set)
            local f, newer = B.New(48), nil
            B.AtLast(f, set, false, function()
                f.ui:QueueScroll(9)
                if mode == "serial" then
                    f.collector.serial = f.collector.serial + 1
                elseif mode == "fresh" then
                    f.collector.fresh = {}
                elseif mode == "guid" then
                    f.ui.options.currentPlayerGUID = "different"
                else
                    newer = B.Successor(f, 6)
                end
            end, function()
                f.ui:QueueScroll(3)
                B.Frame(f)
            end)
            B.Frame(f)
            check(f.ui.offset ~= 9, "incompatible request cannot inherit")
            if newer then
                saved(f, newer)
            end
        end)
    end
end
function T.test_combat_defer()
    B.Scope(function(set)
        local f = B.Deferred(set)
        f.ui.selected = f.ui.rows[2]
        local s, creates, original = B.Saved(f), 0, f.env.CreateFrame
        set(f.env, "CreateFrame", function(...)
            creates = creates + 1
            return original(...)
        end)
        f.state.combat = true
        B.Frame(f)
        B.Frame(f)
        lu.assertEquals(f.ui.offset, 0)
        check(not f.ui:ActionsReady())
        check(f.ui:DisplayStatus():find("viewport unavailable", 1, true))
        saved(f, s)
        f.state.combat = false
        B.Frame(f)
        lu.assertEquals(f.ui.offset, 9)
        saved(f, s)
        physical(f)
        lu.assertEquals(creates, 1, "one fallback ancestor")
        local viewport = f.ui.viewport
        f.ui:Render()
        lu.assertEquals(creates, 1, "reuse fallback ancestor")
        lu.assertIs(f.ui.viewport, viewport)
    end)
end
function T.test_repair_last_input()
    B.Scope(function(set)
        local f = B.Deferred(set)
        B.AtLast(f, set, true, function()
            f.ui:QueueScroll(12)
        end, function()
            B.Frame(f)
        end)
        lu.assertEquals(f.ui.offset, 9, "one repair commit")
        B.Frame(f)
        lu.assertEquals(f.ui.offset, 12, "repair LAST input next callback")
        physical(f)
    end)
end
for _, throwing in ipairs({ false, true }) do
    local throws = throwing
    T["test_current_repair_" .. tostring(throws)] = function()
        B.Scope(function(set)
            local f = B.Deferred(set)
            local victim, fired, s = f.originals[4], false, nil
            local original = victim.SetParent
            set(victim, "SetParent", function(w, ...)
                if not fired then
                    fired = true
                    s = B.Successor(f, 12, "newer repair successor status")
                end
                local result = original(w, ...)
                victim.SetParent = original
                if throws then
                    error("retired repair continuation")
                end
                return result
            end)
            B.Frame(f)
            check(fired, "current repair reentry reached")
            saved(f, s)
            check(not f.ui:ActionsReady())
            B.Frame(f)
            lu.assertEquals(f.ui.offset, 12)
            saved(f, s)
            physical(f)
        end)
    end
end
local function recovery(hooks)
    B.Scope(function(set)
        local f = B.Deferred(set)
        f.set = set
        f.ui.selected = f.ui.rows[2]
        local s = B.Saved(f)
        local victim, original = f.originals[4], f.originals[4].SetParent
        set(victim, "SetParent", function(w, ...)
            original(w, ...)
            error("current repair fault")
        end)
        B.Frame(f, hooks)
        check(not f.ui:ActionsReady(), "fault remains unavailable")
        check(f.ui:DisplayStatus():find("viewport unavailable", 1, true))
        saved(f, s)
        for _, w in ipairs(f.originals) do
            check(not B.Effective(w), "inert original pool")
        end
        victim.SetParent = original
        B.Frame(f)
        lu.assertEquals(f.ui.offset, 9)
        physical(f)
    end)
end
function T.test_recovery_fault()
    recovery()
end
local function hidden(hooks)
    B.Scope(function(set)
        local f, s = B.New(48), nil
        local reached = B.Resume(f, set, "canvas", true, function()
            B.Successor(f, 9)
            f.ui.frame:Hide()
            s = B.Saved(f)
        end)
        f.ui:ScrollTo(3)
        B.Frame(f)
        f.ui:QueueScroll(9)
        B.Frame(f, hooks)
        check(reached())
        check(not f.ui.frame.shown, "explicit Hide remains authoritative")
        saved(f, s)
        check(not f.ui:ActionsReady())
    end)
end
function T.test_explicit_hide()
    hidden()
end
function T.test_fault_sensitivity()
    local hooks = {}
    H.Kill(lu, "lost newest request", hooks, "frame", function(f, original)
        original()
        if f.ui.offset == 3 then
            f.ui:QueueScroll(3)
        end
    end, function()
        last(hooks)
    end, "newest LAST input next callback")
    H.Kill(lu, "false ready publication", hooks, "frame", function(f, original)
        original()
        if f.set then
            local delegate = f.ui.ActionsReady
            f.set(f.ui, "ActionsReady", function(self)
                delegate(self)
                return true
            end)
        end
    end, function()
        resume("canvas", false, hooks)
    end, "no false ready hover")
    H.Kill(lu, "missing containment", hooks, "frame", function(f, original)
        original()
        f.originals[1]:SetParent(f.ui.frame)
        f.originals[1]:Show()
    end, function()
        recovery(hooks)
    end, "inert original pool")
    H.Kill(lu, "successor selection overwrite", hooks, "frame", function(f, original)
        original()
        f.ui.selected = f.ui.rows[1]
    end, function()
        resume("canvas", false, hooks)
    end, "successor selection")
    H.Kill(lu, "successor status overwrite", hooks, "frame", function(f, original)
        original()
        f.ui.reason:SetText("obsolete physical failure")
    end, function()
        resume("canvas", false, hooks)
    end, "successor visible status")
    H.Kill(lu, "reopened explicit Hide", hooks, "frame", function(f, original)
        original()
        f.ui.frame:Show()
    end, function()
        hidden(hooks)
    end, "explicit Hide remains authoritative")
end
return T
