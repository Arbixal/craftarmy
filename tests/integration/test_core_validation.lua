local lu = ...
local F = assert(loadfile("tests/fixtures/core_validation.lua"))()
local T = {}
local K = assert(loadfile("tests/fixtures/cooking_enchant.lua"))()
local PRIVATE = "K6_PRIVATE_NATIVE_PAYLOAD"

local function nativeRefusal(C, env, counters, site)
    local db = { schema = 1, characters = {} }
    if site == "value" then
        db.sentinel = 987654321
    else
        db[987654321] = false
    end
    local verify = F.Unchanged(lu, db)
    F.Install(env, counters, function(n)
        if (site ~= "lower" and n == 987654321) or (site == "lower" and n == 0) then
            error(PRIVATE)
        end
        return F.IEEE(n)
    end)
    local opened, reason = C.Open(db)
    lu.assertNil(opened, "native Open refusal")
    lu.assertEquals(reason, "Invalid saved data; writes disabled (no reset).", "native Open sanitized reason")
    verify()
end

function T:testOpenNativeValueKeyAndLowerExceptionsAreSanitizedWithoutMutation()
    for _, site in ipairs({ "value", "key", "lower" }) do
        local C, env, counters = F.Isolated()
        nativeRefusal(C, env, counters, site)
    end
end

function T:testApplyAllThreeNativeStagesFalseAndThrowAreAtomic()
    for stage = 1, 3 do
        for _, throws in ipairs({ false, true }) do
            local C, env, counters = F.Isolated()
            local ch = { guid = "fixture", name = "Fixture", realm = "Test" }
            local id = { skillLineID = 2913, parentID = 773, profession = 13, expansionID = 11 }
            local observations = { unspent = C.Observation("observed", 4, 100, "fixture") }
            local db = { schema = 1, characters = {}, sentinel = 987654321 }
            local verify = F.Unchanged(lu, { db, ch, id, observations })
            local visits = 0
            F.Install(env, counters, function(n)
                if n == 987654321 then
                    visits = visits + 1
                    if visits == stage then
                        if throws then
                            error(PRIVATE)
                        end
                        return false
                    end
                end
                return F.IEEE(n)
            end)
            local applied, reason = C.Apply(db, ch, id, observations, 100, "test")
            lu.assertNil(applied)
            lu.assertEquals(
                reason,
                ({
                    "Invalid saved data; writes disabled (no reset).",
                    "Bounded saved data mirror unavailable; scan not applied",
                    "Assembled snapshot exceeds bounded saved data limits",
                })[stage]
            )
            lu.assertEquals(visits, stage)
            lu.assertNil(db.characters.fixture)
            lu.assertNil(reason:find(PRIVATE, 1, true))
            verify()
        end
    end
end

function T:testApplyMirrorKeyAndLowerThrowsAreAtomic()
    for _, lower in ipairs({ false, true }) do
        local C, env, counters = F.Isolated()
        local db = { schema = 1, characters = {}, [987654321] = false }
        local verify = F.Unchanged(lu, db)
        local visits, armed = 0, false
        F.Install(env, counters, function(n)
            if n == 987654321 then
                visits = visits + 1
                if visits == 2 then
                    if not lower then
                        error(PRIVATE)
                    end
                    armed = true
                end
            elseif n == 0 and armed then
                error(PRIVATE)
            end
            return F.IEEE(n)
        end)
        local applied, reason = C.Apply(
            db,
            { guid = "fixture", name = "Fixture", realm = "Test" },
            { skillLineID = 2913, parentID = 773, profession = 13, expansionID = 11 },
            {},
            100,
            "test"
        )
        lu.assertNil(applied)
        lu.assertEquals(reason, "Bounded saved data mirror unavailable; scan not applied")
        lu.assertEquals(visits, 2)
        lu.assertNil(next(db.characters))
        verify()
    end
end

local function inputs(C)
    return { guid = "fixture", name = "Fixture", realm = "Synthetic" }, {
        skillLineID = 2913,
        parentID = 773,
        profession = 13,
        expansionID = 11,
    }, {
        unspent = C.Observation("observed", 0, 10, "fixture"),
        slots = C.Observation("observed", { indices = { 20 }, complete = false }, 10, "fixture"),
    }
end

function T:testActualNonfiniteOpenAndApplyRejectionsDoNotMutate()
    for _, value in ipairs({ 0 / 0, math.huge, -math.huge }) do
        local C = F.Namespace().Core
        local copied, why = C.Copy(value)
        lu.assertNil(copied)
        lu.assertStrContains(why, "invalid/cyclic data")
        local db = { schema = 1, characters = {}, extra = value }
        local verify = F.Unchanged(lu, db)
        lu.assertNil(C.Open(db))
        verify()
        db = C.Open(nil)
        local ch, id = inputs(C)
        local observations = { unspent = C.Observation("observed", value, 20, "fixture") }
        verify = F.Unchanged(lu, { db, ch, id, observations })
        lu.assertNil(C.Apply(db, ch, id, observations, 20, "fixture"))
        verify()
    end
end

local function discardedCopy(C)
    local db = F.DB(C, { unspent = 0 })
    local verify = F.Unchanged(lu, db)
    local original = C.Copy
    F.WithCopy(C, function()
        error("discarded Copy must not be called", 0)
    end, function()
        lu.assertIs(C.Open(db), db)
        verify()
        db.extra = {}
        db.extra.loop = db.extra
        lu.assertNil(C.Open(db))
        db.extra = nil
        local p = db.characters[F.Character().guid].professions[2913]
        p.active.fields.unspent.last.value = false
        lu.assertNil(C.Open(db))
        p.active.fields.unspent.last.value = 0
        local archives = p.archives
        p.archives = { p.active }
        lu.assertNil(C.Open(db))
        p.archives = archives
        lu.assertIs(C.Open(db), db)
        verify()
    end)
    lu.assertIs(C.Copy, original)
    local ok = pcall(function()
        F.WithCopy(C, function()
            error("trap", 0)
        end, function()
            error("intentional finally exercise", 0)
        end)
    end)
    lu.assertFalse(ok)
    lu.assertIs(C.Copy, original)
    lu.assertIs(C.Open(db), db)
end

function T:testOpenUsesNoDiscardedCopyButRetainsGraphTypedAndArchiveGuards()
    discardedCopy(F.Namespace().Core)
end

