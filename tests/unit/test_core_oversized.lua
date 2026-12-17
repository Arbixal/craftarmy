local lu = ...
local O = assert(loadfile("tests/fixtures/core_oversized.lua"))()
local T = {}

local function proof(input, hinted, behavior)
    return {
        input = input,
        error = "data traversal limit",
        hinted = hinted or 50000,
        behavior = behavior,
    }
end

function T:testExactDenseBoundariesAndDepth()
    local accepted = O.Array(49999)
    lu.assertEquals(O.Own(accepted) + 1, 50000)
    O.Case(lu, { input = accepted, recipe = O.Leaves(accepted, 49999), native = 149997, raw = 256 })
    for _, n in ipairs({ 50000, 50001 }) do
        local input = O.Array(n)
        lu.assertEquals(O.Own(input), n)
        O.Case(lu, proof(input))
    end
    local big = O.Array(50001)
    O.Case(lu, proof(O.Chain(big, 4)))
    O.Case(lu, {
        input = O.Chain(big, 5),
        error = "data traversal limit",
        recipe = O.Wrap(O.Leaves(big, 49994, true), 5),
        native = 149994,
        hinted = 0,
        raw = 8, -- Four wrapper entries at depths 0–3, then four terminal nil probes on unwind.
    })
end

function T:testDiscoveryAndTableCapsCannotAcceptInvalidData()
    local a = O.Array(300)
    O.Case(lu, { input = a, recipe = O.Leaves(a, 300), native = 900, raw = 256 })
    local bad = O.Array(300, string.rep("x", 4097))
    local key = next(bad)
    O.Case(lu, {
        input = bad,
        error = "invalid/cyclic data",
        recipe = function(emit)
            emit(key)
            emit(0)
        end,
        native = 2,
        raw = 256,
    })
    local tables, recipes = {}, {}
    for i = 1, 70 do
        tables[i], recipes[i] = {}, O.None
    end
    O.Case(lu, {
        input = tables,
        recipe = O.Siblings(tables, recipes),
        native = 140,
        tables = 64,
        raw = 127,
    })
    for i = 1, 70 do
        tables[i] = { bad = function() end }
    end
    key = next(tables)
    O.Case(lu, {
        input = tables,
        error = "invalid/cyclic data",
        recipe = function(emit)
            emit(key)
            emit(0)
        end,
        native = 2,
        tables = 64,
    })
end

function T:testAliasOwnershipAndAncestorCycle()
    local shared = { n = 7 }
    local input = { shared, shared }
    local leaf = function(emit)
        emit(7)
    end
    local out = O.Case(lu, {
        input = input,
        recipe = O.Siblings(input, { leaf, leaf }),
        native = 6,
        expected = { { n = 7 }, { n = 7 } },
    })
    lu.assertNotIs(out[1], shared)
    lu.assertNotIs(out[2], shared)
    lu.assertNotIs(out[1], out[2])
    shared.n = 8
    lu.assertEquals(out, { { n = 7 }, { n = 7 } })
    out[1].n = 9
    lu.assertEquals(shared.n, 8)
    lu.assertEquals(out[2].n, 7)
    out[2].n = 10
    lu.assertEquals(out[1].n, 9)
    lu.assertEquals(shared.n, 8)
    local cycle = { 7 }
    cycle[2] = cycle
    -- Each sibling contributes its key guards; only the numeric leaf has value.
    local recipe = function(emit)
        for k, v in pairs(cycle) do
            emit(k)
            emit(0)
            if v == cycle then
                break
            end
            emit(7)
        end
    end
    local count = next(cycle) == 1 and 5 or 2
    O.Case(lu, { input = cycle, recipe = recipe, native = count, error = "invalid/cyclic data" })
end

function T:testMetatableDeferralIncludingFalseLock()
    local traps = 0
    local function trap()
        traps = traps + 1
        error("K7 unexpected metamethod")
    end
    for _, lock in ipairs({ "locked", false }) do
        local t = setmetatable(O.Array(50000), {
            __metatable = lock,
            __len = trap,
            __pairs = trap,
            __index = trap,
        })
        O.Case(lu, {
            input = t,
            error = lock == false and "data traversal limit" or "invalid/cyclic data",
            recipe = lock == false and O.Leaves(t, 49999, true) or O.None,
            native = lock == false and 149999 or 0,
            raw = 0,
        })
    end
    O.Case(lu, {
        input = setmetatable({ 7 }, { __len = trap, __pairs = trap, __index = trap }),
        error = "invalid/cyclic data",
        raw = 0,
    })
    lu.assertEquals(traps, 0)
