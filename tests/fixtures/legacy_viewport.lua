-- Setter fixture producer. Import is inert; each session owns private seed packs.
local Factory = {}

function Factory.New(options)
    local check, eq = options.check, options.eq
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
            local path = options.baseline
                    and name == "Dashboard"
                    and "artifacts/u21-comparison/CraftArmy__Dashboard.lua.preimage"
                or "CraftArmy/" .. name .. ".lua"
            assert(loadfile(path))("CraftArmy", ns)
        end
        return ns
    end
    local Widgets = assert(loadfile("tests/fixtures/viewport_widgets.lua"))()
    local Accounts = assert(loadfile("tests/fixtures/viewport_accounts.lua"))()
    local Surface = assert(loadfile("tests/fixtures/viewport_surface.lua"))()
    local packs = Accounts.Packs(modules(), { guid = "U19-own", name = "Fixture", realm = "Fixture" }, eq)
    local function surface(ui)
        return Surface.Surface(ui)
    end
    local function equivalent(a, b, path)
        return Surface.Equivalent(a, b, eq, check, path)
    end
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
            if mode == "secondary" and n > 8 then
                local all =
                    { { 2912, 182, 4 }, { 2916, 186, 6 }, { 2917, 393, 11 }, { 2908, 185, 5 }, { 2911, 356, 10 } }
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
        local function legacy(env)
            Widgets.Legacy(env, eq)
        end
        if path == "legacy" then
            legacy(e)
        else
            Widgets.Native(e, legacy, eq)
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
        local ok, why = pcall(function()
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
        end)
        control.before = nil
        if not ok then
            error(why, 0)
        end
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
    return {
        newview = newview,
        private = private,
        frame = frame,
        wheel = wheel,
        unchanged = unchanged,
        surface = surface,
        equivalent = equivalent,
        treeHovers = treeHovers,
        bounds = bounds,
    }
end

return Factory