function T:testOneAndSixFieldsNewAndExistingCharactersUseConstantOwnershipClones()
    for _, count in ipairs({ 1, 6 }) do
        for _, existing in ipairs({ false, true }) do
            local C = F.Namespace().Core
            local ch, id, values = F.Character(), F.Identity(), F.Values()
            local db = existing and F.DB(C, values) or C.Open(nil)
            local old = db.characters[ch.guid]
            local observations = {}
            for i, key in ipairs({ "unspent", "skill", "moxie", "tool", "slots", "environment" }) do
                if i <= count then
                    observations[key] = C.Observation("observed", values[key], 20, "fixture")
                end
            end
            local verify = F.Unchanged(lu, { old, ch, id, observations })
            local g
            local calls = F.CountCopies(C, function()
                g = C.Apply(db, ch, id, observations, 20, "fixture")
            end)
            lu.assertNotNil(g)
            -- Only the commit changes the DB; inputs and old character remain owned.
            verify()
            lu.assertEquals(#calls, existing and 2 or 1, "constant ownership clones")
            lu.assertIs(calls[1][1], ch)
            lu.assertIs(calls[1][2], id)
            lu.assertIs(calls[1][3], observations)
            if existing then
                lu.assertIs(calls[2], old)
            end
            lu.assertNotIs(g.identity, id)
            lu.assertIs(C.Open(db), db)
        end
    end
end

local function wholeOwnership(C)
    local ch, id = F.Character(), F.Identity()
    local db, archivedReturned = F.DB(C)
    lu.assertTrue(C.Archive(db, ch.guid, 2913, 15, "fixture"))
    local oldg = C.Apply(db, ch, id, { unspent = C.Observation("observed", 8, 20, "fixture") }, 20, "fixture")
    lu.assertNotNil(oldg)
    local old = db.characters[ch.guid]
    old.userMetadata = { nested = { note = "old" } }
    old.professions[2914] = { nextGeneration = 1, archives = {}, note = { text = "other profession" } }
    db.savedCharacter = old
    ch.extra = { note = "character input" }
    id.extra = { note = "identity input" }
    local obs = { skill = C.Observation("observed", F.Values().skill, 30, "fixture") }
    local oldVerify, inputVerify = F.Unchanged(lu, old), F.Unchanged(lu, { ch, id, obs })
    local g = C.Apply(db, ch, id, obs, 30, "new-build")
    lu.assertNotNil(g)
    oldVerify()
    inputVerify()
    lu.assertIs(db.savedCharacter, old)
    local candidate = db.characters[ch.guid]
    local p = candidate.professions[2913]
    lu.assertNotIs(candidate, old, "whole character ownership")
    lu.assertNotIs(g, oldg, "retained generation ownership")
    lu.assertNotIs(g.identity, id, "identity ownership")
    lu.assertNotIs(p.archives, old.professions[2913].archives)
    lu.assertNotIs(p.archives[1], old.professions[2913].archives[1])
    lu.assertNotIs(candidate.professions[2914], old.professions[2914])
    ch.name, id.name, id.extra.note = "caller", "caller", "caller"
    obs.skill.value.skillLevel, obs.skill.status, obs.skill.attemptedAt = 99, "error", 99
    oldg.fields.unspent.last.value = 9
    old.userMetadata.nested.note, old.professions[2914].note.text = "caller", "caller"
    old.professions[2913].archives[1].fields.unspent.last.value = 7
    archivedReturned.fields.unspent.last.value = 6
    lu.assertEquals(candidate.name, "Fixture")
    lu.assertEquals(g.identity.name, "Inscription")
    lu.assertEquals(g.identity.extra.note, "identity input", "incoming identity isolation")
    lu.assertEquals(g.fields.skill.last.value.skillLevel, 0, "incoming value isolation")
    lu.assertEquals(g.fields.unspent.last.value, 8)
    lu.assertEquals(g.fields.skill.attempt.status, "observed")
    lu.assertEquals(g.fields.skill.attempt.attemptedAt, 30)
    lu.assertEquals(candidate.userMetadata.nested.note, "old")
    lu.assertEquals(candidate.professions[2914].note.text, "other profession")
    lu.assertEquals(p.archives[1].fields.unspent.last.value, 0)
    g.identity.extra.note = "candidate"
    g.fields.skill.last.value.skillLevel = 22
    g.fields.skill.attempt.status, g.fields.skill.attempt.attemptedAt = "unknown", 31
    g.fields.unspent.last.value = 3
    candidate.userMetadata.nested.note, candidate.professions[2914].note.text = "candidate", "candidate"
    p.archives[1].fields.unspent.last.value = 2
    lu.assertEquals(id.extra.note, "caller")
    lu.assertEquals(obs.skill.value.skillLevel, 99)
    lu.assertEquals(oldg.fields.unspent.last.value, 9)
    lu.assertEquals(obs.skill.status, "error")
    lu.assertEquals(obs.skill.attemptedAt, 99)
    lu.assertEquals(old.userMetadata.nested.note, "caller")
    lu.assertEquals(old.professions[2914].note.text, "caller")
    lu.assertEquals(old.professions[2913].archives[1].fields.unspent.last.value, 7)
    lu.assertIs(C.Open(db), db)
end

function T:testWholeCharacterArchiveOtherProfessionAndInputsAreTwoWayOwned()
    wholeOwnership(F.Namespace().Core)
end

local function crossAliases(C)
    local shared = {
        version = "fixture",
        locale = "fixture",
        skillLevel = 0,
        maxSkillLevel = 100,
        skillModifier = 0,
        nested = { flag = false },
    }
    local observation = C.Observation("observed", shared, 20, "fixture")
    local id, ch = F.Identity(), F.Character()
    id.extra = shared
    local db = C.Open(nil)
    local g = C.Apply(db, ch, id, { skill = observation, environment = observation }, 20, "fixture")
    lu.assertNotNil(g)
    local a, b = g.fields.skill.last.value, g.fields.environment.last.value
    lu.assertNotIs(a, b, "cross-field ownership")
    lu.assertNotIs(a, shared)
    lu.assertNotIs(a.nested, b.nested)
    lu.assertNotIs(g.identity.extra, a)
    lu.assertNotIs(g.identity.extra, b)
    a.nested.flag = true
    lu.assertFalse(b.nested.flag)
    lu.assertFalse(shared.nested.flag)
    lu.assertFalse(g.identity.extra.nested.flag)
    g.fields.environment = g.fields.skill
    local old = g.fields.skill
    local nextg = C.Apply(db, ch, F.Identity(), {}, 30, "fixture")
    lu.assertNotNil(nextg)
    lu.assertNotIs(nextg.fields.skill, nextg.fields.environment, "retained alias expansion")
    lu.assertNotIs(nextg.fields.skill, old)
    nextg.fields.skill.last.value.nested.flag = false
    lu.assertTrue(nextg.fields.environment.last.value.nested.flag)
    lu.assertTrue(old.last.value.nested.flag)
end

function T:testCrossInputCrossFieldAndRetainedAliasesExpandIndependently()
    crossAliases(F.Namespace().Core)
end

local function archiveOwnership(C)
    local db = C.Open(nil)
    local ch, id, observations = inputs(C)
    local g = C.Apply(db, ch, id, observations, 10, "fixture")
    lu.assertNotNil(g)
    lu.assertIs(db.characters.fixture.professions[2913].active, g, "Core returns committed generation")
    local original, calls = C.Copy, {}
    C.Copy = function(v)
        calls[#calls + 1] = v
        return original(v)
    end
    local ok, why = pcall(function()
        lu.assertTrue(C.Archive(db, ch.guid, 2913, 20, "fixture"))
    end)
    C.Copy = original
    lu.assertTrue(ok, tostring(why))
    lu.assertEquals(#calls, 1)
    lu.assertIs(calls[1], g)
    local archive = db.characters.fixture.professions[2913].archives[1]
    lu.assertNotIs(archive, g, "archive ownership")
    lu.assertNotIs(archive.fields, g.fields)
    g.fields.unspent.last.value = 9
    lu.assertEquals(archive.fields.unspent.last.value, 0)
    archive.fields.slots.last.value.indices[1] = 21
    lu.assertEquals(g.fields.slots.last.value.indices[1], 20)
    lu.assertIs(C.Open(db), db)
    local nextg = C.Apply(db, ch, id, {}, 30, "fixture")
    lu.assertNotNil(nextg)
    lu.assertEquals(nextg.generation, 2)
    lu.assertNil(next(nextg.fields))
    local retained = db.characters.fixture.professions[2913].archives[1]
    lu.assertNotIs(retained, archive)
    archive.fields.unspent.last.value = 7
    lu.assertEquals(retained.fields.unspent.last.value, 0)
    retained.fields.slots.last.value.complete = true
    lu.assertFalse(archive.fields.slots.last.value.complete)
    lu.assertIs(C.Open(db), db)
end

function T:testArchiveOneCopyRelearnEmptyGenerationAndTwoWayOwnership()
    archiveOwnership(F.Namespace().Core)
end

function T:testOwnershipAssertionsKillBorrowedApplyAndArchiveAndRestoreGreen()
    local C = F.Namespace().Core
    local apply = C.Apply
    K.Kill(lu, "borrowed Apply identity", C, "Apply", function(db, ch, id, obs, at, build)
        local g, why = apply(db, ch, id, obs, at, build)
        if g then
            g.identity = id
        end
        return g, why
    end, function()
        wholeOwnership(C)
    end, "identity ownership")
    K.Kill(lu, "borrowed Apply value", C, "Apply", function(db, ch, id, obs, at, build)
        local g, why = apply(db, ch, id, obs, at, build)
        if g and obs.skill then
            g.fields.skill.last.value = obs.skill.value
        end
        return g, why
    end, function()
        wholeOwnership(C)
    end, "incoming value isolation")
    K.Kill(lu, "collapsed Apply fields", C, "Apply", function(db, ch, id, obs, at, build)
        local g, why = apply(db, ch, id, obs, at, build)
        if g and obs.skill and obs.environment then
            g.fields.environment.last.value = g.fields.skill.last.value
        end
        return g, why
    end, function()
        crossAliases(C)
    end, "cross-field ownership")
    local archive = C.Archive
    K.Kill(lu, "borrowed Archive generation", C, "Archive", function(db, guid, id, at, reason)
        local p = db.characters[guid].professions[id]
        local active = p.active
        local ok = archive(db, guid, id, at, reason)
        if ok then
            p.archives[#p.archives] = active
        end
        return ok
    end, function()
        archiveOwnership(C)
    end, "archive ownership")
    wholeOwnership(C)
    crossAliases(C)
    archiveOwnership(C)
end

function T:testSchema2DetachedInputResultReadAndRejectedWriteLiveness()
    local ns = F.Namespace(true)
    local C, S = ns.Core, ns.Storage
    local db = S.New()
    local ch, id, observations = inputs(C)
    local result = S.Apply(db, ch, id, observations, 10, "fixture")
    lu.assertNotNil(result)
    local revision, token = S.Revision(db), S.Token(db, ch.guid, 2913)
    local read = S.Active(db, ch.guid, 2913)
    lu.assertNotIs(result, read, "Storage returns detached views")
    observations.slots.value.indices[1] = 21
    ch.name, id.name = "caller", "caller"
    result.fields.slots.last.value.indices[1] = 22
    read.fields.slots.last.value.indices[1] = 23
    lu.assertEquals(S.Active(db, ch.guid, 2913).fields.slots.last.value.indices[1], 20)
    local isolated, characterView = S.Active(db, ch.guid, 2913)
    lu.assertEquals(isolated.identity.name, nil)
    lu.assertEquals(characterView.name, "Fixture")
    local invalid = { unspent = C.Observation("observed", math.huge, 20, "fixture") }
    local verify = F.Unchanged(lu, { ch, id, invalid })
    lu.assertNil(S.Apply(db, ch, id, invalid, 20, "fixture"))
    verify()
    lu.assertEquals(S.Revision(db), revision)
    lu.assertIs(S.Token(db, ch.guid, 2913), token)
    lu.assertEquals(S.Active(db, ch.guid, 2913).fields.unspent.last.value, 0)
    local nextResult = S.Apply(db, ch, id, { unspent = C.Observation("observed", 4, 30, "fixture") }, 30, "fixture")
    lu.assertNotNil(nextResult)
    lu.assertTrue(S.Revision(db) > revision)
    lu.assertNotIs(S.Token(db, ch.guid, 2913), token)
    lu.assertEquals(S.Active(db, ch.guid, 2913).fields.unspent.last.value, 4)
end

local function applyField(C, key, status, mode, prior)
    local initial = {}
    if prior then
        initial[key] = key == "unspent" and 8 or F.Gear(key, "full")
    end
    local db, old = F.DB(C, initial)
    local value = key == "unspent" and (mode == "zero" and 0 or nil) or F.Gear(key, mode)
    -- Lua's and/or idiom cannot represent nil scalar values.
    if key == "unspent" and mode == "nil" then
        value = nil
    end
    local obs = { [key] = C.Observation(status, value, 30, "fixture", "pending") }
    local ch, id = F.Character(), F.Identity()
    local verify = F.Unchanged(lu, { old, obs, ch, id })
    local g = C.Apply(db, ch, id, obs, 30, "new-build")
    verify()
    if status == "observed" and mode == "nil" then
        lu.assertNil(g, "observed nil refusal")
        lu.assertIs(db.characters[ch.guid].professions[2913].active, old)
        return
    end
    lu.assertNotNil(g)
    local expectedValue
    if key == "unspent" then
        if mode == "zero" then
            expectedValue = 0
        end
    else
        expectedValue = F.Gear(key, mode)
    end
    local last
    if F.Success(status) then
        last = F.Last(status, expectedValue, 30, "new-build")
    elseif prior and (key == "unspent" or mode == "same") then
        last = F.Last("observed", key == "unspent" and 8 or F.Gear(key, "full"), 10, "fixture")
    elseif key ~= "unspent" and mode ~= "nil" then
        last = F.Last("observed", expectedValue, 30, "new-build")
    end
    lu.assertEquals(g.fields[key], F.Expected(status, last), "Apply record")
    lu.assertNotIs(g, old, "committed generation isolation")
    lu.assertNotIs(g.fields[key].attempt, obs[key])
    if g.fields[key].last then
        lu.assertNotIs(g.fields[key].last, old.fields[key] and old.fields[key].last)
        if type(g.fields[key].last.value) == "table" then
            lu.assertNotIs(g.fields[key].last.value, value, "Apply value ownership")
            if old.fields[key] then
                lu.assertNotIs(g.fields[key].last.value, old.fields[key].last.value)
            end
        end
    end
end

local function nestedApplyEquipment(C, status)
    local initial = { tool = F.Gear("tool", "full"), accessory1 = F.Gear("accessory1", "full") }
    local db, old = F.DB(C, initial)
    local ch, id = F.Character(), F.Identity()
    local obs = { tool = C.Observation(status, F.Gear("tool", "full"), 30, "fixture", "pending") }
    local verify = F.Unchanged(lu, { initial, old, ch, id, obs })
    local g = assert(C.Apply(db, ch, id, obs, 30, "new-build"))
    verify()
    local committed = db.characters[ch.guid].professions[2913].active
    lu.assertIs(g, committed, "Apply returns committed generation, not a detached view")
    local current, retained = committed.fields.tool.last.value, committed.fields.accessory1.last.value
    local prior, priorRetained = old.fields.tool.last.value, old.fields.accessory1.last.value
    obs.tool.value.enchant.id, obs.tool.value.stats.ITEM_MOD_MULTICRAFT_SHORT = 11, 12
    prior.enchant.id, prior.stats.ITEM_MOD_MULTICRAFT_SHORT = 21, 22
    priorRetained.enchant.id, priorRetained.stats.ITEM_MOD_MULTICRAFT_SHORT = 23, 24
    initial.tool.enchant.id, initial.accessory1.stats.ITEM_MOD_MULTICRAFT_SHORT = 25, 26
    lu.assertEquals(current.enchant.id, 0, "nested Apply input isolation")
    lu.assertEquals(current.stats.ITEM_MOD_MULTICRAFT_SHORT, 0, "nested Apply input isolation")
    lu.assertEquals(retained.enchant.id, 0, "nested retained field isolation")
    lu.assertEquals(retained.stats.ITEM_MOD_MULTICRAFT_SHORT, 0, "nested retained field isolation")
    current.enchant.id, current.stats.ITEM_MOD_MULTICRAFT_SHORT = 31, 32
    retained.enchant.id, retained.stats.ITEM_MOD_MULTICRAFT_SHORT = 33, 34
    lu.assertEquals(obs.tool.value.enchant.id, 11, "nested Apply output isolation")
    lu.assertEquals(obs.tool.value.stats.ITEM_MOD_MULTICRAFT_SHORT, 12, "nested Apply output isolation")
    lu.assertEquals(prior.enchant.id, 21, "nested Apply output isolation")
    lu.assertEquals(prior.stats.ITEM_MOD_MULTICRAFT_SHORT, 22, "nested Apply output isolation")
    lu.assertEquals(priorRetained.enchant.id, 23, "nested retained output isolation")
    lu.assertEquals(priorRetained.stats.ITEM_MOD_MULTICRAFT_SHORT, 24, "nested retained output isolation")
    lu.assertEquals(initial.tool.enchant.id, 25)
    lu.assertEquals(initial.accessory1.stats.ITEM_MOD_MULTICRAFT_SHORT, 26)
end

function T:testOwnedApplyNestedIncomingPriorAndRetainedFieldsAreTwoWayOwned()
    local C = F.Namespace().Core
    nestedApplyEquipment(C, "observed")
    nestedApplyEquipment(C, "unknown")
end

function T:testNestedApplyAssertionsKillBorrowedIncomingAndRetainedTables()
    local C = F.Namespace().Core
    local real = C.Apply
    for _, mode in ipairs({ "incoming", "prior", "retained" }) do
        local status = mode == "incoming" and "observed" or "unknown"
        K.Kill(lu, "nested owned equipment " .. mode, C, "Apply", function(db, ch, id, obs, at, build)
            if at ~= 30 then
                return real(db, ch, id, obs, at, build)
            end
            local old = db.characters[ch.guid].professions[2913].active
            local g, why = real(db, ch, id, obs, at, build)
            if mode == "incoming" then
                g.fields.tool.last.value.enchant = obs.tool.value.enchant
            elseif mode == "prior" then
                g.fields.tool.last.value.stats = old.fields.tool.last.value.stats
            else
                g.fields.accessory1.last.value.stats = old.fields.accessory1.last.value.stats
            end
            return g, why
        end, function()
            nestedApplyEquipment(C, status)
        end, mode == "retained" and "nested retained field isolation" or "nested Apply input isolation")
    end
end

function T:testScalar24ApplyStatusZeroNilPriorDomains()
    for _, status in ipairs(F.Statuses) do
        for _, mode in ipairs({ "zero", "nil" }) do
            for _, prior in ipairs({ false, true }) do
                applyField(F.Namespace().Core, "unspent", status, mode, prior)
            end
        end
    end
end

function T:testOwnedEquipmentRepresentativeApplyPathsForEveryKey()
    for _, key in ipairs({ "tool", "accessory1", "accessory2", "slot33" }) do
        local C = F.Namespace().Core
        for _, status in ipairs(F.Statuses) do
            applyField(C, key, status, "same", true)
        end
        for _, mode in ipairs({ "changed ID", "changed link", "unidentified", "removed", "nil" }) do
            applyField(C, key, "unknown", mode, true)
        end
        applyField(C, key, "observed", "same", false)
        applyField(C, key, "unknown", "same", false)
        applyField(C, key, "unknown", "nil", false)
        applyField(C, key, "observed", "nil", true)
        applyField(C, key, "empty", "nil", true)
        applyField(C, key, "not_applicable", "nil", true)
    end
end

local mutations = {
    function(p)
        p[1].guid = ""
    end,
    function(p)
        p[1].name = true
    end,
    function(p)
        p[2].expansionID = 0
    end,
    function(p)
        p[2].name = false
    end,
    function(p)
        p[2].parentID = 774
    end,
    function(p)
        p[3].unspent.status = "bad"
    end,
    function(p)
        p[3].unspent.attemptedAt = -1
    end,
    function(p)
        p[3].unspent.source = false
    end,
    function(p)
        p[3].unspent.reason = {}
    end,
    function(p)
        p[3].unspent.value = nil
    end,
    function(p)
        p[3].unspent.value = false
    end,
    function(p)
        p[3].unspent.value = function() end
    end,
    function(p)
        p[3].unspent.loop = p[3].unspent
    end,
    function(p)
        setmetatable(p[3].unspent, {})
    end,
    function(p)
        p[4] = -1
    end,
    function(p)
        p[5] = false
    end,
    function(p)
        p[5] = string.rep("b", 4097)
    end,
    function(_, db)
        db.characters[F.Character().guid].professions[2913].nextGeneration = 1
    end,
    function(_, db)
        db.characters[F.Character().guid].professions[2913].active.generation = 0
    end,
    function(_, db)
        db.characters[F.Character().guid].professions[2913].active.fields.unspent.last.value = false
    end,
}

local function malformed(C, index)
    local db = F.DB(C, { unspent = 8 })
    local p = { F.Character(), F.Identity(), { unspent = C.Observation("observed", 0, 30, "fixture") }, 30, "fixture" }
    mutations[index](p, db)
    local verify = F.Unchanged(lu, { db, p })
    lu.assertNil(C.Apply(db, unpack(p)), "malformed refusal")
    verify()
    if index <= 17 then
        lu.assertNotNil(
            C.Apply(db, F.Character(), F.Identity(), {
                unspent = C.Observation("observed", 4, 40, "fixture"),
            }, 40, "fixture"),
            "valid write liveness"
        )
    end
end

function T:testTwentyMalformedApplyInputsAndStoredGenerationsAreAtomic()
    for index = 1, #mutations do
        malformed(F.Namespace().Core, index)
    end
end

local function scope(C)
    local raw = {
        policy = "native-rank-reconciled-v1",
        identity = F.Identity(),
        nativeComplete = false,
        tabsComplete = false,
        tabs = {},
    }
    lu.assertTrue(C.ValidPayload("knowledgeRaw", raw, "observed"), "positive native payload")
    local foreign, ch = F.Identity(), F.Character()
    foreign.skillLineID = 2914
    local db = C.Open(nil)
    local obs = { knowledgeRaw = C.Observation("observed", raw, 30, "fixture") }
    local verify = F.Unchanged(lu, { db, obs, foreign, ch })
    local g, why = C.Apply(db, ch, foreign, obs, 30, "fixture")
    lu.assertNil(g, "scope refusal")
    lu.assertEquals(why, "Invalid candidate generation/scope", "scope reason")
    verify()
end

function T:testIndividuallyValidNativePayloadCannotCrossProfessionScope()
    scope(F.Namespace().Core)
end

function T:testAtomicityAndScopeAssertionsKillAcceptanceAndMutationThenRestoreGreen()
    local C = F.Namespace().Core
    malformed(C, 1)
    scope(C)
    K.Kill(lu, "malformed accepted", C, "Apply", function()
        return {}
    end, function()
        malformed(C, 1)
    end, "malformed refusal")
    local real = C.Apply
    K.Kill(lu, "malformed mutation", C, "Apply", function(db, ch, ...)
        if ch.guid ~= "" then
            return real(db, ch, ...)
        end
        db.sentinel = true
    end, function()
        malformed(C, 1)
    end, "graph unchanged")
    K.Kill(lu, "scope accepted", C, "Apply", function()
        return {}
    end, function()
        scope(C)
    end, "scope refusal")
    malformed(C, 1)
    scope(C)
end

function T:testOwnedApplyAssertionsKillStalePromotionAndChangedInheritance()
    local C = F.Namespace().Core
    local real = C.Apply
    local function body(mode)
        applyField(C, "tool", "unknown", mode, true)
    end
    for _, mode in ipairs({ "same", "changed ID" }) do
        K.Kill(lu, "owned equipment " .. mode, C, "Apply", function(db, ch, id, obs, at, build)
            if at ~= 30 then
                return real(db, ch, id, obs, at, build)
            end
            local old = db.characters[ch.guid].professions[2913].active.fields.tool.last
            local g, why = real(db, ch, id, obs, at, build)
            if g then
                if mode == "same" then
                    g.fields.tool.last.observedAt = at
                else
                    g.fields.tool.last = old
                end
            end
            return g, why
        end, function()
            body(mode)
        end, "Apply record")
    end
end

-- TR12 stays in this normal host: no rich dashboard or Knowledge fixture.
local typedLeaves = {
    { key = "skill", path = { "skillModifier" } },
    { key = "moxie", path = { "quantity" } },
    { key = "concentration", path = { "maxQuantity" } },
    { key = "unspent", path = {} },
    { key = "tool", path = { "stats", "ITEM_MOD_MULTICRAFT_SHORT" } },
    { key = "knowledgeIndex", path = { 1, "id" } },
    { key = "knowledgeRaw", path = { "tabs", 1, "paths", 72, "node", "currentRank" } },
    { key = "tree:11", path = { "paths", 1, "purchased" } },
}
local typedChunks = {}
local function typedNamespace()
    local ns = F.Namespace(true)
    for _, name in ipairs({ "Data", "ViewModel" }) do
        typedChunks[name] = typedChunks[name] or assert(loadfile("CraftArmy/" .. name .. ".lua"))
        typedChunks[name]("CraftArmy", ns)
    end
    return ns
end

local function typedPath(unlock, purchased, capacity)
    return {
        children = {},
        childrenComplete = true,
        unlockEntryID = 100,
        unlock = { maxRanks = unlock },
        costRule = "verified-unit-spend",
        costEvidence = "synthetic exact rule",
        node = { ranksPurchased = purchased, currentRank = purchased, ranksIncreased = 0, maxRanks = capacity },
    }
end

local function typedValues()
    local values = F.Values()
    values.concentration = { id = 50001, quantity = 0, maxQuantity = 0 }
    values.knowledgeIndex = { { id = 11, name = "Tree", root = 72 } }
    values.knowledgeRaw = {
        configID = 1,
        stagedStart = false,
        stagedEnd = false,
        stable = true,
        tabsComplete = true,
        tabs = {
            {
                id = 11,
                name = "Synthetic tree",
                root = 72,
                coverageComplete = true,
                paths = { [72] = typedPath(1, 1, 11), [73] = typedPath(0, 5, 10) },
            },
        },
    }
    local p = typedPath(0, 0, 10)
    p.id, p.purchased, p.capacity = 111, 0, 10
    values["tree:11"] = {
        id = 11,
        name = "Synthetic tree",
        root = 111,
        paths = { p },
        complete = true,
        purchased = 0,
        capacity = 10,
        coverage = { discovered = 1, captured = 1, limit = false },
    }
    return values
end

-- Return a real leaf location, including scalar payloads, without a production copier.
local function typedLocation(envelope, descriptor)
    local parent, key = envelope, "value"
    for _, child in ipairs(descriptor.path) do
        parent, key = parent[key], child
    end
    return parent, key
end

local function typedScalar(actual, expected)
    lu.assertEquals(type(actual), "number", "TR12 scalar type")
    if expected ~= expected then
        lu.assertTrue(actual ~= actual, "TR12 NaN preserved")
    else
        lu.assertEquals(actual, expected, "TR12 signed infinity preserved")
    end
end

local function typedGeneration(db, archived)
    local character = db.characters[F.Character().guid]
    local profession = character.professions[2913]
    return archived and profession.archives[1] or profession.active, character
end

local function typedNoMoxie(row)
    for _, warning in ipairs(row.warnings) do
        lu.assertNotEquals(warning.category, "Moxie", "TR12 no false Moxie")
    end
end

local function typedPersisted(ns, descriptor, sample, archived)
    local C, V = ns.Core, ns.ViewModel
    local db = F.DB(C, typedValues())
    if archived then
        lu.assertTrue(C.Archive(db, F.Character().guid, 2913, 20, "fixture"))
    end
    local g, character = typedGeneration(db, archived)
    lu.assertIs(C.Open(db), db, "TR12 finite Open")
    local original = F.Unchanged(lu, db)
    local characters, field = db.characters, g.fields[descriptor.key]
    local last, attempt = field.last, field.attempt
    local parent, key = typedLocation(last, descriptor)
    local finite = parent[key]
    parent[key] = sample
    local poisoned = F.Unchanged(lu, db)
    lu.assertFalse(C.ValidPayload(descriptor.key, last.value, "observed"), "TR12 typed refusal " .. descriptor.key)
    lu.assertNil(C.Open(db), "TR12 persisted refusal")
    local function identities()
        lu.assertIs(db.characters, characters, "TR12 characters identity")
        local retained, retainedCharacter = typedGeneration(db, archived)
        lu.assertIs(retainedCharacter, character, "TR12 character identity")
        lu.assertIs(retained, g, "TR12 generation identity")
        lu.assertIs(g.fields[descriptor.key], field, "TR12 field identity")
        lu.assertIs(field.last, last, "TR12 last identity")
        lu.assertIs(field.attempt, attempt, "TR12 attempt identity")
        typedScalar(parent[key], sample)
    end
    identities()
    local rows, why = V.Build(db, {}, { archived = archived }, 200)
    lu.assertEquals(#rows, 0, "TR12 disabled rows")
    lu.assertTrue(type(why) == "string" and why:find("writes disabled", 1, true) ~= nil, "TR12 disabled explanation")
    if descriptor.key == "moxie" then
        typedNoMoxie(V.Row(F.Character().guid, character, 2913, g, nil, 200, archived))
    end
    identities()
    poisoned()
    parent[key] = finite
    original()
    lu.assertIs(C.Open(db), db, "TR12 restored Open")
end

local function typedIncoming(ns, descriptor, sample)
    local C = ns.Core
    local db = F.DB(C, typedValues())
    local ch, id = F.Character(), F.Identity()
    local companion = descriptor.key == "unspent" and "moxie" or "unspent"
    local obs = {
        [companion] = C.Observation(
            "observed",
            companion == "moxie" and { id = 3261, quantity = 7 } or 7,
            30,
            "fixture"
        ),
        [descriptor.key] = C.Observation("observed", typedValues()[descriptor.key], 30, "fixture"),
    }
    local parent, key = typedLocation(obs[descriptor.key], descriptor)
    local finite = parent[key]
    parent[key] = sample
    local verify = F.Unchanged(lu, { db, ch, id, obs })
    local characters, character = db.characters, db.characters[ch.guid]
    local generation = character.professions[2913].active
    local observation = obs[descriptor.key]
    local g, why = C.Apply(db, ch, id, obs, 30, "fixture")
    lu.assertNil(g, "TR12 incoming refusal")
    lu.assertTrue(type(why) == "string" and #why > 0, "TR12 incoming reason")
    lu.assertIs(db.characters, characters, "TR12 incoming characters identity")
    lu.assertIs(db.characters[ch.guid], character, "TR12 incoming character identity")
    lu.assertIs(character.professions[2913].active, generation, "TR12 incoming generation identity")
    lu.assertIs(obs[descriptor.key], observation, "TR12 incoming observation identity")
    typedScalar(parent[key], sample)
    verify()
    parent[key] = finite
    local validInputs = F.Unchanged(lu, { ch, id, obs })
    local written = C.Apply(db, ch, id, obs, 30, "fixture")
    lu.assertNotNil(written, "TR12 corrected write")
    validInputs()
    lu.assertEquals(written.fields[companion].last.value, obs[companion].value, "TR12 companion committed")
    lu.assertIs(C.Open(db), db, "TR12 corrected Open")
end

function T:testTypedNonfiniteAll72NormalLifecycleCombinations()
    for _, descriptor in ipairs(typedLeaves) do
        for _, sample in ipairs({ 0 / 0, math.huge, -math.huge }) do
            typedPersisted(typedNamespace(), descriptor, sample, false)
            typedPersisted(typedNamespace(), descriptor, sample, true)
            typedIncoming(typedNamespace(), descriptor, sample)
        end
    end
end

function T:testTypedFinitePayloadAndActiveArchiveViewPositiveControls()
    local ns = typedNamespace()
    for _, descriptor in ipairs(typedLeaves) do
        lu.assertTrue(ns.Core.ValidPayload(descriptor.key, typedValues()[descriptor.key], "observed"), descriptor.key)
    end
    local values = typedValues()
    values.moxie.quantity = 601
    local db, g = F.DB(ns.Core, values)
    lu.assertIs(ns.Core.Open(db), db)
    local rows = ns.ViewModel.Build(db, {}, {}, 200)
    lu.assertEquals(#rows, 1, "TR12 finite active row")
    lu.assertEquals(rows[1].guid, F.Character().guid)
    lu.assertFalse(rows[1].archived)
    local moxie = false
    for _, warning in ipairs(rows[1].warnings) do
        moxie = moxie or warning.category == "Moxie"
    end
    lu.assertTrue(moxie, "TR12 finite Moxie attention")
    lu.assertTrue(ns.Core.Archive(db, F.Character().guid, 2913, 20, "fixture"))
    lu.assertNotIs(typedGeneration(db, true), g)
    lu.assertIs(ns.Core.Open(db), db)
    rows = ns.ViewModel.Build(db, {}, { archived = true }, 200)
    lu.assertEquals(#rows, 1, "TR12 finite archive row")
    lu.assertEquals(rows[1].guid, F.Character().guid)
    lu.assertTrue(rows[1].archived)
    typedNoMoxie(rows[1])
end

function T:testTypedNonfiniteValidatorFaultsRestoreSameInstanceGreen()
    local ns = typedNamespace()
    local C = ns.Core
    local real = C.ValidPayload
    for _, descriptor in ipairs(typedLeaves) do
        K.Kill(lu, "TR12 validator " .. descriptor.key, C, "ValidPayload", function(key, value, status)
            if key == descriptor.key then
                local parent, leaf = typedLocation({ value = value }, descriptor)
                if type(parent[leaf]) == "number" and parent[leaf] ~= parent[leaf] then
                    return true
                end
            end
            return real(key, value, status)
        end, function()
            typedPersisted(ns, descriptor, 0 / 0, false)
        end, "TR12 typed refusal " .. descriptor.key)
    end
end

function T:testTypedPersistedOpenIdentityAndScalarFaultsRestoreSameInstanceGreen()
    local ns = typedNamespace()
    local C, descriptor = ns.Core, typedLeaves[2]
    local real = C.Open
    for _, archived in ipairs({ false, true }) do
        for _, mode in ipairs({ "accept", "field", "NaN", "infinity" }) do
            local sample = mode == "infinity" and math.huge or 0 / 0
            local marker = ({
                accept = "TR12 persisted refusal",
                field = "TR12 field identity",
                NaN = "TR12 NaN preserved",
                infinity = "TR12 signed infinity preserved",
            })[mode]
            K.Kill(lu, "TR12 Open " .. mode .. " archive=" .. tostring(archived), C, "Open", function(db)
                if db and db.characters[F.Character().guid] then
                    local g = typedGeneration(db, archived)
                    local f = g and g.fields.moxie
                    local n = f and f.last.value.quantity
                    if type(n) == "number" and (n ~= n or n == math.huge or n == -math.huge) then
                        if mode == "accept" then
                            return db
                        elseif mode == "field" then
                            g.fields.moxie = { last = f.last, attempt = f.attempt }
                        elseif mode == "NaN" then
                            f.last.value.quantity = math.huge
                        else
                            f.last.value.quantity = -math.huge
                        end
                    end
                end
                return real(db)
            end, function()
                typedPersisted(ns, descriptor, sample, archived)
            end, marker)
        end
    end
end

function T:testTypedIncomingAcceptanceReasonAndMutationFaultsRestoreSameInstanceGreen()
    local ns = typedNamespace()
    local C, descriptor = ns.Core, typedLeaves[4]
    local real = C.Apply
    for _, mode in ipairs({ "accept", "reason", "database", "input" }) do
        local marker = mode == "accept" and "TR12 incoming refusal"
            or mode == "reason" and "TR12 incoming reason"
            or "graph unchanged"
        K.Kill(lu, "TR12 Apply " .. mode, C, "Apply", function(db, ch, id, obs, at, build)
            if at == 30 and obs.unspent and obs.unspent.value ~= obs.unspent.value then
                if mode == "accept" then
                    return {}
                elseif mode == "reason" then
                    return nil, ""
                elseif mode == "database" then
                    db.unexpected = true
                else
                    obs.moxie.value.unexpected = true
                end
            end
            return real(db, ch, id, obs, at, build)
        end, function()
            typedIncoming(ns, descriptor, 0 / 0)
        end, marker)
    end
end

function T:testTypedDisabledBuildAndFalseAttentionFaultsRestoreSameInstanceGreen()
    local ns = typedNamespace()
    local V, descriptor = ns.ViewModel, typedLeaves[2]
    local realBuild, realRow = V.Build, V.Row
    for _, mode in ipairs({ "rows", "explanation" }) do
        K.Kill(lu, "TR12 Build " .. mode, V, "Build", function(...)
            local rows, why = realBuild(...)
            if type(why) == "string" and why:find("writes disabled", 1, true) then
                if mode == "rows" then
                    return { {} }, why
                end
                return rows, nil
            end
            return rows, why
        end, function()
            typedPersisted(ns, descriptor, math.huge, false)
        end, mode == "rows" and "TR12 disabled rows" or "TR12 disabled explanation")
    end
    K.Kill(lu, "TR12 Row false attention", V, "Row", function(guid, ch, id, g, ...)
        local row = realRow(guid, ch, id, g, ...)
        if g.fields.moxie.last.value.quantity == math.huge then
            row.warnings[#row.warnings + 1] = { category = "Moxie" }
        end
        return row
    end, function()
        typedPersisted(ns, descriptor, math.huge, false)
    end, "TR12 no false Moxie")
end

-- TR13 descriptors are authored independently of production validation/copying.
-- Each worker gets fresh replacement tables, including literal false payloads.
local function malformedShapes()
    return {
        { name = "skill boolean", key = "skill", value = true },
        {
            name = "skill string maximum",
            key = "skill",
            value = { skillLevel = 0, maxSkillLevel = "100", skillModifier = 0 },
        },
        { name = "moxie false", key = "moxie", value = false },
        { name = "concentration boolean quantity", key = "concentration", value = { id = 50001, quantity = true } },
        {
            name = "concentration negative maximum",
            key = "concentration",
            value = { id = 50001, quantity = 0, maxQuantity = -1 },
        },
        { name = "unspent false", key = "unspent", value = false },
        { name = "unspent negative", key = "unspent", value = -1 },
        { name = "tool boolean stats", key = "tool", path = { "stats" }, value = true },
        { name = "tool string rarity", key = "tool", path = { "rarity" }, value = "rare" },
        { name = "tool rank six", key = "tool", path = { "rank" }, value = 6 },
        { name = "tool string exists", key = "tool", path = { "exists" }, value = "yes" },
        { name = "tool numeric link", key = "tool", path = { "link" }, value = 12 },
        { name = "tool mismatched item", key = "tool", path = { "itemID" }, value = 90021 },
        { name = "tool quality icon", key = "tool", path = { "quality" }, value = { iconSmall = true } },
        { name = "tool enchant line", key = "tool", path = { "enchantLines" }, value = { false } },
        {
            name = "tool enchant present",
            key = "tool",
            path = { "enchant" },
            value = { status = "observed", present = "no", id = 0 },
        },
        { name = "tool enchant category", key = "tool", path = { "enchant", "category" }, value = true },
        { name = "slot33 mismatched slot", key = "slot33", path = { "slot" }, value = 34 },
        { name = "slots boolean index", key = "slots", path = { "indices" }, value = { false } },
        { name = "knowledge index false", key = "knowledgeIndex", value = false },
        { name = "knowledge index name", key = "knowledgeIndex", path = { 1, "name" }, value = true },
        { name = "knowledge index root", key = "knowledgeIndex", path = { 1, "root" }, value = "72" },
        { name = "knowledge index entry", key = "knowledgeIndex", path = { 1 }, value = true },
        { name = "tree name", key = "tree:11", path = { "name" }, value = true },
        { name = "tree paths", key = "tree:11", path = { "paths" }, value = { false } },
        { name = "tree node", key = "tree:11", path = { "paths", 1, "node" }, value = true },
        { name = "tree boolean child", key = "tree:11", path = { "paths", 1, "children" }, value = { true } },
        { name = "tree missing child", key = "tree:11", path = { "paths", 1, "children" }, value = { 99999 } },
        { name = "tree root cycle", key = "tree:11", path = { "paths", 1, "children" }, value = { 111 } },
        {
            name = "tree incomplete children",
            key = "tree:11",
            path = { "paths", 1, "childrenComplete" },
            value = false,
        },
        { name = "tree captured string", key = "tree:11", path = { "coverage", "captured" }, value = "1" },
        { name = "raw boolean", key = "knowledgeRaw", value = true },
        { name = "raw tabs", key = "knowledgeRaw", path = { "tabs" }, value = false },
        { name = "raw tab name", key = "knowledgeRaw", path = { "tabs", 1, "name" }, value = true },
        { name = "raw node", key = "knowledgeRaw", path = { "tabs", 1, "paths", 72, "node" }, value = true },
        { name = "raw unlock", key = "knowledgeRaw", path = { "tabs", 1, "paths", 72, "unlock" }, value = true },
        {
            name = "raw boolean child",
            key = "knowledgeRaw",
            path = { "tabs", 1, "paths", 72, "children" },
            value = { false },
        },
        { name = "raw currency", key = "knowledgeRaw", path = { "tabs", 1, "currencies" }, value = { true } },
        { name = "environment version", key = "environment", value = { version = true } },
    }
end

local invalidTypedKeys = { "slot0", "slotx", "tree:0", "tree:bad", "unregistered" }

local function malformedValues()
    local values = typedValues()
    values.slot33 = { slot = 33, exists = false, metadataReady = false }
    return values
end

local function malformedLocation(envelope, descriptor)
    return typedLocation(envelope, { path = descriptor.path or {} })
end

local function malformedVisible(ns, db, archived)
    local rows = ns.ViewModel.Build(db, {}, { archived = archived }, 200)
    lu.assertEquals(#rows, 1, "TR13 valid visible row")
    lu.assertEquals(rows[1].guid, F.Character().guid, "TR13 valid row identity")
    lu.assertEquals(rows[1].archived, archived, "TR13 valid row lifecycle")
end

local function malformedPersisted(ns, index, archived)
    local C, descriptor = ns.Core, malformedShapes()[index]
    local db = F.DB(C, malformedValues())
    if archived then
        lu.assertTrue(C.Archive(db, F.Character().guid, 2913, 20, "fixture"))
    end
    lu.assertIs(C.Open(db), db, "TR13 valid Open")
    malformedVisible(ns, db, archived)
    local original = F.Unchanged(lu, db)
    local g, character = typedGeneration(db, archived)
    local characters, field = db.characters, g.fields[descriptor.key]
    local last, attempt = field.last, field.attempt
    local parent, key = malformedLocation(last, descriptor)
    local valid = parent[key]
    parent[key] = descriptor.value
    local poisoned = F.Unchanged(lu, db)
    lu.assertFalse(C.ValidPayload(descriptor.key, last.value, "observed"), "TR13 typed refusal " .. descriptor.key)
    local opened, reason = C.Open(db)
    lu.assertNil(opened, "TR13 persisted refusal")
    lu.assertTrue(type(reason) == "string" and reason:find("writes disabled", 1, true) ~= nil, "TR13 Open explanation")
    local function identities()
        lu.assertIs(db.characters, characters, "TR13 characters identity")
        local retained, retainedCharacter = typedGeneration(db, archived)
        lu.assertIs(retainedCharacter, character, "TR13 character identity")
        lu.assertIs(retained, g, "TR13 generation identity")
        lu.assertIs(g.fields[descriptor.key], field, "TR13 field identity")
        lu.assertIs(field.last, last, "TR13 last identity")
        lu.assertIs(field.attempt, attempt, "TR13 attempt identity")
        poisoned()
    end
    identities()
    local rows, why = ns.ViewModel.Build(db, {}, { archived = archived }, 200)
    lu.assertEquals(#rows, 0, "TR13 disabled rows")
    lu.assertTrue(type(why) == "string" and why:find("writes disabled", 1, true) ~= nil, "TR13 disabled explanation")
    identities()
    parent[key] = valid -- Restore only the injected entry, not a copied graph.
    original()
    lu.assertIs(C.Open(db), db, "TR13 restored Open")
    malformedVisible(ns, db, archived)
end

local function malformedIncoming(ns, index, invalidKey)
    local C = ns.Core
    local descriptor = invalidKey and { name = invalidKey, key = invalidKey, value = 0 } or malformedShapes()[index]
    local db = F.DB(C, malformedValues())
    local ch, id = F.Character(), F.Identity()
    ch.extra, id.extra = { note = "character" }, { note = "identity" }
    local companion = descriptor.key == "unspent" and "moxie" or "unspent"
    if invalidKey then
        companion = "moxie"
    end
    local companionValue = 7
    if companion == "moxie" then
        companionValue = { id = 3261, quantity = 7 }
    end
    local obs = {
        [companion] = C.Observation("observed", companionValue, 30, "fixture"),
        [descriptor.key] = C.Observation("observed", malformedValues()[descriptor.key], 30, "fixture"),
    }
    local parent, key = malformedLocation(obs[descriptor.key], descriptor)
    local valid = parent[key]
    parent[key] = descriptor.value
    local verify = F.Unchanged(lu, { db, ch, id, obs })
    local generation, character = typedGeneration(db, false)
    local characters, observation = db.characters, obs[descriptor.key]
    lu.assertFalse(
        C.ValidPayload(descriptor.key, observation.value, "observed"),
        "TR13 typed refusal " .. descriptor.key
    )
    local g, why = C.Apply(db, ch, id, obs, 30, "fixture")
    lu.assertNil(g, "TR13 incoming refusal")
    if not invalidKey then
        lu.assertTrue(type(why) == "string" and why:find("payload", 1, true) ~= nil, "TR13 incoming payload reason")
    end
    lu.assertIs(db.characters, characters, "TR13 incoming characters identity")
    local retained, retainedCharacter = typedGeneration(db, false)
    lu.assertIs(retainedCharacter, character, "TR13 incoming character identity")
    lu.assertIs(retained, generation, "TR13 incoming generation identity")
    lu.assertIs(obs[descriptor.key], observation, "TR13 incoming observation identity")
    verify()
    local correctedKey = descriptor.key
    if invalidKey then
        obs[invalidKey] = nil
        correctedKey = "unspent"
        obs.unspent = C.Observation("observed", 0, 30, "fixture")
    else
        parent[key] = valid
    end
    local inputsUnchanged = F.Unchanged(lu, { ch, id, obs })
    local written = C.Apply(db, ch, id, obs, 30, "fixture")
    lu.assertNotNil(written, "TR13 corrected write")
    inputsUnchanged()
    lu.assertEquals(
        written.fields[correctedKey].last.value,
        obs[correctedKey].value,
        "TR13 corrected observation committed"
    )
    lu.assertEquals(written.fields[companion].last.value, obs[companion].value, "TR13 companion committed")
    lu.assertIs(C.Open(db), db, "TR13 corrected Open")
end

function T:testMalformedTypedAll117NormalLifecycleCombinations()
    local descriptors = malformedShapes()
    lu.assertEquals(#descriptors, 39)
    for index, descriptor in ipairs(descriptors) do
        lu.assertEquals(type(descriptor.name), "string")
        malformedPersisted(typedNamespace(), index, false)
        malformedPersisted(typedNamespace(), index, true)
        malformedIncoming(typedNamespace(), index)
    end
end

function T:testMalformedDynamicKeysRejectAtomicallyAndRepairBesideChangingMoxie()
    for _, key in ipairs(invalidTypedKeys) do
        malformedIncoming(typedNamespace(), nil, key)
    end
end

function T:testMalformedLegitimateSlot33AndTree11PositiveControls()
    local ns = typedNamespace()
    for _, key in ipairs({ "slot33", "tree:11" }) do
        lu.assertTrue(ns.Core.ValidPayload(key, malformedValues()[key], "observed"), "TR13 legitimate dynamic key")
    end
    local db = F.DB(ns.Core, malformedValues())
    lu.assertIs(ns.Core.Open(db), db)
    malformedVisible(ns, db, false)
    lu.assertTrue(ns.Core.Archive(db, F.Character().guid, 2913, 20, "fixture"))
    lu.assertIs(ns.Core.Open(db), db)
    malformedVisible(ns, db, true)
end

function T:testMalformedValidatorFaultsRestoreSameInstanceGreen()
    local seen = {}
    for index, descriptor in ipairs(malformedShapes()) do
        if not seen[descriptor.key] then
            seen[descriptor.key] = true
            local ns = typedNamespace()
            local C = ns.Core
            local real = C.ValidPayload
            K.Kill(lu, "TR13 validator " .. descriptor.key, C, "ValidPayload", function(key, value, status)
                if key == descriptor.key and not real(key, value, status) then
                    return true
                end
                return real(key, value, status)
            end, function()
                malformedPersisted(ns, index, false)
            end, "TR13 typed refusal " .. descriptor.key)
        end
    end
    for _, key in ipairs(invalidTypedKeys) do
        local ns = typedNamespace()
        local C = ns.Core
        local real = C.ValidPayload
        K.Kill(lu, "TR13 invalid key " .. key, C, "ValidPayload", function(candidate, ...)
            if candidate == key then
                return true
            end
            return real(candidate, ...)
        end, function()
            malformedIncoming(ns, nil, key)
        end, "TR13 typed refusal " .. key)
    end
end

function T:testMalformedPersistedOpenFaultsRestoreSameInstanceGreen()
    for _, archived in ipairs({ false, true }) do
        for _, mode in ipairs({ "accept", "field" }) do
            local ns = typedNamespace()
            local C = ns.Core
            local real = C.Open
            K.Kill(lu, "TR13 Open " .. mode .. " archive=" .. tostring(archived), C, "Open", function(db)
                if db and db.characters[F.Character().guid] then
                    local g = typedGeneration(db, archived)
                    local field = g and g.fields.moxie
                    if field and field.last.value == false then
                        if mode == "accept" then
                            return db
                        end
                        g.fields.moxie = { last = field.last, attempt = field.attempt }
                    end
                end
                return real(db)
            end, function()
                malformedPersisted(ns, 3, archived)
            end, mode == "accept" and "TR13 persisted refusal" or "TR13 field identity")
        end
    end
end

function T:testMalformedIncomingFaultsRestoreSameInstanceGreen()
    for _, mode in ipairs({ "accept", "reason", "database", "input" }) do
        local ns = typedNamespace()
        local C = ns.Core
        local real = C.Apply
        local marker = mode == "accept" and "TR13 incoming refusal"
            or mode == "reason" and "TR13 incoming payload reason"
            or "graph unchanged"
        K.Kill(lu, "TR13 Apply " .. mode, C, "Apply", function(db, ch, id, obs, at, build)
            if at == 30 and obs.unspent and obs.unspent.value == false then
                if mode == "accept" then
                    return {}
                elseif mode == "reason" then
                    return nil, "scan refused"
                elseif mode == "database" then
                    db.unexpected = true
                else
                    obs.moxie.value.unexpected = true
                end
            end
            return real(db, ch, id, obs, at, build)
        end, function()
            malformedIncoming(ns, 6)
        end, marker)
    end
end

function T:testMalformedBuildFaultsRestoreSameInstanceGreen()
    for _, mode in ipairs({ "rows", "explanation" }) do
        local ns = typedNamespace()
        local V = ns.ViewModel
        local real = V.Build
        K.Kill(lu, "TR13 Build " .. mode, V, "Build", function(...)
            local rows, why = real(...)
            if type(why) == "string" and why:find("writes disabled", 1, true) then
                if mode == "rows" then
                    return { {} }, why
                end
                return rows, "unavailable"
            end
            return rows, why
        end, function()
            malformedPersisted(ns, 3, false)
        end, mode == "rows" and "TR13 disabled rows" or "TR13 disabled explanation")
    end
end

-- TR14 uses small label fixtures; the richer zero/false control is separate.
local function labelGraph(db, archived)
    local map = db.characters
    local character = map[F.Character().guid]
    local professions = character.professions
    local profession = professions[2913]
    local generation = archived and profession.archives[1] or profession.active
    return {
        map = map,
        character = character,
        professions = professions,
        profession = profession,
        generation = generation,
        identity = generation.identity,
    }
end

local function labelReferences(db, archived, before)
    local after = labelGraph(db, archived)
    for name, reference in pairs(before) do
        lu.assertIs(after[name], reference, "TR14 " .. name .. " identity")
    end
end

local function labelPersisted(ns, family, name, archived)
    local C = ns.Core
    local db = F.DB(C, { unspent = 0 })
    if archived then
        lu.assertTrue(C.Archive(db, F.Character().guid, 2913, 20, "fixture"))
    end
    lu.assertIs(C.Open(db), db, "TR14 valid Open")
    malformedVisible(ns, db, archived)
    local original = F.Unchanged(lu, db)
    local references = labelGraph(db, archived)
    local target = references[family]
    local valid = target[name]
    target[name] = true
    local poisoned = F.Unchanged(lu, db)
    local opened, why = C.Open(db)
    lu.assertNil(opened, "TR14 label Open refusal")
    lu.assertTrue(type(why) == "string" and why:find("writes disabled", 1, true) ~= nil, "TR14 Open explanation")
    labelReferences(db, archived, references)
    poisoned()
    local rows, reason = ns.ViewModel.Build(db, {}, { archived = archived }, 200)
    lu.assertEquals(#rows, 0, "TR14 disabled rows")
    lu.assertTrue(
        type(reason) == "string" and reason:find("writes disabled", 1, true) ~= nil,
        "TR14 disabled explanation"
    )
    labelReferences(db, archived, references)
    poisoned()
    target[name] = valid
    original()
    lu.assertIs(C.Open(db), db, "TR14 restored Open")
    malformedVisible(ns, db, archived)
    original()
end

local function labelIncoming(ns, family, name)
    local C = ns.Core
    local db = F.DB(C, { unspent = 0 })
    local ch, id = F.Character(), F.Identity()
    local obs = { unspent = C.Observation("observed", 7, 30, "fixture") }
    ch.metadata, id.metadata, obs.unspent.metadata =
        { nested = { note = "character" } }, { nested = { note = "profession" } }, { nested = { note = "observation" } }
    local target = family == "identity" and id or ch
    local valid = target[name]
    target[name] = true
    local references = labelGraph(db, false)
    local callInputs = { character = ch, identity = id, observations = obs, observation = obs.unspent }
    local verify = F.Unchanged(lu, { db, callInputs })
    local g, why = C.Apply(db, ch, id, obs, 30, "fixture")
    lu.assertNil(g, "TR14 incoming label refusal")
    lu.assertTrue(type(why) == "string" and #why > 0, "TR14 incoming label reason")
    labelReferences(db, false, references)
    lu.assertIs(callInputs.character, ch, "TR14 character input identity")
    lu.assertIs(callInputs.identity, id, "TR14 profession input identity")
    lu.assertIs(callInputs.observations, obs, "TR14 observations identity")
    lu.assertIs(obs.unspent, callInputs.observation, "TR14 observation identity")
    verify()
    target[name] = valid
    local inputVerify = F.Unchanged(lu, callInputs)
    local written = C.Apply(db, ch, id, obs, 30, "fixture")
    lu.assertNotNil(written, "TR14 repaired write")
    inputVerify()
    lu.assertEquals(written.fields.unspent.last.value, 7, "TR14 repaired companion committed")
    lu.assertIs(C.Open(db), db, "TR14 repaired Open")
end

function T:testIdentityLabelsAllTenMalformedDomainsRefuseWithoutMutationAndRepair()
    for _, name in ipairs({ "name", "expansionName" }) do
        labelPersisted(typedNamespace(), "identity", name, false)
        labelPersisted(typedNamespace(), "identity", name, true)
        labelIncoming(typedNamespace(), "identity", name)
    end
    for _, name in ipairs({ "name", "realm" }) do
        labelPersisted(typedNamespace(), "character", name, false)
        labelIncoming(typedNamespace(), "character", name)
    end
end

function T:testOptionalProfessionAndRequiredCharacterLabelSemantics()
    for _, family in ipairs({ "identity", "character" }) do
        local names = family == "identity" and { "name", "expansionName" } or { "name", "realm" }
        for _, name in ipairs(names) do
            for _, mode in ipairs({ "named", "empty", "missing" }) do
                local C = typedNamespace().Core
                local ch, id = F.Character(), F.Identity()
                local target = family == "identity" and id or ch
                if mode == "empty" then
                    target[name] = ""
                elseif mode == "missing" then
                    target[name] = nil
                end
                local db = F.DB(C, { unspent = 0 })
                local obs = { unspent = C.Observation("observed", 7, 30, "fixture") }
                local verify = F.Unchanged(lu, { ch, id, obs })
                local g = C.Apply(db, ch, id, obs, 30, "fixture")
                verify()
                if family == "character" and mode == "missing" then
                    lu.assertNil(g, "TR14 required incoming label")
                    local stored = db.characters[ch.guid]
                    stored[name] = nil
                    local poisoned = F.Unchanged(lu, db)
                    lu.assertNil(C.Open(db), "TR14 required saved label")
                    poisoned()
                else
                    lu.assertNotNil(g, "TR14 accepted label")
                    local stored = family == "identity" and g.identity or db.characters[ch.guid]
                    lu.assertEquals(stored[name], target[name], "TR14 label retained")
                    lu.assertIs(C.Open(db), db, "TR14 accepted label Open")
                end
            end
        end
    end
end

local function labelTypedValues()
    local values = typedValues()
    values.slot33 = { slot = 33, exists = false, metadataReady = false }
    return values
end

local function labelTypedControl(ns)
    local C = ns.Core
    local db = F.DB(C, { unspent = 8 })
    local obs = {}
    for key, value in pairs(labelTypedValues()) do
        obs[key] = C.Observation("observed", value, 30, "fixture")
    end
    local ch, id = F.Character(), F.Identity()
    local inputVerify = F.Unchanged(lu, { ch, id, obs })
    local g = C.Apply(db, ch, id, obs, 30, "fixture")
    lu.assertNotNil(g, "TR14 typed control Apply")
    inputVerify()
    local leaves = {
        { name = "unspent zero", value = g.fields.unspent.last.value, expected = 0 },
        { name = "enchant false", value = g.fields.tool.last.value.enchant.present, expected = false },
        { name = "slot false", value = g.fields.slot33.last.value.exists, expected = false },
        { name = "staged false", value = g.fields.knowledgeRaw.last.value.stagedStart, expected = false },
    }
    for _, leaf in ipairs(leaves) do
        lu.assertEquals(type(leaf.value), type(leaf.expected), "TR14 typed " .. leaf.name)
        lu.assertEquals(leaf.value, leaf.expected, "TR14 typed " .. leaf.name)
    end
    local verify = F.Unchanged(lu, db)
    lu.assertIs(C.Open(db), db, "TR14 zero false Open")
    malformedVisible(ns, db, false)
    verify()
end

function T:testIdentityLabelZeroAndFalseLeavesKeepExactTypesThroughWriteAndRead()
    labelTypedControl(typedNamespace())
end

local labelCommandsChunk
local function labelCommandsNamespace()
    local ns = K.PipelineNamespace(true)
    labelCommandsChunk = labelCommandsChunk or assert(loadfile("CraftArmy/Commands.lua"))
    labelCommandsChunk("CraftArmy", ns)
    return ns
end

local function labelCommands(ns, invalid)
    local C = ns.Core
    local db, g = F.DB(C, { skill = F.Values().skill })
    lu.assertIs(C.Open(db), db, "TR14 Commands valid saved setup")
    if invalid then
        g.fields.skill.last.value = true
    end
    local verify = F.Unchanged(lu, db)
    local env = {
        CraftArmyDB = db,
        GetServerTime = function()
            return 200
        end,
        InCombatLockdown = function()
            return false
        end,
        UnitGUID = function()
            return F.Character().guid
        end,
        DEFAULT_CHAT_FRAME = { AddMessage = function() end },
    }
    K.Widgets(lu, env)
    local commands = ns.Commands.New(env)
    commands:Run("")
    if invalid then
        lu.assertEquals(commands.storageJob.status, "failed", "TR14 Commands storage failed not pending")
        lu.assertIs(env.CraftArmyDB, db, "TR14 Commands saved root identity")
        verify()
        lu.assertNil(commands.collector.db, "TR14 Commands no collector DB")
        K.Settle(lu, commands.dashboard)
        lu.assertEquals(#commands.dashboard.rows, 0, "TR14 Commands no rows")
        local reason = commands.dashboard.reason.text
        lu.assertTrue(
            type(reason) == "string" and reason:find("writes disabled", 1, true) ~= nil,
            "TR14 Commands disabled explanation"
        )
        lu.assertTrue(commands.dashboard.frame:IsShown(), "TR14 Commands dashboard shown")
        verify()
    else
        local frames = 0
        while commands.storageJob.status == "running" do
            frames = frames + 1
            lu.assertTrue(frames <= 1000, "TR14 bounded real storage frames")
            local driver = commands.storageFrame
            local update = driver and driver.scripts.OnUpdate
            lu.assertEquals(type(update), "function", "TR14 actual storage driver")
            update(driver, 0.016)
        end
        lu.assertEquals(commands.storageJob.status, "complete", "TR14 Commands valid storage complete")
        lu.assertTrue(commands.storageJob.completed, "TR14 Commands valid storage completed")
        lu.assertTrue(ns.Storage.IsHandle(commands.collector.db), "TR14 Commands real storage handle")
        K.Settle(lu, commands.dashboard)
        lu.assertEquals(#commands.dashboard.rows, 1, "TR14 Commands saved row")
        lu.assertEquals(commands.dashboard.rows[1].guid, F.Character().guid)
        lu.assertTrue(commands.dashboard.frame:IsShown(), "TR14 Commands valid dashboard shown")
        verify() -- Migration publishes a new root without changing its schema-1 source.
    end
end

function T:testIdentityLabelRealCommandsRejectsMalformedSkillAndCompletesValidStartup()
    local ns = labelCommandsNamespace()
    labelCommands(ns, true)
    labelCommands(ns, false)
end

function T:testIdentityLabelOpenFaultsRestoreSameNamespaceGreen()
    for _, family in ipairs({ "identity", "character" }) do
        for _, mode in ipairs({ "accept", "replace" }) do
            local ns = typedNamespace()
            local C = ns.Core
            local real = C.Open
            K.Kill(lu, "TR14 Open " .. family .. " " .. mode, C, "Open", function(db)
                local character = db and db.characters[F.Character().guid]
                local g = character and character.professions[2913].active
                local target = g and (family == "identity" and g.identity or character)
                if target and target.name == true then
                    if mode == "accept" then
                        return db
                    end
                    local replacement = {}
                    for key, value in pairs(target) do
                        replacement[key] = value
                    end
                    if family == "identity" then
                        g.identity = replacement
                    else
                        db.characters[F.Character().guid] = replacement
                    end
                end
                return real(db)
            end, function()
                labelPersisted(ns, family, "name", false)
            end, mode == "accept" and "TR14 label Open refusal" or "TR14 " .. family .. " identity")
        end
    end
end

function T:testIdentityLabelApplyFaultsRestoreSameNamespaceGreen()
    for _, family in ipairs({ "identity", "character" }) do
        local names = family == "identity" and { "name", "expansionName" } or { "name", "realm" }
        for _, name in ipairs(names) do
            local ns = typedNamespace()
            local C = ns.Core
            local real = C.Apply
            K.Kill(lu, "TR14 Apply accept " .. family .. "." .. name, C, "Apply", function(db, ch, id, obs, at, build)
                local target = family == "identity" and id or ch
                if at == 30 and target[name] == true then
                    return {}
                end
                return real(db, ch, id, obs, at, build)
            end, function()
                labelIncoming(ns, family, name)
            end, "TR14 incoming label refusal")
        end
    end
    for _, mode in ipairs({ "database", "input" }) do
        local ns = typedNamespace()
        local C = ns.Core
        local real = C.Apply
        K.Kill(lu, "TR14 Apply refusing mutation " .. mode, C, "Apply", function(db, ch, id, obs, at, build)
            if at == 30 and id.name == true then
                if mode == "database" then
                    db.unexpected = true
                else
                    obs.unspent.metadata.nested.unexpected = true
                end
            end
            return real(db, ch, id, obs, at, build)
        end, function()
            labelIncoming(ns, "identity", "name")
        end, "graph unchanged")
    end
end

function T:testIdentityLabelBuildFaultsRestoreSameNamespaceGreen()
    for _, mode in ipairs({ "rows", "reason" }) do
        local ns = typedNamespace()
        local V = ns.ViewModel
        local real = V.Build
        K.Kill(lu, "TR14 Build " .. mode, V, "Build", function(...)
            local rows, why = real(...)
            if type(why) == "string" and why:find("writes disabled", 1, true) then
                if mode == "rows" then
                    return { {} }, why
                end
                return rows, "unavailable"
            end
            return rows, why
        end, function()
            labelPersisted(ns, "identity", "name", false)
        end, mode == "rows" and "TR14 disabled rows" or "TR14 disabled explanation")
    end
end

function T:testIdentityLabelTypedLeafFaultsRestoreSameNamespaceGreen()
    for _, leaf in ipairs({ "unspent zero", "enchant false", "slot false", "staged false" }) do
        local ns = typedNamespace()
        local C = ns.Core
        local real = C.Apply
        K.Kill(lu, "TR14 typed leaf " .. leaf, C, "Apply", function(db, ch, id, obs, at, build)
            local g, why = real(db, ch, id, obs, at, build)
            if g and at == 30 then
                if leaf == "unspent zero" then
                    g.fields.unspent.last.value = false
                elseif leaf == "enchant false" then
                    g.fields.tool.last.value.enchant.present = 0
                elseif leaf == "slot false" then
                    g.fields.slot33.last.value.exists = 0
                else
                    g.fields.knowledgeRaw.last.value.stagedStart = 0
                end
            end
            return g, why
        end, function()
            labelTypedControl(ns)
        end, "TR14 typed " .. leaf)
    end
end

function T:testIdentityLabelCommandsOutcomeFaultsRestoreSameNamespaceGreen()
    for _, mode in ipairs({ "root", "graph", "collector", "rows", "reason", "hidden" }) do
        local ns = labelCommandsNamespace()
        local real = ns.Commands.New
        local markers = {
            root = "TR14 Commands saved root identity",
            graph = "graph unchanged",
            collector = "TR14 Commands no collector DB",
            rows = "TR14 Commands no rows",
            reason = "TR14 Commands disabled explanation",
            hidden = "TR14 Commands dashboard shown",
        }
        K.Kill(lu, "TR14 Commands outcome " .. mode, ns.Commands, "New", function(env, ...)
            local commands = real(env, ...)
            local run = commands.Run
            function commands:Run(message)
                local result = run(self, message)
                if self.storageJob and self.storageJob.status == "failed" then
                    if mode == "root" then
                        env.CraftArmyDB = {}
                    elseif mode == "graph" then
                        env.CraftArmyDB.unexpected = true
                    elseif mode == "collector" then
                        self.collector.db = env.CraftArmyDB
                    elseif mode == "rows" then
                        self.dashboard.rows = { {} }
                    elseif mode == "reason" then
                        self.dashboard.reason:SetText("unavailable")
                    else
                        self.dashboard.frame:Hide()
                    end
                end
                return result
            end
            return commands
        end, function()
            labelCommands(ns, true)
            labelCommands(ns, false)
        end, markers[mode])
    end
end

return { TestCoreValidationIntegration = T }
