-- Fresh genuine collector/Commands sessions. Importing this file has no effects.
local Collection = {}

function Collection.New(options)
    local Runtime = assert(loadfile("tests/fixtures/viewport_runtime.lua"))()
    local Profession = assert(loadfile("tests/fixtures/profession_expansion.lua"))()
    local NS = Runtime.Modules()
    assert(loadfile("CraftArmy/Commands.lua"))("CraftArmy", NS)
    local harness = Profession.NewHarness()
    local check, eq = harness.check, harness.eq
    local bindings = Profession.Bind({ ns = NS, check = check, eq = eq })
    local C, S, V = bindings.C, bindings.S, bindings.V
    local api, identity = bindings.api, bindings.identity
    local installWidgets = assert(options.installWidgets, "widget installer required")
    local function setup(mode)
        local e, st = api({ 2913, 773, 13 })
        installWidgets(e, eq)
        st.parents = { [1] = 773 }
        st.roster = { 1 }
        st.slots = { 20, 21, 22 }
        st.quantity, st.cap, st.duration, st.rate, st.currency = 100, 1000, 1000, 1, 777
        st.currencyUnknown = mode == "unknown"
        e.debugprofilestop = function()
            return 0
        end
        e.C_TradeSkillUI.GetConcentrationCurrencyID = function()
            return st.currency
        end
        local currency = e.C_CurrencyInfo.GetCurrencyInfo
        e.C_CurrencyInfo.GetCurrencyInfo = function(id)
            if id == st.currency then
                if st.currencyError then
                    error("synthetic currency failure")
                end
                if st.currencyUnknown then
                    return nil
                end
                return {
                    id = id,
                    quantity = st.quantity,
                    maxQuantity = st.cap,
                    rechargingCycleDurationMS = st.duration,
                    rechargingAmountPerCycle = st.rate,
                }
            end
            return currency(id)
        end
        local queue = {}
        e.C_Timer.After = function(delay, fn)
            queue[#queue + 1] = { delay = delay, fn = fn }
        end
        local db, root = S.New()
        local ui
        local r = NS.Collectors.New(e, db, function()
            if ui then
                ui:Refresh()
            end
        end)
        check(r:Scan(), r.reason)
        local mix = {
            { 2906, 171, 3 },
            { 2912, 182, 4 },
            { 2916, 186, 6 },
            { 2917, 393, 11 },
            { 2908, 185, 5 },
            { 2911, 356, 10 },
        }
        for n = 2, 46 do
            local spec = mix[(n - 2) % #mix + 1]
            check(
                S.Apply(
                    db,
                    { guid = n == 2 and "PRIVATE-GUID" or "alt" .. n, name = "Fixture" .. n, realm = "Fixture" },
                    identity(spec),
                    {
                        skill = C.Observation(
                            "observed",
                            { skillLevel = 1, maxSkillLevel = 100, skillModifier = 0 },
                            100,
                            "fixture"
                        ),
                        concentration = C.Observation("observed", {
                            id = 777,
                            quantity = 100,
                            maxQuantity = 1000,
                            rechargingCycleDurationMS = 1000,
                            rechargingAmountPerCycle = 1,
                        }, 100, "fixture"),
                    },
                    100,
                    "fixture"
                )
            )
        end
        st.at = 200
        ui = NS.Dashboard.New(e, r)
        ui:Toggle()
        local cmd = NS.Commands.New(e)
        cmd.collector, cmd.dashboard = r, ui
        local function step()
            ui.buildDriver.scripts.OnUpdate(ui.buildDriver, 0.016)
        end
        local function finish()
            local n = 0
            while ui.buildJob do
                n = n + 1
                check(n < 10000, "bounded callbacks")
                step()
            end
            check(ui.completed and not ui.retained, "completed publication")
        end
        finish()
        eq(#ui.rows, 46)
        eq(#ui.widgets, 12)
        local w
        for _, v in ipairs(ui.widgets) do
            if v.row.id == 2913 and v.row.guid == "PRIVATE-GUID" then
                w = v
            end
        end
        check(w, "visible actual scanned profession")
        local function scan()
            local q = table.remove(queue, 1)
            check(q and q.delay == 0, "actual queued Scan")
            q.fn()
        end
        local function frame()
            ui.frame.scripts.OnUpdate(ui.frame, 0.016)
        end
        return ui, r, st, e, root, cmd, scan, frame, finish, w, step, queue
    end
    local function indicators(w, dot, estimate, label)
        eq(w.cells[V.index.Name].currentDot.shown, dot, "dot")
        eq(w.cells[V.index.Concentration].estimate.shown, estimate, "estimate")
        if label then
            eq(w.cells[V.index.Concentration].label.text, label, "coherent label")
        end
    end
    local function hook(t, key, fn, body)
        local old = t[key]
        t[key] = fn(old)
        local ok, why = xpcall(body, debug.traceback)
        t[key] = old
        assert(ok, why)
    end
    local function renew(r, st, at, now)
        local old = r.StartLoads
        r.StartLoads = function(self, ...)
            st.at = now
            return old(self, ...)
        end
        st.at = at
        local ok, why = pcall(r.Scan, r)
        r.StartLoads = old
        check(ok, why)
    end
    local function noReset(w, fn, estimate)
        local dot, cell = w.cells[V.index.Name].currentDot, w.cells[V.index.Concentration]
        local dn, en, ln = #dot.calls, #cell.estimate.calls, #cell.label.calls
        fn()
        for n = dn + 1, #dot.calls do
            local x = dot.calls[n]
            check(
                x[1] ~= "Hide"
                    and x[1] ~= "IsShown"
                    and x[1] ~= "ClearAllPoints"
                    and x[1] ~= "SetText"
                    and not (x[1] == "SetShown" and x[2] == false),
                "no dot reset"
            )
        end
        if estimate then
            for n = en + 1, #cell.estimate.calls do
                local x = cell.estimate.calls[n]
                check(
                    x[1] ~= "Hide"
                        and x[1] ~= "ClearAllPoints"
                        and x[1] ~= "SetSize"
                        and not (x[1] == "SetShown" and x[2] == false),
                    "frozen estimate geometry"
                )
            end
            for n = ln + 1, #cell.label.calls do
                check(cell.label.calls[n][1] ~= "SetText", "frozen label")
            end
        end
    end
    local function fallen(ui)
        for _, w in ipairs(ui.widgets) do
            if w.shown then
                check(not w.cells[V.index.Name].currentDot.shown, "unsafe dot")
                check(not w.cells[V.index.Concentration].estimate.shown, "unsafe estimate")
            end
        end
    end
    bindings.setup, bindings.indicators, bindings.hook = setup, indicators, hook
    bindings.renew, bindings.noReset, bindings.fallen = renew, noReset, fallen
    bindings.check, bindings.eq, bindings.case, bindings.counts = check, eq, harness.case, harness.counts
    return bindings
end

return Collection
