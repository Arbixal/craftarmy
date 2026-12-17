-- U16b private fixtures / actual production callbacks, not native latency evidence.
local function run()
    local Runtime = assert(loadfile("tests/fixtures/viewport_runtime.lua"))()
    local Scroll = assert(loadfile("tests/fixtures/viewport_scroll.lua"))()
    local NS = Runtime.Modules()
    local h = Runtime.NewHarness()
    local check, eq, case = h.check, h.eq, h.case
    local refreshBindings = Runtime.BindRefresh({ ns = NS, check = check, eq = eq })
    local C, S, V = refreshBindings.C, refreshBindings.S, refreshBindings.V
    local unchanged, withHook, pending = refreshBindings.unchanged, refreshBindings.withHook, refreshBindings.pending
    local fixture, identity, specs = refreshBindings.fixture, refreshBindings.identity, refreshBindings.specs
    local write, fallen, indicators, frozenCalls =
        refreshBindings.write, refreshBindings.fallen, refreshBindings.indicators, refreshBindings.frozenCalls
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
    local rich, uiProof, wheel = scrollBindings.rich, scrollBindings.uiProof, scrollBindings.wheel
    local function measure(ui, e, c, prime, body)
        local armed = false
        local s = {
            widget = 0,
            Check = 0,
            Active = 0,
            Read = 0,
            Copy = 0,
            heavy = 0,
            Clock = 0,
            Estimate = 0,
            build = 0,
            identity = 0,
            paints = 0,
            methods = {},
        }
        local restores = {}
        local function wrap(t, k, fn)
            local old = t[k]
            check(type(old) == "function", k)
            t[k] = fn(old)
            restores[#restores + 1] = function()
                t[k] = old
            end
        end
        local m = getmetatable(e.UIParent).__index
        local names = {}
        for k, v in pairs(m) do
            if type(v) == "function" then
                names[#names + 1] = k
            end
        end
        for _, k in ipairs(names) do
            wrap(m, k, function(old)
                return function(w, ...)
                    if armed then
                        s.widget = s.widget + 1
                        s.methods[k] = (s.methods[k] or 0) + 1
                        if w == ui.rowRange and k == "SetText" then
                            s.paints = s.paints + 1
                        end
                    end
                    return old(w, ...)
                end
            end)
        end
        for _, k in ipairs({ "Check", "Active", "Read" }) do
            wrap(S, k, function(old)
                return function(...)
                    if armed then
                        s[k] = s[k] + 1
                    end
                    return old(...)
                end
            end)
        end
        wrap(C, "Copy", function(old)
            return function(v, ...)
                if armed then
                    s.Copy = s.Copy + 1
                    if v ~= ui.options then
                        s.heavy = s.heavy + 1
                    end
                end
                return old(v, ...)
            end
        end)
        wrap(c, "Now", function(old)
            return function(...)
                if armed then
                    s.Clock = s.Clock + 1
                end
                return old(...)
            end
        end)
        wrap(V, "ConcentrationEstimate", function(old)
            return function(...)
                if armed then
                    s.Estimate = s.Estimate + 1
                end
                return old(...)
            end
        end)
        for _, k in ipairs({ "NewBuildJob", "Row", "Build" }) do
            wrap(V, k, function(old)
                return function(...)
                    if armed then
                        s.build = s.build + 1
                    end
                    return old(...)
                end
            end)
        end
        wrap(S, "NewIterator", function(old)
            return function(...)
                if armed then
                    s.build = s.build + 1
                end
                return old(...)
            end
        end)
        wrap(table, "sort", function(old)
            return function(...)
                if armed then
                    s.build = s.build + 1
                end
                return old(...)
            end
        end)
        wrap(e, "UnitGUID", function(old)
            return function(...)
                if armed then
                    s.identity = s.identity + 1
                end
                return old(...)
            end
        end)
        local ok, why = xpcall(function()
            if prime then
                check(ui:Render(), "full test-only instrumentation priming outside measurement")
            end
            armed = true
            body(s)
            armed = false
        end, debug.traceback)
        for n = #restores, 1, -1 do
            restores[n]()
        end
        assert(ok, why)
        return s
    end
    local function bounded(s, paints, queuedRequests)
        eq(s.Clock, paints, "shared clocks")
        eq(s.paints, paints, "actual range paints")
        eq(s.Active, 0)
        eq(s.Read, 0)
        eq(s.heavy, 0)
        eq(s.build, 0)
        eq(s.identity, 0)
        check(s.Estimate <= 12 * paints)
        check(s.Copy <= 3 * paints + (queuedRequests or 0), "one small snapshot per extra queued request")
        check(s.Check <= 2 * s.widget + 256 * paints, "full guards on real native boundaries")
    end
    case("U16b actual warmed48/96 wheel5 rejects redundant native widget workload", function()
        local previous
        for _, count in ipairs({ 48, 96 }) do
            local ui, e, c, _, root = rich(count)
            local proof = uiProof(ui, c, root)
            local reuse = { unpack(ui.widgets) }
            local deltas = {}
            local s = measure(ui, e, c, true, function(total)
                for _ = 1, 5 do
                    local before = {}
                    for k, v in pairs(total) do
                        if type(v) == "number" then
                            before[k] = v
                        end
                    end
                    wheel(ui)
                    ui.frame.scripts.OnUpdate(ui.frame, 0)
                    local d = {}
                    for k, v in pairs(total) do
                        if type(v) == "number" then
                            d[k] = v - before[k]
                        end
                    end
                    deltas[#deltas + 1] = d
                end
            end)
            print(
                string.format(
                    "U16b wheel rows=%d widgets=%d Check=%d Active=%d Read=%d Copy=%d heavy=%d "
                        .. "Clock=%d Estimate=%d",
                    count,
                    s.widget,
                    s.Check,
                    s.Active,
                    s.Read,
                    s.Copy,
                    s.heavy,
                    s.Clock,
                    s.Estimate
                )
            )
            for _, d in ipairs(deltas) do
                bounded(d, 1)
            end
            bounded(s, 5)
            check(s.widget <= 5500, "native widget ceiling rejects U16a: " .. s.widget)
            check(s.Check <= 13000, "root-check ceiling rejects U16a: " .. s.Check)
            if previous then
                eq(s.widget, previous.widget)
                eq(s.Check, previous.Check)
            end
            previous = s
            eq(#ui.widgets, 12)
            for n, w in ipairs(reuse) do
                eq(ui.widgets[n], w)
            end
            proof()
        end
    end)
    case("U16b actual warmed native Check workload rejects U16a independently", function()
        local ui, e, c = rich(48)
        local s = measure(ui, e, c, true, function()
            for _ = 1, 5 do
                wheel(ui)
                ui.frame.scripts.OnUpdate(ui.frame, 0)
            end
        end)
        check(s.Check <= 13000, "root-check ceiling rejects U16a: " .. s.Check)
    end)
    local function up(fn, name)
        for n = 1, 100 do
            local k, v = debug.getupvalue(fn, n)
            if not k then
                break
            end
            if k == name then
                return v
            end
        end
        error("private upvalue unavailable " .. name)
    end
    local function ledger(ui)
        return up(ui.Render, "setterLedger")
    end
    local function withDraw(ui, fn, body)
        withHook(ui, "Layout", function(old)
            return function(self, draw)
                local result = old(self, draw)
                if draw then
                    fn(draw)
                end
                return result
            end
        end, body)
    end
    local function same(a, b)
        if type(a) ~= type(b) then
            return false
        end
        if type(a) ~= "table" then
            return a == b
        end
        for k, v in pairs(a) do
            if not same(v, b[k]) then
                return false
            end
        end
        for k in pairs(b) do
            if a[k] == nil then
                return false
            end
        end
        return true
    end
    local function surface(ui)
        local out = { range = ui.rowRange.text, offset = ui.offset, rows = {} }
        local function props(w)
            local x = {
                text = w.text,
                shown = w.shown,
                width = w.width,
                height = w.height,
                value = w.value,
                texture = w.texture,
                atlas = w.atlas,
                font = w.font,
                style = w.style,
                points = {},
            }
            for n, p in ipairs(w.points) do
                x.points[n] = {}
                for k, v in pairs(p) do
                    x.points[n][k] = type(v) == "table" and tostring(v) or v
                end
            end
            return x
        end
        for i, w in ipairs(ui.widgets) do
            local x = { row = w.row and w.row.key, shown = w.shown, cells = {}, bars = {} }
            out.rows[i] = x
            for n, cell in ipairs(w.cells) do
                local a = {}
                x.cells[n] = a
                for _, k in ipairs({
                    "label",
                    "fill",
                    "bar",
                    "estimate",
                    "currentDot",
                    "itemBorder",
                    "itemIcon",
                    "qualityIcon",
                    "qualityDigit",
                    "qualityFrame",
                    "statLetter",
                    "statBacking",
                    "enchantBadge",
                }) do
                    if cell[k] then
                        a[k] = props(cell[k])
                    end
                end
            end
            for n, b in ipairs(w.bars) do
                x.bars[n] = { props(b), props(b.label) }
            end
        end
        return assert(C.Copy(out))
    end
    local whitelist = {
        "SetText",
        "SetTextColor",
        "SetFont",
        "SetBackdropBorderColor",
        "SetStatusBarColor",
        "SetEnabled",
        "SetScale",
        "SetColorTexture",
        "SetTexture",
        "SetAtlas",
        "SetShown",
        "Show",
        "Hide",
    }
    case("U16b each whitelisted setter elides only identical method function scalar tuples", function()
        local ui, e, _ = rich(48)
        local probes, calls = {}, {}
        for _, name in ipairs(whitelist) do
            local p = e.CreateFrame("Frame")
            probes[name] = p
            calls[name] = 0
            p[name] = function(w, ...)
                calls[name] = calls[name] + 1
                w.arguments = { n = select("#", ...), ... }
                return nil
            end
        end
        withDraw(ui, function(draw)
            for _, name in ipairs(whitelist) do
                draw(probes[name], name, "scalar", false, nil, 1)
            end
        end, function()
            check(ui:Render())
            for _, name in ipairs(whitelist) do
                eq(calls[name], 1)
            end
            ui:ScrollTo(1)
            for _, name in ipairs(whitelist) do
                eq(calls[name], 1, "elided " .. name)
            end
            ui:Render()
            for _, name in ipairs(whitelist) do
                eq(calls[name], 2, "direct always native " .. name)
            end
            local p = probes.SetFont
            p.SetFont = function(_, ...)
                local _ = ...
                calls.SetFont = calls.SetFont + 1
                return true
            end
            ui:ScrollTo(2)
            eq(calls.SetFont, 3, "changed function forces actual call")
            ui:ScrollTo(3)
            eq(calls.SetFont, 3, "success true now cached")
        end)
    end)
    case("U16b excluded setters getters geometry and slider callbacks always call native methods", function()
        local ui, e, _ = rich(48)
        local p = e.CreateFrame("Frame")
        local calls = {}
        local excluded = {
            "SetValue",
            "SetMinMaxValues",
            "GetText",
            "GetStringWidth",
            "GetStatusBarTexture",
            "SetScript",
            "SetPoint",
            "ClearAllPoints",
            "SetWidth",
            "SetHeight",
            "SetSize",
            "IsShown",
        }
        for _, name in ipairs(excluded) do
            p[name] = function()
                calls[name] = (calls[name] or 0) + 1
            end
        end
        local slider = 0
        withHook(ui.scrollbar, "SetValue", function(old)
            return function(w, ...)
                slider = slider + 1
                return old(w, ...)
            end
        end, function()
            withDraw(ui, function(draw)
                for _, name in ipairs(excluded) do
                    draw(p, name)
                end
            end, function()
                ui:Render()
                ui:ScrollTo(1)
                ui:ScrollTo(2)
                for _, name in ipairs(excluded) do
                    eq(calls[name], 3, "excluded " .. name)
                end
                eq(slider, 3, "real slider dispatch still fires while feedback guarded")
            end)
        end)
    end)
    case("U16b scalar argument nil false and explicit arity plus texture and visibility aliases", function()
        local ui, e, _ = rich(48)
        local p = e.CreateFrame("Frame")
        local calls = 0
        local args = { n = 1, "same" }
        local method = "SetTexture"
        for _, key in ipairs({ "SetTexture", "SetAtlas", "SetColorTexture", "Show", "Hide", "SetShown" }) do
            p[key] = function(w, ...)
                calls = calls + 1
                w.native = { method = key, n = select("#", ...), ... }
                return true
            end
        end
        withDraw(ui, function(draw)
            draw(p, method, unpack(args, 1, args.n))
        end, function()
            ui:Render()
            eq(calls, 1)
            ui:ScrollTo(1)
            eq(calls, 1)
            args = { n = 2, "same", nil }
            ui:ScrollTo(2)
            eq(calls, 2, "trailing nil arity distinct")
            ui:ScrollTo(3)
            eq(calls, 2)
            args = { n = 2, "same", false }
            ui:ScrollTo(4)
            eq(calls, 3, "false not nil")
            method = "SetAtlas"
            ui:ScrollTo(5)
            eq(calls, 4, "texture alias changes method")
            method = "SetColorTexture"
            ui:ScrollTo(6)
            eq(calls, 5)
            method = "SetTexture"
            ui:ScrollTo(7)
            eq(calls, 6, "old texture not borrowed after aliases")
            args = { n = 0 }
            method = "Show"
            ui:ScrollTo(8)
            eq(calls, 7)
            ui:ScrollTo(9)
            eq(calls, 7)
            method = "SetShown"
            args = { n = 1, true }
            ui:ScrollTo(10)
            eq(calls, 8, "visibility alias exact method required")
            method = "Hide"
            args = { n = 0 }
            ui:ScrollTo(11)
            eq(calls, 9)
            method = "Show"
            ui:ScrollTo(12)
            eq(calls, 10, "old Show invalidated by Hide")
        end)
    end)
    case("U16b failed font texture false other results retry and invalidate previous alias knowledge", function()
        for _, name in ipairs({ "SetFont", "SetTexture" }) do
            for _, result in ipairs({ false, 17, "not-success" }) do
                local ui, e, _ = rich(48)
                local p = e.CreateFrame("Frame")
                local calls = 0
                local answer = result
                p[name] = function()
                    calls = calls + 1
                    return answer
                end
                withDraw(ui, function(draw)
                    draw(p, name, "same")
                end, function()
                    ui:Render()
                    ui:ScrollTo(1)
                    ui:ScrollTo(2)
                    eq(calls, 3, "unsuccessful writes always retry")
                    answer = true
                    ui:ScrollTo(3)
                    eq(calls, 4)
                    ui:ScrollTo(4)
                    eq(calls, 4, "successful retry retained")
                end)
            end
        end
        local ui, e, _ = rich(48)
        local p = e.CreateFrame("Frame")
        local calls = 0
        p.SetTexture = function()
            calls = calls + 1
            return true
        end
        p.SetAtlas = function()
            return false
        end
        withDraw(ui, function(draw)
            draw(p, "SetTexture", "same")
            draw(p, "SetAtlas", "failed")
        end, function()
            ui:Render()
            ui:ScrollTo(1)
            eq(calls, 2, "failed alias invalidates old texture success")
        end)
    end)
    case("U16b unsupported tuples and ledger bounds decline reuse without failing valid UI", function()
        for _, mode in ipairs({ "table", "function", "five-args", "widgets", "entries" }) do
            local ui, e, _ = rich(48)
            local probes = {}
            local count = mode == "widgets" and 2050 or mode == "entries" and 500 or 1
            for n = 1, count do
                local p = e.CreateFrame("Frame")
                probes[n] = p
                for _, method in ipairs(whitelist) do
                    p[method] = function()
                        return true
                    end
                end
            end
            withDraw(ui, function(draw)
                if mode == "table" then
                    draw(probes[1], "SetTexture", {})
                elseif mode == "function" then
                    draw(probes[1], "SetTexture", function() end)
                elseif mode == "five-args" then
                    draw(probes[1], "SetTextColor", 1, 2, 3, 4, 5)
                else
                    for _, p in ipairs(probes) do
                        if mode == "widgets" then
                            draw(p, "Show")
                        else
                            for _, method in ipairs(whitelist) do
                                draw(p, method, 1, 2, 3, 4)
                            end
                        end
                    end
                end
            end, function()
                check(ui:Render(), "overbound UI still renders")
                eq(ledger(ui), nil, "no overbound reusable ledger")
                ui:ScrollTo(1)
                check(not ui.retained)
                eq(ledger(ui), nil)
            end)
        end
    end)
    case("U16b ledger stays flat bounded and independent of rows and scroll mileage", function()
        for _, count in ipairs({ 48, 96 }) do
            local ui, _, c, _, root = rich(count)
            local verify = uiProof(ui, c, root)
            for n = 1, 100 do
                ui:ScrollTo(n % (count - 12))
            end
            local l = ledger(ui)
            check(l and l.valid)
            eq(l.seen, nil, "no overlay/paint history retained")
            check(l.entries <= 4096 and l.widgets <= 2048)
            local entries, objects = 0, 0
            for w, settings in pairs(l.settings) do
                objects = objects + 1
                check(type(w) == "table", "opaque widget key")
                for group, x in pairs(settings) do
                    entries = entries + 1
                    check(type(group) == "string")
                    check(type(x.method) == "string" and type(x.fn) == "function")
                    check(x.n <= 4)
                    for n = 1, x.n do
                        check(type(x[n]) ~= "table" and type(x[n]) ~= "function")
                    end
                    eq(x.settings, nil)
                    eq(x.previous, nil)
                    eq(x.row, nil)
                end
            end
            eq(entries, l.entries)
            eq(objects, l.widgets)
            verify()
        end
    end)
    case("U16b cold full direct wrapped publication timer and selection paths never elide", function()
        local ui, e, c = rich(48)
        local cold = measure(ui, e, c, false, function()
            wheel(ui)
            ui.frame.scripts.OnUpdate(ui.frame, 0)
        end)
        check(cold.widget > 1500, "changed native identities cold paint writes all")
        local direct = measure(ui, e, c, true, function()
            ui:Render()
        end)
        check(direct.Active == 12 and direct.widget > 1500)
        local timer = measure(ui, e, c, true, function()
            ui.frame.scripts.OnUpdate(ui.frame, 30)
        end)
        check(timer.Active == 12 and timer.widget > 1500)
        local selection = measure(ui, e, c, true, function()
            local cell = ui.widgets[1].cells[V.index.Name]
            cell.scripts.OnMouseDown(cell, "LeftButton")
        end)
        check(selection.Active == 12 and selection.widget > 1500)
        withHook(ui, "Render", function(old)
            return function(self)
                return old(self)
            end
        end, function()
            local wrapped = measure(ui, e, c, true, function()
                for _ = 1, 5 do
                    wheel(ui)
                    ui.frame.scripts.OnUpdate(ui.frame, 0)
                end
            end)
            eq(wrapped.Active, 0, "transparent wrapper retains U16a eligibility path")
            check(wrapped.widget > 9000, "opaque wrapper conservatively writes full native state")
        end)
    end)
    case("U16b warmed and cold complete surfaces and tooltips match forced direct Render", function()
        for _, time in ipairs({ 200, 0, 99, 1000000, false }) do
            local ui, e, c, st, root = rich(48)
            st.at = time
            local verify = uiProof(ui, c, root)
            ui:Render()
            for _, offset in ipairs({ 1, 7, 0, 21 }) do
                ui:ScrollTo(offset)
                local fast = surface(ui)
                local cell = ui.widgets[1].cells[V.index.Tool]
                local tooltips = {}
                for _, shift in ipairs({ false, true }) do
                    e.IsShiftKeyDown = function()
                        return shift
                    end
                    cell.scripts.OnEnter(cell)
                    tooltips[shift and "shift" or "normal"] =
                        { lines = assert(C.Copy(e.GameTooltip.lines)), link = e.GameTooltip.link }
                end
                check(ui:Render())
                check(same(surface(ui), fast), "native full surface agrees at " .. tostring(time))
                for _, shift in ipairs({ false, true }) do
                    e.IsShiftKeyDown = function()
                        return shift
                    end
                    cell.scripts.OnEnter(cell)
                    check(
                        same(
                            tooltips[shift and "shift" or "normal"],
                            { lines = e.GameTooltip.lines, link = e.GameTooltip.link }
                        )
                    )
                end
            end
            verify()
        end
    end)
    case("U16b mixed N/A class gear bars selection and invalid clocks agree with full restoration", function()
        local ui, e, c, st, root, settle = fixture()
        e.RAID_CLASS_COLORS = { MAGE = { r = 0.2, g = 0.4, b = 0.9 } }
        check(
            S.Apply(
                c.db,
                { guid = "own", name = "Fixture", realm = "Fixture", classToken = "MAGE" },
                identity(specs[2]),
                {
                    tool = C.Observation("observed", {
                        slot = 20,
                        role = "tool",
                        exists = true,
                        metadataReady = true,
                        itemID = 123,
                        link = "item:123:8005:0",
                        icon = 123,
                        rarity = 3,
                        rank = 4,
                        enchant = { status = "observed", present = true, id = 8005, category = "Multicraft" },
                        toolStat = {
                            status = "observed",
                            source = "C_Item.GetItemStats:unenchant-link-v1",
                            attemptedAt = 100,
                            observedAt = 100,
                            value = "Resourcefulness",
                        },
                    }, 100, "private visual fixture"),
                },
                100,
                "fixture"
            )
        )
        ui:Refresh()
        settle()
        local verify = uiProof(ui, c, root)
        for _, at in ipairs({ 200, 99, false }) do
            st.at = at
            ui:Render()
            for _, offset in ipairs({ 1, 3, 0, 20 }) do
                ui:ScrollTo(offset)
                local optimized = surface(ui)
                ui:Render()
                check(same(surface(ui), optimized), "class/gear/N/A surface")
                ui.selected = ui.widgets[2].row
                ui:Render()
                optimized = surface(ui)
                ui:Render()
                check(same(surface(ui), optimized), "selected highlight restored")
            end
        end
        verify()
    end)
    local function atUnwrapped(_, c, t, key, action, body)
        local armed, fired = false, false
        withHook(c, "Now", function(old)
            return function(...)
                armed = true
                return old(...)
            end
        end, function()
            withHook(t, key, function(old)
                return function(...)
                    local result = { old(...) }
                    if armed and not fired then
                        fired = true
                        action()
                    end
                    return unpack(result)
                end
            end, body)
        end)
        check(fired, "unwrapped ready paint reached " .. key)
    end
    case("U16b source root context revision token options GUID rows drift revokes ledger", function()
        for _, mode in ipairs({
            "source",
            "root",
            "context",
            "fresh",
            "serial",
            "collector-revision",
            "store-revision",
            "options",
            "options-ref",
            "GUID",
            "rows",
            "completed",
            "token",
        }) do
            local ui, _, c, _, root = fixture()
            ui:ScrollTo(1)
            check(ledger(ui), "successful fast seed")
            local t, key = S, "Check"
            if mode == "token" then
                t, key = S, "Token"
            end
            if mode == "token" then
                local armed = false
                withHook(c, "Now", function(old)
                    return function(...)
                        armed = true
                        return old(...)
                    end
                end, function()
                    withHook(S, "Token", function(old)
                        return function(...)
                            if armed then
                                return {}
                            end
                            return old(...)
                        end
                    end, function()
                        ui:ScrollTo(2)
                    end)
                end)
            else
                atUnwrapped(ui, c, t, key, function()
                    if mode == "source" then
                        c.db = S.New()
                    elseif mode == "root" then
                        root.characters = {}
                    elseif mode == "context" then
                        ui.completed.context = { db = c.db }
                    elseif mode == "fresh" then
                        c.fresh = {}
                    elseif mode == "serial" then
                        c.serial = c.serial + 1
                    elseif mode == "collector-revision" then
                        c.revision = c.revision + 1
                    elseif mode == "store-revision" then
                        write(c, "unspent", C.Observation("observed", 1, 201, "private revision"))
                    elseif mode == "options" then
                        ui.options.character = "none"
                    elseif mode == "options-ref" then
                        ui.options = assert(C.Copy(ui.options))
                    elseif mode == "GUID" then
                        ui.options.currentPlayerGUID = "other"
                    elseif mode == "rows" then
                        ui.rows = {}
                    else
                        ui.completed = { rows = ui.rows, context = ui.completed.context }
                    end
                end, function()
                    ui:ScrollTo(2)
                end)
            end
            eq(ledger(ui), nil, mode .. " revoked reusable setters")
            fallen(ui)
        end
    end)
    case("U16b Retain Stop Drop hide pending and cancel remove ledger before demotion", function()
        for _, mode in ipairs({ "retain", "stop", "drop", "hide", "pending", "cancel" }) do
            local ui, _, _, _, _, _ = fixture()
            ui:ScrollTo(1)
            check(ledger(ui))
            if mode == "retain" then
                ui:Retain("private retention")
            elseif mode == "stop" then
                ui:StopBuild()
            elseif mode == "drop" then
                ui:DropCompleted()
            elseif mode == "hide" then
                ui.frame:Hide()
                ui.frame.scripts.OnHide(ui.frame)
            else
                ui:Refresh()
                if mode == "cancel" then
                    ui:StopBuild()
                end
            end
            eq(ledger(ui), nil, "no reusable ledger " .. mode)
            if mode == "pending" then
                check(ui.widgets[1].cells[V.index.Name].currentDot.shown, "validated pending continuity stays visible")
            elseif mode ~= "stop" then
                fallen(ui)
            end
        end
    end)
    case("U16b native failures and queue then throw retain old semantics without partial ledger", function()
        for _, boundary in ipairs({ "Check", "Token", "Widget", "Clock" }) do
            local ui, _, c, _, root, _ = fixture()
            local verify = unchanged(root)
            local t, key = S, boundary
            if boundary == "Widget" then
                t, key = ui.rowRange, "SetText"
            elseif boundary == "Clock" then
                t, key = c, "Now"
            end
            atUnwrapped(ui, c, t, key, function()
                if boundary == "Widget" or boundary == "Clock" then
                    ui:QueueScroll(17)
                end
                error("private unwrapped " .. boundary .. " fault")
            end, function()
                ui:ScrollTo(1)
            end)
            if boundary == "Clock" then
                check(not ui.retained)
                eq(ui.widgets[1].row, ui.rows[2])
                for _, w in ipairs(ui.widgets) do
                    check(not w.cells[V.index.Concentration].estimate.shown)
                end
                ui.frame.scripts.OnUpdate(ui.frame, 0)
                eq(ui.offset, 17, "protected clock keeps latest queue")
            else
                eq(ledger(ui), nil)
                fallen(ui)
                check(ui.retained)
                ui.frame.scripts.OnUpdate(ui.frame, 0)
                eq(ui.offset, 1, "native failure clears same-view queue")
            end
            verify()
        end
    end)
    case("U16b source clock token and setter reentry preserve newer paint build queue hide source state", function()
        for _, boundary in ipairs({ "Check", "Token", "Clock", "Widget" }) do
            for _, mode in ipairs({ "paint", "build", "queue", "hide", "source" }) do
                local ui, _, c, _, _, settle = fixture()
                local t, key = S, boundary
                if boundary == "Clock" then
                    t, key = c, "Now"
                elseif boundary == "Widget" then
                    t, key = ui.rowRange, "SetText"
                end
                local rows, completed, job, status, newLedger
                atUnwrapped(ui, c, t, key, function()
                    if mode == "paint" then
                        ui:ScrollTo(9)
                    elseif mode == "build" then
                        ui.options.character = "alt3"
                        ui:Refresh()
                    elseif mode == "queue" then
                        ui:QueueScroll(17)
                    elseif mode == "hide" then
                        ui.frame:Hide()
                        ui.frame.scripts.OnHide(ui.frame)
                    else
                        c.db = S.New()
                        ui:Refresh()
                    end
                    rows, completed, job, status, newLedger =
                        ui.rows, ui.completed, ui.buildJob, ui.presentation, ledger(ui)
                end, function()
                    ui:ScrollTo(1)
                end)
                eq(ui.rows, rows)
                eq(ui.completed, completed)
                eq(ui.buildJob, job)
                eq(ui.presentation, status)
                if mode == "paint" then
                    eq(ledger(ui), newLedger)
                    eq(ui.offset, 9)
                    check(not ui.retained)
                elseif mode == "queue" then
                    ui.frame.scripts.OnUpdate(ui.frame, 0)
                    eq(ui.offset, 17)
                elseif mode == "hide" then
                    eq(ledger(ui), nil)
                    fallen(ui)
                else
                    check(job)
                    eq(ledger(ui), nil)
                    settle()
                end
            end
        end
    end)
    case(
        "U16b native continuation writes after newer successful paint invalidate epoch without erasing owner",
        function()
            for _, nested in ipairs({ "fast", "direct" }) do
                for _, throws in ipairs({ false, true }) do
                    local ui, e, c, _, root = rich(48)
                    local verify = uiProof(ui, c, root)
                    local p = e.CreateFrame("Frame")
                    local calls = 0
                    p.SetText = function(w, v)
                        calls = calls + 1
                        w.text = v
                    end
                    withDraw(ui, function(draw)
                        draw(p, "SetText", "current physical state")
                    end, function()
                        local armed, fired = false, false
                        local saved, rows, completed, job, status
                        withHook(ui.rowRange, "SetText", function(old)
                            return function(w, ...)
                                if armed and not fired then
                                    fired = true
                                    if nested == "fast" then
                                        ui:ScrollTo(9)
                                    else
                                        ui:Render()
                                    end
                                    saved, rows, completed, job, status =
                                        ledger(ui), ui.rows, ui.completed, ui.buildJob, ui.presentation
                                    local result = old(w, ...)
                                    -- Opaque side effect AFTER new success.
                                    p:SetText("older resumed native continuation")
                                    if throws then
                                        error("private resumed old native throw")
                                    end
                                    return result
                                end
                                return old(w, ...)
                            end
                        end, function()
                            ui:Render()
                            armed = true
                            ui:ScrollTo(1)
                            check(fired and saved)
                            eq(ledger(ui), saved, "newer ledger object preserved")
                            eq(ui.rows, rows)
                            eq(ui.completed, completed)
                            eq(ui.buildJob, job)
                            eq(ui.presentation, status)
                            check(
                                saved.epoch ~= up(ui.Render, "writeEpoch"),
                                "retired body return invalidates physical reuse"
                            )
                            eq(p.text, "older resumed native continuation")
                            local before = calls
                            ui:ScrollTo(ui.offset + 1)
                            check(calls > before, "next cold paint must really restore unchanged property")
                            eq(p.text, "current physical state")
                            check(not ui.retained)
                            local fast = surface(ui)
                            ui:Render()
                            check(same(surface(ui), fast))
                        end)
                    end)
                    verify()
                end
            end
        end
    )
    case("U16b opaque before and after entry wrapper continuations invalidate newer ledger epoch", function()
        for _, entry in ipairs({ "before", "after" }) do
            for _, throws in ipairs({ false, true }) do
                local ui, e, _, _, _ = rich(48)
                local production = ui.Render
                local p = e.CreateFrame("Frame")
                local calls = 0
                p.SetText = function(w, v)
                    calls = calls + 1
                    w.text = v
                end
                withDraw(ui, function(draw)
                    draw(p, "SetText", "current")
                end, function()
                    ui:Render()
                    local newer, rows, completed, job, status
                    ui.Render = function(self)
                        self.Render = production
                        if entry == "after" then
                            production(self)
                        end
                        self:ScrollTo(9)
                        newer, rows, completed, job, status =
                            ledger(self), self.rows, self.completed, self.buildJob, self.presentation
                        p:SetText("old opaque continuation")
                        if throws then
                            error("private opaque continuation throw")
                        end
                        return true
                    end
                    local ok = pcall(ui.ScrollTo, ui, 1)
                    eq(ok, not throws)
                    eq(ui.Render, production)
                    check(newer)
                    eq(ledger(ui), newer)
                    eq(ui.rows, rows)
                    eq(ui.completed, completed)
                    eq(ui.buildJob, job)
                    eq(ui.presentation, status)
                    check(
                        newer.epoch ~= up(production, "writeEpoch"),
                        "opaque dispatch must invalidate after return/throw"
                    )
                    local before = calls
                    ui:ScrollTo(10)
                    check(calls > before)
                    eq(p.text, "current")
                    check(not ui.retained)
                end)
            end
        end
    end)
    case("U16b F1 stale forwarded dispatch preserves newer ledger source work owner and normal return", function()
        for _, queued in ipairs({ false, true }) do
            local ui, e, c, _, root = rich(48)
            local production = ui.Render
            local verify = uiProof(ui, c, root)
            local db = c.db
            local p = e.CreateFrame("Frame")
            local writes = 0
            p.SetText = function(w, v)
                writes = writes + 1
                w.text = v
            end
            withDraw(ui, function(draw)
                draw(p, "SetText", "current physical state")
            end, function()
                ui:Render()
                local newer, rows, completed, job, status, render, epoch
                local forwarded, afterForwardLedger, afterForwardEpoch
                ui.Render = function(self)
                    self.Render = production
                    self:ScrollTo(9)
                    newer, rows, completed, job, status =
                        ledger(self), self.rows, self.completed, self.buildJob, self.presentation
                    render = up(production, "renderVersion")
                    if queued then
                        self:QueueScroll(17)
                    end
                    p:SetText("old opaque continuation before forwarding")
                    epoch = up(production, "writeEpoch")
                    -- The older ownedCall ticket is still unconsumed. Forwarding it
                    -- must reject the stale owner BEFORE any ledger or entry-epoch write.
                    forwarded = production(self)
                    afterForwardLedger = ledger(self)
                    afterForwardEpoch = up(production, "writeEpoch")
                    return forwarded
                end
                check(pcall(ui.ScrollTo, ui, 1), "older wrapper returns normally")
                eq(forwarded, false, "stale production entry preserves original normal return")
                eq(afterForwardLedger, newer, "stale forward must not clear a newer successful ledger")
                eq(afterForwardEpoch, epoch, "rejected entry does not advance its own epoch")
                eq(ui.Render, production)
                check(newer)
                eq(ledger(ui), newer)
                eq(c.db, db)
                eq(newer.ready.db, db)
                eq(newer.context, completed.context)
                eq(ui.rows, rows)
                eq(ui.completed, completed)
                eq(ui.buildJob, job)
                eq(ui.presentation, status)
                eq(up(production, "renderVersion"), render, "older entry did not retire newer paint owner")
                eq(ui.offset, 9)
                check(not ui.retained)
                eq(up(production, "writeEpoch"), epoch + 1, "opaque retired parent still dirties physical reuse")
                check(newer.epoch ~= up(production, "writeEpoch"))
                local before = writes
                if queued then
                    ui.frame.scripts.OnUpdate(ui.frame, 0)
                    eq(ui.offset, 17, "newer queue survives stale forwarding")
                else
                    ui:ScrollTo(10)
                    eq(ui.offset, 10)
                end
                check(writes > before, "next cold paint restores physical state despite preserved newer ledger")
                eq(p.text, "current physical state")
                check(not ui.retained)
                local reads = 0
                withHook(S, "Active", function(old)
                    return function(...)
                        reads = reads + 1
                        return old(...)
                    end
                end, function()
                    check(ui:Render(), "later unowned direct Render has no older dispatch ticket")
                end)
                eq(reads, 12, "later direct Render still uses full source audit")
            end)
            verify()
        end
    end)
    case(
        "U16b full audit still rejects unchanged-token compact record and catalogue " .. "corruption after ledger hits",
        function()
            for _, mode in ipairs({ "record", "catalogue" }) do
                local ui, _, c, _, root = rich(48)
                ui:ScrollTo(3)
                ui:ScrollTo(0)
                check(ledger(ui))
                local row = ui.rows[1]
                local token = S.Token(c.db, row.guid, row.id)
                local g = root.characters[row.guid].professions[row.id].active
                if mode == "record" then
                    g.fields.skill.last.value.skillLevel = -1
                else
                    local found
                    for k, f in pairs(g.fields) do
                        if k:match("^tree:") then
                            root.catalogs[f.last.value.catalog].definition.paths[1].capacity = -1
                            found = true
                            break
                        end
                    end
                    check(found)
                end
                eq(S.Token(c.db, row.guid, row.id), token)
                local verify = unchanged(root)
                local reads = 0
                withHook(S, "Active", function(old)
                    return function(...)
                        reads = reads + 1
                        return old(...)
                    end
                end, function()
                    ui:Refresh()
                end)
                check(reads > 0 and reads <= 12)
                fallen(ui)
                eq(ledger(ui), nil)
                verify()
            end
        end
    )
    case("U16b successful nil FontString and full refresh frozen dot cyan after unwrapped paints", function()
        local ui, _, c, st, _, settle, step = fixture()
        write(
            c,
            "tool",
            C.Observation("observed", {
                slot = 20,
                role = "tool",
                exists = true,
                metadataReady = true,
                itemID = 123,
                link = "item:123:0:0",
                icon = 123, -- Authored intrinsic gear metadata.
            }, 201, "private nil icon fixture")
        )
        ui:Refresh()
        settle()
        ui:ScrollTo(3)
        ui:ScrollTo(0)
        check(ledger(ui))
        eq(ui.widgets[1].cells[V.index.Tool].label:GetText(), nil)
        local dot, estimate, label = indicators(ui)
        check(dot.shown and estimate.shown)
        local reads = 0
        withHook(S, "Active", function(old)
            return function(...)
                reads = reads + 1
                return old(...)
            end
        end, function()
            frozenCalls(dot, estimate, label, function()
                ui:Refresh()
            end)
            eq(reads, 12)
            local job = ui.buildJob
            local steps = job.steps
            for _ = 1, 3 do
                ui:Refresh()
                eq(ui.buildJob, job)
                eq(job.steps, steps)
                eq(reads, 12)
            end
        end)
        pending(ui)
        eq(ledger(ui), nil)
        local text = label.text
        st.at = 300
        while ui.buildJob do
            local job = ui.buildJob
            frozenCalls(dot, estimate, label, step, function()
                return ui.buildJob == job
            end)
            if ui.buildJob == job then
                eq(label.text, text)
                pending(ui)
            end
        end
        pending(ui)
        check(ledger(ui), "new publication seeds complete successful setter state")
    end)
    case("U16b drag coalescing wheel cancellation latest targets and unchanged offsets remain bounded", function()
        local ui, e, c, _, root = rich(96)
        local verify = uiProof(ui, c, root)
        local painted
        local s = measure(ui, e, c, true, function(total)
            for n = 1, 100 do
                ui.scrollbar.scripts.OnValueChanged(ui.scrollbar, 13 + n % 10)
            end
            local before = {}
            for k, v in pairs(total) do
                if type(v) == "number" then
                    before[k] = v
                end
            end
            ui.frame.scripts.OnUpdate(ui.frame, 30)
            painted = {}
            for k, v in pairs(total) do
                if type(v) == "number" then
                    painted[k] = v - before[k]
                end
            end
        end)
        bounded(painted, 1)
        eq(s.Clock, 1)
        eq(s.paints, 1)
        eq(s.Active, 0)
        eq(s.Read, 0)
        eq(s.heavy, 0)
        check(s.Copy <= 103, "100 existing queue snapshots plus paint options")
        eq(ui.offset, 13)
        print(
            string.format(
                "U16b drag100 totalWidget=%d totalCheck=%d totalCopy=%d paintWidget=%d "
                    .. "paintCheck=%d paintCopy=%d paints=%d",
                s.widget,
                s.Check,
                s.Copy,
                painted.widget,
                painted.Check,
                painted.Copy,
                s.paints
            )
        )
        s = measure(ui, e, c, true, function()
            for _ = 1, 1000 do
                ui:ScrollTo(ui.offset)
            end
        end)
        eq(s.Clock, 0)
        eq(s.paints, 0)
        eq(s.Active, 0)
        s = measure(ui, e, c, true, function()
            ui:QueueScroll(50)
            wheel(ui)
            ui.frame.scripts.OnUpdate(ui.frame, 0)
        end)
        bounded(s, 1, 1)
        eq(ui.offset, 16, "wheel cancels drag queue")
        verify()
    end)
    case("U16b actual collector handoff still audits and atomically replaces coherent concentration", function()
        local Collection = assert(loadfile("tests/fixtures/collection_continuity.lua"))()
        local CollectorWidgets = assert(loadfile("tests/fixtures/viewport_widgets.lua"))()
        local collectorBindings = Collection.New({ installWidgets = CollectorWidgets.Legacy })
        local setup, renew, otherNS = collectorBindings.setup, collectorBindings.renew, collectorBindings.NS
        local ui, c, st, _, root, _, _, frame, _, w = setup()
        local otherS = otherNS.Storage
        local reads = 0
        withHook(otherS, "Active", function(old)
            return function(...)
                reads = reads + 1
                return old(...)
            end
        end, function()
            ui:ScrollTo(3)
            ui:ScrollTo(0)
            eq(reads, 0)
            check(ledger(ui))
            local audited = false
            withHook(ui, "StartBuild", function(old)
                return function(self)
                    local before = reads
                    local result = old(self)
                    local audit = reads - before
                    check(audit <= 12)
                    audited = audited or audit > 0
                    return result
                end
            end, function()
                st.quantity = 150
                renew(c, st, 210, 220)
            end)
            check(audited, "successful collector handoff retains full visible source audit")
        end)
        local cell = w.cells[V.index.Concentration]
        check(w.cells[V.index.Name].currentDot.shown and cell.estimate.shown)
        eq(cell.label.text, "~160/1000")
        eq(ledger(ui), nil, "pending view has no successful ready setter ledger")
        local verify = unchanged(root)
        st.at = 300
        while ui.buildJob do
            frame()
            eq(cell.label.text, "~160/1000")
            ui.buildDriver.scripts.OnUpdate(ui.buildDriver, 0.016)
        end
        verify()
        eq(cell.label.text, "~240/1000")
        check(ledger(ui))
    end)
    -- U16b F2: physical lifecycle continuations after a newer successful publication.
    local function f2snapshot(ui, c, queued)
        local s = {
            ledger = ledger(ui),
            rows = ui.rows,
            completed = ui.completed,
            job = ui.buildJob,
            status = ui.presentation,
            db = c.db,
        }
        check(s.ledger and not ui.retained, "new successful publication has reusable setter state")
        if queued then
            ui:QueueScroll(17)
        end
        return s
    end
    local function f2restore(ui, c, s, target, queued)
        eq(ledger(ui), s.ledger, "lifecycle return preserves newer ledger object")
        eq(ui.rows, s.rows)
        eq(ui.completed, s.completed)
        eq(ui.buildJob, s.job)
        eq(ui.presentation, s.status)
        eq(c.db, s.db)
        local dirty = s.ledger.epoch ~= up(ui.Render, "writeEpoch")
        check(not target.shown, "older real native write physically hid newer property")
        if queued then
            ui.frame.scripts.OnUpdate(ui.frame, 0)
            eq(ui.offset, 17, "newer queued target survives lifecycle return")
        else
            ui:ScrollTo(1)
            eq(ui.offset, 1)
        end
        check(target.shown, "next actual ready scroll physically restores lifecycle-hidden property")
        check(dirty, "lifecycle/opaque return dirties physical-reuse epoch without erasing newer state")
        check(not ui.retained and not ui.buildJob)
    end
    case("U16b F2 direct DropCompleted older row Hide after newer publication restores next ready scroll", function()
        for _, throws in ipairs({ false, true }) do
            for _, queued in ipairs({ false, true }) do
                local ui, _, c, _, root, settle = rich(48)
                local verify = unchanged(root)
                local w = ui.widgets[1]
                local fired, s = false, nil
                withHook(w, "Hide", function(old)
                    return function(self, ...)
                        if not fired then
                            fired = true
                            ui:Refresh()
                            settle()
                            s = f2snapshot(ui, c, queued)
                            local result = old(self, ...)
                            if throws then
                                error("private F2 old Drop Hide throw")
                            end
                            return result
                        end
                        return old(self, ...)
                    end
                end, function()
                    ui:DropCompleted()
                end)
                check(fired)
                f2restore(ui, c, s, w, queued)
                verify()
            end
        end
    end)
    local function f2demotion(mode)
        for _, throws in ipairs({ false, true }) do
            local ui, _, c, _, root, settle = rich(48)
            local verify = unchanged(root)
            local label = ui.widgets[1].cells[V.index.Name].label
            local bad, fired, s = true, false, nil
            withHook(label, "GetText", function(old)
                return function(self, ...)
                    if bad then
                        bad = false
                        return false
                    end -- Deliberate invalid read selects real label.Hide cleanup.
                    return old(self, ...)
                end
            end, function()
                withHook(label, "Hide", function(old)
                    return function(self, ...)
                        if not fired then
                            fired = true
                            ui:Refresh()
                            settle()
                            s = f2snapshot(ui, c, true)
                            local result = old(self, ...)
                            if throws then
                                error("private F2 old demotion Hide throw")
                            end
                            return result
                        end
                        return old(self, ...)
                    end
                end, function()
                    if mode == "retain" then
                        ui:Retain("private direct retention")
                    else
                        local fault = false
                        withHook(ui.rowRange, "SetText", function(old)
                            return function(self, ...)
                                if not fault then
                                    fault = true
                                    error("private F2 initial direct Render fault")
                                end
                                return old(self, ...)
                            end
                        end, function()
                            eq(ui:Render(), false, "old direct Render reports failed paint")
                        end)
                        check(fault)
                    end
                end)
            end)
            check(fired)
            f2restore(ui, c, s, label, true)
            verify()
        end
    end
    case("U16b F2 Retain native demotion continues after newer successful publication", function()
        f2demotion("retain")
    end)
    case("U16b F2 direct Render error cleanup after protected body continues after " .. "newer publication", function()
        f2demotion("error")
    end)
    case("U16b F2 StopBuild native scheduler continuation preserves newer owner and cold restoration", function()
        for _, throws in ipairs({ false, true }) do
            local ui, _, c, _, root, settle = rich(48)
            local verify = unchanged(root)
            local w = ui.widgets[1]
            local driver = ui.buildDriver
            local fired, s = false, nil
            withHook(driver, "Hide", function(old)
                return function(self, ...)
                    if not fired then
                        fired = true
                        ui:Refresh()
                        settle()
                        s = f2snapshot(ui, c, true)
                        local result = old(self, ...)
                        -- Synthetic opaque scheduler continuation writes to a visible widget AFTER new publication.
                        w:Hide()
                        if throws then
                            error("private F2 old scheduler Hide throw")
                        end
                        return result
                    end
                    return old(self, ...)
                end
            end, function()
                local result = ui:StopBuild()
                check(type(result) == "number", "original version return preserved")
            end)
            check(fired)
            f2restore(ui, c, s, w, true)
            verify()
        end
    end)
    case(
        "U16b F2 opaque nonRender lifecycle pre-entry return and throw keep newer ledger but invalidate reuse",
        function()
            for _, method in ipairs({ "Retain", "StopBuild" }) do
                for _, throws in ipairs({ false, true }) do
                    local ui, _, c, _, root, settle = rich(48)
                    local verify = unchanged(root)
                    local production = ui[method]
                    local w = ui.widgets[1]
                    local fired, s = false, nil
                    ui[method] = function(self, ...)
                        local _ = ...
                        fired = true
                        self[method] = production
                        self:Refresh()
                        settle()
                        s = f2snapshot(self, c, true)
                        w:Hide() -- Older opaque continuation AFTER new paint, without entering production lifecycle.
                        if throws then
                            error("private F2 opaque lifecycle throw", 0)
                        end
                        return nil, false, nil
                    end
                    local ok, why
                    if method == "Retain" then
                        local fault = false
                        withHook(ui.rowRange, "SetText", function(old)
                            return function(self, ...)
                                if not fault then
                                    fault = true
                                    error("private F2 direct error requires owned Retain")
                                end
                                return old(self, ...)
                            end
                        end, function()
                            ok, why = pcall(ui.Render, ui)
                        end)
                        check(fault)
                    else
                        ok, why = pcall(ui.Refresh, ui)
                    end
                    eq(ok, not throws, "opaque lifecycle original return/throw behavior")
                    if throws then
                        eq(why, "private F2 opaque lifecycle throw", "error unchanged without added prefix")
                    end
                    check(fired)
                    eq(ui[method], production)
                    f2restore(ui, c, s, w, true)
                    verify()
                end
            end
        end
    )
    case("U16b F2 lifecycle wrapper preserves exact self args result arity nil false and error identity", function()
        local ui, _, _ = rich(48)
        local function pack(...)
            return { n = select("#", ...), ... }
        end
        for _, method in ipairs({ "DropCompleted", "Retain", "StopBuild" }) do
            local wrapper = ui[method]
            local index, original
            for n = 1, 100 do
                local name, value = debug.getupvalue(wrapper, n)
                if not name then
                    break
                end
                if name == "fn" then
                    index, original = n, value
                    break
                end
            end
            check(index and type(original) == "function", "private lifecycle finally wrapper exists " .. method)
            local before = up(ui.Render, "writeEpoch")
            local captured
            debug.setupvalue(wrapper, index, function(...)
                captured = pack(...)
                return nil, false, "value", nil
            end)
            local result = pack(wrapper(ui, "arg", nil, false))
            eq(captured.n, 4)
            eq(captured[1], ui)
            eq(captured[2], "arg")
            eq(captured[3], nil)
            eq(captured[4], false)
            eq(result.n, 4)
            eq(result[1], nil)
            eq(result[2], false)
            eq(result[3], "value")
            eq(result[4], nil)
            eq(up(ui.Render, "writeEpoch"), before + 1, "successful lifecycle result increments once")
            debug.setupvalue(wrapper, index, function()
                return
            end)
            result = pack(wrapper(ui))
            eq(result.n, 0, "zero results stay zero")
            local marker = { private = "error identity" }
            debug.setupvalue(wrapper, index, function()
                error(marker, 0)
            end)
            before = up(ui.Render, "writeEpoch")
            local ok, why = pcall(wrapper, ui, nil, false)
            eq(ok, false)
            eq(why, marker, "original thrown object unchanged")
            eq(up(ui.Render, "writeEpoch"), before + 1)
            debug.setupvalue(wrapper, index, original)
        end
    end)
    case("U16b F2 lifecycle native return cannot overwrite a newer pending build queue or status", function()
        local ui, _, _, _, root, settle = rich(48)
        local verify = unchanged(root)
        local w = ui.widgets[1]
        local fired, job, rows, completed, status = false, nil, nil, nil, nil
        withHook(w, "Hide", function(old)
            return function(self, ...)
                if not fired then
                    fired = true
                    ui:Refresh()
                    job, rows, completed, status = ui.buildJob, ui.rows, ui.completed, ui.presentation
                    check(job, "newer build is genuinely pending")
                    return old(self, ...)
                end
                return old(self, ...)
            end
        end, function()
            ui:DropCompleted()
        end)
        check(fired)
        eq(ui.buildJob, job)
        eq(ui.rows, rows)
        eq(ui.completed, completed)
        eq(ui.presentation, status)
        eq(ledger(ui), nil, "pending view never lends a ready setter ledger")
        settle()
        check(w.shown and ledger(ui))
        verify()
    end)
    local passed, failed, checks = h.counts()
    print(
        string.format(
            "U16b additive: %d groups passed; %d failed; %d assertions (synthetic, not " .. "native evidence)",
            passed,
            failed,
            checks
        )
    )
    return failed
end
if run() > 0 then
    os.exit(1)
end
