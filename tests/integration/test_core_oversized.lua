local lu = ...
local O = assert(loadfile("tests/fixtures/core_oversized.lua"))()
local F, T = O.F, {}

local function fixtures(C)
    local character = { guid = "k7", name = "Fixture", realm = "Test" }
    local identity = { skillLineID = 2913, parentID = 773, profession = 13, expansionID = 11 }
    local balance = { id = 3261, quantity = 4 }
    local observations = {
        unspent = C.Observation("observed", 4, 100, "fixture"),
        moxie = C.Observation("observed", balance, 100, "fixture"),
    }
    return character, identity, balance, observations
end

function T:testRealApplyOpenAndTwoWayCommittedOwnership()
    local C, env, counters = O.Fresh()
    F.Install(env, counters, F.IEEE)
    local character, identity, balance, observations = fixtures(C)
    local db = { schema = 1, characters = {} }
    local generation, why = C.Apply(db, character, identity, observations, 100, "test")
    lu.assertNil(why)
    lu.assertNotNil(generation)
    lu.assertIs(C.Open(db), db)
    lu.assertIs(db.characters.k7.professions[2913].active, generation, "Core result is committed generation")
    lu.assertNotIs(db.characters.k7, character)
    lu.assertNotIs(generation.identity, identity)
    lu.assertNotIs(generation.fields.moxie.last.value, balance)
    lu.assertEquals(generation.fields.unspent.last.value, 4)
    character.name, identity.name, balance.quantity, observations.unspent.value = "caller", "caller", 9, 9
    lu.assertEquals(db.characters.k7.name, "Fixture")
    lu.assertNil(generation.identity.name)
    lu.assertEquals(generation.fields.moxie.last.value.quantity, 4)
    lu.assertEquals(generation.fields.unspent.last.value, 4)
    db.characters.k7.name = "committed"
    generation.identity.name = "committed"
    generation.fields.moxie.last.value.quantity = 12
    lu.assertEquals(character.name, "caller")
    lu.assertEquals(identity.name, "caller")
    lu.assertEquals(balance.quantity, 9)
    O.Host(lu)
end

