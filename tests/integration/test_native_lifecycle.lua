local lu = ...
local O = assert(loadfile("tests/fixtures/native_observer.lua"))().Bind(lu)
local B = assert(loadfile("tests/fixtures/viewport_repair.lua"))().Bind({ check = O.Check, eq = lu.assertEquals })
local T = {}
for _, timing in ipairs({ "before", "after" }) do
    for _, name in ipairs({
        "SetScrollChild",
        "GetScrollChild",
        "SetVerticalScroll",
        "GetVerticalScroll",
        "GetVerticalScrollRange",
        "UpdateScrollChildRect",
    }) do
        local when, key = timing, name
        T["test_setup_failure_" .. when .. "_" .. key] = function()
            local reached = 0
            local control = {}
            control[when] = function(_, method)
                if method == key then
                    reached = reached + 1
                    error("intentional setup native " .. when .. " failure")
                end
            end
            local f = B.New(1, control)
            lu.assertEquals(f.ui.viewport.kind, "Frame", "setup failure chooses legacy")
            O.Check(f.ui.completed and not f.ui.retained, "legacy publication completes")
            O.Check(reached > 0, "genuine setup failure boundary reached")
        end
    end
end
local function opaque(throws, hook)
    local f = B.New(48)
    local production = f.ui.Render
    local fired, correctSelf, saved, victim
    local ok, why
    O.Scope(function(set)
        if hook then
            hook(f, set)
        end
        set(f.ui, "Render", function(self)
            correctSelf = self == f.ui
            if fired then
                return production(self)
            end
            fired = true
            self.Render = production
            self:Refresh()
            f.settle()
            saved = { self.rows, self.completed, self.widgets }
            victim = self.widgets[1]
            victim:Hide()
            self:QueueScroll(3)
            if throws then
                error("opaque old continuation")
            end
            return true
        end)
        ok, why = pcall(f.ui.Refresh, f.ui)
    end)
    lu.assertEquals(ok, not throws, "transparent public error behavior")
    if throws then
        O.Check(tostring(why):find("opaque old continuation", 1, true))
    end
    O.Check(fired and correctSelf, "self-only opaque Render boundary reached")
    lu.assertIs(f.ui.rows, saved[1])
    lu.assertIs(f.ui.completed, saved[2])
    lu.assertIs(f.ui.widgets, saved[3])
    O.Frame(f)
    lu.assertEquals(f.ui.offset, 3, "opaque successor queued destination survives")
    O.Visible(f)
end
for _, value in ipairs({ false, true }) do
    local throws = value
    T["test_opaque_render_" .. tostring(throws)] = function()
        opaque(throws)
    end
end
local function tooltip(hook)
    local f = B.New(48)
    local old = f.ui.widgets[1].cells[f.ns.ViewModel.index.Tool]
    old.scripts.OnEnter(old)
    local fired, newer, visible
    O.Scope(function(set)
        set(f.env.GameTooltip, "hook", function(_, key)
            if fired or key ~= "Hide" then
                return
            end
            fired = true
            f.ui:Render()
            newer = f.ui.widgets[1].cells[f.ns.ViewModel.index.Tool]
            newer.scripts.OnEnter(newer)
            visible = f.env.GameTooltip.shown
        end)
        O.Wheel(f)
        O.Frame(f)
    end)
    O.Check(fired and visible, "newer hover acquired inside old Hide")
    if hook then
        hook(f)
    end
    O.Check(f.env.GameTooltip.shown, "old physical Hide preserves newer hover")
    old.scripts.OnLeave(old)
    if old ~= newer then
        O.Check(f.env.GameTooltip.shown)
    end
end
function T.test_retired_tooltip_hide_preserves_newer_hover()
    tooltip()
