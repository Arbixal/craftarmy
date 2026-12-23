local lu = ...
local Native = assert(loadfile("tests/fixtures/knowledge_native.lua"))()
local F = assert(loadfile("tests/fixtures/core_validation.lua"))()
local Runtime = assert(loadfile("tests/fixtures/viewport_runtime.lua"))()
local Widgets = assert(loadfile("tests/fixtures/viewport_widgets.lua"))()
local Accounts = assert(loadfile("tests/fixtures/viewport_accounts.lua"))()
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

local function invoke(hooks, phase, object, key, ...)
    local raw, resolved, args = rawget(object, key), object[key], { ... }
    if hooks and hooks[phase] then
        object[key] = function(...)
            local a, b = hooks[phase](function(...)
                local a, b = resolved(...)
                probe.result = { value = a }
                probe.verify[#probe.verify + 1] = F.Unchanged(lu, { a })
                return a, b
            end, ...)
            if a ~= probe.result.value then
                change(probe.result, "value", a)
            end
            return a, b
        end
    end
    local ok, a, b = pcall(function()
        return object[key](unpack(args))
    end)
    object[key] = raw
    lu.assertIs(rawget(object, key), raw)
    lu.assertIs(object[key], resolved)
    if not ok then
        error(a, 0)
    end
    return a, b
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

local function fixture(ns, spec)
    local env, state, graph = Native.Environment(spec)
    local c = ns.Collectors.New(env, { schema = 1, characters = {} })
    return env, state, graph, c
end

local function active(c, state, spec)
    return c.db.characters[state.guid].professions[spec.skillLineID].active
end

local function character(state)
    return { guid = state.guid, name = "Native", realm = "Synthetic" }
end

local function rewrite(raw, old, new)
    for _, tab in ipairs(raw.tabs) do
        for _, row in ipairs(tab.currencies) do
            if row.traitCurrencyID == old then
                row.traitCurrencyID = new
            end
        end
        for _, path in pairs(tab.paths) do
            if path.spendCurrencyID == old then
                path.spendCurrencyID = new
            end
            for _, cost in ipairs(path.costs) do
                if cost.ID == old then
                    cost.ID = new
                end
            end
        end
    end
end

local function producers(ns)
    local packs = Accounts.K09Packs(ns, lu.assertEquals)
    lu.assertEquals(#packs, 8)
    -- Independent per-tree vectors. Detailed228-path oracle remains in G02.
    local bought = {
        { 0, 50, 214, 0 },
        { 83, 120, 120, 120 },
        { 170, 141, 90, 0 },
        { 80, 33, 0, 180 },
        { 73, 0, 150, 0 },
        { 103, 0, 70, 30 },
        { 73, 250, 0, 0 },
        { 0, 130, 80, 86 },
    }
    local caps = {
        { 270, 70, 270, 260 },
        { 270, 140, 120, 120 },
        { 170, 170, 90, 90 },
        { 105, 120, 345, 205 },
        { 120, 310, 150, 194 },
        { 225, 165, 90, 90 },
        { 120, 250, 250, 150 },
        { 300, 130, 80, 150 },
    }
    local counts, total = { 35, 27, 22, 30, 35, 21, 32, 26 }, 0
    local db = { schema = 1, characters = {} }
    for i, pack in ipairs(packs) do
        local input = F.Unchanged(lu, pack)
        local raw = pack[3].knowledgeRaw.value
        lu.assertTrue(ns.Core.ValidPayload("knowledgeRaw", raw, "observed"))
        local out = ns.Knowledge.Evaluate(raw)
        lu.assertTrue(out.complete)
        local paths = 0
        lu.assertEquals(#out.trees, 4)
        for j, tree in ipairs(out.trees) do
            lu.assertEquals(tree.purchased, bought[i][j], "rich purchased vector " .. i .. "/" .. j)
            lu.assertEquals(tree.capacity, caps[i][j], "rich capacity vector " .. i .. "/" .. j)
            lu.assertTrue(ns.Core.ValidPayload("tree:" .. tree.id, tree, "observed"))
            paths = paths + #tree.paths
        end
        lu.assertEquals(paths, counts[i])
        total = total + paths
        lu.assertNotNil(ns.Core.Apply(db, unpack(pack)))
        input()
    end
    lu.assertEquals(total, 228)
    lu.assertTrue(F.Occurrences(db) <= 50000, "eight rich snapshots fit unchanged budget")
    local copy = assert(ns.Core.Copy(db))
    lu.assertNotIs(copy, db)
    lu.assertIs(ns.Core.Open(copy), copy)
    local immutable = F.Unchanged(lu, copy)
    local rows = ns.ViewModel.Build(copy, {}, {}, 120)
    lu.assertEquals(#rows, 8)
    local env = Native.Environment(Native.Specs()[1])
    Widgets.Legacy(env, lu.assertEquals)
    local c = ns.Collectors.New(env, copy)
    c.Context = function()
        error("offline dashboard acquisition")
    end
    local ui = ns.Dashboard.New(env, c)
    ui:Toggle()
    lu.assertEquals(#ui.rows, 8)
    for _, collection in ipairs({ rows, ui.rows }) do
        for _, row in ipairs(collection) do
            lu.assertEquals(#row.trees, 4)
            for _, tree in ipairs(row.trees) do
                lu.assertFalse(tree.state.fresh)
            end
        end
    end
    immutable()
end

local function arbitrary(ns, hooks)
    local spec = Native.Specs()[1]
    local raw = Native.Raw(spec)
    rewrite(raw, 3902, 70002)
    local db = { schema = 1, characters = {} }
    local who = { guid = "arbitrary", name = "Native", realm = "Synthetic" }
    local obs = { knowledgeRaw = ns.Core.Observation("observed", raw, 100, "arbitrary fixture") }
    local unchanged = F.Unchanged(lu, { db, raw, obs, who })
    local result = invoke(hooks, "arbitrary", ns.Core, "Apply", db, who, Native.Identity(spec), obs, 100, "fixture")
    expect(function()
        return observed(result) == nil
    end, "arbitrary Apply atomic refusal")
    unchanged()
end

local function ownership(ns, hooks, only)
    local specs, incoming, emptyCount, reopened, ownCount = Native.Specs(), 0, 0, 0, 0
    for i = 2, #specs do
        if not only or i == only then
            local spec, other = specs[i], specs[i == #specs and 2 or i + 1]
            local _, state, _, c = fixture(ns, spec)
            lu.assertTrue(c:Scan())
            local old = active(c, state, spec)
            local foreignRaw = Native.Raw(other)
            local foreign = ns.Knowledge.Evaluate(foreignRaw).trees[1]
            for _, kind in ipairs({ "raw", "foreignTree", "swappedTree" }) do
                local obs
                if kind == "raw" then
                    obs = { knowledgeRaw = ns.Core.Observation("observed", foreignRaw, 120, "foreign raw") }
                else
                    local tree =
                        assert(ns.Core.Copy(kind == "foreignTree" and foreign or old.fields["tree:101"].last.value))
                    if kind == "swappedTree" then
                        -- Evaluated trees expose ordered paths, whereas raw tabs use maps.
                        rewrite({ tabs = { tree } }, spec.currencyID, other.currencyID)
                        tree.accountingEvidence.currencyID = other.currencyID
                    end
                    lu.assertTrue(
                        ns.Core.ValidPayload("tree:" .. tree.id, tree, "observed"),
                        "standalone tree typed before attribution"
                    )
                    obs = { ["tree:" .. tree.id] = ns.Core.Observation("observed", tree, 120, "foreign tree") }
                end
                local unchanged = F.Unchanged(lu, { c.db, obs })
                local result = invoke(
                    hooks,
                    "ownerApply",
                    ns.Core,
                    "Apply",
                    c.db,
                    character(state),
                    Native.Identity(spec),
                    obs,
                    120,
                    "fixture"
                )
                expect(function()
                    return observed(result) == nil
                end, "owner Apply refusal")
                unchanged()
                lu.assertIs(active(c, state, spec), old)
                lu.assertEquals(old.scannedAt, 100)
                incoming = incoming + 1
                if kind ~= "raw" then
                    local empty = { schema = 1, characters = {} }
                    local noChange = F.Unchanged(lu, { empty, obs })
                    expect(
                        ns.Core.Apply(empty, character(state), Native.Identity(spec), obs, 120, "fixture") == nil,
                        "empty tree-only attribution refusal"
                    )
                    noChange()
                    emptyCount = emptyCount + 1
                end
                for _, archived in ipairs({ false, true }) do
                    local copy = assert(ns.Core.Copy(c.db))
                    local profession = copy.characters[state.guid].professions[spec.skillLineID]
                    local g = profession.active
                    if kind ~= "raw" then
                        g.fields.knowledgeRaw = nil
                    end
                    for key, observation in pairs(obs) do
                        g.fields[key] = ns.Core.Merge(nil, observation, "fixture", g.generation)
                    end
                    if archived then
                        g.archivedAt, g.archiveReason = 130, "fixture archive"
                        profession.active, profession.archives[1] = nil, g
                    end
                    local noChange = F.Unchanged(lu, copy)
                    local opened = invoke(hooks, archived and "archiveOpen" or "activeOpen", ns.Core, "Open", copy)
                    expect(function()
                        return observed(opened) == nil
                    end, archived and "owner archive Open refusal" or "owner active Open refusal")
                    noChange()
                    reopened = reopened + 1
                end
            end
            local copy = assert(ns.Core.Copy(c.db))
            copy.characters[state.guid].professions[spec.skillLineID].active.fields.knowledgeRaw = nil
            lu.assertIs(ns.Core.Open(copy), copy, "own tree-only reopen")
            ownCount = ownCount + 1
        end
    end
    if not only then
        lu.assertEquals({ incoming, emptyCount, reopened, ownCount }, { 21, 14, 42, 7 })
    end
end

local function times(ns, hooks)
    local spec = Native.Specs()[2]
    local _, state, _, c = fixture(ns, spec)
    lu.assertTrue(c:Scan())
    local old = active(c, state, spec)
    local raw = Native.Raw(spec)
    raw.nativeComplete, raw.tabs[1].coverageComplete = false, false
    raw.tabs[1].paths[10].metadataComplete, raw.tabs[1].paths[10].spendCurrencyID = false, nil
    lu.assertTrue(ns.Core.ValidPayload("knowledgeRaw", raw, "observed"))
    local tree = assert(ns.Core.Copy(old.fields["tree:101"].last.value))
    tree.accountingEvidence.quantity, tree.currencies[1].quantity = 8, 8
    local unchanged = F.Unchanged(lu, { old, raw, tree })
    local latest = assert(invoke(hooks, "timesApply", ns.Core, "Apply", c.db, character(state), Native.Identity(spec), {
        knowledgeRaw = ns.Core.Observation("observed", raw, 140, "partial"),
        ["tree:101"] = ns.Core.Observation("observed", tree, 130, "independent"),
    }, 140, "fixture"))
    expect(function()
        return latest.fields.knowledgeRaw.last.observedAt == 140 and latest.fields["tree:101"].last.observedAt == 130
    end, "independent raw tree times")
    lu.assertEquals(latest.fields["tree:101"].last.value.accountingEvidence.quantity, 8)
    for i = 2, 4 do
        local key = "tree:" .. (100 + i)
        lu.assertEquals(latest.fields[key].last, old.fields[key].last)
        lu.assertEquals(latest.fields[key].last.observedAt, 100)
    end
    lu.assertIs(invoke(hooks, "timesOpen", ns.Core, "Open", c.db), c.db)
    expect(function()
        return latest.fields["tree:101"].last.observedAt == 130
    end, "reopen preserves independent time")
    unchanged()
    -- Authored legacy nonnative raw/tree pair, not acquired from an old owner.
    local legacyRaw = {
        configID = 71,
        tabsComplete = true,
        stable = true,
        stagedStart = false,
        stagedEnd = false,
        tabs = {
            {
                id = 11,
                root = 12,
                coverageComplete = true,
                paths = {
                    [12] = {
                        name = "Legacy",
                        node = { ranksPurchased = 1, currentRank = 1, maxRanks = 11, ranksIncreased = 0 },
                        unlockEntryID = 13,
                        unlock = { maxRanks = 1 },
                        costRule = "verified-unit-spend",
                        costEvidence = "authored fixture",
                        children = {},
                        childrenComplete = true,
                    },
                },
            },
        },
    }
    local legacyTree = {
        id = 11,
        root = 12,
        complete = true,
        purchased = 0,
        capacity = 10,
        paths = {
            {
                id = 12,
                name = "Legacy",
                purchased = 0,
                capacity = 10,
                children = {},
                childrenComplete = true,
                node = { ranksPurchased = 1, currentRank = 1, maxRanks = 11, ranksIncreased = 0 },
                unlockEntryID = 13,
                unlock = { maxRanks = 1 },
                costRule = "verified-unit-spend",
                costEvidence = "authored fixture",
            },
        },
        coverage = { discovered = 1, captured = 1, limit = false },
    }
    local db = { schema = 1, characters = {} }
    lu.assertNotNil(ns.Core.Apply(db, character(state), Native.Identity(spec), {
        knowledgeRaw = ns.Core.Observation("observed", legacyRaw, 100, "legacy"),
        ["tree:11"] = ns.Core.Observation("observed", legacyTree, 100, "legacy"),
    }, 100, "fixture"))
    lu.assertIs(ns.Core.Open(db), db)
end

local function retained(ns, c, state, spec, old)
    local g = active(c, state, spec)
    expect(F.Equal(g.fields.knowledgeIndex.last, old.fields.knowledgeIndex.last), "budget index history")
    lu.assertEquals(g.fields.knowledgeIndex.attempt.status, "unknown")
    expect(F.Equal(g.fields.knowledgeRaw.last, old.fields.knowledgeRaw.last), "budget raw history")
    expect(function()
        return g.fields.knowledgeRaw.attempt.status == "unknown" and g.fields.knowledgeRaw.attempt.value == nil
    end, "budget raw unknown")
    for i = 1, 4 do
        local key = "tree:" .. (100 + i)
        expect(F.Equal(g.fields[key].last, old.fields[key].last), "budget tree history")
        lu.assertEquals(g.fields[key].last.observedAt, 100)
        lu.assertEquals(g.fields[key].attempt.status, "unknown")
    end
    for _, tree in ipairs(ns.ViewModel.Build(c.db, c.fresh, {}, state.at)[1].trees) do
        lu.assertTrue(tree.state.stale)
        lu.assertFalse(tree.state.fresh)
    end
    return g
end

local function payloadBudget(ns, hooks)
    local spec = Native.Specs()[6]
    local env, state, _, c = fixture(ns, spec)
    lu.assertTrue(c:Scan())
    local old = active(c, state, spec)
    local unchanged = F.Unchanged(lu, old)
    local rawBinding, original = rawget(c, "Knowledge"), c.Knowledge
    local oversized = function(self, ctx)
        local out = original(self, ctx)
        out.syntheticPadding = {}
        for i = 1, 50000 do
            out.syntheticPadding[i] = false
        end
        return out
    end
    c.Knowledge = oversized
    state.at, state.info.skillLevel = 120, 77
    local ok, why = pcall(function()
        local result = invoke(hooks, "budgetScan", c, "Scan", c)
        expect(function()
            return observed(result) == true
        end, "budget generic scan commits")
        local g = retained(ns, c, state, spec, old)
        expect(g.fields.skill.last.value.skillLevel == 77, "budget generic skill commits")
        unchanged()
        local first = ns.Collectors.New(env, { schema = 1, characters = {} })
        first.Knowledge = oversized
        lu.assertTrue(first:Scan())
        for key, field in pairs(active(first, state, spec).fields) do
            if key:match("^tree:") then
                lu.assertNil(field.last)
                lu.assertEquals(field.attempt.status, "unknown")
            end
        end
        for _, tree in ipairs(ns.ViewModel.Build(first.db, first.fresh, {}, 120)[1].trees) do
            lu.assertNil(tree.purchased)
            lu.assertNil(tree.capacity)
            lu.assertEquals(tree.aggregateText, "?/?")
        end
    end)
    c.Knowledge = rawBinding
    lu.assertIs(c.Knowledge, original)
    if not ok then
        error(why, 0)
    end
    state.at = 130
    lu.assertTrue(c:Scan())
    lu.assertEquals(active(c, state, spec).fields.knowledgeRaw.attempt.status, "observed")
    for _, tree in ipairs(ns.ViewModel.Build(c.db, c.fresh, {}, 130)[1].trees) do
        lu.assertTrue(tree.state.fresh)
    end
end

local function databaseBudget(ns, hooks)
    local spec = Native.Specs()[6]
    local _, state, graph, c = fixture(ns, spec)
    lu.assertTrue(c:Scan())
    c.db.padding = {}
    local used = F.Occurrences(c.db)
    for i = 1, 50000 - used do
        c.db.padding[i] = false
    end
    lu.assertEquals(F.Occurrences(c.db), 50000)
    lu.assertIs(ns.Core.Open(c.db), c.db)
    local old = active(c, state, spec)
    local unchanged = F.Unchanged(lu, c.db)
    for _, rows in pairs(graph.currencies) do
        rows[1].maxQuantity = 1000
    end
    state.at = 140
    local result = invoke(hooks, "dbBudget", c, "Scan", c)
    expect(function()
        return observed(result) == false
    end, "assembled database budget refusal")
    unchanged()
    lu.assertIs(active(c, state, spec), old)
    lu.assertEquals(old.scannedAt, 100)
    lu.assertNil(next(c.fresh))
    lu.assertStrContains(c.reason, "bounded saved data limits")
end

local function markers(ns, hooks)
    for _, marker in ipairs({ "policy", "accountingPolicy" }) do
        local db, spec = { schema = 1, characters = {} }, Native.Specs()[2]
        local value = { skillLevel = 1, maxSkillLevel = 100, skillModifier = 0, [marker] = "native-rank-reconciled-v1" }
        local valid = invoke(hooks, "markerValid", ns.Core, "ValidPayload", "skill", value, "observed")
        expect(function()
            return observed(valid) == true
        end, "generic marker remains typed")
        local unchanged = F.Unchanged(lu, value)
        local applied = invoke(
            hooks,
            "markerApply",
            ns.Core,
            "Apply",
            db,
            { guid = "marker", name = "Native", realm = "Synthetic" },
            Native.Identity(spec),
            { skill = ns.Core.Observation("observed", value, 100, "generic extension") },
            100,
            "fixture"
        )
        expect(function()
            return observed(applied) ~= nil
        end, "generic marker remains applicable")
        local opened = invoke(hooks, "markerOpen", ns.Core, "Open", db)
        expect(function()
            return observed(opened) == db
        end, "generic marker remains reopenable")
        unchanged()
    end
end

function T.testEightRichProducerVectorsAndCombinedSchema1Budget()
    producers(Runtime.Modules())
end

function T.testArbitraryCurrencyAtomicApplyAndSensitivity()
    sensitivity(arbitrary, "arbitrary", function(original, ...)
        original(...)
        return {}
    end, "arbitrary Apply atomic refusal")
end

function T.testOwnerIncomingEmptyActiveArchiveMatrices()
    ownership(Runtime.Modules())
end

function T.testOwnerOveracceptanceSensitivity()
    local worker = function(ns, hooks)
        ownership(ns, hooks, 2)
    end
    for _, item in ipairs({
        { "ownerApply", "owner Apply refusal" },
        { "activeOpen", "owner active Open refusal" },
        { "archiveOpen", "owner archive Open refusal" },
    }) do
        sensitivity(worker, item[1], function(original, ...)
            original(...)
            return {}
        end, item[2])
    end
end

function T.testIndependentTimesAndAlignmentSensitivity()
    sensitivity(times, "timesApply", function(original, ...)
        local g = original(...)
        change(g.fields["tree:101"].last, "observedAt", 140)
        return g
    end, "independent raw tree times")
    sensitivity(times, "timesOpen", function(original, db)
        local out = original(db)
        change(db.characters["Native-2909"].professions[2909].active.fields["tree:101"].last, "observedAt", 140)
        return out
    end, "reopen preserves independent time")
end

function T.testPayloadBudgetGenericCommitFirstFailureRecoverySensitivity()
    sensitivity(payloadBudget, "budgetScan", function(original, c)
        original(c)
        return false
    end, "budget generic scan commits")
    sensitivity(payloadBudget, "budgetScan", function(original, c)
        local ok, why = original(c)
        change(
            c.db.characters["Native-2910"].professions[2910].active.fields.knowledgeRaw.attempt,
            "status",
            "observed"
        )
        return ok, why
    end, "budget raw unknown")
end

function T.testExactly50000AssembledDatabaseBudgetSensitivity()
    sensitivity(databaseBudget, "dbBudget", function(original, c)
        original(c)
        return true
    end, "assembled database budget refusal")
end

function T.testBothGenericMarkersAndRejectionSensitivity()
    for _, item in ipairs({
        { "markerValid", "generic marker remains typed" },
        { "markerApply", "generic marker remains applicable" },
        { "markerOpen", "generic marker remains reopenable" },
    }) do
        sensitivity(markers, item[1], function(original, ...)
            original(...)
            return nil
        end, item[2])
    end
end

function T.testProbeExceptionRestoresSameAppliedGraphAndOutputReference()
    local db, original, api, verify, generation
    local ok, why = pcall(function()
        sensitivity(
            function(ns, hooks)
                db = { schema = 1, characters = {} }
                api, original = ns.Core, ns.Core.Apply
                invoke(
                    hooks,
                    "exception",
                    ns.Core,
                    "Apply",
                    db,
                    { guid = "exception", name = "Native", realm = "Synthetic" },
                    Native.Identity(Native.Specs()[2]),
                    {
                        skill = ns.Core.Observation(
                            "observed",
                            { skillLevel = 1, maxSkillLevel = 100, skillModifier = 0 },
                            100,
                            "exception fixture"
                        ),
                    },
                    100,
                    "fixture"
                )
            end,
            "exception",
            function(apply, ...)
                generation = apply(...)
                verify = F.Unchanged(lu, db)
                change(generation.fields.skill.last, "observedAt", 99)
                change(generation.fields.skill.last, "value", {})
                error("deliberate replacement exception")
            end,
            "not a valid RED"
        )
    end)
    lu.assertFalse(ok)
    lu.assertStrContains(tostring(why), "same fixture assertion must be rechecked")
    lu.assertIs(api.Apply, original)
    lu.assertNil(probe)
    verify()
    lu.assertIs(db.characters.exception.professions[2909].active, generation)
    lu.assertEquals(generation.fields.skill.last.observedAt, 100)
    lu.assertEquals(generation.fields.skill.last.value.skillLevel, 1)
end

return { TestKnowledgeStorage = T }
