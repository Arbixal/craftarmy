local lu = ...
local O = assert(loadfile("tests/fixtures/native_observer.lua"))().Bind(lu)
local B = assert(loadfile("tests/fixtures/viewport_repair.lua"))().Bind({ check = O.Check, eq = lu.assertEquals })
local F = assert(loadfile("tests/fixtures/core_validation.lua"))()
local Surface = assert(loadfile("tests/fixtures/viewport_surface.lua"))()
local T = {}
local function textOutcome(mode, hook)
    local f = B.New(48)
    local w = f.ui.widgets[1]
    local label = w.cells[f.ns.ViewModel.index.Tool].label
    local newer, reached
    O.Scope(function(set)
        set(label, "GetText", function()
            reached = true
            if mode == "throw" then
                error("native text read failure")
            elseif mode == "false" then
                return false
            elseif mode == "number" then
                return 1
            elseif mode == "nil-reentry" then
                set(label, "GetText", nil)
                f.ui:Refresh()
                f.settle()
                newer = f.ui.rows
            end
            return nil
        end)
        f.ui:Refresh()
        if hook then
            hook(f)
        end
        if mode == "nil" then
            O.Check(w.cells[f.ns.ViewModel.index.Name].currentDot.shown, "nil label preserves current dot")
        elseif mode == "nil-reentry" then
            lu.assertIs(f.ui.rows, newer, "nil read reentry preserves newer rows")
        else
            for _, current in ipairs(f.ui.widgets) do
                O.Check(
                    not current.shown or not current.cells[f.ns.ViewModel.index.Concentration].estimate.shown,
                    "invalid text read cannot lend prediction"
                )
            end
        end
    end)
    O.Check(reached, "real text read outcome reached")
end
for _, value in ipairs({ "nil", "throw", "false", "number", "nil-reentry" }) do
    local mode = value
    T["test_text_outcome_" .. mode:gsub("%W", "_")] = function()
        textOutcome(mode)
    end
