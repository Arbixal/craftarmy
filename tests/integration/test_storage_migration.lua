local lu = ...
local H = assert(loadfile("tests/fixtures/cooking_enchant.lua"))()
local F = assert(loadfile("tests/fixtures/core_validation.lua"))()
local Accounts = assert(loadfile("tests/fixtures/viewport_accounts.lua"))()
local T = {}

local function count(t)
    local n = 0
    for _ in pairs(t) do
        n = n + 1
    end
    return n
end

-- Faults delegate through the same public boundary used by the ordinary worker.
-- Restore even when the delegate or an assertion throws; never mutate private bindings.
local function call(f, phase, api, key, ...)
    local original, args = api[key], { ... }
    local fault = f.hooks[phase]
    if not fault and (phase == "build" or phase == "legacyBuild") then
        fault = f.hooks.groupedContent
    end
    if fault then
        api[key] = function(...)
            return fault(f, original, ...)
        end
    end
    local ok, a, b, c = pcall(function()
        return api[key](unpack(args))
    end)
    api[key] = original
    lu.assertIs(api[key], original, "public binding restoration")
    if not ok then
        error(a, 0)
    end
    return a, b, c
end

local function fixture(ns, hooks)
    ns = ns or H.PipelineNamespace(false)
    return { ns = ns, C = ns.Core, S = ns.Storage, V = ns.ViewModel, hooks = hooks or {} }
end

