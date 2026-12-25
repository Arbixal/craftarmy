local lu = ...
local O = assert(loadfile("tests/fixtures/native_observer.lua"))().Bind(lu)
local B = assert(loadfile("tests/fixtures/viewport_repair.lua"))().Bind({ check = O.Check, eq = lu.assertEquals })
local T = {}
local function contained(f)
    lu.assertEquals(#f.originals, 16, "retain every installation-original row")
    for _, w in ipairs(f.originals) do
        lu.assertFalse(B.Effective(w), "all original physical rows effectively contained")
    end
end
local function unavailable(f)
    lu.assertFalse(f.ui:ActionsReady(), "failed migration cannot advertise readiness")
    O.Check(f.ui:DisplayStatus():find("viewport unavailable", 1, true), "explicit unavailable predicate")
end
local function hideFailure(target, timing, hook)
    local f = B.New(48)
    local attempts = {}
    local victim = target == "canvas" and f.canvas or target == "viewport" and f.nativeViewport or f.originals[4]
    O.Scope(function(set)
        local old = victim.Hide
        set(victim, "Hide", function(w)
            if timing == "after" then
                old(w)
            end
            error("intentional " .. timing .. " " .. target .. " Hide failure")
        end)
        if target == "viewport" then
            set(f.canvas, "Hide", function() end)
        end
        for i, w in ipairs(f.originals) do
            local index, prior = i, w.Hide
            set(w, "Hide", function(self)
                attempts[self] = (attempts[self] or 0) + 1
                if target == "slot" and index <= 3 then
                    return
                end
                return prior(self)
            end)
        end
        set(f.nativeViewport, "GetScrollChild", function()
            return nil
        end)
        f.ui:ScrollTo(3)
        O.Frame(f)
        unavailable(f)
        if hook then
            hook(f)
        end
        contained(f)
        for _, w in ipairs(f.originals) do
            O.Check((attempts[w] or 0) > 0, "each original row Hide attempted despite earlier failures")
        end
    end)
end
for _, place in ipairs({ "canvas", "viewport", "slot" }) do
    for _, when in ipairs({ "before", "after" }) do
        local target, timing = place, when
        T["test_hide_failure_" .. target .. "_" .. timing] = function()
            hideFailure(target, timing)
        end
    end
end
local function lastResort(hook)
    local f = B.New(48)
    local hiddenDashboard, fallbackFailures = 0, 0
    O.Scope(function(set)
        for i = 1, 3 do
            set(f.originals[i], "Hide", function() end)
        end
        set(f.originals[4], "Hide", function()
            error("partly reparented migration failure")
        end)
        local w = f.originals[1]
        local parent = w.SetParent
        set(w, "SetParent", function(row, nextParent)
            parent(row, nextParent)
            set(nextParent, "Hide", function()
                fallbackFailures = fallbackFailures + 1
                error("fallback ancestor Hide fails before side effect")
            end)
        end)
        local hide = f.ui.frame.Hide
        set(f.ui.frame, "Hide", function(frame)
            hiddenDashboard = hiddenDashboard + 1
            return hide(frame)
        end)
        set(f.nativeViewport, "GetScrollChild", function()
            return nil
        end)
        f.ui:ScrollTo(3)
        O.Frame(f)
        O.Check(fallbackFailures > 0, "real fallback ancestor Hide failure reached")
        O.Check(hiddenDashboard > 0, "actual Dashboard Hide last resort reached")
        lu.assertFalse(f.ui.frame.shown, "last resort hides dashboard")
        unavailable(f)
        if hook then
            hook(f)
        end
        contained(f)
        lu.assertEquals(#f.ui.widgets, 12, "nonempty retained physical roster")
    end)
end
function T.test_failed_alternative_ancestor_requires_real_dashboard_hide()
    lastResort()
end
local function successor(explicitHide, hook)
    local f = B.New(48)
    local fired, saved
    O.Scope(function(set)
        local function newer()
            if not fired then
                fired = true
                f.ui:Refresh()
                f.settle()
                if explicitHide then
                    f.ui.frame:Hide()
                end
                saved = { f.ui.rows, f.ui.completed, f.ui.widgets, f.ui.reason.text }
                if not explicitHide then
                    f.ui:QueueScroll(9)
                end
            end
            error("retired containment cannot resume into newer owner")
        end
        set(f.canvas, "Hide", explicitHide and function()
            error("initial and alternative canvas Hide failure")
        end or newer)
        if explicitHide then
            set(f.nativeViewport, "Hide", newer)
        end
        set(f.nativeViewport, "GetScrollChild", function()
            return nil
        end)
        f.ui:ScrollTo(3)
        O.Frame(f)
        O.Check(fired, "real containment successor reentry reached")
        lu.assertIs(f.ui.rows, saved[1], "successor rows")
        lu.assertIs(f.ui.completed, saved[2], "successor completed")
        lu.assertIs(f.ui.widgets, saved[3], "successor roster")
        lu.assertEquals(f.ui.reason.text, saved[4], "successor visible status")
        if hook then
            hook(f)
        end
        if explicitHide then
            contained(f)
        else
            O.Frame(f)
            lu.assertEquals(f.ui.offset, 9, "successor queued target survives retired containment")
        end
    end)
end
function T.test_retired_containment_preserves_successor_and_queued_nine()
    successor(false)
end
function T.test_alternative_containment_preserves_newer_explicit_hide()
    successor(true)
end
function T.test_faults_uncontained_original_and_lost_successor_queue()
    local hooks = {}
    O.Kill("N06 original escapes containment", function(set)
        set(hooks, "physical", function(f)
            local row = f.originals[16]
            row:SetParent(f.env.UIParent)
            row:Show()
        end)
    end, function()
        hideFailure("slot", "before", hooks.physical)
    end, "all original physical rows effectively contained")
    O.Kill("N06 lost successor target", function(set)
        set(hooks, "queue", function(f)
            f.ui:QueueScroll(0)
        end)
    end, function()
        successor(false, hooks.queue)
    end, "successor queued target survives retired containment")
end
return { TestNativeContainment = T }
