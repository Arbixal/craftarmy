-- U21 local production-callback/identity tests; not client/API/performance evidence.
io.stdout:setvbuf("no")
assert(#arg == 0 or (#arg == 1 and arg[1] == "--baseline"), "sole optional argument --baseline")
local baseline = arg[1] == "--baseline"
local function read(path)
    local f = assert(io.open(path, "rb"))
    local s = f:read("*a")
    f:close()
    return s
end
-- ONLY the inspected U19 helper prefix, never its case list. This one loader
-- substitution selects the frozen Dashboard ONLY; no module body changes.
local source = read("tests/legacy_ready_scroll.lua")
local prefix = source:sub(1, assert(source:find('for _, path in ipairs({ "legacy", "fallback" }) do', 1, true)) - 1)
local loader = 'assert(loadfile("CraftArmy/" .. name .. ".lua"))("CraftArmy", ns)'
local a = assert(prefix:find(loader, 1, true))
assert(not prefix:find(loader, a + #loader, true))
prefix = prefix:sub(1, a - 1)
    .. "assert(loadfile(baseline and name=='Dashboard' and "
    .. "'artifacts/u21-comparison/CraftArmy__Dashboard.lua.preimage' or "
    .. "'CraftArmy/'..name..'.lua'))('CraftArmy',ns)"
    .. prefix:sub(a + #loader)
local h = assert(loadstring("local baseline=...\n" .. prefix .. [[
return {check=check,eq=eq,case=case,newview=newview,private=private,frame=frame,wheel=wheel,
 unchanged=unchanged,surface=surface,equivalent=equivalent,treeHovers=treeHovers,bounds=bounds,
 finish=function() print(string.format(
     'U21: %d groups passed; %d failed; %d assertions (mocked local only)',passed,failed,checks)); if
     failed>0 then os.exit(1) end end}
]], "@U21-helper-only"))(baseline)
local check, eq, case, private = h.check, h.eq, h.case, h.private
local function ledger(ui)
    return private(ui.Render, "setterLedger")
end
local function immutable(l)
    -- Snapshot only owned ledger/map/tuple nodes, NOT widget keys/row references:
    -- widgets are intentionally repainted and are not immutable ledger contents.
    local nodes = {}
    local function remember(t)
        if nodes[t] then
            return
        end
        local saved = {}
        nodes[t] = saved
        for k, v in pairs(t) do
            saved[k] = v
        end
    end
    remember(l)
    remember(l.settings)
    for _, values in pairs(l.settings) do
        remember(values)
        for _, entry in pairs(values) do
            remember(entry)
        end
    end
    return function()
        for t, saved in pairs(nodes) do
            for k, v in pairs(t) do
                eq(v, saved[k], "immutable owned node")
            end
            for k, v in pairs(saved) do
                eq(rawget(t, k), v, "immutable retained edge")
            end
        end
    end
end
local function hookrun(hook, mask, body)
    local old, m, c = debug.gethook()
    eq(old, nil, "no inherited hook")
    debug.sethook(hook, mask)
    local ok, why = xpcall(body, debug.traceback)
    debug.sethook(old, m, c)
    assert(ok, why)
end
local function count(ui, e, c, ns, body)
    local setting = assert(private(ui.Render, "setting"))
    local matching = private(ui.Render, "matchingSetting")
    local s = {
        tuples = 0,
        literals = 0,
        matching = 0,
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
    local ids = {}
    local function add(fn, k)
        if type(fn) == "function" then
            ids[fn] = k
        end
    end
    add(setting, "tuples")
    add(matching, "matching")
    add(ui.Render, "Render")
    add(c.Now, "Clock")
    add(ns.ViewModel.ConcentrationEstimate, "Estimate")
    add(ns.Core.Copy, "Copy")
    for _, k in ipairs({ "Check", "Token", "Active", "Read" }) do
        add(ns.Storage[k], k)
    end
    add(ns.Storage.NewIterator, "Build")
    add(table.sort, "Sort")
    add(e.CreateFrame, "Create")
    for _, k in ipairs({ "NewBuildJob", "Build", "Row" }) do
        add(ns.ViewModel[k], "Build")
    end
    for _, fn in pairs(getmetatable(e.UIParent).__index) do
        add(fn, "widget")
    end
    -- setting is unchanged, with ONE literal after the fn/arity gate. Return
    -- hooks independently see its actual local table. Every rich call must
    -- reach that literal, not merely increment a renamed constructor counter.
    hookrun(function(event)
        local fn = debug.getinfo(2, "f").func
        if event == "call" then
            local k = ids[fn]
            if k then
                s[k] = s[k] + 1
            end
            if k == "Copy" then
                local _, v = debug.getlocal(2, 1)
                if v ~= ui.options then
                    s.Heavy = s.Heavy + 1
                end
            end
        elseif event == "return" and fn == setting then
            local entry
            for i = 1, 12 do
                local k, v = debug.getlocal(2, i)
                if not k then
                    break
                end
                if k == "entry" then
                    entry = v
                end
            end
            check(type(entry) == "table", "actual literal constructor reached")
            check(type(entry.fn) == "function" and entry.n <= 4, "constructor gate valid")
            s.literals = s.literals + 1
        end
    end, "cr", body)
    eq(s.tuples, s.literals, "every rich constructor call reaches actual literal")
    return s
end
local function flat(l)
    check(l and l.valid, "valid published ledger")
    eq(l.seen, nil, "no retained seen map")
    local widgets, entries = 0, 0
    for w, values in pairs(l.settings) do
        widgets = widgets + 1
        check(type(w) == "table" and type(values) == "table")
        for _, entry in pairs(values) do
            entries = entries + 1
            for k, v in pairs(entry) do
                check(
                    k == "fn" and type(v) == "function"
                        or k ~= "fn" and (type(v) == "string" or type(v) == "number" or type(v) == "boolean"),
                    "primitive flat entry, no history/map/owner link"
                )
            end
        end
    end
    eq(widgets, l.widgets)
    eq(entries, l.entries)
    check(widgets <= 2048 and entries <= 4096, "flat ledger bounds")
end
local function hovers(ui, e, ns)
    local out = { trees = h.treeHovers(ui, e, ns), cells = {} }
    for i, w in ipairs(ui.widgets) do
        eq(w.row, ui.rows[ui.offset + i], "fresh destination row")
        local row = {}
        out.cells[i] = row
        for col, cell in ipairs(w.cells) do
            local result = {}
            row[col] = result
            for _, shift in ipairs({ false, true }) do
                e.IsShiftKeyDown = function()
                    return shift
                end
                local tip = e.GameTooltip
                tip:Hide()
                tip:ClearLines()
                tip.link = nil
                tip.style.SetOwner = nil
                if cell.scripts.OnEnter then
                    cell.scripts.OnEnter(cell)
                end
                result[shift and "Shift" or "normal"] = {
                    lines = assert(ns.Core.Copy(tip.lines)),
                    link = tip.link,
                    shown = tip.shown,
                    owner = tip.style.SetOwner and tip.style.SetOwner[1] == cell,
                }
                if cell.scripts.OnLeave then
                    cell.scripts.OnLeave(cell)
                end
            end
        end
    end
    return out
end
for _, path in ipairs({ "legacy", "fallback" }) do
    for _, size in ipairs({ 48, 96 }) do
        for _, moves in ipairs({ 1, 10 }) do
            case("RED constructor budget " .. path .. size .. " moves=" .. moves, function()
                local ui, e, c, _, root, ns = h.newview(size, path)
                local verify = h.unchanged(root, c.fresh, ui.rows)
                local s = count(ui, e, c, ns, function()
                    for n = 1, moves do
                        h.wheel(ui, n % 2 == 1 and -1 or 1)
                        h.frame(ui)
                        eq(ui.offset, n % 2 == 1 and 3 or 0, "independent destination")
                    end
                end)
                print(
                    string.format(
                        "U21 COUNT %s rows=%d moves=%d actual=%d literal=%d expected<=%d "
                            .. "baselineReference=%d helper=%d widget=%d Check=%d",
                        path,
                        size,
                        moves,
                        s.tuples,
                        s.literals,
                        200 * moves,
                        1814 * moves,
                        s.matching,
                        s.widget,
                        s.Check
                    )
                )
                h.bounds(s, moves, 24 * moves, 700 * moves)
                flat(ledger(ui))
                verify()
                local fast = h.surface(ui)
                local hover = hovers(ui, e, ns)
                check(ui:Render(), "same-clock full strict oracle")
                h.equivalent(h.surface(ui), fast)
                h.equivalent(hovers(ui, e, ns), hover)
                verify()
                check(
                    s.tuples <= 200 * moves,
                    "reject lookup candidate construction: " .. s.tuples .. " > " .. 200 * moves
                )
            end)
        end
    end
end
for _, path in ipairs({ "legacy", "fallback" }) do
    case("RED immutable exact-hit identity and fresh maps " .. path, function()
        local ui = h.newview(48, path)
        local old = ledger(ui)
        local verify = immutable(old)
        local w = ui.headers[1].direction
        local previous = assert(old.settings[w].SetText)
        ui:ScrollTo(3)
        local current = ledger(ui)
        flat(current)
        verify()
        check(current ~= old and current.settings ~= old.settings, "fresh ledgers/settings")
        for widget, values in pairs(current.settings) do
            check(values ~= old.settings[widget], "fresh widget maps")
        end
        eq(current.settings[w].SetText, previous, "exact hit shares immutable private tuple")
    end)
end
-- Layout programs feed the real Render-local draw. No Render/dispatch wrapper
-- changes admission. Probe functions are fixture widgets, not addon body rewrites.
local function program(path, body)
    local ui, e, c, st, root, ns, settle = h.newview(48, path)
    local probe = {}
    local calls = {}
    local methods = private(ui.Render, "setterGroups")
    for method in pairs(methods) do
        local name = method
        probe[name] = function(_, ...)
            calls[#calls + 1] = { method = name, n = select("#", ...), ... }
            return true
        end
    end
    local action = function() end
    local old = ui.Layout
    ui.Layout = function(self, draw, guard)
        old(self, draw, guard)
        if guard then
            action(draw, guard)
        end
    end
    local target = 0
    local function paint(fn)
        action = fn
        target = target == 3 and 6 or 3
        ui:ScrollTo(target)
    end
    body(ui, probe, calls, paint, e, c, st, root, ns, settle)
end
for _, path in ipairs({ "legacy", "fallback" }) do
    case("all whitelist methods primitive arities same-paint and replacement " .. path, function()
        program(path, function(ui, p, calls, paint)
            local groups = private(ui.Render, "setterGroups")
            local variants = {
                { n = 0 },
                { n = 1 },
                { n = 1, false },
                { n = 1, 0 },
                { n = 1, -0 },
                { n = 1, "0" },
                { n = 2, true, nil },
                { n = 3, "x", false, nil },
                { n = 4, nil, false, 2, "x" },
            }
            for method, group in pairs(groups) do
                for _, args in ipairs(variants) do
                    paint(function(draw)
                        draw(p, method, unpack(args, 1, args.n))
                        draw(p, method, unpack(args, 1, args.n))
                    end)
                    local n = #calls
                    paint(function(draw)
                        draw(p, method, unpack(args, 1, args.n))
                        draw(p, method, unpack(args, 1, args.n))
                    end)
                    eq(#calls, n, "within/across paint exact hit " .. method)
                    local entry = assert(ledger(ui).settings[p][group])
                    eq(entry.method, method)
                    eq(entry.n, args.n)
                    for i = 1, args.n do
                        eq(entry[i], args[i], "primitive preserved")
                    end
                end
            end
            paint(function(draw)
                draw(p, "SetText", 0)
            end)
            local n = #calls
            paint(function(draw)
                draw(p, "SetText", -0)
            end)
            eq(#calls, n, "signed zero equality")
            paint(function(draw)
                draw(p, "SetText", "0")
            end)
            eq(#calls, n + 1, "number/string distinct")
            paint(function(draw)
                draw(p, "SetText", nil)
            end)
            paint(function(draw)
                draw(p, "SetText", false)
            end)
            eq(#calls, n + 3, "nil/false distinct")
            p.SetText = function()
                calls[#calls + 1] = { replacement = true }
                return true
            end
            paint(function(draw)
                draw(p, "SetText", false)
            end)
            eq(#calls, n + 4, "fn identity replacement miss")
        end)
    end)
    case("aliases nil shadow and all return results " .. path, function()
        program(path, function(ui, p, calls, paint)
            for _, sequence in ipairs({
                { "SetTexture", "SetAtlas", "SetColorTexture" },
                { "Show", "Hide", "SetShown" },
            }) do
                paint(function(draw)
                    for _, m in ipairs(sequence) do
                        draw(p, m, "same")
                    end
                end)
                local n = #calls
                paint(function(draw)
                    for _, m in ipairs(sequence) do
                        draw(p, m, "same")
                    end
                end)
                eq(#calls, n + 3, "alias method identities require writes")
            end
            for _, result in ipairs({ {}, { true }, { false }, { 0 }, { "ok" } }) do
                local value = result[1]
                local writes = 0
                p.SetTexture = function()
                    writes = writes + 1
                    return value
                end
                paint(function(draw)
                    draw(p, "SetTexture", "same")
                    draw(p, "SetTexture", "same")
                end)
                eq(writes, (value == nil or value == true) and 1 or 2, "return admission")
                local l = ledger(ui)
                local entry = l.settings[p] and l.settings[p].texture
                eq(entry ~= nil, value == nil or value == true, "record only nil/true")
            end
            local fail = false
            local writes = 0
            p.SetTexture = function()
                writes = writes + 1
                return true
            end
            p.SetAtlas = function()
                writes = writes + 1
                if fail then
                    return false
                end
                return true
            end
            paint(function(draw)
                draw(p, "SetTexture", "same")
            end)
            fail = true
            local n = writes
            paint(function(draw)
                draw(p, "SetAtlas", "same")
                draw(p, "SetTexture", "same")
            end)
            eq(writes, n + 2, "failed alias nil shadows matching predecessor")
        end)
    end)
    case("helper domain parity, fresh seen maps and same-paint tuple sharing " .. path, function()
        program(path, function(ui, p, _unusedCalls, paint)
            local validator = private(ui.Render, "matchingSetting")
            local setting = private(ui.Render, "setting")
            if validator then
                for _, args in ipairs({
                    { n = 0 },
                    { n = 1 },
                    { n = 1, false },
                    { n = 1, true },
                    { n = 1, 0 },
                    { n = 1, -0 },
                    { n = 1, "0" },
                    { n = 2, "x", nil },
                    { n = 3, nil, false, 0 },
                    { n = 4, true, "", 1, nil },
                }) do
                    local entry = assert(setting("SetText", p.SetText, unpack(args, 1, args.n)))
                    local valid, hit = validator(entry, "SetText", p.SetText, unpack(args, 1, args.n))
                    eq(valid, true)
                    eq(hit, true)
                    for _, previous in ipairs({
                        false,
                        { method = "other", fn = p.SetText, n = args.n },
                        { method = "SetText", fn = function() end, n = args.n },
                        { method = "SetText", fn = p.SetText, n = args.n + 1 },
                    }) do
                        valid, hit = validator(previous, "SetText", p.SetText, unpack(args, 1, args.n))
                        eq(valid, true)
                        eq(hit, false)
                    end
                end
                for _, fn in ipairs({ false, 1, "method", {}, coroutine.create(function() end), newproxy() }) do
                    local valid, hit = validator(nil, "SetText", fn, "x")
                    eq(valid, false)
                    eq(hit, false)
                end
            end
            local maps = {}
            local last
            for _ = 1, 3 do
                paint(function(draw)
                    local current = assert(private(draw, "setters"))
                    check(
                        not maps[current] and not maps[current.settings] and not maps[current.seen],
                        "all mutable maps fresh"
                    )
                    maps[current] = true
                    maps[current.settings] = true
                    maps[current.seen] = true
                    draw(p, "SetText", "x")
                    local entry = assert(current.settings[p].SetText)
                    local seen = current.seen[p]
                    local values = current.settings[p]
                    check(not maps[seen] and not maps[values], "widget seen/settings maps fresh")
                    maps[seen] = true
                    maps[values] = true
                    draw(p, "SetText", "x")
                    if validator then
                        eq(current.settings[p].SetText, entry, "same-paint exact hit shares tuple")
                    end
                    if last and validator then
                        eq(entry, last, "next paint shares primitive tuple only")
                    end
                    last = entry
                end)
            end
        end)
    end)
    case("invalid tails nonfunction throw and rebuild recovery " .. path, function()
        program(path, function(ui, p, calls, paint, _unusedE, _unusedC, _unusedSt, _unusedRoot, _unusedNs, settle)
            local invalid = {
                {},
                { function() end },
                { coroutine.create(function() end) },
                { newproxy() },
                { 0 / 0 },
                { math.huge },
                { -math.huge },
            }
            local validator = private(ui.Render, "matchingSetting")
            local original = assert(private(ui.Render, "setting"))
            for _, boxed in ipairs(invalid) do
                local bad = boxed[1] or boxed
                if validator then
                    for _, previous in ipairs({
                        { method = "different", fn = function() end, n = 0 },
                        { method = "SetText", fn = p.SetText, n = 2, [1] = "old" },
                    }) do
                        local valid, hit = validator(previous, "SetText", p.SetText, "changed", bad)
                        eq(valid, false, "invalid tail cannot hide behind mismatch")
                        eq(hit, false)
                    end
                end
                eq(original("SetText", p.SetText, "changed", bad), nil, "existing domain rejects tail")
                local n = #calls
                paint(function(draw)
                    draw(p, "SetText", "changed", bad)
                    draw(p, "SetText", "valid")
                end)
                eq(#calls, n + 2, "invalid and subsequent physical effects")
                eq(ledger(ui), nil, "invalid paint not published")
                ui:Refresh()
                settle()
                check(not ui.retained, "full rebuild recovery")
            end
            if validator then
                local v, m = validator(nil, "SetText", p.SetText, 1, 2, 3, 4, nil)
                eq(v, false)
                eq(m, false)
            end
            paint(function(draw)
                draw(p, "SetText", 1, 2, 3, 4, nil)
            end)
            eq(ledger(ui), nil, "arity>4 invalid")
            ui:Refresh()
            settle()
            p.SetText = false
            paint(function(draw)
                draw(p, "SetText", "x")
            end)
            eq(ledger(ui), nil)
            check(ui.retained, "nonfunction physical failure retained")
            p.SetText = function()
                error("synthetic setter throw")
            end
            ui:Refresh()
            settle()
            paint(function(draw)
                draw(p, "SetText", "x")
            end)
            eq(ledger(ui), nil)
            check(ui.retained, "throw retained")
            p.SetText = function()
                return true
            end
            ui:Refresh()
            settle()
            check(not ui.retained, "throw recovery")
        end)
    end)
    case("fresh maps flat mileage and saved observations " .. path, function()
        local ui, e, c, _, root, ns = h.newview(96, path, "secondary")
        local verify = h.unchanged(root, c.fresh, ui.rows)
        local old = ledger(ui)
        local unchanged = immutable(old)
        for n = 1, 100 do
            ui:ScrollTo((n * 3) % 85)
            eq(ui.offset, (n * 3) % 85)
            flat(ledger(ui))
        end
        unchanged()
        verify()
        local fast = h.surface(ui)
        local hover = hovers(ui, e, ns)
        check(ui:Render())
        h.equivalent(h.surface(ui), fast)
        h.equivalent(hovers(ui, e, ns), hover)
        verify()
    end)
    case("helper hit and real-call reentry refuses stale outer owner " .. path, function()
        for _, hit in ipairs({ false, true }) do
            for _, throws in ipairs({ false, true }) do
                program(path, function(ui, p, calls, paint, _unusedE2, _unusedC2, _unusedSt2, _unusedRoot2, _unusedNs2)
                    paint(function(draw)
                        draw(p, "SetText", "x")
                    end)
                    local fired = false
                    local newer, newerCalls
                    local writes = 0
                    if not hit then
                        p.SetText = function()
                            writes = writes + 1
                            if not fired then
                                fired = true
                                ui:ScrollTo(9)
                                newer = ledger(ui)
                                newerCalls = #calls
                                if throws then
                                    error("stale real-call")
                                end
                            end
                            return true
                        end
                    end
                    local match = private(ui.Render, "matchingSetting") or private(ui.Render, "sameSetting")
                    hookrun(
                        function(event)
                            if hit and event == "return" and debug.getinfo(2, "f").func == match and not fired then
                                local _, previous = debug.getlocal(2, 1)
                                if type(previous) == "table" and previous.fn == p.SetText then
                                    fired = true
                                    ui:ScrollTo(9)
                                    newer = ledger(ui)
                                    newerCalls = #calls
                                    if throws then
                                        error("stale hit")
                                    end
                                end
                            end
                        end,
                        "r",
                        function()
                            paint(function(draw)
                                draw(p, "SetText", "x")
                                draw(p, "SetText", "later")
                            end)
                        end
                    )
                    check(fired, "selected boundary fired")
                    eq(ui.offset, 9, "newer destination survives")
                    eq(ledger(ui), newer, "outer cannot publish over newer")
                    eq(#calls, newerCalls, "no stale outer physical continuation")
                    if not hit then
                        eq(writes, 3, "outer first call + nested two; no outer continuation")
                    end
                    ui:ScrollTo(12)
                    check(not ui.retained, "epoch cold recovery")
                    local fast = h.surface(ui)
                    check(ui:Render())
                    h.equivalent(h.surface(ui), fast)
                end)
            end
        end
    end)
    case("root options epoch final revocation and rebuild " .. path, function()
        for _, mode in ipairs({ "root", "options", "epoch", "final" }) do
            program(path, function(ui, p, _unusedCalls2, paint, _unusedE3, _unusedC3, _unusedSt3, root, ns, settle)
                paint(function(draw)
                    draw(p, "SetText", "x")
                end)
                if mode == "final" then
                    local old = ns.Storage.Check
                    local fired = false
                    local painted = false
                    p.SetText = function()
                        painted = true
                        return true
                    end
                    ns.Storage.Check = function(...)
                        local result = old(...)
                        if painted and not fired then
                            fired = true
                            ui.options.character = "none"
                        end
                        return result
                    end
                    paint(function(draw)
                        draw(p, "SetText", "new")
                    end)
                    ns.Storage.Check = old
                    check(fired, "full final boundary")
                else
                    paint(function(draw)
                        draw(p, "SetText", "x")
                        if mode == "root" then
                            root.characters = {}
                        elseif mode == "options" then
                            ui.options.character = "none"
                        else
                            local _, fn, index = private(ui.Render, "writeEpoch")
                            debug.setupvalue(fn, index, private(ui.Render, "writeEpoch") + 1)
                        end
                        draw(p, "SetText", "later")
                    end)
                end
                eq(ledger(ui), nil, "revocation cannot publish ledger")
                check(ui.retained or not ui.completed)
                ui.options.character = nil
                ui:Refresh()
                settle()
                check(not ui.retained, "rebuild recovery " .. mode)
            end)
        end
    end)
end
case("native direct non-ready wrapped timer publication remain outside helper", function()
    for _, mode in ipairs({ "native", "direct", "non-ready", "wrapped", "timer", "publication" }) do
        local ui, e, c, st, _, ns, settle = h.newview(48, mode == "native" and "native" or "legacy")
        local body
        if mode == "native" then
            body = function()
                h.wheel(ui)
                h.frame(ui)
                eq(ui.offset, 3)
            end
        elseif mode == "direct" then
            body = function()
                check(ui:Render())
            end
        elseif mode == "non-ready" then
            ui:Retain("control")
            body = function()
                ui:ScrollTo(3)
            end
        elseif mode == "wrapped" then
            local old = ui.Render
            ui.Render = function(self)
                return old(self)
            end
            body = function()
                ui:ScrollTo(3)
            end
        elseif mode == "timer" then
            st.at = 230
            body = function()
                h.frame(ui, 30)
            end
        else
            body = function()
                ui:Refresh()
                settle()
            end
        end
        local s = count(ui, e, c, ns, body)
        eq(s.matching, 0, "no helper in " .. mode)
        local expected =
            { native = 441, direct = 3294, ["non-ready"] = 0, wrapped = 0, timer = 3294, publication = 3294 }
        eq(s.tuples, expected[mode], "exact accepted-U19 control constructors " .. mode)
        print(string.format("U21 CONTROL %s tuples=%d literal=%d helper=%d", mode, s.tuples, s.literals, s.matching))
    end
end)
h.finish()