-- Bracket the real incoming pack through the public Copy delegate. No private
-- hooks and no assertions in callbacks or production protected calls.
local function incomingObserver(C, env, counters, big, body)
    local original, records, order = C.Copy, {}, {}
    F.WithCopy(C, function(input)
        local observation = type(input) == "table" and input[3]
        local isIncoming = observation and observation.unspent and observation.unspent.value == big
        order[#order + 1] = isIncoming and "incoming" or "database"
        local before = #counters.args
        local probes, hinted = 0, 0
        local previous = env.next
        env.next = function(t, k)
            probes = probes + 1
            if t == big then
                hinted = hinted + 1
            end
            return previous(t, k)
        end
        local value, why = original(input)
        env.next = previous
        if isIncoming then
            records[#records + 1] = {
                native = #counters.args - before,
                prefix = before,
                probes = probes,
                hinted = hinted,
                error = F.Class(why),
                value = value,
            }
        end
        return value, why
    end, body)
    return records, order
end

local function refusal(C, env, counters)
    F.Install(env, counters, F.IEEE)
    local character, identity, _, observations = fixtures(C)
    local db = { schema = 1, characters = {} }
    local generation = C.Apply(db, character, identity, observations, 100, "test")
    lu.assertNotNil(generation)
    local chars, oldCharacter = db.characters, db.characters.k7
    local big = O.Array(50001)
    lu.assertEquals(O.Own(big), 50001)
    local oversized = { unspent = C.Observation("observed", big, 101, "fixture") }
    local verify = F.Unchanged(lu, { db, character, identity, oversized })
    local applied, reason
    counters.args = {}
    local records, order = incomingObserver(C, env, counters, big, function()
        applied, reason = C.Apply(db, character, identity, oversized, 101, "test")
    end)
    lu.assertNil(applied, "incoming refusal")
    lu.assertEquals(reason, "Invalid scan data")
    lu.assertEquals(order[#order], "incoming")
    lu.assertEquals(#records, 1)
    lu.assertTrue(records[1].prefix > 0, "saved DB fully validated first")
    lu.assertEquals(records[1].native, 0)
    lu.assertEquals(records[1].hinted, 50000, "depth-four incoming proof")
    lu.assertEquals(records[1].error, "data traversal limit")
    lu.assertNil(records[1].value)
    lu.assertIs(db.characters, chars, "preserved character map")
    lu.assertIs(db.characters.k7, oldCharacter)
    lu.assertIs(oldCharacter.professions[2913].active, generation)
    verify()
    O.Host(lu)
end

function T:testOriginal50001IncomingRefusalAfterDatabaseValidation()
    refusal(O.Fresh())
end

function T:testDatabaseFailuresPrecedeIncomingProofAndOpenNeverResets()
    local C, env, counters, trace = O.Fresh()
    F.Install(env, counters, F.IEEE)
    local character, identity = fixtures(C)
    local big = O.Array(50001)
    local oversized = { unspent = C.Observation("observed", big, 101, "fixture") }
    local malformed = { schema = 2, characters = {} }
    local verifyBad = F.Unchanged(lu, malformed)
    local applied, reason
    local records = incomingObserver(C, env, counters, big, function()
        applied, reason = C.Apply(malformed, character, identity, oversized, 101, "test")
    end)
    lu.assertNil(applied)
    lu.assertEquals(reason, "Unsupported or invalid CraftArmyDB; writes disabled. Back up saved data.")
    lu.assertEquals(#records, 0)
    verifyBad()
    local nativeDB = { schema = 1, characters = {}, sentinel = 123456789 }
    local verifyNative = F.Unchanged(lu, nativeDB)
    F.Install(env, counters, function(n)
        if n == 123456789 then
            error(O.Private)
        end
        return F.IEEE(n)
    end)
    records = incomingObserver(C, env, counters, big, function()
        applied, reason = C.Apply(nativeDB, character, identity, oversized, 101, "test")
    end)
    lu.assertNil(applied)
    lu.assertEquals(reason, "Invalid saved data; writes disabled (no reset).")
    lu.assertEquals(#records, 0, "Open uses internal check-only validation before public incoming Copy")
    lu.assertFalse(reason:find(O.Private, 1, true) ~= nil)
    lu.assertNil(trace.tables[big], "incoming proof never reached")
    verifyNative()
    local hugeDB = { schema = 1, characters = {}, extra = big }
    local verifyHuge = F.Unchanged(lu, hugeDB)
    local opened, openReason = C.Open(hugeDB)
    lu.assertNil(opened)
    lu.assertEquals(openReason, "Invalid saved data; writes disabled (no reset).")
    lu.assertIs(hugeDB.extra, big)
    lu.assertEquals(O.Own(big), 50001)
    verifyHuge()
    O.Host(lu)
end

function T:testApplyAssertionsDetectAcceptanceMutationAndWrongPriority()
    local function kill(decorate, body, needle)
        local C, env, counters = O.Fresh()
        local original, originalCopy = C.Apply, C.Copy
        C.Apply = function(...)
            return decorate(original, ...)
        end
        local ok, why = pcall(body, C, env, counters)
        C.Apply = original
        lu.assertFalse(ok, "intended ordinary assertion RED")
        lu.assertTrue(tostring(why):find(needle, 1, true) ~= nil, tostring(why))
        lu.assertIs(C.Apply, original, "restored Apply binding")
        lu.assertIs(C.Copy, originalCopy, "restored public Copy delegate")
        body(C, env, counters) -- restored GREEN
        lu.assertIs(C.Apply, original, "same-instance Apply retained after GREEN")
        lu.assertIs(C.Copy, originalCopy, "same-instance Copy retained after GREEN")
        O.Host(lu)
    end
    kill(function(real, ...)
        local value, why = real(...)
        return value or {}, why
    end, refusal, "incoming refusal")
    kill(function(real, db, ...)
        local value, why = real(db, ...)
        if not value then
            db.characters = {}
        end
        return value, why
    end, refusal, "preserved character map")
    local function priority(C, env, counters)
        F.Install(env, counters, F.IEEE)
        local character, identity = fixtures(C)
        local input = { unspent = C.Observation("observed", O.Array(50001), 101, "fixture") }
        local db = { schema = 2, characters = {} }
        local verify = F.Unchanged(lu, db)
        local applied, why = C.Apply(db, character, identity, input, 101, "test")
        lu.assertNil(applied)
        lu.assertEquals(
            why,
            "Unsupported or invalid CraftArmyDB; writes disabled. Back up saved data.",
            "database-first priority"
        )
        verify()
    end
    kill(function()
        return nil, "Invalid scan data"
    end, priority, "database-first priority")
end

return T
