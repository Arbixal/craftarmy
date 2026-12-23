local lu = ...
local Runtime = assert(loadfile("tests/fixtures/viewport_runtime.lua"))()
local F = assert(loadfile("tests/fixtures/core_validation.lua"))()
local Accounts = assert(loadfile("tests/fixtures/viewport_accounts.lua"))()
local T = {}
local title = "S01 lifecycle archive map counters scoped delete relearn token isolation"

local function namespace()
    local ns = Runtime.Modules()
    assert(loadfile("CraftArmy/SelfTests.lua"))("CraftArmy", ns)
    local selected
    for _, entry in ipairs(ns.SelfTests.cases) do
        lu.assertFalse(entry.name:match("^K09") ~= nil, "no resurrected K09 registration")
        if entry.name == title then
            lu.assertNil(selected, "one retained lifecycle consumer")
            selected = entry
        end
    end
    lu.assertNotNil(selected, "actual retained consumer")
    return ns, selected
end

-- Observe the actual incoming public Apply binding. Both the embedded observer
-- and this host observer must restore it, including a deliberately refused scan.
local function run(ns, entry, failThird, stepped)
    local C, original, calls = ns.Core, ns.Core.Apply, {}
    local first, attempts
    attempts = 0
    local incoming = function(db, who, id, obs, at, build)
        first = first or db
        if db == first then
            attempts = attempts + 1
            if failThird and attempts == 3 then
                return nil, "bounded embedded seed acquisition refusal"
            end
        end
        local g, why = original(db, who, id, obs, at, build)
        if g then
            calls[#calls + 1] = { db = db, pack = assert(C.Copy({ who, id, obs, at, build })) }
        end
        return g, why
    end
    C.Apply = incoming
    local ok, result = pcall(function()
        local r
        if stepped then
            r = ns.SelfTests.NewRunner({ entry })
            while r.status == "running" do
                r:Step()
                lu.assertIs(C.Apply, incoming, "embedded observer restored before every runner boundary")
            end
        else
            r = ns.SelfTests.Run({ entry })
        end
        lu.assertIs(C.Apply, incoming, "embedded observer restores exact incoming binding")
        return r
    end)
    C.Apply = original
    lu.assertIs(C.Apply, original, "host observer finally restoration")
    if not ok then
        error(result, 0)
    end
    lu.assertTrue(result.completed)
    lu.assertEquals(result.total, 1)
    lu.assertEquals(result.failed, failThird and 1 or 0, table.concat(result.lines, "\n"))
    lu.assertEquals(result.passed, failThird and 0 or 1)
    return calls, first, attempts
end

local function seedCalls(calls, db)
    local packs = {}
    for _, call in ipairs(calls) do
        if call.db == db then
            packs[#packs + 1] = call.pack
        end
    end
    return packs
end

local function verify(ns, db, packs)
    local ids = { 2913, 2909, 2906, 2907, 2914, 2910, 2915, 2918 }
    local parents, professions = { 773, 333, 171, 164, 755, 202, 165, 197 }, { 13, 9, 3, 1, 12, 8, 2, 7 }
    local currency, spent =
        { 3902, 4056, 4030, 3750, 3989, 3903, 4085, 3736 }, { 264, 443, 401, 293, 223, 203, 323, 296 }
    local tabs = {
        { 1122, 1124, 1182, 1125 },
        { 1155, 1154, 1153, 1152 },
        { 1140, 1142, 1144, 1143 },
        { 1068, 1069, 1075, 1076 },
        { 1138, 1136, 1139, 1137 },
        { 1131, 1176, 1132, 1133 },
        { 1158, 1157, 1159, 1156 },
        { 1067, 1070, 1071, 1072 },
    }
    local sizes = {
        { 9, 4, 9, 13 },
        { 13, 6, 4, 4 },
        { 7, 7, 4, 4 },
        { 4, 5, 13, 8 },
        { 4, 17, 4, 10 },
        { 9, 5, 4, 3 },
        { 4, 11, 11, 6 },
        { 13, 5, 3, 5 },
    }
    local purchased = {
        { 0, 50, 214, 0 },
        { 83, 120, 120, 120 },
        { 170, 141, 90, 0 },
        { 80, 33, 0, 180 },
        { 73, 0, 150, 0 },
        { 103, 0, 70, 30 },
        { 73, 250, 0, 0 },
        { 0, 130, 80, 86 },
    }
    local capacity = {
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
    lu.assertEquals(#packs, 8, "complete original eight-pack acquisition")
    lu.assertEquals(db.schema, 1)
    lu.assertTrue(F.Occurrences(db) <= 50000, "unchanged full schema1 budget")
    local unchanged = F.Unchanged(lu, { db, packs })
    for i, pack in ipairs(packs) do
        lu.assertEquals(#pack, 5)
        lu.assertEquals(
            { pack[2].skillLineID, pack[2].parentID, pack[2].profession, pack[2].expansionID },
            { ids[i], parents[i], professions[i], 11 }
        )
        lu.assertEquals(pack[4], 100)
        lu.assertEquals(pack[5], "fixture-version (fixture-build)")
        local fields, count = pack[3], 0
        lu.assertTrue(fields.tool.value.exists, "rich gear is retained")
        lu.assertTrue(fields.tool.value.metadataReady)
        lu.assertEquals(fields.unspent.value, 0)
        lu.assertEquals(fields.knowledgeRaw.attemptedAt, 100)
        local raw = fields.knowledgeRaw.value
        lu.assertTrue(ns.Core.ValidPayload("knowledgeRaw", raw, "observed"))
        lu.assertTrue(raw.nativeComplete)
        lu.assertEquals(#raw.tabs, 4)
        for j, tab in ipairs(raw.tabs) do
            lu.assertEquals(tab.id, tabs[i][j], "authored native tab order")
            local paths, shared = 0, 0
            for _, path in pairs(tab.paths) do
                paths = paths + 1
                lu.assertEquals(path.spendCurrencyID, currency[i])
                lu.assertTrue(path.metadataComplete)
                lu.assertTrue(path.childrenComplete)
            end
            lu.assertEquals(paths, sizes[i][j], "authored per-tree shape")
            for _, row in ipairs(tab.currencies) do
                if row.traitCurrencyID == currency[i] then
                    shared = shared + 1
                    lu.assertEquals({ row.quantity, row.spent }, { 0, spent[i] })
                end
            end
            lu.assertEquals(shared, 1)
            lu.assertTrue(#tab.currencies > 2, "complete auxiliary rows retained")
            local tree = fields["tree:" .. tab.id].value
            lu.assertEquals({ tree.purchased, tree.capacity }, { purchased[i][j], capacity[i][j] })
            lu.assertEquals(#tree.paths, sizes[i][j])
            lu.assertTrue(ns.Core.ValidPayload("tree:" .. tab.id, tree, "observed"))
            count = count + paths
        end
        lu.assertEquals(count, counts[i])
        total = total + count
    end
    lu.assertEquals(total, 228)
    lu.assertIs(ns.Core.Open(db), db)
    unchanged()
end

function T.testRealLifecycleAcquiresRichSeedThenReusesCache()
    local ns, entry = namespace()
    local calls, db, attempts = run(ns, entry, false, false)
    local packs = seedCalls(calls, db)
    lu.assertEquals(attempts, 8, "all eight initial successful scans use the same account")
    verify(ns, db, packs)
    local unchanged = F.Unchanged(lu, { db, packs })
    -- Supplementary equality only: independent shape/totals above are the oracle;
    -- G02's independent228-path oracle remains in its existing normal host.
    local explicit = Accounts.K09Packs(ns, lu.assertEquals)
    lu.assertEquals(packs, explicit)
    unchanged()
    local cached, secondDB, secondAttempts = run(ns, entry, false, true)
    lu.assertNotIs(secondDB, db, "cached consumer writes are separate Storage projections")
    lu.assertTrue(secondAttempts < 8, "no eight-pack rescanning on cache reuse")
    for _, call in ipairs(cached) do
        lu.assertNotIs(call.db, db)
    end
    unchanged()
end

function T.testRefusedSeedAcquisitionRestoresIncomingApplyAndRetriesAllEight()
    local ns, entry = namespace()
    local failed, partial, attempts = run(ns, entry, true, true)
    lu.assertEquals(attempts, 3)
    lu.assertEquals(#seedCalls(failed, partial), 2, "bounded refusal after two genuine successful scans")
    local unchanged = F.Unchanged(lu, partial)
    local retry, db, retried = run(ns, entry, false, false)
    lu.assertNotIs(db, partial)
    lu.assertEquals(retried, 8, "partial seed was not published to the lazy cache")
    verify(ns, db, seedCalls(retry, db))
    unchanged()
    local _, _, cached = run(ns, entry, false, true)
    lu.assertTrue(cached < 8)
    unchanged()
end

return { TestEmbeddedNativeSeed = T }