end
local function retired(hook)
    local f = B.New(48)
    local sf = f.ui.viewport
    O.Scope(function(set)
        set(f.env.nativeControl, "delay", true)
        f.ui:ScrollTo(3)
        O.Frame(f)
        lu.assertEquals(sf.vertical, 84, "first physical geometry")
        f.ui:ScrollTo(6)
        O.Frame(f)
        lu.assertEquals(sf.vertical, 56, "second physical geometry")
    end)
    local saved = { f.ui.rows, f.ui.completed, f.ui.widgets, f.ui.reason.text }
    O.Check(#f.env.nativeControl.queue >= 2, "real delayed ACKs recorded")
    for _, event in ipairs(f.env.nativeControl.queue) do
        event[1](unpack(event, 2))
    end
    sf.scripts.OnScrollRangeChanged(sf, 0, 28)
    if hook then
        hook(f)
    end
    lu.assertIs(f.ui.viewport, sf, "retired ACK preserves healthy native viewport")
    lu.assertIs(f.ui.rows, saved[1])
    lu.assertIs(f.ui.completed, saved[2])
    lu.assertIs(f.ui.widgets, saved[3])
    lu.assertEquals(f.ui.reason.text, saved[4])
    f.ui:ScrollTo(9)
    O.Frame(f)
    lu.assertEquals(f.ui.offset, 9)
end
function T.test_retired_ack_geometries_and_old_range_payload()
    retired()
end
for _, value in ipairs({ "offset", "range", "fractional", "nan" }) do
    local mode = value
    T["test_real_readback_drift_" .. mode] = function()
        local f = B.New(48)
        local sf = f.ui.viewport
        O.Scope(function(set)
            if mode == "range" then
                set(f.env.nativeControl, "range", 140)
            elseif mode == "fractional" then
                sf.vertical = 0.5
            elseif mode == "nan" then
                set(f.env.nativeControl, "offset", 0 / 0)
            else
                sf.vertical = 28
            end
            sf.scripts.OnVerticalScroll(sf, 0)
            lu.assertEquals(f.ui.viewport.kind, "Frame", "plausible payload cannot certify real drift")
        end)
    end
end
local function intermediate(hook)
    local f = B.New(48)
    local sf, fired = f.ui.viewport, false
    O.Scope(function(set)
        set(f.env.nativeControl, "before", function(_, method)
            if not fired and method == "SetVerticalScroll" then
                fired = true
                sf.scripts.OnVerticalScroll(sf, 42)
            end
        end)
        f.ui:ScrollTo(3)
        O.Frame(f)
    end)
    O.Check(fired, "real owned intermediate ACK boundary reached")
    lu.assertIs(f.ui.viewport, sf)
    lu.assertEquals(f.ui.offset, 3)
    if hook then
        hook(f)
    end
    lu.assertEquals(sf.vertical, 84, "owned intermediate is not committed partial row")
    O.Visible(f)
end
function T.test_owned_intermediate_42_ack_then_committed_84()
    intermediate()
end
function T.test_faults_successor_queue_hover_and_partial_physical_commit()
    local hooks = {}
    O.Kill("N05 discarded opaque successor queue", function(set)
        set(hooks, "opaque", function(f, restore)
            local old = f.ui.QueueScroll
            restore(f.ui, "QueueScroll", function(self, target)
                if target ~= 3 then
                    return old(self, target)
                end
            end)
        end)
    end, function()
        opaque(false, hooks.opaque)
    end, "opaque successor queued destination survives")
    O.Kill("N05 lost newer tooltip", function(set)
        set(hooks, "tooltip", function(f)
            f.env.GameTooltip:Hide()
        end)
    end, function()
        tooltip(hooks.tooltip)
    end, "old physical Hide preserves newer hover")
    O.Kill("N05 partial intermediate committed", function(set)
        set(hooks, "intermediate", function(f)
            f.ui.viewport.vertical = 42
        end)
    end, function()
        intermediate(hooks.intermediate)
    end, "owned intermediate is not committed partial row")
end
return { TestNativeLifecycle = T }
