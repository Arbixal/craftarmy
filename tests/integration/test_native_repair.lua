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
local transitions = {
    { name = "grow6to48", count = 48, before = { profession = "2913" }, after = {}, old = 6, new = 48 },
    { name = "shrink48to6", count = 48, before = {}, after = { profession = "2913" }, old = 48, new = 6 },
    { name = "empty", count = 48, before = {}, after = { character = "NO-MATCH-FIXTURE" }, old = 48, new = 0 },
    { name = "single", count = 48, before = {}, after = { character = "native-1" }, old = 48, new = 1 },
    { name = "twelve", count = 12, before = { character = "native-1" }, after = {}, old = 1, new = 12 },
    { name = "thirteen", count = 13, before = { character = "native-1" }, after = {}, old = 1, new = 13 },
    { name = "sort", count = 48, before = {}, after = { sortColumn = 2, sortDescending = true }, old = 48, new = 48 },
}
local function surfaces(f, legacy, label)
    B.Compare(B.DashboardSurface(f), B.DashboardSurface(legacy), "complete dashboard geometry " .. label)
    B.Compare(f.rowSurface(), legacy.rowSurface(), "complete row surface " .. label)
end
-- Existing dashboard geometry contract: 1184 preferred width, 1138 content,
-- 28px rows, a one-row empty reservation, twelve-row page and 30px screen reserve.
-- These small boundary examples are authored independently of Layout's walker.
-- At 1000x560 the width constraint dominates even the full 530px tall page.
local geometry = {
    [0] = {
        visible = 1,
        bound = 0,
        viewport = 28,
        frame = 222,
        maximum = 0,
        thumb = 28,
        selectionY = -150,
        range = "No matching rows",
    },
    [1] = {
        visible = 1,
        bound = 1,
        viewport = 28,
        frame = 222,
        maximum = 0,
        thumb = 28,
        selectionY = -150,
        range = "Rows 1–1 of 1",
    },
    [6] = {
        visible = 6,
        bound = 6,
        viewport = 168,
        frame = 362,
        maximum = 0,
        thumb = 168,
        selectionY = -290,
        range = "Rows 1–6 of 6",
    },
    [12] = {
        visible = 12,
        bound = 12,
        viewport = 336,
        frame = 530,
        maximum = 0,
        thumb = 336,
        selectionY = -458,
        range = "Rows 1–12 of 12",
    },
    [13] = {
        visible = 12,
        bound = 12,
        viewport = 336,
        frame = 530,
        maximum = 1,
        thumb = 4032 / 13,
        selectionY = -458,
        range = "Rows 1–12 of 13",
    },
    [48] = {
        visible = 12,
        bound = 12,
        viewport = 336,
        frame = 530,
        maximum = 36,
        thumb = 84,
        selectionY = -458,
        range = "Rows 1–12 of 48",
    },
}
local function constrained(f, spec)
    local ui, want = f.ui, geometry[spec.new]
    lu.assertEquals(ui.frame.width, 1184, "authored frame width")
    lu.assertEquals(ui.frame.height, want.frame, "authored frame height")
    lu.assertAlmostEquals(ui.frame.scale, 970 / 1184, 1e-12, "authored constrained scale")
    check(ui.frame.width * ui.frame.scale <= 970.000001, "horizontal screen reserve")
    check(ui.frame.height * ui.frame.scale <= 530.000001, "vertical screen reserve")
    lu.assertEquals(ui.frame.points, { { "CENTER" } })
    lu.assertIs(ui.frame.parent, f.env.UIParent)
    lu.assertTrue(ui.frame.shown)
    lu.assertEquals(ui.visibleRows, want.visible, "authored visible row reservation")
    lu.assertEquals(ui.viewport.width, 1138)
    lu.assertEquals(ui.viewport.height, want.viewport, "authored viewport height")
    lu.assertIs(ui.viewport.parent, ui.frame)
    lu.assertEquals(ui.viewport.points, { { "TOPLEFT", 15, -118 } })
    lu.assertEquals(ui.selectionArea.points, { { "TOPLEFT", 15, want.selectionY } })
    lu.assertEquals(ui.offset, 0, "transition starts at first page")
    lu.assertEquals(ui.rowRange.text, want.range, "authored row range")
    lu.assertEquals(ui.rowRange.width, 280)
    lu.assertEquals(ui.rowRange.points, { { "BOTTOMRIGHT", -31, 32 } })
    lu.assertIs(ui.rowRange.parent, ui.frame)
    lu.assertTrue(ui.rowRange.shown)
    lu.assertEquals(ui.scrollbar.width, 12)
    lu.assertEquals(ui.scrollbar.height, want.viewport)
    lu.assertEquals(ui.scrollbar.minimum, 0)
    lu.assertEquals(ui.scrollbar.maximum, want.maximum, "authored slider maximum")
    lu.assertEquals(ui.scrollbar.value, 0)
    lu.assertEquals(ui.scrollbar.shown, want.maximum > 0, "scroll control visibility")
    lu.assertEquals(ui.scrollbar.style.SetEnabled, { want.maximum > 0 }, "scroll control enablement")
    lu.assertEquals(ui.scrollbar.style.SetValueStep, { 1 })
    lu.assertEquals(ui.scrollbar.style.SetObeyStepOnDrag, { true })
    local point = ui.scrollbar.points[1]
    lu.assertEquals(point[1], "TOPLEFT")
    lu.assertIs(point[2], ui.viewport, "slider anchors actual current viewport")
    lu.assertEquals({ point[3], point[4], point[5] }, { "TOPRIGHT", 4, 0 })
    lu.assertEquals(ui.scrollThumb.width, 12)
    lu.assertAlmostEquals(ui.scrollThumb.height, want.thumb, 1e-10, "authored thumb boundary")
    lu.assertIs(ui.scrollThumb.parent, ui.scrollbar)
    lu.assertEquals(ui.empty.shown, spec.new == 0, "empty presentation")
    local visible = 0
    for i, w in ipairs(ui.widgets) do
        if B.Effective(w) then
            visible = visible + 1
            lu.assertIs(w.row, ui.rows[i], "authored first-page binding")
        end
    end
    lu.assertEquals(visible, want.bound, "authored visible binding count")
    for column, header in ipairs(ui.headers) do
        lu.assertEquals(header.direction.text, spec.name == "sort" and column == 2 and "v" or "")
    end
