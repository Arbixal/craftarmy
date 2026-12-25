local lu = ...
local O = assert(loadfile("tests/fixtures/native_observer.lua"))().Bind(lu)
local Collection = assert(loadfile("tests/fixtures/collection_continuity.lua"))()
local Widgets = assert(loadfile("tests/fixtures/viewport_widgets.lua"))()
local Repair = assert(loadfile("tests/fixtures/viewport_repair.lua"))()
local Surface = assert(loadfile("tests/fixtures/viewport_surface.lua"))()
local F = assert(loadfile("tests/fixtures/core_validation.lua"))()
local T = {}
local function session(mode)
    local b = Collection.New({
        installWidgets = function(e, eq)
            Widgets.Native(e, function(env)
                Widgets.Legacy(env, eq)
            end, eq)
        end,
    })
    local ui, r, st, env, root, cmd, scan, frame, finish, w, step, queue = b.setup(mode)
    lu.assertEquals(ui.viewport.kind, "ScrollFrame", "actual collector native publication")
    return {
        ui = ui,
        collector = r,
        state = st,
        env = env,
        root = root,
        cmd = cmd,
        scan = scan,
        frame = frame,
        finish = finish,
        w = w,
        step = step,
        queue = queue,
        ns = b.NS,
        nativeViewport = env.nativeFrames[1],
        canvas = env.nativeFrames[1].child,
    }
end
local function indicators(f, dot, estimate, label)
    lu.assertEquals(f.w.cells[f.ns.ViewModel.index.Name].currentDot.shown, dot, "actual current dot")
    local cell = f.w.cells[f.ns.ViewModel.index.Concentration]
    lu.assertEquals(cell.estimate.shown, estimate, "actual prediction visibility")
    if label then
        lu.assertEquals(cell.label.text, label, "actual coherent whole-cell label")
    end
end
local function noReset(f, body, estimate)
    local dot = f.w.cells[f.ns.ViewModel.index.Name].currentDot
    local cell = f.w.cells[f.ns.ViewModel.index.Concentration]
    local dn, en, ln = #dot.calls, #cell.estimate.calls, #cell.label.calls
    body()
    for i = dn + 1, #dot.calls do
        local call = dot.calls[i]
        O.Check(
            call[1] ~= "Hide"
                and call[1] ~= "IsShown"
                and call[1] ~= "ClearAllPoints"
                and call[1] ~= "SetText"
                and not (call[1] == "SetShown" and call[2] == false),
            "actual dot has no reset call"
        )
    end
    if estimate then
        for i = en + 1, #cell.estimate.calls do
            local call = cell.estimate.calls[i]
            O.Check(
                call[1] ~= "Hide"
                    and call[1] ~= "ClearAllPoints"
                    and call[1] ~= "SetSize"
                    and not (call[1] == "SetShown" and call[2] == false),
                "actual estimate geometry remains frozen"
            )
        end
        for i = ln + 1, #cell.label.calls do
            lu.assertNotEquals(cell.label.calls[i][1], "SetText", "actual approximate label remains frozen")
        end
    end
end
local function renew(f, at, now)
    O.Scope(function(set)
        local old = f.collector.StartLoads
        set(f.collector, "StartLoads", function(self, ...)
            f.state.at = now
            return old(self, ...)
        end)
        f.state.at = at
        O.Check(f.collector:Scan(), "actual successful renewal Scan")
    end)
end
local function recovered(mode)
    local f = session(mode)
    local fired = false
    O.Scope(function(set)
        local old = f.canvas.Hide
        set(f.canvas, "Hide", function(canvas)
            if not fired then
                fired = true
                f.ui:Refresh()
                f.finish()
            end
            local result = old(canvas)
            rawset(canvas, "Hide", old)
            return result
        end)
        set(f.nativeViewport, "GetScrollChild", function()
            return nil
        end)
        f.nativeViewport.scripts.OnVerticalScroll(f.nativeViewport, 0)
        f.frame()
    end)
    O.Check(fired and f.ui:ActionsReady(), "actual source-owned physical recovery")
    f.w = nil
    for _, w in ipairs(f.ui.widgets) do
        if w.row and w.row.id == 2913 and w.row.guid == "PRIVATE-GUID" then
            f.w = w
        end
    end
    O.Check(f.w, "new publication scanned PRIVATE-GUID/2913 row identified")
    return f
