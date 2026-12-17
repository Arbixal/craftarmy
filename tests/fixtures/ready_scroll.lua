-- Explicit synthetic recipes for ready scrolling; not native API/FPS evidence.
-- Lazy imports and fresh addon module execution; no old-host/SelfTests acquisition.
local Ready = {}
local Widgets, Accounts
local function support()
    Widgets = Widgets or assert(loadfile("tests/fixtures/viewport_widgets.lua"))()
    Accounts = Accounts or assert(loadfile("tests/fixtures/viewport_accounts.lua"))()
end
local function eq(a, b, why)
    assert(a == b, (why or "equality") .. ": " .. tostring(a) .. " ~= " .. tostring(b))
end
local function namespace()
    support()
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
local function settler(ui)
    return function()
        local ticks = 0
        while ui.buildJob do
            ticks = ticks + 1
            assert(ticks < 20000, "bounded synthetic callback count")
            ui.buildDriver.scripts.OnUpdate(ui.buildDriver, 0.016)
        end
    end
end

function Ready.Frame(ui, elapsed)
    ui.frame.scripts.OnUpdate(ui.frame, elapsed == nil and 0 or elapsed)
end
function Ready.Wheel(ui, delta)
    ui.viewport.scripts.OnMouseWheel(ui.viewport, delta == nil and -1 or delta)
end

-- A restoration scope protects both instrumentation setup and body assertions.
local function pack(...)
    return { n = select("#", ...), ... }
