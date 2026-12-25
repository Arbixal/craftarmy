local lu = ...
local O = assert(loadfile("tests/fixtures/native_observer.lua"))().Bind(lu)
local B = assert(loadfile("tests/fixtures/viewport_repair.lua"))().Bind({ check = O.Check, eq = lu.assertEquals })
local F = assert(loadfile("tests/fixtures/core_validation.lua"))()
local Runtime = assert(loadfile("tests/fixtures/viewport_runtime.lua"))()
local T = {}
local function hover(hooks)
    local f = B.New(48)
    local old = f.ui.widgets[1].cells[f.ns.ViewModel.index.Tool]
    old.scripts.OnEnter(old)
    O.Check(f.env.GameTooltip.shown)
    O.Wheel(f)
    O.Frame(f)
    local current = f.ui.widgets[1].cells[f.ns.ViewModel.index.Tool]
    current.scripts.OnEnter(current)
    local text = table.concat(f.env.GameTooltip.lines)
    if hooks then
        hooks(f, old)
    end
    old.scripts.OnLeave(old)
    O.Check(f.env.GameTooltip.shown, "cached leave preserves newer hover")
    old.scripts.OnEnter(old)
    lu.assertEquals(table.concat(f.env.GameTooltip.lines), text, "cache cannot acquire hover scope")
    old.scripts.OnMouseDown(old, "LeftButton")
    lu.assertNil(f.ui.selected, "cache cannot acquire action scope")
end
function T.test_cached_hover_and_action_scope()
    hover()
end
local function requests(count, hooks)
    local f = B.New(count)
    local first = O.Measure(f, function()
        for _ = 1, 5 do
            O.Wheel(f)
        end
        lu.assertEquals(f.ui.offset, 0)
        O.Frame(f)
        lu.assertEquals(f.ui.offset, 15, "five wheels one final commit")
    end)
    O.Bounds(first, 12)
    local drag = O.Measure(f, function()
        for i = 1, 100 do
            f.ui:QueueScroll(i % 20)
        end
        lu.assertEquals(f.ui.offset, 15)
        O.Frame(f)
        lu.assertEquals(f.ui.offset, 0, "latest drag target")
    end)
    O.Bounds(drag, 8)
    f.ui:QueueScroll(24)
    O.Wheel(f)
    O.Frame(f)
    lu.assertEquals(f.ui.offset, 3, "wheel cancels pending drag")
    local fired, observed
    O.Scope(function(set)
        if hooks then
            hooks(f, set)
        end
        set(f.env.nativeControl, "before", function(_, method)
            if not fired and method == "SetVerticalScroll" then
                fired = true
                observed = f.ui.offset
                f.ui:QueueScroll(18)
            end
        end)
        O.Wheel(f)
        O.Frame(f)
        lu.assertEquals(f.ui.offset, 6, "one entered destination per callback")
    end)
    O.Check(fired, "real native reentrant boundary reached")
    lu.assertEquals(observed, 3, "reentry precedes committed offset")
    O.Frame(f)
    lu.assertEquals(f.ui.offset, 18, "reentrant target waits next callback")
    return first, drag
end
function T.test_bursts_latest_drag_cancellation_and_next_callback_account_independent()
    local a, b = requests(48)
    local c, d = requests(96)
    for _, key in ipairs({ "widget", "Check", "Token", "bindings", "Clock", "Progress", "Estimate" }) do
        lu.assertEquals(a[key], c[key], "burst cross-account " .. key)
        lu.assertEquals(b[key], d[key], "drag cross-account " .. key)
    end
end
local function timer(count, hook)
    local f = B.New(count)
    local unchanged = F.Unchanged(lu, { f.root, f.collector.fresh, f.ui.rows })
    f.state.at = 230
    local due = O.Measure(f, function()
        O.Frame(f, 30)
        if hook then
            hook(f)
        end
    end)
    lu.assertEquals(due.Clock, 1, "one due timer clock")
    for _, key in ipairs({ "Active", "Read", "Render", "Build", "Create", "Palette", "width" }) do
        lu.assertEquals(due[key], 0, "zero timer " .. key)
    end
    lu.assertEquals(due.Progress, 12, "twelve timer progress paints")
    O.Check(due.Estimate <= 12)
    O.Check(due.Token <= 48)
    O.Check(due.Check <= 2 * due.widget + 256)
    local idle = O.Measure(f, function()
        O.Frame(f)
    end)
    for _, key in ipairs({ "Clock", "Progress", "Estimate" }) do
        lu.assertEquals(idle[key], 0, "no timer catch-up " .. key)
    end
    f.state.at = 260
    local combined = O.Measure(f, function()
        O.Wheel(f)
        O.Frame(f, 30)
    end)
    lu.assertEquals(f.ui.offset, 3)
    lu.assertEquals(combined.Clock, 1)
    lu.assertEquals(combined.Active, 0)
    lu.assertEquals(combined.Render, 0)
    O.Check(combined.Estimate <= 12)
    lu.assertEquals(combined.bindings, 3, "coincident exact three new bindings")
    unchanged()
end
for _, n in ipairs({ 48, 96 }) do
    local count = n
    T["test_due_and_coincident_timer_" .. count] = function()
        timer(count)
    end
