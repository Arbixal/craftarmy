-- Host-fixture contracts only, not client/API or native performance evidence.
local lu = ...
local Widgets = assert(loadfile("tests/fixtures/viewport_widgets.lua"))()
local Accounts = assert(loadfile("tests/fixtures/viewport_accounts.lua"))()
local Surface = assert(loadfile("tests/fixtures/viewport_surface.lua"))()
local T = {}
local function eq(a, b, why)
    lu.assertEquals(a, b, why)
end
local function check(ok, why)
    lu.assertTrue(ok, why)
end
local function namespace()
    local ns = {}
    for _, name in ipairs({ "Core", "Storage", "Data", "Knowledge", "Collectors" }) do
        assert(loadfile("CraftArmy/" .. name .. ".lua"))("CraftArmy", ns)
    end
    return ns
end
local function character()
    return { guid = "fixture-own", name = "Fixture", realm = "Synthetic" }
end
local function packs(ns)
    return Accounts.Packs(ns, character(), eq)
end

function T.testImportsDoNotReadGlobalsLoadAddonsOrConstructAnything()
    for _, name in ipairs({ "viewport_widgets", "viewport_accounts", "viewport_surface", "legacy_viewport" }) do
        local chunk = assert(loadfile("tests/fixtures/" .. name .. ".lua"))
        setfenv(
            chunk,
            setmetatable({}, {
                __index = function(_, key)
                    error("import read global " .. key)
                end,
                __newindex = function(_, key)
                    error("import wrote global " .. key)
                end,
            })
        )
        local module = chunk()
        eq(type(module), "table")
        for _, fn in pairs(module) do
            eq(type(fn), "function")
        end
    end
end

-- Independently authored expectations, not parsed from fixture source or harvested
-- from scan output. Offsets are root minus path ID (not traversal indices).
-- Each tree has a contiguous offset domain unless `omit`/`extra` says otherwise.
-- Defaults describe repeated leaves; maps enumerate every deviation. Children are
-- ordered offsets, and cost maps override the profession's spend currency.
local function expectedTrees()
    return {
        { -- Inscription: 9 + 4 + 9 + 13 paths.
            {
                id = 1122,
                root = 106192,
                size = 9,
                rank = 0,
                max = 31,
                ranks = { [0] = 1, [1] = 1, [3] = 1 },
                children = { [0] = { 1, 5 }, [1] = { 2, 3, 4 }, [5] = { 6, 7, 8 } },
                costs = { [3912] = { 5 }, [3911] = { 2, 4 }, [3907] = { 6, 7, 8 } },
            },
            {
                id = 1124,
                root = 106280,
                size = 4,
                rank = 21,
                max = 21,
                ranks = { [0] = 11, [1] = 1 },
                maxima = { [0] = 11 },
                children = { [0] = { 1, 2, 3 } },
            },
            {
                id = 1182,
                root = 109660,
                size = 9,
                rank = 31,
                max = 31,
                ranks = { [3] = 1, [4] = 5 },
                children = { [0] = { 1, 5 }, [1] = { 2, 3, 4 }, [5] = { 6, 7, 8 } },
            },
            {
                id = 1125,
                root = 106358,
                size = 13,
                rank = 0,
                max = 21,
                ranks = { [0] = 1 },
                children = {
                    [0] = { 1, 4, 7, 10 },
                    [1] = { 2, 3 },
                    [4] = { 5, 6 },
                    [7] = { 8, 9 },
                    [10] = { 11, 12 },
                },
                costs = {
                    [3936] = { 1, 4, 7, 10 },
                    [3935] = { 2, 3 },
                    [3932] = { 5, 6 },
                    [3929] = { 8, 9 },
                    [3926] = { 11, 12 },
                },
            },
        },
        { -- Enchanting: 13 + 6 + 4 + 4.
            {
                id = 1155,
                root = 107769,
                size = 13,
                rank = 1,
                max = 21,
                ranks = { [0] = 31, [1] = 21, [5] = 19, [8] = 0, [9] = 16, [12] = 0 },
                maxima = { [0] = 31 },
                children = { [0] = { 1, 5, 9 }, [1] = { 2, 3, 4 }, [5] = { 6, 7, 8 }, [9] = { 10, 11, 12 } },
                costs = { [4078] = { 8 }, [4074] = { 12 } },
            },
            {
                id = 1154,
                root = 107689,
                size = 6,
                rank = 21,
                max = 21,
                ranks = { [0] = 31, [1] = 1, [5] = 31 },
                maxima = { [0] = 31, [5] = 31 },
                children = { [0] = { 1, 2, 5 }, [2] = { 3, 4 } },
            },
            {
                id = 1153,
                root = 107649,
                size = 4,
                rank = 31,
                max = 31,
                children = { [0] = { 1, 2, 3 } },
            },
            {
                id = 1152,
                root = 107617,
                size = 4,
                rank = 31,
                max = 31,
                children = { [0] = { 1, 2, 3 } },
            },
        },
        { -- Alchemy: 7 + 7 + 4 + 4.
            {
                id = 1140,
                root = 107107,
                size = 7,
                rank = 21,
                max = 21,
                ranks = { [0] = 31, [1] = 31, [4] = 31 },
                maxima = { [0] = 31, [1] = 31, [4] = 31 },
                children = { [0] = { 1, 4 }, [1] = { 2, 3 }, [4] = { 5, 6 } },
            },
            {
                id = 1142,
                root = 107214,
                size = 7,
                rank = 21,
                max = 21,
                ranks = { [0] = 31, [1] = 31, [4] = 22, [5] = 0 },
                maxima = { [0] = 31, [1] = 31, [4] = 31 },
                children = { [0] = { 1, 4 }, [1] = { 2, 3 }, [4] = { 5, 6 } },
                costs = { [4042] = { 5 } },
            },
            {
                id = 1144,
                root = 107284,
                size = 4,
                rank = 21,
                max = 21,
                ranks = { [0] = 31 },
                maxima = { [0] = 31 },
                children = { [0] = { 1, 2, 3 } },
            },
            {
                id = 1143,
                root = 107257,
                size = 4,
                rank = 0,
                max = 21,
                ranks = { [0] = 1 },
                maxima = { [0] = 31 },
                children = { [0] = { 1, 2, 3 } },
                costs = { [4050] = { 1, 2, 3 } },
            },
        },
        { -- Blacksmithing: 4 + 5 + 13 + 8.
            {
                id = 1068,
                root = 104258,
                size = 4,
                rank = 26,
                max = 26,
                ranks = { [0] = 31, [3] = 1 },
                maxima = { [0] = 31 },
                children = { [0] = { 1, 2, 3 } },
            },
            {
                id = 1069,
                root = 104292,
                size = 5,
                rank = 1,
                max = 21,
                ranks = { [0] = 34 },
                maxima = { [0] = 41 },
                children = { [0] = { 1, 2, 3, 4 } },
            },
            {
                id = 1075,
                root = 104576,
                size = 13,
                rank = 0,
                max = 26,
                ranks = { [0] = 1, [9] = 1, [11] = 1 },
                maxima = { [0] = 31, [1] = 31, [5] = 31, [9] = 31 },
                children = { [0] = { 1, 5, 9 }, [1] = { 2, 3, 4 }, [5] = { 6, 7, 8 }, [9] = { 10, 11, 12 } },
                costs = { [3803] = { 1, 5 }, [3802] = { 2, 3, 4 }, [3798] = { 6, 7, 8 }, [3794] = { 10, 12 } },
            },
            {
                id = 1076,
                root = 104633,
                size = 8,
                rank = 26,
                max = 26,
                ranks = { [0] = 31, [7] = 1 },
                maxima = { [0] = 31 },
                children = { [0] = { 1, 4, 7 }, [1] = { 2, 3 }, [4] = { 5, 6 } },
            },
        },
        { -- Jewelcrafting: 4 + 17 + 4 + 10; path 106892 is absent.
            {
                id = 1138,
                root = 107015,
                size = 4,
                rank = 31,
                max = 31,
                ranks = { [2] = 14, [3] = 1 },
                children = { [0] = { 1, 2, 3 } },
            },
            {
                id = 1136,
                root = 106901,
                size = 18,
                omit = { [9] = true },
                rank = 0,
                max = 16,
                ranks = { [0] = 1 },
                maxima = { [0] = 31, [1] = 26, [5] = 26, [10] = 26, [14] = 26 },
                children = {
                    [0] = { 1, 5, 10, 14 },
                    [1] = { 2, 3, 4 },
                    [5] = { 6, 7, 8 },
                    [10] = { 11, 12, 13 },
                    [14] = { 15, 16, 17 },
                },
                costs = {
                    [4008] = { 1, 5, 10, 14 },
                    [4007] = { 2, 3, 4 },
                    [4003] = { 6, 7, 8 },
                    [3998] = { 11, 12, 13 },
                    [3994] = { 15, 16, 17 },
                },
            },
            {
                id = 1139,
                root = 107059,
                size = 4,
                rank = 41,
                max = 41,
                ranks = { [0] = 31 },
                maxima = { [0] = 31 },
                children = { [0] = { 1, 2, 3 } },
            },
            {
                id = 1137,
                root = 106983,
                size = 10,
                rank = 0,
                max = 31,
                ranks = { [0] = 1 },
                maxima = { [2] = 2, [3] = 2, [4] = 2, [5] = 2, [6] = 41 },
                children = { [0] = { 1, 6, 7 }, [1] = { 2, 3, 4, 5 }, [7] = { 8, 9 } },
                costs = { [4018] = { 1, 6, 7 }, [4017] = { 2, 3, 4, 5 }, [4011] = { 8, 9 } },
            },
        },
        { -- Engineering: 9 + (4 plus the late fourth child) + 4 + 3.
            {
                id = 1131,
                root = 106719,
                size = 9,
                rank = 31,
                max = 31,
                ranks = { [0] = 26, [1] = 11, [4] = 1, [5] = 1, [6] = 0, [7] = 0, [8] = 9 },
                maxima = { [0] = 26, [1] = 11, [5] = 11 },
                children = { [0] = { 1, 5 }, [1] = { 2, 3, 4 }, [5] = { 6, 7, 8 } },
                costs = { [3975] = { 6, 7 } },
            },
            {
                id = 1176,
                root = 109141,
                size = 4,
                extra = { -1211 },
                rank = 0,
                max = 36,
                ranks = { [0] = 1, [3] = 1 },
                maxima = { [0] = 26 },
                children = { [0] = { 1, 2, 3, -1211 } },
                costs = { [4177] = { 1, 2, -1211 } },
            },
            {
                id = 1132,
                root = 106755,
                size = 4,
                rank = 21,
                max = 21,
                ranks = { [0] = 31, [1] = 1 },
                maxima = { [0] = 31 },
                children = { [0] = { 1, 2, 3 } },
            },
            {
                id = 1133,
                root = 106789,
                size = 3,
                rank = 31,
                max = 31,
                ranks = { [0] = 1, [2] = 0 },
                children = { [0] = { 1, 2 } },
                costs = { [3987] = { 2 } },
            },
        },
        { -- Leatherworking: 4 + 11 + 11 + 6.
            {
                id = 1158,
                root = 107921,
                size = 4,
                rank = 31,
                max = 31,
                ranks = { [2] = 1, [3] = 14 },
                children = { [0] = { 1, 2, 3 } },
            },
            {
                id = 1157,
                root = 107889,
                size = 11,
                rank = 21,
                max = 21,
                ranks = { [0] = 31, [1] = 31, [6] = 31 },
                maxima = { [0] = 31, [1] = 31, [6] = 31 },
                children = { [0] = { 1, 6 }, [1] = { 2, 3, 4, 5 }, [6] = { 7, 8, 9, 10 } },
            },
            {
                id = 1159,
                root = 107993,
                size = 11,
                rank = 0,
                max = 21,
                ranks = { [0] = 1 },
                maxima = { [0] = 31, [1] = 31, [6] = 31 },
                children = { [0] = { 1, 6 }, [1] = { 2, 3, 4, 5 }, [6] = { 7, 8, 9, 10 } },
                costs = { [4117] = { 1, 6 }, [4116] = { 2, 3, 4, 5 }, [4111] = { 7, 8, 9, 10 } },
            },
            {
                id = 1156,
                root = 107817,
                size = 6,
                rank = 0,
                max = 21,
                ranks = { [0] = 1 },
                maxima = { [0] = 31, [1] = 31, [2] = 31 },
                children = { [0] = { 1, 2 }, [2] = { 3, 4, 5 } },
                costs = { [4091] = { 1, 2 }, [4089] = { 3, 4, 5 } },
            },
        },
        { -- Tailoring: 13 + 5 + 3 + 5.
            {
                id = 1067,
                root = 104216,
                size = 13,
                rank = 0,
                max = 21,
                ranks = { [0] = 1 },
                maxima = { [0] = 31, [1] = 31, [5] = 31, [9] = 31 },
                children = { [0] = { 1, 5, 9 }, [1] = { 2, 3, 4 }, [5] = { 6, 7, 8 }, [9] = { 10, 11, 12 } },
                costs = { [3749] = { 1, 5, 9 }, [3748] = { 2, 3, 4 }, [3744] = { 6, 7, 8 }, [3740] = { 10, 11, 12 } },
            },
            {
                id = 1070,
                root = 104328,
                size = 5,
                rank = 31,
                max = 31,
                ranks = { [2] = 21, [4] = 21 },
                maxima = { [2] = 21, [4] = 21 },
                children = { [0] = { 1, 3 }, [1] = { 2 }, [3] = { 4 } },
            },
            {
                id = 1071,
                root = 104350,
                size = 3,
                rank = 26,
                max = 26,
                ranks = { [0] = 31 },
                maxima = { [0] = 31 },
                children = { [0] = { 1, 2 } },
            },
            {
                id = 1072,
                root = 104390,
                size = 5,
                rank = 31,
                max = 31,
                ranks = { [2] = 1, [3] = 1, [4] = 27 },
                children = { [0] = { 1, 2, 3, 4 } },
            },
        },
    }
