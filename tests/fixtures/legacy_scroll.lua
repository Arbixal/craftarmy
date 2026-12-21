-- Public, lazy L01-L04 host recipe. No acquisition from the legacy owner.
local Factory = {}

function Factory.Bind(assertions)
    local check, eq = assertions.check, assertions.eq
    local Runtime, Widgets, Accounts, Surface, packs
    local function support()
        Runtime = Runtime or assert(loadfile("tests/fixtures/viewport_runtime.lua"))()
        Widgets = Widgets or assert(loadfile("tests/fixtures/viewport_widgets.lua"))()
        Accounts = Accounts or assert(loadfile("tests/fixtures/viewport_accounts.lua"))()
        Surface = Surface or assert(loadfile("tests/fixtures/viewport_surface.lua"))()
        packs = packs
            or Accounts.Packs(Runtime.Modules(), { guid = "U19-own", name = "Fixture", realm = "Fixture" }, eq)
    end
    local F = {}
    function F.New(count, path, mode)
        check(type(count) == "number" and count >= 0 and count % 1 == 0, "fixture count")
        check(path == "legacy" or path == "native" or path == "fallback", "fixture path")
        mode = mode or "rich"
        check(
            ({
                rich = true,
                zero = true,
                full = true,
                unknown = true,
                empty = true,
                not_applicable = true,
                secondary = true,
                stale = true,
                archived = true,
            })[mode],
            "fixture mode"
        )
        support()
        local ns = Runtime.Modules()
        local db, root = ns.Storage.New()
        for n = 1, count do
            local p = packs[(n - 1) % 8 + 1]
            local who = assert(ns.Core.Copy(p[1]))
            who.guid, who.classToken = "u19-" .. n, "MAGE"
            local obs = assert(ns.Core.Copy(p[3]))
            for _, role in ipairs({ "accessory1", "accessory2", "tool" }) do
                local gear = obs[role] and obs[role].value
                if gear then
                    gear.enchant = { status = "observed", present = true, id = 7977, category = "Resourcefulness" }
                    gear.itemExpansion = {
                        status = "observed",
                        value = 11,
                        observedAt = 100,
                        attemptedAt = 100,
                        source = "C_Item.GetItemInfo",
                    }
                    if role == "tool" then
                        gear.toolStat = {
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
                local value = obs.concentration.value
                value.quantity = mode == "zero" and 0 or value.maxQuantity
            end
            if mode == "empty" or mode == "not_applicable" then
                obs.tool = ns.Core.Observation(mode, nil, 100, "fixture")
            end
            if mode == "secondary" and n > 8 then
                local specs =
                    { { 2912, 182, 4 }, { 2916, 186, 6 }, { 2917, 393, 11 }, { 2908, 185, 5 }, { 2911, 356, 10 } }
                local spec = specs[(n - 9) % 5 + 1]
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
        local state = { at = 200, guid = "u19-1", combat = false }
        local control, witness = {}, { reached = false, failed = false, recovered = false }
        local env = {
            nativeControl = control,
            UnitGUID = function()
                return state.guid
            end,
            InCombatLockdown = function()
                return state.combat
            end,
            C_ClassColor = {
                GetClassColor = function()
                    return { r = 0.25, g = 0.5, b = 0.75 }
                end,
            },
        }
        local function legacy(e)
            Widgets.Legacy(e, eq)
        end
        if path == "legacy" then
            legacy(env)
        else
            Widgets.Native(env, legacy, eq)
        end
        local collector = { db = db, fresh = {}, serial = 0, revision = 0, reason = "L host fixture" }
        function collector:Now()
            return state.at
        end
        for _, key in ipairs({ "Scan", "Request", "Context" }) do
            collector[key] = function()
                error("unexpected acquisition " .. key)
            end
        end
        local ui = ns.Dashboard.New(env, collector)
        if mode == "archived" then
            ui.options.archived = true
        end
        local function settle()
            local ticks = 0
            while ui.buildJob do
                ticks = ticks + 1
                check(ticks < 20000, "bounded build")
                ui.buildDriver.scripts.OnUpdate(ui.buildDriver, 0.016)
            end
        end
        if path == "fallback" then
            control.before = function(_, key)
                if key == "UpdateScrollChildRect" and ui.publishing then
                    witness.reached = true
                    error("injected publication capability failure")
                end
            end
        end
        local ok, why = xpcall(function()
            ui:Toggle()
            settle()
            if path == "fallback" then
                check(witness.reached, "publication capability reached")
                witness.failed = not not ui.retained
                check(witness.failed, "capability failure retained")
                control.before = nil
                collector.serial = collector.serial + 1
                collector.revision = collector.revision + 1
                ui:Refresh()
                settle()
                witness.recovered = ui.completed ~= nil and not ui.retained and ui.viewport.kind == "Frame"
                check(witness.recovered, "public Frame recovery")
            end
            check(ui.completed and not ui.retained, "completed fixture")
            eq(ui.viewport.kind, path == "native" and "ScrollFrame" or "Frame", "viewport path")
            eq(#ui.rows, count, "row count")
        end, debug.traceback)
        control.before = nil
        if not ok then
            error(why, 0)
        end
        return {
            ui = ui,
            env = env,
            collector = collector,
            state = state,
            root = root,
            ns = ns,
            settle = settle,
            fallback = witness,
        }
    end
    function F.Frame(ui, elapsed)
        ui.frame.scripts.OnUpdate(ui.frame, elapsed == nil and 0 or elapsed)
    end
    function F.Wheel(ui, delta)
        ui.viewport.scripts.OnMouseWheel(ui.viewport, delta == nil and -1 or delta)
    end
    function F.Unchanged(...)
        local records = {}
        local function visit(t)
            if type(t) ~= "table" or records[t] then
                return
            end
            local record = { meta = getmetatable(t), edges = {} }
            records[t] = record
            for k, v in next, t do
                record.edges[k] = v
                visit(k)
                visit(v)
            end
        end
        for i = 1, select("#", ...) do
            visit(select(i, ...))
        end
        return function()
            for t, record in pairs(records) do
                eq(getmetatable(t), record.meta, "unchanged metatable")
                for k, v in next, t do
                    eq(v, record.edges[k], "unchanged raw edge")
                end
                for k, v in next, record.edges do
                    eq(rawget(t, k), v, "retained raw edge")
                end
            end
        end
    end
    function F.Surface(ui)
        support()
        return Surface.Surface(ui)
    end
    function F.Equivalent(a, b, path)
        support()
        return Surface.Equivalent(a, b, eq, check, path)
    end
    return F
end

-- Preserve absent/inherited raw slots, including when setup or callbacks throw.
function Factory.Restoring(body)
    local restores, result = {}, nil
    local function replace(owner, key, value)
        local old = rawget(owner, key)
        restores[#restores + 1] = function()
            rawset(owner, key, old)
        end
        rawset(owner, key, value)
    end
    local function pack(...)
        return { n = select("#", ...), ... }
    end
    local ok, why = xpcall(function()
        result = pack(body(replace))
    end, debug.traceback)
    for i = #restores, 1, -1 do
        restores[i]()
    end
    if not ok then
        error(why, 0)
    end
    return unpack(result, 1, result.n)
end

return Factory
