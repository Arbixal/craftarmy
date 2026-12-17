-- U17a actual production callbacks/private mocks, NOT native FPS/API evidence.
local function run()
    local Runtime = assert(loadfile("tests/fixtures/viewport_runtime.lua"))()
    local Scroll = assert(loadfile("tests/fixtures/viewport_scroll.lua"))()
    local Native = assert(loadfile("tests/fixtures/viewport_native.lua"))()
    local NS = Runtime.Modules()
    local h = Runtime.NewHarness()
    local check, eq, case = h.check, h.eq, h.case
    local refreshBindings = Runtime.BindRefresh({ ns = NS, check = check, eq = eq })
    local C = refreshBindings.C
    local unchanged, withHook = refreshBindings.unchanged, refreshBindings.withHook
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
    local wheel = scrollBindings.wheel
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
    -- Install counting wrappers BEFORE construction/publication. Replacing setters
    -- after publication would deliberately invalidate exact-function tuple reuse.
    local originalWidgets = widgets
    widgets = function(e)
        originalWidgets(e)
        local m = getmetatable(e.UIParent).__index
        for key, fn in pairs(m) do
            if type(fn) == "function" then
                local k, old = key, fn
                m[k] = function(...)
                    local s = e.transactionStats
                    if s then
                        s.widget = s.widget + 1
                        if k == "GetStringWidth" then
                            s.width = s.width + 1
                        end
                    end
                    return old(...)
                end
            end
        end
    end
    local findup
    local function measured(ui, e, c, ns, body)
        local n = private(ui.Render, "native")
        local before = {}
        for _, slot in ipairs(n.pool) do
            before[slot] = slot.generation
        end
        local s = {
            widget = 0,
            width = 0,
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
            bindings = 0,
            Paint = 0,
        }
        local restore = {}
        local painter, owner, index = findup(ui.Render, "nativePaint")
        debug.setupvalue(owner, index, function(...)
            s.Paint = s.Paint + 1
            return painter(...)
        end)
        restore[#restore + 1] = function()
            debug.setupvalue(owner, index, painter)
        end
        local function wrap(t, k, label)
            local old = t[k]
            t[k] = function(...)
                s[label] = s[label] + 1
                return old(...)
            end
            restore[#restore + 1] = function()
                t[k] = old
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
        local start = e.nativeControl.calls or 0
        e.transactionStats = s
        local ok, why = xpcall(body, debug.traceback)
        e.transactionStats = nil
        s.widget = s.widget + (e.nativeControl.calls or 0) - start
        for _, slot in ipairs(n.pool) do
            if before[slot] ~= slot.generation then
                s.bindings = s.bindings + 1
            end
        end
        for i = #restore, 1, -1 do
            restore[i]()
        end
        assert(ok, why)
        return s
    end
    findup = function(fn, name, seen)
        seen = seen or {}
        if type(fn) ~= "function" or seen[fn] then
            return
        end
        seen[fn] = true
        for i = 1, 100 do
            local k, v = debug.getupvalue(fn, i)
            if not k then
                break
            end
            if k == name then
                return v, fn, i
            end
        end
        for i = 1, 100 do
            local k, v = debug.getupvalue(fn, i)
            if not k then
                break
            end
            local a, b, c = findup(v, name, seen)
            if a ~= nil then
                return a, b, c
            end
        end
    end
    local function inspect(ui, e, c, ns, body)
        local equal, fn, index = findup(ui.Render, "flatEqual")
        check(type(equal) == "function")
        local comparisons = 0
        debug.setupvalue(fn, index, function(...)
            comparisons = comparisons + 1
            return equal(...)
        end)
        local stats = measured(ui, e, c, ns, body)
        debug.setupvalue(fn, index, equal)
        stats.flatEqual = comparisons
        return stats
    end
    for _, n in ipairs({ 48, 96 }) do
        case("U17a actual ready cold root and options work is operation bounded rows=" .. n, function()
            local ui, e, c, _, root, ns = newview(n)
            local verify = unchanged({ root, c.fresh, ui.rows })
            local s = inspect(ui, e, c, ns, function()
                wheel(ui)
                frame(ui)
            end)
            print(
                "U17a RED/guard rows="
                    .. n
                    .. " Check="
                    .. s.Check
                    .. " flatEqual="
                    .. s.flatEqual
                    .. " widget="
                    .. s.widget
            )
            check(s.Check <= 24, "root work scales with setters: " .. s.Check)
            check(s.flatEqual <= 128, "options work scales with setters: " .. s.flatEqual)
            eq(s.bindings, 3)
            verify()
        end)
        case("U17a independent actual five cold moves retain physical setter knowledge rows=" .. n, function()
            local ui, e, c, _, _, ns = newview(n)
            local s = measured(ui, e, c, ns, function()
                for _ = 1, 5 do
                    wheel(ui)
                    frame(ui)
                end
            end)
            print("U17a RED/setters rows=" .. n .. " widget=" .. s.widget .. " Check=" .. s.Check)
            check(s.widget <= 2000, "redundant physical setters still dispatched: " .. s.widget)
            check(s.Check <= 100, "five move root budget " .. s.Check)
            eq(ui.offset, 15)
        end)
    end
    local function normalBounds(s, bindings)
        check(s.Check <= 24, "Check " .. s.Check)
        check(s.flatEqual <= 128, "flatEqual " .. s.flatEqual)
        check(s.Token <= 48)
        check(s.bindings <= bindings)
        for _, k in ipairs({ "Active", "Read", "Copy", "Clock", "Render", "Build", "Sort", "Create" }) do
            eq(s[k], 0, k)
        end
    end
    case("U17a overlap warm jumps burst drag idle and no-op retain bounded work", function()
        for _, n in ipairs({ 48, 96 }) do
            local ui, e, c, _, root, ns = newview(n)
            local verify = unchanged({ root, c.fresh, ui.rows })
            local bindings = {}
            for _, w in ipairs(ui.widgets) do
                bindings[w.row] = w
            end
            local s = inspect(ui, e, c, ns, function()
                wheel(ui)
                frame(ui)
            end)
            normalBounds(s, 3)
            local overlaps = 0
            for _, w in ipairs(ui.widgets) do
                if bindings[w.row] then
                    eq(w, bindings[w.row])
                    overlaps = overlaps + 1
                end
            end
            eq(overlaps, 9)
            for _, target in ipairs({ 0, 3 }) do
                local warm = inspect(ui, e, c, ns, function()
                    ui:ScrollTo(target)
                    frame(ui)
                end)
                normalBounds(warm, 0)
                check(warm.widget <= 96)
                eq(warm.Estimate, 0)
                eq(warm.Progress, 0)
                eq(warm.Palette, 0)
                eq(warm.Paint, 0)
                print(
                    "U17a warm rows="
                        .. n
                        .. " widget="
                        .. warm.widget
                        .. " Check="
                        .. warm.Check
                        .. " flatEqual="
                        .. warm.flatEqual
                )
            end
            local jump = inspect(ui, e, c, ns, function()
                ui:ScrollTo(n - 12)
                frame(ui)
            end)
            normalBounds(jump, 12)
            local burst = inspect(ui, e, c, ns, function()
                for _ = 1, 5 do
                    ui.viewport.scripts.OnMouseWheel(ui.viewport, 1)
                end
                frame(ui)
            end)
            normalBounds(burst, 12)
            print(
                "U17a burst rows="
                    .. n
                    .. " widget="
                    .. burst.widget
                    .. " Check="
                    .. burst.Check
                    .. " flatEqual="
                    .. burst.flatEqual
                    .. " bindings="
                    .. burst.bindings
                    .. " Paint="
                    .. burst.Paint
            )
            local drag = inspect(ui, e, c, ns, function()
                for i = 1, 100 do
                    ui:QueueScroll(i % 20)
                end
                frame(ui)
            end)
            check(drag.Check <= 124)
            eq(drag.Render, 0)
            eq(drag.Create, 0)
            local idle = inspect(ui, e, c, ns, function()
                ui:ScrollTo(ui.offset)
                frame(ui)
            end)
            eq(idle.bindings, 0)
            eq(idle.Estimate, 0)
            eq(idle.Progress, 0)
            eq(idle.Palette, 0)
            eq(idle.Clock, 0)
            eq(idle.Active, 0)
            verify()
        end
    end)
    case("U17a native publication and cold recycled rich surface matches same-clock genuine legacy", function()
        -- Homogeneous rich rows give BOTH physical pools the same hidden history;
        -- mixed-profession complete surface is compared separately below. Hidden
        -- estimate widths can otherwise legitimately retain different old geometry.
        local mixed = packs
        packs = {}
        for i = 1, 8 do
            packs[i] = mixed[1]
        end
        for _, target in ipairs({ 0, 3, 15, 24 }) do
            local ui, _, _, _, _, ns = newview(48, { positiveLetters = true })
            for offset = 3, target, 3 do
                ui:ScrollTo(offset)
                frame(ui)
            end
            local legacy = newview(48, { positiveLetters = true, initialOffset = target }, true)
            equivalent(surface(ui), surface(legacy))
            for _, w in ipairs(ui.widgets) do
                local tool = w.cells[ns.ViewModel.index.Tool]
                eq(tool.statLetter.text, w.row.gear.tool.toolLetter or "")
                check(tool.itemIcon.shown)
                check(tool.qualityFrame.shown)
            end
        end
        packs = mixed
        local ui = newview(13, { positiveLetters = true, professions = true })
        local legacy = newview(13, { positiveLetters = true, professions = true }, true)
        equivalent(surface(ui), surface(legacy))
        local gathering, crafting = false, false
        for _, w in ipairs(ui.widgets) do
            if w.row.gear.tool.toolLetter then
                if w.row.id == 2912 or w.row.id == 2916 or w.row.id == 2917 then
                    gathering = true
                else
                    crafting = true
                end
            end
        end
        check(gathering and crafting)
    end)
    for _, mode in ipairs({ "unknown", "empty", "not_applicable" }) do
        case("U17a SAME physical positive Tool clears all decorated state on " .. mode, function()
            local ui, _, _, _, _, ns = newview(48, { positiveLetters = true, recycleLetter = mode })
            local w = ui.widgets[1]
            local row = w.row
            local cell = w.cells[ns.ViewModel.index.Tool]
            check(cell.statLetter.shown and cell.qualityFrame.shown and cell.itemIcon.shown)
            local recycled = false
            for target = 3, 36, 3 do
                ui:ScrollTo(target)
                frame(ui)
                if w.row ~= row and w.row.gear.tool.toolLetter == nil then
                    recycled = true
                    eq(cell.statLetter.text, "")
                    check(not cell.statLetter.shown and not cell.statBacking.shown)
                    check(
                        not cell.itemIcon.shown
                            and not cell.qualityFrame.shown
                            and not cell.enchantBadge.shown
                            and not cell.itemBorder.shown
                    )
                    eq(cell.label.text, mode == "empty" and "" or mode == "not_applicable" and "—" or "?")
                    break
                end
            end
            check(recycled)
        end)
    end
    case(
        "U17a exact physical tuples retain function arity aliases and success only without historical growth",
        function()
            local ui, _, _, _, _, _ = newview(96, { positiveLetters = true })
            local n = private(ui.Render, "native")
            local setting = findup(ui.Render, "setting")
            local same = findup(ui.Render, "sameSetting")
            local f = function() end
            local other = function() end
            check(same(setting("SetText", f, ""), setting("SetText", f, "")))
            check(not same(setting("SetText", f, ""), setting("SetText", other, "")))
            check(not same(setting("SetText", f, nil), setting("SetText", f)))
            check(not same(setting("Show", f), setting("SetShown", f, true)))
            check(not same(setting("SetTexture", f, ""), setting("SetAtlas", f, "")))
            eq(setting("SetText", f, {}), nil)
            eq(setting("SetValue", f, 0 / 0), nil)
            local maxEntries, maxWidgets = 0, 0
            for step = 1, 120 do
                local target = (step * 3) % 85
                ui:ScrollTo(target)
                frame(ui)
                local entries, keys = 0, 0
                for _, slot in ipairs(n.pool) do
                    for _, groups in pairs(slot.display or {}) do
                        keys = keys + 1
                        for _, tuple in pairs(groups) do
                            entries = entries + 1
                            check(type(tuple.fn) == "function" and tuple.n <= 4)
                            for i = 1, tuple.n do
                                check(type(tuple[i]) ~= "table" and type(tuple[i]) ~= "function")
                            end
                        end
                    end
                end
                maxEntries = math.max(maxEntries, entries)
                maxWidgets = math.max(maxWidgets, keys)
                check(entries <= 4096)
                check(keys <= 2048)
                eq(#n.pool, 16)
                eq(#ui.widgets, 12)
            end
            print("U17a physical bounds tuples=" .. maxEntries .. " widgetkeys=" .. maxWidgets)
        end
    )
    for _, mode in ipairs({ "false", "throw", "function" }) do
        case("U17a failed or changed setter cannot borrow prior success " .. mode, function()
            local ui, _, _, _, _, ns = newview(48, { positiveLetters = true })
            local n = private(ui.Render, "native")
            local w = n.pool[1].widget.cells[ns.ViewModel.index.Tool].statLetter
            local old = w.SetFont
            local calls = 0
            local fired = false
            w.SetFont = function(self, ...)
                calls = calls + 1
                if mode == "false" then
                    return false
                end
                if mode == "throw" and not fired then
                    fired = true
                    error("setter retry")
                end
                return old(self, ...)
            end
            for target = 3, 36, 3 do
                ui:ScrollTo(target)
                frame(ui)
                if calls > 0 then
                    break
                end
            end
            check(calls > 0, "new exact function actually invoked")
            if mode == "false" then
                local values = n.pool[1].display and n.pool[1].display[w]
                check(not values or values.SetFont == nil, "failed return not recorded")
            elseif mode == "throw" then
                check(ui.retained or n.disabled, "throw fails closed")
                w.SetFont = old
                ui:Refresh()
                while ui.buildJob do
                    ui.buildDriver.scripts.OnUpdate(ui.buildDriver, 0.016)
                end
                check(not ui.retained)
                check(w.font, "successful later paint retries")
            end
        end)
    end
    case("U17a full direct timer coincident pending and dirty epoch paints NEVER use fast permit", function()
        for _, mode in ipairs({ "direct", "timer", "coincident", "pending", "dirty" }) do
            local ui, e, c, st, _, ns = newview(48)
            local n = private(ui.Render, "native")
            local saw = false
            for _, slot in ipairs(n.pool) do
                slot.widget.cells[ns.ViewModel.index.Concentration].label.hook = function()
                    if n.owner and n.owner.operation then
                        saw = true
                        eq(n.owner.scrollPermit, nil, mode)
                    end
                end
            end
            if mode == "pending" then
                ui:Refresh()
            end
            if mode == "dirty" then
                -- Actual lifecycle call invalidates physical epoch, not a test-only permit toggle.
                ui:StopBuild()
            end
            local s = measured(ui, e, c, ns, function()
                if mode == "direct" then
                    ui:Render()
                elseif mode == "timer" then
                    st.at = 230
                    ui.frame.scripts.OnUpdate(ui.frame, 30)
                elseif mode == "coincident" then
                    ui:ScrollTo(3)
                    st.at = 230
                    ui.frame.scripts.OnUpdate(ui.frame, 30)
                else
                    ui:ScrollTo(3)
                    frame(ui)
                end
            end)
            for _, slot in ipairs(n.pool) do
                slot.widget.cells[ns.ViewModel.index.Concentration].label.hook = nil
            end
            if mode ~= "dirty" then
                check(saw, mode .. " actual painter boundary")
                check(s.Check > 24, mode .. " full checks")
            end
            eq(n.owner and n.owner.scrollPermit, nil, "permit retired")
        end
    end)
    for _, phase in ipairs({ "entry", "final" }) do
        for _, mode in ipairs({ "serial", "revision", "fresh", "options", "guid", "handle", "store" }) do
            case("U17a FULL " .. phase .. " rejects actual source change " .. mode, function()
                local ui, _, c, _, _, ns = newview(48)
                local n = private(ui.Render, "native")
                local rows = ui.rows
                local completed = ui.completed
                local fired = false
                local function change()
                    fired = true
                    if mode == "serial" then
                        c.serial = c.serial + 1
                    elseif mode == "revision" then
                        c.revision = c.revision + 1
                    elseif mode == "fresh" then
                        c.fresh = {}
                    elseif mode == "options" then
                        ui.options.attention = "Missing enchant"
                    elseif mode == "guid" then
                        ui.options.currentPlayerGUID = "other"
                    elseif mode == "handle" then
                        c.db = ns.Storage.New()
                    else
                        local p = packs[1]
                        local who = assert(ns.Core.Copy(p[1]))
                        who.guid = "new-source"
                        check(ns.Storage.Apply(c.db, who, p[2], p[3], p[4], p[5]))
                    end
                end
                if phase == "entry" then
                    change()
                else
                    ui.rowRange.hook = function(_, method)
                        if method == "SetText" and not fired then
                            change()
                        end
                    end
                end
                ui:ScrollTo(3)
                frame(ui)
                ui.rowRange.hook = nil
                check(fired)
                if mode ~= "handle" then
                    eq(ui.rows, rows)
                    eq(ui.completed, completed)
                end
                check(ui.offset ~= 3, "rejected movement not published")
                eq(n.owner and n.owner.scrollPermit, nil)
                check(not ui:ActionsReady(), "rejected source cannot grant action scope")
            end)
        end
    end
    case("U17a LAST full check sees new input and oldoffset without recursive drain", function()
        for _, target in ipairs({ 0, 9 }) do
            local ui, _, _, _, _, ns = newview(48)
            local range = false
            local fired = false
            ui.rowRange.hook = function(_, method)
                if method == "SetText" then
                    range = true
                end
            end
            withHook(ns.Storage, "Check", function(old)
                return function(...)
                    if range and not fired then
                        fired = true
                        local n = private(ui.Render, "native")
                        eq(n.owner.scrollPermit, nil)
                        ui:QueueScroll(target)
                    end
                    return old(...)
                end
            end, function()
                ui:ScrollTo(3)
                frame(ui)
            end)
            check(fired)
            eq(ui.offset, 3)
            ui.rowRange.hook = nil
            frame(ui)
            eq(ui.offset, target)
        end
    end)
    case("U17a actual nativeCall aliases function replacement and failed-return retry use exact tuples", function()
        local ui, _, _, _, _, ns = newview(48, { positiveLetters = true })
        local n = private(ui.Render, "native")
        local slot = n.pool[1]
        local o = findup(ui.Render, "nativeOwner")()
        local invoke = findup(ui.Render, "nativeCall")
        local w = slot.widget.cells[ns.ViewModel.index.Tool].itemIcon
        o.paintSlot = slot
        o.paintRow = slot.row
        o.paintGeneration = slot.generation
        o.paintDisplay = slot.display
        o.reuseDisplay = true
        local oldTexture, oldAtlas, oldShow, oldShown = w.SetTexture, w.SetAtlas, w.Show, w.SetShown
        local texture, atlas, show, shown = 0, 0, 0, 0
        w.SetTexture = function(...)
            texture = texture + 1
            return oldTexture(...)
        end
        w.SetAtlas = function(...)
            atlas = atlas + 1
            return oldAtlas(...)
        end
        w.Show = function(...)
            show = show + 1
            return oldShow(...)
        end
        w.SetShown = function(...)
            shown = shown + 1
            return oldShown(...)
        end
        invoke(o, w, "SetTexture", "probe")
        invoke(o, w, "SetTexture", "probe")
        eq(texture, 1)
        invoke(o, w, "SetAtlas", "probe")
        eq(atlas, 1)
        invoke(o, w, "SetTexture", "probe")
        eq(texture, 2, "texture alias invalidates atlas")
        invoke(o, w, "Show")
        invoke(o, w, "Show")
        eq(show, 1)
        invoke(o, w, "SetShown", true)
        eq(shown, 1)
        invoke(o, w, "Show")
        eq(show, 2, "visibility alias differs even when true")
        w.SetTexture = function(...)
            texture = texture + 1
            oldTexture(...)
            return false
        end
        invoke(o, w, "SetTexture", "probe")
        invoke(o, w, "SetTexture", "probe")
        eq(texture, 4, "false return must retry")
        w.SetTexture = oldTexture
        w.SetAtlas = oldAtlas
        w.Show = oldShow
        w.SetShown = oldShown
        o.paintSlot = nil
        o.paintDisplay = nil
        o.reuseDisplay = nil
        check(ui:Render(), "restore actual source-owned surface")
    end)
    case(
        "U17a ready property effects have NO root/options proof but full final validation still rejects drift",
        function()
            local ui, e, _, _, _, ns = newview(48)
            local n = private(ui.Render, "native")
            local fired = false
            local checks = 0
            local between = false
            local after = 0
            local m = getmetatable(e.UIParent).__index
            local old = m.SetTextColor
            m.SetTextColor = function(w, ...)
                if n.owner and n.owner.scrollPermit then
                    if not fired then
                        fired = true
                        between = true
                        ui.options.attention = "Missing enchant"
                    end
                    after = after + 1
                end
                return old(w, ...)
            end
            withHook(ns.Storage, "Check", function(fn)
                return function(...)
                    checks = checks + 1
                    if between then
                        eq(n.owner.scrollPermit, nil, "root is checked only AFTER retiring fast permit")
                        between = false
                    end
                    return fn(...)
                end
            end, function()
                ui:ScrollTo(3)
                frame(ui)
            end)
            m.SetTextColor = old
            check(fired and after > 1, "ordinary scalar effects continue without expensive recertification")
            check(checks > 0)
            eq(ui.offset, 0)
            check(ui.retained)
            eq(n.owner.scrollPermit, nil)
        end
    )
    case(
        "U17a old callback return or throw retires ONLY its permit and next actual move restores physical epoch",
        function()
            for _, throws in ipairs({ false, true }) do
                local ui, e, c, _, _, ns = newview(48)
                local n = private(ui.Render, "native")
                local oldOwner, newOwner, newRows, victim
                local fired = false
                e.nativeControl.before = function(_, method)
                    if fired or method ~= "SetVerticalScroll" then
                        return
                    end
                    fired = true
                    oldOwner = n.owner
                    check(oldOwner.scrollPermit)
                    check(ui:Render())
                    newOwner = n.owner
                    newRows = ui.rows
                    victim = ui.widgets[1]
                    ui:QueueScroll(9)
                    victim:Hide()
                    if throws then
                        error("old physical continuation")
                    end
                end
                wheel(ui)
                frame(ui)
                e.nativeControl.before = nil
                check(fired)
                eq(oldOwner.scrollPermit, nil)
                eq(n.owner, newOwner)
                eq(ui.rows, newRows)
                local s = measured(ui, e, c, ns, function()
                    frame(ui)
                end)
                eq(ui.offset, 9)
                check(s.Check > 24, "dirty physical recovery uses full guards")
                eq(n.owner.scrollPermit, nil)
                for _, w in ipairs(ui.widgets) do
                    check(w.shown and clipped(ui, w))
                end
            end
        end
    )
    case("U17a actual capability fallback repair is FULL and confirmation write guards remain strict", function()
        local ui, _, _, _, _, _, _ = newview(48)
        local c, root, ns
        local n = private(ui.Render, "native")
        n.viewport.GetScrollChild = function()
            return nil
        end
        ui:ScrollTo(3)
        frame(ui)
        check(n.disabled)
        eq(ui.viewport.kind, "Frame")
        eq(n.owner.scrollPermit, nil)
        ui, _, c, _, root, ns, _ = newview(48)
        ui.selected = ui.rows[1]
        local verify = unchanged(root)
        local writes = 0
        withHook(ns.Storage, "Delete", function(fn)
            return function(...)
                writes = writes + 1
                return fn(...)
            end
        end, function()
            ui:Lifecycle("delete", false)
            check(ui.confirmation)
            check(not ui:FinishConfirmation(false))
            eq(writes, 0)
            verify()
            ui:Lifecycle("delete", false)
            check(ui.confirmation)
            c.revision = c.revision + 1
            check(not ui:FinishConfirmation(true))
            eq(writes, 0)
            verify()
        end)
    end)
    case("U17a fast display never grants action or write scope inside native effects", function()
        local ui, e, c, _, root, _ = newview(48)
        local n = private(ui.Render, "native")
        local verify = unchanged({ root, c.fresh, ui.rows })
        local fired = false
        e.nativeControl.before = function(_, key)
            if key == "SetVerticalScroll" and not fired then
                fired = true
                check(n.owner.scrollPermit)
                check(not ui:ActionsReady())
                ui.selected = ui.rows[1]
                ui:Lifecycle("delete", false)
                eq(ui.confirmation, nil)
            end
        end
        ui:ScrollTo(3)
        frame(ui)
        check(fired)
        verify()
        eq(n.owner.scrollPermit, nil)
    end)
    case("U17a positive enchant quality icon and intrinsic letter coexist on actual cold recycled Tools", function()
        local original = packs
        packs = {}
        for i, p in ipairs(original) do
            p = assert(C.Copy(p))
            packs[i] = p
            p[3].tool = C.Observation("observed", {
                role = "tool",
                slot = 20,
                exists = true,
                metadataReady = true,
                itemID = 123,
                icon = 123,
                link = "item:123:55555:0",
                rarity = 3,
                rank = 3,
                enchant = { status = "observed", present = true, id = 55555 },
                toolStat = {
                    status = "observed",
                    observedAt = 100,
                    attemptedAt = 100,
                    source = "C_Item.GetItemStats:unenchant-link-v1",
                    value = "Resourcefulness",
                },
            }, 100, "synthetic coexistence")
        end
        local ok, why = xpcall(function()
            local ui, _, _, _, _, ns = newview(48)
            for target = 3, 24, 3 do
                ui:ScrollTo(target)
                frame(ui)
            end
            for _, w in ipairs(ui.widgets) do
                local cell = w.cells[ns.ViewModel.index.Tool]
                check(cell.enchantBadge.shown and cell.itemIcon.shown and cell.qualityFrame.shown)
                eq(cell.statLetter.text, "R")
                check(cell.statLetter.shown)
            end
        end, debug.traceback)
        packs = original
        assert(ok, why)
    end)
    case("U17a unchanged-token nested corruption is still rejected by full direct and refresh audits", function()
        for _, path in ipairs({ "direct", "refresh" }) do
            for _, mode in ipairs({ "record", "catalogue", "raw" }) do
                local ui, _, c, _, root, ns, settle = newview(48)
                ui:ScrollTo(3)
                frame(ui)
                ui:ScrollTo(0)
                frame(ui)
                local row = ui.rows[1]
                local token = ns.Storage.Token(c.db, row.guid, row.id)
                local g = root.characters[row.guid].professions[row.id].active
                if mode == "record" then
                    g.fields.skill.last.value.skillLevel = -1
                else
                    local found = false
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
                if path == "direct" then
                    ui:Render()
                else
                    ui:Refresh()
                    settle()
                end
                check(ui.retained or not ui.completed, "full " .. path .. " audit rejects " .. mode)
                verify()
            end
        end
    end)
    local passed, failed, checks = h.counts()
    print(
        string.format(
            "U17a transactions: %d groups passed; %d failed; %d assertions (synthetic only)",
            passed,
            failed,
            checks
        )
    )
    return passed, failed, checks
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
case('U17a actual collectors frozen requested and coherent renewed handoff stays unchanged',function()
    for _,first in ipairs({'frame','scan','build'}) do
        local ui,r,st,e,root,cmd,scan,frame,finish,w,step=setup()
        indicators(w,true,true)
        noReset(w,function() ui:Refresh() end,true)
        cmd:Event('CURRENCY_DISPLAY_UPDATE',777)
        if first=='frame' then noReset(w,frame,true) elseif first=='build' then noReset(w,step,true) end
        st.at=210; scan(); indicators(w,true,false,'100/1000'); noReset(w,frame,true)
        local verify=unchanged({root,r.fresh,ui.rows}); finish(); verify()
        for _,current in ipairs(ui.widgets) do if current.row.guid=='PRIVATE-GUID' and current.row.id==
            2913 then w=current end end
        renew(r,st,220,230); indicators(w,true,true,'~110/1000')
    end
end)
case('U17a actual failed and unknown observations never gain cyan from a reused display tuple',function()
    for _,mode in ipairs({'unknown','failed','closed'}) do
        local ui,r,st,e,root,cmd,scan,frame,finish,w=setup(mode=='unknown' and mode or nil)
        if mode=='failed' then st.currencyError=true elseif mode=='closed' then st.ready=false end
        r:Scan(); frame()
        if mode~='closed' then check(not w.cells[V.index.Concentration].estimate.shown) else indicators(w,true,true) end
        local verify=unchanged(root); finish(); verify()
    end
end)
return counts()
]=]
    return setfenv(assert(loadstring(cases, "@U17a-actual-collectors")), setmetatable(b, { __index = _G }))()
end
local cp, cf, cn = actual()
p, f, n = p + cp, f + cf, n + cn
print(string.format("U17a total: %d groups passed; %d failed; %d assertions (synthetic only)", p, f, n))
if f > 0 then
    os.exit(1)
end
