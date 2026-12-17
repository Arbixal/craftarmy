-- U16c private ScrollFrame model / actual addon callbacks, not client API evidence.
local function run()
    local Runtime = assert(loadfile("tests/fixtures/viewport_runtime.lua"))()
    local Scroll = assert(loadfile("tests/fixtures/viewport_scroll.lua"))()
    local Native = assert(loadfile("tests/fixtures/viewport_native.lua"))()
    local NS = Runtime.Modules()
    local harness = Runtime.NewHarness()
    local check, eq, case = harness.check, harness.eq, harness.case
    local refreshBindings = Runtime.BindRefresh({ ns = NS, check = check, eq = eq })
    local C = refreshBindings.C
    local unchanged, withHook, frozenCalls =
        refreshBindings.unchanged, refreshBindings.withHook, refreshBindings.frozenCalls
    local Widgets = assert(loadfile("tests/fixtures/viewport_widgets.lua"))()
    local function widgets(e)
        Widgets.Legacy(e, eq)
    end
    local packs = Scroll.SeedPacks({ ns = NS, check = check, eq = eq })
    local scrollBindings = Scroll.Bind({
        refresh = refreshBindings,
        check = check,
        eq = eq,
        getPacks = function()
            return packs
        end,
        installWidgets = function(e)
            widgets(e)
        end,
    })
    local rich, wheel = scrollBindings.rich, scrollBindings.wheel
    local legacyWidgets = widgets
    widgets = function(e)
        Widgets.Native(e, legacyWidgets, eq)
    end
    local nativeBindings = Native.Bind({
        check = check,
        eq = eq,
        getPacks = function()
            return packs
        end,
        installNativeWidgets = function(e)
            widgets(e)
        end,
        installLegacyWidgets = function(e)
            legacyWidgets(e)
        end,
    })
    local frame, private, newview, clipped, surface, equivalent =
        nativeBindings.frame,
        nativeBindings.private,
        nativeBindings.newview,
        nativeBindings.clipped,
        nativeBindings.surface,
        nativeBindings.equivalent
    case("U16c actual wheel and drag callbacks never dispatch Dashboard Render", function()
        for _, kind in ipairs({ "wheel", "drag" }) do
            local ui, _, _ = rich(48)
            local renders = 0
            withHook(ui, "Render", function(old)
                return function(...)
                    renders = renders + 1
                    return old(...)
                end
            end, function()
                if kind == "wheel" then
                    wheel(ui)
                else
                    ui.scrollbar.scripts.OnValueChanged(ui.scrollbar, 3)
                end
                frame(ui)
            end)
            eq(ui.offset, 3, "actual destination")
            eq(renders, 0, kind .. " movement must not dispatch full Render")
        end
    end)
    case("U16c actual three-row move retains all nine overlapping physical bindings", function()
        local ui, _, _ = rich(48)
        local bindings = {}
        for _, w in ipairs(ui.widgets) do
            bindings[w.row] = w
        end
        wheel(ui)
        frame(ui)
        eq(ui.offset, 3)
        local overlap = 0
        for _, w in ipairs(ui.widgets) do
            if bindings[w.row] then
                overlap = overlap + 1
                eq(w, bindings[w.row], "overlapping row keeps exact frame")
            end
        end
        eq(overlap, 9)
    end)
    case("U16c geometry whole visible rows and bounded pool at empty to large account sizes", function()
        for _, count in ipairs({ 0, 1, 12, 13, 16, 48, 96, 240 }) do
            local ui, e, _, _, _, _ = newview(count)
            check(ui.completed and not ui.retained, "native publication")
            eq(ui.viewport.kind, "ScrollFrame")
            eq(#e.nativeFrames, 1)
            eq(#ui.widgets, math.min(12, count))
            eq(ui.viewport.child.height, math.max(1, math.min(16, count)) * 28)
            local pool = 0
            -- Every rich row is identifiable by its native slot; no account-sized map.
            local slots = {}
            for _, w in ipairs(ui.widgets) do
                slots[w.nativeSlot] = true
            end
            for _, w in ipairs(ui.widgets) do
                check(clipped(ui, w))
                eq(w.row, ui.rows[ui.offset + _])
            end
            if count > 12 then
                ui:ScrollTo(count)
                frame(ui)
                eq(ui.offset, count - 12)
                eq(#ui.widgets, 12)
                for _, w in ipairs(ui.widgets) do
                    check(clipped(ui, w))
                    slots[w.nativeSlot] = true
                end
            end
            for _ in pairs(slots) do
                pool = pool + 1
            end
            check(pool <= 16)
        end
    end)
    local function measured(ui, e, c, ns, body)
        local pool = private(ui.Render, "native")
        local stats = {
            widget = 0,
            Check = 0,
            Token = 0,
            Active = 0,
            Read = 0,
            Copy = 0,
            Clock = 0,
            Estimate = 0,
            Progress = 0,
            Palette = 0,
            Render = 0,
            Build = 0,
            Sort = 0,
            Create = 0,
            width = 0,
            bindings = 0,
        }
        local restore = {}
        local function wrap(t, k, label)
            local old = t[k]
            check(type(old) == "function", k)
            t[k] = function(...)
                stats[label] = stats[label] + 1
                return old(...)
            end
            restore[#restore + 1] = function()
                t[k] = old
            end
        end
        local m = getmetatable(e.UIParent).__index
        for k, v in pairs(m) do
            if type(v) == "function" then
                wrap(m, k, "widget")
                if k == "GetStringWidth" then
                    wrap(m, k, "width")
                end
            end
        end
        for _, k in ipairs({ "Check", "Token", "Active", "Read" }) do
            wrap(ns.Storage, k, k)
        end
        wrap(ns.Core, "Copy", "Copy")
        wrap(c, "Now", "Clock")
        wrap(ns.ViewModel, "ConcentrationEstimate", "Estimate")
        wrap(ns.Dashboard, "SkillProgress", "Progress")
        wrap(ns.Dashboard, "ConcentrationProgress", "Progress")
        wrap(ns.Data, "TreeRGB", "Palette")
        wrap(ui, "Render", "Render")
        wrap(e, "CreateFrame", "Create")
        for _, k in ipairs({ "NewBuildJob", "Build", "Row" }) do
            wrap(ns.ViewModel, k, "Build")
        end
        wrap(ns.Storage, "NewIterator", "Build")
        wrap(table, "sort", "Sort")
        local nativeStart = e.nativeControl.calls or 0
        -- Inspect binding generations, not merely the previously visible roster:
        -- an exact offscreen cache hit does not constitute a new binding.
        if not pool then
            error("native pool required")
        end
        local before = {}
        for _, slot in ipairs(pool.pool) do
            before[slot] = slot.generation
        end
        local ok, why = xpcall(function()
            body(stats)
        end, debug.traceback)
        stats.widget = stats.widget + (e.nativeControl.calls or 0) - nativeStart
        for _, slot in ipairs(pool.pool) do
            if before[slot] ~= slot.generation then
                stats.bindings = stats.bindings + 1
            end
        end
        for i = #restore, 1, -1 do
            restore[i]()
        end
        assert(ok, why)
        return stats
    end
    local function bounds(s, k)
        eq(s.Active, 0)
        eq(s.Read, 0)
        eq(s.Copy, 0)
        eq(s.Clock, 0)
        eq(s.Render, 0)
        eq(s.Build, 0)
        eq(s.Create, 0)
        eq(s.Sort, 0)
        check(s.widget <= 256 + 1024 * k, "widget bound " .. s.widget)
        check(s.Check <= 2 * s.widget + 256, "root check bound " .. s.Check .. "/" .. s.widget)
        check(s.Token <= 48, "bounded token work " .. s.Token)
        check(s.bindings <= k)
        check(s.width <= k)
        if k == 0 then
            eq(s.Progress, 0)
            eq(s.Estimate, 0)
            eq(s.Palette, 0)
        end
    end
    local function counts(label, count, s)
        print(
            string.format(
                "U16c %s rows=%d widget=%d Check=%d Token=%d bindings=%d Active=%d Read=%d "
                    .. "Copy=%d Clock=%d Estimate=%d Progress=%d Palette=%d",
                label,
                count,
                s.widget,
                s.Check,
                s.Token,
                s.bindings,
                s.Active,
                s.Read,
                s.Copy,
                s.Clock,
                s.Estimate,
                s.Progress,
                s.Palette
            )
        )
    end
    case("U16c cold and warm cached movement bounded independently at48 and96 rows", function()
        local previous
        for _, count in ipairs({ 48, 96 }) do
            local ui, e, c, _, root, ns = newview(count)
            local verify = unchanged({ root, c.fresh, ui.rows })
            local cold = measured(ui, e, c, ns, function()
                wheel(ui)
                frame(ui)
            end)
            counts("cold3", count, cold)
            bounds(cold, 3)
            eq(cold.bindings, 3)
            local warm = measured(ui, e, c, ns, function()
                ui:ScrollTo(0)
                frame(ui)
            end)
            counts("warmreverse3", count, warm)
            bounds(warm, 0)
            local again = measured(ui, e, c, ns, function()
                wheel(ui)
                frame(ui)
            end)
            counts("warmforward3", count, again)
            bounds(again, 0)
            if previous then
                for _, k in ipairs({ "widget", "Check", "Token", "Estimate", "Progress", "Palette" }) do
                    eq(cold[k], previous.cold[k])
                    eq(warm[k], previous.warm[k])
                end
            end
            previous = { cold = cold, warm = warm }
            verify()
        end
    end)
    case("U16c cache slots cannot acquire hover or action scope and cannot dismiss newer hover", function()
        local ui, e, _, _, _, ns = newview(48)
        local old = ui.widgets[1]
        local cell = old.cells[ns.ViewModel.index.Tool]
        cell.scripts.OnEnter(cell)
        check(e.GameTooltip.shown)
        wheel(ui)
        frame(ui)
        local current = ui.widgets[1].cells[ns.ViewModel.index.Tool]
        current.scripts.OnEnter(current)
        check(e.GameTooltip.shown)
        local text = table.concat(e.GameTooltip.lines)
        cell.scripts.OnLeave(cell)
        check(e.GameTooltip.shown, "cached leave cannot dismiss newer hover")
        cell.scripts.OnEnter(cell)
        eq(table.concat(e.GameTooltip.lines), text)
        cell.scripts.OnMouseDown(cell, "LeftButton")
        eq(ui.selected, nil)
    end)
    case("U16c wheel bursts drag latest cancellation and reentrant requests commit once per frame", function()
        local previous
        for _, count in ipairs({ 48, 96 }) do
            local ui, e, c, _, _, ns = newview(count)
            local s = measured(ui, e, c, ns, function()
                for _ = 1, 5 do
                    wheel(ui)
                end
                eq(ui.offset, 0)
                frame(ui)
                eq(ui.offset, 15)
            end)
            counts("burst5", count, s)
            bounds(s, 12)
            local drag = measured(ui, e, c, ns, function()
                for i = 1, 100 do
                    ui:QueueScroll(i % 20)
                end
                eq(ui.offset, 15)
                frame(ui)
                eq(ui.offset, 0)
            end)
            counts("drag100", count, drag)
            bounds(drag, 8)
            eq(drag.Render, 0)
            eq(drag.Active, 0)
            eq(drag.Read, 0)
            eq(drag.Copy, 0)
            eq(drag.Clock, 0)
            ui:QueueScroll(24)
            wheel(ui)
            frame(ui)
            eq(ui.offset, 3, "wheel cancels queued drag")
            local fired = false
            e.nativeControl.before = function(_, method)
                if not fired and method == "SetVerticalScroll" then
                    fired = true
                    ui:QueueScroll(18)
                    eq(ui.offset, 3)
                end
            end
            wheel(ui)
            frame(ui)
            eq(ui.offset, 6)
            check(fired)
            e.nativeControl.before = nil
            frame(ui)
            eq(ui.offset, 18, "reentrant target waits next callback")
            if previous then
                for _, key in ipairs({ "widget", "Check", "Token", "bindings", "Clock", "Progress", "Estimate" }) do
                    eq(s[key], previous.burst[key])
                    eq(drag[key], previous.drag[key])
                end
            end
            previous = { burst = s, drag = drag }
        end
    end)
    case("U16c due timer shared epoch only paints changed Concentration cells and final queued destination", function()
        for _, count in ipairs({ 48, 96 }) do
            local ui, e, c, st, root, ns = newview(count)
            local verify = unchanged({ root, c.fresh, ui.rows })
            st.at = 230
            local timer = measured(ui, e, c, ns, function()
                ui.frame.scripts.OnUpdate(ui.frame, 30)
            end)
            counts("timer", count, timer)
            eq(timer.Clock, 1)
            eq(timer.Active, 0)
            eq(timer.Read, 0)
            eq(timer.Render, 0)
            eq(timer.Build, 0)
            eq(timer.Create, 0)
            eq(timer.Palette, 0)
            eq(timer.width, 0)
            eq(timer.Progress, 12)
            check(timer.Estimate <= 12)
            check(timer.Token <= 48)
            check(timer.Check <= 2 * timer.widget + 256)
            local none = measured(ui, e, c, ns, function()
                frame(ui)
            end)
            eq(none.Clock, 0)
            eq(none.Progress, 0)
            eq(none.Estimate, 0, "no catch-up")
            st.at = 260
            local coincide = measured(ui, e, c, ns, function()
                wheel(ui)
                ui.frame.scripts.OnUpdate(ui.frame, 30)
            end)
            counts("timer+move", count, coincide)
            eq(ui.offset, 3)
            eq(coincide.Clock, 1)
            eq(coincide.Active, 0)
            eq(coincide.Render, 0)
            check(coincide.Estimate <= 12)
            eq(coincide.bindings, 3)
            verify()
        end
    end)
    case("U16c pending refresh freezes current dot cyan and label then pending movement is observed only", function()
        local ui, _, _, _, _, ns, settle = newview(48)
        local w = ui.widgets[1]
        local cell = w.cells[ns.ViewModel.index.Concentration]
        check(w.cells[ns.ViewModel.index.Name].currentDot.shown)
        check(cell.estimate.shown)
        frozenCalls(w.cells[ns.ViewModel.index.Name].currentDot, cell.estimate, cell.label, function()
            ui:Refresh()
        end)
        check(ui.buildJob and ui.retained)
        local before = cell.label.text
        frame(ui)
        eq(cell.label.text, before)
        check(cell.estimate.shown)
        ui:ScrollTo(3)
        frame(ui)
        eq(ui.offset, 3)
        for _, v in ipairs(ui.widgets) do
            check(not v.cells[ns.ViewModel.index.Name].currentDot.shown)
            check(not v.cells[ns.ViewModel.index.Concentration].estimate.shown)
        end
        settle()
        check(not ui.retained)
    end)
    case(
        "U16c resumed old native callback cannot retire newer publication and NEXT "
            .. "actual move restores physical state",
        function()
            for _, throws in ipairs({ false, true }) do
                local ui, e, c, _, _, ns = newview(48)
                local fired = false
                local newerRows, newerCompleted, newerRoster
                local victim
                e.nativeControl.before = function(_, key)
                    if fired or key ~= "SetVerticalScroll" then
                        return
                    end
                    fired = true
                    check(ui:Render(), "newer native publication")
                    newerRows, newerCompleted, newerRoster = ui.rows, ui.completed, ui.widgets
                    victim = ui.widgets[1]
                    ui:QueueScroll(9)
                    victim:Hide() -- old continuation writes after the newer publication
                    if throws then
                        error("retired native throws after physical write")
                    end
                end
                wheel(ui)
                frame(ui)
                e.nativeControl.before = nil
                check(fired)
                eq(ui.rows, newerRows)
                eq(ui.completed, newerCompleted)
                eq(ui.widgets, newerRoster)
                eq(ui.viewport.kind, "ScrollFrame", "older callback cannot retire newer capability")
                check(not victim.shown)
                local recovery = measured(ui, e, c, ns, function()
                    frame(ui)
                end)
                counts("dirtyrecovery", 48, recovery)
                bounds(recovery, 12)
                eq(ui.offset, 9)
                check(victim.shown or victim.row ~= ui.rows[1])
                for _, w in ipairs(ui.widgets) do
                    check(w.shown)
                    check(clipped(ui, w))
                end
            end
        end
    )
    case("U16c old lifecycle continuation leaves newer owner intact and next real movement restores", function()
        local ui, _, _, _, _, _, settle = newview(48)
        local victim = ui.widgets[1]
        local newerRows, newerCompleted, newerRoster
        local fired = false
        victim.hook = function(_, key)
            if key ~= "Hide" or fired then
                return
            end
            fired = true
            ui:Refresh()
            settle()
            newerRows, newerCompleted, newerRoster = ui.rows, ui.completed, ui.widgets
            ui:QueueScroll(3)
        end
        ui:DropCompleted()
        victim.hook = nil
        check(fired)
        eq(ui.rows, newerRows)
        eq(ui.completed, newerCompleted)
        eq(ui.widgets, newerRoster)
        frame(ui)
        eq(ui.offset, 3)
        for _, w in ipairs(ui.widgets) do
            check(w.shown)
            check(clipped(ui, w))
        end
    end)
    case("U16c invalid and backward shared clocks suppress prediction independently of dot", function()
        for _, at in ipairs({ 0, -1, 0 / 0 }) do
            local ui, _, _, st, _, ns, _ = newview(48)
            st.at = at
            check(ui:Render())
            local w = ui.widgets[1]
            check(w.cells[ns.ViewModel.index.Name].currentDot.shown)
            check(not w.cells[ns.ViewModel.index.Concentration].estimate.shown)
            ui:ScrollTo(3)
            frame(ui)
            ui:ScrollTo(0)
            frame(ui)
            check(not ui.widgets[1].cells[ns.ViewModel.index.Concentration].estimate.shown)
        end
    end)
    case("U16c all13 professions full14cell8tree3gear native and legacy surface at SAME explicit epoch", function()
        local ui, _, _, _, _, ns, settle = newview(13, { professions = true })
        local legacy, _, _, _, _, _, _ = newview(13, { professions = true }, true)
        local lsettle
        local families = {}
        for _, r in ipairs(ui.rows) do
            families[r.professionFamily] = true
        end
        local total = 0
        for _ in pairs(families) do
            total = total + 1
        end
        eq(total, 13)
        equivalent(surface(ui), surface(legacy))
        ui:ScrollTo(1)
        frame(ui)
        -- A fresh legacy oracle at the destination avoids inheriting irrelevant
        -- hidden-bar geometry from a DIFFERENT row formerly occupying legacy slot1.
        -- No surface property is omitted/normalized: every hidden slot is still
        -- captured, and the actual native move is compared at the identical clock.
        legacy, _, _, _, _, _, lsettle = newview(13, { professions = true, initialOffset = 1 }, true)
        -- Native movement uses its publication clock; legacy per-scroll uses the
        -- same unchanged explicit fixture clock, not a normalized estimate result.
        equivalent(surface(ui), surface(legacy))
        for _, r in ipairs(ui.rows) do
            if r.id == 2908 then
                check(r.enchantMissing)
                eq(r.cells[ns.ViewModel.index.Moxie], "—")
            elseif r.id == 2911 then
                check(not r.enchantMissing)
                eq(r.cells[ns.ViewModel.index.Moxie], "—")
            end
        end
        ui.options.attention = "Missing enchant"
        legacy.options.attention = "Missing enchant"
        ui:Refresh()
        settle()
        legacy:Refresh()
        lsettle()
        local cooking, fishing = false, false
        for _, r in ipairs(ui.rows) do
            cooking = cooking or r.id == 2908
            fishing = fishing or r.id == 2911
        end
        check(cooking)
        check(not fishing)
    end)
    case(
        "U16c schema1 and nested or overbound options decline to genuine legacy "
            .. "without traversing nested options in native checks",
        function()
            for _, control in ipairs({
                { schema1 = true },
                { options = { extension = { safe = "legacy" } } },
                { options = setmetatable({}, {}) },
            }) do
                if getmetatable(control.options) then
                    -- Existing legacy Core.Copy rejects metatables. Native qualification
                    -- must decline safely, not bless them or recurse through them.
                    local ui, _, _, _, _, _ = newview(0)
                    ui.options = control.options
                    ui:ScrollTo(1)
                    check(not ui:ActionsReady() or ui.viewport.kind == "Frame")
                else
                    local ui, _, _, _, _, _ = newview(control.schema1 and 1 or 13, control)
                    eq(ui.viewport.kind, "Frame")
                    eq(#ui.widgets, 12)
                    if control.schema1 then
                        eq(ui.completed, nil, "schema1 uses original direct legacy path")
                    else
                        check(
                            not private(ui.Render, "native").capabilityRetired,
                            "unsupported options are not a broken API"
                        )
                        -- Legacy matches compares its copied option values by identity.
                        -- Nested extension options may therefore retain/reject a build;
                        -- native decline must NOT weaken that inherited source guard.
                        check(ui.completed or ui.presentation, "legacy result remains explicit")
                    end
                end
            end
            local options = {}
            for i = 1, 17 do
                options["extra" .. i] = i
            end
            local ui, _, _, _, _, _ = newview(13, { options = options })
            eq(ui.viewport.kind, "Frame")
            check(ui.completed and not ui.retained)
        end
    )
    case("U16c all six required method identities are qualified before movement", function()
        for _, key in ipairs({
            "SetScrollChild",
            "GetScrollChild",
            "SetVerticalScroll",
            "GetVerticalScroll",
            "GetVerticalScrollRange",
            "UpdateScrollChildRect",
        }) do
            local ui, _, _, _, _, _ = newview(48)
            local old = ui.viewport[key]
            ui.viewport[key] = function(...)
                return old(...)
            end
            wheel(ui)
            frame(ui)
            eq(ui.viewport.kind, "Frame", key .. " replacement retires native")
        end
    end)
    case("U16c delayed current ACK is accepted while fractional nonfinite and external offsets fail closed", function()
        do
            local ui, e, _, _, _, _ = newview(48)
            e.nativeControl.delay = true
            wheel(ui)
            frame(ui)
            eq(ui.offset, 3)
            eq(ui.viewport.kind, "ScrollFrame")
            local q = e.nativeControl.queue or {}
            e.nativeControl.delay = false
            for _, event in ipairs(q) do
                event[1](unpack(event, 2))
            end
            eq(ui.viewport.kind, "ScrollFrame", "exact current delayed ACK")
        end
        for _, v in ipairs({ 0.5, 0 / 0, math.huge, 28 }) do
            local ui, _, _, _, _, _ = newview(48)
            ui.viewport.vertical = v
            ui.viewport.scripts.OnVerticalScroll(ui.viewport, v)
            eq(ui.viewport.kind, "Frame", "unowned native offset cannot expose partial/wrong rows")
        end
    end)
    case(
        "U16c source context freshness revision options GUID and token drift are data "
            .. "rejection not API retirement",
        function()
            for _, mode in ipairs({
                "serial",
                "revision",
                "fresh",
                "store",
                "options",
                "guid",
                "token",
                "row",
                "roster",
                "binding",
            }) do
                local ui, _, c, _, _, ns = newview(48)
                local n = private(ui.Render, "native")
                local w = ui.widgets[1]
                if mode == "serial" then
                    c.serial = c.serial + 1
                elseif mode == "revision" then
                    c.revision = c.revision + 1
                elseif mode == "fresh" then
                    c.fresh = {}
                elseif mode == "store" or mode == "token" then
                    local r = w.row
                    check(
                        ns.Storage.Apply(c.db, { guid = r.guid, name = r.name, realm = r.realm }, {
                            skillLineID = r.id,
                            parentID = ns.Data.expansions[r.id].parentID,
                            profession = r.professionFamily,
                            expansionID = 11,
                        }, { unspent = ns.Core.Observation("observed", 7, 201, "drift") }, 201, "fixture")
                    )
                elseif mode == "options" then
                    ui.options.attention = "Moxie"
                elseif mode == "guid" then
                    ui.options.currentPlayerGUID = "different"
                elseif mode == "row" then
                    w.row.guid = "different"
                elseif mode == "roster" then
                    ui.widgets[1] = ui.widgets[2]
                else
                    w.nativeSlot.generation = w.nativeSlot.generation + 1
                end
                ui:ScrollTo(3)
                frame(ui)
                check(not n.disabled, "ordinary data drift is not capability failure " .. mode)
                check(ui.retained or not ui.completed, "unsafe data cannot publish " .. mode)
                eq(ui.offset, 0, "rejected destination " .. mode)
            end
        end
    )
    case("U16c full selected-source audits reject compact and catalogue corruption with UNCHANGED tokens", function()
        for _, mode in ipairs({ "record", "catalogue", "raw" }) do
            local ui, _, c, _, root, ns = newview(48)
            local row = ui.rows[1]
            local token = ns.Storage.Token(c.db, row.guid, row.id)
            local g = root.characters[row.guid].professions[row.id].active
            if mode == "record" then
                g.fields.skill.last.value.skillLevel = -1
            else
                local found
                for k, f in pairs(g.fields) do
                    if k:match("^tree:") then
                        local cat = root.catalogs[f.last.value.catalog]
                        if mode == "catalogue" then
                            cat.definition.paths[1].capacity = -1
                        else
                            cat.definition.paths[1].unexpected = function() end
                        end
                        found = true
                        break
                    end
                end
                check(found)
            end
            eq(ns.Storage.Token(c.db, row.guid, row.id), token)
            local verify = unchanged(root)
            ui:Render()
            check(ui.retained or not ui.completed)
            for _, w in ipairs(ui.widgets) do
                check(not w.shown or not w.cells[ns.ViewModel.index.Name].currentDot.shown)
                check(not w.shown or not w.cells[ns.ViewModel.index.Concentration].estimate.shown)
            end
            verify()
        end
    end)
    case("U16c nil text normalization remains guarded against throws invalid values and nil-return reentry", function()
        for _, mode in ipairs({ "nil", "throw", "false", "number", "nil-reentry" }) do
            local ui, _, _, _, _, ns, settle = newview(48)
            local w = ui.widgets[1]
            local label = w.cells[ns.ViewModel.index.Tool].label
            local newer
            label.GetText = function()
                if mode == "throw" then
                    error("native FontString fault")
                end
                if mode == "false" then
                    return false
                end
                if mode == "number" then
                    return 1
                end
                if mode == "nil-reentry" then
                    label.GetText = nil
                    ui:Refresh()
                    settle()
                    newer = ui.rows
                end
                return nil
            end
            ui:Refresh()
            if mode == "nil" then
                check(w.cells[ns.ViewModel.index.Name].currentDot.shown)
            elseif mode == "nil-reentry" then
                eq(ui.rows, newer)
            else
                for _, currentWidget in ipairs(ui.widgets) do
                    check(
                        not currentWidget.shown
                            or not currentWidget.cells[ns.ViewModel.index.Concentration].estimate.shown
                    )
                end
            end
        end
    end)
    case("U16c migration combat reparent and painter failures keep unsafe content inert", function()
        for _, mode in ipairs({ "combat", "parent", "painter" }) do
            local ui, e, _, st, _, ns = newview(48)
            if mode == "painter" then
                local pool = private(ui.Render, "native").pool
                for _, slot in ipairs(pool) do
                    slot.widget.cells[ns.ViewModel.index.Name].label.SetText = function()
                        error("painter write fault")
                    end
                end
            else
                if mode == "parent" then
                    local m = getmetatable(e.UIParent).__index
                    m.SetParent = function()
                        error("reparent failure")
                    end
                else
                    st.combat = true
                    ui.viewport.vertical = 0.5 -- real physical drift, not merely a retired finite payload
                    ui.viewport.scripts.OnVerticalScroll(ui.viewport, 0.5)
                end
                ui.viewport.GetScrollChild = function()
                    return nil
                end
            end
            ui:ScrollTo(3)
            frame(ui)
            check(not ui:ActionsReady(), "unsafe content cannot acquire actions " .. mode)
            for _, w in ipairs(ui.widgets) do
                check(not w.shown or not w.cells[ns.ViewModel.index.Name].currentDot.shown)
            end
        end
    end)
    case(
        "U16c actual boundary before and after reentry preserves newer build paint queue and Hide ownership",
        function()
            for _, boundary in ipairs({
                "SetVerticalScroll",
                "GetVerticalScroll",
                "GetVerticalScrollRange",
                "UpdateScrollChildRect",
                "GetScrollChild",
            }) do
                for _, when in ipairs({ "before", "after" }) do
                    for _, mode in ipairs({ "paint", "build", "queue", "source", "Hide" }) do
                        local ui, e, c, _, _, _, settle = newview(48)
                        local fired = false
                        local newerRows, newerCompleted, newerRoster
                        e.nativeControl[when] = function(_, method)
                            if fired or method ~= boundary then
                                return
                            end
                            fired = true
                            if mode == "paint" then
                                ui:Render()
                            elseif mode == "build" then
                                ui:Refresh()
                                settle()
                            elseif mode == "queue" then
                                ui:QueueScroll(9)
                            elseif mode == "source" then
                                c.serial = c.serial + 1
                            else
                                ui.frame:Hide()
                            end
                            newerRows, newerCompleted, newerRoster = ui.rows, ui.completed, ui.widgets
                        end
                        wheel(ui)
                        frame(ui)
                        e.nativeControl[when] = nil
                        check(fired)
                        eq(ui.rows, newerRows)
                        eq(ui.completed, newerCompleted)
                        if mode == "paint" or mode == "build" then
                            eq(ui.widgets, newerRoster)
                        end
                        if mode == "queue" then
                            frame(ui)
                            eq(ui.offset, 9)
                        elseif mode == "source" then
                            check(ui.retained)
                            eq(ui.offset, 0)
                        elseif mode == "Hide" then
                            check(not ui.frame.shown)
                            eq(ui.offset, 0)
                        end
                    end
                end
            end
        end
    )
    case("U16c exact shared surface remains correct after marked selection unknown stale and archived reads", function()
        local ui, _, c, _, _, ns, settle = newview(8)
        local legacy, _, lc, _, _, lns, lsettle = newview(8, {}, true)
        ui.widgets[1].cells[ns.ViewModel.index.Name].scripts.OnMouseDown(nil, "LeftButton")
        legacy.widgets[1].cells[lns.ViewModel.index.Name].scripts.OnMouseDown(nil, "LeftButton")
        equivalent(surface(ui), surface(legacy))
        for _, pair in ipairs({ { ui, c, ns, settle }, { legacy, lc, lns, lsettle } }) do
            local view, col, mod, finish = unpack(pair)
            local r = view.rows[1]
            local meta = mod.Data.expansions[r.id]
            check(
                mod.Storage.Apply(
                    col.db,
                    { guid = r.guid, name = r.name, realm = r.realm },
                    { skillLineID = r.id, parentID = meta.parentID, profession = r.professionFamily, expansionID = 11 },
                    { concentration = mod.Core.Observation("error", nil, 201, "failed attempt") },
                    201,
                    "fixture"
                )
            )
            view:Refresh()
            finish()
        end
        equivalent(surface(ui), surface(legacy))
        local first = ui.rows[1]
        check(ns.Storage.Archive(c.db, first.guid, first.id, 202, "archive fixture"))
        check(lns.Storage.Archive(lc.db, first.guid, first.id, 202, "archive fixture"))
        ui.options.archived = true
        legacy.options.archived = true
        ui:Refresh()
        settle()
        legacy:Refresh()
        lsettle()
        eq(#ui.rows, 1)
        check(ui.rows[1].archived)
        equivalent(surface(ui), surface(legacy))
        for _, w in ipairs(ui.widgets) do
            eq(
                w.cells[ns.ViewModel.index.Name].currentDot.shown,
                w.row.guid == ui.options.currentPlayerGUID,
                "ready archived marker is GUID identity, not freshness (legacy rule)"
            )
            check(not w.cells[ns.ViewModel.index.Concentration].estimate.shown)
        end
        local _ = private(ui.Render, "native")
        for _, w in ipairs(ui.widgets) do
            check(not w.nativeSlot.paint.dot, "archive cannot lend an active-generation dot")
        end
    end)
    case("U16c normal native item hover Shift diagnostics tree hover and status path are source-owned", function()
        local ui, e, c, _, root, ns = newview(8)
        local verify = unchanged({ root, c.fresh, ui.rows })
        local cell = ui.widgets[1].cells[ns.ViewModel.index.Tool]
        e.IsShiftKeyDown = function()
            return false
        end
        cell.scripts.OnEnter(cell)
        check(e.GameTooltip.shown)
        check(e.GameTooltip.link)
        local normal = #e.GameTooltip.lines
        e.IsShiftKeyDown = function()
            return true
        end
        cell.scripts.OnEnter(cell)
        check(#e.GameTooltip.lines > normal, "Shift addon detail")
        local tree = ui.widgets[1].bars[1]
        e.IsShiftKeyDown = function()
            return false
        end
        tree.scripts.OnEnter(tree)
        check(e.GameTooltip.shown)
        check(#e.GameTooltip.lines > 0)
        e.IsShiftKeyDown = function()
            return true
        end
        ui.statusArea.scripts.OnEnter(ui.statusArea)
        local lines = e.GameTooltip.lines
        eq(lines[#lines - 1], "Scroll path: native recycled viewport")
        check(lines[#lines]:find("Loaded dashboard build:", 1, true))
        verify()
    end)
    case("U16c no-op mileage LRU bounds clipping and steady allocation remain account independent", function()
        for _, count in ipairs({ 48, 96 }) do
            local ui, e, c, _, root, ns = newview(count)
            local pool = private(ui.Render, "native").pool
            eq(#pool, 16)
            local originals = {}
            for _, slot in ipairs(pool) do
                originals[slot.widget] = true
            end
            local token = {}
            for _, r in ipairs(ui.rows) do
                token[r] = ns.Storage.Token(c.db, r.guid, r.id)
            end
            local verify = unchanged({ root, c.fresh, ui.rows })
            local noop = measured(ui, e, c, ns, function()
                for _ = 1, 1000 do
                    ui:ScrollTo(ui.offset)
                end
            end)
            eq(noop.widget, 0)
            eq(noop.Check, 0)
            eq(noop.Token, 0)
            eq(noop.Clock, 0)
            for i = 1, 50 do
                ui:ScrollTo((i * 7) % (count - 11))
                frame(ui)
                for _, w in ipairs(ui.widgets) do
                    check(originals[w])
                    check(clipped(ui, w))
                    eq(w.row, ui.rows[ui.offset + _])
                end
            end
            eq(#pool, 16)
            check(ui.viewport.child.height <= 448)
            for r, t in pairs(token) do
                eq(ns.Storage.Token(c.db, r.guid, r.id), t)
            end
            verify()
        end
    end)
    case("U16c inherited capabilities work and inherited method replacement retires safely", function()
        local ui, _, _, _, _, _ = newview(48, { inherited = true })
        eq(ui.viewport.kind, "ScrollFrame")
        wheel(ui)
        frame(ui)
        eq(ui.offset, 3)
        local m = getmetatable(ui.viewport).__index
        local old = m.GetVerticalScroll
        m.GetVerticalScroll = function(...)
            return old(...)
        end
        wheel(ui)
        frame(ui)
        eq(ui.viewport.kind, "Frame")
    end)
    case("U16c setup exceptions before and after every six-method native side effect choose legacy", function()
        for _, when in ipairs({ "before", "after" }) do
            for _, key in ipairs({
                "SetScrollChild",
                "GetScrollChild",
                "SetVerticalScroll",
                "GetVerticalScroll",
                "GetVerticalScrollRange",
                "UpdateScrollChildRect",
            }) do
                local control = {}
                control[when] = function(_, method)
                    if method == key then
                        error("setup " .. when .. key)
                    end
                end
                local ui, _, _, _, _, _ = newview(1, control)
                eq(ui.viewport.kind, "Frame")
                check(ui.completed and not ui.retained)
            end
        end
    end)
    case(
        "U16c self-only opaque Render return and throw cannot poison newer native "
            .. "records queue or next physical restoration",
        function()
            for _, throws in ipairs({ false, true }) do
                local ui, _, _, _, _, _, settle = newview(48)
                local production = ui.Render
                local fired = false
                local rows, completed, roster, victim
                ui.Render = function(self)
                    check(self == ui)
                    if fired then
                        return production(self)
                    end
                    fired = true
                    self.Render = production
                    self:Refresh()
                    settle()
                    rows, completed, roster = self.rows, self.completed, self.widgets
                    victim = self.widgets[1]
                    victim:Hide()
                    self:QueueScroll(3)
                    if throws then
                        error("opaque old continuation")
                    end
                    return true
                end
                local ok = pcall(ui.Refresh, ui)
                eq(ok, not throws, "transparent public error behavior")
                check(fired)
                eq(ui.rows, rows)
                eq(ui.completed, completed)
                eq(ui.widgets, roster)
                frame(ui)
                eq(ui.offset, 3)
                for _, w in ipairs(ui.widgets) do
                    check(w.shown)
                    check(clipped(ui, w))
                end
            end
        end
    )
    case("U16c old tooltip Hide after newer native publication cannot dismiss newer owned hover", function()
        local ui, e, _, _, _, ns = newview(48)
        local old = ui.widgets[1].cells[ns.ViewModel.index.Tool]
        old.scripts.OnEnter(old)
        local fired = false
        local newer
        e.GameTooltip.hook = function(_, key)
            if fired or key ~= "Hide" then
                return
            end
            fired = true
            check(ui:Render())
            newer = ui.widgets[1].cells[ns.ViewModel.index.Tool]
            newer.scripts.OnEnter(newer)
            check(e.GameTooltip.shown)
        end
        wheel(ui)
        frame(ui)
        e.GameTooltip.hook = nil
        check(fired)
        check(e.GameTooltip.shown, "older physical Hide must not strand newer hover")
        old.scripts.OnLeave(old)
        if old ~= newer then
            check(e.GameTooltip.shown)
        end
    end)
    case(
        "U16c F3 retired offset and range ACKs from multiple geometries cannot retire healthy current publication",
        function()
            local ui, e, _, _, _, _ = newview(48)
            local sf = ui.viewport
            e.nativeControl.delay = true
            ui:ScrollTo(3)
            frame(ui)
            eq(sf.vertical, 84)
            ui:ScrollTo(6)
            frame(ui)
            eq(sf.vertical, 56)
            local rows, completed, roster, status = ui.rows, ui.completed, ui.widgets, ui.reason.text
            local callbacks = e.nativeControl.queue
            check(#callbacks >= 2)
            e.nativeControl.delay = false
            for _, event in ipairs(callbacks) do
                event[1](unpack(event, 2))
            end
            sf.scripts.OnScrollRangeChanged(sf, 0, 28) -- retired finite range payload, actual range remains112
            eq(ui.viewport, sf, "old ACK must not trigger lifetime fallback")
            eq(ui.rows, rows)
            eq(ui.completed, completed)
            eq(ui.widgets, roster)
            eq(ui.reason.text, status)
            ui:ScrollTo(9)
            frame(ui)
            eq(ui.offset, 9)
        end
    )
    case("U16c F3 real drift is rejected even when callback payload claims expected geometry", function()
        for _, mode in ipairs({ "offset", "range", "fractional", "nan" }) do
            local ui, e, _, _, _, _ = newview(48)
            local sf = ui.viewport
            if mode == "range" then
                e.nativeControl.range = 140
            elseif mode == "fractional" then
                sf.vertical = 0.5
            elseif mode == "nan" then
                e.nativeControl.offset = 0 / 0
            else
                sf.vertical = 28
            end
            sf.scripts.OnVerticalScroll(sf, 0) -- plausible payload must not certify changed physical state
            eq(ui.viewport.kind, "Frame", "real readback drift " .. mode)
        end
    end)
    case("U16c F3 exact owned intermediate ACK need not equal the future committed offset", function()
        local ui, e, _, _, _, _ = newview(48)
        local sf = ui.viewport
        local fired = false
        e.nativeControl.before = function(_, method)
            if fired or method ~= "SetVerticalScroll" then
                return
            end
            fired = true
            sf.scripts.OnVerticalScroll(sf, 42) -- finite intermediate hint, not a committed partial row
        end
        ui:ScrollTo(3)
        frame(ui)
        e.nativeControl.before = nil
        check(fired)
        eq(ui.viewport, sf)
        eq(ui.offset, 3)
        eq(sf.vertical, 84)
        for _, w in ipairs(ui.widgets) do
            check(clipped(ui, w))
        end
    end)
    local function effective(widget)
        local visited = {}
        while widget do
            check(not visited[widget], "acyclic mock ancestry")
            visited[widget] = true
            if not widget.shown then
                return false
            end
            widget = widget.parent
        end
        return true
    end
    for _, target in ipairs({ "canvas", "viewport", "slot" }) do
        for _, timing in ipairs({ "before", "after" }) do
            case(
                "U16c F4 " .. target .. " Hide " .. timing .. " failure contains ALL original physical rows",
                function()
                    local ui, _, _, _, _, _ = newview(48)
                    local n = private(ui.Render, "native")
                    local originals = {}
                    local attempts = 0
                    for _, slot in ipairs(n.pool) do
                        originals[#originals + 1] = slot.widget
                    end
                    local victim = target == "canvas" and n.canvas
                        or target == "viewport" and n.viewport
                        or n.pool[4].widget
                    local old = victim.Hide
                    victim.Hide = function(w)
                        if timing == "before" then
                            error("before " .. target .. " Hide")
                        end
                        old(w)
                        error("after " .. target .. " Hide")
                    end
                    if target == "viewport" then
                        n.canvas.Hide = function() end
                    end -- cannot rely on a successful no-op Hide
                    for i, slot in ipairs(n.pool) do
                        local prior = slot.widget.Hide
                        slot.widget.Hide = function(w)
                            attempts = attempts + 1
                            if target == "slot" and i <= 3 then
                                return
                            end -- partially reparented rows stay shown
                            return prior(w)
                        end
                    end
                    n.viewport.GetScrollChild = function()
                        return nil
                    end -- genuine capability failure starts migration
                    ui:ScrollTo(3)
                    frame(ui)
                    check(not ui:ActionsReady())
                    check(n.unsafe, "not false migration success")
                    for _, w in ipairs(originals) do
                        check(not effective(w), "retained physical row is effectively hidden")
                    end
                    check(attempts >= #originals, "one Hide error must not prevent attempts on remaining original pool")
                end
            )
        end
    end
    case("U16c F4 failed alternative ancestors use guarded Dashboard Hide as last resort", function()
        local ui, _, _, _, _, _ = newview(48)
        local n = private(ui.Render, "native")
        local originals = {}
        local hiddenDashboard = 0
        for _, slot in ipairs(n.pool) do
            originals[#originals + 1] = slot.widget
        end
        for i = 1, 3 do
            n.pool[i].widget.Hide = function() end
        end
        n.pool[4].widget.Hide = function()
            error("partly reparented migration fails")
        end
        local w = n.pool[1].widget
        local setParent = w.SetParent
        w.SetParent = function(row, parent)
            setParent(row, parent)
            parent.Hide = function()
                error("new fallback parent Hide fails before side effect")
            end
        end
        local hide = ui.frame.Hide
        ui.frame.Hide = function(dashboardFrame)
            hiddenDashboard = hiddenDashboard + 1
            return hide(dashboardFrame)
        end
        n.viewport.GetScrollChild = function()
            return nil
        end
        ui:ScrollTo(3)
        frame(ui)
        check(hiddenDashboard > 0, "last ancestor containment is actually exercised")
        check(not ui.frame.shown and not ui:ActionsReady())
        check(n.unsafe)
        check(ui:DisplayStatus():find("viewport unavailable", 1, true), "explicit unavailable status")
        for _, row in ipairs(originals) do
            check(not effective(row), "all original frames are contained, including reparented rows")
        end
        eq(#ui.widgets, 12, "pool/roster ownership retained, never vacuously emptied")
    end)
    case("U16c F4 retired containment cannot discard a newer publication or its queued target", function()
        local ui, _, _, _, _, _, settle = newview(48)
        local n = private(ui.Render, "native")
        local fired = false
        local rows, completed, roster, status
        n.canvas.Hide = function()
            if not fired then
                fired = true
                ui:Refresh()
                settle()
                rows, completed, roster, status = ui.rows, ui.completed, ui.widgets, ui.reason.text
                ui:QueueScroll(9)
            end
            error("retired containment before side effect")
        end
        n.viewport.GetScrollChild = function()
            return nil
        end
        ui:ScrollTo(3)
        frame(ui)
        check(fired)
        eq(ui.rows, rows)
        eq(ui.completed, completed)
        eq(ui.widgets, roster)
        eq(ui.reason.text, status)
        frame(ui)
        eq(ui.offset, 9, "newer queue is not discarded by old cleanup")
    end)
    case("U16c F4 alternative containment stops at newer-owner reentry and preserves its explicit Hide", function()
        local ui, _, _, _, _, _, settle = newview(48)
        local n = private(ui.Render, "native")
        local originals = {}
        for _, slot in ipairs(n.pool) do
            originals[#originals + 1] = slot.widget
        end
        n.canvas.Hide = function()
            error("initial and alternative canvas Hide fail")
        end
        local fired = false
        local rows, completed, roster, status
        n.viewport.Hide = function()
            if not fired then
                fired = true
                ui:Refresh()
                settle()
                ui.frame:Hide()
                rows, completed, roster, status = ui.rows, ui.completed, ui.widgets, ui.reason.text
            end
            error("old alternative Hide resumes after newer owner")
        end
        n.viewport.GetScrollChild = function()
            return nil
        end
        ui:ScrollTo(3)
        frame(ui)
        check(fired)
        eq(ui.rows, rows)
        eq(ui.completed, completed)
        eq(ui.widgets, roster)
        eq(ui.reason.text, status)
        for _, row in ipairs(originals) do
            check(not effective(row), "newer explicit ancestor Hide remains authoritative")
        end
    end)
    local function positiveLetterOracle(omit)
        local ui, _, _, _, _, ns = newview(13, { professions = true, positiveLetters = true, omitNativeLetters = omit })
        local legacy = newview(13, { professions = true, positiveLetters = true }, true)
        local crafting, gathering = false, false
        for _, w in ipairs(ui.widgets) do
            local r = w.row
            local expected = r.gear.tool.toolLetter
            if expected then
                local cell = w.cells[ns.ViewModel.index.Tool]
                eq(cell.statLetter.text, expected, "positive intrinsic Tool letter")
                check(
                    cell.statLetter.shown and cell.statBacking.shown,
                    "positive letter and backing physically visible"
                )
                if r.id == 2912 or r.id == 2916 or r.id == 2917 then
                    gathering = true
                else
                    crafting = true
                end
            end
        end
        check(crafting and gathering, "positive crafting AND gathering sources covered")
        equivalent(surface(ui), surface(legacy))
    end
    case(
        "U16c F5 positive crafting and gathering intrinsic letters match complete same-epoch legacy surface",
        function()
            positiveLetterOracle(false)
        end
    )
    case("U16c F5 positive-letter oracle rejects native-only omission sensitivity mutation", function()
        local ok, why = pcall(positiveLetterOracle, true)
        check(not ok, "native-only omitted positive letters MUST be rejected")
        check(
            tostring(why):find("positive intrinsic Tool letter", 1, true),
            "sensitivity fails on actual positive appearance"
        )
        print("U16c F5 sensitivity RED expected: " .. tostring(why))
    end)
    case(
        "U16c F5 SAME positive physical Tool slot clears its letter on real unknown "
            .. "empty and explicit N/A recycling",
        function()
            for _, mode in ipairs({ "unknown", "empty", "not_applicable" }) do
                local ui, _, _, _, _, ns = newview(48, { positiveLetters = true, recycleLetter = mode })
                local w = ui.widgets[1]
                local original, generation = w.row, w.nativeSlot.generation
                local cell = w.cells[ns.ViewModel.index.Tool]
                eq(cell.statLetter.text, "R")
                check(cell.statLetter.shown)
                local recycled = false
                for target = 12, 36, 12 do
                    ui:ScrollTo(target)
                    frame(ui)
                    if
                        w.row ~= original
                        and w.row
                        and w.row.gear.tool.toolLetter == nil
                        and w.nativeSlot.generation > generation
                    then
                        recycled = true
                        eq(cell.statLetter.text, "", "old positive letter cleared from SAME physical frame")
                        check(not cell.statLetter.shown and not cell.statBacking.shown)
                        break
                    end
                end
                check(recycled, "actual positive-frame recycling into " .. mode)
            end
        end
    )
    case("U16c R1 LAST publication validation adopts newest compatible input without recursive drain", function()
        local ui, _, _, _, _, ns = newview(48)
        local rangeWritten = false
        local checks = 0
        local fired = false
        ui.rowRange.hook = function(_, key)
            if key == "SetText" then
                rangeWritten = true
            end
        end
        withHook(ns.Storage, "Check", function(old)
            return function(...)
                if rangeWritten and not fired then
                    checks = checks + 1
                    if checks == 1 then
                        fired = true
                        ui:QueueScroll(9)
                    end
                end
                return old(...)
            end
        end, function()
            ui:QueueScroll(3)
            frame(ui)
        end)
        ui.rowRange.hook = nil
        check(fired and checks == 1, "actual LASTguard after final IsShown/combat validation is exercised")
        eq(ui.offset, 3, "one committed movement this callback")
        frame(ui)
        eq(ui.offset, 9, "input from LASTpublication guard commits NEXT callback")
    end)
    for _, place in ipairs({ "canvas", "viewport", "slot", "alternative" }) do
        for _, throws in ipairs({ false, true }) do
            case(
                "U16c R2 "
                    .. place
                    .. " resumed Hide after NEWpublication "
                    .. tostring(throws)
                    .. " is physically repaired on real next move",
                function()
                    local ui, e, c, _, root, ns, settle = newview(48)
                    local n = private(ui.Render, "native")
                    local originals = {}
                    for _, slot in ipairs(n.pool) do
                        originals[#originals + 1] = slot.widget
                    end
                    local victim = place == "slot" and n.pool[4].widget or place == "canvas" and n.canvas or n.viewport
                    local method = place == "slot" and "SetParent" or "Hide"
                    if place == "alternative" then
                        n.canvas.Hide = function()
                            error("force alternative containment")
                        end
                    end
                    local old = victim[method]
                    local fired = false
                    local rows, completed, context, selection, status, presentation
                    victim[method] = function(w, ...)
                        if not fired then
                            fired = true
                            ui:Refresh()
                            settle()
                            rows, completed, context = ui.rows, ui.completed, ui.completed.context
                            selection = ui.rows[2]
                            ui.selected = selection
                            c.reason = "new publication raw status"
                            presentation = "new publication presentation"
                            ui.presentation = presentation
                            ui.reason:SetText("new publication visible status")
                            status = ui.reason.text
                            ui:QueueScroll(9)
                        end
                        local result = old(w, ...)
                        -- Only the retired invocation resumes/faults; repair uses the normal method.
                        victim[method] = old
                        if throws then
                            error("old migration resumes effect AFTER new publication")
                        end
                        return result
                    end
                    n.viewport.GetScrollChild = function()
                        return nil
                    end
                    ui:ScrollTo(3)
                    frame(ui)
                    check(fired)
                    eq(ui.rows, rows)
                    eq(ui.completed, completed)
                    eq(ui.completed.context, context)
                    eq(ui.selected, selection)
                    eq(ui.reason.text, status)
                    eq(ui.presentation, presentation)
                    local falseReady = false
                    if ui:ActionsReady() then
                        local cell = ui.widgets[1].cells[ns.ViewModel.index.Tool]
                        cell.scripts.OnEnter(cell)
                        falseReady = not e.GameTooltip.shown
                    else
                        check(
                            ui:DisplayStatus():find("viewport unavailable", 1, true),
                            "deferred view must be explicit, not false ready"
                        )
                    end
                    local verify = unchanged({ root, c.fresh, ui.rows })
                    local builds = 0
                    withHook(ns.ViewModel, "NewBuildJob", function(fn)
                        return function(...)
                            builds = builds + 1
                            return fn(...)
                        end
                    end, function()
                        -- Consume the exact newer queued request; real movement must repair physical ownership.
                        frame(ui)
                    end)
                    eq(ui.offset, 9)
                    eq(builds, 0, "physical recovery never rebuilds account/collector data")
                    eq(ui.rows, rows)
                    eq(ui.completed, completed)
                    eq(ui.completed.context, context)
                    eq(ui.selected, selection)
                    eq(ui.reason.text, status)
                    eq(ui.presentation, presentation)
                    eq(ui.viewport.kind, "Frame", "regular fallback ancestor established")
                    check(not falseReady, "previous ready-looking publication must not reject its owned hover")
                    check(ui:ActionsReady(), "current publication becomes usable after physical reconciliation")
                    local visible = {}
                    for i, w in ipairs(ui.widgets) do
                        visible[w] = true
                        check(effective(w), "current row and every ancestor are effectively visible")
                        eq(w.row, rows[ui.offset + i])
                        check(w.nativeSlot.legacy, "legacy physical membership established")
                    end
                    for _, w in ipairs(originals) do
                        if not visible[w] then
                            check(not effective(w), "unused pool frames stay inert")
                        end
                    end
                    local cell = ui.widgets[1].cells[ns.ViewModel.index.Tool]
                    cell.scripts.OnEnter(cell)
                    check(e.GameTooltip.shown and e.GameTooltip.link, "owned native item hover restored")
                    local name = ui.widgets[1].cells[ns.ViewModel.index.Name]
                    name.scripts.OnMouseDown(name, "LeftButton")
                    eq(ui.selected, ui.widgets[1].row, "selection is functional, not just identities")
                    verify()
                end
            )
        end
    end
    case(
        "U16c R1 LAST publication validation rejects incompatible input and cannot "
            .. "inherit across a new publication",
        function()
            for _, mode in ipairs({ "serial", "fresh", "guid", "publication" }) do
                local ui, _, c, _, _, ns, settle = newview(48)
                local rangeWritten = false
                local checks = 0
                local fired = false
                local newerRows, newerCompleted
                ui.rowRange.hook = function(_, key)
                    if key == "SetText" then
                        rangeWritten = true
                    end
                end
                withHook(ns.Storage, "Check", function(old)
                    return function(...)
                        if rangeWritten and not fired then
                            checks = checks + 1
                            if checks == 1 then
                                fired = true
                                ui:QueueScroll(9)
                                if mode == "serial" then
                                    c.serial = c.serial + 1
                                elseif mode == "fresh" then
                                    c.fresh = {}
                                elseif mode == "guid" then
                                    ui.options.currentPlayerGUID = "different"
                                else
                                    ui:Refresh()
                                    settle()
                                    newerRows, newerCompleted = ui.rows, ui.completed
                                end
                            end
                        end
                        return old(...)
                    end
                end, function()
                    ui:QueueScroll(3)
                    frame(ui)
                end)
                ui.rowRange.hook = nil
                check(fired and checks == 1)
                frame(ui)
                check(ui.offset ~= 9, "incompatible9 never inherits " .. mode)
                if newerRows then
                    eq(ui.rows, newerRows)
                    eq(ui.completed, newerCompleted)
                end
            end
        end
    )
    local function deferredRepair()
        local ui, e, c, st, root, ns, settle = newview(48)
        local n = private(ui.Render, "native")
        local hide = n.canvas.Hide
        local fired = false
        n.canvas.Hide = function(w)
            if not fired then
                fired = true
                ui:Refresh()
                settle()
                ui:QueueScroll(9)
            end
            local result = hide(w)
            n.canvas.Hide = hide
            return result
        end
        n.viewport.GetScrollChild = function()
            return nil
        end
        ui:ScrollTo(3)
        frame(ui)
        check(fired and not ui:ActionsReady(), "reentry defers and gates physical repair")
        return ui, e, c, st, root, ns, n
    end
    case(
        "U16c R2 combat defer preserves source selection status and exact compatible queue until bounded recovery",
        function()
            local ui, e, _, st, _, _, n = deferredRepair()
            local rows, completed, context, status = ui.rows, ui.completed, ui.completed.context, ui.reason.text
            local selected = rows[2]
            ui.selected = selected
            local creates = 0
            local create = e.CreateFrame
            e.CreateFrame = function(...)
                creates = creates + 1
                return create(...)
            end
            st.combat = true
            frame(ui)
            frame(ui)
            eq(ui.offset, 0)
            check(not ui:ActionsReady())
            check(ui:DisplayStatus():find("viewport unavailable", 1, true))
            eq(ui.rows, rows)
            eq(ui.completed, completed)
            eq(ui.selected, selected)
            eq(ui.reason.text, status)
            st.combat = false
            frame(ui)
            eq(ui.offset, 9)
            check(ui:ActionsReady())
            eq(ui.rows, rows)
            eq(ui.completed, completed)
            eq(ui.completed.context, context)
            eq(ui.selected, selected)
            eq(ui.reason.text, status)
            eq(#n.pool, 16)
            eq(creates, 1, "exactly ONEregular fallback ancestor, never a second pool")
            local viewport = n.fallbackViewport
            ui:Render()
            eq(creates, 1, "future rendering reuses the same ancestor/pool")
            eq(n.fallbackViewport, viewport)
        end
    )
    case(
        "U16c R2 latest compatible input during physical repair is rebased only after "
            .. "LASTguard and waits a callback",
        function()
            local ui, _, _, _, _, ns, _ = deferredRepair()
            local fired = false
            local rangeWritten = false
            local finalShown = false
            local checks = 0
            ui.rowRange.hook = function(_, key)
                if key == "SetText" then
                    rangeWritten = true
                end
            end
            ui.frame.hook = function(_, key)
                if rangeWritten and key == "IsShown" then
                    finalShown = true
                end
            end
            withHook(ns.Storage, "Check", function(old)
                return function(...)
                    if finalShown and not fired then
                        checks = checks + 1
                        -- Disabled-mode recovery's three final nativeGuard calls each
                        -- perform one Check (unlike the active movement's six checks).
                        if checks == 3 then
                            fired = true
                            ui:QueueScroll(12)
                        end
                    end
                    return old(...)
                end
            end, function()
                frame(ui)
            end)
            ui.rowRange.hook = nil
            ui.frame.hook = nil
            check(fired and checks == 3, "LASTphysical-repair publication guard exercised")
            eq(ui.offset, 9, "one physical recovery commit this callback")
            frame(ui)
            eq(ui.offset, 12, "new compatible request survives exact repair rebase")
            check(ui:ActionsReady())
            for _, w in ipairs(ui.widgets) do
                check(effective(w))
            end
        end
    )
    for _, throws in ipairs({ false, true }) do
        case(
            "U16c R2 CURRENTrepair effect resumed after newer publication "
                .. tostring(throws)
                .. " preserves it for next bounded repair",
            function()
                local ui, _, _, _, _, _, n = deferredRepair()
                local function settle()
                    local i = 0
                    while ui.buildJob do
                        i = i + 1
                        check(i < 10000, "bounded build settlement")
                        local d = ui.buildDriver
                        d.scripts.OnUpdate(d, 0.016)
                    end
                end
                local victim = n.pool[4].widget
                local parent = victim.SetParent
                local fired = false
                local rows, completed, context, selected, status
                victim.SetParent = function(w, ...)
                    if not fired then
                        fired = true
                        ui:Refresh()
                        settle()
                        rows, completed, context = ui.rows, ui.completed, ui.completed.context
                        selected = ui.rows[2]
                        ui.selected = selected
                        ui.reason:SetText("newer repair successor status")
                        status = ui.reason.text
                        ui:QueueScroll(12)
                    end
                    local result = parent(w, ...)
                    victim.SetParent = parent
                    if throws then
                        error("old physical repair resumes SetParent after successor publication")
                    end
                    return result
                end
                frame(ui)
                check(fired)
                eq(ui.rows, rows)
                eq(ui.completed, completed)
                eq(ui.completed.context, context)
                eq(ui.selected, selected)
                eq(ui.reason.text, status)
                check(not ui:ActionsReady())
                frame(ui)
                eq(ui.offset, 12)
                check(ui:ActionsReady())
                eq(ui.rows, rows)
                eq(ui.completed, completed)
                eq(ui.selected, selected)
                eq(ui.reason.text, status)
                for _, w in ipairs(ui.widgets) do
                    check(effective(w))
                end
            end
        )
    end
    case("U16c R2 recovery fault stays explicitly unavailable without retiring newer source or selection", function()
        local ui, _, _, _, _, _, n = deferredRepair()
        local rows, completed, context, status = ui.rows, ui.completed, ui.completed.context, ui.reason.text
        local selected = rows[2]
        ui.selected = selected
        local victim = n.pool[4].widget
        local original = victim.SetParent
        victim.SetParent = function(w, ...)
            original(w, ...)
            error("current recovery SetParent fault")
        end
        frame(ui)
        check(not ui:ActionsReady())
        check(ui:DisplayStatus():find("viewport unavailable", 1, true))
        eq(ui.rows, rows)
        eq(ui.completed, completed)
        eq(ui.completed.context, context)
        eq(ui.selected, selected)
        eq(ui.reason.text, status)
        for _, slot in ipairs(n.pool) do
            check(not effective(slot.widget), "independent repair containment covers original pool")
        end
        victim.SetParent = original
        frame(ui)
        eq(ui.offset, 9)
        check(ui:ActionsReady())
    end)
    case("U16c R2 physical reconciliation NEVER reopens a newer explicit Dashboard Hide", function()
        local ui, _, _, _, _, _, settle = newview(48)
        local n = private(ui.Render, "native")
        local old = n.canvas.Hide
        local fired = false
        local rows, completed, status
        n.canvas.Hide = function(w)
            if not fired then
                fired = true
                ui:Refresh()
                settle()
                ui.frame:Hide()
                rows, completed, status = ui.rows, ui.completed, ui.reason.text
            end
            old(w)
            error("retired old Hide after explicit user Hide")
        end
        n.viewport.GetScrollChild = function()
            return nil
        end
        ui:ScrollTo(3)
        frame(ui)
        ui:QueueScroll(9)
        frame(ui)
        check(fired)
        check(not ui.frame.shown, "hidden Dashboard is not reopened by repair")
        eq(ui.rows, rows)
        eq(ui.completed, completed)
        eq(ui.reason.text, status)
        check(not ui:ActionsReady(), "hidden unavailable view cannot advertise readiness")
    end)
    local function dashboardSurface(ui, e)
        local roles = { [e.UIParent] = "UIParent" }
        local objects = {
            frame = ui.frame,
            viewport = ui.viewport,
            scrollbar = ui.scrollbar,
            thumb = ui.scrollThumb,
            rowRange = ui.rowRange,
            selectionArea = ui.selectionArea,
            selection = ui.selection,
            empty = ui.empty,
            statusArea = ui.statusArea,
            reason = ui.reason,
        }
        for i, h in ipairs(ui.headers) do
            objects["header" .. i] = h
            objects["direction" .. i] = h.direction
        end
        for i, b in ipairs(ui.footer) do
            objects["footer" .. i] = b
        end
        for name, w in pairs(objects) do
            roles[w] = name
        end
        local function value(v)
            if type(v) ~= "table" then
                return v
            end
            if roles[v] then
                return roles[v]
            end
            check(not v.kind, "all geometry references have an exact semantic identity")
            local out = {}
            for k, a in pairs(v) do
                out[k] = value(a)
            end
            return out
        end
        local out = { visibleRows = ui.visibleRows, selectionFull = ui.selectionFull, offset = ui.offset, objects = {} }
        for name, w in pairs(objects) do
            out.objects[name] = {
                parent = assert(roles[w.parent], "known parent for " .. name),
                shown = w.shown,
                width = w.width,
                height = w.height,
                scale = w.scale,
                points = value(w.points),
                text = w.text,
                value = w.value,
                minimum = w.minimum,
                maximum = w.maximum,
                enabled = value(w.style.SetEnabled),
                step = value(w.style.SetValueStep),
                obeyStep = value(w.style.SetObeyStepOnDrag),
                mouseWheel = value(w.style.EnableMouseWheel),
            }
        end
        return out
    end
    local transitions = {
        { name = "grow6to48", count = 48, before = { profession = "2913" }, after = {}, old = 6, new = 48 },
        { name = "shrink48to6", count = 48, before = {}, after = { profession = "2913" }, old = 48, new = 6 },
        { name = "empty", count = 48, before = {}, after = { character = "NO-MATCH-FIXTURE" }, old = 48, new = 0 },
        { name = "single", count = 48, before = {}, after = { character = "native-1" }, old = 48, new = 1 },
        { name = "twelve", count = 12, before = { character = "native-1" }, after = {}, old = 1, new = 12 },
        { name = "thirteen", count = 13, before = { character = "native-1" }, after = {}, old = 1, new = 13 },
        {
            name = "sort",
            count = 48,
            before = {},
            after = { sortColumn = 2, sortDescending = true }, -- Actual changed sort options.
            old = 48,
            new = 48,
        },
    }
    for _, spec in ipairs(transitions) do
        for _, throws in ipairs({ false, true }) do
            case(
                "U16c R4 COMPLETE current dashboard layout and controls after "
                    .. spec.name
                    .. " throwing="
                    .. tostring(throws),
                function()
                    local ui, e, _, _, _, ns, settle = newview(spec.count, { options = assert(C.Copy(spec.before)) })
                    eq(#ui.rows, spec.old)
                    e.UIParent:SetSize(1000, 560) -- current repair must recompute constrained scale, not old scale
                    local n = private(ui.Render, "native")
                    local hide = n.canvas.Hide
                    local fired = false
                    n.canvas.Hide = function(w)
                        if not fired then
                            fired = true
                            ui.options = assert(ns.Core.Copy(spec.after))
                            ui:Refresh()
                            settle()
                            eq(#ui.rows, spec.new)
                        end
                        local result = hide(w)
                        n.canvas.Hide = hide
                        if throws then
                            error("old retiring Hide resumes after changed current view")
                        end
                        return result
                    end
                    n.viewport.GetScrollChild = function()
                        return nil
                    end
                    -- Actual capability callback, even in <=12/empty views.
                    n.viewport.scripts.OnVerticalScroll(n.viewport, 0)
                    frame(ui) -- physical repair, NOextra Render/click/timer to mask omissions
                    check(fired)
                    check(ui:ActionsReady())
                    eq(#ui.rows, spec.new)
                    -- Identical actual before→after view history in both modes. Legacy
                    -- intentionally retains some HIDDEN geometry; capture it all rather
                    -- than compare a recycled native frame to a pristine legacy frame.
                    local legacy, le, _, _, _, lns, lsettle =
                        newview(spec.count, { options = assert(ns.Core.Copy(spec.before)) }, true)
                    le.UIParent:SetSize(1000, 560)
                    legacy.options = assert(lns.Core.Copy(spec.after))
                    legacy:Refresh()
                    lsettle()
                    equivalent(dashboardSurface(ui, e), dashboardSurface(legacy, le), "FULLdashboard." .. spec.name)
                    equivalent(surface(ui), surface(legacy), "FULLrows." .. spec.name)
                end
            )
        end
    end
    case("U16c R3 repaired visible cache contains EVERY current visible binding and no offscreen lender", function()
        local ui, _, c, _, _, _, _ = deferredRepair()
        frame(ui)
        eq(ui.offset, 9)
        check(ui:ActionsReady())
        local cache = private(ui.Render, "lastPaint")
        check(cache, "successful physical repair must seal visible continuity metadata")
        eq(cache.db, c.db)
        eq(cache.rows, ui.rows)
        eq(cache.completed, ui.completed)
        eq(#cache.entries, #ui.widgets)
        for i, entry in ipairs(cache.entries) do
            eq(entry.widget, ui.widgets[i])
            eq(entry.row, ui.rows[ui.offset + i])
            eq(entry.widget.row, entry.row)
            eq(entry.guid, entry.row.guid)
            eq(entry.id, entry.row.id)
            eq(entry.generation, entry.row.generation)
        end
    end)
    case(
        "U16c R3 repaired cache never certifies archived N/A unknown unsafe-clock or "
            .. "mismatched-provenance estimates",
        function()
            for _, mode in ipairs({ "archive", "N/A", "unknown", "clock", "provenance" }) do
                local ui, _, c, st, _, ns, settle = newview(13, { professions = true, unknown = mode == "unknown" })
                local n = private(ui.Render, "native")
                local hide = n.canvas.Hide
                local fired = false
                local bad
                n.canvas.Hide = function(w)
                    if not fired then
                        fired = true
                        if mode == "archive" then
                            local r = ui.rows[1]
                            check(ns.Storage.Archive(c.db, r.guid, r.id, 202, "fixture archived cache rejection"))
                            ui.options.archived = true
                        elseif mode == "N/A" then
                            ui.options.profession = "2911"
                        elseif mode == "clock" then
                            st.at = 99
                        end
                        ui:Refresh()
                        settle()
                        if mode == "provenance" then
                            for _, r in ipairs(ui.rows) do
                                if r.concentrationValue then
                                    bad = r
                                    r.concentrationState.observedAt = 99
                                    break
                                end
                            end
                            check(bad, "explicit detached-row provenance mismatch fixture")
                        end
                    end
                    local result = hide(w)
                    n.canvas.Hide = hide
                    return result
                end
                n.viewport.GetScrollChild = function()
                    return nil
                end
                n.viewport.scripts.OnVerticalScroll(n.viewport, 0)
                frame(ui)
                check(fired and ui:ActionsReady())
                local cache = private(ui.Render, "lastPaint")
                check(cache, "complete cache required even when entries cannot lend")
                eq(#cache.entries, math.min(12, #ui.rows))
                for _, entry in ipairs(cache.entries) do
                    if mode ~= "provenance" or entry.row == bad then
                        check(not entry.estimate, "no ineligible estimate certificate " .. mode)
                        if mode == "archive" then
                            check(not entry.dot)
                        end
                    end
                end
            end
        end
    )
    case("U16c R3 full repaired candidate stays within24selected Active audits and zero builds", function()
        local ui, _, c, _, root, ns, n = deferredRepair()
        local active, builds = 0, 0
        local verify = unchanged({ root, c.fresh, ui.rows })
        withHook(ns.Storage, "Active", function(fn)
            return function(...)
                active = active + 1
                return fn(...)
            end
        end, function()
            withHook(ns.ViewModel, "NewBuildJob", function(fn)
                return function(...)
                    builds = builds + 1
                    return fn(...)
                end
            end, function()
                frame(ui)
            end)
        end)
        check(ui:ActionsReady())
        eq(active, 24, "entry and final full audits ONLY12selected records each")
        eq(builds, 0)
        verify()
        print(
            "U16c physical repair selectedActive="
                .. active
                .. " builds="
                .. builds
                .. " pool="
                .. #n.pool
                .. " visible="
                .. #ui.widgets
        )
    end)
    case("U16c R4 transparent self-only Layout wrapper consumes guarded private-target adapter", function()
        local ui, e, _, _, _, _, n = deferredRepair()
        local layout = ui.Layout
        local calls = 0
        ui.Layout = function(self)
            calls = calls + 1
            eq(self, ui)
            return layout(self)
        end
        e.UIParent:SetSize(1000, 560)
        frame(ui)
        eq(calls, 1)
        check(ui:ActionsReady())
        eq(ui.viewport, n.fallbackViewport)
        local legacy, le = newview(48, { initialOffset = 9 }, true)
        le.UIParent:SetSize(1000, 560)
        legacy:Render()
        equivalent(dashboardSurface(ui, e), dashboardSurface(legacy, le), "selfOnlyLayout")
    end)
    for _, boundary in ipairs({ "pre-entry", "after-entry", "screen-query" }) do
        for _, throws in ipairs({ false, true }) do
            case(
                "U16c R4 Layout "
                    .. boundary
                    .. " resumed effect throwing="
                    .. tostring(throws)
                    .. " preserves successor and forces complete next repair",
                function()
                    local ui, e, _, _, _, _, _ = deferredRepair()
                    local layout = ui.Layout
                    local fired = false
                    local rows, completed, selected, status
                    local function settle()
                        local i = 0
                        while ui.buildJob do
                            i = i + 1
                            check(i < 10000)
                            ui.buildDriver.scripts.OnUpdate(ui.buildDriver, 0.016)
                        end
                    end
                    local function successor()
                        fired = true
                        ui.options.sortColumn = 2
                        ui.options.sortDescending = true
                        ui:Refresh()
                        settle()
                        rows, completed = ui.rows, ui.completed
                        selected = rows[2]
                        ui.selected = selected
                        ui.reason:SetText("successor Layout status")
                        status = ui.reason.text
                        ui:QueueScroll(12)
                        ui.frame:SetSize(1, 1) -- old entered continuation resumes physical writes
                        if throws then
                            error("old Layout continuation after new publication")
                        end
                    end
                    if boundary == "screen-query" then
                        e.UIParent.hook = function(_, key)
                            if not fired and key == "GetWidth" then
                                successor()
                            end
                        end
                    else
                        ui.Layout = function(self)
                            if not fired and boundary == "pre-entry" then
                                successor()
                            end
                            local result = layout(self)
                            if not fired and boundary == "after-entry" then
                                successor()
                            end
                            return result
                        end
                    end
                    frame(ui)
                    check(fired)
                    eq(ui.rows, rows)
                    eq(ui.completed, completed)
                    eq(ui.selected, selected)
                    eq(ui.reason.text, status)
                    check(not ui:ActionsReady())
                    local cache = private(ui.Render, "lastPaint")
                    check(not cache or cache.completed ~= completed, "failed old repair cannot certify successor paint")
                    frame(ui)
                    eq(ui.offset, 12)
                    check(ui:ActionsReady())
                    eq(ui.rows, rows)
                    eq(ui.completed, completed)
                    eq(ui.selected, selected)
                    eq(ui.reason.text, status)
                    check(ui.frame.width > 1 and ui.frame.height > 1)
                    eq(ui.headers[2].direction.text, "v")
                    cache = private(ui.Render, "lastPaint")
                    eq(cache.completed, completed)
                    eq(#cache.entries, 12)
                    for _, w in ipairs(ui.widgets) do
                        check(effective(w))
                    end
                end
            )
        end
    end
    local function atLastR5(ui, ns, repair, submit, body)
        local expectedCheck = repair and 3 or 1
        local rangeWritten, finalShown, fired = false, false, false
        local checks = 0
        ui.rowRange.hook = function(_, key)
            if key == "SetText" then
                rangeWritten = true
            end
        end
        ui.frame.hook = function(_, key)
            if rangeWritten and key == "IsShown" then
                finalShown = true
            end
        end
        withHook(ns.Storage, "Check", function(fn)
            return function(...)
                if finalShown and not fired then
                    checks = checks + 1
                    if checks == expectedCheck then
                        fired = true
                        submit()
                    end
                end
                return fn(...)
            end
        end, body)
        ui.rowRange.hook = nil
        ui.frame.hook = nil
        check(fired and checks == expectedCheck, "actual LASTpublication validation after final IsShown exercised")
    end
    for _, mode in ipairs({ "direct", "drag", "wheel" }) do
        case("U16c R5 LASTnative " .. mode .. " return to OLDoffset0 survives movement3 until NEXTcallback", function()
            local ui, _, c, _, root, ns = newview(48)
            local verify = unchanged({ root, c.fresh, ui.rows })
            atLastR5(ui, ns, false, function()
                if mode == "direct" then
                    ui:ScrollTo(0)
                elseif mode == "drag" then
                    ui.scrollbar.scripts.OnValueChanged(ui.scrollbar, 0)
                else
                    ui.viewport.scripts.OnMouseWheel(ui.viewport, 1)
                end
            end, function()
                ui:QueueScroll(3)
                frame(ui)
            end)
            eq(ui.offset, 3, "entered transaction commits once, no recursive return movement")
            frame(ui)
            eq(ui.offset, 0, "latest oldoffset input wins NEXTcallback")
            frame(ui)
            eq(ui.offset, 0)
            verify()
        end)
    end
    case("U16c R5 LASTrepair oldoffset0 input survives entered target9 until NEXTcallback", function()
        local ui, _, c, _, root, ns, _ = deferredRepair()
        local verify = unchanged({ root, c.fresh, ui.rows })
        atLastR5(ui, ns, true, function()
            ui.scrollbar.scripts.OnValueChanged(ui.scrollbar, 0)
        end, function()
            frame(ui)
        end)
        eq(ui.offset, 9, "one repair commit, never recursively drained")
        frame(ui)
        eq(ui.offset, 0, "oldoffset0 must survive successful target9 repair")
        check(ui:ActionsReady())
        verify()
    end)
    for _, boundary in ipairs({ "dequeued-source", "pretransaction-visibility" }) do
        case("U16c R5 " .. boundary .. " oldoffset0 input is not idle before native operation entry", function()
            local ui, _, _, _, _, ns = newview(48)
            local n = private(ui.Render, "native")
            local fired = false
            ui:QueueScroll(3)
            local function submit()
                if fired then
                    return
                end
                fired = true
                check(not n.operation, "older input dequeued, but transaction not yet entered")
                ui:QueueScroll(0)
            end
            if boundary == "dequeued-source" then
                withHook(ns.Storage, "Check", function(fn)
                    return function(...)
                        submit()
                        return fn(...)
                    end
                end, function()
                    frame(ui)
                end)
            else
                ui.frame.hook = function(_, key)
                    if key == "IsShown" then
                        submit()
                    end
                end
                frame(ui)
                ui.frame.hook = nil
            end
            check(fired)
            eq(ui.offset, 3, "older dequeued target publishes first")
            frame(ui)
            eq(ui.offset, 0, "new oldoffset request survives pre-entry qualification")
        end)
    end
    case(
        "U16c R5 TRUEidle and ordinary not-yet-dequeued cancellation retain ZEROpaint clock and source work",
        function()
            local ui, e, c, _, _, ns = newview(48)
            local n = private(ui.Render, "native")
            for _, queued in ipairs({ false, true }) do
                if queued then
                    ui:QueueScroll(3)
                    check(n.request)
                end
                local measuredCounts = measured(ui, e, c, ns, function()
                    for _ = 1, 100 do
                        ui:QueueScroll(0)
                        ui:ScrollTo(0)
                        ui.viewport.scripts.OnMouseWheel(ui.viewport, 1)
                    end
                end)
                eq(measuredCounts.widget, 0)
                eq(measuredCounts.Check, 0)
                eq(measuredCounts.Token, 0)
                eq(measuredCounts.Active, 0)
                eq(measuredCounts.Read, 0)
                eq(measuredCounts.Clock, 0)
                eq(measuredCounts.Estimate, 0)
                eq(measuredCounts.Progress, 0)
                eq(measuredCounts.Palette, 0)
                check(not n.request, "only trueidle may cancel ordinary pending input without qualification")
                frame(ui)
                eq(ui.offset, 0)
            end
        end
    )
    for _, repair in ipairs({ false, true }) do
        case(
            "U16c R5 LASTguard oldoffset input cannot inherit incompatible or NEWpublication repair="
                .. tostring(repair),
            function()
                for _, mode in ipairs({ "serial", "fresh", "guid", "publication" }) do
                    local ui, c, ns, _
                    if repair then
                        ui, _, c, _, _, ns = deferredRepair()
                    else
                        ui, _, c, _, _, ns, _ = newview(48)
                    end
                    local rows, completed
                    atLastR5(ui, ns, repair, function()
                        ui:QueueScroll(0)
                        if mode == "serial" then
                            c.serial = c.serial + 1
                        elseif mode == "fresh" then
                            c.fresh = {}
                        elseif mode == "guid" then
                            ui.options.currentPlayerGUID = "different"
                        else
                            ui:Refresh()
                            local ticks = 0
                            while ui.buildJob do
                                ticks = ticks + 1
                                check(ticks < 10000)
                                ui.buildDriver.scripts.OnUpdate(ui.buildDriver, 0.016)
                            end
                            rows, completed = ui.rows, ui.completed
                            ui:QueueScroll(6)
                        end
                    end, function()
                        if not repair then
                            ui:QueueScroll(3)
                        end
                        frame(ui)
                    end)
                    frame(ui)
                    if mode == "publication" then
                        eq(ui.rows, rows)
                        eq(ui.completed, completed)
                        eq(ui.offset, 6, "ONLYsuccessor qualified input commits")
                    else
                        eq(ui.offset, 0, "incompatible old entered transaction cannot publish its destination " .. mode)
                        check(ui.retained or not ui:ActionsReady(), "incompatible source stays unavailable/retained")
                    end
                end
            end
        )
    end
    case("U16c genuinely unknown skill and Concentration keep neutral surface without fabricated zero", function()
        local ui, _, _, _, _, ns = newview(8, { unknown = true })
        local legacy = newview(8, { unknown = true }, true)
        equivalent(surface(ui), surface(legacy))
        for _, w in ipairs(ui.widgets) do
            eq(w.cells[ns.ViewModel.index.Concentration].label.text, "?")
            check(not w.cells[ns.ViewModel.index.Concentration].estimate.shown)
        end
    end)
    return harness.counts()
end
local p, f, n = run()
local function actual()
    local Collection = assert(loadfile("tests/fixtures/collection_continuity.lua"))()
    local Widgets = assert(loadfile("tests/fixtures/viewport_widgets.lua"))()
    local b = Collection.New({
        installWidgets = function(e, eq)
            Widgets.Native(e, function(env)
                Widgets.Legacy(env, eq)
            end, eq)
        end,
    })
    local cases = [=[
local function recoveredActual(mode)
    local ui,r,st,e,root,cmd,scan,frame,finish,w,step,queue=setup(mode)
    local n
    for i=1,100 do local key,v=debug.getupvalue(ui.Render,i); if key=='native' then n=v; break end end
    check(n,'actual native private state')
    local hide=n.canvas.Hide; local fired=false
    n.canvas.Hide=function(canvas)
        if not fired then fired=true; ui:Refresh(); finish() end
        local result=hide(canvas); n.canvas.Hide=hide; return result
    end
    n.viewport.GetScrollChild=function() return nil end
    n.viewport.scripts.OnVerticalScroll(n.viewport,0); frame()
    check(fired and ui:ActionsReady(),'successful source-owned physical repair')
    for _,v in ipairs(ui.widgets) do if v.row and v.row.id==2913 and v.row.guid=='PRIVATE-GUID' then w=v end end
    return ui,r,st,e,root,cmd,scan,frame,finish,w,step,queue
end
case('U16c R3 IMMEDIATE ordinary Refresh after physical recovery freezes actual dot ' ..
    'cyan and approximate label',function()
    local ui,r,st,e,root,cmd,scan,frame,finish,w,step=recoveredActual()
    indicators(w,true,true); local label=w.cells[V.index.Concentration].label.text
    check(label:sub(1,1)=='~'); noReset(w,function() ui:Refresh() end,true)
    indicators(w,true,true,label); check(ui.buildJob,'pending without masking click/extra Render')
    noReset(w,frame,true); noReset(w,step,true); indicators(w,true,true,label)
end)
case('U16c R3 recovered paint participates in ACTUAL requested and successful source handoff',function()
    for _,first in ipairs({'frame','scan'}) do
        local ui,r,st,e,root,cmd,scan,frame,finish,w=recoveredActual()
        noReset(w,function() ui:Refresh() end,true)
        cmd:Event('CURRENCY_DISPLAY_UPDATE',777)
        if first=='frame' then noReset(w,frame,true) end
        st.at=210; scan(); indicators(w,true,false,'100/1000')
        frame(); indicators(w,true,false,'100/1000'); finish()
    end
end)
case('U16c R3 unknown and backward-clock recovered cells cannot lend invented or revived cyan',function()
    for _,mode in ipairs({'unknown','clock'}) do
        local ui,r,st,e,root,cmd,scan,frame,finish,w=recoveredActual(mode=='unknown' and 'unknown' or nil)
        if mode=='clock' then st.at=99 end
        ui:Refresh(); frame(); check(not w.cells[V.index.Concentration].estimate.shown)
        st.at=250; ui:Render(); check(not w.cells[V.index.Concentration].estimate.shown,
            'no pending poisoned-clock revival')
    end
end)
case('U16c F1 actual renewed positive cell backward clock clears PHYSICAL cyan and ' ..
    'approximate label without dot loss or revival',function()
    local ui,r,st,e,root,cmd,scan,frame,finish,w=setup()
    renew(r,st,210,220); indicators(w,true,true,'~110/1000')
    st.at=209; ui:Render(); indicators(w,true,false,'100/1000')
    st.at=250; ui:Render(); indicators(w,true,false,'100/1000')
    cmd:Event('CURRENCY_DISPLAY_UPDATE',777); frame(); indicators(w,true,false,'100/1000')
    renew(r,st,260,270); indicators(w,true,true,'~110/1000')
end)
case('U16c actual collector requested handoff BOTH event/frame orders stays frozen pending',function()
    for _,first in ipairs({'frame','scan','build'}) do
        local ui,r,st,e,root,cmd,scan,frame,finish,w,step=setup()
        eq(ui.viewport.kind,'ScrollFrame'); indicators(w,true,true)
        noReset(w,function() ui:Refresh() end,true)
        cmd:Event('CURRENCY_DISPLAY_UPDATE',777)
        if first=='frame' then noReset(w,frame,true)
        elseif first=='build' then noReset(w,step,true) end
        st.at=210; scan(); indicators(w,true,false,'100/1000')
        frame(); indicators(w,true,false,'100/1000')
        local verify=unchanged({root,r.fresh,ui.rows}); local token=S.Token(r.db,'PRIVATE-GUID',2913)
        finish(); verify(); eq(S.Token(r.db,'PRIVATE-GUID',2913),token)
    end
end)
case('U16c actual successful observed handoff coherently replaces whole Concentration once',function()
    local ui,r,st,e,root,cmd,scan,frame,finish,w=setup()
    local start=r.StartLoads
    r.StartLoads=function(self,...) st.at=220; return start(self,...) end
    st.at=210; st.quantity=150; check(r:Scan(),r.reason)
    indicators(w,true,true,'~160/1000')
    noReset(w,frame,true); indicators(w,true,true,'~160/1000')
    local verify=unchanged(root); finish(); verify()
end)
case('U16c actual failed provenance cannot lend cyan and pending movement away remains observed only',function()
    for _,failed in ipairs({true,false}) do
        local ui,r,st,e,root,cmd,scan,frame,finish,w=setup()
        st.at=210; st.currencyError=failed
        r:Scan(); ui:ScrollTo(3); frame(); eq(ui.offset,3)
        fallen(ui)
        local verify=unchanged(root); finish(); verify()
    end
end)
case('U16c actual closed-profession pending and native nil gear labels preserve continuity',function()
    local ui,r,st,e,root,cmd,scan,frame,finish,w=setup()
    local gear=w.cells[V.index.Tool]
    eq(gear.label:GetText(),nil,'native empty icon label')
    st.ready=false; r:Scan()
    indicators(w,true,true); noReset(w,frame,true)
    local verify=unchanged(root); finish(); verify()
end)
return counts()
]=]
    return setfenv(assert(loadstring(cases, "@U16c-actual-collection")), setmetatable(b, { __index = _G }))()
end
local cp, cf, cn = actual()
p, f, n = p + cp, f + cf, n + cn
print(string.format("U16c native viewport: %d groups passed; %d failed; %d assertions (synthetic only)", p, f, n))
if f > 0 then
    os.exit(1)
end
