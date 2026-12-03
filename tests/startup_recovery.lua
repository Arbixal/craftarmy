-- U22 source revision2: local production-identity fixtures, NOT Retail API evidence.
io.stdout:setvbuf("no")
assert(
    #arg == 0 or (#arg == 1 and (arg[1] == "--baseline" or arg[1] == "--pre-f1")),
    "sole optional argument --baseline or --pre-f1"
)
local baseline = arg[1] == "--baseline"
local preF1 = arg[1] == "--pre-f1"
local function read(p)
    local f = assert(io.open(p, "rb"))
    local s = f:read("*a")
    f:close()
    return s
end
-- Inspected helper definitions only, never U19's case list/newview execution.
local source = read("tests/legacy_ready_scroll.lua")
local prefix = source:sub(1, assert(source:find('for _, path in ipairs({ "legacy", "fallback" }) do', 1, true)) - 1)
local loader = 'assert(loadfile("CraftArmy/" .. name .. ".lua"))("CraftArmy", ns)'
local a = assert(prefix:find(loader, 1, true))
assert(not prefix:find(loader, a + #loader, true))
prefix = prefix:sub(1, a - 1)
    .. "assert(loadfile(name=='Dashboard' and (baseline and "
    .. "'artifacts/u22-comparison/source/CraftArmy__Dashboard.lua.preimage' or preF1 "
    .. "and "
    .. "'artifacts/u22-comparison/writer/run-24/CraftArmy__Dashboard.lua.snapshot') "
    .. "or 'CraftArmy/'..name..'.lua'))('CraftArmy',ns)"
    .. prefix:sub(a + #loader)
local H = assert(loadstring("local baseline,preF1=...\n" .. prefix .. [[
return {eq=eq,check=check,case=case,modules=modules,packs=packs,private=private,
 widgetsFactory=widgetsFactory,nativeFactory=nativeFactory,surface=surface,equivalent=equivalent,
 unchanged=unchanged,treeHovers=treeHovers,measured=measured,bounds=bounds,
 finish=function() print(string.format(
     'U22: %d groups passed; %d failed; %d assertions (mocked local only)',passed,failed,checks)); if
     failed>0 then os.exit(1) end end}
]], "@U22-helper-only"))(baseline, preF1)
local eq, check, case, private = H.eq, H.check, H.case, H.private
local function native(v)
    return private(v.ui.Render, "native")
end
local function ticket(v)
    return private(v.ui.StartBuild, "startupRecovery")
end
local function track(v, body)
    local ids = { [v.refresh] = "Refresh", [v.start] = "StartBuild", [v.ns.ViewModel.NewBuildJob] = "Build" }
    eq(debug.gethook(), nil, "no inherited hook")
    debug.sethook(function(event)
        local fn = debug.getinfo(2, "f").func
        if event == "call" and ids[fn] then
            local k = ids[fn]
            v.counts[k] = v.counts[k] + 1
        end
        if v.boundary then
            v.boundary(event, fn)
        end
    end, "cr")
    local ok, why = xpcall(body, debug.traceback)
    debug.sethook()
    assert(ok, why)
end
local function frame(v, elapsed)
    track(v, function()
        v.ui.frame.scripts.OnUpdate(v.ui.frame, elapsed or 0.016)
    end)
end
local function settle(v)
    track(v, function()
        local ticks = 0
        while v.ui.buildJob do
            ticks = ticks + 1
            check(ticks < 20000, "bounded build")
            v.ui.buildDriver.scripts.OnUpdate(v.ui.buildDriver, 0.016)
        end
    end)
end
local function refresh(v)
    track(v, function()
        v.ui:Refresh()
    end)
    settle(v)
end
local function idle(v)
    local r, b = v.counts.Refresh, v.counts.Build
    for _ = 1, 300 do
        frame(v)
    end
    eq(v.counts.Refresh, r, "no automatic retry in idle300")
    eq(v.counts.Build, b, "no second automatic job")
end
local function newview(size, variant)
    local ns = H.modules()
    local db, root = ns.Storage.New()
    local tokens = {}
    for i = 1, size do
        local p = H.packs[(i - 1) % 8 + 1]
        local who = assert(ns.Core.Copy(p[1]))
        who.guid = "u22-" .. i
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
        check(ns.Storage.Apply(db, who, p[2], obs, p[4], p[5]))
        tokens[i] =
            { guid = who.guid, id = p[2].skillLineID, token = assert(ns.Storage.Token(db, who.guid, p[2].skillLineID)) }
    end
    local st = { at = 200, guid = "u22-1", combat = false }
    local control = {}
    if variant == "decline" then
        control.missing = "GetScrollChild"
    end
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
    H.nativeFactory(H.widgetsFactory(eq, check), eq, check)(e)
    local c = { db = db, fresh = {}, serial = 0, revision = 0, reason = "U22 synthetic saved storage" }
    function c:Now()
        return st.at
    end
    local v = {
        ns = ns,
        db = db,
        root = root,
        st = st,
        e = e,
        c = c,
        control = control,
        tokens = tokens,
        counts = { Refresh = 0, StartBuild = 0, Build = 0 },
        faults = 0,
        acquisition = 0,
    }
    for _, key in ipairs({ "Scan", "Request", "Context" }) do
        c[key] = function()
            v.acquisition = v.acquisition + 1
            error("No acquisition " .. key)
        end
    end
    local graph = H.unchanged(root, c.fresh)
    v.verify = function()
        graph()
        eq(v.acquisition, 0, "no acquisition or scan to recover")
        for _, t in ipairs(tokens) do
            eq(ns.Storage.Token(db, t.guid, t.id), t.token, "whole-account token identity")
        end
    end
    local m = getmetatable(e.UIParent).__index
    local parent = m.SetParent
    m.SetParent = function(w, p)
        local n = v.ui and native(v)
        if variant == "migration" and n and n.disabled and w.nativeSlot and p == n.fallbackViewport then
            return
        end
        return parent(w, p)
    end
    v.ui = ns.Dashboard.New(e, c)
    local ui = v.ui
    v.refresh = ui.Refresh
    v.start = ui.StartBuild
    control.before = function(w, key)
        if key == "UpdateScrollChildRect" and variant == "persistent" and v.faults > 0 then
            v.faults = v.faults + 1
            error("persistent native fault")
        end
        local rich = ui.publishing and #ui.rows == size and w.child and w.child.height > 28
        if rich and key == "GetVerticalScrollRange" and (variant == "stale" or variant == "deferred") then
            control.range = 0
        end
        if
            key == "UpdateScrollChildRect"
            and v.faults == 0
            and (
                (
                    rich
                    and (
                        variant == "throw"
                        or variant == "persistent"
                        or variant == "migration"
                        or variant == "invalid"
                    )
                ) or (variant == "incomplete" and native(v) and not ui.completed)
            )
        then
            v.faults = v.faults + 1
            if variant == "invalid" then
                c.db = { invalidU22 = true }
            end
            error("injected native fault")
        end
    end
    track(v, function()
        ui:Toggle()
    end)
    settle(v)
    if variant == "deferred" then
        control.range = nil
        control.before = nil
    end
    eq(v.counts.Build, 1, "one initial saved-source build")
    return v
end
local function hovers(v)
    local ui, e, ns = v.ui, v.e, v.ns
    local out = { trees = H.treeHovers(ui, e, ns), cells = {} }
    for i, w in ipairs(ui.widgets) do
        eq(w.row, ui.rows[ui.offset + i], "exact destination binding")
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
local function decorations(v, dots, cyan)
    local I = v.ns.ViewModel.index
    local d, c, b = 0, 0, 0
    for _, w in ipairs(v.ui.widgets) do
        eq(w.row, v.ui.rows[v.ui.offset + _], "bound observation")
        local cell = w.cells[I.Concentration]
        local value = w.row.concentrationValue
        eq(cell.bar.value, value.quantity, "observed value unchanged")
        check(value.maxQuantity == 1000)
        if cell.bar.shown then
            b = b + 1
        end
        if cell.estimate.shown then
            c = c + 1
        end
        if w.cells[I.Name].currentDot.shown then
            d = d + 1
            eq(w.row.guid, "u22-1", "dot actual GUID")
        end
    end
    eq(d, dots, "GUID-qualified dots")
    eq(c, cyan, "eligible cyan gain only")
    eq(b, 12, "observed bars")
end
local function ready(v)
    check(v.ui.completed and not v.ui.retained and not v.ui.buildJob and not v.ui.publishing, "ready completed source")
    check(v.ui:ActionsReady(), "normal saved-row interaction")
    eq(#v.ui.rows, #v.tokens)
    eq(v.ui.offset, 0)
    decorations(v, 1, 2)
    v.verify()
end
local function equalLegacy(v, oracle)
    H.equivalent(H.surface(v.ui), H.surface(oracle.ui), "full legacy surface, no normalization")
    H.equivalent(hovers(v), hovers(oracle), "all14 cells/eight trees normal+Shift content/provenance")
end
local function flat(v)
    local l = private(v.ui.Render, "setterLedger")
    check(l and l.valid, "valid flat ledger")
    eq(l.seen, nil)
    local widgets, entries = 0, 0
    for _, values in pairs(l.settings) do
        widgets = widgets + 1
        for _, entry in pairs(values) do
            entries = entries + 1
            for k, x in pairs(entry) do
                check(
                    k == "fn" and type(x) == "function"
                        or k ~= "fn" and (type(x) == "number" or type(x) == "string" or type(x) == "boolean"),
                    "flat primitive immutable tuple"
                )
            end
        end
    end
    eq(l.widgets, widgets)
    eq(l.entries, entries)
    check(widgets <= 2048 and entries <= 4096)
end
local function budget(v, target)
    local setting = private(v.ui.Render, "setting")
    local tuples = 0
    local s = H.measured(v.ui, v.e, v.c, v.ns, function()
        -- Additional return observer is not a production wrapper; H.measured owns
        -- the call hook, so tuple call identity is counted by a separate paint below.
        v.ui:ScrollTo(target)
    end)
    H.bounds(s, 1, 24, 700)
    eq(v.ui.offset, target, "independent movement destination")
    flat(v)
    v.verify()
    eq(debug.gethook(), nil)
    debug.sethook(function(event)
        if event == "call" and debug.getinfo(2, "f").func == setting then
            tuples = tuples + 1
        end
    end, "c")
    local destination = target == 3 and 0 or 3
    local ok, why = pcall(v.ui.ScrollTo, v.ui, destination)
    debug.sethook()
    assert(ok, why)
    eq(v.ui.offset, destination)
    check(tuples <= 200, "U21 allocation-free lookup budget")
    flat(v)
    v.verify()
end
for _, size in ipairs({ 48, 96 }) do
    for _, variant in ipairs({ "throw", "persistent", "stale", "deferred" }) do
        case("RED one-shot next-frame recovery " .. variant .. size, function()
            local v = newview(size, variant)
            local n = native(v)
            check(n.disabled and n.migrated and not n.pendingMigration and not n.physicalDirty and not n.unsafe)
            check(v.ui.retained, "first completed native failure retained")
            decorations(v, 0, 0)
            local r, s, b = v.counts.Refresh, v.counts.StartBuild, v.counts.Build
            frame(v)
            eq(v.counts.Refresh - r, 1, "one automatic production Refresh attempt")
            eq(v.counts.StartBuild - s, 1, "one normal production StartBuild")
            settle(v)
            eq(v.counts.Build, 2, "two source builds total")
            ready(v)
            check(
                native(v) == n and n.disabled and v.ui.viewport.kind == "Frame",
                "permanently disabled native; ready legacy"
            )
            local oracle = newview(size, "decline")
            ready(oracle)
            equalLegacy(v, oracle)
            local explicit = newview(size, "throw")
            refresh(explicit)
            ready(explicit)
            equalLegacy(v, explicit)
            budget(v, 3)
            v.ui:ScrollTo(0)
            eq(v.ui.offset, 0)
            ready(v)
            -- Identical movement history, including hidden native texture widths: never
            -- normalize those properties or compare a moved pool to an untouched pool.
            oracle.ui:ScrollTo(3)
            oracle.ui:ScrollTo(0)
            equalLegacy(v, oracle)
            explicit.ui:ScrollTo(3)
            explicit.ui:ScrollTo(0)
            equalLegacy(v, explicit)
            idle(v)
            eq(v.counts.Refresh, r + 1)
            eq(v.counts.Build, b + 1)
            v.verify()
            if variant == "persistent" then
                eq(v.faults, 1, "fault stays installed but native method never retried")
            end
            print(
                "U22 RECOVERY "
                    .. variant
                    .. " rows="
                    .. size
                    .. " autoRefresh=1 builds=2 disabled=true offset=0 noAcquisition=true"
            )
        end)
    end
end
for _, size in ipairs({ 48, 96 }) do
    for _, variant in ipairs({ "healthy", "decline" }) do
        case("healthy/no-recovery control " .. variant .. size, function()
            local v = newview(size, variant)
            ready(v)
            local r = v.counts.Refresh
            idle(v)
            eq(v.counts.Refresh, r)
            eq(v.counts.Build, 1)
            ready(v)
            if variant == "healthy" then
                check(not native(v).disabled)
                eq(v.ui.viewport.kind, "ScrollFrame")
            else
                eq(native(v), nil)
                eq(v.ui.viewport.kind, "Frame")
            end
        end)
    end
end
if baseline then
    H.finish()
    return
end

for _, variant in ipairs({ "incomplete", "migration", "invalid" }) do
    for _, size in ipairs({ 48, 96 }) do
        case("fail-closed/no-arm " .. variant .. size, function()
            local v = newview(size, variant)
            eq(ticket(v), nil)
            local r = v.counts.Refresh
            idle(v)
            eq(v.counts.Refresh, r)
            v.verify()
            if variant ~= "incomplete" then
                local n = native(v)
                check(n.pendingMigration and n.physicalDirty and n.unsafe)
                for _, slot in ipairs(n.pool) do
                    check(not slot.widget.shown or not slot.widget.parent.shown, "pool contained")
                end
            end
            if variant == "invalid" then
                check(not v.ui.completed and #v.ui.rows == 0, "rejected source, not usable zero observations")
            end
        end)
    end
end
case("retained native failure outside completed publication does not arm", function()
    local v = newview(48, "healthy")
    v.ui:Retain("ordinary historical state")
    v.control.before = function(_, key)
        if key == "UpdateScrollChildRect" then
            error("retained native fault")
        end
    end
    v.ui:Render()
    eq(ticket(v), nil)
    local r = v.counts.Refresh
    idle(v)
    eq(v.counts.Refresh, r)
    v.verify()
end)
case("genuine unsafe source rejection is not a capability-only transition", function()
    -- Keep a valid handle but invalidate completed context; invalid-handle
    -- options decline is separately covered by the invalid-during-fault cases.
    local v = newview(48, "healthy")
    v.c.revision = 1
    v.ui:Render()
    eq(ticket(v), nil)
    check(not native(v).disabled, "data rejection is not capability evidence")
    local r = v.counts.Refresh
    idle(v)
    eq(v.counts.Refresh, r)
    v.verify()
end)
case("ordinary earlier hover permits recovery; pending source build does not add another job", function()
    local v = newview(48, "throw")
    local cell = v.ui.widgets[1].cells[1]
    cell.scripts.OnEnter(cell)
    cell.scripts.OnLeave(cell)
    local r = v.counts.Refresh
    frame(v)
    eq(v.counts.Refresh, r + 1)
    settle(v)
    ready(v)
    local w = newview(48, "throw")
    track(w, function()
        w.ui:Refresh()
    end)
    check(w.ui.buildJob, "ordinary pending source")
    eq(ticket(w), nil)
    local innerR, b = w.counts.Refresh, w.counts.Build
    frame(w)
    eq(w.counts.Refresh, innerR)
    eq(w.counts.Build, b)
    settle(w)
    ready(w)
end)

local cancellations = {
    {
        "Refresh",
        function(v)
            refresh(v)
        end,
    },
    {
        "Retain",
        function(v)
            v.ui:Retain("new lifecycle retention")
        end,
    },
    {
        "StopBuild",
        function(v)
            v.ui:StopBuild()
        end,
    },
    {
        "DropCompleted",
        function(v)
            v.ui:DropCompleted()
        end,
    },
    {
        "hide",
        function(v)
            v.ui.frame:Hide()
        end,
    },
    {
        "source",
        function(v)
            v.c.db = {}
        end,
    },
    {
        "fresh",
        function(v)
            v.c.fresh = {}
        end,
    },
    {
        "serial",
        function(v)
            v.c.serial = 1
        end,
    },
    {
        "revision",
        function(v)
            v.c.revision = 1
        end,
    },
    {
        "options-reference",
        function(v)
            v.ui.options = assert(v.ns.Core.Copy(v.ui.options))
        end,
    },
    {
        "options-value",
        function(v)
            v.ui.options.sortDescending = true
        end,
    },
    {
        "GUID",
        function(v)
            v.ui.options.currentPlayerGUID = "other"
        end,
    },
    {
        "rows",
        function(v)
            v.ui.rows = {}
        end,
    },
    {
        "completed",
        function(v)
            v.ui.completed = {}
        end,
    },
    {
        "context",
        function(v)
            v.ui.completed.context = assert(v.ns.Core.Copy(v.ui.completed.context))
        end,
    },
    {
        "viewport",
        function(v)
            v.ui.viewport = {}
        end,
    },
    {
        "roster",
        function(v)
            v.ui.widgets = {}
        end,
    },
    {
        "frame",
        function(v)
            v.ui.frame = {
                scripts = v.ui.frame.scripts,
                IsShown = function()
                    return true
                end,
            }
        end,
    },
    {
        "scroll-request",
        function(v)
            v.ui:ScrollTo(0)
        end,
    },
    {
        "offset",
        function(v)
            v.ui.offset = 3
        end,
    },
    {
        "write-epoch",
        function(v)
            v.ui:Render()
        end,
    },
    {
        "wrapped-Refresh",
        function(v)
            local original = v.ui.Refresh
            v.ui.Refresh = function(...)
                v.opaque = (v.opaque or 0) + 1
                return original(...)
            end
        end,
    },
    {
        "wrapped-StartBuild",
        function(v)
            local original = v.ui.StartBuild
            v.ui.StartBuild = function(...)
                v.opaque = (v.opaque or 0) + 1
                return original(...)
            end
        end,
    },
    {
        "combat",
        function(v)
            v.st.combat = true
        end,
    },
}
for _, entry in ipairs(cancellations) do
    case("ticket cancellation " .. entry[1], function()
        local v = newview(48, "throw")
        check(ticket(v), "armed fixture ticket")
        entry[2](v)
        local r, b = v.counts.Refresh, v.counts.Build
        frame(v)
        eq(ticket(v), nil, "consumed/cancelled before callback")
        eq(v.counts.Refresh, r)
        eq(v.counts.Build, b)
        eq(v.opaque, nil, "never bypass or invoke opaque public wrappers")
        v.verify()
    end)
end
case("source revision/token changes cancel, preserve new saved data", function()
    local v = newview(48, "throw")
    local p = H.packs[1]
    local who = assert(v.ns.Core.Copy(p[1]))
    who.guid = "u22-1"
    who.classToken = "MAGE"
    local old = v.tokens[1].token
    check(
        v.ns.Storage.Apply(v.db, who, p[2], assert(v.ns.Core.Copy(p[3])), 101, p[5]),
        "deliberate fixture new observation"
    )
    check(v.ns.Storage.Token(v.db, "u22-1", p[2].skillLineID) ~= old, "new source token")
    local changed = H.unchanged(v.root, v.c.fresh)
    local r = v.counts.Refresh
    frame(v)
    eq(v.counts.Refresh, r)
    eq(ticket(v), nil)
    changed()
end)
for _, failure in ipairs({ "clock", "scheduler", "legacy-paint" }) do
    case("consumed failed rebuild " .. failure, function()
        local v = newview(48, "throw")
        local r = v.counts.Refresh
        if failure == "clock" then
            v.st.at = nil
        elseif failure == "scheduler" then
            v.ui.buildDriver.hook = function(_, key)
                if key == "SetScript" then
                    error("scheduler fault")
                end
            end
        else
            for _, w in ipairs(v.ui.widgets) do
                w.cells[1].label.hook = function(_, key)
                    if key == "SetText" then
                        error("legacy paint fault")
                    end
                end
            end
        end
        frame(v)
        settle(v)
        eq(
            v.counts.Refresh,
            r + (failure == "clock" and 0 or 1),
            "A1 clock refusal precedes Refresh; entered failing rebuilds attempt once"
        )
        local gated = not v.ui:ActionsReady()
        if failure == "clock" then
            local cyan = 0
            for _, w in ipairs(v.ui.widgets) do
                if w.cells[v.ns.ViewModel.index.Concentration].estimate.shown then
                    cyan = cyan + 1
                end
            end
            eq(cyan, 0, "unknown clock never projects cyan")
            print(
                "U22 CLOCK nil completed="
                    .. tostring(v.ui.completed ~= nil)
                    .. " retained="
                    .. tostring(v.ui.retained)
                    .. " ActionsReady="
                    .. tostring(not gated)
                    .. " cyan="
                    .. cyan
                    .. " automaticRefresh="
                    .. (v.counts.Refresh - r)
                    .. " builds="
                    .. v.counts.Build
            )
        end
        eq(ticket(v), nil)
        idle(v)
        v.verify()
        v.st.at = 200
        v.ui.buildDriver.hook = nil
        for _, w in ipairs(v.ui.widgets) do
            w.cells[1].label.hook = nil
        end
        refresh(v)
        ready(v)
        check(native(v).disabled, "safe explicit recovery still legacy")
        check(gated, "failed rebuild stays gated")
    end)
end

-- A1: admission clock domain is separate from normal source-build clock policy.
local clockDomain = {
    { "nil" },
    { "missing" },
    { "throw" },
    { "nan", 0 / 0 },
    { "positive-infinity", math.huge },
    { "negative-infinity", -math.huge },
    { "negative", -1 },
    { "fraction", 200.5 },
    { "false", false },
    { "string", "200" },
    { "table", {} },
    { "zero", 0, true },
    { "integer", 200, true },
}
for _, size in ipairs({ 48, 96 }) do
    for _, entry in ipairs(clockDomain) do
        case("A1 clock admission " .. entry[1] .. size, function()
            local v = newview(size, "throw")
            check(ticket(v), "armed before clock admission")
            local original = v.c.Now
            local reads = 0
            local readsAtRefresh
            if entry[1] == "missing" then
                v.c.Now = nil
            else
                v.c.Now = function()
                    reads = reads + 1
                    if entry[1] == "throw" then
                        error("fixture clock throw")
                    end
                    return entry[2]
                end
            end
            v.boundary = function(event, fn)
                if event == "call" and fn == v.refresh then
                    readsAtRefresh = reads
                    eq(reads, 1, "one admission clock before Refresh")
                end
            end
            local r, b = v.counts.Refresh, v.counts.Build
            frame(v)
            v.boundary = nil
            settle(v)
            eq(ticket(v), nil, "clock admission consumed once")
            if entry[3] then
                eq(readsAtRefresh, 1)
                eq(v.counts.Refresh, r + 1)
                eq(v.counts.Build, b + 1)
                check(
                    v.ui.completed and not v.ui.retained and v.ui:ActionsReady(),
                    "valid integer clock enters normal source build"
                )
                decorations(v, 1, entry[2] == 0 and 0 or 2)
            else
                eq(reads, entry[1] == "missing" and 0 or 1, "one protected clock query, no later build clock")
                eq(readsAtRefresh, nil)
                eq(v.counts.Refresh, r)
                eq(v.counts.Build, b)
                check(v.ui.retained and not v.ui:ActionsReady(), "invalid admission clock stays retained/gated")
                decorations(v, 0, 0)
            end
            local beforeIdle = reads
            idle(v)
            eq(reads, beforeIdle, "idle does not retry clock preflight")
            v.verify()
            print(
                "U22 A1 CLOCK "
                    .. entry[1]
                    .. " rows="
                    .. size
                    .. " autoRefresh="
                    .. (v.counts.Refresh - r)
                    .. " builds="
                    .. v.counts.Build
            )
            v.c.Now = original
            refresh(v)
            ready(v)
            check(native(v).disabled, "explicit safe recovery stays legacy")
        end)
    end
end
for _, size in ipairs({ 48, 96 }) do
    case("A1 later clock loss remains observed-only " .. size, function()
        local v = newview(size, "throw")
        local original = v.c.Now
        local reads = 0
        v.c.Now = function()
            reads = reads + 1
            if reads == 1 then
                return 200
            end
        end
        local r, b = v.counts.Refresh, v.counts.Build
        frame(v)
        settle(v)
        eq(v.counts.Refresh, r + 1)
        eq(v.counts.Build, b + 1)
        check(reads > 1, "time lost only after successful preflight")
        check(
            v.ui.completed and not v.ui.retained and v.ui:ActionsReady(),
            "ordinary build retains observed-only policy"
        )
        decorations(v, 1, 0)
        eq(ticket(v), nil)
        idle(v)
        v.verify()
        print("U22 A1 LATER CLOCK LOSS rows=" .. size .. " autoRefresh=1 builds=2 observedOnly=true cyan=0")
        v.c.Now = original
        refresh(v)
        ready(v)
    end)
end

local boundaries =
    { "visibility", "combat", "Check", "Revision", "flatEqual", "matches", "clock-callback", "clock-validation" }
for _, boundary in ipairs(boundaries) do
    for _, throws in ipairs({ false, true }) do
        for _, action in ipairs({ "new-job", "new-source", "new-paint", "new-retain", "new-hover", "new-input" }) do
            case("consume reentry " .. boundary .. "/" .. action .. " throw=" .. tostring(throws), function()
                local v = newview(48, "throw")
                local ui = v.ui
                check(ticket(v), "armed before consumption")
                local target
                local admissionClockReturned = false
                local admissionClockReads = 0
                if boundary == "clock-callback" or boundary == "clock-validation" then
                    v.c.Now = function()
                        admissionClockReads = admissionClockReads + 1
                        return 200
                    end
                end
                if boundary == "visibility" then
                    target = ui.frame.IsShown
                elseif boundary == "combat" then
                    target = v.e.InCombatLockdown
                elseif boundary == "Check" or boundary == "Revision" then
                    target = v.ns.Storage[boundary]
                elseif boundary == "clock-callback" then
                    target = v.c.Now
                elseif boundary == "clock-validation" then
                    target = v.ns.Core.Integer
                else
                    target = assert(private(ui.StartBuild, boundary), "private validation boundary")
                end
                local fired = false
                local saved
                local selected = { key = "newer-selection" }
                v.boundary = function(event, fn)
                    if event == "return" and fn == v.c.Now then
                        admissionClockReturned = true
                    end
                    -- Storage.Check tail-forwards guarded(): Lua5.1 has no ordinary return
                    -- event for that function identity. Its call boundary is real/reachable.
                    if event ~= (boundary == "Check" and "call" or "return") or fn ~= target or fired then
                        return
                    end
                    if boundary == "clock-validation" and not admissionClockReturned then
                        return
                    end
                    fired = true
                    eq(ticket(v), nil, "consumed before first callback")
                    if boundary == "clock-callback" or boundary == "clock-validation" then
                        eq(admissionClockReads, 1, "one clock query before callback/validation reentry")
                    end
                    if action == "new-job" then
                        ui:Refresh()
                    elseif action == "new-source" then
                        v.c.db = v.ns.Storage.New()
                        ui:Refresh()
                    elseif action == "new-paint" then
                        ui:Render()
                    elseif action == "new-retain" then
                        ui:Retain("newer retention")
                    elseif action == "new-hover" then
                        local cell = ui.widgets[1].cells[1]
                        cell.scripts.OnEnter(cell)
                    else
                        ui:ScrollTo(0)
                    end
                    ui.selected = selected
                    saved = {
                        rows = ui.rows,
                        completed = ui.completed,
                        job = ui.buildJob,
                        presentation = ui.presentation,
                        retained = ui.retained,
                        offset = ui.offset,
                        selection = ui.selection.text,
                        hover = private(ui.StartBuild, "hoverVersion"),
                    }
                    if throws then
                        error("reentrant validation throw")
                    end
                end
                local r = v.counts.Refresh
                frame(v)
                v.boundary = nil
                check(fired, "target validation reached")
                eq(v.counts.Refresh, r, "old ticket never enters production Refresh after reentry")
                eq(ui.rows, saved.rows)
                eq(ui.completed, saved.completed)
                eq(ui.buildJob, saved.job)
                eq(ui.presentation, saved.presentation)
                eq(ui.retained, saved.retained)
                eq(ui.offset, saved.offset)
                eq(ui.selected, selected)
                eq(ui.selection.text, saved.selection)
                eq(private(ui.StartBuild, "hoverVersion"), saved.hover)
                eq(ticket(v), nil)
                v.verify()
            end)
        end
    end
end

-- A2/F1: in-place drift is not an epoch/reference-changing reentry action.
do
    local function unchangedOwner(v, q)
        local ui = v.ui
        eq(v.c.db, q.db)
        eq(v.c.fresh, q.fresh)
        eq(v.c.serial, q.serial)
        eq(v.c.revision, q.revision)
        eq(ui.options, q.options)
        eq(ui.completed, q.completed)
        eq(ui.rows, q.rows)
        eq(ui.completed.context, q.context)
        eq(q.context.options, q.contextOptions)
        for key, name in pairs({
            version = "buildVersion",
            render = "renderVersion",
            epoch = "writeEpoch",
            scroll = "scrollRequest",
        }) do
            eq(private(ui.StartBuild, name), q[key], "A2 unchanged cheap owner " .. name)
        end
        eq(ui.offset, q.offset)
        eq(ui.frame, q.frame)
        eq(ui.viewport, q.viewport)
        eq(ui.widgets, q.roster)
    end
    local function updatedState(v, q)
        local graph = H.unchanged(v.root, v.c.fresh, v.ui.options, q.contextOptions)
        local tokens = {}
        for i, t in ipairs(v.tokens) do
            tokens[i] = v.ns.Storage.Token(v.db, t.guid, t.id)
        end
        return function()
            graph()
            eq(v.acquisition, 0)
            for i, t in ipairs(v.tokens) do
                eq(v.ns.Storage.Token(v.db, t.guid, t.id), tokens[i], "A2 updated token preserved")
            end
        end
    end
    local function mutate(v, q, mode)
        if mode == "source" then
            local p = H.packs[1]
            local who = assert(v.ns.Core.Copy(p[1]))
            who.guid = "u22-1"
            who.classToken = "MAGE"
            check(
                v.ns.Storage.Apply(
                    v.db,
                    who,
                    p[2],
                    { unspent = v.ns.Core.Observation("observed", 37, 201, "A2 deliberate new observation") },
                    201,
                    p[5]
                )
            )
            check(v.ns.Storage.Revision(v.db) ~= q.sourceRevision, "A2 same-handle source revision advanced")
            check(
                v.ns.Storage.Token(v.db, "u22-1", p[2].skillLineID) ~= v.tokens[1].token,
                "A2 same-handle token advanced"
            )
        elseif mode == "context-options" then
            q.contextOptions.sortDescending = true
        else
            v.ui.options.sortDescending = true
        end
        unchangedOwner(v, q)
        return updatedState(v, q)
    end
    local function lateDrift(size, boundary, mode, throws)
        local v = newview(size, "throw")
        local q = assert(ticket(v))
        local fired = false
        local verify
        local originalNow = v.c.Now
        local reads = 0
        local clockReturned = false
        v.c.Now = function()
            reads = reads + 1
            if boundary == "actual-Now" and not fired then
                fired = true
                eq(ticket(v), nil, "A2 actual callback consumes first")
                verify = mutate(v, q, mode)
                if throws then
                    error("A2 actual Now post-mutation throw")
                end
            end
            return 200
        end
        local target = boundary == "visibility" and v.ui.frame.IsShown
            or boundary == "combat" and v.e.InCombatLockdown
            or boundary == "clock" and v.c.Now
            or boundary == "integer" and v.ns.Core.Integer
        if boundary ~= "actual-Now" then
            v.boundary = function(event, fn)
                if event == "return" and fn == v.c.Now then
                    clockReturned = true
                end
                if fired or event ~= "return" or fn ~= target or (boundary == "integer" and not clockReturned) then
                    return
                end
                fired = true
                eq(ticket(v), nil, "A2 hook consumes first")
                verify = mutate(v, q, mode)
                if throws then
                    error("A2 late boundary post-mutation throw")
                end
            end
        end
        local r, b = v.counts.Refresh, v.counts.Build
        frame(v)
        v.boundary = nil
        check(fired, "A2 late mutation fired")
        check(verify, "A2 updated state snapshotted")
        verify()
        print(
            "U22 A2 DRIFT "
                .. boundary
                .. "/"
                .. mode
                .. " rows="
                .. size
                .. " throw="
                .. tostring(throws)
                .. " autoRefresh="
                .. (v.counts.Refresh - r)
                .. " builds="
                .. (v.counts.Build - b)
                .. " updatedStatePreserved=true"
        )
        eq(v.counts.Refresh, r, "A2 old ticket must refuse late captured-scope drift")
        eq(v.counts.Build, b, "A2 no old automatic job")
        unchangedOwner(v, q)
        eq(ticket(v), nil)
        eq(v.ui.buildJob, nil)
        check(v.ui.retained and not v.ui:ActionsReady(), "A2 retained/gated after drift")
        local before = reads
        idle(v)
        eq(reads, before, "A2 no clock retry in idle300")
        verify()
        v.c.Now = originalNow
    end
    for _, size in ipairs({ 48, 96 }) do
        for _, boundary in ipairs({ "visibility", "combat", "clock", "integer" }) do
            for _, mode in ipairs({ "options", "context-options", "source" }) do
                for _, throws in ipairs({ false, true }) do
                    case(
                        "A2 late drift " .. boundary .. "/" .. mode .. size .. " throw=" .. tostring(throws),
                        function()
                            lateDrift(size, boundary, mode, throws)
                        end
                    )
                end
            end
        end
    end
    for _, size in ipairs({ 48, 96 }) do
        for _, mode in ipairs({ "options", "source" }) do
            for _, throws in ipairs({ false, true }) do
                case("A2 actual Now drift " .. mode .. size .. " throw=" .. tostring(throws), function()
                    lateDrift(size, "actual-Now", mode, throws)
                end)
            end
        end
    end
    for _, size in ipairs({ 48, 96 }) do
        for _, where in ipairs({ "before", "actual-Now" }) do
            case("A2 replaced revision reader " .. where .. size, function()
                local v = newview(size, "throw")
                local S = v.ns.Storage
                local q = assert(ticket(v))
                local original = S.Revision
                local calls = 0
                local fired = false
                local function replace()
                    fired = true
                    S.Revision = function(...)
                        calls = calls + 1
                        return original(...)
                    end
                    unchangedOwner(v, q)
                end
                if where == "before" then
                    replace()
                else
                    v.c.Now = function()
                        replace()
                        return 200
                    end
                end
                local r, b = v.counts.Refresh, v.counts.Build
                frame(v)
                check(fired)
                eq(v.counts.Refresh, r, "A2 replaced reader cannot admit old ticket")
                eq(v.counts.Build, b)
                eq(ticket(v), nil)
                check(v.ui.retained and not v.ui.buildJob)
                unchangedOwner(v, q)
                local before = calls
                idle(v)
                eq(calls, before, "A2 no reader retry")
                S.Revision = original
                v.verify()
                print("U22 A2 READER " .. where .. " rows=" .. size .. " autoRefresh=0 builds=0")
            end)
        end
    end
    for _, size in ipairs({ 48, 96 }) do
        for _, mode in ipairs({ "added", "removed", "table", "metatable", "false-metatable", "oversize" }) do
            case("A2 raw option domain " .. mode .. size, function()
                local v = newview(size, "throw")
                local q = assert(ticket(v))
                local fired = false
                local traps = 0
                local function trap()
                    traps = traps + 1
                    error("A2 raw option metamethod must not run")
                end
                v.c.Now = function()
                    fired = true
                    if mode == "added" then
                        q.contextOptions.a2extra = true
                    elseif mode == "removed" then
                        local k = next(q.contextOptions)
                        check(k ~= nil)
                        q.contextOptions[k] = nil
                    elseif mode == "table" then
                        q.contextOptions.a2extra = setmetatable({}, { __eq = trap })
                    elseif mode == "oversize" then
                        for i = 1, 17 do
                            q.contextOptions["a2extra" .. i] = true
                        end
                    else
                        local meta = { __metatable = "locked", __index = trap, __eq = trap }
                        if mode == "false-metatable" then
                            meta.__metatable = false
                        end
                        setmetatable(q.contextOptions, meta)
                    end
                    unchangedOwner(v, q)
                    return 200
                end
                local r, b = v.counts.Refresh, v.counts.Build
                frame(v)
                check(fired)
                eq(v.counts.Refresh, r, "A2 raw option domain refused")
                eq(v.counts.Build, b)
                eq(traps, 0)
                eq(ticket(v), nil)
                idle(v)
                eq(traps, 0)
                v.verify()
            end)
        end
    end
end
H.finish()