end
local function immediate(hook)
    local f = recovered()
    indicators(f, true, true)
    local label = f.w.cells[f.ns.ViewModel.index.Concentration].label.text
    lu.assertEquals(label:sub(1, 1), "~")
    noReset(f, function()
        f.ui:Refresh()
        if hook then
            hook(f)
        end
    end, true)
    indicators(f, true, true, label)
    O.Check(f.ui.buildJob, "immediate recovery Refresh really remains pending")
    noReset(f, f.frame, true)
    noReset(f, f.step, true)
    indicators(f, true, true, label)
end
function T.test_recovered_immediate_refresh_freezes_actual_indicators_and_histories()
    immediate()
end
for _, value in ipairs({ "frame", "scan" }) do
    local first = value
    T["test_recovered_actual_handoff_" .. first] = function()
        local f = recovered()
        noReset(f, function()
            f.ui:Refresh()
        end, true)
        f.cmd:Event("CURRENCY_DISPLAY_UPDATE", 777)
        if first == "frame" then
            noReset(f, f.frame, true)
        end
        f.state.at = 210
        f.scan()
        indicators(f, true, false, "100/1000")
        f.frame()
        indicators(f, true, false, "100/1000")
        f.finish()
    end
end
for _, value in ipairs({ "unknown", "clock" }) do
    local mode = value
    T["test_recovered_no_invented_or_revived_prediction_" .. mode] = function()
        local f = recovered(mode == "unknown" and "unknown" or nil)
        if mode == "clock" then
            f.state.at = 99
        end
        f.ui:Refresh()
        f.frame()
        lu.assertFalse(f.w.cells[f.ns.ViewModel.index.Concentration].estimate.shown)
        f.state.at = 250
        f.ui:Render()
        lu.assertFalse(
            f.w.cells[f.ns.ViewModel.index.Concentration].estimate.shown,
            "pending poisoned-clock prediction cannot revive"
        )
    end
end
function T.test_actual_renewal_backward_clock_clears_prediction_not_dot_and_no_revival()
    local f = session()
    renew(f, 210, 220)
    indicators(f, true, true, "~110/1000")
    f.state.at = 209
    f.ui:Render()
    indicators(f, true, false, "100/1000")
    f.state.at = 250
    f.ui:Render()
    indicators(f, true, false, "100/1000")
    f.cmd:Event("CURRENCY_DISPLAY_UPDATE", 777)
    f.frame()
    indicators(f, true, false, "100/1000")
    renew(f, 260, 270)
    indicators(f, true, true, "~110/1000")
end
for _, value in ipairs({ "frame", "scan", "build" }) do
    local first = value
    T["test_requested_actual_handoff_order_" .. first] = function()
        local f = session()
        indicators(f, true, true)
        noReset(f, function()
            f.ui:Refresh()
        end, true)
        f.cmd:Event("CURRENCY_DISPLAY_UPDATE", 777)
        if first == "frame" then
            noReset(f, f.frame, true)
        elseif first == "build" then
            noReset(f, f.step, true)
        end
        f.state.at = 210
        f.scan()
        indicators(f, true, false, "100/1000")
        f.frame()
        indicators(f, true, false, "100/1000")
        local unchanged = F.Unchanged(lu, { f.root, f.collector.fresh, f.ui.rows })
        local token = f.ns.Storage.Token(f.collector.db, "PRIVATE-GUID", 2913)
        f.finish()
        unchanged()
        lu.assertEquals(f.ns.Storage.Token(f.collector.db, "PRIVATE-GUID", 2913), token)
    end