end

function T:testProofPriorityAndSanitizedNativeFailure()
    local function throwing()
        error(O.Private)
    end
    O.Case(lu, {
        input = { 7 },
        error = "invalid key",
        recipe = function(emit)
            emit(1)
        end,
        native = 1,
        behavior = throwing,
    })
    local functions = O.Array(50000, function() end)
    O.Case(lu, proof(functions))
    local cycles = {}
    for i = 1, 50000 do
        cycles[i] = cycles
    end
    O.Case(lu, proof(cycles))
    O.Case(lu, proof(O.Array(50001), 50000, throwing))
end

function T:testOrdinaryAssertionsDetectDependencyFaultsAndRestoreGreen()
    local function copyFault(decorate)
        return function(C, env)
            local original = C.Copy
            C.Copy = function(input)
                return decorate(original, input, env)
            end
            return function()
                C.Copy = original
            end
        end
    end
    O.Sensitivity(
        lu,
        proof(O.Array(50000)),
        copyFault(function(real, input, env)
            env.math.isfinite(123)
            return real(input)
        end),
        "native argument/order mismatch"
    )
    local a = { 7 }
    O.Sensitivity(lu, {
        input = a,
        recipe = O.Leaves(a, 1),
        native = 3,
    }, function(_, env)
        local original = env.math.isfinite
        env.math.isfinite = function(n)
            return original(n == 7 and 8 or n)
        end
        return function()
            env.math.isfinite = original
        end
    end, "native argument/order mismatch")
    O.Sensitivity(lu, { input = {}, raw = 1 }, function(_, env)
        local original = env.next
        env.next = function(t, k)
            original(t, k)
            return original(t, k)
        end
        return function()
            env.next = original
        end
    end, "raw-search calls")
    local locked = setmetatable(O.Array(50000), { __metatable = false })
    O.Sensitivity(
        lu,
        {
            input = locked,
            error = "data traversal limit",
            recipe = O.Leaves(locked, 49999, true),
            native = 149999,
            raw = 0,
        },
        copyFault(function(real, input, env)
            env.next(input)
            return real(input)
        end),
        "raw-search calls"
    )
    local shared = { n = 7 }
    local aliases = { shared, shared }
    local leaf = function(emit)
        emit(7)
    end
    local spec = {
        input = aliases,
        recipe = O.Siblings(aliases, { leaf, leaf }),
        native = 6,
        check = function(out)
            lu.assertNotIs(out[1], shared, "nested ownership")
            lu.assertNotIs(out[2], shared, "nested ownership")
            lu.assertNotIs(out[1], out[2], "sibling ownership")
        end,
    }
    O.Sensitivity(
        lu,
        spec,
        copyFault(function(real, input)
            local out = real(input)
            out[1] = shared
            return out
        end),
        "nested ownership"
    )
    O.Sensitivity(
        lu,
        spec,
        copyFault(function(real, input)
            local out = real(input)
            out[2] = out[1]
            return out
        end),
        "sibling ownership"
    )
end

function T:testSensitivityRejectsMissingCleanupOnRetainedInstance()
    local input = { 7 }
    local damagedEnv, original
    local ok, why = pcall(O.Sensitivity, lu, {
        input = input,
        recipe = O.Leaves(input, 1),
        native = 3,
    }, function(_, env)
        damagedEnv, original = env, env.math.isfinite
        env.math.isfinite = function(n)
            return original(n == 7 and 8 or n)
        end
        return function() end -- Deliberately omit restoration.
    end, "native argument/order mismatch")
    -- Release this deliberately damaged isolated instance even if the assertion
    -- below fails; no host library is ever modified.
    if damagedEnv then
        damagedEnv.math.isfinite = original
    end
    lu.assertFalse(ok, "missing cleanup must fail the harness")
    lu.assertTrue(tostring(why):find("restored native binding", 1, true) ~= nil, tostring(why))
    O.Host(lu)
end

return T
