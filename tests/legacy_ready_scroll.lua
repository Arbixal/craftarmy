-- U19 production callbacks with private rich fixtures. NOT client/API/FPS evidence.
io.stdout:setvbuf("no")
local function read(path)
    local f = assert(io.open(path, "rb"))
    local s = f:read("*a")
    f:close()
    return s
end
local function between(path, first, last)
    local s = read(path)
    local a = assert(s:find(first, 1, true), first)
    local b = assert(s:find(last, a + #first, true), last)
    assert(not s:find(first, a + #first, true), "unique helper boundary " .. first)
    return s:sub(a, b - 1)
end
local checks, passed, failed = 0, 0, 0
local function check(v, why)
    checks = checks + 1
    assert(v, why or "check")
end
local function eq(a, b, why)
    check(a == b, (why or "equality") .. ": " .. tostring(a) .. " ~= " .. tostring(b))
end
local function case(name, body)
    local ok, why = xpcall(body, debug.traceback)
    if ok then
        passed = passed + 1
        print("PASS " .. name)
    else
        failed = failed + 1
        print("FAIL " .. name .. "\n" .. why)
    end
end
local function modules()
    local ns = {}
    for _, name in ipairs({
        "Core",
        "Storage",
        "Data",
        "Knowledge",
        "Collectors",
        "KnowledgeCheck",
        "Details",
        "ViewModel",
        "Dashboard",
    }) do
        assert(loadfile("CraftArmy/" .. name .. ".lua"))("CraftArmy", ns)
    end
    return ns
end
-- Stable textual boundaries; no old testcase bodies, SelfTests registration or
-- ignored investigation artifacts are executed to obtain fixture data.
local widgetText = between("tests/refresh_continuity.lua", "local function widgets(e)", "\nlocal specs =")
local widgetsFactory = assert(loadstring("local eq,check=...\n" .. widgetText .. "\nreturn widgets", "@U19-widgets"))
local nativeText = between("tests/native_viewport.lua", "local legacyWidgets=widgets", "\nlocal function frame")
local nativeFactory = assert(
    loadstring("local widgets,eq,check=...\n" .. nativeText .. "\nreturn widgets,legacyWidgets", "@U19-native-widgets")
)
local surfaceText = between("tests/native_viewport.lua", "local function surface(", "\ncase('U16c all13 professions")
local surface, equivalent = assert(
    loadstring("local eq,check=...\n" .. surfaceText .. "\nreturn surface,equivalent", "@U19-surfaces")
)(eq, check)
local fixtureText = between("CraftArmy/SelfTests.lua", "local function fixtureAPI()", "\n-- U13 READ_GUARD BEGIN")
    .. "\n"
    .. between("CraftArmy/SelfTests.lua", "local function k2Fixture()", "\nlocal function k2Raw(")
    .. "\n"
    .. between(
        "CraftArmy/SelfTests.lua",
        "local specs = {\n        {\n            2909,\n            333,\n            9,\n            4056,",
        "\n    local function active(c, s, id)"
    )
local seed = modules()
local k2, k09, specs = assert(
    loadstring(
        "local NS,C,eq,character=...\n" .. fixtureText .. "\nreturn k2Fixture,fixture,specs",
        "@U19-native-derived-fixtures"
    )
)(seed, seed.Core, eq, { guid = "U19-own", name = "Fixture", realm = "Fixture" })
local packs = {}
local apply = seed.Storage.Apply
seed.Storage.Apply = function(db, who, id, obs, at, build)
    local g, why = apply(db, who, id, obs, at, build)
    if g then
        packs[#packs + 1] = assert(seed.Core.Copy({ who, id, obs, at, build }))
    end
    return g, why
end
local _, _, _, sc = k2()
assert(sc:Scan())
for _, spec in ipairs(specs) do
    local _, _, _, c = k09(spec)
    assert(c:Scan())
end
seed.Storage.Apply = apply
eq(#packs, 8, "helper-derived packs")
local function private(fn, name, seen)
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
        local a, b, c = private(v, name, seen)
        if a ~= nil then
            return a, b, c
        end
    end
end
local function frame(ui, elapsed)
    ui.frame.scripts.OnUpdate(ui.frame, elapsed == nil and 0 or elapsed)
end
local function wheel(ui, delta)
    ui.viewport.scripts.OnMouseWheel(ui.viewport, delta == nil and -1 or delta)
end
local function newview(count, path, mode)
    local ns = modules()
    local db, root = ns.Storage.New()
    for n = 1, count do
        local p = packs[(n - 1) % 8 + 1]
        local who = assert(ns.Core.Copy(p[1]))
        who.guid = "u19-" .. n
        who.classToken = "MAGE"
        local obs = assert(ns.Core.Copy(p[3]))
        for _, role in ipairs({ "accessory1", "accessory2", "tool" }) do
            local g = obs[role] and obs[role].value
            if g then
                g.enchant = { status = "observed", present = true, id = 7977, category = "Resourcefulness" }
                g.itemExpansion = {
                    status = "observed",
                    value = 11,
                    observedAt = 100,
                    attemptedAt = 100,
                    source = "C_Item.GetItemInfo",
                }
                if role == "tool" then
                    g.toolStat = {
                        status = "observed",
                        value = "Multicraft",
                        observedAt = 100,
                        attemptedAt = 100,
                        source = "C_Item.GetItemStats:unenchant-link-v1",
                    }
                end
            end
        end
        if mode == "unknown" then
            obs.concentration = ns.Core.Observation("unknown", nil, 100, "fixture")
        end
        if mode == "zero" or mode == "full" then
            local v = obs.concentration.value
            v.quantity = mode == "zero" and 0 or v.maxQuantity
        end
        if mode == "empty" or mode == "not_applicable" then
            obs.tool = ns.Core.Observation(mode, nil, 100, "fixture")
        end
        if mode == "secondary" and n > 8 then
            local all = { { 2912, 182, 4 }, { 2916, 186, 6 }, { 2917, 393, 11 }, { 2908, 185, 5 }, { 2911, 356, 10 } }
            local spec = all[(n - 9) % 5 + 1]
            check(
                ns.Storage.Apply(
                    db,
                    who,
                    { skillLineID = spec[1], parentID = spec[2], profession = spec[3], expansionID = 11 },
                    {
                        skill = ns.Core.Observation(
                            "observed",
                            { skillLevel = 80, maxSkillLevel = 100, skillModifier = 5 },
                            100,
                            "fixture"
                        ),
                    },
                    100,
                    "fixture"
                )
            )
        else
            check(ns.Storage.Apply(db, who, p[2], obs, p[4], p[5]))
            if mode == "stale" then
                check(
                    ns.Storage.Apply(
                        db,
                        who,
                        p[2],
                        { concentration = ns.Core.Observation("error", nil, 150, "fixture failure") },
                        150,
                        "fixture"
                    )
                )
            end
            if mode == "archived" then
                check(ns.Storage.Archive(db, who.guid, p[2].skillLineID, 150, "fixture archive"))
            end
        end
    end
    local st = { at = 200, guid = "u19-1", combat = false }
    local control = {}
    local e = {
        nativeControl = control,
        UnitGUID = function()
            return st.guid
        end,
        InCombatLockdown = function()
            return st.combat
        end,
        C_ClassColor = {
            GetClassColor = function()
                return { r = 0.25, g = 0.5, b = 0.75 }
            end,
        },
    }
    local widgets, legacy = nativeFactory(widgetsFactory(eq, check), eq, check)
    if path == "legacy" then
        legacy(e)
    else
        widgets(e)
    end
    local c = { db = db, fresh = {}, serial = 0, revision = 0, reason = "U19 private fixture" }
    function c:Now()
        return st.at
    end
    for _, key in ipairs({ "Scan", "Request", "Context" }) do
        c[key] = function()
            error("unexpected acquisition " .. key)
        end
    end
    local ui = ns.Dashboard.New(e, c)
    if mode == "archived" then
        ui.options.archived = true
    end
    local function settle()
        local ticks = 0
        while ui.buildJob do
            ticks = ticks + 1
            check(ticks < 20000)
            ui.buildDriver.scripts.OnUpdate(ui.buildDriver, 0.016)
        end
    end
    if path == "fallback" then
        control.before = function(_unusedW, key)
            if key == "UpdateScrollChildRect" and ui.publishing then
                error("injected publication capability failure")
            end
        end
    end
    ui:Toggle()
    settle()
    if path == "fallback" then
        check(ui.retained, "actual capability failure retained")
        check(private(ui.Render, "native").disabled)
        control.before = nil
        c.serial = c.serial + 1
        c.revision = c.revision + 1
        ui:Refresh()
        settle()
        check(private(ui.Render, "native").disabled, "refresh does not re-enable native")
    end
    check(ui.completed and not ui.retained, "completed fixture")
    eq(ui.viewport.kind, path == "native" and "ScrollFrame" or "Frame")
    eq(#ui.rows, count)
    return ui, e, c, st, root, ns, settle
end
local function unchanged(...)
    local records = {}
    local function visit(t)
        if type(t) ~= "table" or records[t] then
            return
        end
        local r = {}
        records[t] = r
        for k, v in next, t do
            r[k] = v
            visit(k)
            visit(v)
        end
    end
    for i = 1, select("#", ...) do
        visit(select(i, ...))
    end
    return function()
        for t, r in pairs(records) do
            for k, v in next, t do
                eq(v, r[k], "unchanged edge")
            end
            for k, v in next, r do
                eq(rawget(t, k), v, "retained edge")
            end
        end
    end
end
-- Call hooks count actual identities: Render/setters/options eligibility unchanged.
local function measured(ui, e, c, ns, body)
    local stats = {
        Render = 0,
        Check = 0,
        Token = 0,
        Active = 0,
        Read = 0,
        Copy = 0,
        Heavy = 0,
        Clock = 0,
        Estimate = 0,
        Build = 0,
        Sort = 0,
        Create = 0,
        widget = 0,
    }
    local identities = {}
    local function add(fn, label)
        if type(fn) == "function" then
            identities[fn] = label
        end
    end
    add(ui.Render, "Render")
    add(c.Now, "Clock")
    add(ns.ViewModel.ConcentrationEstimate, "Estimate")
    for _, k in ipairs({ "Check", "Token", "Active", "Read" }) do
        add(ns.Storage[k], k)
    end
    add(ns.Core.Copy, "Copy")
    add(ns.Storage.NewIterator, "Build")
    add(table.sort, "Sort")
    add(e.CreateFrame, "Create")
    for _, k in ipairs({ "NewBuildJob", "Build", "Row" }) do
        add(ns.ViewModel[k], "Build")
    end
    for _, w in ipairs(e.fixtureWidgets or {}) do
        for _, fn in pairs(w) do
            add(fn, "widget")
        end
    end
    for _, fn in pairs(getmetatable(e.UIParent).__index) do
        add(fn, "widget")
    end
    local hook, mask, count = debug.gethook()
    eq(hook, nil, "no inherited profiling hook")
    debug.sethook(function(event)
        if event == "call" then
            local label = identities[debug.getinfo(2, "f").func]
            if label then
                stats[label] = stats[label] + 1
                if label == "Copy" then
                    local _, value = debug.getlocal(2, 1)
                    if value ~= ui.options then
                        stats.Heavy = stats.Heavy + 1
                    end
                end
            end
        end
    end, "c")
    local ok, why = xpcall(body, debug.traceback)
    debug.sethook(hook, mask, count)
    assert(ok, why)
    return stats
end
local function report(label, path, count, s)
    print(
        string.format(
            "U19 COST %s %s rows=%d Render=%d Check=%d widget=%d Clock=%d Estimate=%d "
                .. "Active=%d Read=%d Build=%d Create=%d",
            label,
            path,
            count,
            s.Render,
            s.Check,
            s.widget,
            s.Clock,
            s.Estimate,
            s.Active,
            s.Read,
            s.Build,
            s.Create
        )
    )
end
local function bounds(s, paints, checksMax, widgetsMax)
    eq(s.Render, paints, "actual paints")
    check(s.Check <= checksMax, "root certification budget " .. s.Check)
    check(s.widget <= widgetsMax, "widget budget " .. s.widget)
    eq(s.Clock, paints, "one clock per legacy paint")
    check(s.Estimate <= 12 * paints, "bounded estimates")
    for _, k in ipairs({ "Active", "Read", "Heavy", "Build", "Sort", "Create" }) do
        eq(s[k], 0, "no " .. k)
    end
end
-- M1: pixel equality is not binding equality. Probe ALL physical tree slots,
-- including hidden slots, against their destination row and complete tooltip data.
local function treeHovers(ui, e, ns)
    local out = {}
    for i, w in ipairs(ui.widgets) do
        local row = ui.rows[ui.offset + i]
        eq(w.row, row, "M1 destination row binding")
        local result = { key = row and row.key, trees = {} }
        out[i] = result
        for n, b in ipairs(w.bars) do
            local tree = row and row.trees[n]
            eq(b.tree, tree, "M1 exact destination tree binding " .. i .. "/" .. n)
            eq(b.shown, tree ~= nil, "M1 hidden/visible tree slot " .. i .. "/" .. n)
            check(type(b.scripts.OnEnter) == "function" and type(b.scripts.OnLeave) == "function", "tree handlers")
            local entry = { id = tree and tree.id, name = tree and tree.name }
            result.trees[n] = entry
            for _, shift in ipairs({ false, true }) do
                local mode = shift and "Shift" or "normal"
                e.IsShiftKeyDown = function()
                    return shift
                end
                -- The fixture does not clear links or owner state on Hide. Reset
                -- only the independent probe, never production bindings/content.
                local tip = e.GameTooltip
                tip:Hide()
                tip:ClearLines()
                tip.link = nil
                tip.style.SetOwner = nil
                b.scripts.OnEnter(b)
                eq(b.tree, tree, "M1 hover cannot change destination tree binding")
                local expected = {}
                for _, line in ipairs(tree and (shift and tree.tooltip or tree.summaryTooltip) or {}) do
                    expected[#expected + 1] = ns.Dashboard.PlainTooltip(line)
                end
                equivalent(tip.lines, expected, "M1 " .. mode .. " tree hover complete content/provenance")
                eq(tip.link, nil, "tree hover cannot inherit item hyperlink")
                eq(tip.shown, tree ~= nil, "hidden tree cannot expose stale hover")
                if tree then
                    eq(tip.style.SetOwner[1], b, "tree tooltip belongs to destination bar")
                else
                    eq(tip.style.SetOwner, nil, "hidden slot cannot acquire tooltip owner")
                end
                entry[mode] = { lines = assert(ns.Core.Copy(tip.lines)), shown = tip.shown, link = tip.link }
                b.scripts.OnLeave(b)
                check(not tip.shown, "tree leave dismisses its own hover")
            end
        end
    end
    return out
end
for _, path in ipairs({ "legacy", "fallback" }) do
    for _, count in ipairs({ 48, 96 }) do
        case("U19 RED burst coalesces " .. path .. count, function()
            local ui, e, c, _, root, ns = newview(count, path)
            local verify = unchanged(root, c.fresh, ui.rows)
            local before
            local s = measured(ui, e, c, ns, function()
                for _ = 1, 5 do
                    wheel(ui)
                end
                before = ui.offset
                frame(ui)
            end)
            report("burst5", path, count, s)
            eq(before, 0, "no pre-frame movement")
            eq(ui.offset, 15)
            bounds(s, 1, 64, 700)
            verify()
        end)
        case("U19 RED unwrapped ready paint bounded " .. path .. count, function()
            local ui, e, c, _, root, ns = newview(count, path)
            local verify = unchanged(root, c.fresh, ui.rows)
            local s = measured(ui, e, c, ns, function()
                ui:ScrollTo(3)
            end)
            report("direct-owned3", path, count, s)
            eq(ui.offset, 3)
            bounds(s, 1, 24, 700)
            verify()
        end)
    end
end
case("U19 healthy native control remains coalesced", function()
    for _, count in ipairs({ 48, 96 }) do
        local ui, e, c, _, root, ns = newview(count, "native")
        local verify = unchanged(root, c.fresh, ui.rows)
        local s = measured(ui, e, c, ns, function()
            for _ = 1, 5 do
                wheel(ui)
            end
            eq(ui.offset, 0)
            frame(ui)
        end)
        report("native-burst5", "native", count, s)
        eq(ui.offset, 15)
        eq(s.Render, 0)
        check(s.Check <= 24)
        verify()
    end
end)
local function withHook(t, key, make, body)
    local old = t[key]
    t[key] = make(old)
    local ok, why = xpcall(body, debug.traceback)
    t[key] = old
    assert(ok, why)
end
for _, path in ipairs({ "legacy", "fallback" }) do
    case("U19 complete cold warm burst drag budgets and size invariance " .. path, function()
        local previous
        for _, count in ipairs({ 48, 96 }) do
            local ui, e, c, _, root, ns = newview(count, path)
            local verify = unchanged(root, c.fresh, ui.rows)
            local all = {}
            all.single = measured(ui, e, c, ns, function()
                wheel(ui)
                frame(ui)
            end)
            bounds(all.single, 1, 24, 700)
            all.cold5 = measured(ui, e, c, ns, function()
                for _ = 1, 5 do
                    wheel(ui)
                    frame(ui)
                end
            end)
            bounds(all.cold5, 5, 120, 3500)
            all.warm10 = measured(ui, e, c, ns, function()
                for i = 1, 10 do
                    wheel(ui, i % 2 == 1 and 1 or -1)
                    frame(ui)
                end
            end)
            bounds(all.warm10, 10, 240, 7000)
            all.drag100 = measured(ui, e, c, ns, function()
                for i = 1, 100 do
                    ui:QueueScroll(20 + i % 10)
                end
                frame(ui)
            end)
            bounds(all.drag100, 1, 640, 700)
            eq(ui.offset, 20)
            for name, s in pairs(all) do
                report(name, path, count, s)
                if previous then
                    for k, v in pairs(s) do
                        eq(v, previous[name][k], "size invariant " .. name .. "/" .. k)
                    end
                end
            end
            previous = all
            verify()
        end
    end)
    case("U19 input rounding clamps cancellation and large account " .. path, function()
        for _, count in ipairs({ 0, 1, 12, 13, 48, 96, 240 }) do
            local ui, e, c, _, _, ns = newview(count, path)
            local limit = math.max(0, count - 12)
            for _, bad in ipairs({ 0, 0 / 0, math.huge, -math.huge, false, "3" }) do
                wheel(ui, bad)
            end
            frame(ui)
            eq(ui.offset, 0)
            wheel(ui, -0.2)
            wheel(ui, -0.2)
            frame(ui)
            eq(ui.offset, math.min(2, limit), "round EACH accepted notch")
            ui:ScrollTo(0)
            wheel(ui, -10000)
            wheel(ui, 1)
            frame(ui)
            eq(ui.offset, math.max(0, limit - 3), "clamp EACH notch")
            ui:ScrollTo(0)
            ui:QueueScroll(limit)
            wheel(ui)
            frame(ui)
            eq(ui.offset, math.min(3, limit), "wheel replaces drag")
            wheel(ui)
            ui:QueueScroll(limit)
            frame(ui)
            eq(ui.offset, limit, "drag replaces wheel")
            ui:ScrollTo(0)
            wheel(ui)
            wheel(ui, 1)
            frame(ui)
            eq(ui.offset, 0, "idle reversal cancelled")
            wheel(ui)
            ui:ScrollTo(0)
            frame(ui)
            eq(ui.offset, 0, "unchanged direct cancels wheel")
            if count > 12 then
                local s = measured(ui, e, c, ns, function()
                    wheel(ui)
                    eq(ui.offset, 0)
                    frame(ui)
                    frame(ui)
                end)
                eq(s.Render, 1, "one drain")
                eq(ui.offset, math.min(3, limit))
            end
        end
    end)
    case("U19 numeric visibility source and precommit reentry latest wins " .. path, function()
        for _, boundary in ipairs({ "finite", "visibility", "source", "round", "combat" }) do
            local ui, e, _, _, _, ns = newview(48, path)
            local t, key = ns.Core, "Finite"
            if boundary == "visibility" then
                t, key = ui.frame, "IsShown"
            elseif boundary == "source" then
                t, key = ns.Storage, "Check"
            elseif boundary == "round" then
                t, key = math, "floor"
            elseif boundary == "combat" then
                t, key = e, "InCombatLockdown"
            end
            local fired = false
            if boundary == "combat" then
                wheel(ui)
            end
            withHook(t, key, function(old)
                return function(...)
                    if not fired then
                        fired = true
                        ui:QueueScroll(17)
                    end
                    return old(...)
                end
            end, function()
                if boundary == "combat" then
                    frame(ui, 30)
                else
                    wheel(ui)
                end
            end)
            check(fired, boundary)
            eq(ui.offset, 0, "older request cannot commit " .. boundary)
            frame(ui)
            eq(ui.offset, 17, "replacement survives " .. boundary)
        end
        -- Accepted wheel must revoke drag BEFORE a fallible visibility call.
        local ui = newview(48, path)
        ui:QueueScroll(20)
        withHook(ui.frame, "IsShown", function()
            return function()
                error("visibility unavailable")
            end
        end, function()
            wheel(ui)
        end)
        frame(ui)
        eq(ui.offset, 0)
        -- Old-offset superseding request during an entered direct or dequeued move.
        for _, direct in ipairs({ false, true }) do
            ui = newview(48, path)
            local fired = false
            if not direct then
                wheel(ui)
            end
            withHook(ui.frame, "IsShown", function(old)
                return function(...)
                    if not fired then
                        fired = true
                        ui:QueueScroll(0)
                    end
                    return old(...)
                end
            end, function()
                if direct then
                    ui:ScrollTo(3)
                else
                    frame(ui)
                end
            end)
            check(fired)
            frame(ui)
            eq(ui.offset, 0, "old-offset request preserved")
        end
    end)
    case("U19 clock timer movement and postcommit next-frame queue " .. path, function()
        for _, elapsed in ipairs({ 30, -1, false, 0 / 0, math.huge }) do
            local ui, e, c, _, _, ns = newview(48, path)
            local s = measured(ui, e, c, ns, function()
                wheel(ui)
                frame(ui, elapsed)
                frame(ui)
            end)
            bounds(s, 1, 24, 700)
            eq(ui.offset, 3)
        end
        for _, boundary in ipairs({ "clock", "setter", "final" }) do
            local ui, _, c, _, _, ns = newview(48, path)
            local fired = false
            local painted = false
            ui.rowRange.hook = function(_, key)
                if key == "SetText" then
                    painted = true
                end
            end
            local t, key = c, "Now"
            if boundary == "setter" then
                t, key = ui.rowRange, "SetText"
            elseif boundary == "final" then
                t, key = ns.Storage, "Check"
            end
            withHook(t, key, function(old)
                return function(...)
                    if not fired and (boundary ~= "final" or painted) then
                        fired = true
                        ui:QueueScroll(0)
                        frame(ui)
                        eq(ui.offset, 3, "no recursive drain")
                    end
                    return old(...)
                end
            end, function()
                wheel(ui)
                frame(ui)
            end)
            ui.rowRange.hook = nil
            check(fired)
            eq(ui.offset, 3)
            frame(ui)
            eq(ui.offset, 0)
        end
        local ui, e, c, _, _, ns = newview(48, path)
        local fired = false
        withHook(c, "Now", function()
            return function()
                if not fired then
                    fired = true
                    ui:QueueScroll(17)
                end
                error("protected clock failure")
            end
        end, function()
            wheel(ui)
            frame(ui)
        end)
        eq(ui.offset, 3)
        check(not ui.retained)
        for _, w in ipairs(ui.widgets) do
            check(not w.cells[ns.ViewModel.index.Concentration].estimate.shown)
        end
        frame(ui)
        eq(ui.offset, 17)
        local s = measured(ui, e, c, ns, function()
            frame(ui, 30)
        end)
        eq(s.Render, 1)
        eq(s.Active, 12, "timer-only remains full audit")
        check(s.Check > 24)
    end)
    case("U19 complete same-clock strict surfaces all cells trees hidden properties and hovers " .. path, function()
        for _, mode in ipairs({
            "rich",
            "zero",
            "full",
            "unknown",
            "empty",
            "not_applicable",
            "secondary",
            "stale",
            "archived",
        }) do
            local ui, e, c, st, root, ns = newview(48, path, mode)
            local verify = unchanged(root, c.fresh, ui.rows)
            for _, time in ipairs({ 200, 0, 99, 1000000, false }) do
                st.at = time
                for _, target in ipairs({ 3, 0, 15 }) do
                    ui:ScrollTo(target)
                    local fast = surface(ui)
                    eq(#fast.rows[1].cells, 14)
                    eq(#fast.rows[1].trees, 8)
                    local hovers = {}
                    for _, shift in ipairs({ false, true }) do
                        e.IsShiftKeyDown = function()
                            return shift
                        end
                        for col, cell in ipairs(ui.widgets[1].cells) do
                            if cell.scripts.OnEnter then
                                e.GameTooltip.link = nil
                                e.GameTooltip.lines = {}
                                cell.scripts.OnEnter(cell)
                                hovers[(shift and "shift" or "normal") .. col] =
                                    { lines = assert(ns.Core.Copy(e.GameTooltip.lines)), link = e.GameTooltip.link }
                                if cell.scripts.OnLeave then
                                    cell.scripts.OnLeave(cell)
                                end
                            end
                        end
                    end
                    local trees = treeHovers(ui, e, ns)
                    check(ui:Render(), "strict oracle")
                    equivalent(surface(ui), fast)
                    equivalent(treeHovers(ui, e, ns), trees, "M1 same-clock strict tree hover oracle")
                    for _, shift in ipairs({ false, true }) do
                        e.IsShiftKeyDown = function()
                            return shift
                        end
                        for col, cell in ipairs(ui.widgets[1].cells) do
                            if cell.scripts.OnEnter then
                                e.GameTooltip.link = nil
                                e.GameTooltip.lines = {}
                                cell.scripts.OnEnter(cell)
                                equivalent(
                                    { lines = e.GameTooltip.lines, link = e.GameTooltip.link },
                                    hovers[(shift and "shift" or "normal") .. col]
                                )
                                if cell.scripts.OnLeave then
                                    cell.scripts.OnLeave(cell)
                                end
                            end
                        end
                    end
                end
            end
            verify()
        end
    end)
    case("U19 M1 admitted recycled tree bindings and normal Shift hover oracle " .. path, function()
        for _, count in ipairs({ 48, 96 }) do
            for _, mode in ipairs({ "rich", "secondary" }) do
                local ui, e, c, _, root, ns = newview(count, path, mode)
                local verify = unchanged(root, c.fresh, ui.rows)
                local previous = {}
                local rebound, toHidden, fromHidden, hidden = 0, 0, 0, 0
                local function bindings()
                    for _, w in ipairs(ui.widgets) do
                        for n, b in ipairs(w.bars) do
                            local tree = w.row.trees[n]
                            eq(b.tree, tree, "M1 recycled physical bar points to destination tree")
                            local old = previous[b]
                            if old and old.tree ~= tree then
                                rebound = rebound + 1
                                if old.tree and not tree then
                                    toHidden = toHidden + 1
                                end
                                if not old.tree and tree then
                                    fromHidden = fromHidden + 1
                                end
                            end
                            if not tree then
                                hidden = hidden + 1
                            end
                            previous[b] = { tree = tree }
                        end
                    end
                end
                bindings()
                for _, target in ipairs({ 3, count - 12, 0 }) do
                    local s = measured(ui, e, c, ns, function()
                        ui:ScrollTo(target)
                    end)
                    bounds(s, 1, 24, 700) -- Actual unwrapped READY admission, not a wrapper control.
                    eq(ui.offset, target)
                    bindings()
                    local fast = treeHovers(ui, e, ns)
                    check(ui:Render(), "M1 same-clock strict Render")
                    equivalent(treeHovers(ui, e, ns), fast, "M1 recycled tree complete strict hover equivalence")
                end
                check(rebound > 0 and hidden > 0, "M1 exercises changed bindings and hidden slots")
                if mode == "secondary" then
                    check(
                        toHidden > 0 and fromHidden > 0,
                        "M1 populated-to-hidden and hidden-to-populated physical reuse"
                    )
                end
                verify()
            end
        end
    end)
    case(
        "U19 M1 fixture-only sensitivity rejects pixel-identical stale tree bindings and hover content " .. path,
        function()
            local ui, e, c, _, root, ns = newview(48, path, "secondary")
            local verify = unchanged(root, c.fresh, ui.rows)
            local s = measured(ui, e, c, ns, function()
                ui:ScrollTo(3)
            end)
            bounds(s, 1, 24, 700)
            local active, hidden, stale
            for _, w in ipairs(ui.widgets) do
                for _, b in ipairs(w.bars) do
                    if b.tree then
                        active = active or b
                        stale = b.tree
                    else
                        hidden = hidden or b
                    end
                end
            end
            check(active and hidden and stale, "M1 sensitivity needs visible and hidden physical slots")
            for _, row in ipairs(ui.rows) do
                for _, tree in ipairs(row.trees) do
                    if tree ~= active.tree then
                        stale = tree
                        break
                    end
                end
            end
            check(stale ~= active.tree, "M1 distinct stale tree object")
            for _, bar in ipairs({ active, hidden }) do
                local original = bar.tree
                local pixels = surface(ui)
                bar.tree = stale -- Fixture object injection only; NO production body/source rewrite.
                equivalent(surface(ui), pixels, "M1 old pixel serializer is blind to stale binding")
                local ok, why = pcall(treeHovers, ui, e, ns)
                bar.tree = original
                check(
                    not ok and tostring(why):find("tree binding", 1, true),
                    "M1 oracle rejects injected stale tree binding"
                )
            end
            for _, shift in ipairs({ false, true }) do
                local old = e.GameTooltip.AddLine
                e.GameTooltip.AddLine = function(tip, line, ...)
                    if e.IsShiftKeyDown() == shift then
                        line = "M1 injected stale tooltip provenance"
                    end
                    return old(tip, line, ...)
                end
                local ok, why = pcall(treeHovers, ui, e, ns)
                e.GameTooltip.AddLine = old
                check(
                    not ok and tostring(why):find("tree hover complete content/provenance", 1, true),
                    "M1 oracle rejects injected " .. (shift and "Shift" or "normal") .. " content/provenance"
                )
            end
            treeHovers(ui, e, ns)
            verify()
        end
    )
    case("U19 admitted loop has no source/options scans but final boundary always checks " .. path, function()
        for _, clockFails in ipairs({ false, true }) do
            local ui, _, c, _, _, ns = newview(48, path)
            local clock = false
            local tokens = 0
            local finals = 0
            local checking = ns.Storage.Check
            local comparisons = private(ui.Render, "sameOptions")
            local flat = private(ui.Render, "flatEqual")
            local previousHook = debug.gethook()
            eq(previousHook, nil)
            local function hook(event)
                if event ~= "call" or not clock then
                    return
                end
                local fn = debug.getinfo(2, "f").func
                if fn == checking or fn == comparisons or fn == flat then
                    check(tokens >= 24, "no full scan between effects")
                    finals = finals + 1
                end
            end
            withHook(c, "Now", function(old)
                return function(...)
                    clock = true
                    if clockFails then
                        error("clock")
                    end
                    return old(...)
                end
            end, function()
                withHook(ns.Storage, "Token", function(old)
                    return function(...)
                        tokens = tokens + 1
                        return old(...)
                    end
                end, function()
                    debug.sethook(hook, "c")
                    local ok, why = pcall(ui.ScrollTo, ui, 3)
                    debug.sethook()
                    assert(ok, why)
                end)
            end)
            eq(tokens, 24, "two token reads per visible destination")
            check(finals >= 3, "full final source/options even without candidate")
            check(not ui.retained)
        end
    end)
    case("U19 wrapper restores production cannot borrow cheap permission; nested direct strict " .. path, function()
        local ui, _, _, _, _, ns = newview(48, path)
        local production = ui.Render
        local comparisons = 0
        local active = 0
        ui.Render = function(self)
            self.Render = production
            return production(self)
        end
        withHook(ns.Storage, "Check", function(old)
            return function(...)
                comparisons = comparisons + 1
                return old(...)
            end
        end, function()
            ui:ScrollTo(3)
        end)
        check(comparisons > 700, "actual wrapped dispatch stays strict")
        eq(ui.Render, production)
        local fired = false
        withHook(ns.Storage, "Active", function(old)
            return function(...)
                active = active + 1
                return old(...)
            end
        end, function()
            ui.rowRange.hook = function(_, key)
                if key == "SetText" and not fired then
                    fired = true
                    check(ui:Render())
                end
            end
            ui:ScrollTo(6)
            ui.rowRange.hook = nil
        end)
        check(fired)
        eq(active, 12, "nested direct receives no outer permit")
        check(not ui.retained)
    end)
    case("U19 entry/final reject source options evidence tokens and clockless drift " .. path, function()
        for _, mode in ipairs({
            "serial",
            "revision",
            "fresh",
            "options",
            "options-ref",
            "context",
            "root",
            "store",
            "token",
            "evidence",
            "clockless",
        }) do
            local ui, _, c, _, root, ns = newview(48, path)
            local fired = false
            local painted = false
            ui.rowRange.hook = function(_, key)
                if key == "SetText" then
                    painted = true
                end
            end
            if mode == "clockless" then
                c.Now = function()
                    error("clock")
                end
            end
            local t, key = ns.Storage, "Check"
            if mode == "token" or mode == "evidence" then
                t, key = ns.Storage, "Token"
            end
            withHook(t, key, function(old)
                return function(...)
                    local result = old(...)
                    if painted and not fired then
                        fired = true
                        if mode == "serial" then
                            c.serial = c.serial + 1
                        elseif mode == "revision" then
                            c.revision = c.revision + 1
                        elseif mode == "fresh" then
                            c.fresh = {}
                        elseif mode == "options" or mode == "clockless" then
                            ui.options.character = "no-match"
                        elseif mode == "options-ref" then
                            ui.options = assert(ns.Core.Copy(ui.options))
                        elseif mode == "context" then
                            ui.completed.context = { db = c.db }
                        elseif mode == "root" then
                            root.characters = {}
                        elseif mode == "store" then
                            local p = packs[1]
                            local who = assert(ns.Core.Copy(p[1]))
                            who.guid = "new-source"
                            check(ns.Storage.Apply(c.db, who, p[2], p[3], p[4], p[5]))
                        elseif mode == "evidence" then
                            local scope = private(ui.Render, "readyScroll")
                            scope.evidence[ui.rows[4]].generation = 999
                        else
                            return {}
                        end
                    end
                    return result
                end
            end, function()
                ui:ScrollTo(3)
            end)
            ui.rowRange.hook = nil
            check(fired, mode)
            eq(private(ui.Render, "setterLedger"), nil, "no reusable failed boundary " .. mode)
            check(ui.retained or not ui.completed, "failed boundary retires view " .. mode)
        end
        -- A source mismatch already present at entry must not paint a new destination.
        for _, mode in ipairs({ "serial", "options", "root" }) do
            local ui, _, c, _, root, _ = newview(48, path)
            if mode == "serial" then
                c.serial = c.serial + 1
            elseif mode == "options" then
                ui.options.character = "none"
            else
                root.characters = {}
            end
            wheel(ui)
            frame(ui)
            eq(ui.offset, 0)
        end
    end)
    case("U19 return/throw newer owner survives clock setter final continuation " .. path, function()
        for _, boundary in ipairs({ "clock", "setter", "final" }) do
            for _, mode in ipairs({ "paint", "queue", "build", "hide", "source" }) do
                for _, throws in ipairs({ false, true }) do
                    local ui, _, c, _, _, ns, settle = newview(48, path)
                    local fired = false
                    local painted = false
                    local rows, completed, job, status, ledger
                    local t, key = c, "Now"
                    if boundary == "setter" then
                        t, key = ui.rowRange, "SetText"
                    elseif boundary == "final" then
                        t, key = ns.Storage, "Check"
                    end
                    ui.rowRange.hook = function(_, method)
                        if method == "SetText" then
                            painted = true
                        end
                    end
                    withHook(t, key, function(old)
                        return function(...)
                            if not fired and (boundary ~= "final" or painted) then
                                fired = true
                                if mode == "paint" then
                                    ui:ScrollTo(9)
                                elseif mode == "queue" then
                                    ui:QueueScroll(17)
                                elseif mode == "build" then
                                    ui.options.character = "u19-3"
                                    ui:Refresh()
                                elseif mode == "hide" then
                                    ui.frame:Hide()
                                    ui.frame.scripts.OnHide(ui.frame)
                                else
                                    c.db = ns.Storage.New()
                                    ui:Refresh()
                                end
                                rows, completed, job, status, ledger =
                                    ui.rows,
                                    ui.completed,
                                    ui.buildJob,
                                    ui.presentation,
                                    private(ui.Render, "setterLedger")
                                if throws then
                                    error("old continuation")
                                end
                            end
                            return old(...)
                        end
                    end, function()
                        wheel(ui)
                        frame(ui)
                    end)
                    ui.rowRange.hook = nil
                    check(fired)
                    eq(ui.rows, rows)
                    eq(ui.completed, completed)
                    eq(ui.buildJob, job)
                    if mode ~= "queue" then
                        eq(ui.presentation, status)
                    end
                    if mode == "paint" then
                        eq(ui.offset, 9)
                        eq(private(ui.Render, "setterLedger"), ledger)
                        check(not ui.retained)
                        check(
                            ledger.epoch ~= private(ui.Render, "writeEpoch"),
                            "old continuation dirties physical reuse"
                        )
                        ui:ScrollTo(12)
                        check(not ui.retained)
                        local fast = surface(ui)
                        check(ui:Render())
                        equivalent(surface(ui), fast)
                    elseif mode == "queue" then
                        frame(ui)
                        if throws and boundary ~= "clock" then
                            check(ui.retained)
                            eq(ui.offset, 3)
                        else
                            eq(ui.offset, 17)
                            check(not ui.retained)
                        end
                    elseif mode == "build" or mode == "source" then
                        check(job)
                        settle()
                    else
                        check(not ui.frame.shown)
                    end
                end
            end
        end
    end)
    case("U19 lifecycle source retirement cancels wheel; retained bursts coalesce strictly " .. path, function()
        for _, mode in ipairs({ "hide", "retain", "stop", "drop", "source", "publication" }) do
            local ui, _, c, _, _, ns, settle = newview(48, path)
            wheel(ui)
            if mode == "hide" then
                ui.frame:Hide()
                ui.frame.scripts.OnHide(ui.frame)
            elseif mode == "retain" then
                ui:Retain("test")
            elseif mode == "stop" then
                ui:StopBuild()
            elseif mode == "drop" then
                ui:DropCompleted()
            elseif mode == "source" then
                c.db = ns.Storage.New()
            else
                ui:Refresh()
                settle()
            end
            frame(ui)
            eq(ui.offset, 0, "stale wheel cannot revive " .. mode)
        end
        local ui, e, c, _, _, ns = newview(48, path)
        ui:Retain("test")
        local s = measured(ui, e, c, ns, function()
            for _ = 1, 5 do
                wheel(ui)
            end
            eq(ui.offset, 0)
            frame(ui)
        end)
        eq(s.Render, 1)
        eq(ui.offset, 15)
        check(s.Check > 64, "retained remains strict")
    end)
    case("U19 callback guards cover layout class colour and action scope " .. path, function()
        for _, boundary in ipairs({ "layout", "class", "action" }) do
            local ui, e, _, _, _, ns = newview(48, path)
            local fired = false
            local rows, job
            local t, key = e.UIParent, "GetWidth"
            if boundary == "class" then
                t, key = e.C_ClassColor, "GetClassColor"
            elseif boundary == "action" then
                t, key = ui.rowRange, "SetText"
            end
            local deletes = 0
            withHook(ns.Storage, "Delete", function(old)
                return function(...)
                    deletes = deletes + 1
                    return old(...)
                end
            end, function()
                withHook(t, key, function(old)
                    return function(...)
                        if not fired then
                            fired = true
                            if boundary == "action" then
                                -- In-place options may be passively stale until final certification;
                                -- actions independently reject them and cannot inherit paint scope.
                                ui.options.character = "no-match"
                                ui.selected = ui.rows[1]
                                ui:Lifecycle("delete", false)
                                eq(ui.confirmation, nil)
                            else
                                ui.options.character = "u19-3"
                                ui:Refresh()
                            end
                            rows, job = ui.rows, ui.buildJob
                        end
                        return old(...)
                    end
                end, function()
                    ui:ScrollTo(3)
                end)
            end)
            check(fired, boundary)
            eq(deletes, 0)
            eq(ui.rows, rows)
            eq(ui.buildJob, job)
            check(job)
        end
    end)
    case("U19 effect growth cannot scale ready root work and flat ledger mileage " .. path, function()
        local ui, e, c, _, root, ns = newview(96, path)
        local verify = unchanged(root, c.fresh, ui.rows)
        local base = measured(ui, e, c, ns, function()
            ui:ScrollTo(3)
        end)
        local probe = e.CreateFrame("Frame")
        local writes = 0
        local args = { n = 1, "same" }
        local method = "SetTexture"
        for _, key in ipairs({ "SetTexture", "SetAtlas", "Show", "SetShown" }) do
            probe[key] = function()
                writes = writes + 1
                return true
            end
        end
        withHook(ui, "Layout", function(old)
            return function(self, draw, guard)
                old(self, draw, guard)
                for _ = 1, 100 do
                    draw(probe, "SetSize", 10, 14)
                end
                draw(probe, method, unpack(args, 1, args.n))
            end
        end, function()
            local s = measured(ui, e, c, ns, function()
                ui:ScrollTo(6)
            end)
            eq(s.Check, base.Check, "100 extra effects no extra root scans")
            check(s.widget > base.widget + 90)
            local before = writes
            ui:ScrollTo(9)
            eq(writes, before, "successful tuple reuse")
            args = { n = 2, "same", nil }
            ui:ScrollTo(12)
            eq(writes, before + 1, "arity exact")
            method = "SetAtlas"
            ui:ScrollTo(15)
            eq(writes, before + 2, "texture alias exact")
            method = "SetTexture"
            ui:ScrollTo(18)
            eq(writes, before + 3, "alias invalidates prior texture")
            probe.SetTexture = function()
                writes = writes + 1
                return false
            end
            ui:ScrollTo(21)
            ui:ScrollTo(24)
            eq(writes, before + 5, "false setter retries")
            probe.SetTexture = function()
                writes = writes + 1
                return true
            end
            for i = 1, 120 do
                ui:ScrollTo((i * 3) % 85)
            end
            local l = private(ui.Render, "setterLedger")
            check(l and l.valid)
            eq(l.seen, nil)
            check(l.entries <= 4096 and l.widgets <= 2048, "no mileage history")
            for _, values in pairs(l.settings) do
                for _, entry in pairs(values) do
                    check(type(entry.fn) == "function" and entry.n <= 4)
                end
            end
        end)
        verify()
    end)
end
print(
    string.format(
        "U19 legacy ready: %d groups passed; %d failed; %d assertions (mocked local only)",
        passed,
        failed,
        checks
    )
)
if failed > 0 then
    os.exit(1)
end