end
local function success(hook)
    local f = session()
    O.Scope(function(set)
        local old = f.collector.StartLoads
        set(f.collector, "StartLoads", function(self, ...)
            f.state.at = 220
            return old(self, ...)
        end)
        f.state.at, f.state.quantity = 210, 150
        O.Check(f.collector:Scan(), "actual observed whole-cell scan")
    end)
    if hook then
        hook(f)
    end
    indicators(f, true, true, "~160/1000")
    noReset(f, f.frame, true)
    indicators(f, true, true, "~160/1000")
    local unchanged = F.Unchanged(lu, f.root)
    f.finish()
    unchanged()
end
function T.test_actual_successful_observed_handoff_replaces_whole_cell()
    success()
end
local function pendingMove(failed, hook)
    local f = session()
    f.state.at, f.state.currencyError = 210, failed
    f.collector:Scan()
    f.ui:ScrollTo(3)
    f.frame()
    lu.assertEquals(f.ui.offset, 3)
    if hook then
        hook(f)
    end
    for _, w in ipairs(f.ui.widgets) do
        if w.shown then
            lu.assertFalse(
                w.cells[f.ns.ViewModel.index.Name].currentDot.shown,
                "pending actual movement has no unsafe dot"
            )
            lu.assertFalse(
                w.cells[f.ns.ViewModel.index.Concentration].estimate.shown,
                "pending actual movement has no unsafe estimate"
            )
        end
    end
    local unchanged = F.Unchanged(lu, f.root)
    f.finish()
    unchanged()
end
for _, value in ipairs({ true, false }) do
    local failed = value
    T["test_failed_and_successful_pending_movement_" .. tostring(failed)] = function()
        pendingMove(failed)
    end
end
function T.test_actual_closed_profession_pending_and_genuine_nil_tool_label()
    local f = session()
    local gear = f.w.cells[f.ns.ViewModel.index.Tool]
    lu.assertNil(gear.label:GetText(), "actual native empty icon label is nil")
    f.state.ready = false
    f.collector:Scan()
    indicators(f, true, true)
    noReset(f, f.frame, true)
    local unchanged = F.Unchanged(lu, f.root)
    f.finish()
    unchanged()
end
function T.test_genuinely_unknown_neutral_complete_surface()
    local B = Repair.Bind({ check = O.Check, eq = lu.assertEquals })
    local f, legacy = B.New(8, { unknown = true }), B.New(8, { unknown = true }, true)
    Surface.Equivalent(f.rowSurface(), legacy.rowSurface(), lu.assertEquals, O.Check)
    for _, w in ipairs(f.ui.widgets) do
        lu.assertEquals(w.cells[f.ns.ViewModel.index.Concentration].label.text, "?")
        lu.assertFalse(w.cells[f.ns.ViewModel.index.Concentration].estimate.shown)
    end
end
function T.test_faults_transient_reset_whole_cell_label_and_pending_prediction()
    local hooks = {}
    O.Kill("N11 transient recovered dot reset", function(set)
        set(hooks, "immediate", function(f)
            local dot = f.w.cells[f.ns.ViewModel.index.Name].currentDot
            dot:Hide()
            dot:Show()
        end)
    end, function()
        immediate(hooks.immediate)
    end, "actual dot has no reset call")
    O.Kill("N11 incoherent observed label", function(set)
        set(hooks, "success", function(f)
            f.w.cells[f.ns.ViewModel.index.Concentration].label:SetText("~159/1000")
        end)
    end, function()
        success(hooks.success)
    end, "actual coherent whole-cell label")
    O.Kill("N11 failed provenance lends cyan", function(set)
        set(hooks, "movement", function(f)
            f.ui.widgets[1].cells[f.ns.ViewModel.index.Concentration].estimate:Show()
        end)
    end, function()
        pendingMove(true, hooks.movement)
    end, "pending actual movement has no unsafe estimate")
end
return { TestNativeCollection = T }