end
local function transition(spec, throws, hooks)
    B.Scope(function(set)
        local f = B.New(spec.count, { options = H.Copy(spec.before) })
        lu.assertEquals(#f.ui.rows, spec.old, "authored before membership")
        f.env.UIParent:SetSize(1000, 560)
        local reached = B.Resume(f, set, "canvas", throws, function()
            f.ui.options = H.Copy(spec.after)
            f.ui:Refresh()
            f.settle()
        end)
        f.nativeViewport.scripts.OnVerticalScroll(f.nativeViewport, 0)
        B.Frame(f, hooks)
        check(reached(), "transition reentry reached")
        check(f.ui:ActionsReady())
        lu.assertEquals(#f.ui.rows, spec.new, "authored after membership")
        local legacy = B.New(spec.count, { options = H.Copy(spec.before) }, true)
        legacy.env.UIParent:SetSize(1000, 560)
        legacy.ui.options = H.Copy(spec.after)
        legacy.ui:Refresh()
        legacy.settle()
        if hooks and hooks.geometry then
            hooks.geometry(f, legacy, set)
        end
        surfaces(f, legacy, spec.name)
        constrained(f, spec)
        constrained(legacy, spec)
    end)
end
for _, spec in ipairs(transitions) do
    for _, throwing in ipairs({ false, true }) do
        local recipe, throws = spec, throwing
        T["test_transition_" .. recipe.name .. "_" .. tostring(throws)] = function()
            transition(recipe, throws)
        end
    end
end
local function bindings(hooks)
    B.Scope(function(set)
        local f = B.Deferred(set)
        B.Frame(f, hooks)
        lu.assertEquals(f.ui.offset, 9)
        check(f.ui:ActionsReady())
        local cache = B.Inspect(f, "lastPaint")
        lu.assertNotNil(cache, "visible certificate exists")
        lu.assertIs(cache.db, f.collector.db)
        lu.assertIs(cache.rows, f.ui.rows)
        lu.assertIs(cache.completed, f.ui.completed)
        lu.assertEquals(#cache.entries, #f.ui.widgets, "every visible binding only")
        lu.assertEquals(#cache.entries, 12, "twelve visible certificate entries")
        for i, entry in ipairs(cache.entries) do
            lu.assertIs(entry.widget, f.ui.widgets[i], "certificate physical binding")
            lu.assertIs(entry.row, f.ui.rows[9 + i], "no offscreen certificate lender")
            lu.assertIs(entry.widget.row, entry.row)
            lu.assertEquals(entry.guid, entry.row.guid)
            lu.assertEquals(entry.id, entry.row.id)
            lu.assertEquals(entry.generation, entry.row.generation)
        end
    end)
end
function T.test_every_visible_binding()
    bindings()
end
local function unsafe(mode, hooks)
    B.Scope(function(set)
        local f = B.New(13, { professions = true, unknown = mode == "unknown" })
        local bad, archived
        local reached = B.Resume(f, set, "canvas", false, function()
            if mode == "archive" then
                local row = f.ui.rows[1]
                archived = f.ns.Storage.Archive(f.collector.db, row.guid, row.id, 202, "archive fixture")
                f.ui.options.archived = true
            elseif mode == "N/A" then
                f.ui.options.profession = "2911"
            elseif mode == "clock" then
                f.state.at = 99
            end
            f.ui:Refresh()
            f.settle()
            if mode == "provenance" then
                for _, row in ipairs(f.ui.rows) do
                    if row.concentrationValue then
                        bad = row
                        row.concentrationState.observedAt = 99
                        break
                    end
                end
            end
        end)
        f.nativeViewport.scripts.OnVerticalScroll(f.nativeViewport, 0)
        f.set = set
        B.Frame(f, hooks)
        check(reached(), "unsafe certificate boundary reached")
        if mode == "archive" then
            lu.assertTrue(archived, "genuine archive succeeded outside protected callback")
            lu.assertEquals(#f.ui.rows, 1, "one archived fixture row")
            lu.assertTrue(f.ui.rows[1].archived)
        elseif mode == "N/A" then
            lu.assertEquals(#f.ui.rows, 1, "one exact Fishing fixture")
            lu.assertEquals(f.ui.rows[1].id, 2911)
            lu.assertEquals(f.ui.rows[1].concentrationState.lastStatus, "not_applicable")
        elseif mode == "unknown" then
            lu.assertNil(f.ui.rows[1].skill)
            lu.assertNil(f.ui.rows[1].concentrationValue)
        elseif mode == "clock" then
            lu.assertEquals(f.state.at, 99, "actual unsafe clock input")
        end
        if mode == "provenance" then
            check(bad, "detached row provenance fixture")
        end
        check(f.ui:ActionsReady())
        local cache = B.Inspect(f, "lastPaint")
        check(cache, "complete nonlending certificate")
        lu.assertEquals(#cache.entries, math.min(12, #f.ui.rows))
        for _, entry in ipairs(cache.entries) do
            if mode ~= "provenance" or entry.row == bad then
                check(not entry.estimate, "no unsafe estimate certificate")
                if mode == "archive" then
                    check(not entry.dot, "no archived dot certificate")
                end
            end
        end
    end)
end
for _, unsafeMode in ipairs({ "archive", "N/A", "unknown", "clock", "provenance" }) do
    local mode = unsafeMode
    T["test_unsafe_" .. mode:gsub("%W", "_")] = function()
        unsafe(mode)
    end
end
local function audits(hooks)
    B.Scope(function(set)
        local f = B.Deferred(set)
        local unchanged = F.Unchanged(lu, { f.root, f.collector.fresh, f.ui.rows })
        local active, builds = 0, 0
        local oldActive, oldBuild = f.ns.Storage.Active, f.ns.ViewModel.NewBuildJob
        set(f.ns.Storage, "Active", function(...)
            active = active + 1
            return oldActive(...)
        end)
        set(f.ns.ViewModel, "NewBuildJob", function(...)
            builds = builds + 1
            return oldBuild(...)
        end)
        B.Frame(f, hooks)
        check(f.ui:ActionsReady())
        lu.assertEquals(active, 24, "exactly twenty-four selected audits")
        lu.assertEquals(builds, 0, "zero physical repair builds")
        unchanged()
    end)
end
function T.test_selected_audits()
    audits()
end
function T.test_self_only_layout()
    B.Scope(function(set)
        local f = B.Deferred(set)
        local original, calls, receiver = f.ui.Layout, 0, nil
        local create, fallback, creates = f.env.CreateFrame, nil, 0
        set(f.env, "CreateFrame", function(...)
            local frame = create(...)
            creates = creates + 1
            fallback = frame
            return frame
        end)
        set(f.ui, "Layout", function(self)
            calls, receiver = calls + 1, self
            return original(self)
        end)
        f.env.UIParent:SetSize(1000, 560)
        B.Frame(f)
        lu.assertEquals(calls, 1, "one self-only Layout call")
        lu.assertIs(receiver, f.ui)
        check(f.ui:ActionsReady())
        lu.assertEquals(f.ui.viewport.kind, "Frame")
        lu.assertEquals(creates, 1, "one captured fallback target")
        lu.assertIs(f.ui.viewport, fallback, "self-only adapter publishes actual fallback target")
        lu.assertNotIs(fallback, f.nativeViewport)
        local legacy = B.New(48, nil, true)
        legacy.ui:Refresh()
        legacy.settle()
        legacy.env.UIParent:SetSize(1000, 560)
        legacy.ui:ScrollTo(9)
        B.Frame(legacy)
        surfaces(f, legacy, "self-only adapter")
    end)
end
local function layout(boundary, throws, hooks)
    B.Scope(function(set)
        local f = B.Deferred(set)
        local original, fired, s = f.ui.Layout, false, nil
        local function successor()
            fired = true
            f.ui.options.sortColumn, f.ui.options.sortDescending = 2, true
            s = B.Successor(f, 12, "successor Layout status")
            f.ui.frame:SetSize(1, 1)
            if throws then
                error("retired Layout continuation")
            end
        end
        if boundary == "screen-query" then
            set(f.env.UIParent, "hook", function(_, key)
                if not fired and key == "GetWidth" then
                    successor()
                end
            end)
        else
            set(f.ui, "Layout", function(self)
                if not fired and boundary == "pre-entry" then
                    successor()
                end
                local result = original(self)
                if not fired and boundary == "after-entry" then
                    successor()
                end
                return result
            end)
        end
        B.Frame(f, hooks)
        check(fired, "Layout successor boundary reached")
        lu.assertIs(f.ui.rows, s.rows)
        lu.assertIs(f.ui.completed, s.completed)
        lu.assertIs(f.ui.completed.context, s.context)
        lu.assertIs(f.ui.selected, s.selected)
        lu.assertEquals(f.ui.reason.text, s.status)
        lu.assertEquals(f.collector.reason, s.raw)
        lu.assertIs(f.ui.presentation, s.presentation)
        local cache = B.Inspect(f, "lastPaint")
        check(not cache or cache.completed ~= s.completed, "no false successor certificate")
        check(not f.ui:ActionsReady())
        f.phase = "successorRepair"
        B.Frame(f, hooks)
        lu.assertEquals(f.ui.offset, 12)
        lu.assertIs(f.ui.rows, s.rows)
        lu.assertIs(f.ui.completed, s.completed)
        lu.assertIs(f.ui.completed.context, s.context)
        lu.assertIs(f.ui.selected, s.selected)
        lu.assertEquals(f.ui.reason.text, s.status)
        lu.assertEquals(f.collector.reason, s.raw)
        lu.assertIs(f.ui.presentation, s.presentation)
        check(f.ui.frame.width > 1 and f.ui.frame.height > 1)
        lu.assertEquals(f.ui.headers[2].direction.text, "v")
        cache = B.Inspect(f, "lastPaint")
        lu.assertIs(cache.db, f.collector.db, "successor certificate database")
        lu.assertIs(cache.rows, s.rows, "successor certificate rows")
        lu.assertIs(cache.completed, s.completed)
        lu.assertEquals(#cache.entries, 12)
        lu.assertEquals(#f.ui.widgets, 12)
        for i, entry in ipairs(cache.entries) do
            lu.assertIs(entry.widget, f.ui.widgets[i], "successor certificate widget")
            lu.assertIs(entry.row, s.rows[f.ui.offset + i], "successor certificate no offscreen lender")
            lu.assertIs(entry.widget.row, entry.row, "successor widget row identity")
            lu.assertEquals(entry.guid, entry.row.guid, "successor certificate GUID")
            lu.assertEquals(entry.id, entry.row.id, "successor certificate ID")
            lu.assertEquals(entry.generation, entry.row.generation, "successor certificate generation")
        end
        check(f.ui:ActionsReady())
        for _, w in ipairs(f.ui.widgets) do
            check(B.Effective(w), "Layout successor visible")
        end
    end)
end
for _, location in ipairs({ "pre-entry", "after-entry", "screen-query" }) do
    for _, throwing in ipairs({ false, true }) do
        local boundary, throws = location, throwing
        T["test_layout_" .. boundary:gsub("%W", "_") .. "_" .. tostring(throws)] = function()
            layout(boundary, throws)
        end
    end
end
function T.test_fault_sensitivity()
    local hooks = {}
    H.Kill(lu, "missing visible binding", hooks, "frame", function(f, original)
        original()
        table.remove(f.ui.widgets)
    end, function()
        bindings(hooks)
    end, "every visible binding only")
    H.Kill(lu, "unsafe clock certificate", hooks, "frame", function(f, original)
        f.set(f.collector, "Now", function()
            return 200
        end)
        original()
    end, function()
        unsafe("clock", hooks)
    end, "no unsafe estimate certificate")
    H.Kill(lu, "twenty-fifth audit", hooks, "frame", function(f, original)
        original()
        local row = f.ui.rows[10]
        f.ns.Storage.Active(f.collector.db, row.guid, row.id)
    end, function()
        audits(hooks)
    end, "exactly twenty-four selected audits")
    H.Kill(lu, "missing layout repair", hooks, "frame", function(f, original)
        original()
        f.ui.frame:SetSize(1, 1)
    end, function()
        transition(transitions[1], false, hooks)
    end, "complete dashboard geometry")
    H.Kill(lu, "false successor certificate", hooks, "frame", function(f, original)
        original()
        f.ui:Render()
    end, function()
        layout("after-entry", false, hooks)
    end, "no false successor certificate")
    H.Kill(lu, "wrong twelve-entry successor binding", hooks, "frame", function(f, original)
        original()
        if f.phase == "successorRepair" then
            f.ui.widgets[1], f.ui.widgets[2] = f.ui.widgets[2], f.ui.widgets[1]
        end
    end, function()
        layout("after-entry", false, hooks)
    end, "successor certificate widget")
    H.Kill(lu, "shared constrained geometry drift", hooks, "geometry", function(f, legacy, set)
        for _, view in ipairs({ f, legacy }) do
            local scale = view.ui.frame.SetScale
            set(view.ui.frame, "SetScale", function(self)
                return scale(self, 1)
            end)
            view.ui:Layout()
        end
    end, function()
        transition(transitions[1], false, hooks)
    end, "authored constrained scale")
end
return T
