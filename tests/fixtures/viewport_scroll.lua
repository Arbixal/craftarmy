-- Explicit lazy rich acquisition and live host bindings.
local Scroll = {}

function Scroll.SeedPacks(options)
    local Accounts = assert(loadfile("tests/fixtures/viewport_accounts.lua"))()
    local check, eq = options.check, options.eq
    check(type(Accounts.K09Packs) == "function", "eight-pack producer available")
    local packs = Accounts.K09Packs(options.ns, function(a, b, why)
        assert(a == b, why or "fixture API equality")
    end)
    eq(#packs, 8)
    return packs
end

function Scroll.Bind(options)
    local r, check, eq = options.refresh, options.check, options.eq
    local NS, C, S, V = r.NS, r.C, r.S, r.V
    local withHook, unchanged = r.withHook, r.unchanged
    local function rich(count, tap)
        local db, root = S.New()
        for n = 1, count do
            local p = options.getPacks()[(n - 1) % 8 + 1]
            local who = assert(C.Copy(p[1]))
            who.guid = "scroll-rich-" .. n
            check(S.Apply(db, who, p[2], p[3], p[4], p[5]))
        end
        local st = { guid = "scroll-rich-1", at = 200, combat = false }
        local e = {
            UnitGUID = function()
                return st.guid
            end,
            InCombatLockdown = function()
                return st.combat
            end,
        }
        options.installWidgets(e)
        local c = { db = db, fresh = {}, serial = 0, revision = 0, reason = "private rich scroll fixture" }
        function c:Now()
            return st.at
        end
        for _, key in ipairs({ "Scan", "Request", "Context" }) do
            c[key] = function()
                error("unexpected acquisition " .. key)
            end
        end
        local ui = NS.Dashboard.New(e, c)
        if tap then
            withHook(V, "NewBuildJob", function(old)
                return function(...)
                    local job = old(...)
                    tap(job)
                    return job
                end
            end, function()
                ui:Toggle()
            end)
        else
            ui:Toggle()
        end
        local function settle()
            local frames = 0
            while ui.buildJob do
                frames = frames + 1
                check(frames < 20000)
                ui.buildDriver.scripts.OnUpdate(ui.buildDriver, 0.016)
            end
            check(ui.completed and not ui.retained, "actual completed build")
        end
        settle()
        eq(#ui.rows, count)
        eq(#ui.widgets, 12)
        return ui, e, c, st, root, settle
    end
    local function observe(ui, e, c, body)
        local stats = {
            Active = 0,
            Read = 0,
            Check = 0,
            Copy = 0,
            heavy = 0,
            Estimate = 0,
            Clock = 0,
            Render = 0,
            widget = 0,
            build = 0,
            identity = 0,
        }
        local restores = {}
        local function wrap(t, key, label, inspect)
            local old = t[key]
            local own = rawget(t, key)
            check(type(old) == "function", key)
            restores[#restores + 1] = function()
                t[key] = own
            end
            t[key] = function(...)
                stats[label] = stats[label] + 1
                if inspect then
                    inspect(...)
                end
                return old(...)
            end
        end
        local ok, why = xpcall(function()
            for _, key in ipairs({ "Active", "Read", "Check" }) do
                wrap(S, key, key)
            end
            wrap(C, "Copy", "Copy", function(v)
                if v ~= ui.options then
                    stats.heavy = stats.heavy + 1
                elseif type(v) == "table" then
                    for _, x in pairs(v) do
                        if type(x) == "table" then
                            stats.heavy = stats.heavy + 1
                            break
                        end
                    end
                else
                    stats.heavy = stats.heavy + 1
                end
            end)
            wrap(V, "ConcentrationEstimate", "Estimate")
            wrap(c, "Now", "Clock")
            wrap(ui, "Render", "Render")
            for _, key in ipairs({ "NewBuildJob", "Row", "Build" }) do
                wrap(V, key, "build")
            end
            wrap(S, "NewIterator", "build")
            wrap(table, "sort", "build")
            wrap(e, "UnitGUID", "identity")
            local m = getmetatable(e.UIParent).__index
            local names = {}
            for key, v in pairs(m) do
                if type(v) == "function" then
                    names[#names + 1] = key
                end
            end
            for _, key in ipairs(names) do
                wrap(m, key, "widget")
            end
            body(stats)
        end, debug.traceback)
        for n = #restores, 1, -1 do
            restores[n]()
        end
        assert(ok, why)
        return stats
    end
    local function uiProof(ui, c, root)
        local verify = unchanged({ root, c.fresh, ui.rows })
        local tokens = {}
        for _, row in ipairs(ui.rows) do
            tokens[row] = S.Token(c.db, row.guid, row.id)
        end
        local rows, completed = ui.rows, ui.completed
        return function()
            verify()
            eq(ui.rows, rows)
            eq(ui.completed, completed)
            for row, t in pairs(tokens) do
                eq(S.Token(c.db, row.guid, row.id), t)
            end
        end
    end
    local function wheel(ui)
        ui.viewport.scripts.OnMouseWheel(ui.viewport, -1)
    end
    local function assertReadyStats(s, paints)
        eq(s.Render, paints, "real paints")
        eq(s.Active, 0, "ready scroll does not expand Active")
        eq(s.Read, 0, "ready scroll has no Read")
        eq(s.heavy, 0, "no record/catalogue copies")
        eq(s.build, 0, "no build/iterator/row/sort")
        eq(s.identity, 0, "no identity queries")
        check(s.Copy <= 3 * paints, "small options copies only")
        eq(s.Clock, paints, "one clock per paint")
        check(s.Estimate <= 12 * paints, "bounded estimates")
        check(s.Check <= 2 * s.widget + 256 * paints, "consolidated checks bounded by widget boundaries")
    end
    return { rich = rich, observe = observe, uiProof = uiProof, wheel = wheel, assertReadyStats = assertReadyStats }
end

return Scroll
