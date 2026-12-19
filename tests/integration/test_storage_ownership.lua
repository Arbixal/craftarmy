local lu = ...
local F = assert(loadfile("tests/fixtures/core_validation.lua"))()
local H = assert(loadfile("tests/fixtures/cooking_enchant.lua"))()
local T = {}

local function tree(id, path)
    return {
        id = id,
        name = "Numeric tree",
        root = path,
        paths = {
            {
                id = path,
                purchased = 0,
                capacity = 10,
                children = {},
                childrenComplete = true,
                unlockEntryID = 100,
                unlock = { maxRanks = 0 },
                costRule = "verified-unit-spend",
                costEvidence = "synthetic exact rule",
                node = { ranksPurchased = 0, currentRank = 0, ranksIncreased = 0, maxRanks = 10 },
            },
        },
        complete = true,
        purchased = 0,
        capacity = 10,
        coverage = { discovered = 1, captured = 1, limit = false },
    }
end

local function details()
    return {
        version = 1,
        skillLineID = 2913,
        configID = 1001,
        sourceScanAt = 100,
        trees = {
            {
                id = 1124,
                name = "Calm Hands",
                root = 106280,
                purchased = 10,
                capacity = 10,
                paths = {
                    {
                        id = 106280,
                        name = "Calm Hands",
                        purchased = 10,
                        capacity = 10,
                        locked = false,
                        description = "Improve Inscription efficiency.\nOne point at a time.",
                        perks = {
                            {
                                id = 106276,
                                rank = 0,
                                state = 2,
                                isMajorPerk = true,
                                description = "Learn a treatise.\n\nChoose a sub-specialization.",
                            },
                        },
                    },
                },
            },
        },
    }
end

-- Authored independently of the input and of Storage's projection. In particular,
-- scan time is not the envelope's observation time, and rank zero is not absent.
local expectedDetails = {
    status = "observed",
    observedAt = 200,
    build = "fixture",
    generation = 1,
    value = {
        version = 1,
        skillLineID = 2913,
        configID = 1001,
        sourceScanAt = 100,
        trees = {
            {
                id = 1124,
                name = "Calm Hands",
                root = 106280,
                purchased = 10,
                capacity = 10,
                paths = {
                    {
                        id = 106280,
                        name = "Calm Hands",
                        purchased = 10,
                        capacity = 10,
                        locked = false,
                        description = "Improve Inscription efficiency.\nOne point at a time.",
                        perks = {
                            {
                                id = 106276,
                                rank = 0,
                                state = 2,
                                isMajorPerk = true,
                                description = "Learn a treatise.\n\nChoose a sub-specialization.",
                            },
                        },
                    },
                },
            },
        },
    },
}

local function expectedTree(id, path)
    return {
        id = id,
        name = "Numeric tree",
        root = path,
        purchased = 0,
        capacity = 10,
        complete = true,
        compactSnapshot = true,
        coverage = { discovered = 1, captured = 1, limit = false },
        paths = { { id = path, capacity = 10, purchased = 0, children = {}, childrenComplete = true } },
    }
end

-- Faults are installed only around the named public call, never fixture setup.
-- Both the incoming API binding and the saved corruption edge survive assertions.
local function invoke(f, hooks, phase, key, ...)
    local original, args = f.S[key], { ... }
    local fault = hooks[phase]
    if fault then
        f.S[key] = function(...)
            return fault(f, original, ...)
        end
    end
    local ok, result = pcall(function()
        return f.S[key](unpack(args))
    end)
    f.S[key] = original
    if not ok then
        error(result, 0)
    end
    return result
end

local function owner(suffix)
    local who = F.Character()
    who.guid, who.name = who.guid .. suffix, "Fixture" .. suffix
    return who
end