end
local function pending(hook)
    local f = B.New(48)
    local w, ns = f.ui.widgets[1], f.ns
    local dot = w.cells[ns.ViewModel.index.Name].currentDot
    local cell = w.cells[ns.ViewModel.index.Concentration]
    O.Check(dot.shown and cell.estimate.shown)
    local refresh = Runtime.BindRefresh({ ns = ns, check = O.Check, eq = lu.assertEquals })
    refresh.frozenCalls(dot, cell.estimate, cell.label, function()
        f.ui:Refresh()
    end)
    O.Check(f.ui.buildJob and f.ui.retained)
    local text = cell.label.text
    O.Frame(f)
    lu.assertEquals(cell.label.text, text)
    O.Check(cell.estimate.shown)
    f.ui:ScrollTo(3)
    O.Frame(f)
    lu.assertEquals(f.ui.offset, 3)
    if hook then
        hook(f)
    end
    for _, current in ipairs(f.ui.widgets) do
        lu.assertFalse(current.cells[ns.ViewModel.index.Name].currentDot.shown, "pending movement observed-only dot")
        lu.assertFalse(
            current.cells[ns.ViewModel.index.Concentration].estimate.shown,
            "pending movement observed-only estimate"
        )
    end
    f.settle()
    lu.assertFalse(f.ui.retained)
end
function T.test_pending_refresh_freeze_and_observed_only_movement()
    pending()
end
local function resumed(throws)
    local f = B.New(48)
    local fired, successor, victim
    O.Scope(function(set)
        set(f.env.nativeControl, "before", function(_, key)
            if fired or key ~= "SetVerticalScroll" then
                return
            end
            fired = true
            f.ui:Render()
            successor = { f.ui.rows, f.ui.completed, f.ui.widgets }
            victim = f.ui.widgets[1]
            f.ui:QueueScroll(9)
            victim:Hide()
            if throws then
                error("retired native resumes and throws")
            end
        end)
        O.Wheel(f)
        O.Frame(f)
    end)
    O.Check(fired, "resumed native callback reached")
    lu.assertIs(f.ui.rows, successor[1])
    lu.assertIs(f.ui.completed, successor[2])
    lu.assertIs(f.ui.widgets, successor[3])
    lu.assertEquals(f.ui.viewport.kind, "ScrollFrame")
    lu.assertFalse(victim.shown)
    O.Bounds(
        O.Measure(f, function()
            O.Frame(f)
        end),
        12
    )
    lu.assertEquals(f.ui.offset, 9)
    O.Check(victim.shown or victim.row ~= f.ui.rows[1])
    O.Visible(f)
end
for _, value in ipairs({ false, true }) do
    local throws = value
    T["test_resumed_native_" .. tostring(throws)] = function()
        resumed(throws)
    end
end
function T.test_old_lifecycle_preserves_successor_and_next_movement()
    local f = B.New(48)
    local fired, saved
    O.Scope(function(set)
        set(f.ui.widgets[1], "hook", function(_, key)
            if fired or key ~= "Hide" then
                return
            end
            fired = true
            f.ui:Refresh()
            f.settle()
            saved = { f.ui.rows, f.ui.completed, f.ui.widgets }
            f.ui:QueueScroll(3)
        end)
        f.ui:DropCompleted()
    end)
    O.Check(fired)
    lu.assertIs(f.ui.rows, saved[1])
    lu.assertIs(f.ui.completed, saved[2])
    lu.assertIs(f.ui.widgets, saved[3])
    O.Frame(f)
    lu.assertEquals(f.ui.offset, 3)
    O.Visible(f)
end
for name, value in pairs({ zero = 0, negative = -1, nan = 0 / 0 }) do
    local at = value
    T["test_invalid_clock_" .. name] = function()
        local f = B.New(48)
        f.state.at = at
        O.Check(f.ui:Render())
        local nameCell = f.ui.widgets[1].cells[f.ns.ViewModel.index.Name]
        O.Check(nameCell.currentDot.shown, "clock invalidity does not remove dot")
        lu.assertFalse(f.ui.widgets[1].cells[f.ns.ViewModel.index.Concentration].estimate.shown)
        f.ui:ScrollTo(3)
        O.Frame(f)
        f.ui:ScrollTo(0)
        O.Frame(f)
        lu.assertFalse(f.ui.widgets[1].cells[f.ns.ViewModel.index.Concentration].estimate.shown)
    end
end
function T.test_faults_reentrant_request_timer_work_and_pending_prediction()
    local hooks = {}
    O.Kill("N02 discarded reentrant request", function(set)
        set(hooks, "requests", function(f, restore)
            local old = f.ui.QueueScroll
            restore(f.ui, "QueueScroll", function(self, target)
                if target ~= 18 then
                    return old(self, target)
                end
            end)
        end)
    end, function()
        requests(48, hooks.requests)
    end, "reentrant target waits next callback")
    O.Kill("N02 extra due clock", function(set)
        set(hooks, "timer", function(f)
            f.collector:Now()
        end)
    end, function()
        timer(48, hooks.timer)
    end, "one due timer clock")
    O.Kill("N02 pending prediction lent", function(set)
        set(hooks, "pending", function(f)
            f.ui.widgets[1].cells[f.ns.ViewModel.index.Concentration].estimate:Show()
        end)
    end, function()
        pending(hooks.pending)
    end, "pending movement observed-only estimate")
end
return { TestNativeScheduling = T }