end
for _, value in ipairs({ "combat", "parent", "painter" }) do
    local mode = value
    T["test_unsafe_" .. mode] = function()
        local f = B.New(48)
        local calls = 0
        O.Scope(function(set)
            if mode == "painter" then
                lu.assertEquals(#f.originals, 16)
                for _, w in ipairs(f.originals) do
                    set(w.cells[f.ns.ViewModel.index.Name].label, "SetText", function()
                        calls = calls + 1
                        error("real painter write failure")
                    end)
                end
            else
                if mode == "parent" then
                    set(getmetatable(f.env.UIParent).__index, "SetParent", function()
                        calls = calls + 1
                        error("real reparent failure")
                    end)
                else
                    f.state.combat = true
                    f.ui.viewport.vertical = 0.5
                    f.ui.viewport.scripts.OnVerticalScroll(f.ui.viewport, 0.5)
                end
                set(f.ui.viewport, "GetScrollChild", function()
                    return nil
                end)
            end
            f.ui:ScrollTo(3)
            O.Frame(f)
            lu.assertFalse(f.ui:ActionsReady(), "unsafe content cannot acquire actions")
            for _, w in ipairs(f.ui.widgets) do
                O.Check(not w.shown or not w.cells[f.ns.ViewModel.index.Name].currentDot.shown)
            end
        end)
        if mode ~= "combat" then
            O.Check(calls > 0, "actual unsafe boundary reached")
        end
    end
end
local function reentry(boundary, when, mode, hook)
    local f = B.New(48)
    local fired, saved
    O.Scope(function(set)
        set(f.env.nativeControl, when, function(_, method)
            if fired or method ~= boundary then
                return
            end
            fired = true
            if mode == "paint" then
                f.ui:Render()
            elseif mode == "build" then
                f.ui:Refresh()
                f.settle()
            elseif mode == "queue" then
                f.ui:QueueScroll(9)
            elseif mode == "source" then
                f.collector.serial = f.collector.serial + 1
            else
                f.ui.frame:Hide()
            end
            saved = { f.ui.rows, f.ui.completed, f.ui.widgets }
        end)
        O.Wheel(f)
        O.Frame(f)
    end)
    O.Check(fired, "actual " .. when .. " " .. boundary .. " reached")
    lu.assertIs(f.ui.rows, saved[1], "newer rows preserved")
    lu.assertIs(f.ui.completed, saved[2], "newer completed preserved")
    if mode == "paint" or mode == "build" then
        lu.assertIs(f.ui.widgets, saved[3], "newer physical roster preserved")
    end
    if hook then
        hook(f)
    end
    if mode == "queue" then
        O.Frame(f)
        lu.assertEquals(f.ui.offset, 9, "newer queue survives boundary reentry")
    elseif mode == "source" then
        O.Check(f.ui.retained)
        lu.assertEquals(f.ui.offset, 0)
    elseif mode == "Hide" then
        lu.assertFalse(f.ui.frame.shown, "newer Hide remains authoritative")
        lu.assertEquals(f.ui.offset, 0)
    end
end
for _, key in ipairs({
    "SetVerticalScroll",
    "GetVerticalScroll",
    "GetVerticalScrollRange",
    "UpdateScrollChildRect",
    "GetScrollChild",
}) do
    for _, timing in ipairs({ "before", "after" }) do
        for _, action in ipairs({ "paint", "build", "queue", "source", "Hide" }) do
            local boundary, when, mode = key, timing, action
            T["test_reentry_" .. boundary .. "_" .. when .. "_" .. mode] = function()
                reentry(boundary, when, mode)
            end
        end
    end
end
local function surfaces(hook)
    local f, legacy = B.New(8), B.New(8, {}, true)
    for _, view in ipairs({ f, legacy }) do
        view.ui.widgets[1].cells[view.ns.ViewModel.index.Name].scripts.OnMouseDown(nil, "LeftButton")
    end
    local function parity()
        if hook then
            hook(f)
        end
        Surface.Equivalent(f.rowSurface(), legacy.rowSurface(), lu.assertEquals, O.Check)
    end
    parity()
    for _, view in ipairs({ f, legacy }) do
        local r, ns = view.ui.rows[1], view.ns
        O.Check(ns.Storage.Apply(view.collector.db, { guid = r.guid, name = r.name, realm = r.realm }, {
            skillLineID = r.id,
            parentID = ns.Data.expansions[r.id].parentID,
            profession = r.professionFamily,
            expansionID = 11,
        }, { concentration = ns.Core.Observation("error", nil, 201, "failed attempt") }, 201, "fixture"))
        view.ui:Refresh()
        view.settle()
    end
    parity()
    local first = f.ui.rows[1]
    for _, view in ipairs({ f, legacy }) do
        O.Check(view.ns.Storage.Archive(view.collector.db, first.guid, first.id, 202, "archive fixture"))
        view.ui.options.archived = true
        view.ui:Refresh()
        view.settle()
    end
    lu.assertEquals(#f.ui.rows, 1)
    O.Check(f.ui.rows[1].archived)
    parity()
    for _, w in ipairs(f.ui.widgets) do
        lu.assertEquals(
            w.cells[f.ns.ViewModel.index.Name].currentDot.shown,
            w.row.guid == f.ui.options.currentPlayerGUID,
            "archived GUID marker is independent of freshness"
        )
        lu.assertFalse(w.cells[f.ns.ViewModel.index.Concentration].estimate.shown)
        lu.assertFalse(w.nativeSlot.paint.dot, "archive cannot lend active-generation dot")
    end
end
function T.test_selected_stale_archived_complete_surface_history()
    surfaces()
end
function T.test_normal_shift_item_tree_and_status_hovers_immutable_source()
    local f = B.New(8)
    local unchanged = F.Unchanged(lu, { f.root, f.collector.fresh, f.ui.rows })
    O.Scope(function(set)
        local cell = f.ui.widgets[1].cells[f.ns.ViewModel.index.Tool]
        set(f.env, "IsShiftKeyDown", function()
            return false
        end)
        cell.scripts.OnEnter(cell)
        O.Check(f.env.GameTooltip.shown and f.env.GameTooltip.link)
        local normal = #f.env.GameTooltip.lines
        set(f.env, "IsShiftKeyDown", function()
            return true
        end)
        cell.scripts.OnEnter(cell)
        O.Check(#f.env.GameTooltip.lines > normal, "Shift adds source-owned item detail")
        set(f.env, "IsShiftKeyDown", function()
            return false
        end)
        local tree = f.ui.widgets[1].bars[1]
        tree.scripts.OnEnter(tree)
        O.Check(f.env.GameTooltip.shown and #f.env.GameTooltip.lines > 0)
        set(f.env, "IsShiftKeyDown", function()
            return true
        end)
        tree.scripts.OnEnter(tree)
        O.Check(f.env.GameTooltip.shown and #f.env.GameTooltip.lines > 0, "Shift tree detail remains source-owned")
        set(f.env, "IsShiftKeyDown", function()
            return false
        end)
        f.ui.statusArea.scripts.OnEnter(f.ui.statusArea)
        O.Check(f.env.GameTooltip.shown and #f.env.GameTooltip.lines > 0, "normal status hover")
        local normalStatus = #f.env.GameTooltip.lines
        set(f.env, "IsShiftKeyDown", function()
            return true
        end)
        f.ui.statusArea.scripts.OnEnter(f.ui.statusArea)
        local lines = f.env.GameTooltip.lines
        O.Check(#lines > normalStatus, "Shift status adds native path/build diagnostic")
        lu.assertEquals(lines[#lines - 1], "Scroll path: native recycled viewport")
        O.Check(lines[#lines]:find("Loaded dashboard build:", 1, true))
    end)
    unchanged()
end
local function mileage(count, hook)
    local f = B.New(count)
    local originals, tokens = {}, {}
    for _, w in ipairs(f.originals) do
        originals[w] = w.nativeSlot
    end
    for _, row in ipairs(f.ui.rows) do
        tokens[row] = f.ns.Storage.Token(f.collector.db, row.guid, row.id)
    end
    local unchanged = F.Unchanged(lu, { f.root, f.collector.fresh, f.ui.rows })
    local noop = O.Measure(f, function()
        for _ = 1, 1000 do
            f.ui:ScrollTo(f.ui.offset)
        end
    end)
    for _, key in ipairs({ "widget", "Check", "Token", "Clock" }) do
        lu.assertEquals(noop[key], 0, "zero-work no-op " .. key)
    end
    local moved = O.Measure(f, function()
        for i = 1, 50 do
            f.ui:ScrollTo((i * 7) % (count - 11))
            O.Frame(f)
            if hook then
                hook(f)
            end
            for _, w in ipairs(f.ui.widgets) do
                lu.assertIs(w.nativeSlot, originals[w], "physical roster remains installation-owned")
            end
            O.Visible(f)
        end
    end)
    lu.assertEquals(moved.Create, 0, "mileage does not grow pool")
    lu.assertEquals(#f.originals, 16)
    O.Check(f.ui.viewport.child.height <= 448)
    for row, token in pairs(tokens) do
        lu.assertEquals(f.ns.Storage.Token(f.collector.db, row.guid, row.id), token)
    end
    unchanged()
end
for _, value in ipairs({ 48, 96 }) do
    local count = value
    T["test_noops_and_fifty_mileage_moves_" .. count] = function()
        mileage(count)
    end
end
function T.test_inherited_native_method_replacement_falls_back()
    local f = B.New(48, { inherited = true })
    lu.assertEquals(f.ui.viewport.kind, "ScrollFrame")
    O.Wheel(f)
    O.Frame(f)
    lu.assertEquals(f.ui.offset, 3)
    O.Scope(function(set)
        local methods = getmetatable(f.ui.viewport).__index
        local old = methods.GetVerticalScroll
        set(methods, "GetVerticalScroll", function(...)
            return old(...)
        end)
        O.Wheel(f)
        O.Frame(f)
        lu.assertEquals(f.ui.viewport.kind, "Frame")
    end)
end
function T.test_faults_text_refusal_newer_hide_and_hidden_surface()
    local hooks = {}
    O.Kill("N04 invalid text prediction", function(set)
        set(hooks, "text", function(f)
            local w = f.ui.widgets[1]
            w:Show()
            w.cells[f.ns.ViewModel.index.Concentration].estimate:Show()
        end)
    end, function()
        textOutcome("false", hooks.text)
    end, "invalid text read cannot lend prediction")
    O.Kill("N04 reopened newer Hide", function(set)
        set(hooks, "reentry", function(f)
            f.ui.frame:Show()
        end)
    end, function()
        reentry("GetVerticalScrollRange", "before", "Hide", hooks.reentry)
    end, "newer Hide remains authoritative")
    O.Kill("N04 hidden selected surface", function(set)
        set(hooks, "surface", function(f)
            f.ui.widgets[1].cells[f.ns.ViewModel.index.Tool].qualityIcon:SetWidth(99)
        end)
    end, function()
        surfaces(hooks.surface)
    end, "surface.rows.1.cells.7.qualityIcon.width")
end
return { TestNativeSurfaces = T }
