local lu = ...
local Native = assert(loadfile("tests/fixtures/knowledge_native.lua"))()
local F = assert(loadfile("tests/fixtures/core_validation.lua"))()
local Runtime = assert(loadfile("tests/fixtures/viewport_runtime.lua"))()
local Widgets = assert(loadfile("tests/fixtures/viewport_widgets.lua"))()
local T = {}
local probe

local function change(object, key, value)
    assert(probe, "mutation outside probe")
    local original = rawget(object, key)
    probe.verify[#probe.verify + 1] = F.Unchanged(lu, { original })
    probe.verify[#probe.verify + 1] = function()
        lu.assertIs(rawget(object, key), original, "exact restored edge")
    end
    probe.undo[#probe.undo + 1] = { object, key, original }
    rawset(object, key, value)
end

local function cleanup()
    for i = #probe.undo, 1, -1 do
        local edge = probe.undo[i]
        rawset(edge[1], edge[2], edge[3])
    end
    probe.undo = {}
    for _, verify in ipairs(probe.verify) do
        verify()
    end
end

-- Scalar/reference return substitutions live in an explicit result slot. The
-- original result binding (including nil/false) is used by the same assertion
-- after cleanup, without another Scan or fixture construction.
local function observed(value)
    if probe and probe.result then
        return probe.result.value
    end
    return value
end

local function expect(ok, marker)
    if type(ok) == "function" then
        local check = ok
        local passed, why = pcall(function()
            lu.assertTrue(check(), marker)
        end)
        if probe and marker == probe.marker and not passed then
            cleanup()
            lu.assertTrue(check(), "same fixture restored GREEN: " .. marker)
            probe.rechecked = true
        end
        if not passed then
            error(why, 0)
        end
        return
    end
    lu.assertTrue(ok, marker)
end

local function fixture(ns, spec, db)
    local env, state, graph = Native.Environment(spec)
    return env, state, graph, ns.Collectors.New(env, db or { schema = 1, characters = {} })
end

local function active(c, state, id)
    return c.db.characters[state.guid].professions[id].active
end

local function invoke(hooks, phase, object, key, ...)
    local raw, resolved, args = rawget(object, key), object[key], { ... }
    if hooks and hooks[phase] then
        object[key] = function(...)
            local a, b, c = hooks[phase](function(...)
                local a, b, c = resolved(...)
                probe.result = { value = a }
                probe.verify[#probe.verify + 1] = F.Unchanged(lu, { a })
                return a, b, c
            end, ...)
            if a ~= probe.result.value then
                change(probe.result, "value", a)
            end
            return a, b, c
        end
    end
    local ok, a, b, c = pcall(function()
        return object[key](unpack(args))
    end)
    object[key] = raw
    lu.assertIs(rawget(object, key), raw, "raw binding restored")
    lu.assertIs(object[key], resolved, "resolved binding restored")
    if not ok then
        error(a, 0)
    end
    return a, b, c
end

local function sensitivity(worker, phase, replacement, marker)
    local ns = Runtime.Modules()
    worker(ns)
    probe = { marker = marker, undo = {}, verify = {} }
    local ok, why = pcall(worker, ns, { [phase] = replacement })
    cleanup()
    local rechecked = probe.rechecked
    probe = nil
    lu.assertTrue(rechecked, "same fixture assertion must be rechecked")
    lu.assertFalse(ok, "fault survived: " .. marker)
    lu.assertStrContains(tostring(why), "LuaUnit test FAILURE:", "ordinary assertion only")
    lu.assertStrContains(tostring(why), marker, "intended ordinary assertion RED")
    worker(ns)
end

local function evidence(input, variant, tailoring)
    local path = input.tabs[variant and 4 or 1].paths[10]
    local n = path.node
    lu.assertEquals(
        { n.ranksPurchased, n.currentRank, n.activeRank, n.maxRanks, n.totalMaxRanks },
        variant and (tailoring and { 1, 1, 1, 7, 7 } or { 2, 2, 2, 7, 7 }) or { 3, 3, 3, 5, 5 }
    )
    lu.assertEquals(n.activeEntry, { entryID = tailoring and 1002 or 1003, rank = variant and 1 or 2 })
    lu.assertEquals(n.nextEntry, { entryID = 1003, rank = variant and (tailoring and 1 or 3) or 4 })
    lu.assertEquals(path.unlock.maxRanks, 1)
    lu.assertEquals(path.spend.maxRanks, variant and 6 or 4)
end

local function raw(c)
    local ctx = assert(c:Context())
    local out = c:Knowledge(ctx)
    -- Isolated evaluator input only. Lifecycle drift tests below use genuine Scan.
    out.stable, out.stagedEnd = true, ctx.staged
    return out
end

local function hover(env, widget, shift, hooks, phase)
    local binding = env.IsShiftKeyDown
    env.IsShiftKeyDown = function()
        return shift
    end
    local ok, why = pcall(function()
        invoke(hooks, phase, widget.scripts, "OnEnter", widget, env)
    end)
    env.IsShiftKeyDown = binding
    if not ok then
        error(why, 0)
    end
    return table.concat(env.GameTooltip.lines, "\n")
end

local function lifecycle(ns, hooks, only)
    for index, spec in ipairs(Native.Specs()) do
        if index > 1 and (not only or index == only) then
            local env, state, _, c = fixture(ns, spec)
            Widgets.Legacy(env, lu.assertEquals)
            expect(c:Scan() == true, "baseline scan")
            local g = active(c, state, spec.skillLineID)
            lu.assertEquals(g.identity.name, "静かな手 Écriture " .. spec.skillLineID)
            lu.assertEquals(g.fields.unspent.last.value, 0)
            lu.assertEquals(g.fields.knowledgeRaw.attempt.status, "observed")
            evidence(g.fields.knowledgeRaw.last.value, false, false)
            lu.assertIs(ns.Core.Open(c.db), c.db)
            local ui = ns.Dashboard.New(env, c)
            ui:Toggle()
            lu.assertEquals(#ui.rows, 1)
            local unchanged = F.Unchanged(lu, c.db)
            local bought, caps = { 2, 2, 1, 0 }, { 9, 2, 1, 5 }
            local hoverLines = {
                {
                    "静かな手 Écriture 11003: 2/4",
                    "  静かな手 Écriture 11004: 0/3",
                    "  静かな手 Écriture 11006: 0/2",
                },
                { "静かな手 Écriture 11009: 2/2" },
                { "静かな手 Écriture 11011: 1/1" },
                { "静かな手 Écriture 11012: 0/5" },
            }
            for i, tree in ipairs(ui.rows[1].trees) do
                lu.assertEquals(tree.id, 100 + i)
                lu.assertEquals({ tree.purchased, tree.capacity }, { bought[i], caps[i] })
                lu.assertTrue(tree.state.fresh)
                local saved = g.fields["tree:" .. tree.id].last
                lu.assertEquals(saved.observedAt, 100)
                local text = hover(env, ui.widgets[1].bars[i], false)
                for j, expectedLine in ipairs(hoverLines[i]) do
                    lu.assertEquals(env.GameTooltip.lines[j], expectedLine, "authored path label/indent/points")
                end
                lu.assertStrContains(text, "静かな手 Écriture")
                local diagnostic = hover(env, ui.widgets[1].bars[i], true)
                lu.assertStrContains(diagnostic, "NOT verified future/all-rank costs")
                lu.assertStrContains(diagnostic, "Observed tree at 100")
            end
            lu.assertFalse(
                ns.Details.Model(
                    c,
                    { guid = state.guid, id = spec.skillLineID, generation = g.generation, archived = false }
                ).supported
            )
            unchanged()
            c.db = assert(ns.Core.Copy(c.db))
            lu.assertIs(ns.Core.Open(c.db), c.db)
            c.fresh, state.shown = {}, false
            local rawContext, context = rawget(c, "Context"), c.Context
            local bindings = {}
            local acquisitions = { count = 0 }
            local function forbidden()
                acquisitions.count = acquisitions.count + 1
                error("render acquisition forbidden")
            end
            c.Context = forbidden
            for _, space in ipairs({ env.C_ProfSpecs, env.C_Traits }) do
                for key, fn in pairs(space) do
                    bindings[#bindings + 1] = { space, key, fn }
                    space[key] = forbidden
                end
            end
            local ok, why = pcall(function()
                local immutable = F.Unchanged(lu, c.db)
                invoke(hooks, "offlineRefresh", ui, "Refresh", ui, c, acquisitions)
                expect(function()
                    return acquisitions.count == 0
                end, "render acquisition count")
                lu.assertFalse(ui.rows[1].trees[1].state.fresh)
                lu.assertEquals(ui.rows[1].trees[1].purchased, 2)
                hover(env, ui.widgets[1].bars[1], false)
                immutable()
                local newer = assert(
                    ns.Core.Apply(
                        c.db,
                        { guid = state.guid, name = "Native", realm = "Synthetic" },
                        Native.Identity(spec),
                        { ["tree:101"] = ns.Core.Observation("unknown", nil, 105, "native stale") },
                        105,
                        "fixture"
                    )
                )
                lu.assertEquals(newer.fields["tree:101"].last, g.fields["tree:101"].last)
                lu.assertEquals(newer.fields["tree:101"].attempt.attemptedAt, 105)
                ui:Refresh()
                lu.assertTrue(ui.rows[1].trees[1].state.stale)
                local staleImmutable = F.Unchanged(lu, c.db)
                hover(env, ui.widgets[1].bars[1], false, hooks, "staleHover")
                expect(function()
                    return table.concat(env.GameTooltip.lines, "\n"):find("Stale data", 1, true) ~= nil
                end, "stale hover cue")
                staleImmutable()
                lu.assertTrue(ns.Core.Archive(c.db, state.guid, spec.skillLineID, 110, "native archive"))
                lu.assertIs(ns.Core.Open(c.db), c.db)
                ui.options.archived = true
                ui:Refresh()
                lu.assertTrue(ui.rows[1].archived)
                lu.assertEquals(ui.rows[1].trees[1].purchased, 2)
                local archivedImmutable = F.Unchanged(lu, c.db)
                hover(env, ui.widgets[1].bars[1], false, hooks, "archiveHover")
                expect(function()
                    return table.concat(env.GameTooltip.lines, "\n"):find("Archived", 1, true) ~= nil
                end, "archive hover cue")
                archivedImmutable()
                expect(acquisitions.count == 0, "render acquisition count")
            end)
            c.Context = rawContext
            lu.assertIs(c.Context, context)
            for _, binding in ipairs(bindings) do
                binding[1][binding[2]] = binding[3]
            end
            if not ok then
                error(why, 0)
            end
        end
    end
end

local function variant(ns)
    for index, spec in ipairs(Native.Specs()) do
        if index > 1 then
            local _, state, graph, c = fixture(ns, spec)
            state.config, state.info.sourceCounter, state.unspent = state.config + 777, 37, 11
            local n, sp = graph.nodes[10], graph.spend[10]
            -- Tailoring exercises the unlocked-zero/no decrement branch.
            local tailoring = spec.skillLineID == 2918
            if tailoring then
                n.ranksPurchased, n.currentRank, n.activeRank = 1, 1, 1
                n.activeEntry = { entryID = graph.unlock[10], rank = 1 }
                n.entryIDsWithCommittedRanks = { graph.unlock[10] }
            else
                n.ranksPurchased, n.currentRank, n.activeRank = 2, 2, 2
                n.activeEntry.rank = 1
            end
            n.maxRanks, n.totalMaxRanks = 7, 7
            graph.entries[sp].maxRanks = 6
            n.nextEntry = { entryID = sp, rank = tailoring and 1 or 3 }
            for _, tab in ipairs(graph.tabs) do
                tab.name = "静かな手 synthetic dynamic " .. tab.id
                local rows = graph.currencies[tab.id]
                rows[1].spent, rows[1].quantity = tailoring and 3 or 4, 7
                for i = 2, #rows do
                    rows[i].quantity, rows[i].maxQuantity = 3, 4
                end
                local shared = table.remove(rows, 1)
                rows[#rows + 1] = shared
            end
            graph.tabs[1], graph.tabs[4] = graph.tabs[4], graph.tabs[1]
            local input = raw(c)
            evidence(input, true, tailoring)
            local out = ns.Knowledge.Evaluate(input)
            lu.assertEquals(input.configID, state.config)
            lu.assertEquals(input.sourceCounter, 37)
            lu.assertEquals(input.tabs[1].id, 104)
            lu.assertTrue(out.complete)
            lu.assertEquals(out.sharedSpent, tailoring and 3 or 4)
            lu.assertEquals({ out.trees[4].purchased, out.trees[4].capacity }, { tailoring and 0 or 1, 11 })
            lu.assertEquals(out.trees[1].accountingEvidence.quantity, 7)
            lu.assertTrue(c:Scan())
            local g = active(c, state, spec.skillLineID)
            lu.assertEquals(g.fields.unspent.last.value, 11)
            lu.assertEquals(g.fields.knowledgeRaw.last.value.configID, state.config)
            evidence(g.fields.knowledgeRaw.last.value, true, tailoring)
            lu.assertIs(ns.Core.Open(c.db), c.db)
            local row = ns.ViewModel.Build(c.db, c.fresh, {}, 100)[1]
            lu.assertEquals(row.unspent, 11)
            lu.assertEquals(row.trees[1].id, 104)
            lu.assertEquals(row.trees[4].capacity, 11)
            lu.assertStrContains(row.trees[1].name, "synthetic dynamic")
        end
    end
end

-- Grow one dimension at a time. Copies here are authored input variants, not oracles.
local function addPath(g, id, template)
    local node = {}
    for key, value in pairs(g.nodes[template]) do
        if type(value) == "table" then
            node[key] = {}
            for k, v in pairs(value) do
                node[key][k] = v
            end
        else
            node[key] = value
        end
    end
    node.ID = id
    g.nodes[id], g.children[id] = node, {}
    g.unlock[id], g.spend[id], g.currency[id] = g.unlock[template], g.spend[template], g.currency[template]
    g.costs[id] = { { ID = g.costs[template][1].ID, amount = 1 } }
end

local function mutate(mode, env, state, g, c, spec)
    if mode == "wrongCurrency" then
        for id in pairs(g.currency) do
            g.currency[id] = 3902
        end
        for _, costs in pairs(g.costs) do
            for _, cost in ipairs(costs) do
                if cost.ID == spec.currencyID then
                    cost.ID = 3902
                end
            end
        end
        for _, rows in pairs(g.currencies) do
            rows[1].traitCurrencyID = 3902
        end
    elseif mode == "missingNode" then
        g.nodes[10] = nil
    elseif mode == "missingEntry" then
        g.entries[g.spend[10]] = nil
    elseif mode == "missingCurrency" then
        g.currency[10] = nil
    elseif mode == "nonunit" then
        g.costs[10][1].amount = 2
    elseif mode == "unlockType" then
        g.entries[g.unlock[10]].type = 7
    elseif mode == "spendType" then
        g.entries[g.spend[10]].type = 9
    elseif mode == "increased" then
        g.nodes[10].ranksIncreased = 1
    elseif mode == "entryRank" then
        g.nodes[10].activeEntry.rank = 3
    elseif mode == "lateChild" then
        -- A fourth child, beyond the minimal pair, must actually be read.
        addPath(g, 13, 12)
        addPath(g, 14, 12)
        g.children[10] = { 11, 12, 13, 14 }
        g.nodes[14] = nil
        local original = env.C_Traits.GetNodeInfo
        state.lateReads = 0
        env.C_Traits.GetNodeInfo = function(config, id)
            if id == 14 then
                state.lateReads = state.lateReads + 1
            end
            return original(config, id)
        end
    elseif mode == "cycle" then
        g.children[10] = { 10 }
    elseif mode == "duplicateChild" then
        g.children[10] = { 11, 11 }
    elseif mode == "sharedPath" then
        g.children[20] = { 10 }
    elseif mode == "unreachable" then
        local original = c.Knowledge
        c.Knowledge = function(self, ctx)
            local out = original(self, ctx)
            local extra = Native.Raw(spec).tabs[4].paths[40]
            extra.node.ID = 99
            out.tabs[1].paths[99] = extra
            return out
        end
    elseif mode == "tabs9" then
        for i = 5, 9 do
            local id, root = 100 + i, i * 10
            addPath(g, root, 40)
            g.tabs[i] = { id = id, root = root, name = "Extra" }
            g.currencies[id] = g.currencies[104]
        end
    elseif mode == "paths65" then
        -- Existing first tree has three paths; extend a single-child chain to65.
        g.children[12] = { 1001 }
        for i = 1, 62 do
            addPath(g, 1000 + i, 12)
            g.children[1000 + i] = i < 62 and { 1001 + i } or {}
        end
    elseif mode == "children17" then
        g.children[10] = {}
        for i = 1, 17 do
            addPath(g, 1000 + i, 12)
            g.children[10][i] = 1000 + i
        end
    elseif mode == "currencies65" then
        for i = 4, 65 do
            g.currencies[104][i] = { traitCurrencyID = 70000 + i, quantity = 0, spent = 0 }
        end
    elseif mode == "costs17" then
        for i = 2, 17 do
            g.costs[10][i] = { ID = 70000 + i, amount = 1 }
        end
    elseif mode == "incompleteTabs" then
        env.C_ProfSpecs.GetSpecTabIDsForSkillLine = function()
            return { [1] = 101, [3] = 103 }
        end
    elseif mode == "staged" then
        state.staged = true
    elseif mode == "unknownStaging" then
        state.staged = nil
    elseif mode == "missingShared" then
        table.remove(g.currencies[104], 1)
    elseif mode == "conflictingShared" then
        g.currencies[104][1].quantity = 3
    elseif mode == "duplicateShared" then
        g.currencies[104][4] = { traitCurrencyID = spec.currencyID, quantity = 0, spent = 5 }
    else
        error("unhandled mode " .. mode)
    end
end

local modes = {
    "wrongCurrency",
    "missingNode",
    "missingEntry",
    "missingCurrency",
    "nonunit",
    "unlockType",
    "spendType",
    "increased",
    "entryRank",
    "lateChild",
    "cycle",
    "duplicateChild",
    "sharedPath",
    "unreachable",
    "tabs9",
    "paths65",
    "children17",
    "currencies65",
    "costs17",
    "incompleteTabs",
    "staged",
    "unknownStaging",
    "missingShared",
    "conflictingShared",
    "duplicateShared",
}

local function history(ns, hooks, onlyMode, onlySpec)
    local sequences = 0
    for index, spec in ipairs(Native.Specs()) do
        if index > 1 and (not onlySpec or index == onlySpec) then
            for _, mode in ipairs(modes) do
                if not onlyMode or mode == onlyMode then
                    local env, state, graph, c = fixture(ns, spec)
                    lu.assertTrue(c:Scan())
                    local old = active(c, state, spec.skillLineID)
                    local oldGraph = F.Unchanged(lu, old)
                    mutate(mode, env, state, graph, c, spec)
                    state.at, state.info.skillLevel = 120, 61
                    expect(invoke(hooks, "failedScan", c, "Scan", c) == true, "failed knowledge generic scan commits")
                    if mode == "lateChild" then
                        lu.assertEquals(state.lateReads, 1, "fourth child actually acquired")
                    end
                    local g = active(c, state, spec.skillLineID)
                    expect(function()
                        return g.fields.knowledgeIndex.last ~= nil
                            and F.Equal(g.fields.knowledgeIndex.last, old.fields.knowledgeIndex.last)
                    end, "index history value and time")
                    lu.assertEquals(g.fields.knowledgeIndex.attempt.status, "unknown")
                    lu.assertEquals(g.fields.knowledgeIndex.attempt.attemptedAt, 120)
                    lu.assertEquals(g.fields.knowledgeIndex.last.observedAt, 100)
                    for i = 1, 4 do
                        local key = "tree:" .. (100 + i)
                        expect(function()
                            return g.fields[key].last ~= nil and F.Equal(g.fields[key].last, old.fields[key].last)
                        end, "tree history value and time")
                        lu.assertEquals(g.fields[key].last.observedAt, 100)
                        lu.assertEquals(g.fields[key].attempt.status, "unknown")
                        lu.assertEquals(g.fields[key].attempt.attemptedAt, 120)
                    end
                    oldGraph()
                    expect(function()
                        return g.fields.skill.last.value.skillLevel == 61 and g.fields.skill.last.observedAt == 120
                    end, "generic update retained")
                    local rows = ns.ViewModel.Build(c.db, c.fresh, {}, 120)
                    for _, tree in ipairs(rows[1].trees) do
                        lu.assertFalse(tree.state.fresh)
                        lu.assertTrue(tree.state.stale)
                        lu.assertEquals(tree.purchased, ({ 2, 2, 1, 0 })[tree.id - 100])
                        lu.assertEquals(tree.capacity, ({ 9, 2, 1, 5 })[tree.id - 100])
                    end
                    if mode == "wrongCurrency" then
                        lu.assertEquals(g.fields.knowledgeRaw.attempt.status, "unknown")
                        lu.assertNil(g.fields.knowledgeRaw.attempt.value)
                        lu.assertEquals(g.fields.knowledgeRaw.last, old.fields.knowledgeRaw.last)
                        lu.assertTrue(#g.fields.knowledgeRaw.attempt.reason <= 256)
                        lu.assertStrContains(g.fields.knowledgeRaw.attempt.reason, "wrong profession spend currency")
                    end
                    local empty = ns.Collectors.New(env, { schema = 1, characters = {} })
                    empty.Knowledge = c.Knowledge
                    expect(invoke(hooks, "firstScan", empty, "Scan", empty) == true, "first unknown scan commits")
                    local first = active(empty, state, spec.skillLineID)
                    for key, field in pairs(first.fields) do
                        if key:match("^tree:") then
                            expect(function()
                                return field.last == nil
                            end, "first unknown has no numeric history")
                            lu.assertEquals(field.attempt.status, "unknown")
                        end
                    end
                    for _, tree in ipairs(ns.ViewModel.Build(empty.db, empty.fresh, {}, 120)[1].trees) do
                        expect(
                            tree.purchased == nil and tree.capacity == nil and tree.aggregateText == "?/?",
                            "first unknown display not zero"
                        )
                    end
                    local _, recoveredState, _, recovered = fixture(ns, spec, c.db)
                    recoveredState.at = 130
                    expect(invoke(hooks, "recovery", recovered, "Scan", recovered) == true, "recovery scan")
                    local latest = active(recovered, recoveredState, spec.skillLineID)
                    lu.assertEquals(latest.fields.knowledgeRaw.attempt.status, "observed")
                    for _, tree in ipairs(ns.ViewModel.Build(recovered.db, recovered.fresh, {}, 130)[1].trees) do
                        expect(function()
                            local row = ns.ViewModel.Build(recovered.db, recovered.fresh, {}, 130)[1]
                            for _, current in ipairs(row.trees) do
                                if current.id == tree.id then
                                    return current.state.fresh == true
                                end
                            end
                            return false
                        end, "recovery freshness")
                        lu.assertEquals(latest.fields["tree:" .. tree.id].last.observedAt, 130)
                    end
                    sequences = sequences + 1
                end
            end
        end
    end
    if not onlyMode and not onlySpec then
        lu.assertEquals(sequences, 175)
    end
end

local function drift(ns, hooks, only)
    local sequences = 0
    for index, spec in ipairs(Native.Specs()) do
        if index > 1 and (not only or index == only) then
            for _, mode in ipairs({ "source", "config", "context", "serial", "revision" }) do
                local env, state, _, c = fixture(ns, spec)
                lu.assertTrue(c:Scan())
                local old = active(c, state, spec.skillLineID)
                local unchanged = F.Unchanged(lu, c.db)
                local original = env.C_Traits.GetNodeCost
                local once = false
                env.C_Traits.GetNodeCost = function(...)
                    local out = original(...)
                    if not once then
                        once = true
                        if mode == "source" then
                            state.info.sourceCounter = 2
                        elseif mode == "config" then
                            state.config = state.config + 1
                        elseif mode == "context" then
                            state.shown = false
                        elseif mode == "serial" then
                            c.serial = c.serial + 1
                        else
                            c:Invalidate("synthetic revision drift")
                        end
                    end
                    return out
                end
                state.at = 120
                local ok, why = pcall(function()
                    local result = invoke(hooks, "drift", c, "Scan", c)
                    expect(function()
                        return observed(result) == false
                    end, "drift discards scan")
                    expect(once, "drift executed during node cost")
                    unchanged()
                    lu.assertIs(active(c, state, spec.skillLineID), old)
                    lu.assertEquals(old.scannedAt, 100)
                    lu.assertNil(next(c.fresh))
                    for _, tree in ipairs(ns.ViewModel.Build(c.db, c.fresh, {}, 120)[1].trees) do
                        lu.assertFalse(tree.state.fresh)
                    end
                end)
                env.C_Traits.GetNodeCost = original
                if not ok then
                    error(why, 0)
                end
                local _, nextState, _, nextCollector = fixture(ns, spec, c.db)
                nextState.at = 130
                lu.assertTrue(nextCollector:Scan())
                for _, tree in ipairs(ns.ViewModel.Build(nextCollector.db, nextCollector.fresh, {}, 130)[1].trees) do
                    lu.assertTrue(tree.state.fresh)
                end
                sequences = sequences + 1
            end
        end
    end
    if not only then
        lu.assertEquals(sequences, 35)
    end
end

local function unsupported(ns, hooks)
    local spec = Native.Specs()[2]
    local _, state, _, c = fixture(ns, spec)
    local original = c.Context
    c.Context = function(self)
        local ctx, why = original(self)
        if ctx then
            ctx.identity = Native.Identity(spec)
            ctx.identity.skillLineID = 99999
        end
        return ctx, why
    end
    expect(invoke(hooks, "unsupported", c, "Scan", c) == true, "unsupported generic scan")
    local g = active(c, state, 99999)
    expect(function()
        return g.fields.knowledgeRaw.attempt.status == "unsupported"
            and g.fields.knowledgeRaw.last == nil
            and g.fields.knowledgeRaw.attempt.value == nil
    end, "unsupported no fabricated raw")
    lu.assertEquals(g.fields.skill.last.observedAt, 100)
    for key, field in pairs(g.fields) do
        if key:match("^tree:") then
            lu.assertNil(field.last)
        end
    end
    lu.assertIs(ns.Core.Open(c.db), c.db)
end

function T.testSevenScanReopenOfflineHoverStaleArchive()
    lifecycle(Runtime.Modules())
end

function T.testSevenCoherentLocalizedVariants()
    variant(Runtime.Modules())
end

function T.test175HistoryFirstFailureRecoverySequences()
    history(Runtime.Modules())
end

function T.test35RealAcquisitionDriftSequences()
    drift(Runtime.Modules())
end

function T.testEngineeringFourChildren35PointControlAndLateRead()
    local ns, spec = Runtime.Modules(), Native.Specs()[6]
    local env, state, g, c = fixture(ns, spec)
    for _, id in ipairs({ 11, 12 }) do
        g.nodes[id].maxRanks, g.nodes[id].totalMaxRanks = 36, 36
        g.entries[g.spend[id]].maxRanks = 35
    end
    addPath(g, 13, 12)
    addPath(g, 14, 12)
    g.children[10] = { 11, 12, 13, 14 }
    local reads, original = {}, env.C_Traits.GetNodeInfo
    env.C_Traits.GetNodeInfo = function(config, id)
        reads[id] = (reads[id] or 0) + 1
        return original(config, id)
    end
    lu.assertTrue(c:Scan())
    local tree = active(c, state, spec.skillLineID).fields["tree:101"].last.value
    lu.assertEquals(tree.capacity, 144)
    lu.assertEquals(#tree.paths, 5)
    for i = 2, 5 do
        lu.assertEquals(tree.paths[i].id, 9 + i)
        lu.assertEquals(tree.paths[i].capacity, 35)
        lu.assertEquals(reads[9 + i], 1)
    end
    env.C_Traits.GetNodeInfo = original
end

function T.testExactNativeCaptureLimitControls()
    local ns, spec = Runtime.Modules(), Native.Specs()[6]
    for _, mode in ipairs({ "tabs8", "paths64", "children16", "currencies64", "costs16" }) do
        local _, _, g, c = fixture(ns, spec)
        if mode == "tabs8" then
            for i = 5, 8 do
                addPath(g, i * 10, 40)
                g.tabs[i] = { id = 100 + i, root = i * 10, name = "Boundary" }
                g.currencies[100 + i] = g.currencies[104]
            end
        elseif mode == "paths64" then
            g.children[12] = { 1001 }
            for i = 1, 61 do
                addPath(g, 1000 + i, 12)
                g.children[1000 + i] = i < 61 and { 1001 + i } or {}
            end
        elseif mode == "children16" then
            g.children[10] = {}
            for i = 1, 16 do
                addPath(g, 1000 + i, 12)
                g.children[10][i] = 1000 + i
            end
        elseif mode == "currencies64" then
            for i = 4, 64 do
                g.currencies[104][i] = { traitCurrencyID = 70000 + i, quantity = 0, spent = 0 }
            end
        else
            for i = 2, 16 do
                g.costs[10][i] = { ID = 70000 + i, amount = 1 }
            end
        end
        local captured = raw(c)
        lu.assertTrue(captured.nativeComplete, mode .. " captured without truncation")
        if mode == "costs16" then
            lu.assertEquals(#captured.tabs[1].paths[10].costs, 16)
            lu.assertTrue(captured.tabs[1].paths[10].metadataComplete)
            -- Capture supports16 costs, but multiple current costs cannot prove unit spend.
            lu.assertFalse(ns.Knowledge.Evaluate(captured).complete)
        else
            lu.assertTrue(ns.Knowledge.Evaluate(captured).complete, mode .. " exact boundary accepted")
        end
        if mode == "tabs8" then
            lu.assertEquals(#captured.tabs, 8)
        elseif mode == "paths64" then
            lu.assertEquals(#ns.Knowledge.Evaluate(captured).trees[1].paths, 64)
        elseif mode == "children16" then
            lu.assertEquals(#captured.tabs[1].paths[10].children, 16)
        elseif mode == "currencies64" then
            lu.assertEquals(#captured.tabs[4].currencies, 64)
        end
    end
end

function T.testUnsupportedAndFabricationSensitivity()
    sensitivity(unsupported, "unsupported", function(original, c)
        local ok, why = original(c)
        local spec = Native.Specs()[2]
        change(active(c, { guid = "Native-" .. spec.skillLineID }, 99999).fields.knowledgeRaw.attempt, "value", {})
        return ok, why
    end, "unsupported no fabricated raw")
end

function T.testHistoryGenericFirstUnknownAndRecoverySensitivity()
    local worker = function(ns, hooks)
        history(ns, hooks, "missingNode", 2)
    end
    for _, item in ipairs({
        {
            phase = "failedScan",
            marker = "tree history value and time",
            change = function(c)
                change(
                    c.db.characters["Native-2909"].professions[2909].active.fields["tree:101"].last,
                    "observedAt",
                    120
                )
            end,
        },
        {
            phase = "failedScan",
            marker = "index history value and time",
            change = function(c)
                change(c.db.characters["Native-2909"].professions[2909].active.fields.knowledgeIndex.last, "value", {})
            end,
        },
        {
            phase = "failedScan",
            marker = "generic update retained",
            change = function(c)
                change(c.db.characters["Native-2909"].professions[2909].active.fields.skill.last.value, "skillLevel", 0)
            end,
        },
        {
            phase = "firstScan",
            marker = "first unknown has no numeric history",
            change = function(c)
                change(
                    c.db.characters["Native-2909"].professions[2909].active.fields["tree:101"],
                    "last",
                    { value = { purchased = 0, capacity = 0 }, observedAt = 120 }
                )
            end,
        },
        {
            phase = "recovery",
            marker = "recovery freshness",
            change = function(c)
                change(c, "fresh", {})
            end,
        },
    }) do
        sensitivity(worker, item.phase, function(original, c)
            local ok, why = original(c)
            item.change(c)
            return ok, why
        end, item.marker)
    end
end

function T.testDriftReportedSuccessSensitivity()
    sensitivity(
        function(ns, hooks)
            drift(ns, hooks, 2)
        end,
        "drift",
        function(original, c)
            original(c)
            return true
        end,
        "drift discards scan"
    )
end

function T.testHoverOmissionAndForbiddenAcquisitionSensitivity()
    local worker = function(ns, hooks)
        lifecycle(ns, hooks, 2)
    end
    for _, item in ipairs({
        { "staleHover", "Stale data", "stale hover cue" },
        { "archiveHover", "Archived", "archive hover cue" },
    }) do
        sensitivity(worker, item[1], function(original, widget, env)
            original(widget)
            for i, line in ipairs(env.GameTooltip.lines) do
                if line:find(item[2], 1, true) then
                    change(env.GameTooltip.lines, i, "omitted cue")
                end
            end
        end, item[3])
    end
    sensitivity(worker, "offlineRefresh", function(original, ui, c, acquisitions)
        change(acquisitions, "count", acquisitions.count)
        pcall(c.Context, c)
        return original(ui)
    end, "render acquisition count")
end

function T.testProbeExceptionRestoresSameScannedGraphAndRawBinding()
    local saved, verify, rawBinding, resolved
    local ok, why = pcall(function()
        sensitivity(
            function(ns, hooks)
                local _, state, _, c = fixture(ns, Native.Specs()[2])
                if hooks then
                    saved, rawBinding, resolved = c, rawget(c, "Scan"), c.Scan
                end
                invoke(hooks, "exception", c, "Scan", c)
                lu.assertEquals(active(c, state, 2909).fields.skill.last.value.skillLevel, 0)
            end,
            "exception",
            function(original, c)
                local result = original(c)
                verify = F.Unchanged(lu, c.db)
                change(
                    c.db.characters["Native-2909"].professions[2909].active.fields.skill.last.value,
                    "skillLevel",
                    99
                )
                change(c, "fresh", {})
                error("deliberate replacement exception " .. tostring(result))
            end,
            "not a valid RED"
        )
    end)
    lu.assertFalse(ok)
    lu.assertStrContains(tostring(why), "same fixture assertion must be rechecked")
    lu.assertIs(rawget(saved, "Scan"), rawBinding)
    lu.assertIs(saved.Scan, resolved)
    lu.assertNil(probe)
    verify()
    lu.assertEquals(saved.db.characters["Native-2909"].professions[2909].active.fields.skill.last.value.skillLevel, 0)
end

return { TestKnowledgeLifecycle = T }
