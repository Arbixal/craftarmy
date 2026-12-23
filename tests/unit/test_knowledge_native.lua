local lu = ...
local Native = assert(loadfile("tests/fixtures/knowledge_native.lua"))()
local F = assert(loadfile("tests/fixtures/core_validation.lua"))()
local T = {}
local probe

-- A per-probe undo journal, not a copied fixture. Preserve exact edges, including
-- absent keys, and verify every touched graph after cleanup on assertion/errors.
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

local function namespace()
    local ns = {}
    for _, name in ipairs({ "Core", "Data", "Knowledge" }) do
        assert(loadfile("CraftArmy/" .. name .. ".lua"))("CraftArmy", ns)
    end
    return ns
end

local function expect(ok, marker)
    if type(ok) == "function" then
        local check = ok
        local passed, why = pcall(function()
            lu.assertTrue(check(), marker)
        end)
        if probe and marker == probe.marker and not passed then
            probe.restore()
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

-- Every RED must be the worker's named assertion, not a setup/sentinel exception.
-- The exact public binding is restored even when the worker fails.
local function fault(ns, api, key, replacement, worker, marker)
    worker(ns)
    local raw, original = rawget(api, key), api[key]
    probe = { marker = marker, undo = {}, verify = {} }
    probe.restore = function()
        api[key] = raw
    end
    api[key] = function(...)
        return replacement(function(...)
            local a, b = original(...)
            probe.verify[#probe.verify + 1] = F.Unchanged(lu, { a })
            return a, b
        end, ...)
    end
    local ok, why = pcall(worker, ns)
    probe.restore()
    cleanup()
    lu.assertIs(api[key], original)
    local rechecked = probe.rechecked
    probe = nil
    lu.assertTrue(rechecked, "same fixture assertion must be rechecked")
    lu.assertFalse(ok, "fault survived: " .. marker)
    lu.assertStrContains(tostring(why), "LuaUnit test FAILURE:", "ordinary assertion only")
    lu.assertStrContains(tostring(why), marker, "intended RED assertion")
    worker(ns)
end

local function refused(ns, raw, marker)
    local unchanged = F.Unchanged(lu, raw)
    local out = ns.Knowledge.Evaluate(raw)
    expect(function()
        return out.complete == false
    end, marker .. ": complete refused")
    expect(out.sharedSpent == nil, marker .. ": no shared total")
    for _, tree in ipairs(out.trees) do
        expect(
            tree.complete == false and tree.purchased == nil and tree.capacity == nil,
            marker .. ": all numeric totals refused"
        )
    end
    unchanged()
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

local function resolver(ns)
    local C, D = ns.Core, ns.Data
    local unchanged = F.Unchanged(lu, D)
    local fields, refusedCount, lockedCount = { "skillLineID", "parentID", "profession", "expansionID" }, 0, 0
    for _, spec in ipairs(Native.Specs()) do
        local id = Native.Identity(spec)
        expect(C.NativeKnowledgeCurrency(id) == spec.currencyID, "resolver exact tuple")
        id.name = "Autre nom 静かな手"
        expect(C.NativeKnowledgeCurrency(id) == spec.currencyID, "resolver localized tuple")
        local row = D.expansions[spec.skillLineID]
        lu.assertEquals({ row.parentID, row.profession, row.expansionID }, { spec.parentID, spec.profession, 11 })
        for _, field in ipairs(fields) do
            for _, bad in ipairs({
                {},
                { v = false },
                { v = "11" },
                { v = 0 },
                { v = -1 },
                { v = 0.5 },
                { v = 99999 },
                { v = math.huge },
                { v = 0 / 0 },
            }) do
                local wrong = Native.Identity(spec)
                wrong[field] = bad.v
                expect(function()
                    return C.NativeKnowledgeCurrency(wrong) == nil
                end, "resolver malformed refusal")
                refusedCount = refusedCount + 1
            end
        end
        for _, lock in ipairs({ false, "locked" }) do
            local wrong = setmetatable(Native.Identity(spec), {
                __metatable = lock,
                __index = function()
                    error("hostile identity metamethod")
                end,
            })
            expect(C.NativeKnowledgeCurrency(wrong) == nil, "resolver locked refusal")
            lockedCount = lockedCount + 1
        end
    end
    lu.assertEquals(refusedCount, 288)
    lu.assertEquals(lockedCount, 16)
    for _, bad in ipairs({
        false,
        1,
        "2913",
        {},
        { skillLineID = 2913, parentID = 773, profession = 13, expansionID = 10 },
        { skillLineID = 2912, parentID = 186, profession = 11, expansionID = 11 },
        { skillLineID = 2822, parentID = 773, profession = 13, expansionID = 10 },
    }) do
        expect(C.NativeKnowledgeCurrency(bad) == nil, "resolver bad root")
    end
    expect(C.NativeKnowledgeCurrency(nil) == nil, "resolver nil root")
    unchanged()
end

local function evaluated(ns)
    for index, spec in ipairs(Native.Specs()) do
        if index > 1 then
            local raw = Native.Raw(spec)
            lu.assertEquals(raw.tabs[1].paths[10].node.nextEntry, { entryID = 1003, rank = 4 })
            lu.assertEquals(raw.tabs[1].paths[10].node.maxRanks, 5)
            lu.assertEquals(raw.tabs[1].paths[10].spend.maxRanks, 4)
            lu.assertEquals(raw.tabs[1].paths[11].node.nextEntry, { entryID = 1004, rank = 1 })
            lu.assertEquals(raw.tabs[1].paths[12].node.nextEntry, { entryID = 1007, rank = 1 })
            lu.assertNil(raw.tabs[2].paths[20].node.nextEntry)
            lu.assertNil(raw.tabs[3].paths[30].node.nextEntry)
            lu.assertEquals(raw.tabs[4].paths[40].node.nextEntry, { entryID = 1013, rank = 1 })
            local unchanged = F.Unchanged(lu, raw)
            local out = ns.Knowledge.Evaluate(raw)
            expect(function()
                return out.complete == true and out.sharedSpent == 5
            end, "native totals")
            lu.assertEquals(#out.trees, 4)
            expect(ns.Core.ValidPayload("knowledgeRaw", raw, "observed") == true, "typed native raw")
            local bought, caps = { 2, 2, 1, 0 }, { 9, 2, 1, 5 }
            local order, pathBought, pathCaps =
                { { 10, 11, 12 }, { 20 }, { 30 }, { 40 } },
                { { 2, 0, 0 }, { 2 }, { 1 }, { 0 } },
                { { 4, 3, 2 }, { 2 }, { 1 }, { 5 } }
            for i, tree in ipairs(out.trees) do
                expect(function()
                    return out.trees[i].id == 100 + i and out.trees[i].root == i * 10
                end, "native tab order")
                expect(function()
                    return tree.purchased == bought[i] and tree.capacity == caps[i]
                end, "native unlock accounting")
                lu.assertEquals(tree.accountingEvidence.currencyID, spec.currencyID)
                lu.assertEquals(tree.accountingEvidence.quantity, 0)
                lu.assertEquals(tree.accountingEvidence.spent, 5)
                lu.assertEquals(tree.accountingEvidence.totalPurchased, 5)
                lu.assertEquals(#tree.paths, #order[i])
                for j, path in ipairs(tree.paths) do
                    expect(function()
                        return tree.paths[j].id == order[i][j]
                    end, "native child order")
                    expect(function()
                        return path.purchased == pathBought[i][j] and path.capacity == pathCaps[i][j]
                    end, "native path unlock accounting")
                    lu.assertEquals(path.locked, path.id == 11)
                end
                expect(ns.Core.ValidPayload("tree:" .. tree.id, tree, "observed") == true, "typed native tree")
            end
            unchanged()
        end
    end
end

local function arbitrary(ns)
    local spec = Native.Specs()[1]
    local raw = Native.Raw(spec)
    rewrite(raw, 3902, 70002)
    for _, tab in ipairs(raw.tabs) do
        for _, path in pairs(tab.paths) do
            expect(ns.Knowledge.NativePathPoints(path, tab) ~= nil, "arbitrary path remains individually valid")
        end
    end
    refused(ns, raw, "arbitrary currency")
    expect(function()
        return ns.Core.ValidPayload("knowledgeRaw", raw, "observed") == false
    end, "arbitrary typed refusal")
end

local function currencies(ns)
    local count = 0
    for index, spec in ipairs(Native.Specs()) do
        if index > 1 then
            local wrong = Native.Raw(spec)
            rewrite(wrong, spec.currencyID, 3902)
            for _, tab in ipairs(wrong.tabs) do
                for _, path in pairs(tab.paths) do
                    expect(ns.Knowledge.NativePathPoints(path, tab) ~= nil, "foreign path remains individually valid")
                end
            end
            refused(ns, wrong, "wrong profession")
            expect(ns.Core.ValidPayload("knowledgeRaw", wrong, "observed") == false, "wrong typed refusal")
            wrong.nativeComplete = false
            wrong.tabs[1].paths[10].metadataComplete = false
            expect(function()
                return ns.Core.ValidPayload("knowledgeRaw", wrong, "observed") == false
            end, "partial wrong typed refusal")
            for _, mode in ipairs({
                "missing",
                "conflictingSpent",
                "conflictingQuantity",
                "duplicate",
                "missingPathSpend",
            }) do
                local raw = Native.Raw(spec)
                local tab = raw.tabs[4]
                if mode == "missing" then
                    table.remove(tab.currencies, 1)
                elseif mode == "conflictingSpent" then
                    tab.currencies[1].spent = 6
                elseif mode == "conflictingQuantity" then
                    tab.currencies[1].quantity = 2
                elseif mode == "duplicate" then
                    tab.currencies[4] = { traitCurrencyID = spec.currencyID, quantity = 0, spent = 5 }
                else
                    tab.paths[40].spendCurrencyID = nil
                    tab.paths[40].metadataComplete = false
                    raw.nativeComplete, tab.coverageComplete = false, false
                    expect(function()
                        return ns.Core.ValidPayload("knowledgeRaw", raw, "observed") == true
                    end, "missing spend typed partial")
                end
                refused(ns, raw, "shared currency " .. mode)
                count = count + 1
            end
            local auxiliary = Native.Raw(spec)
            for _, tab in ipairs(auxiliary.tabs) do
                for _, row in ipairs(tab.currencies) do
                    if row.traitCurrencyID ~= spec.currencyID then
                        row.quantity, row.spent, row.maxQuantity = 19, 999, 1000
                    end
                end
            end
            local out = ns.Knowledge.Evaluate(auxiliary)
            expect(out.complete == true and out.sharedSpent == 5, "auxiliary excluded from totals")
            for _, tree in ipairs(out.trees) do
                expect(tree.accountingEvidence.quantity == 0, "auxiliary excluded from balance")
            end
        end
    end
    lu.assertEquals(count, 35)
end

function T.testInertImportAndFreshIndependentInputs()
    local chunk = assert(loadfile("tests/fixtures/knowledge_native.lua"))
    setfenv(
        chunk,
        setmetatable({}, {
            __index = function(_, key)
                error("import global read " .. key)
            end,
            __newindex = function(_, key)
                error("import global write " .. key)
            end,
        })
    )
    local support = chunk()
    for _, fn in pairs(support) do
        lu.assertEquals(type(fn), "function")
    end
    local specs, other = Native.Specs(), Native.Specs()
    lu.assertEquals(specs, other)
    lu.assertNotIs(specs[1], other[1])
    for _, spec in ipairs(specs) do
        local first, second = Native.Raw(spec), Native.Raw(spec)
        lu.assertEquals(first, second)
        local unchanged = F.Unchanged(lu, second)
        first.tabs[1].paths[10].node.currentRank = 999
        first.identity.parentID = 999
        unchanged()
        local env, state, graph = Native.Environment(spec)
        local _, otherState, otherGraph = Native.Environment(spec)
        local otherUnchanged = F.Unchanged(lu, { otherState, otherGraph })
        graph.nodes[10].currentRank = 888
        state.info.sourceCounter = 88
        state.at = 333
        lu.assertEquals(env.GetServerTime(), 333)
        lu.assertEquals(env.C_Traits.GetNodeInfo(state.config, 10).currentRank, 888)
        otherUnchanged()
        local a, b = Native.Identity(spec), Native.Identity(spec)
        lu.assertEquals(a, b)
        lu.assertNotIs(a, b)
    end
end

function T.testResolverMatrixAndOveracceptanceFault()
    local ns = namespace()
    fault(ns, ns.Core, "NativeKnowledgeCurrency", function(original, id)
        return original(id) or 3902
    end, resolver, "resolver malformed refusal")
end

function T.testEvaluationAndTotalsOrderUnlockFaults()
    local ns = namespace()
    for _, item in ipairs({
        {
            marker = "native totals",
            change = function(out)
                change(out, "sharedSpent", 6)
            end,
        },
        {
            marker = "native tab order",
            change = function(out)
                local first, fourth = out.trees[1], out.trees[4]
                change(out.trees, 1, fourth)
                change(out.trees, 4, first)
            end,
        },
        {
            marker = "native child order",
            change = function(out)
                local paths = out.trees[1].paths
                local second, third = paths[2], paths[3]
                change(paths, 2, third)
                change(paths, 3, second)
            end,
        },
        {
            marker = "native unlock accounting",
            change = function(out)
                change(out.trees[1], "purchased", 3)
            end,
        },
        {
            marker = "native path unlock accounting",
            change = function(out)
                change(out.trees[1].paths[1], "capacity", 5)
            end,
        },
    }) do
        fault(ns, ns.Knowledge, "Evaluate", function(original, raw)
            local out = original(raw)
            item.change(out)
            return out
        end, evaluated, item.marker)
    end
end

function T.testArbitraryCurrencyAndOveracceptanceFaults()
    local ns = namespace()
    fault(ns, ns.Knowledge, "Evaluate", function(original, raw)
        local out = original(raw)
        change(out, "complete", true)
        return out
    end, arbitrary, "arbitrary currency: complete refused")
    fault(ns, ns.Core, "ValidPayload", function(original, key, value, status)
        if key == "knowledgeRaw" then
            return true
        end
        return original(key, value, status)
    end, arbitrary, "arbitrary typed refusal")
end

function T.testCurrencyMatricesAndPartialDistinctionFaults()
    local ns = namespace()
    for _, marker in ipairs({ "wrong profession", "shared currency missing" }) do
        fault(ns, ns.Knowledge, "Evaluate", function(original, raw)
            local out = original(raw)
            if
                (marker == "wrong profession" and raw.tabs[1].paths[10].spendCurrencyID == 3902)
                or (marker == "shared currency missing" and #raw.tabs[4].currencies == 2)
            then
                change(out, "complete", true)
            end
            return out
        end, currencies, marker .. ": complete refused")
    end
    fault(ns, ns.Core, "ValidPayload", function(original, key, value, status)
        if key == "knowledgeRaw" and value.tabs[4].paths[40].spendCurrencyID == nil then
            return false
        end
        return original(key, value, status)
    end, currencies, "missing spend typed partial")
    fault(ns, ns.Core, "ValidPayload", function(original, key, value, status)
        if key == "knowledgeRaw" and value.nativeComplete == false then
            return true
        end
        return original(key, value, status)
    end, currencies, "partial wrong typed refusal")
end

function T.testProbeExceptionRestoresActualInputAndBinding()
    local ns, spec = namespace(), Native.Specs()[2]
    local input = Native.Raw(spec)
    local unchanged = F.Unchanged(lu, input)
    local original = ns.Knowledge.Evaluate
    local worker = function()
        expect(ns.Knowledge.Evaluate(input).complete == true, "ordinary complete")
    end
    local ok, why = pcall(function()
        fault(ns, ns.Knowledge, "Evaluate", function()
            change(input.tabs[1].paths[10].node, "currentRank", 99)
            change(input, "temporaryReference", {})
            error("deliberate replacement exception")
        end, worker, "not a valid RED")
    end)
    lu.assertFalse(ok)
    lu.assertStrContains(tostring(why), "same fixture assertion must be rechecked")
    lu.assertIs(ns.Knowledge.Evaluate, original)
    lu.assertNil(probe)
    unchanged()
    worker(ns)
end

return { TestKnowledgeNative = T }