end

local function pathExpectations(tab, expected, currency)
    local offsets, wanted, costByOffset = {}, {}, {}
    for offset = 0, expected.size - 1 do
        if not (expected.omit and expected.omit[offset]) then
            offsets[#offsets + 1] = offset
        end
    end
    for _, offset in ipairs(expected.extra or {}) do
        offsets[#offsets + 1] = offset
    end
    for cost, members in pairs(expected.costs or {}) do
        for _, offset in ipairs(members) do
            costByOffset[offset] = cost
        end
    end
    eq(tab.id, expected.id, "path oracle tree identity")
    eq(tab.root, expected.root, "path oracle root identity")
    for _, offset in ipairs(offsets) do
        local id = expected.root - offset
        wanted[id] = true
        local path = tab.paths[id]
        check(type(path) == "table", "path oracle identity " .. id)
        eq(path.node.ID, id, "path oracle node identity " .. id)
        check(type(path.node.entryIDs) == "table", "raw rank evidence retained " .. id)
        local children = {}
        for _, child in ipairs((expected.children or {})[offset] or {}) do
            children[#children + 1] = expected.root - child
        end
        eq(path.children, children, "path oracle children " .. id)
        local rank = (expected.ranks or {})[offset]
        if rank == nil then
            rank = expected.rank
        end
        local maximum = (expected.maxima or {})[offset] or expected.max
        for _, key in ipairs({ "ranksPurchased", "currentRank", "activeRank" }) do
            eq(path.node[key], rank, "path oracle " .. key .. " " .. id)
        end
        eq(path.node.ranksIncreased, 0, "path oracle ranksIncreased " .. id)
        eq(path.node.maxRanks, maximum, "path oracle maxRanks " .. id)
        eq(path.node.totalMaxRanks, maximum, "path oracle totalMaxRanks " .. id)
        eq(path.unlock.maxRanks, 1, "path oracle unlock rank " .. id)
        eq(path.spend.maxRanks, maximum - 1, "path oracle spend ranks " .. id)
        eq(path.node.activeEntry.rank, rank > 1 and rank - 1 or rank, "path oracle active entry rank " .. id)
        if rank == maximum then
            eq(path.node.nextEntry, nil, "path oracle exhausted ranks " .. id)
        else
            eq(path.node.nextEntry.rank, rank <= 1 and 1 or rank + 1, "path oracle next entry rank " .. id)
        end
        eq(path.spendCurrencyID, currency, "path oracle spend currency " .. id)
        eq(path.costs, { { ID = costByOffset[offset] or currency, amount = 1 } }, "path oracle costs " .. id)
        eq(path.metadataComplete, true, "path oracle metadata " .. id)
    end
    local count = 0
    for id in pairs(tab.paths) do
        check(wanted[id] == true, "path oracle unexpected identity " .. tostring(id))
        count = count + 1
    end
    eq(count, #offsets, "path oracle exact membership")
    return count
end

local function richPackExpectations(result, inscriptionGUID)
    eq(#result, 8)
    -- Independent vectors, not derived from the fixture's builders/encoded inputs.
    local ids = { 2913, 2909, 2906, 2907, 2914, 2910, 2915, 2918 }
    local parents = { 773, 333, 171, 164, 755, 202, 165, 197 }
    local professions = { 13, 9, 3, 1, 12, 8, 2, 7 }
    local counts = { 35, 27, 22, 30, 35, 21, 32, 26 }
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
    local capacities = {
        { 270, 70, 270, 260 },
        { 270, 140, 120, 120 },
        { 170, 170, 90, 90 },
        { 105, 120, 345, 205 },
        { 120, 310, 150, 194 },
        { 225, 165, 90, 90 },
        { 120, 250, 250, 150 },
        { 300, 130, 80, 150 },
    }
    local currencies = { 3902, 4056, 4030, 3750, 3989, 3903, 4085, 3736 }
    local shared = { 264, 443, 401, 293, 223, 203, 323, 296 }
    local trees = expectedTrees()
    local total = 0
    for i, p in ipairs(result) do
        eq(#p, 5, "who/identity/observations/time/build tuple")
        eq(p[2].skillLineID, ids[i])
        eq(p[2].parentID, parents[i])
        eq(p[2].profession, professions[i])
        eq(p[2].expansionID, 11)
        eq(p[1].name, "Fixture")
        eq(p[1].realm, "Synthetic")
        eq(p[1].guid, i == 1 and inscriptionGUID or "K09-synthetic-" .. ids[i])
        eq(p[4], 100)
        eq(p[5], "fixture-version (fixture-build)")
        local obs = p[3]
        eq(obs.skill.status, "observed")
        eq(obs.skill.value, { skillLevel = 0, maxSkillLevel = 100, skillModifier = 40 })
        eq(obs.unspent.value, 0)
        eq(obs.concentration.status, "observed")
        eq(obs.concentration.value.id, 50001)
        eq(obs.concentration.value.quantity, 0)
        eq(obs.concentration.value.maxQuantity, 1000)
        eq(obs.concentration.value.rechargingCycleDurationMS, i == 1 and 1000 or nil)
        eq(obs.concentration.value.rechargingAmountPerCycle, i == 1 and 1 or nil)
        for n, role in ipairs({ "tool", "accessory1", "accessory2" }) do
            local g = obs[role].value
            eq(obs[role].status, "observed")
            eq(g.slot, 19 + n)
            eq(g.itemID, 90019 + n)
            eq(g.link, "item:" .. (90019 + n) .. ":0:0:0")
            eq(g.exists, true)
            eq(g.metadataReady, true)
            eq(g.rarity, 3)
            eq(g.rank, 5)
            eq(g.icon, 1234)
            eq(g.enchant.present, false)
            eq(g.enchant.id, 0)
            eq(g.stats, { ITEM_MOD_MULTICRAFT_SHORT = 152, ITEM_MOD_RESOURCEFULNESS_SHORT = 12 })
        end
        eq(obs.knowledgeRaw.status, "observed")
        local raw = obs.knowledgeRaw.value
        eq(raw.nativeComplete, true)
        eq(raw.stable, true)
        eq(raw.stagedStart, false)
        eq(raw.stagedEnd, false)
        eq(#raw.tabs, 4)
        eq(#obs.knowledgeIndex.value, 4)
        local count = 0
        for j, tab in ipairs(raw.tabs) do
            local tree = obs["tree:" .. tab.id]
            eq(tree.status, "observed")
            eq(tree.value.purchased, purchased[i][j])
            eq(tree.value.capacity, capacities[i][j])
            eq(tree.value.accountingEvidence.currencyID, currencies[i])
            eq(tree.value.accountingEvidence.spent, shared[i])
            eq(tree.value.accountingEvidence.quantity, 0)
            count = count + pathExpectations(tab, trees[i][j], currencies[i])
        end
        eq(count, counts[i])
        total = total + count
    end
    eq(total, 228, "35 Inscription plus 193 other paths")
    local ins = result[1][3].knowledgeRaw.value.tabs
    eq(ins[1].id, 1122)
    eq(ins[1].root, 106192)
    eq(ins[1].name, "Native fixture 1122")
    eq(ins[1].paths[106192].children, { 106191, 106187 })
    eq(ins[1].paths[106187].costs, { { ID = 3912, amount = 1 } })
    eq(ins[3].paths[109656].node.ranksPurchased, 5)
    eq(ins[4].currencies[3], { traitCurrencyID = 3936, quantity = 1, spent = 0 })
    local enc = result[2][3].knowledgeRaw.value.tabs
    eq(enc[1].name, "Elevating Equipment")
    eq(enc[1].paths[107764].node.nextEntry, { entryID = 133060, rank = 20 })
    eq(enc[1].paths[107764].name, "静かな手 Écriture 1033060")
    eq(enc[1].currencies[1], { traitCurrencyID = 4056, quantity = 0, spent = 443 })
    local jewel = result[5][3].knowledgeRaw.value.tabs
    eq(jewel[4].paths[106981].node.maxRanks, 2)
    eq(jewel[4].paths[106981].spend.maxRanks, 1)
    local eng = result[6][3].knowledgeRaw.value.tabs
    eq(eng[2].paths[109141].children, { 109140, 109139, 109138, 110352 })
    eq(eng[2].paths[110352].spend.maxRanks, 35)
end

function T.testRichPacksHaveIndependentTopologyCurrencyAndGearExpectations()
    local ns = namespace()
    local apply = ns.Storage.Apply
    local result = packs(ns)
    eq(ns.Storage.Apply, apply, "successful cleanup")
    richPackExpectations(result, "fixture-own")
end

function T.testK09SharedLegacyPacksUseTheSameIndependentFullTopologyOracle()
    local ns = namespace()
    local apply, storageApply = ns.Core.Apply, ns.Storage.Apply
    local first = Accounts.K09Packs(ns, eq)
    eq(ns.Core.Apply, apply, "exact successful Core binding restoration")
    eq(ns.Storage.Apply, storageApply, "schema2 binding never changed")
    richPackExpectations(first, "Player-Fixture-A")
    local again = Accounts.K09Packs(ns, eq)
    richPackExpectations(again, "Player-Fixture-A")
    local seen, visited = {}, {}
    local function visit(v, out)
        if type(v) ~= "table" or out[v] then
            return
        end
        out[v] = true
        if out == visited then
            lu.assertNil(seen[v], "fresh full raw/numeric/gear graph")
        end
        for k, x in next, v do
            visit(k, out)
            visit(x, out)
        end
        visit(getmetatable(v), out)
    end
    visit(first, seen)
    visit(again, visited)
    eq(ns.SelfTests, nil)
    eq(ns.ViewModel, nil, "seed needs no model")
    eq(ns.Dashboard, nil, "seed needs no dashboard")
end

function T.testBothRichProducersRejectUnselectedPathMutationsWithOrdinaryRedMarkers()
    for _, legacy in ipairs({ false, true }) do
        local ns = namespace()
        local coreApply, storageApply, copy, new = ns.Core.Apply, ns.Storage.Apply, ns.Core.Copy, ns.Collectors.New
        local guid = legacy and "Player-Fixture-A" or "fixture-own"
        local function produce()
            if legacy then
                return Accounts.K09Packs(ns, eq)
            end
            return packs(ns)
        end
        local function bindingsRestored()
            lu.assertIs(ns.Core.Apply, coreApply)
            lu.assertIs(ns.Storage.Apply, storageApply)
            lu.assertIs(ns.Core.Copy, copy)
            lu.assertIs(ns.Collectors.New, new)
        end
        local result = produce()
        richPackExpectations(result, guid)
        bindingsRestored()
        -- These paths were not among the old selected-value assertions. Changing
        -- raw evidence leaves all separately projected numeric tree totals intact.
        local children = result[7][3].knowledgeRaw.value.tabs[2].paths[107888].children
        local cost = result[3][3].knowledgeRaw.value.tabs[1].paths[107104].costs[1]
        local node = result[8][3].knowledgeRaw.value.tabs[4].paths[104389].node
        local first, second, costID, rank = children[1], children[2], cost.ID, node.ranksPurchased
        local mutations = {
            {
                marker = "path oracle children 107888",
                mutate = function()
                    children[1], children[2] = second, first
                end,
                restore = function()
                    children[1], children[2] = first, second
                end,
            },
            {
                marker = "path oracle costs 107104",
                mutate = function()
                    cost.ID = 999999
                end,
                restore = function()
                    cost.ID = costID
                end,
            },
            {
                marker = "path oracle ranksPurchased 104389",
                mutate = function()
                    node.ranksPurchased = rank - 1
                end,
                restore = function()
                    node.ranksPurchased = rank
                end,
            },
        }
        for _, mutation in ipairs(mutations) do
            local ok, why = xpcall(function()
                mutation.mutate()
                local accepted, failure = pcall(richPackExpectations, result, guid)
                lu.assertFalse(accepted, "RED marker must reject " .. mutation.marker)
                lu.assertStrContains(tostring(failure), mutation.marker, "RED is an ordinary path assertion")
            end, debug.traceback)
            -- Finally-style restoration also runs when the RED check itself fails.
            -- Restore the original scalar values in the original graph, not a copy.
            mutation.restore()
            bindingsRestored()
            check(ok, why)
            richPackExpectations(result, guid)
        end
        richPackExpectations(produce(), guid)
        bindingsRestored()
        richPackExpectations(result, guid)
    end
end

function T.testNamespaceAndPackGraphsAreFreshAndCallerCharacterIsNotAliased()
    local a, b = namespace(), namespace()
    lu.assertNotIs(a.Core, b.Core)
    lu.assertNotIs(a.Storage, b.Storage)
    lu.assertNotIs(a.Collectors, b.Collectors)
    lu.assertNotIs(a.Collectors.New, b.Collectors.New)
    local who = character()
    local first = Accounts.Packs(a, who, eq)
    local again, other = packs(a), packs(b)
    local seen = {}
    local function remember(v)
        if type(v) ~= "table" or seen[v] then
            return
        end
        seen[v] = true
        for k, x in pairs(v) do
            remember(k)
            remember(x)
        end
    end
    local function disjoint(v)
        if type(v) ~= "table" then
            return
        end
        check(not seen[v], "no mutable table shared between factory results/caller")
        for k, x in pairs(v) do
            disjoint(k)
            disjoint(x)
        end
    end
    remember(first)
    disjoint(who)
    disjoint(again)
    disjoint(other)
    first[1][1].name = "changed"
    first[1][3].knowledgeRaw.value.tabs[1].paths[106192].children[1] = -1
    eq(who.name, "Fixture")
    eq(again[1][1].name, "Fixture")
    eq(other[1][3].knowledgeRaw.value.tabs[1].paths[106192].children, { 106191, 106187 })
    for _, name in ipairs({ "Dashboard", "SelfTests", "Commands" }) do
        lu.assertNil(a[name])
        lu.assertNil(b[name])
    end
end

function T.testTemporaryApplyRestoredForAPIScanApplyCopyAndFinalAssertionFailures()
    local modes = { "api", "apply-throw", "apply-reject", "copy", "final" }
    for _, mode in ipairs(modes) do
        local ns = namespace()
        local originalApply, originalCopy = ns.Storage.Apply, ns.Core.Copy
        local ok, why = xpcall(function()
            local calls, copiedAfterApply, assertionFailed = 0, false, false
            local function injectedApply(...)
                calls = calls + 1
                if calls == 2 and mode == "apply-throw" then
                    error("fixture injected apply")
                end
                if calls == 2 and mode == "apply-reject" then
                    return nil, "fixture injected rejection"
                end
                local g, reason = originalApply(...)
                copiedAfterApply = mode == "copy"
                return g, reason
            end
            ns.Storage.Apply = injectedApply
            ns.Core.Copy = function(...)
                if copiedAfterApply then
                    error("fixture injected copy")
                end
                return originalCopy(...)
            end
            local function assertion(a, b, label)
                if mode == "api" or (mode == "final" and label == "host-derived packs") then
                    assertionFailed = true
                    error("fixture injected assertion")
                end
                eq(a, b, label)
            end
            local succeeded, err = pcall(Accounts.Packs, ns, character(), assertion)
            eq(succeeded, false, mode .. " actually reached injected failure")
            if mode == "api" then
                -- Collector's protected API calls turn this exception into a rejected scan.
                eq(assertionFailed, true, "API assertion injection reached")
                eq(calls, 0, "rejected API context never reached Apply")
                lu.assertNotNil(err)
            else
                check(tostring(err):find("fixture injected", 1, true) ~= nil, mode .. " intended failure marker")
            end
            eq(ns.Storage.Apply, injectedApply, mode .. " restored exact incoming Apply")
        end, debug.traceback)
        ns.Storage.Apply, ns.Core.Copy = originalApply, originalCopy
        if not ok then
            error(why, 0)
        end
        eq(#packs(ns), 8, mode .. " clean reuse")
    end
end

function T.testLegacyWidgetContractsAndMethodTablesAreIsolated()
    local a, b = {}, {}
    Widgets.Legacy(a, eq)
    Widgets.Legacy(b, eq)
    lu.assertNotIs(getmetatable(a.UIParent).__index, getmetatable(b.UIParent).__index)
    lu.assertNil(getmetatable(b.UIParent).__index.SetParent)
    local font = a.UIParent:CreateFontString()
    lu.assertNil(font:GetText(), "native nil-as-blank contract")
    font:SetText("abc")
    eq(font:GetText(), "abc")
    eq(font:GetStringWidth(), 18)
    font:SetText("")
    lu.assertNil(font:GetText())
    eq(a.UIParent:GetText(), "", "Frame does not apply FontString blank behavior")
    local slider = a.CreateFrame("Slider", nil, a.UIParent)
    local values = {}
    slider:SetScript("OnValueChanged", function(w, value)
        eq(w, slider)
        values[#values + 1] = value
    end)
    slider:SetValue(7)
    slider:SetValue(7)
    eq(values, { 7, 7 }, "callbacks are not artificially coalesced")
    slider:SetMinMaxValues(1, 10)
    eq({ slider.minimum, slider.maximum }, { 1, 10 })
    slider:SetThumbTexture("thumb")
    eq(slider:GetThumbTexture().texture, "thumb")
    eq(slider:GetThumbTexture().parent, slider)
    local hookCalls = {}
    font.hook = function(w, key, ...)
        eq(w, font)
        hookCalls[#hookCalls + 1] = { key, ... }
    end
    font:SetPoint("LEFT", a.UIParent, "RIGHT", 2, 3)
    font:SetTextColor(1, 0.5, 0, 0.25)
    eq(hookCalls[1], { "SetPoint", "LEFT", a.UIParent, "RIGHT", 2, 3 })
    eq(font.style.SetTextColor, { 1, 0.5, 0, 0.25 })
    font:ClearAllPoints()
    eq(font.points, {})
    eq(b.UIParent.calls, { { "SetSize", 1920, 1080 } })
    lu.assertNotIs(a.GameTooltip.lines, b.GameTooltip.lines)
end

function T.testNativeInjectionInheritedMethodsDelayedCallbacksAndBeforeAfterControls()
    local e = { nativeControl = { inherited = true, delay = true } }
    local constructed = 0
    Widgets.Native(e, function(env)
        Widgets.Legacy(env, eq)
        local create = env.CreateFrame
        env.CreateFrame = function(...)
            constructed = constructed + 1
            return create(...)
        end
    end, eq)
    local control, events = e.nativeControl, {}
    control.before = function(w, key)
        events[#events + 1] = { "before", key, w.vertical }
    end
    control.after = function(w, key)
        events[#events + 1] = { "after", key, w.vertical }
    end
    local w, child = e.CreateFrame("ScrollFrame"), e.CreateFrame("Frame")
    eq(constructed, 2, "injected base CreateFrame used")
    eq(e.nativeFrames, { w })
    for _, key in ipairs({
        "SetScrollChild",
        "GetScrollChild",
        "SetVerticalScroll",
        "GetVerticalScroll",
        "GetVerticalScrollRange",
        "UpdateScrollChildRect",
    }) do
        lu.assertNil(rawget(w, key), "method genuinely inherited")
        eq(type(w[key]), "function")
    end
    w:SetHeight(20)
    child:SetHeight(100)
    w:SetScrollChild(child)
    eq(child:GetParent(), w)
    eq(w:GetScrollChild(), child)
    local callbacks = {}
    w:SetScript("OnScrollRangeChanged", function(widget, x, y)
        eq(widget, w)
        callbacks[#callbacks + 1] = { "range", x, y }
    end)
    w:SetScript("OnVerticalScroll", function(widget, y)
        eq(widget, w)
        callbacks[#callbacks + 1] = { "offset", y }
    end)
    w:UpdateScrollChildRect()
    w:UpdateScrollChildRect()
    w:SetVerticalScroll(200)
    w:SetVerticalScroll(200)
    eq(w.vertical, 80)
    eq(#callbacks, 0)
    eq(#control.queue, 2, "only changed range/offset queued")
    for _, pending in ipairs(control.queue) do
        pending[1](unpack(pending, 2))
    end
    control.queue = nil
    eq(callbacks, { { "range", 0, 80 }, { "offset", 80 } })
    control.delay = false
    events = {}
    w:SetVerticalScroll(-1)
    eq(events, { { "before", "SetVerticalScroll", 80 }, { "after", "SetVerticalScroll", 0 } })
    eq(callbacks[3], { "offset", 0 })
    control.range, control.offset = 0, 17
    eq(w:GetVerticalScrollRange(), 0)
    eq(w:GetVerticalScroll(), 17)
    local shown = {}
    child:SetScript("OnHide", function()
        shown[#shown + 1] = "hide"
    end)
    child:SetScript("OnShow", function()
        shown[#shown + 1] = "show"
    end)
    child:Hide()
    child:Hide()
    child:Show()
    child:Show()
    child:SetShown(false)
    eq(shown, { "hide", "show" })
    local beforeCalls = control.calls
    control.before = function()
        error("injected before")
    end
    local ok, err = pcall(w.SetVerticalScroll, w, 2)
    eq(ok, false)
    check(tostring(err):find("injected before", 1, true) ~= nil)
    eq(control.calls, beforeCalls + 1)
    eq(w.vertical, 0)
    local plain = {}
    Widgets.Legacy(plain, eq)
    lu.assertNil(getmetatable(plain.UIParent).__index.SetParent, "native methods did not leak")
end

function T.testNativeCreationFailureMissingMethodAndImmediateCallback()
    local e = { nativeControl = { createError = true } }
    local function legacy(env)
        Widgets.Legacy(env, eq)
    end
    Widgets.Native(e, legacy, eq)
    local ok, err = pcall(e.CreateFrame, "ScrollFrame")
    eq(ok, false)
    check(tostring(err):find("synthetic creation fault", 1, true) ~= nil)
    eq(#e.nativeFrames, 0)
    e.nativeControl.createError = false
    e.nativeControl.missing = "GetVerticalScrollRange"
    local w = e.CreateFrame("ScrollFrame")
    eq(w.GetVerticalScrollRange, false)
    local child = e.CreateFrame("Frame")
    child:SetHeight(70)
    w:SetHeight(20)
    w:SetScrollChild(child)
    local value
    w:SetScript("OnVerticalScroll", function(_, y)
        value = y
    end)
    w:SetVerticalScroll(25)
    eq(value, 25)
    lu.assertNil(e.nativeControl.queue)
end

local parts = {
    "label",
    "fill",
    "bar",
    "estimate",
    "currentDot",
    "itemBorder",
    "itemIcon",
    "qualityIcon",
    "qualityDigit",
    "qualityFrame",
    "statLetter",
    "statBacking",
    "enchantBadge",
}
local function surfaceFixture()
    local e = {}
    Widgets.Legacy(e, eq)
    local function widget(kind)
        return e.CreateFrame(kind or "Frame")
    end
    local row = widget()
    row.row, row.bg, row.cells, row.bars = { key = "fixture-row" }, widget("Texture"), {}, {}
    local cell = widget()
    row.cells[1] = cell
    for _, part in ipairs(parts) do
        cell[part] = widget()
        cell[part]:Hide()
    end
    cell.bar:GetStatusBarTexture()
    cell.bar.background = widget("Texture")
    cell.enchantBadge.backing = widget("Texture")
    cell.enchantBadge.label = widget("FontString")
    local tree = widget("StatusBar")
    tree.label, tree.background = widget("FontString"), widget("Texture")
    row.bars[1] = tree
    local hidden = cell.statLetter
    hidden:SetText("M")
    hidden:SetSize(9, 11)
    hidden:SetValue(4)
    hidden:SetTexture("letter-texture")
    hidden:SetAtlas("letter-atlas")
    hidden:SetFont("font", 12, "OUTLINE")
    hidden:SetPoint("LEFT", cell.statBacking, "RIGHT", 2, 3)
    hidden:SetTextColor(1, 0.5, 0, 0.25)
    hidden:SetColorTexture(0.1, 0.2, 0.3, 0.4)
    hidden:SetBackdropBorderColor(0.8, 0.7, 0.6, 0.5)
    hidden:SetStatusBarColor(0.4, 0.3, 0.2, 0.1)
    return {
        rowRange = { text = "1-1 of 1" },
        selection = { text = "selected" },
        widgets = { row, widget() },
    },
        cell
end

function T.testCompleteSurfaceRetainsEveryPartAndHiddenPropertyWithoutNormalization()
    local ui, cell = surfaceFixture()
    local out = Surface.Surface(ui)
    eq(out.range, "1-1 of 1")
    eq(out.selection, "selected")
    eq(#out.rows, 1, "unused widget excluded, bound hidden parts not excluded")
    eq(out.rows[1].key, "fixture-row")
    local cells = out.rows[1].cells[1]
    for _, part in ipairs(parts) do
        eq(type(cells[part]), "table", "complete part " .. part)
        eq(cells[part].shown, false)
    end
    eq(cells.statLetter, {
        text = "M",
        shown = false,
        width = 9,
        height = 11,
        value = 4,
        texture = "letter-texture",
        atlas = "letter-atlas",
        font = { "font", 12, "OUTLINE" },
        points = { { "LEFT", "row1.cell1.statBacking", "RIGHT", 2, 3 } },
        textColor = { 1, 0.5, 0, 0.25 },
        fill = { 0.1, 0.2, 0.3, 0.4 },
        border = { 0.8, 0.7, 0.6, 0.5 },
        barColor = { 0.4, 0.3, 0.2, 0.1 },
    })
    for _, key in ipairs({ "barTexture", "barBackground", "badgeBack", "badgeLabel" }) do
        eq(type(cells[key]), "table", "nested part " .. key)
    end
    eq(#out.rows[1].trees[1], 4, "tree, label, lazy texture and background")
    check(ui.widgets[1].bars[1].textureWidget ~= nil, "lazy tree texture resolved")
    local identical = Surface.Surface(surfaceFixture())
    Surface.Equivalent(out, identical, eq, check)
    cell.statLetter.width = 123
    local ok = pcall(Surface.Equivalent, out, Surface.Surface(ui), eq, check, "hidden-width")
    eq(ok, false, "hidden geometry difference is not omitted")
    cell.statLetter.width = 9
    cell.statLetter.points[1][4] = 99
    eq(out.rows[1].cells[1].statLetter.points[1][4], 2, "surface result does not alias mutable properties")
    eq(pcall(Surface.Equivalent, { x = 1 }, { x = 1, extra = false }, eq, check), false, "extra key rejected")
    eq(pcall(Surface.Equivalent, { x = false }, {}, eq, check), false, "false differs from missing")
    eq(pcall(Surface.Equivalent, 1, "1", eq, check), false, "no type normalization")
    cell.estimate = nil
    eq(Surface.Surface(ui).rows[1].cells[1].estimate, false, "missing parts remain explicit")
end

-- The worker uses reference equality, unlike LuaUnit's structural assertEquals.
local function workerAssertions()
    local failures, last = 0, nil
    local function assertion(ok, why)
        if not ok then
            failures, last = failures + 1, why
            error("worker assertion: " .. tostring(why), 0)
        end
    end
    return {
        check = assertion,
        eq = function(a, b, why)
            assertion(a == b, why)
        end,
    }, function()
        return failures, last
    end
end

local function session()
    local options, failures = workerAssertions()
    return assert(loadfile("tests/fixtures/legacy_viewport.lua"))().New(options), failures
end

-- A scoped loader, not a public factory override. Only the fixed baseline path
-- is translated to CURRENT Dashboard for this synthetic route test.
local function scopedFactory(loader)
    local chunk = assert(loadfile("tests/fixtures/legacy_viewport.lua"))
    setfenv(chunk, setmetatable({ loadfile = loader }, { __index = _G }))
    return chunk()
end

function T.testLegacyViewportRecipesIdentityDecorationOrderingAndBoundaries()
    local h = session()
    local primary = { 2913, 2909, 2906, 2907, 2914, 2910, 2915, 2918 }
    local secondary = { 2912, 2916, 2917, 2908, 2911 }
    for _, spec in ipairs({
        { 48, "legacy" },
        { 96, "native" },
        { 48, "fallback" },
        { 96, "legacy", "secondary" },
    }) do
        local size, path, mode = unpack(spec)
        local ui, e, c, state, root, ns, settle = h.newview(size, path, mode)
        eq(type(settle), "function")
        eq(ui.viewport.kind, path == "native" and "ScrollFrame" or "Frame")
        eq(c.serial, path == "fallback" and 1 or 0)
        eq(c.revision, path == "fallback" and 1 or 0)
        eq(e.nativeControl.before, nil)
        eq(state.at, 200)
        eq(c:Now(), 200)
        state.at = 207
        eq(c:Now(), 207, "clock reads mutable state directly")
        local native, owner, index = h.private(ui.Render, "native")
        local key, value = debug.getupvalue(owner, index)
        eq(key, "native")
        check(value == native, "private returns exact owning function/index")
        eq(native and native.disabled, path == "fallback" and true or nil)
        local expected = {}
        for n = 1, size do
            expected[n] = n
        end
        table.sort(expected, function(a, b)
            -- All recipes have last-observed incomplete progression (including
            -- secondary skill 80/100). Current first, then lexical GUID order.
            if a == 1 or b == 1 then
                return a == 1
            end
            return "u19-" .. a < "u19-" .. b
        end)
        for i, row in ipairs(ui.rows) do
            local n = expected[i]
            local id = mode == "secondary" and n > 8 and secondary[(n - 9) % 5 + 1] or primary[(n - 1) % 8 + 1]
            eq(row.guid, "u19-" .. n)
            eq(row.id, id)
            eq(row.classToken, "MAGE")
            eq(row.name, "Fixture")
            eq(row.realm, "Fixture")
            local saved = root.characters[row.guid]
            eq(saved.classToken, "MAGE")
            local g = assert(ns.Storage.Active(c.db, row.guid, id))
            if mode ~= "secondary" or n <= 8 then
                for _, role in ipairs({ "accessory1", "accessory2", "tool" }) do
                    local gear = g.fields[role].last.value
                    eq(gear.enchant, { status = "observed", present = true, id = 7977, category = "Resourcefulness" })
                    eq(gear.itemExpansion.value, 11)
                    eq(gear.itemExpansion.observedAt, 100)
                    eq(gear.itemExpansion.source, "C_Item.GetItemInfo")
                    if role == "tool" then
                        eq(gear.toolStat.value, "Multicraft")
                        eq(gear.toolStat.source, "C_Item.GetItemStats:unenchant-link-v1")
                    end
                end
            end
        end
        eq(e.C_ClassColor.GetClassColor("MAGE"), { r = 0.25, g = 0.5, b = 0.75 })
        h.treeHovers(ui, e, ns)
    end
end

function T.testLegacyViewportFreshGraphsWithinAcrossSessionsAndCleanLaterConstruction()
    local h = session()
    local other = session()
    local a, ae, ac, ast, ar, ans = h.newview(48, "legacy")
    local b, be, bc, bst, br, bns = h.newview(48, "legacy")
    local d, de, dc, dst, dr, dns = other.newview(48, "legacy")
    local seen = {}
    local function remember(v)
        if type(v) ~= "table" or seen[v] then
            return
        end
        seen[v] = true
        for k, x in next, v do
            remember(k)
            remember(x)
        end
        remember(getmetatable(v))
    end
    for _, graph in ipairs({ ar, ac.db, a.rows, ae, ast, ans }) do
        remember(graph)
    end
    local visited = {}
    local function disjoint(v)
        if type(v) ~= "table" or visited[v] then
            return
        end
        visited[v] = true
        check(not seen[v], "no saved/nested row/widget/namespace table sharing")
        for k, x in next, v do
            disjoint(k)
            disjoint(x)
        end
        disjoint(getmetatable(v))
    end
    for _, graph in ipairs({ br, bc.db, b.rows, be, bst, bns, dr, dc.db, d.rows, de, dst, dns }) do
        disjoint(graph)
    end
    ar.characters["u19-1"].name = "mutated"
    a.rows[1].trees[1].name = "mutated"
    a.widgets[1].bars[1].width = -123
    ans.Core.Copy = function()
        error("mutated runtime must not poison seeds")
    end
    local later, _, _, _, lr, lns = h.newview(48, "legacy")
    eq(lr.characters["u19-1"].name, "Fixture")
    check(later.rows[1].trees[1].name ~= "mutated", "private seeds survive runtime mutation")
    check(later.widgets[1].bars[1].width ~= -123, "fresh widgets")
    check(lns.Core.Copy ~= ans.Core.Copy, "fresh module functions")
    local key = {}
    local first, second = { [key] = {} }, { nested = {} }
    setmetatable(first, {
        __pairs = function()
            error("raw edges required")
        end,
    })
    local verify = h.unchanged(first, second)
    verify()
    local saved = second.nested
    second.nested = {}
    eq(pcall(verify), false, "variadic second root checked")
    second.nested = saved
    verify()
    key.extra = true
    eq(pcall(verify), false, "table keys recursively retained")
    key.extra = nil
    verify()
end

function T.testLegacyViewportScopedBaselineRoutesSeedAndRuntimeWithoutHistoricalReads()
    for _, baseline in ipairs({ false, true }) do
        local routes, namespaces = {}, {}
        local allowed = {
            Core = true,
            Storage = true,
            Data = true,
            Knowledge = true,
            Collectors = true,
            KnowledgeCheck = true,
            Details = true,
            ViewModel = true,
            Dashboard = true,
        }
        local function loader(path)
            routes[#routes + 1] = path
            if path:match("^tests/fixtures/viewport_%a+%.lua$") then
                return loadfile(path)
            end
            local name = path:match("^CraftArmy/(%a+)%.lua$")
            if path == "artifacts/u21-comparison/CraftArmy__Dashboard.lua.preimage" then
                name = "Dashboard"
            end
            check(allowed[name], "no legacy host, SelfTests, Commands or arbitrary input: " .. path)
            local chunk = assert(loadfile("CraftArmy/" .. name .. ".lua"))
            return function(addon, ns)
                if name == "Core" then
                    namespaces[#namespaces + 1] = ns
                end
                return chunk(addon, ns)
            end
        end
        local options = workerAssertions()
        options.baseline = baseline
        local h = scopedFactory(loader).New(options)
        local _, _, _, _, _, ns = h.newview(48, "legacy")
        eq(#namespaces, 2, "separate seed/runtime module loads")
        check(namespaces[1] ~= namespaces[2], "seed namespace is private")
        check(ns == namespaces[2], "returned runtime namespace")
        local dashboardRoutes = 0
        for _, path in ipairs(routes) do
            if path:find("Dashboard", 1, true) then
                dashboardRoutes = dashboardRoutes + 1
                eq(
                    path,
                    baseline and "artifacts/u21-comparison/CraftArmy__Dashboard.lua.preimage"
                        or "CraftArmy/Dashboard.lua"
                )
            end
        end
        eq(dashboardRoutes, 2)
    end
end

function T.testLegacyViewportFallbackInjectionClearedWhenSetupOrAssertionFails()
    for _, fault in ipairs({ "toggle", "assertion" }) do
        local captured
        local function loader(path)
            check(not path:find("preimage", 1, true), "normal modules only")
            local chunk = assert(loadfile(path))
            if path ~= "CraftArmy/Dashboard.lua" then
                return chunk
            end
            return function(addon, ns)
                chunk(addon, ns)
                local new = ns.Dashboard.New
                ns.Dashboard.New = function(env, c)
                    captured = env
                    local ui = new(env, c)
                    if fault == "toggle" then
                        ui.Toggle = function()
                            error("intended toggle failure")
                        end
                    end
                    return ui
                end
            end
        end
        local options = workerAssertions()
        local ordinary = options.check
        options.check = function(ok, why)
            if fault == "assertion" and why == "actual capability failure retained" then
                error("intended assertion failure")
            end
            ordinary(ok, why)
        end
        local h = scopedFactory(loader).New(options)
        local ok, why = pcall(h.newview, 48, "fallback")
        eq(ok, false)
        check(tostring(why):find("intended " .. fault .. " failure", 1, true) ~= nil, "intended setup fault")
        eq(captured.nativeControl.before, nil, "failure cleanup removes temporary publication injection")
    end
    local h = session()
    h.newview(48, "fallback")
end

function T.testLegacyViewportWorkerFaultSensitivityAndExactSameFixtureRestoration()
    local h, failures = session()
    local ui, e, _, _, _, ns = h.newview(48, "legacy", "secondary")
    local oldShift = e.IsShiftKeyDown
    local hook, mask, hookCount = debug.gethook()
    local function red(label, inject, restore, run)
        local before = failures()
        local ok, why = xpcall(function()
            inject()
            local green, err = pcall(run)
            eq(green, false, "fault must be RED: " .. label)
            local after, actual = failures()
            eq(after, before + 1, "only intended worker assertion fails")
            check(tostring(actual):find(label, 1, true) ~= nil, "intended assertion: " .. tostring(actual))
            check(tostring(err):find("worker assertion:", 1, true) ~= nil, "not an incidental runtime failure")
        end, debug.traceback)
        restore()
        if not ok then
            error(why, 0)
        end
        run() -- GREEN on the same fixture, not a replacement.
        eq(failures(), before + 1, "restored worker is GREEN")
    end
    local ok, why = xpcall(function()
        h.treeHovers(ui, e, ns)
        local bar, borrowed = ui.widgets[1].bars[1]
        for i = 2, #ui.widgets do
            if ui.widgets[i].bars[1].tree then
                borrowed = ui.widgets[i].bars[1]
                break
            end
        end
        check(borrowed ~= nil, "another rich physical slot is visible")
        local original = bar.tree
        red("M1 exact destination tree binding", function()
            bar.tree = borrowed.tree
        end, function()
            bar.tree = original
        end, function()
            h.treeHovers(ui, e, ns)
        end)
        local hidden
        for _, w in ipairs(ui.widgets) do
            for _, b in ipairs(w.bars) do
                if b.tree == nil then
                    hidden = b
                end
            end
        end
        check(hidden ~= nil, "secondary recipe contains hidden physical tree slots")
        local enter = hidden.scripts.OnEnter
        red("hidden tree cannot expose stale hover", function()
            hidden.scripts.OnEnter = function()
                e.GameTooltip.shown = true
            end
        end, function()
            hidden.scripts.OnEnter = enter
        end, function()
            h.treeHovers(ui, e, ns)
        end)
        local before = h.surface(ui)
        local label = ui.widgets[1].cells[1].label
        local text = label.text
        red("surface-fault", function()
            label.text = "wrong destination"
        end, function()
            label.text = text
        end, function()
            h.equivalent(h.surface(ui), before, "surface-fault")
        end)
        local stats = {
            Render = 1,
            Check = 24,
            widget = 700,
            Clock = 1,
            Estimate = 12,
            Active = 0,
            Read = 0,
            Heavy = 0,
            Build = 0,
            Sort = 0,
            Create = 0,
        }
        for _, spec in ipairs({
            { "Render", 2, "actual paints" },
            { "Check", 25, "root certification budget" },
            { "widget", 701, "widget budget" },
            { "Clock", 2, "one clock per legacy paint" },
            { "Estimate", 13, "bounded estimates" },
            { "Build", 1, "no Build" },
        }) do
            local key, value, message = unpack(spec)
            local saved = stats[key]
            red(message, function()
                stats[key] = value
            end, function()
                stats[key] = saved
            end, function()
                h.bounds(stats, 1, 24, 700)
            end)
        end
    end, debug.traceback)
    e.IsShiftKeyDown = oldShift
    debug.sethook(hook, mask, hookCount)
    if not ok then
        error(why, 0)
    end
    check(e.IsShiftKeyDown == oldShift, "ambient shift binding restored")
    eq(debug.gethook(), hook, "ambient profiling hook restored")
end

-- Small independent contracts also serve as the fault-probe workers below.
local function loggingContract(w, a)
    local hook = w.hook
    w.calls, w.text = {}, "before"
    local called = 0
    local ok, why = pcall(function()
        w.hook = function(self, key, value)
            called = called + 1
            a.eq(self, w, "hook receiver")
            a.eq(#self.calls, 1, "log precedes hook")
            a.eq(self.calls[1][1], "SetText", "logged method")
            a.eq(self.calls[1][2], "after", "logged argument")
            a.eq(key, "SetText", "hook method")
            a.eq(value, "after", "hook argument")
            a.eq(self.text, "before", "hook precedes mutation")
        end
        w:SetText("after")
        a.eq(called, 1, "hook called once")
        a.eq(w.text, "after", "mutation follows hook")
    end)
    w.hook = hook
    if not ok then
        error(why, 0)
    end
end

local function blankContract(font, frame, edit, a)
    for _, w in ipairs({ font, frame, edit }) do
        w.text = ""
        local expected
        if w ~= font then
            expected = ""
        end
        a.eq(w:GetText(), expected, "FontString blank normalization")
        -- Do not use a truthy/falsy normalizer: raw invalid values are observable.
        for _, value in ipairs({ false, 17, {} }) do
            w.text = value
            a.eq(w:GetText(), value, "invalid raw text retained")
        end
        w.text = nil
        a.eq(w:GetText(), nil, "raw nil retained")
        w:SetText("0")
        a.eq(w:GetText(), "0", "nonblank string retained")
    end
end

local function textureContract(bar, a)
    local texture = bar:GetStatusBarTexture()
    a.eq(bar:GetStatusBarTexture(), texture, "stable lazy statusbar texture")
    a.eq(texture.parent, bar, "lazy texture parent")
    a.eq(texture.kind, "Texture", "lazy texture kind")
    bar:SetThumbTexture("first")
    local thumb = bar:GetThumbTexture()
    bar:SetThumbTexture("second")
    a.check(bar:GetThumbTexture() ~= thumb, "thumb replacement is fresh")
    a.eq(thumb.texture, "first", "previous thumb unchanged")
    a.eq(bar:GetThumbTexture().texture, "second", "new thumb texture")
    a.eq(bar:GetThumbTexture().parent, bar, "thumb parent")
end

local function sliderContract(slider, a)
    local callback, hook = slider.scripts.OnValueChanged, slider.hook
    slider.calls, slider.value = {}, nil
    local called = 0
    local ok, why = pcall(function()
        slider.hook = nil
        slider:SetScript("OnValueChanged", function(self, value)
            called = called + 1
            a.eq(self, slider, "slider callback receiver")
            a.eq(value, 7, "slider callback argument")
            a.eq(self.value, value, "slider mutates before callback")
            a.eq(self.calls[#self.calls][1], "SetValue", "slider logs before callback")
        end)
        slider:SetValue(7)
        slider:SetValue(7)
        a.eq(called, 2, "callback for every SetValue including repeats")
    end)
    slider.scripts.OnValueChanged, slider.hook = callback, hook
    if not ok then
        error(why, 0)
    end
end

function T.testLegacyLogHookMutationThrowAndRawBlankContracts()
    local e = {}
    Widgets.Legacy(e, eq)
    local a = workerAssertions()
    local font = e.UIParent:CreateFontString()
    loggingContract(font, a)
    local incoming = font.hook
    local ok, why = pcall(function()
        font.calls, font.text = {}, "unchanged"
        font.hook = function(self)
            eq(self.calls, { { "SetText", "blocked" } }, "throwing hook still sees log first")
            eq(self.text, "unchanged")
            error("intended throwing hook")
        end
        local succeeded, reason = pcall(font.SetText, font, "blocked")
        eq(succeeded, false)
        check(tostring(reason):find("intended throwing hook", 1, true) ~= nil)
        eq(font.text, "unchanged", "throw prevents mutation")
    end)
    font.hook = incoming
    if not ok then
        error(why, 0)
    end
    loggingContract(font, a)
    blankContract(font, e.CreateFrame("Frame"), e.CreateFrame("EditBox"), a)
    font.calls = {}
    local text = font.text
    eq(pcall(font.SetText, font, false), false, "invalid setter argument fails assertion")
    eq(font.text, text, "invalid setter cannot mutate")
    eq(font.calls, { { "SetText", false } }, "invalid setter call remains logged")
end

function T.testLegacyParentLayoutStyleMenuTooltipAndTextureContracts()
    local e = {}
    Widgets.Legacy(e, eq)
    local parent = e.CreateFrame("Frame", "ignored-name", e.UIParent, "ignored-template")
    local font = parent:CreateFontString()
    eq(font.parent, parent)
    eq(parent.parent, e.UIParent)
    font:SetAllPoints()
    eq(font.allPoints, parent)
    font:SetAllPoints(e.UIParent)
    eq(font.allPoints, e.UIParent)
    font:SetPoint("LEFT", parent, "RIGHT", 2, -3)
    font:SetPoint("TOP", 4, 5)
    eq(font.points, { { "LEFT", parent, "RIGHT", 2, -3 }, { "TOP", 4, 5 } })
    font:ClearAllPoints()
    eq(font.points, {})
    font:SetSize(9, 11)
    font:SetWidth(10)
    font:SetHeight(12)
    eq({ font:GetWidth(), font:GetHeight() }, { 10, 12 })
    font:SetScale(0.75)
    eq(font.scale, 0.75)
    eq(font:GetFrameLevel(), 1)
    font:SetFont("fixture-font", 14, "OUTLINE")
    font:SetTextColor(1, 0.5, 0, 0.25)
    font:SetOwner(parent, "ANCHOR_RIGHT", 1, 2)
    eq(font.font, { "fixture-font", 14, "OUTLINE" })
    eq(font.style.SetTextColor, { 1, 0.5, 0, 0.25 })
    eq(font.style.SetOwner, { parent, "ANCHOR_RIGHT", 1, 2 })
    eq(font:SetTexture("fixture-texture"), true)
    font:SetAtlas("fixture-atlas")
    eq(font.texture, "fixture-texture")
    eq(font.atlas, "fixture-atlas")
    font:SetDefaultText("choose")
    eq(font.defaultText, "choose")
    local menus = 0
    font:SetupMenu(function(owner, root)
        menus = menus + 1
        check(owner == font, "menu receiver")
        eq(type(root.CreateRadio), "function")
        eq(root:CreateRadio("label", function() end, function() end), nil)
    end)
    eq(menus, 1)
    local tip = e.GameTooltip
    tip:SetOwner(font, "ANCHOR_RIGHT")
    tip:SetHyperlink("item:123")
    tip:AddLine("first")
    tip:Hide()
    eq(tip.lines, { "first" }, "Hide does not clear tooltip content")
    eq(tip.link, "item:123")
    eq(tip.style.SetOwner, { font, "ANCHOR_RIGHT" })
    tip:ClearLines()
    eq(tip.lines, {})
    eq(tip.link, "item:123", "ClearLines does not clear hyperlink")
    eq(tip.style.SetOwner, { font, "ANCHOR_RIGHT" }, "ClearLines does not clear owner")
    tip:Show()
    eq(tip.shown, true)
    tip:AddLine("second")
    eq(tip.lines, { "second" })
    local a = workerAssertions()
    textureContract(e.CreateFrame("StatusBar"), a)
    sliderContract(e.CreateFrame("Slider"), a)
end

function T.testNativeDelegationBeforeBodyCallbackAfterAndFailureOrdering()
    local e, delegated = {}, {}
    Widgets.Native(e, function(env)
        Widgets.Legacy(env, eq)
        local create = env.CreateFrame
        env.CreateFrame = function(...)
            delegated[#delegated + 1] = { ... }
            return create(...)
        end
    end, eq)
    local w = e.CreateFrame("ScrollFrame", "viewport", e.UIParent)
    local child = e.CreateFrame("Frame", "canvas", e.UIParent, "synthetic-template")
    eq(delegated, {
        { "ScrollFrame", "viewport", e.UIParent },
        { "Frame", "canvas", e.UIParent, "synthetic-template" },
    })
    w:SetHeight(20)
    child:SetHeight(100)
    local control, events = e.nativeControl, {}
    local parent = child.SetParent
    local rawParent = rawget(child, "SetParent")
    local before, after = control.before, control.after
    local callback = w.scripts.OnVerticalScroll
    local ok, why = xpcall(function()
        child.SetParent = function(self, target)
            events[#events + 1] = "body"
            check(w.child == child, "body installs child before parenting")
            parent(self, target)
        end
        control.before = function(self, key)
            check(self == w, "native before receiver")
            eq(key, "SetScrollChild")
            check(child.parent == e.UIParent, "before precedes body")
            events[#events + 1] = "before"
        end
        control.after = function(self, key)
            check(self == w, "native after receiver")
            eq(key, "SetScrollChild")
            check(child.parent == w, "after follows body")
            events[#events + 1] = "after"
        end
        w:SetScrollChild(child)
        eq(events, { "before", "body", "after" })
        child.SetParent = rawParent
        for _, fault in ipairs({ "none", "before", "callback", "after" }) do
            events, w.vertical = {}, 0
            control.before = function(self, key)
                eq(self, w)
                eq(key, "SetVerticalScroll")
                eq(w.vertical, 0)
                events[#events + 1] = "before"
                if fault == "before" then
                    error("intended native before")
                end
            end
            w.scripts.OnVerticalScroll = function(self, value)
                check(self == w and value == 25, "native callback arguments")
                eq(w.vertical, 25, "native body precedes callback")
                events[#events + 1] = "callback"
                if fault == "callback" then
                    error("intended native callback")
                end
            end
            control.after = function(self, key)
                check(self == w and key == "SetVerticalScroll", "native after arguments")
                eq(w.vertical, 25)
                events[#events + 1] = "after"
                if fault == "after" then
                    error("intended native after")
                end
            end
            local calls = control.calls
            local success, reason = pcall(w.SetVerticalScroll, w, 25)
            eq(success, fault == "none")
            eq(control.calls, calls + 1, "invocation counted even on failure")
            if fault ~= "none" then
                check(tostring(reason):find("intended native " .. fault, 1, true) ~= nil, "intended failure")
            end
            eq(
                events,
                fault == "before" and { "before" }
                    or fault == "callback" and { "before", "callback" }
                    or { "before", "callback", "after" }
            )
            eq(w.vertical, fault == "before" and 0 or 25)
        end
        events = {}
        control.before = function()
            events[#events + 1] = "before"
        end
        control.after = function()
            events[#events + 1] = "after"
        end
        child.SetParent = function()
            events[#events + 1] = "body"
            error("intended native body")
        end
        local success, reason = pcall(w.SetScrollChild, w, child)
        eq(success, false)
        check(tostring(reason):find("intended native body", 1, true) ~= nil)
        eq(events, { "before", "body" }, "body failure suppresses after")
    end, debug.traceback)
    child.SetParent = rawParent
    control.before, control.after = before, after
    w.scripts.OnVerticalScroll = callback
    if not ok then
        error(why, 0)
    end
    w:SetScrollChild(child)
    w:SetVerticalScroll(30)
    eq(child.parent, w)
    eq(w.vertical, 30, "same native environment is reusable after faults")
end

function T.testWidgetOrdinaryAssertionFaultKillsRestoreExactMethodsAndSameEnvironment()
    local e = {}
    Widgets.Legacy(e, eq)
    local a, failures = workerAssertions()
    local font, frame, edit = e.UIParent:CreateFontString(), e.CreateFrame("Frame"), e.CreateFrame("EditBox")
    local bar, slider = e.CreateFrame("StatusBar"), e.CreateFrame("Slider")
    local m = getmetatable(e.UIParent).__index
    local function red(key, replacement, message, run)
        local original, hook = m[key], font.hook
        local before = failures()
        local ok, why = xpcall(function()
            run() -- Establish GREEN before injecting, using the very same widgets.
            m[key] = replacement
            local success, reason = pcall(run)
            eq(success, false, "fault must be RED")
            local count, last = failures()
            eq(count, before + 1, "exactly one ordinary assertion killed fault")
            eq(last, message, "intended assertion, not an incidental runtime/setup error")
            check(tostring(reason):find("worker assertion:", 1, true) ~= nil, "ordinary assertion marker")
            check(font.hook == hook, "worker restored hook even on RED")
        end, debug.traceback)
        m[key], font.hook = original, hook
        if not ok then
            error(why, 0)
        end
        check(m[key] == original, "exact original method restored")
        run()
        eq(failures(), before + 1, "same environment GREEN after restoration")
    end
    red(
        "SetText",
        function(self, value)
            self.text = value
        end,
        "hook called once",
        function()
            loggingContract(font, a)
        end
    )
    red(
        "SetText",
        function(self, value)
            self.hook(self, "SetText", value)
            self.calls[#self.calls + 1] = { "SetText", value }
            self.text = value
        end,
        "log precedes hook",
        function()
            loggingContract(font, a)
        end
    )
    red(
        "GetText",
        function(self)
            return self.text
        end,
        "FontString blank normalization",
        function()
            blankContract(font, frame, edit, a)
        end
    )
    red(
        "GetStatusBarTexture",
        function(self)
            return self:CreateTexture()
        end,
        "stable lazy statusbar texture",
        function()
            textureContract(bar, a)
        end
    )
    local setValue = m.SetValue
    red(
        "SetValue",
        function(self, value)
            setValue(self, value)
            self.scripts.OnValueChanged(self, value)
        end,
        "callback for every SetValue including repeats",
        function()
            sliderContract(slider, a)
        end
    )
    red(
        "SetValue",
        function(self, value)
            self.calls[#self.calls + 1] = { "SetValue", value }
            self.value = value
        end,
        "callback for every SetValue including repeats",
        function()
            sliderContract(slider, a)
        end
    )
end

return T