local function seed(f)
    local packs = Accounts.K09Packs(f.ns, lu.assertEquals)
    lu.assertEquals(#packs, 8, "eight genuine producer packs")
    local db = assert(f.C.Open(nil))
    for _, p in ipairs(packs) do
        lu.assertNotNil(f.C.Apply(db, unpack(p)), "genuine schema1 seed Apply")
    end
    return db, packs
end

local function finish(job)
    while job.status == "running" do
        job:Step()
        lu.assertTrue(job.steps < 100000, "bounded job termination")
    end
    return job
end

local function opened(f, raw)
    local j = finish(call(f, "open", f.S, "NewOpenJob", raw))
    lu.assertEquals(j.status, "complete", j.reason)
    lu.assertTrue(j.completed)
    lu.assertTrue(f.S.IsHandle(j.result))
    lu.assertTrue(j.work.maxEdges <= 128 and j.work.maxUnits <= 1, "open work bounds")
    return j.result, j.savedRoot, j
end

local function build(f, h, opts)
    local j = finish(call(f, "build", f.V, "NewBuildJob", h, {}, opts or {}, 400))
    lu.assertEquals(j.status, "complete", j.reason)
    lu.assertTrue(j.completed)
    lu.assertTrue(j.work.maxOperations <= 128, "build work bounds")
    return j.rows
end

local function apply(f, h, p, guid, obs, at, version)
    local who = H.Copy(p[1])
    who.guid = guid or who.guid
    local g = call(f, "apply", f.S, "Apply", h, who, p[2], obs or p[3], at or p[4], version or p[5])
    lu.assertNotNil(g, "valid storage Apply")
    return g
end

function T.test_private_handle_and_schema1_facade()
    local f = fixture()
    local S, C = f.S, f.C
    local h, root = S.New()
    lu.assertTrue(S.IsHandle(h))
    lu.assertEquals(root.schema, 2)
    lu.assertFalse(S.IsHandle(root))
    lu.assertIs(S.Check(h), h)
    lu.assertNil(S.Check(root))
    lu.assertNil(S.Check({ ready = true }))
    lu.assertEquals(S.NewOpenJob(nil).status, "complete")
    lu.assertTrue(S.IsHandle(S.NewOpenJob(nil).result))
    local db, who, id = C.Open(nil), F.Character(), F.Identity()
    local g = assert(C.Apply(db, who, id, { unspent = C.Observation("observed", 0, 10, "facade") }, 10, "fixture"))
    lu.assertIs(S.Check(db), db)
    lu.assertIs(S.Active(db, who.guid, 2913), g)
    lu.assertIs(S.Apply(db, who, id, {}, 20, "fixture"), db.characters[who.guid].professions[2913].active)
    lu.assertTrue(S.Archive(db, who.guid, 2913, 30, "fixture"))
    lu.assertIs(S.Read(db, who.guid, 2913, 1, true), db.characters[who.guid].professions[2913].archives[1])
    lu.assertTrue(S.Delete(db, { guid = who.guid, character = true }, true))
end

-- These projections are authored from the producer's input contract, never Storage
-- output or Core/Storage's migration walker. Numeric observations and topology remain
-- separate: native currency/path internals must not survive in a saved compact tree.
local function treeProjection(v)
    local out = {
        id = v.id,
        name = v.name,
        root = v.root,
        purchased = v.purchased,
        capacity = v.capacity,
        compactSnapshot = true,
        complete = true,
        coverage = { captured = #v.paths, discovered = #v.paths, limit = false },
        accountingPolicy = v.accountingPolicy,
        accountingEvidence = H.Copy(v.accountingEvidence),
        paths = {},
    }
    for _, p in ipairs(v.paths) do
        out.paths[#out.paths + 1] = {
            id = p.id,
            name = p.name,
            capacity = p.capacity,
            purchased = p.purchased,
            locked = p.locked,
            available = p.node.isAvailable,
            children = H.Copy(p.children),
            childrenComplete = true,
        }
    end
    return out
end

local function rawProjection(v)
    local out = {
        format = "raw-summary-v1",
        policy = v.policy,
        configID = v.configID,
        sourceCounter = v.sourceCounter,
        tabsComplete = v.tabsComplete,
        nativeComplete = v.nativeComplete,
        stagedStart = v.stagedStart,
        stagedEnd = v.stagedEnd,
        stable = v.stable,
        identity = v.identity and {
            skillLineID = v.identity.skillLineID,
            parentID = v.identity.parentID,
            profession = v.identity.profession,
            expansionID = v.identity.expansionID,
        },
        tabs = {},
    }
    for _, t in ipairs(v.tabs) do
        out.tabs[#out.tabs + 1] = { id = t.id, name = t.name, root = t.root, coverageComplete = t.coverageComplete }
    end
    return out
end

local function migration(ns, hooks)
    local f = fixture(ns, hooks)
    local legacy, packs = seed(f)
    local input = F.Unchanged(lu, legacy)
    local h, root = opened(f, legacy)
    f.root = root
    lu.assertNotIs(root, legacy)
    input()
    lu.assertEquals(count(root.catalogs), 32, "all thirty-two catalogues")
    for _, p in ipairs(packs) do
        local before = legacy.characters[p[1].guid].professions[p[2].skillLineID].active
        local after, who = call(f, "active", f.S, "Active", h, p[1].guid, p[2].skillLineID)
        lu.assertNotNil(after)
        lu.assertEquals(after.scannedAt, p[4], "independent scan time")
        lu.assertEquals(after.generation, 1)
        lu.assertEquals(after.identity, p[2])
        lu.assertEquals(who.name, p[1].name)
        lu.assertNotIs(after, before, "detached generation")
        lu.assertNotIs(after.identity, before.identity, "detached identity")
        lu.assertNotIs(who, legacy.characters[p[1].guid], "detached character")
        lu.assertEquals(count(after.fields), count(before.fields))
        for key, observation in pairs(p[3]) do
            local expected = {
                attempt = {
                    status = observation.status,
                    attemptedAt = observation.attemptedAt,
                    source = observation.source,
                    reason = observation.reason,
                },
            }
            if
                observation.status == "observed"
                or observation.status == "empty"
                or observation.status == "not_applicable"
            then
                expected.last = {
                    status = observation.status,
                    value = H.Copy(observation.value),
                    observedAt = observation.attemptedAt,
                    build = p[5],
                    generation = 1,
                }
                if key:match("^tree:") then
                    expected.last.value = treeProjection(observation.value)
                elseif key == "knowledgeRaw" then
                    expected.last.value = rawProjection(observation.value)
                elseif key == "tool" or key == "accessory1" or key == "accessory2" or key:match("^slot%d+$") then
                    -- Only successful typed gear subunits have saved values.
                    for _, unit in ipairs({ "itemExpansion", "toolStat" }) do
                        local value = expected.last.value[unit]
                        if value and value.value == nil then
                            expected.last.value[unit] = nil
                        end
                    end
                end
            end
            lu.assertEquals(after.fields[key], expected, "complete compact/time projection " .. key)
            lu.assertNotIs(after.fields[key], before.fields[key], "detached field")
        end
        after.identity.name, who.name = "caller mutation", "caller mutation"
        after.fields.knowledgeRaw.last.value.tabs[1].name = "caller raw mutation"
        local firstTree
        for key, field in pairs(after.fields) do
            if key:match("^tree:") then
                firstTree = key
                field.last.value.paths[1].children[1] = 999999
                break
            end
        end
        local again, character = f.S.Active(h, p[1].guid, p[2].skillLineID)
        lu.assertNotNil(again, "returned identity isolation")
        lu.assertEquals(again.identity, p[2], "returned identity isolation")
        lu.assertEquals(character.name, p[1].name, "returned character isolation")
        lu.assertEquals(
            again.fields.knowledgeRaw.last.value,
            rawProjection(p[3].knowledgeRaw.value),
            "returned raw isolation"
        )
        lu.assertEquals(
            again.fields[firstTree].last.value,
            treeProjection(p[3][firstTree].value),
            "returned tree isolation"
        )
    end
    local rows = build(f, h)
    lu.assertEquals(#rows, 8)
    local seen = {}
    for _, row in ipairs(rows) do
        lu.assertFalse(seen[row.id] == true)
        seen[row.id] = true
        lu.assertEquals(#row.trees, 4)
        for _, tree in ipairs(row.trees) do
            local text = table.concat(tree.tooltip, "\n")
            lu.assertNotNil(text:find("not retained", 1, true), "compact tooltip distinction")
            lu.assertNil(text:find("unlock token ?", 1, true), "no fabricated unlock token")
        end
    end
    input()
end

function T.test_eight_pack_semantic_migration()
    migration()
end

-- Six independent recipe rows: a/b/z × Alchemy/Inscription. Permutations below
-- are authored, not sorted using V.Build, V.Row, or a translated runtime comparator.
local all = { "a2906", "a2913", "b2906", "b2913", "z2906", "z2913" }
local known = { "a2906", "a2913", "z2906", "z2913", "b2906", "b2913" }
local priority = { "a2906", "a2913", "z2913", "z2906", "b2906", "b2913" }
local skillUp = { "a2913", "z2913", "a2906", "z2906", "b2906", "b2913" }
local skillDown = { "a2906", "z2906", "a2913", "z2913", "b2906", "b2913" }
local professionUp = { "a2906", "b2906", "z2906", "a2913", "b2913", "z2913" }
local professionDown = { "a2913", "b2913", "z2913", "a2906", "b2906", "z2906" }
local nameDown = { "b2906", "b2913", "a2906", "a2913", "z2906", "z2913" }
local moxieDown = { "a2906", "a2913", "z2906", "z2913", "b2906", "b2913" }
local moxieUp = { "z2906", "z2913", "a2906", "a2913", "b2906", "b2913" }

-- Independent presentation oracle for the six input rows. No row/build result
-- supplies expected names, keys, cells, sort values or warning priorities.
local guidRows = {
    a2906 = {
        guid = "a-other",
        name = "Same",
        realm = "Other",
        profession = "Alchemy",
        skill = 100,
        moxie = 601,
        priority = 2,
    },
    a2913 = {
        guid = "a-other",
        name = "Same",
        realm = "Other",
        profession = "Inscription",
        skill = 20,
        moxie = 601,
        priority = 2,
    },
    b2906 = { guid = "b-other", name = "Éléonore", realm = "Test", profession = "Alchemy", priority = 4 },
    b2913 = { guid = "b-other", name = "Éléonore", realm = "Test", profession = "Inscription", priority = 4 },
    z2906 = {
        guid = "z-current",
        name = "Same",
        realm = "Test",
        profession = "Alchemy",
        skill = 100,
        moxie = 0,
        priority = 3,
    },
    z2913 = {
        guid = "z-current",
        name = "Same",
        realm = "Test",
        profession = "Inscription",
        skill = 20,
        moxie = 0,
        priority = 2,
    },
}

local function guidModel(ns, hooks, domain)
    local f = fixture(ns, hooks)
    local C, db = f.C, f.C.Open(nil)
    for _, guid in ipairs({ "a-other", "b-other", "z-current" }) do
        for _, id in ipairs({ 2913, 2906 }) do
            local who = {
                guid = guid,
                name = guid == "b-other" and "Éléonore" or "Same",
                realm = guid == "a-other" and "Other" or "Test",
            }
            local ident = F.Identity()
            ident.skillLineID = id
            if id == 2906 then
                ident.profession, ident.name = 4, "Alchemy"
            end
            local obs = {}
            if guid ~= "b-other" then
                obs.skill = C.Observation(
                    "observed",
                    { skillLevel = id == 2913 and 20 or 100, maxSkillLevel = 100, skillModifier = 0 },
                    10,
                    "U13"
                )
                obs.moxie =
                    C.Observation("observed", { id = 3261, quantity = guid == "z-current" and 0 or 601 }, 10, "U13")
            end
            assert(C.Apply(db, who, ident, obs, 10, "fixture"))
            assert(C.Archive(db, guid, id, 20, "U13"))
            assert(C.Apply(db, who, ident, obs, 30, "fixture"))
        end
    end
    local h, root = opened(f, db)
    local unchanged = F.Unchanged(lu, { db, root })
    local recipes = {
        { {}, priority },
        { { sort = "moxie" }, moxieDown },
        { { sort = "concentration" }, all },
        { { sort = "enchant" }, all },
        { { sort = "progression" }, skillUp },
        { { attention = "Moxie" }, { "a2906", "a2913" } },
        { { attention = "Progression" }, { "a2913", "z2913" } },
        { { professionFamily = 4 }, { "a2906", "z2906", "b2906" } },
        { { character = "Other" }, { "a2906", "a2913" } },
        { { character = "no match" }, {} },
    }
    local ascending = { known, all, professionUp, skillUp, all, all, all, all, all, all, moxieUp, all, all, all }
    local descending = {
        nameDown,
        { "b2906", "b2913", "z2906", "z2913", "a2906", "a2913" },
        professionDown,
        skillDown,
        all,
        all,
        all,
        all,
        all,
        all,
        moxieDown,
        all,
        all,
        all,
    }
    for column = 1, 14 do
        recipes[#recipes + 1] = { { sortColumn = column, sortDescending = false }, ascending[column] }
        recipes[#recipes + 1] = { { sortColumn = column, sortDescending = true }, descending[column] }
    end
    -- UTF byte-string matching and exact GUID filters supplement the original ten.
    recipes[#recipes + 1] = { { character = "Élé" }, { "b2906", "b2913" } }
    recipes[#recipes + 1] = { { character = "z-current" }, { "z2913", "z2906" } }
    local function check(opts, permutation, current)
        local expected = {}
        if current then
            for _, key in ipairs(permutation) do
                if key:sub(1, 1) == "z" then
                    expected[#expected + 1] = key
                end
            end
        end
        for _, key in ipairs(permutation) do
            if not current or key:sub(1, 1) ~= "z" then
                expected[#expected + 1] = key
            end
        end
        local rows = build(f, h, opts)
        lu.assertEquals(#rows, #expected, "GUID filter membership")
        -- Parity is supplementary, never expected ordering or flag attribution.
        local parity = call(f, "legacyBuild", f.V, "Build", db, {}, opts, 400)
        lu.assertEquals(#parity, #expected)
        for n, row in ipairs(rows) do
            lu.assertEquals(
                row.guid:sub(1, 1) .. row.id,
                expected[n],
                "independent GUID permutation "
                    .. tostring(opts.sort or opts.sortColumn or opts.character or opts.attention)
            )
            local expectedFlag = current and expected[n]:sub(1, 1) == "z" and true or nil
            local want = guidRows[expected[n]]
            local generation = opts.archived and 1 or 2
            local key = want.guid .. ":" .. expected[n]:sub(2) .. ":" .. generation
            local cells = {
                want.name,
                want.realm,
                want.profession,
                want.skill and want.skill .. "/100" or "?",
                "?",
                "?",
                "?",
                "?",
                "?",
                "?",
                want.moxie ~= nil and tostring(want.moxie) or "?",
                "?",
                "?",
                "6m",
            }
            local sortValues = {
                [1] = want.name == "Same" and "same" or "Éléonore",
                [2] = want.realm == "Other" and "other" or "test",
                [3] = want.profession == "Alchemy" and "alchemy" or "inscription",
                [4] = want.skill,
                [11] = want.moxie,
                [14] = opts.archived and 10 or 30,
            }
            local expectedPriority = opts.archived and (want.skill and 3 or 4) or want.priority
            lu.assertEquals(row.name, want.name, "schema2 GUID row name")
            lu.assertEquals(parity[n].name, want.name, "legacy GUID row name")
            lu.assertEquals(row.isCurrentCharacter, expectedFlag, "GUID grouping flag")
            lu.assertEquals(parity[n].isCurrentCharacter, expectedFlag, "legacy GUID grouping flag")
            lu.assertEquals(row.generation, generation)
            lu.assertEquals(row.archived, opts.archived)
            lu.assertEquals(row.key, key, "schema2 GUID row key")
            lu.assertEquals(parity[n].key, key, "legacy GUID row key")
            lu.assertEquals(row.cells, cells, "schema2 GUID cells")
            lu.assertEquals(parity[n].cells, cells, "legacy GUID cells")
            lu.assertEquals(row.sortValues, sortValues, "schema2 GUID sort values")
            lu.assertEquals(parity[n].sortValues, sortValues, "legacy GUID sort values")
            lu.assertEquals(row.priority, expectedPriority, "schema2 GUID priority")
            lu.assertEquals(parity[n].priority, expectedPriority, "legacy GUID priority")
        end
        unchanged()
    end
    for _, archived in ipairs({ false, true }) do
        for index, recipe in ipairs(recipes) do
            if domain == nil or index == domain then
                local opts, permutation = H.Copy(recipe[1]), recipe[2]
                opts.archived = archived
                if archived then
                    if index == 1 or index == 8 or index == 9 then
                        permutation = index == 1 and known or recipe[2]
                    elseif index == 6 or index == 7 then
                        permutation = {}
                    elseif index == #recipes then
                        permutation = { "z2906", "z2913" }
                    end
                end
                check(opts, permutation, false)
                opts.currentPlayerGUID = "z-current"
                check(opts, permutation, true)
            end
        end
        if domain == nil then
            for _, bad in ipairs({ false, 7, "", "z-current\n", string.rep("x", 129), "unknown" }) do
                check({ archived = archived, currentPlayerGUID = bad }, archived and known or priority, false)
            end
        end
    end
    unchanged()
end

function T.test_guid_model_all_recipes_and_headings()
    guidModel()
end

local function cancellation(ns, hooks)
    local f = fixture(ns, hooks)
    local raw = seed(f)
    local unchanged = F.Unchanged(lu, raw)
    local j = call(f, "cancelOpen", f.S, "NewOpenJob", raw)
    lu.assertEquals(j.status, "running")
    j:Step()
    lu.assertNil(j.result, "no partial migration publication")
    lu.assertNil(j.savedRoot, "no partial saved root")
    j:Cancel()
    lu.assertEquals(j.status, "cancelled")
    lu.assertNil(j.result)
    lu.assertNil(j.savedRoot)
    local steps = j.steps
    j:Step()
    lu.assertEquals(j.status, "cancelled")
    lu.assertEquals(j.steps, steps, "cancelled Step inert")
    lu.assertNil(j.result)
    lu.assertNil(j.savedRoot)
    unchanged()
end

function T.test_cancel_after_step_without_publication()
    cancellation()
end

function T.test_legacy_extensions_and_malformed_roots()
    local f = fixture()
    local raw, packs = seed(f)
    local guid, id = packs[1][1].guid, packs[1][2].skillLineID
    for location = 1, 6 do
        local db = H.Copy(raw)
        local c = db.characters[guid]
        local p = c.professions[id]
        local g = p.active
        local targets = { db, c, p, g, g.fields.unspent, g.fields.unspent.attempt }
        local target = targets[location]
        target.extra = ({ {}, false, 0, "extension", true, 1 })[location]
        lu.assertIs(f.C.Open(db), db, "legacy extension positive control")
        local unchanged = F.Unchanged(lu, db)
        local j = finish(f.S.NewOpenJob(db))
        lu.assertEquals(j.status, "failed", "structural extension " .. location)
        lu.assertNil(j.result)
        lu.assertNil(j.savedRoot)
        unchanged()
    end
    for _, rawRoot in ipairs({ { schema = 1, characters = { bad = {} } }, { schema = 999 } }) do
        local unchanged = F.Unchanged(lu, rawRoot)
        local j = finish(f.S.NewOpenJob(rawRoot))
        lu.assertEquals(j.status, "failed")
        lu.assertNil(j.result)
        lu.assertNil(j.savedRoot)
        unchanged()
    end
end

local function atomic(ns, hooks)
    local f = fixture(ns, hooks)
    local legacy, packs = seed(f)
    local h, root = opened(f, legacy)
    local p = packs[1]
    local guid, id = p[1].guid, p[2].skillLineID
    apply(f, h, p, "unaffected")
    lu.assertEquals(count(root.catalogs), 32)
    local original = root.characters[guid].professions[id].active
    local other = root.characters.unaffected.professions[id].active
    local token, revision = f.S.Token(h, guid, id), f.S.Revision(h)
    local otherToken = f.S.Token(h, "unaffected", id)
    local unaffected = {}
    for key, character in pairs(root.characters) do
        if key ~= guid then
            unaffected[key] = character
        end
    end
    local otherGraphs = F.Unchanged(lu, unaffected)
    local unchanged = H.Unchanged(lu, root, "failed write graph")
    f.h, f.root, f.guid, f.id = h, root, guid, id
    local invalid = { unspent = f.C.Observation("observed", -1, 200, "bad") }
    local inputs = H.Unchanged(lu, { p, invalid }, "caller inputs")
    lu.assertNil(call(f, "reject", f.S, "Apply", h, p[1], p[2], invalid, 200, "fixture"), "failed write refusal")
    lu.assertIs(f.S.Token(h, guid, id), token, "failed write token")
    lu.assertEquals(f.S.Revision(h), revision, "failed write revision")
    unchanged()
    inputs()
    local g = apply(f, h, p, nil, { unspent = f.C.Observation("unknown", nil, 201, "failure") }, 201)
    lu.assertEquals(g.fields.unspent.last.observedAt, 100, "failed attempt retains time")
    lu.assertEquals(g.fields.unspent.last.value, 0, "failed attempt retains zero")
    lu.assertEquals(g.fields.unspent.attempt.status, "unknown")
    lu.assertEquals(g.fields.unspent.attempt.attemptedAt, 201)
    lu.assertNotIs(f.S.Token(h, guid, id), token)
    lu.assertEquals(f.S.Revision(h), revision + 1, "shared revision advances once")
    lu.assertIs(f.S.Token(h, "unaffected", id), otherToken, "unaffected token")
    lu.assertIs(root.characters.unaffected.professions[id].active, other, "unaffected generation identity")
    lu.assertNil(root.characters[guid].professions[id].archives[1])
    lu.assertNotIs(root.characters[guid].professions[id].active, original, "affected generation replaced")
    local v = {
        slot = 20,
        role = "tool",
        exists = true,
        metadataReady = true,
        itemID = 9,
        link = "item:9::0",
        rank = 5,
        rarity = 4,
        stats = { ITEM_MOD_MULTICRAFT_SHORT = 5 },
        enchant = { status = "observed", present = false, id = 0 },
    }
    local obs = { tool = f.C.Observation("observed", v, 210, "gear") }
    f.observations = obs
    apply(f, h, p, nil, obs, 210)
    obs.tool.value.rank = 1
    obs.tool.value.stats.ITEM_MOD_MULTICRAFT_SHORT = 99
    local read = f.S.Active(h, guid, id)
    lu.assertNotNil(read, "input gear ownership")
    lu.assertEquals(read.fields.tool.last.value.rank, 5, "input gear ownership")
    lu.assertEquals(read.fields.tool.last.value.stats.ITEM_MOD_MULTICRAFT_SHORT, 5, "nested input ownership")
    local partial = { slot = 20, role = "tool", exists = true, metadataReady = false, itemID = 9, link = "item:9::0" }
    g = apply(f, h, p, nil, { tool = f.C.Observation("unknown", partial, 220, "gear") }, 220)
    lu.assertEquals(g.fields.tool.last.observedAt, 210)
    lu.assertEquals(g.fields.tool.last.value.rank, 5, "same-instance metadata retained")
    partial.itemID, partial.link = 10, "item:10::0"
    g = apply(f, h, p, nil, { tool = f.C.Observation("unknown", partial, 230, "gear") }, 230)
    lu.assertEquals(g.fields.tool.last.observedAt, 230)
    lu.assertNil(g.fields.tool.last.value.rank, "changed-instance metadata cleared")
    lu.assertNil(g.fields.tool.last.value.stats)
    lu.assertEquals(g.fields.tool.attempt.status, "unknown")
    for key, character in pairs(unaffected) do
        lu.assertIs(root.characters[key], character, "all unaffected character bindings")
    end
    otherGraphs()
end

function T.test_atomic_writes_revisions_and_equipment_ownership()
    atomic()
end

local function catalogues(ns, hooks)
    local f = fixture(ns, hooks)
    local _, packs = seed(f)
    local p = packs[1]
    local h, root = f.S.New()
    apply(f, h, p, "catalogue-A")
    lu.assertEquals(count(root.catalogs), 4)
    local function freezeCatalogs(marker)
        local bindings, checks = {}, {}
        for id, cat in pairs(root.catalogs) do
            bindings[id] = cat
            checks[#checks + 1] = H.Unchanged(lu, cat, marker)
        end
        return function()
            for id, cat in pairs(bindings) do
                lu.assertIs(root.catalogs[id], cat, marker .. " binding")
            end
            for _, check in ipairs(checks) do
                check()
            end
        end
    end
    local unchanged = freezeCatalogs("old catalogue immutability")
    apply(f, h, p, "catalogue-B")
    lu.assertEquals(count(root.catalogs), 4, "catalogue reuse")
    unchanged()
    local prior = f.S.Active(h, "catalogue-A", p[2].skillLineID)
    local priorUnchanged = F.Unchanged(lu, prior)
    local first
    local changed = H.Copy(p[3])
    for key, o in pairs(changed) do
        if key:match("^tree:") then
            first = key
            o.value.name = o.value.name .. " revision"
            break
        end
    end
    f.root = root
    -- Existing catalogues remain reference-identical as well as content-identical.
    call(
        f,
        "catalogueWrite",
        f.S,
        "Apply",
        h,
        { guid = "catalogue-A", name = p[1].name, realm = p[1].realm },
        p[2],
        changed,
        200,
        p[5]
    )
    lu.assertEquals(count(root.catalogs), 5, "label revision catalogue")
    unchanged()
    local newer = H.Copy(p[3])
    newer.environment.value.locale = "zzZZ"
    apply(f, h, p, "catalogue-A", newer, 300, "different build")
    lu.assertEquals(count(root.catalogs), 9, "build/locale catalogue scope")
    unchanged()
    local rawOnly = {
        knowledgeRaw = H.Copy(p[3].knowledgeRaw),
        environment = f.C.Observation("observed", { version = "new", locale = "xxXX" }, 400, "env"),
    }
    rawOnly.knowledgeRaw.attemptedAt = 400
    local g = apply(f, h, p, "catalogue-A", rawOnly, 400, "new raw build")
    lu.assertEquals(g.fields[first].last.observedAt, 100, "independent old tree time")
    lu.assertEquals(g.fields.knowledgeRaw.last.observedAt, 400, "independent new raw time")
    lu.assertEquals(prior.fields[first].last.observedAt, 100)
    local topology, swapped = H.Copy(p[3]), false
    for key, o in pairs(topology) do
        if key:match("^tree:") and not swapped then
            for _, path in ipairs(o.value.paths) do
                if #path.children >= 2 then
                    path.children[1], path.children[2] = path.children[2], path.children[1]
                    swapped = true
                    break
                end
            end
        end
    end
    lu.assertTrue(swapped)
    local before = count(root.catalogs)
    local immutable = freezeCatalogs("topology old catalogue")
    apply(f, h, p, "catalogue-A", topology, 500)
    lu.assertEquals(count(root.catalogs), before + 1, "child order catalogue revision")
    immutable()
    unchanged()
    priorUnchanged()
    local reloaded = opened(f, root)
    lu.assertEquals(
        f.S.Active(reloaded, "catalogue-A", p[2].skillLineID),
        f.S.Active(h, "catalogue-A", p[2].skillLineID)
    )
end

function T.test_catalogue_scope_topology_times_and_immutability()
    catalogues()
end

local corruptions = {
    {
        "negative unspent",
        function(_, g)
            g.fields.unspent.last.value = -1
        end,
    },
    {
        "identity family",
        function(_, g)
            g.identity.profession = 1
        end,
    },
    {
        "generation zero",
        function(_, g)
            g.generation = 0
        end,
    },
    {
        "field extension",
        function(_, g)
            g.fields.unspent.extra = true
        end,
    },
    {
        "last generation",
        function(_, g)
            g.fields.unspent.last.generation = 2
        end,
    },
    {
        "missing catalogue",
        function(_, _, t)
            t.catalog = 99999
        end,
    },
    {
        "purchased total",
        function(_, _, t)
            t.purchased = t.purchased + 1
        end,
    },
    {
        "missing point",
        function(_, _, t)
            t.points[next(t.points)] = nil
        end,
    },
    {
        "negative point",
        function(_, _, t)
            t.points[next(t.points)] = -1
        end,
    },
    {
        "unknown point",
        function(_, _, t)
            t.points[999999] = 0
        end,
    },
    {
        "lock type",
        function(_, _, t)
            t.locked[next(t.locked)] = "false"
        end,
    },
    {
        "missing available",
        function(_, _, t)
            t.available[next(t.available)] = nil
        end,
    },
    {
        "currency policy",
        function(_, _, t)
            t.accountingEvidence.currencyID = 1
        end,
    },
    {
        "source policy",
        function(_, _, t)
            t.accountingEvidence.sourcePin = "wrong"
        end,
    },
    {
        "nonfinite evidence",
        function(_, _, t)
            t.accountingEvidence.quantity = 0 / 0
        end,
    },
    {
        "catalogue build",
        function(r, _, t)
            r.catalogs[t.catalog].build = "wrong"
        end,
    },
    {
        "topology cycle",
        function(r, _, t)
            r.catalogs[t.catalog].definition.paths[1].children = { r.catalogs[t.catalog].definition.root }
        end,
    },
    {
        "negative capacity",
        function(r, _, t)
            r.catalogs[t.catalog].definition.paths[1].capacity = -1
        end,
    },
    {
        "unsafe label",
        function(r, _, t)
            r.catalogs[t.catalog].definition.paths[1].name = "bad|label"
        end,
    },
    {
        "path extension",
        function(r, _, t)
            r.catalogs[t.catalog].definition.paths[1].extra = {}
        end,
    },
    {
        "attempt string 4097",
        function(_, g)
            g.fields.unspent.attempt.source = string.rep("x", 4097)
        end,
    },
    {
        "value string 4097",
        function(_, g)
            g.fields.skill.last.value.extra = string.rep("x", 4097)
        end,
    },
    {
        "depth 21 links",
        function(_, g)
            g.fields.skill.last.value.extra = {}
            local t = g.fields.skill.last.value.extra
            for _ = 1, 21 do
                t[1] = {}
                t = t[1]
            end
        end,
    },
    {
        "50000 added values",
        function(_, g)
            g.fields.skill.last.value.extra = {}
            for i = 1, 50000 do
                g.fields.skill.last.value.extra[i] = 0
            end
        end,
    },
    {
        "ancestor cycle",
        function(_, g)
            g.fields.skill.last.value.extra = g
        end,
    },
    {
        "metatable",
        function(_, g)
            setmetatable(g, {})
        end,
    },
    {
        "attempt alias",
        function(_, g)
            g.fields.unspent.attempt = g.fields.skill.attempt
        end,
    },
    {
        "character alias",
        function(r, _, _, guid)
            r.characters.alias = r.characters[guid]
        end,
    },
    {
        "catalogue counter",
        function(r)
            r.nextCatalog = 1
        end,
    },
    {
        "root extension",
        function(r)
            r.extra = {}
        end,
    },
}

local function corruptReload(ns, hooks, mode)
    local f = fixture(ns, hooks)
    local _, packs = seed(f)
    local h, root = f.S.New()
    apply(f, h, packs[1])
    f.cleanRoot = root
    local guid, id = packs[1][1].guid, packs[1][2].skillLineID
    -- A real reload positive control precedes every corruption (also in fault runs).
    opened(f, root)
    local r = H.Copy(root)
    local g = r.characters[guid].professions[id].active
    local tree
    for key, field in pairs(g.fields) do
        if key:match("^tree:") then
            tree = field.last.value
            break
        end
    end
    corruptions[mode][2](r, g, tree, guid)
    local unchanged = F.Unchanged(lu, r)
    local j = finish(call(f, "corruptOpen", f.S, "NewOpenJob", r))
    lu.assertEquals(j.status, "failed", "reload corruption refusal " .. corruptions[mode][1])
    lu.assertNil(j.result)
    lu.assertNil(j.savedRoot)
    lu.assertTrue(j.work.maxEdges <= 128 and j.work.maxUnits <= 1, "failed open work bounds")
    unchanged()
end

for n, mode in ipairs(corruptions) do
    local index = n
    T["test_reload_" .. mode[1]:gsub("%W", "_")] = function()
        corruptReload(nil, nil, index)
    end
end

function T.test_fault_sensitivity()
    local ns, hooks = H.PipelineNamespace(false), {}
    local function kill(id, worker, phase, fault, marker)
        H.Kill(lu, id, hooks, phase, fault, function()
            worker(ns, hooks)
        end, marker)
    end
    kill("partial migration", cancellation, "cancelOpen", function(_, original, ...)
        local j = original(...)
        local step = j.Step
        j.Step = function(self)
            step(self)
            self.result = {}
            return self
        end
        return j
    end, "no partial migration publication")
    kill("compact time drift", migration, "active", function(_, original, ...)
        local g, c = original(...)
        g.fields.unspent.last.observedAt = 999
        return g, c
    end, "complete compact/time projection")
    kill("compact tree drift", migration, "active", function(_, original, ...)
        local g, c = original(...)
        for key, field in pairs(g.fields) do
            if key:match("^tree:") then
                field.last.value.paths[1].capacity = -1
                break
            end
        end
        return g, c
    end, "complete compact/time projection")
    kill("returned identity alias", migration, "active", function(f, original, h, guid, id)
        local g, c = original(h, guid, id)
        g.identity = f.root.characters[guid].professions[id].active.identity
        return g, c
    end, "returned identity isolation")
    local function grouping(n, h)
        guidModel(n, h, 1)
    end
    local function filtering(n, h)
        guidModel(n, h, 9)
    end
    kill("GUID grouping lost", grouping, "build", function(_, original, h, sessions, opts, now)
        local changed = H.Copy(opts)
        changed.currentPlayerGUID = nil
        return original(h, sessions, changed, now)
    end, "independent GUID permutation")
    kill("GUID filter lost", filtering, "build", function(_, original, h, sessions, opts, now)
        local changed = H.Copy(opts)
        changed.character = nil
        return original(h, sessions, changed, now)
    end, "GUID filter membership")
    for _, grouped in ipairs({ false, true }) do
        local variant = grouped
        kill(
            "legacy GUID name only " .. tostring(variant),
            grouping,
            "legacyBuild",
            function(_, original, db, sessions, opts, now)
                local rows = original(db, sessions, opts, now)
                if (opts.currentPlayerGUID == "z-current") == variant then
                    -- Post-delegate name-only drift leaves keys, cells, sort keys,
                    -- priorities, grouping flags and row order genuinely unchanged.
                    rows[1].name = "Wrong legacy name"
                end
                return rows
            end,
            "legacy GUID row name"
        )
        kill(
            "legacy GUID flag only " .. tostring(variant),
            grouping,
            "legacyBuild",
            function(_, original, db, sessions, opts, now)
                local rows = original(db, sessions, opts, now)
                if (opts.currentPlayerGUID == "z-current") == variant then
                    for _, row in ipairs(rows) do
                        if row.guid == "z-current" then
                            -- Keep the genuine row order, cells and all other content.
                            row.isCurrentCharacter = not variant and true or nil
                        end
                    end
                end
                return rows
            end,
            "legacy GUID grouping flag"
        )
    end
    for _, field in ipairs({ "cells", "priority" }) do
        local variant = field
        kill(
            "shared grouped GUID " .. variant,
            grouping,
            "groupedContent",
            function(f, original, db, sessions, opts, now)
                local result = original(db, sessions, opts, now)
                local rows = result
                if f.S.IsHandle(db) then
                    -- Finish the genuine incremental delegate before changing its
                    -- output; the legacy delegate receives the identical mutation.
                    finish(result)
                    rows = result.rows
                end
                if opts.currentPlayerGUID == "z-current" then
                    if variant == "cells" then
                        rows[1].cells[1] = "Shared grouped drift"
                    else
                        rows[1].priority = 0
                    end
                end
                return result
            end,
            "schema2 GUID " .. variant
        )
    end
    kill(
        "reload accepts corruption",
        function(n, h)
            corruptReload(n, h, 1)
        end,
        "corruptOpen",
        function(f, original)
            -- A validation-bypass fault substitutes the genuine clean saved graph,
            -- not a fabricated success job/handle or changed expected rejection.
            return original(f.cleanRoot)
        end,
        "reload corruption refusal"
    )
    kill("failed write mutates", atomic, "reject", function(f, original, ...)
        local g, why = original(...)
        f.root.characters[f.guid].name = "changed"
        return g, why
    end, "failed write graph")
    kill("failed write changes token", atomic, "reject", function(f, original, ...)
        local g, why = original(...)
        local p = f.root.characters[f.guid].professions[f.id].active
        local c = f.root.characters[f.guid]
        original(f.h, { guid = f.guid, name = c.name, realm = c.realm }, p.identity, {}, 250, "fixture")
        return g, why
    end, "failed write token")
    kill("input gear alias", atomic, "apply", function(f, original, h, who, id, obs, at, version)
        local g, why = original(h, who, id, obs, at, version)
        if obs == f.observations then
            f.root.characters[who.guid].professions[id.skillLineID].active.fields.tool.last.value = obs.tool.value
        end
        return g, why
    end, "input gear ownership")
    kill("old catalogue mutation", catalogues, "catalogueWrite", function(f, original, ...)
        local g, why = original(...)
        local _, cat = next(f.root.catalogs)
        cat.definition.name = "mutated old catalogue"
        return g, why
    end, "old catalogue immutability")
end

return T