local function scenario(ns, mode, hooks)
    hooks = hooks or {}
    local S, C = ns.Storage, ns.Core
    local h, root = S.New()
    local f = { S = S, h = h, root = root }
    local originalOwner, reused, pending = owner("Original"), owner("Reused"), owner("Pending")
    local identity = F.Identity()
    local obs = {
        ["tree:11"] = C.Observation("observed", tree(11, 111), 200, "fixture"),
        ["tree:12"] = C.Observation("observed", tree(12, 121), 200, "fixture"),
    }
    local isDetails = mode:find("details", 1, true) ~= nil
    if isDetails then
        obs.professionDetails = C.Observation("observed", details(), 200, "fixture")
    end
    f.pending, f.identity, f.obs = pending, identity, obs
    lu.assertNotNil(S.Apply(h, originalOwner, identity, obs, 200, "fixture"), "seed")
    local fields = root.characters[originalOwner.guid].professions[2913].active.fields
    local first = fields["tree:11"].last.value.catalog
    local second = fields["tree:12"].last.value.catalog
    local target = isDetails and fields.professionDetails.last.value.catalog or first
    f.unrelated = root.catalogs[second]
    local catalogs, nextCatalog = {}, root.nextCatalog
    for _, id in ipairs(isDetails and { first, second, target } or { first, second }) do
        catalogs[id] = root.catalogs[id]
    end
    lu.assertEquals(catalogs[first].identity, catalogs[second].identity, "equal authored identities")
    lu.assertNotIs(catalogs[first].identity, catalogs[second].identity, "separately owned identities")

    local function readable(who)
        local g = invoke(f, hooks, "readable", "Active", h, who.guid, 2913)
        lu.assertNotNil(g, "readable reuse")
        lu.assertEquals(g.fields["tree:11"].last.value, expectedTree(11, 111), "numeric content")
        lu.assertEquals(g.fields["tree:12"].last.value, expectedTree(12, 121), "numeric content")
        if isDetails then
            lu.assertEquals(g.fields.professionDetails.last, expectedDetails, "complete Details content")
        end
    end
    local function reuse(who)
        lu.assertNotNil(invoke(f, hooks, "reuse", "Apply", h, who, identity, obs, 200, "fixture"), "genuine reuse")
        lu.assertEquals(root.nextCatalog, nextCatalog, "reuse counter")
        local saved = root.characters[who.guid].professions[2913].active.fields
        lu.assertEquals(saved["tree:11"].last.value.catalog, first, "reuse tree reference")
        lu.assertEquals(saved["tree:12"].last.value.catalog, second, "reuse tree reference")
        if isDetails then
            lu.assertEquals(saved.professionDetails.last.value.catalog, target, "reuse Details reference")
        end
        for id, cat in pairs(catalogs) do
            lu.assertIs(root.catalogs[id], cat, "reuse catalogue binding")
        end
        readable(who)
    end
    reuse(reused)

    local parent, key = root.catalogs, target
    if mode == "tree alias" or mode == "details alias" then
        parent, key = root.catalogs[target], "identity"
    elseif mode == "details clone" then
        parent, key = root.catalogs[target], "definition"
    end
    local old = parent[key]
    local injected = (mode == "tree alias" or mode == "details alias") and root.catalogs[second].identity or H.Copy(old)
    lu.assertEquals(injected, old, "corruption preserves content")
    lu.assertNotIs(injected, old, "corruption changes ownership edge")
    parent[key] = injected
    f.parent, f.key, f.old, f.injected = parent, key, old, injected
    local ok, why = pcall(function()
        -- Snapshot AFTER injection: rejection must not even repair the corruption.
        local token = S.Token(h, originalOwner.guid, 2913)
        local pendingToken = S.Token(h, pending.guid, 2913)
        local revision = S.Revision(h)
        local unchanged = H.Unchanged(lu, root, "rejected root")
        local inputs = H.Unchanged(lu, { originalOwner, reused, pending, identity, obs }, "caller inputs")
        local function unchangedState()
            lu.assertNil(root.characters[pending.guid], "pending owner absent")
            lu.assertEquals(root.nextCatalog, nextCatalog, "rejected counter")
            lu.assertEquals(invoke(f, hooks, "revision", "Revision", h), revision, "rejected revision")
            lu.assertIs(
                invoke(f, hooks, "originalToken", "Token", h, originalOwner.guid, 2913),
                token,
                "original token"
            )
            lu.assertIs(invoke(f, hooks, "pendingToken", "Token", h, pending.guid, 2913), pendingToken, "pending token")
            unchanged()
            inputs()
        end
        lu.assertNil(
            invoke(f, hooks, "reject", "Apply", h, pending, identity, obs, 200, "fixture"),
            "corrupt reuse rejected"
        )
        unchangedState()
        if isDetails then
            lu.assertNil(invoke(f, hooks, "touched", "Active", h, originalOwner.guid, 2913), "touched Details refused")
            unchangedState()
        end
    end)
    parent[key] = old
    lu.assertIs(parent[key], old, "exact corruption restoration")
    if not ok then
        error(why, 0)
    end
    -- Another distinct owner proves repair did not merely make reads appear healthy.
    reuse(owner("Restored"))
    readable(originalOwner)
end

local modes = { "tree replacement", "tree alias", "details replacement", "details alias", "details clone" }
for _, mode in ipairs(modes) do
    local variant = mode
    T["test_" .. mode:gsub(" ", "_")] = function()
        scenario(F.Namespace(true), variant)
    end
end

function T.test_fault_sensitivity()
    local ns, hooks = F.Namespace(true), {}
    local function kill(id, mode, phase, fault, marker)
        H.Kill(lu, id, hooks, phase, fault, function()
            scenario(ns, mode, hooks)
        end, marker)
    end
    for _, mode in ipairs(modes) do
        kill(mode .. " bypass", mode, "reject", function(f, original, ...)
            f.parent[f.key] = f.old
            local ok, result = pcall(original, ...)
            f.parent[f.key] = f.injected
            if not ok then
                error(result, 0)
            end
            return result
        end, "corrupt reuse rejected")
    end
    for _, mode in ipairs({ "tree replacement", "details replacement" }) do
        kill(mode .. " always reject", mode, "reuse", function()
            return nil
        end, "genuine reuse")
    end
    kill("pending insertion", "tree replacement", "reject", function(f, original, ...)
        local result = original(...)
        f.root.characters[f.pending.guid] = {}
        return result
    end, "pending owner absent")
    kill("counter advance", "tree replacement", "reject", function(f, original, ...)
        local result = original(...)
        f.root.nextCatalog = f.root.nextCatalog + 1
        return result
    end, "rejected counter")
    kill("unrelated nested mutation", "tree replacement", "reject", function(f, original, ...)
        local result = original(...)
        f.unrelated.definition.paths[1].capacity = 9
        return result
    end, "rejected root")
    kill("revision drift", "tree replacement", "revision", function(_, original, ...)
        return original(...) + 1
    end, "rejected revision")
    for _, phase in ipairs({ "originalToken", "pendingToken" }) do
        kill(phase .. " drift", "tree replacement", phase, function()
            return {}
        end, phase == "originalToken" and "original token" or "pending token")
    end
    kill("touched read accepted", "details clone", "touched", function(f, original, ...)
        f.parent[f.key] = f.old
        local ok, result = pcall(original, ...)
        f.parent[f.key] = f.injected
        if not ok then
            error(result, 0)
        end
        return result
    end, "touched Details refused")
    kill("Details description lost", "details replacement", "readable", function(_, original, ...)
        local g = original(...)
        g.fields.professionDetails.last.value.trees[1].paths[1].perks[1].description = "lossy"
        return g
    end, "complete Details content")
end

return T