end
function Ready.Restoring(body)
    local restores, results = {}, nil
    local function replace(owner, key, value)
        local old = rawget(owner, key)
        restores[#restores + 1] = function()
            owner[key] = old
        end
        owner[key] = value
    end
    local ok, why = xpcall(function()
        results = pack(body(replace))
    end, debug.traceback)
    for i = #restores, 1, -1 do
        restores[i]()
    end
    if not ok then
        error(why, 0)
    end
    return unpack(results, 1, results.n)
end
function Ready.WithHook(owner, key, factory, body)
    return Ready.Restoring(function(replace)
        replace(owner, key, factory(owner[key]))
        return body()
    end)
end

function Ready.Scroll()
    local ns = namespace()
    local packs = Accounts.Packs(ns, { guid = "Player-Fixture-A", name = "Fixture", realm = "Synthetic" }, eq)
    local db, root = ns.Storage.New()
    for n = 1, 48 do
        local p = packs[(n - 1) % 8 + 1]
        local who = assert(ns.Core.Copy(p[1]))
        who.guid = "scroll-rich-" .. n
        assert(ns.Storage.Apply(db, who, p[2], p[3], p[4], p[5]))
    end
    local state = { guid = "scroll-rich-1", at = 200, combat = false }
    local env = {
        UnitGUID = function()
            return state.guid
        end,
        InCombatLockdown = function()
            return state.combat
        end,
    }
    Widgets.Legacy(env, eq)
    local collector = { db = db, fresh = {}, serial = 0, revision = 0, reason = "private rich scroll fixture" }
    function collector:Now()
        return state.at
    end
    for _, key in ipairs({ "Scan", "Request", "Context" }) do
        collector[key] = function()
            error("unexpected acquisition " .. key)
        end
    end
    local ui = ns.Dashboard.New(env, collector)
    ui:Toggle()
    local settle = settler(ui)
    settle()
    assert(ui.completed and not ui.retained, "actual completed build")
    eq(#ui.rows, 48)
    eq(#ui.widgets, 12)
    return { ns = ns, ui = ui, env = env, collector = collector, state = state, root = root, settle = settle }
end

function Ready.Native(control)
    local ns = namespace()
    local packs = Accounts.Packs(ns, { guid = "Player-Fixture-A", name = "Fixture", realm = "Synthetic" }, eq)
    local db, root = ns.Storage.New()
    for n = 1, 48 do
        local p = packs[(n - 1) % 8 + 1]
        local who = assert(ns.Core.Copy(p[1]))
        who.guid = "native-" .. n
        assert(ns.Storage.Apply(db, who, p[2], p[3], p[4], p[5]))
    end
    local state = { at = 200, guid = "native-1", combat = false }
    local env = {
        nativeControl = control or {},
        UnitGUID = function()
            return state.guid
        end,
        InCombatLockdown = function()
            return state.combat
        end,
        C_ClassColor = {
            GetClassColor = function()
                return { r = 0.25, g = 0.50, b = 0.75 }
            end,
        },
    }
    Widgets.Native(env, function(e)
        Widgets.Legacy(e, eq)
    end, eq)
    local collector = { db = db, fresh = {}, serial = 0, revision = 0, reason = "native fixture" }
    function collector:Now()
        state.clocks = (state.clocks or 0) + 1
        return state.at
    end
    for _, key in ipairs({ "Request", "Scan", "Context" }) do
        collector[key] = function()
            error("unexpected acquisition " .. key)
        end
    end
    local ui = ns.Dashboard.New(env, collector)
    if control and control.options then
        ui.options = control.options
    end
    ui:Toggle()
    ui.offset = control and control.initialOffset or 0
    local settle = settler(ui)
    settle()
    return { ns = ns, ui = ui, env = env, collector = collector, state = state, root = root, settle = settle }
end

function Ready.Legacy(path)
    assert(path == "legacy" or path == "fallback", "explicit legacy recipe path")
    local ns = namespace()
    local packs = Accounts.Packs(ns, { guid = "U19-own", name = "Fixture", realm = "Fixture" }, eq)
    local db, root = ns.Storage.New()
    for n = 1, 48 do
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
        assert(ns.Storage.Apply(db, who, p[2], obs, p[4], p[5]))
    end
    local state = { at = 200, guid = "u19-1", combat = false }
    local control = {}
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
    if path == "legacy" then
        Widgets.Legacy(env, eq)
    else
        Widgets.Native(env, function(e)
            Widgets.Legacy(e, eq)
        end, eq)
    end
    local collector = { db = db, fresh = {}, serial = 0, revision = 0, reason = "U19 private fixture" }
    function collector:Now()
        return state.at
    end
    for _, key in ipairs({ "Scan", "Request", "Context" }) do
        collector[key] = function()
            error("unexpected acquisition " .. key)
        end
    end
    local ui = ns.Dashboard.New(env, collector)
    local settle = settler(ui)
    local publicationFaultReached = false
    if path == "fallback" then
        Ready.Restoring(function(replace)
            replace(control, "before", function(_, key)
                if key == "UpdateScrollChildRect" and ui.publishing then
                    publicationFaultReached = true
                    error("injected publication capability failure")
                end
            end)
            ui:Toggle()
            settle()
            assert(publicationFaultReached, "publication capability fault boundary reached")
            assert(ui.retained, "actual capability failure retained")
        end)
        collector.serial = collector.serial + 1
        collector.revision = collector.revision + 1
        ui:Refresh()
        settle()
    else
        ui:Toggle()
        settle()
    end
    assert(ui.completed and not ui.retained, "completed legacy fixture")
    eq(ui.viewport.kind, "Frame")
    eq(#ui.rows, 48)
    return {
        ns = ns,
        ui = ui,
        env = env,
        collector = collector,
        state = state,
        root = root,
        settle = settle,
        publicationFaultReached = publicationFaultReached,
    }
end

function Ready.Unchanged(root)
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
                assert(r.entries[k] ~= nil, "no added edge")
            end
        end
    end
end
function Ready.Proof(f)
    local ui, c, storage = f.ui, f.collector, f.ns.Storage
    local verify = Ready.Unchanged({ f.root, c.fresh, ui.rows })
    local tokens = {}
    for _, row in ipairs(ui.rows) do
        tokens[row] = storage.Token(c.db, row.guid, row.id)
    end
    local rows, completed = ui.rows, ui.completed
    return function()
        verify()
        eq(ui.rows, rows, "same rows")
        eq(ui.completed, completed, "same completed owner")
        for row, token in pairs(tokens) do
            eq(storage.Token(c.db, row.guid, row.id), token, "same row token")
        end
    end
end

function Ready.Observe(f, body)
    local ui, e, c, ns = f.ui, f.env, f.collector, f.ns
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
    Ready.Restoring(function(replace)
        local function wrap(owner, key, label, inspect)
            local old = owner[key]
            assert(type(old) == "function", key)
            replace(owner, key, function(...)
                stats[label] = stats[label] + 1
                if inspect then
                    inspect(...)
                end
                return old(...)
            end)
        end
        for _, key in ipairs({ "Active", "Read", "Check" }) do
            wrap(ns.Storage, key, key)
        end
        wrap(ns.Core, "Copy", "Copy", function(v)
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
        wrap(ns.ViewModel, "ConcentrationEstimate", "Estimate")
        wrap(c, "Now", "Clock")
        wrap(ui, "Render", "Render")
        for _, key in ipairs({ "NewBuildJob", "Row", "Build" }) do
            wrap(ns.ViewModel, key, "build")
        end
        wrap(ns.Storage, "NewIterator", "build")
        wrap(table, "sort", "build")
        wrap(e, "UnitGUID", "identity")
        local methods = getmetatable(e.UIParent).__index
        local names = {}
        for key, value in pairs(methods) do
            if type(value) == "function" then
                names[#names + 1] = key
            end
        end
        for _, key in ipairs(names) do
            wrap(methods, key, "widget")
        end
        body(stats)
    end)
    return stats
end

return Ready
