-- Lazy host runtime: fixture consumers opt into genuine Commands separately.
local Runtime = {}

function Runtime.Modules()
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

function Runtime.NewHarness()
    local checks, passed, failed = 0, 0, 0
    local function check(ok, why)
        checks = checks + 1
        assert(ok, why or "assertion failed")
    end
    local function eq(a, b, why)
        check(a == b, (why or "equality") .. ": " .. tostring(a) .. " ~= " .. tostring(b))
    end
    local function case(name, fn)
        local ok, why = xpcall(fn, debug.traceback)
        if ok then
            passed = passed + 1
            print("PASS R02 " .. name)
        else
            failed = failed + 1
            print("FAIL R02 " .. name .. ": " .. tostring(why))
        end
    end
    return {
        check = check,
        eq = eq,
        case = case,
        counts = function()
            return passed, failed, checks
        end,
    }
end

function Runtime.BindRefresh(options)
    local NS, check, eq = options.ns, options.check, options.eq
    local C, S, V = NS.Core, NS.Storage, NS.ViewModel
    local function unchanged(root)
        local records = {}
        local function visit(t)
            if type(t) ~= "table" or records[t] then
                return
            end
            local r = { meta = getmetatable(t), entries = {} }
            records[t] = r
            for k, v in next, t do
                r.entries[k] = v
                visit(k)
                visit(v)
            end
        end
        visit(root)
        return function()
            for t, r in pairs(records) do
                eq(getmetatable(t), r.meta, "metatable unchanged")
                for k, v in next, r.entries do
                    eq(rawget(t, k), v, "edge unchanged")
                end
                for k in next, t do
                    check(r.entries[k] ~= nil, "no added edge")
                end
            end
        end
    end
    local Widgets = assert(loadfile("tests/fixtures/viewport_widgets.lua"))()
    local specs = {
        { 2913, 773, 13 },
        { 2906, 171, 3 },
        { 2912, 182, 4 },
        { 2916, 186, 6 },
        { 2917, 393, 11 },
        { 2908, 185, 5 },
        { 2911, 356, 10 },
    }
    local function identity(s)
        return { skillLineID = s[1], parentID = s[2], profession = s[3], expansionID = 11 }
    end
    local function observation(q, at)
        return C.Observation("observed", {
            id = 777,
            quantity = q or 500,
            maxQuantity = 1000,
            rechargingCycleDurationMS = 100000,
            rechargingAmountPerCycle = 10,
        }, at or 100, "fixture concentration")
    end
    local function fixture(noConcentration)
        local db, root = S.New()
        local state = { guid = "own", at = 200, guidReads = 0, clockReads = 0, combat = false }
        local e = {
            UnitGUID = function()
                state.guidReads = state.guidReads + 1
                return state.guid
            end,
            InCombatLockdown = function()
                return state.combat
            end,
        }
        Widgets.Legacy(e, eq)
        for n = 1, 46 do
            local spec = specs[(n - 1) % #specs + 1]
            local char = { guid = n <= 2 and "own" or "alt" .. n, name = "Fixture" .. n, realm = "Fixture" }
            local fields = {
                skill = C.Observation(
                    "observed",
                    { skillLevel = 1, maxSkillLevel = 100, skillModifier = 0 },
                    100,
                    "fixture"
                ),
            }
            if not noConcentration then
                fields.concentration = observation()
            end
            check(S.Apply(db, char, identity(spec), fields, 100, "fixture"))
        end
        local collector = { db = db, fresh = {}, serial = 0, revision = 0, reason = "fixture" }
        function collector:Now()
            state.clockReads = state.clockReads + 1
            return state.at
        end
        for _, k in ipairs({ "Scan", "Context", "Request" }) do
            collector[k] = function()
                error("unexpected acquisition " .. k)
            end
        end
        local ui = NS.Dashboard.New(e, collector)
        ui:Toggle()
        local function step()
            local fn = ui.buildDriver and ui.buildDriver.scripts.OnUpdate
            check(type(fn) == "function", "actual production driver")
            fn(ui.buildDriver, 0.016)
        end
        local function settle(after)
            local frames = 0
            while ui.buildJob do
                frames = frames + 1
                check(frames < 10000, "bounded synthetic callback count")
                step()
                if after then
                    after()
                end
            end
        end
        settle()
        eq(#ui.rows, 46)
        eq(#ui.widgets, 12)
        return ui, e, collector, state, root, settle, step
    end
    local function indicators(ui)
        local w = ui.widgets[1]
        eq(w.row.guid, "own")
        return w.cells[V.index.Name].currentDot,
            w.cells[V.index.Concentration].estimate,
            w.cells[V.index.Concentration].label
    end
    local function visible(w)
        return w.shown and (not w.parent or visible(w.parent))
    end
    local function fallen(ui)
        for _, w in ipairs(ui.widgets) do
            check(not visible(w) or not w.cells[V.index.Name].currentDot.shown, "unsafe dot cleared")
            check(not visible(w) or not w.cells[V.index.Concentration].estimate.shown, "unsafe estimate cleared")
        end
    end
    local function pending(ui, estimateExpected)
        for n = 1, 2 do
            local w = ui.widgets[n]
            eq(w.row.guid, "own")
            check(visible(w), "own row visible")
            check(w.cells[V.index.Name].currentDot.shown, "own dot visible")
            eq(w.cells[V.index.Concentration].estimate.shown, estimateExpected ~= false, "own estimate")
        end
    end
    local function write(c, key, obs, guid, spec)
        return check(
            S.Apply(
                c.db,
                { guid = guid or "own", name = "Fixture", realm = "Fixture" },
                identity(spec or specs[2]),
                { [key] = obs },
                201,
                "fixture"
            )
        )
    end
    local function withHook(object, key, fn, body)
        local old = object[key]
        object[key] = fn(old)
        local ok, why = xpcall(body, debug.traceback)
        object[key] = old
        assert(ok, why)
    end
    local function frozenCalls(dot, estimate, label, fn, stillPending)
        local d, e, l = #dot.calls, #estimate.calls, #label.calls
        local text = label.text
        fn()
        if stillPending and not stillPending() then
            return
        end
        for n = d + 1, #dot.calls do
            local x = dot.calls[n]
            check(
                x[1] ~= "Hide"
                    and x[1] ~= "IsShown"
                    and x[1] ~= "ClearAllPoints"
                    and x[1] ~= "SetPoint"
                    and x[1] ~= "SetText"
                    and not (x[1] == "SetShown" and x[2] == false),
                "no dot demotion/reset/query"
            )
        end
        for n = e + 1, #estimate.calls do
            local x = estimate.calls[n]
            check(
                x[1] ~= "Hide"
                    and x[1] ~= "ClearAllPoints"
                    and x[1] ~= "SetPoint"
                    and x[1] ~= "SetSize"
                    and not (x[1] == "SetShown" and x[2] == false),
                "no estimate demotion/reset"
            )
        end
        for n = l + 1, #label.calls do
            check(label.calls[n][1] ~= "SetText", "no approximate label reset")
        end
        eq(label.text, text)
    end
    return {
        NS = NS,
        C = C,
        S = S,
        V = V,
        specs = specs,
        identity = identity,
        observation = observation,
        unchanged = unchanged,
        fixture = fixture,
        indicators = indicators,
        visible = visible,
        fallen = fallen,
        pending = pending,
        write = write,
        withHook = withHook,
        frozenCalls = frozenCalls,
    }
end

return Runtime
