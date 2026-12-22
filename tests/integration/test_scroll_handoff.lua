-- Genuine collector/Commands handoff with synthetic widgets, not client/native evidence.
local lu = ...
local Collection = assert(loadfile("tests/fixtures/collection_continuity.lua"))()
local Widgets = assert(loadfile("tests/fixtures/viewport_widgets.lua"))()
local Runtime = assert(loadfile("tests/fixtures/viewport_runtime.lua"))()
local T, eq = {}, lu.assertIs
local function check(value, message)
    lu.assertTrue(not not value, message)
end
local function pack(...)
    return { n = select("#", ...), ... }
end
local function scoped(body)
    local restores = {}
    local function replace(object, key, value)
        local own = rawget(object, key)
        restores[#restores + 1] = function()
            object[key] = own
        end
        object[key] = value
    end
    local ok, why = xpcall(function()
        body(replace)
    end, debug.traceback)
    for n = #restores, 1, -1 do
        restores[n]()
    end
    assert(ok, why)
end
local function red(marker, body)
    local ok, why = pcall(body)
    eq(ok, false, "intended assertion RED: " .. marker)
    check(tostring(why):find(marker, 1, true), tostring(why))
end
local function fixture()
    local b = Collection.New({ installWidgets = Widgets.Legacy })
    local ui, c, st, env, root, cmd, _, frame, finish, _, step = b.setup()
    local refresh = Runtime.BindRefresh({ ns = b.NS, check = check, eq = eq })
    return {
        b = b,
        ns = b.NS,
        ui = ui,
        collector = c,
        state = st,
        env = env,
        root = root,
        commands = cmd,
        frame = frame,
        finish = finish,
        step = step,
        refresh = refresh,
    }
end
local function cleanBindings(f)
    local records = {}
    local function capture(t, k)
        records[#records + 1] = { t, k, rawget(t, k), t[k] }
    end
    for _, k in ipairs({ "Render", "Refresh", "StartBuild", "ScrollTo" }) do
        capture(f.ui, k)
    end
    for _, k in ipairs({ "Scan", "StartLoads", "Now" }) do
        capture(f.collector, k)
    end
    for _, k in ipairs({ "Active", "Read", "Check", "Token" }) do
        capture(f.ns.Storage, k)
    end
    capture(table, "sort")
    local methods = getmetatable(f.env.UIParent).__index
    for k, v in pairs(methods) do
        if type(v) == "function" then
            capture(methods, k)
        end
    end
    for _, w in ipairs(f.ui.widgets) do
        for _, cell in ipairs(w.cells) do
            for _, object in ipairs({ cell, cell.label, cell.estimate or cell.label, cell.currentDot or cell.label }) do
                for _, k in ipairs({ "SetText", "SetShown", "Hide", "IsShown" }) do
                    capture(object, k)
                end
            end
        end
    end
    return function()
        for _, r in ipairs(records) do
            eq(rawget(r[1], r[2]), r[3], "S05 raw cleanup " .. r[2])
            eq(r[1][r[2]], r[4], "S05 method cleanup " .. r[2])
        end
    end
end
local function renew(f, at, now)
    -- Collection.renew restores resolved methods; this envelope also restores raw absence.
    scoped(function(replace)
        replace(f.collector, "StartLoads", f.collector.StartLoads)
        f.b.renew(f.collector, f.state, at, now)
    end)
end
local function baseline(f)
    f.state.quantity = 100
    renew(f, 100, 200)
    f.finish()
    f.ui:ScrollTo(0)
end
local function scanned(f)
    local found
    for _, w in ipairs(f.ui.widgets) do
        if w.shown and w.row and w.row.guid == "PRIVATE-GUID" and w.row.id == 2913 then
            check(not found, "S05 unique scanned binding")
            found = w
        end
    end
    check(found, "S05 actual scanned GUID/profession visible")
    eq(f.env.UnitGUID("player"), "PRIVATE-GUID", "S05 actual player GUID")
    return found
end
local function indicators(f, w, text, marker)
    eq(w.row.guid, "PRIVATE-GUID", "S05 scoped GUID")
    eq(w.row.id, 2913, "S05 scoped profession")
    check(w.cells[f.ns.ViewModel.index.Name].currentDot.shown, "S05 current dot")
    local cell = w.cells[f.ns.ViewModel.index.Concentration]
    check(cell.estimate.shown, "S05 current cyan")
    eq(cell.label.text, text, marker)
end
local function copy(value)
    if type(value) ~= "table" or getmetatable(value) ~= nil then
        return value
    end
    local out = {}
    for k, v in pairs(value) do
        out[k] = copy(v)
    end
    return out
end
local function physical(w, index)
    local cell = w.cells[index.Concentration]
    local out = {}
    -- Whole concentration cell plus the scoped current indicator, including geometry/style.
    for _, object in ipairs({
        cell,
        cell.label,
        cell.bar,
        cell.estimate,
        w.cells[index.Name].currentDot,
        cell.fill,
        cell.bar.background,
        cell.bar.textureWidget or cell.bar,
    }) do
        local part = {}
        for _, key in ipairs({
            "shown",
            "text",
            "width",
            "height",
            "scale",
            "value",
            "minimum",
            "maximum",
            "texture",
            "atlas",
            "font",
            "style",
            "points",
            "allPoints",
        }) do
            if key == "allPoints" then
                part[key] = object[key] -- Parent identity, not a recursive widget graph.
            else
                part[key] = copy(object[key])
            end
        end
        out[#out + 1] = part
    end
    return out
end
local function handoff(f, fault, reach)
    baseline(f)
    local ui, S = f.ui, f.ns.Storage
    local clean = cleanBindings(f)
    local ready, outside, inside, depth = 0, 0, 0, 0
    local audits = {}
    scoped(function(replace)
        local active = S.Active
        replace(S, "Active", function(...)
            if reach.renew then
                if depth > 0 then
                    inside = inside + 1
                else
                    outside = outside + 1
                end
            else
                ready = ready + 1
            end
            return active(...)
        end)
        ui:ScrollTo(3)
        ui:ScrollTo(0)
        eq(ready, 0, "S05 ready3-to0 zero Active")
        local start = ui.StartBuild
        replace(ui, "StartBuild", function(self, ...)
            reach.start = true
            local before = inside
            depth = depth + 1
            local result
            if fault == "audit" then
                -- Misroute genuine preparation through hidden-frame refusal, omitting audit.
                scoped(function(hook)
                    hook(self.frame, "IsShown", function()
                        reach.fault = true
                        return false
                    end)
                    result = pack(start(self))
                end)
            else
                result = pack(start(self, ...))
            end
            depth = depth - 1
            audits[#audits + 1] = inside - before
            return unpack(result, 1, result.n)
        end)
        f.state.quantity = 150
        reach.renew = true
        renew(f, 210, 220)
        local positive = false
        for _, audit in ipairs(audits) do
            check(audit <= 12, "S05 each handoff audit at most12")
            positive = positive or audit > 0
        end
        check(#audits > 0 and positive, "S05 positive handoff audit")
        check(outside > 0, "S05 collector own Active separately reached")
        local w = scanned(f) -- Never use setup's cached physical pool index.
        local cell = w.cells[f.ns.ViewModel.index.Concentration]
        if fault == "label" then
            reach.fault = true
            cell.label:SetText("~200/1000")
        elseif fault == "cyan" then
            reach.fault = true
            cell.estimate:Hide()
        end
        indicators(f, w, "~160/1000", "S05 new observation label")
        check(ui.buildJob, "S05 genuine pending build")
        local verify = f.refresh.unchanged(f.root)
        local surface, row = physical(w, f.ns.ViewModel.index), w.row
        local frames = 0
        f.state.at = 300
        while ui.buildJob do
            frames = frames + 1
            check(frames < 10000, "S05 bounded build driver")
            f.refresh.frozenCalls(w.cells[f.ns.ViewModel.index.Name].currentDot, cell.estimate, cell.label, f.frame)
            eq(scanned(f), w, "S05 pending physical widget")
            eq(w.row, row, "S05 pending row binding")
            lu.assertEquals(physical(w, f.ns.ViewModel.index), surface, "S05 whole pending cell")
            indicators(f, w, "~160/1000", "S05 frozen label at300")
            f.step() -- Only the genuine separate build driver may publish the new projection.
        end
        check(frames > 1, "S05 ordinary pending frames exercised")
        check(ui.completed and not ui.retained, "S05 genuine completed publication")
        w = scanned(f) -- Publication may reassign pooled widgets.
        if fault == "publication" then
            reach.fault = true
            w.cells[f.ns.ViewModel.index.Concentration].label:SetText("~160/1000")
        end
        indicators(f, w, "~240/1000", "S05 final publication label")
        verify()
    end)
    clean()
end
function T.testRealCollectorWholeCellHandoffAndEveryOrdinaryFrame()
    handoff(fixture(), nil, {})
end
for name, spec in pairs({
    MissingAudit = { "audit", "S05 positive handoff audit" },
    StaleLabel = { "label", "S05 new observation label" },
    Cyan = { "cyan", "S05 current cyan" },
    Publication = { "publication", "S05 final publication label" },
}) do
    T["testBehavioralREDRestoredGREEN_" .. name] = function()
        local f, reach = fixture(), {}
        local clean = cleanBindings(f)
        handoff(f, nil, {})
        red(spec[2], function()
            handoff(f, spec[1], reach)
        end)
        check(reach.start and reach.renew and reach.fault, "S05 fault reached real handoff")
        clean()
        handoff(f, nil, {})
        clean()
    end
end
function T.testRawCleanupFailureModesAndSameFixtureReuse()
    local f = fixture()
    local ui, start = f.ui, f.ui.StartBuild
    ui.StartBuild = nil
    setmetatable(ui, { __index = { StartBuild = start } })
    local clean = cleanBindings(f)
    for _, mode in ipairs({ "success", "setup", "partial", "body", "delegate" }) do
        local reached = false
        local ok, why = pcall(scoped, function(replace)
            replace(ui, "StartBuild", function(...)
                reached = true
                local result = pack(start(...))
                if mode == "delegate" then
                    error("S05 intentional delegate failure")
                end
                return unpack(result, 1, result.n)
            end)
            if mode == "setup" then
                error("S05 intentional setup failure")
            end
            replace(f.ns.Storage, "Active", f.ns.Storage.Active)
            local sort = table.sort
            replace(table, "sort", function(...)
                return sort(...)
            end)
            local methods = getmetatable(f.env.UIParent).__index
            local setText = methods.SetText
            replace(methods, "SetText", function(...)
                return setText(...)
            end)
            if mode == "partial" then
                error("S05 intentional partial failure")
            end
            ui:Refresh()
            if mode == "body" then
                error("S05 intentional body failure")
            end
            f.finish()
        end)
        eq(ok, mode == "success")
        if not ok then
            check(tostring(why):find("S05 intentional " .. mode .. " failure", 1, true), tostring(why))
        end
        eq(reached, mode ~= "setup" and mode ~= "partial")
        clean()
        handoff(f, nil, {})
        clean()
    end
    local delegated = false
    red("S05 intentional renew delegate failure", function()
        scoped(function(replace)
            local loads = f.collector.StartLoads
            replace(f.collector, "StartLoads", function(...)
                delegated = true
                loads(...)
                error("S05 intentional renew delegate failure")
            end)
            renew(f, 210, 220)
        end)
    end)
    check(delegated, "S05 genuine StartLoads delegation reached")
    clean()
    handoff(f, nil, {})
    scoped(function(replace)
        replace(ui, "StartBuild", ui.StartBuild)
        red("S05 raw cleanup StartBuild", clean)
    end)
    clean()
    handoff(f, nil, {})
    clean()
end
return T
