local lu = ...
local F = assert(loadfile("tests/fixtures/core_validation.lua"))()
local K = assert(loadfile("tests/fixtures/cooking_enchant.lua"))()
local T, S = {}, {}
local PRIVATE = "K6_PRIVATE_NATIVE_PAYLOAD"
local hostMath, hostNative = math, rawget(math, "isfinite")

local function hostNumbersUnchanged()
    lu.assertIs(math, hostMath, "host math unchanged")
    lu.assertIs(rawget(math, "isfinite"), hostNative, "host native unchanged")
end

local function finiteDispatch(C, env)
    local calls, argc, argument = 0
    local library = {
        isfinite = function(...)
            calls, argc, argument = calls + 1, select("#", ...), ...
            return true
        end,
    }
    for _, sample in ipairs({ {}, { false }, { "17" }, { {} } }) do
        lu.assertFalse(C.Finite(sample[1], library), "Finite type gate")
    end
    lu.assertEquals(calls, 0, "Finite nonnumeric native count")
    lu.assertTrue(C.Finite(17, library), "Finite native true authority")
    -- Observe outside the callback: Core's pcall would swallow callback assertions.
    lu.assertEquals(calls, 1, "Finite native count")
    lu.assertEquals(argc, 1, "Finite native arity")
    lu.assertEquals(argument, 17, "Finite native argument")
    for _, behavior in ipairs({
        function()
            return false
        end,
        function()
            error("fixture native failure")
        end,
    }) do
        lu.assertFalse(C.Finite(17, { isfinite = behavior }), "Finite native refusal")
    end
    for _, sample in ipairs({ {}, { 1 }, { "true" }, { {} } }) do
        lu.assertFalse(
            C.Finite(17, {
                isfinite = function()
                    return sample[1]
                end,
            }),
            "Finite malformed result"
        )
    end
    for _, entry in ipairs({ false, 1, "true", {} }) do
        lu.assertFalse(C.Finite(17, { isfinite = entry }), "Finite present nonfunction")
    end
    lu.assertFalse(C.Finite(17, false), "Finite invalid library")
    local inheritedCalls = 0
    local absent = setmetatable({}, {
        __index = function()
            inheritedCalls = inheritedCalls + 1
            error("inherited native must not be read")
        end,
    })
    for _, n in ipairs({ 0, -17, 1.25 }) do
        lu.assertTrue(C.Finite(n, {}), "Finite explicit absent native")
        lu.assertTrue(C.Finite(n, absent), "Finite raw native lookup")
        lu.assertTrue(C.Finite(n), "Finite default absent native")
    end
    lu.assertEquals(inheritedCalls, 0, "Finite inherited native count")

    local original = rawget(env.math, "isfinite")
    calls, argc, argument = 0, nil, nil
    env.math.isfinite = library.isfinite
    local ok, result = pcall(C.Finite, 17)
    env.math.isfinite = original
    lu.assertTrue(ok, "Finite default installed native call")
    lu.assertTrue(result, "Finite default installed native authority")
    lu.assertEquals(calls, 1, "Finite default native count")
    lu.assertEquals(argc, 1, "Finite default native arity")
    lu.assertEquals(argument, 17, "Finite default native argument")
    lu.assertIs(rawget(env.math, "isfinite"), original, "Finite default native restored")
    hostNumbersUnchanged()
end

local function actualNumberPolicy(C)
    for _, n in ipairs({ 0, -2, 0.25 }) do
        lu.assertTrue(C.Finite(n), "actual finite control")
        lu.assertEquals(C.Copy(n), n, "actual primitive control")
    end
    lu.assertTrue(C.Integer(0), "integer zero")
    lu.assertTrue(C.Integer(-2, -3), "integer explicit lower bound")
    lu.assertFalse(C.Integer(-2), "integer default lower bound")
    lu.assertFalse(C.Integer(0, 1), "integer positive lower bound")
    lu.assertFalse(C.Integer(0.25), "integer fractional rejection")
    lu.assertFalse(C.Integer("1"), "integer string rejection")
    lu.assertTrue(C.Integer(0, false), "integer false minimum defaults to zero")
    lu.assertTrue(C.Integer(0, nil), "integer nil minimum defaults to zero")
    lu.assertTrue(C.Integer(0, -0.25), "integer fractional minimum is permitted")
    lu.assertFalse(C.Integer(0, 0.25), "integer fractional minimum comparison")
    local moduloCalls = 0
    local trap = setmetatable({}, {
        __mod = function()
            moduloCalls = moduloCalls + 1
            error("integer arithmetic before type gate")
        end,
    })
    local verifyTrap = F.Unchanged(lu, trap)
    lu.assertFalse(C.Integer(trap), "integer table rejection")
    for _, lower in ipairs({ true, "0", trap, function() end }) do
        lu.assertFalse(C.Integer(0, lower), "integer invalid lower type")
    end
    lu.assertEquals(moduloCalls, 0, "integer no table arithmetic")
    verifyTrap()
    local zero, fraction = { [0] = "zero" }, { [0.25] = "fractional key" }
    local verifyZero, verifyFraction = F.Unchanged(lu, zero), F.Unchanged(lu, fraction)
    local copied = C.Copy(zero)
    lu.assertEquals(copied, { [0] = "zero" }, "integer zero key contents")
    lu.assertNotIs(copied, zero, "integer zero key ownership")
    lu.assertNil(C.Copy(fraction), "integer fractional key rejection")
    verifyZero()
    verifyFraction()
    -- These expectations are unconditional, not derived from a production predicate,
    -- native answer, IEEE helper or NaN self-equality capability test.
    for _, sample in ipairs({ 0 / 0, math.huge, -math.huge }) do
        lu.assertFalse(C.Finite(sample), "actual nonfinite Finite rejection")
        lu.assertFalse(C.Integer(sample), "actual nonfinite integer rejection")
        lu.assertFalse(C.Integer(0, sample), "actual nonfinite lower rejection")
        lu.assertNil(C.Copy(sample), "actual nonfinite primitive rejection")
        local value = { value = sample }
        local verifyValue = F.Unchanged(lu, value)
        lu.assertNil(C.Copy(value), "actual nonfinite table value rejection")
        verifyValue()
        local key = {}
        local inserted = pcall(function()
            key[sample] = "bad numeric key"
        end)
        local verifyKey = F.Unchanged(lu, key)
        if inserted then
            lu.assertNil(C.Copy(key), "actual nonfinite numeric key rejection")
        else
            lu.assertNil(next(key), "VM refused nonfinite key without mutation")
        end
        verifyKey()
        -- Preserve the original real-host capability condition for explicit fallback.
        if hostNative == nil then
            lu.assertFalse(C.Finite(sample, {}), "host native absent explicit fallback")
        end
    end
    hostNumbersUnchanged()
end

function T:testPublicFiniteStrictDispatchAndRawAbsentDefaultLibrary()
    local C, env = F.Isolated()
    finiteDispatch(C, env)
end

function T:testActualHostNonfiniteCopyIntegerAndNumericKeyPolicy()
    actualNumberPolicy(F.Namespace().Core)
end

function T:testIsolatedNativeTrueIsAuthoritativeEvenForNonfinite()
    local C, env = F.Isolated()
    local calls = 0
    env.math.isfinite = function()
        calls = calls + 1
        return true
    end
    for _, sample in ipairs({ 0 / 0, math.huge, -math.huge }) do
        lu.assertTrue(C.Finite(sample), "native true nonfinite authority")
    end
    lu.assertEquals(calls, 3, "native true nonfinite count")
    hostNumbersUnchanged()
end

function S:testPublicFiniteAssertionsKillDispatchFaultsAndRestore()
    for _, fault in ipairs({
        {
            "coerced Finite",
            "Finite type gate",
            function(real)
                return function(value, library)
                    return real(tonumber(value) or value, library)
                end
            end,
        },
        {
            "duplicate public native call",
            "Finite native count",
            function(real)
                return function(...)
                    real(...)
                    return real(...)
                end
            end,
        },
        {
            "wrong public native argument",
            "Finite native argument",
            function(real)
                return function(value, library)
                    return real(value == 17 and 18 or value, library)
                end
            end,
        },
        {
            "false native fallback",
            "Finite native refusal",
            function(real)
                return function(value, library)
                    if
                        type(value) == "number"
                        and type(library) == "table"
                        and type(rawget(library, "isfinite")) == "function"
                    then
                        local ok, answer = pcall(library.isfinite, value)
                        if ok and answer == false then
                            return real(value, {})
                        end
                        return ok and answer == true
                    end
                    return real(value, library)
                end
            end,
        },
        {
            "truthy nonboolean native fallback",
            "Finite malformed result",
            function(real)
                return function(value, library)
                    if
                        type(value) == "number"
                        and type(library) == "table"
                        and type(rawget(library, "isfinite")) == "function"
                    then
                        local ok, answer = pcall(library.isfinite, value)
                        if ok and answer and type(answer) ~= "boolean" then
                            return real(value, {})
                        end
                        return ok and answer == true
                    end
                    return real(value, library)
                end
            end,
        },
        {
            "installed native intentional body failure",
            "Finite default installed native call",
            function(real, env)
                return function(value, library)
                    if library == nil and rawget(env.math, "isfinite") ~= nil then
                        lu.fail("intentional installed-native body assertion")
                    end
                    return real(value, library)
                end
            end,
        },
    }) do
        local C, env = F.Isolated()
        local real, library = C.Finite, env.math
        K.Kill(
            lu,
            fault[1],
            C,
            "Finite",
            fault[3](real, env),
            function()
                finiteDispatch(C, env)
            end,
            fault[2],
            function()
                lu.assertIs(C.Finite, real, "public Finite restored")
                lu.assertIs(env.math, library, "isolated library restored")
                lu.assertNil(rawget(library, "isfinite"), "isolated native restored")
                hostNumbersUnchanged()
            end
        )
    end
end

function S:testActualNumberAssertionsKillIntegerAndCopyFaultsAndRestore()
    for _, fault in ipairs({
        {
            "fractional Integer",
            "Integer",
            "integer fractional rejection",
            function(real)
                return function(n, lower)
                    return n == 0.25 or real(n, lower)
                end
            end,
        },
        {
            "ignored Integer lower bound",
            "Integer",
            "integer explicit lower bound",
            function(real)
                return function(n)
                    return real(n)
                end
            end,
        },
        {
            "accepted actual nonfinite primitive",
            "Copy",
            "actual nonfinite primitive rejection",
            function(real)
                return function(v)
                    if type(v) == "number" then
                        return v
                    end
                    return real(v)
                end
            end,
        },
        {
            "accepted actual nonfinite numeric key",
            "Copy",
            "actual nonfinite numeric key rejection",
            function(real)
                return function(v)
                    if type(v) == "table" and rawget(v, math.huge) ~= nil then
                        return {}
                    end
                    return real(v)
                end
            end,
        },
    }) do
        local C = F.Namespace().Core
        local real = C[fault[2]]
        K.Kill(
            lu,
            fault[1],
            C,
            fault[2],
            fault[4](real),
            function()
                actualNumberPolicy(C)
            end,
            fault[3],
            function()
                lu.assertIs(C[fault[2]], real, "actual numeric binding restored")
                hostNumbersUnchanged()
            end
        )
    end
end

local function assertTrace(actual, expected, alternate)
    lu.assertEquals(#actual, #expected, "native trace count")
    lu.assertTrue(
        F.Equal(actual, expected) or (alternate ~= nil and F.Equal(actual, alternate)),
        "native trace arguments"
    )
end

local function nativeCase(name, input, setup, expected, expectedArgs, alternateArgs)
    local C, env, counters = F.Isolated()
    local verify = F.Unchanged(lu, input)
    setup(C, env, counters)
    local value, why = C.Copy(input)
    lu.assertFalse(why ~= nil and why:find(PRIVATE, 1, true) ~= nil, name .. " sanitized native payload")
    lu.assertEquals(F.Class(why), expected, name .. " rejection class")
    if expectedArgs then
        assertTrace(counters.args, expectedArgs, alternateArgs)
    end
    lu.assertEquals(counters.pcalls, 1, name .. " single protected walk")
    if expected then
        lu.assertNil(value, name .. " no partial result")
    else
        lu.assertTrue(F.Equal(value, input), name .. " accepted value")
        if type(input) == "table" then
            lu.assertNotIs(value, input, name .. " output ownership")
        end
    end
    verify()
    lu.assertIs(math, hostMath, name .. " host math untouched")
    lu.assertIs(rawget(math, "isfinite"), hostNative, name .. " host native untouched")
    return value, counters, why
end

local function predicate(fn)
    return function(_, env, counters)
        F.Install(env, counters, fn)
    end
end

function T:testNativeDomainsAuthorityAndExactKeyLowerValueOrder()
    local standard = predicate(F.IEEE)
    local shared = { answer = 7 }
    -- pairs may visit either alias first; each occurrence contributes its own 7.
    -- The numeric-key occurrence must retain its contiguous key/lower/value trace.
    local copied = nativeCase(
        "aliases",
        { [2] = shared, again = shared, flag = false },
        standard,
        nil,
        { 2, 0, 7, 7 },
        { 7, 2, 0, 7 }
    )
    lu.assertNotIs(copied[2], copied.again)
    lu.assertNotIs(copied[2], shared)
    lu.assertNotIs(copied.again, shared)
    nativeCase("order", { [2] = 7 }, standard, nil, { 2, 0, 7 })
    nativeCase("zero", 0, standard, nil, { 0 })
    nativeCase("false", false, standard, nil, {})
    nativeCase("nil", nil, standard, nil, {})
    for _, sample in ipairs({ 0 / 0, math.huge, -math.huge }) do
        nativeCase("nonfinite", sample, standard, "invalid/cyclic data", { sample })
        nativeCase(
            "authoritative true",
            sample,
            predicate(function()
                return true
            end),
            nil,
            { sample }
        )
    end
    for _, answer in ipairs({ false, 0, 1, "true", {} }) do
        nativeCase(
            "result " .. type(answer),
            7,
            predicate(function()
                return answer
            end),
            "invalid/cyclic data",
            { 7 }
        )
    end
    nativeCase("nil result", 7, predicate(function() end), "invalid/cyclic data", { 7 })
    nativeCase("absent", { [2] = 7 }, function() end, nil, {})
    nativeCase("nonfunction", 7, function(_, env)
        env.math.isfinite = true
    end, "invalid/cyclic data", {})
    for _, library in ipairs({ false, 42, "math" }) do
        nativeCase("library " .. type(library), 7, function(_, env)
            env.math = library
        end, "invalid/cyclic data", {})
    end
    nativeCase("nil math", 7, function(_, env)
        env.math = nil
    end, "invalid/cyclic data", {})
    nativeCase("raw lookup", 7, function(_, env)
        setmetatable(env.math, {
            __index = {
                isfinite = function()
                    error(PRIVATE)
                end,
            },
        })
    end, nil, {})
    nativeCase(
        "zero lower",
        { [2] = 7 },
        predicate(function(n)
            return n ~= 0
        end),
        "invalid key",
        { 2, 0 }
    )
    nativeCase("negative key", { [-2] = 7 }, standard, "invalid key", { -2, 0 })
    nativeCase("fractional key", { [2.5] = 7 }, standard, "invalid key", { 2.5, 0 })
    nativeCase("key type", { [false] = 7 }, standard, "invalid key", {})
    nativeCase("value type", function() end, standard, "invalid/cyclic data", {})
    nativeCase("metatable", setmetatable({ n = 7 }, {}), standard, "invalid/cyclic data", {})
    local cycle = {}
    cycle.self = cycle
    nativeCase("cycle", cycle, standard, "invalid/cyclic data", {})
end

function T:testDynamicNativeAndMathReplacementRemovalAndNonboolean()
    for _, mode in ipairs({ "native", "math", "absent", "nonboolean" }) do
        nativeCase(mode, { [2] = 7 }, function(_, env, counters)
            F.Install(env, counters, function(_, i)
                if mode == "nonboolean" then
                    return i == 1 and true or "not boolean"
                end
                local replacement = function(n)
                    counters.args[#counters.args + 1] = n
                    return false
                end
                if mode == "native" then
                    env.math.isfinite = replacement
                elseif mode == "math" then
                    env.math = { huge = math.huge, isfinite = replacement }
                else
                    env.math.isfinite = nil
                end
                return true
            end)
        end, mode ~= "absent" and "invalid key" or nil, mode == "absent" and { 2 } or { 2, 0 })
    end
end

function T:testSanitizedValueKeyLowerExceptionsAndPendingClear()
    for _, site in ipairs({ "value", "key", "lower" }) do
        nativeCase(
            site,
            site == "value" and 7 or { [2] = 7 },
            predicate(function(n)
                if site ~= "lower" or n == 0 then
                    error(PRIVATE)
                end
                return true
            end),
            site == "value" and "invalid/cyclic data" or "invalid key",
            site == "value" and { 7 } or site == "key" and { 2 } or { 2, 0 }
        )
    end
    local value, _, why = nativeCase(
        "pending cleared",
        { [2] = function() end },
        predicate(F.IEEE),
        "invalid/cyclic data",
        { 2, 0 }
    )
    lu.assertNil(value)
    lu.assertNil(why:find("invalid key", 1, true), "pending key classification cleared")
end

function S:testNativeTraceAssertionsKillDuplicateAndWrongArguments()
    local C, env, counters = F.Isolated()
    F.Install(env, counters, function()
        return true
    end)
    local real = env.math.isfinite
    local function body()
        counters.args = {}
        lu.assertEquals(C.Copy(math.huge), math.huge)
        assertTrace(counters.args, { math.huge })
    end
    K.Kill(lu, "duplicate native invocation", env.math, "isfinite", function(n)
        real(n)
        return real(n)
    end, body, "native trace count")
    K.Kill(lu, "wrong native argument", env.math, "isfinite", function()
        return real(7)
    end, body, "native trace arguments")
    body()
end

function T:testNestedCopyAndOpenLeaveOuterWalkStateIndependent()
    for _, outerThrows in ipairs({ false, true }) do
        local nestedOK, nestedWhy
        nativeCase("reentry", { [2] = 7 }, function(C, env, counters)
            local entered = false
            F.Install(env, counters, function(n)
                if not entered then
                    entered = true
                    local savedNative, savedArgs, savedCalls = env.math.isfinite, counters.args, counters.pcalls
                    local ok, why = pcall(function()
                        counters.args, counters.pcalls = {}, 0
                        env.math.isfinite = function()
                            error(PRIVATE)
                        end
                        local value, reason = C.Copy(9)
                        lu.assertNil(value)
                        lu.assertEquals(F.Class(reason), "invalid/cyclic data")
                        lu.assertNil(reason:find(PRIVATE, 1, true))
                        local db = { schema = 1, characters = {}, sentinel = 9 }
                        local verify = F.Unchanged(lu, db)
                        local opened, refusal = C.Open(db)
                        lu.assertNil(opened)
                        lu.assertEquals(refusal, "Invalid saved data; writes disabled (no reset).")
                        verify()
                    end)
                    env.math.isfinite, counters.args, counters.pcalls = savedNative, savedArgs, savedCalls
                    nestedOK, nestedWhy = ok, why
                    lu.assertTrue(ok, tostring(why))
                    if outerThrows then
                        error(PRIVATE)
                    end
                end
                return F.IEEE(n)
            end)
        end, outerThrows and "invalid key" or nil, outerThrows and { 2 } or { 2, 0, 7 })
        lu.assertTrue(nestedOK, "nested assertions must succeed even when outer throws: " .. tostring(nestedWhy))
    end
end

local function nativeError(C, env, counters)
    F.Install(env, counters, function()
        error(PRIVATE)
    end)
    local value, why = C.Copy(7)
    lu.assertNil(value)
    lu.assertNil(why:find(PRIVATE, 1, true), "native error privacy")
    lu.assertEquals(F.Class(why), "invalid/cyclic data", "native error classification")
end

function S:testNativePrivacyAndClassificationAssertionsKillFaultsAndRestoreGreen()
    local C, env, counters = F.Isolated()
    nativeError(C, env, counters)
    local original = C.Copy
    for _, fault in ipairs({
        { "leaked native error", PRIVATE, "native error privacy" },
        { "wrong native class", "invalid key", "native error classification" },
    }) do
        K.Kill(lu, fault[1], C, "Copy", function(v)
            local result = original(v)
            return result, fault[2]
        end, function()
            nativeError(C, env, counters)
        end, fault[3])
    end
    nativeError(C, env, counters)
end

local function reject(C, input, reason)
    local verify = F.Unchanged(lu, input)
    local value, why = C.Copy(input)
    lu.assertNil(value, "Copy rejection")
    lu.assertStrContains(why, reason)
    lu.assertNil(C.Open(input), "Open rejection")
    verify()
end

local function owned(C)
    local shared = { nested = { label = "owned" }, flag = false, zero = 0 }
    local input = { a = shared, b = shared, [0] = "zero", [25] = "integer" }
    local output = C.Copy(input)
    lu.assertTrue(F.Equal(output, input), "accepted values preserved")
    lu.assertNotIs(output, input, "root ownership")
    lu.assertNotIs(output.a, shared, "caller ownership")
    lu.assertNotIs(output.a, output.b, "alias expansion")
    lu.assertNotIs(output.a.nested, output.b.nested, "nested alias expansion")
    input.a.nested.label = "caller"
    lu.assertEquals(output.a.nested.label, "owned")
    output.a.nested.label = "candidate"
    lu.assertEquals(output.b.nested.label, "owned")
    lu.assertEquals(shared.nested.label, "caller")
    lu.assertFalse(output.a.flag)
    lu.assertEquals(output.a.zero, 0)
end

local function exact(C)
    local db = { schema = 1, characters = {}, padding = F.Fill({}, 49996) }
    lu.assertEquals(F.Occurrences(db), 50000)
    lu.assertNotNil(C.Copy(db))
    lu.assertIs(C.Open(db), db, "accepted Open")
    db.padding[49997] = 0
    lu.assertEquals(F.Occurrences(db), 50001)
    reject(C, db, "data traversal limit")
end

function T:testFactoryImportIsLazyAndInstancesAreMinimalFresh()
    local loader = assert(loadfile("tests/fixtures/core_validation.lua"))
    setfenv(
        loader,
        setmetatable({
            loadfile = function()
                error("eager addon load", 0)
            end,
        }, { __index = _G })
    )
    local support = loader()
    lu.assertEquals(type(support.Namespace), "function")
    local a, b = F.Namespace(), F.Namespace()
    lu.assertNotIs(a.Core, b.Core)
    lu.assertNil(a.Storage)
    lu.assertNil(a.Dashboard)
    local c = F.Namespace(true)
    lu.assertNotNil(c.Storage)
    lu.assertNotIs(a.Core, c.Core)
end

function T:testIsolatedMathCountersResetAndNamespacesNeverBorrowHostState()
    local host, native = math, rawget(math, "isfinite")
    local C, env, counters, reset = F.Isolated()
    local other, otherEnv, otherCounters = F.Isolated()
    lu.assertNotIs(C, other)
    lu.assertNotIs(env.math, host)
    lu.assertNotIs(env.math, otherEnv.math)
    F.Install(env, counters, function()
        return false
    end)
    lu.assertNil(C.Copy(7))
    lu.assertEquals(other.Copy(7), 7)
    lu.assertEquals(#counters.args, 1)
    lu.assertEquals(#otherCounters.args, 0)
    reset()
    lu.assertEquals(counters.pcalls, 0)
    lu.assertEquals(counters.args, {})
    lu.assertNil(env.math.isfinite)
    lu.assertEquals(C.Copy(7), 7)
    lu.assertIs(math, host)
    lu.assertIs(rawget(math, "isfinite"), native)
end

function T:testNilFalseZeroAndOwnedAliasExpansion()
    local C = F.Namespace().Core
    lu.assertNil(C.Copy(nil))
    lu.assertFalse(C.Copy(false))
    lu.assertEquals(C.Copy(0), 0)
    for _, value in ipairs({ true, "", -3.5 }) do
        lu.assertEquals(C.Copy(value), value)
    end
    owned(C)
end

local function acceptedGraph(C, db)
    local verify = F.Unchanged(lu, db)
    local output, reason = C.Copy(db)
    lu.assertNotNil(output)
    lu.assertNil(reason, "accepted graph reason")
    lu.assertTrue(F.Equal(output, db), "accepted graph contents")
    lu.assertIs(C.Open(db), db)
    verify()
end

function T:testStringKeyTypeMetatableAndCycleDomains()
    local C = F.Namespace().Core
    local cycle, mutual, peer = {}, {}, {}
    cycle.self = cycle
    mutual.peer, peer.peer = peer, mutual
    local variants = {
        { string.rep("s", 4096) },
        { string.rep("s", 4097), "invalid/cyclic data" },
        { { [string.rep("k", 128)] = false } },
        { { [string.rep("k", 129)] = false }, "invalid key" },
        { { [-1] = 0 }, "invalid key" },
        { { [1.5] = 0 }, "invalid key" },
        { { [true] = 0 }, "invalid key" },
        { { [{}] = 0 }, "invalid key" },
        { { [math.huge] = 0 }, "invalid key" },
        { function() end, "invalid/cyclic data" },
        { coroutine.create(function() end), "invalid/cyclic data" },
        { setmetatable({}, {}), "invalid/cyclic data" },
        { setmetatable({}, { __metatable = "locked" }), "invalid/cyclic data" },
        { setmetatable({}, { __metatable = false }) },
        { cycle, "invalid/cyclic data" },
        { mutual, "invalid/cyclic data" },
    }
    for _, variant in ipairs(variants) do
        local db = { schema = 1, characters = {}, extra = variant[1] }
        if variant[2] then
            reject(C, db, variant[2])
        else
            acceptedGraph(C, db)
        end
    end
end

function S:testAcceptedGraphAssertionsKillDroppedKeyAndCorruptedString()
    local C = F.Namespace().Core
    local real = C.Copy
    local key = string.rep("k", 128)
    K.Kill(lu, "omitted accepted key", C, "Copy", function(input)
        local output, why = real(input)
        output.extra[key] = nil
        return output, why
    end, function()
        acceptedGraph(C, { schema = 1, characters = {}, extra = { [key] = false } })
    end, "accepted graph contents")
    K.Kill(lu, "corrupted accepted string", C, "Copy", function(input)
        local output, why = real(input)
        output.extra = string.rep("x", 4096)
        return output, why
    end, function()
        acceptedGraph(C, { schema = 1, characters = {}, extra = string.rep("s", 4096) })
    end, "accepted graph contents")
end

function T:testExactVisitBoundaryInCopyAndOpen()
    exact(F.Namespace().Core)
end

function T:testDepth20AcceptedAnd21Rejected()
    local C = F.Namespace().Core
    local extra = 0
    for _ = 1, 19 do
        extra = { extra }
    end
    local db = { schema = 1, characters = {}, extra = extra }
    lu.assertNotNil(C.Copy(db))
    lu.assertIs(C.Open(db), db)
    db.extra = { extra }
    reject(C, db, "data traversal limit")
end

function T:testSmallAliasesAndExpandedOverbudgetAreCountedPerOccurrence()
    local C = F.Namespace().Core
    owned(C)
    local small = { flag = false, nested = { value = 0 } }
    local accepted = { schema = 1, characters = {}, a = small, b = small }
    local verify = F.Unchanged(lu, accepted)
    lu.assertIs(C.Open(accepted), accepted)
    local output = C.Copy(accepted)
    lu.assertNotIs(output.a, output.b)
    lu.assertNotIs(output.a.nested, output.b.nested)
    lu.assertNotIs(output.a, small)
    verify()
    local shared = F.Fill({}, 1000)
    local db = { schema = 1, characters = {}, aliases = {} }
    for i = 1, 50 do
        db.aliases[i] = shared
    end
    lu.assertEquals(F.Occurrences(db), 50054)
    reject(C, db, "data traversal limit")
end

function S:testOwnershipAndBudgetAssertionsKillFaultsAndRestoreBindings()
    local C = F.Namespace().Core
    K.Kill(lu, "borrowed Copy", C, "Copy", function(v)
        return v
    end, function()
        owned(C)
    end, "root ownership")
    local real = C.Copy
    K.Kill(lu, "collapsed aliases", C, "Copy", function(v)
        local out = real(v)
        out.b = out.a
        return out
    end, function()
        owned(C)
    end, "alias expansion")
    K.Kill(lu, "accepted overbudget", C, "Copy", function(v)
        return real(v) or {}
    end, function()
        exact(C)
    end, "Copy rejection")
    K.Kill(lu, "bypassed Open refusal", C, "Open", function(v)
        return v
    end, function()
        exact(C)
    end, "Open rejection")
    owned(C)
    exact(C)
end

local function equipment(C, key, status, mode, prior)
    local previous = prior
            and {
                attempt = { status = "observed", attemptedAt = 10, source = "fixture" },
                last = F.Last("observed", F.Gear(key, "full"), 10, "fixture"),
            }
        or nil
    local obs = C.Observation(status, F.Gear(key, mode), 30, "fixture", "pending")
    local verify = F.Unchanged(lu, { previous, obs })
    local out = C.MergeEquipment(previous, obs, "new-build", 1)
    verify()
    if status == "observed" and mode == "nil" then
        lu.assertNil(out)
        return
    end
    local last
    if F.Success(status) then
        last = F.Last(status, F.Gear(key, mode), 30, "new-build")
    elseif prior and mode == "same" then
        last = F.Last("observed", F.Gear(key, "full"), 10, "fixture")
    elseif mode ~= "nil" then
        last = F.Last("observed", F.Gear(key, mode), 30, "new-build")
    end
    lu.assertEquals(out, F.Expected(status, last), "equipment record")
    lu.assertNotIs(out, previous, "equipment ownership")
    lu.assertNotIs(out.attempt, obs)
    if out.last and out.last.value then
        lu.assertNotIs(out.last.value, obs.value, "incoming equipment ownership")
        if previous then
            lu.assertNotIs(out.last, previous.last, "prior equipment ownership")
            lu.assertNotIs(out.last.value, previous.last.value, "prior equipment ownership")
        end
    end
end

local function nestedEquipment(C, status)
    local previous = {
        attempt = { status = "observed", attemptedAt = 10, source = "fixture" },
        last = F.Last("observed", F.Gear("tool", "full"), 10, "fixture"),
    }
    local obs = C.Observation(status, F.Gear("tool", "full"), 30, "fixture", "pending")
    local verify = F.Unchanged(lu, { previous, obs })
    local out = assert(C.MergeEquipment(previous, obs, "new-build", 1))
    verify()
    local value, prior, incoming = out.last.value, previous.last.value, obs.value
    -- Exercise both directions, not merely distinct outer records.
    incoming.enchant.id, incoming.stats.ITEM_MOD_MULTICRAFT_SHORT = 11, 12
    prior.enchant.id, prior.stats.ITEM_MOD_MULTICRAFT_SHORT = 21, 22
    lu.assertEquals(value.enchant.id, 0, "nested equipment input isolation")
    lu.assertEquals(value.stats.ITEM_MOD_MULTICRAFT_SHORT, 0, "nested equipment input isolation")
    value.enchant.id, value.stats.ITEM_MOD_MULTICRAFT_SHORT = 31, 32
    lu.assertEquals(incoming.enchant.id, 11, "nested equipment output isolation")
    lu.assertEquals(incoming.stats.ITEM_MOD_MULTICRAFT_SHORT, 12, "nested equipment output isolation")
    lu.assertEquals(prior.enchant.id, 21, "nested equipment output isolation")
    lu.assertEquals(prior.stats.ITEM_MOD_MULTICRAFT_SHORT, 22, "nested equipment output isolation")
end

function T:testPublicEquipmentNestedIncomingAndRetainedValuesAreTwoWayOwned()
    local C = F.Namespace().Core
    nestedEquipment(C, "observed")
    nestedEquipment(C, "unknown")
end

function S:testNestedEquipmentAssertionsKillBorrowedEnchantAndRetainedStats()
    local C = F.Namespace().Core
    local real = C.MergeEquipment
    for _, status in ipairs({ "observed", "unknown" }) do
        K.Kill(lu, "nested public equipment " .. status, C, "MergeEquipment", function(previous, obs, ...)
            local out, why = real(previous, obs, ...)
            if status == "observed" then
                out.last.value.enchant = obs.value.enchant
            else
                out.last.value.stats = previous.last.value.stats
            end
            return out, why
        end, function()
            nestedEquipment(C, status)
        end, "nested equipment input isolation")
    end
end

function T:testEquipmentAll288PublicStatusInstancePriorDomains()
    local C = F.Namespace().Core
    for _, key in ipairs({ "tool", "accessory1", "accessory2", "slot33" }) do
        for _, status in ipairs(F.Statuses) do
            for _, mode in ipairs({ "same", "changed ID", "changed link", "unidentified", "removed", "nil" }) do
                for _, prior in ipairs({ false, true }) do
                    equipment(C, key, status, mode, prior)
                end
            end
        end
    end
end

function T:testGenericFalseIsRetainedWithoutTypedUnspentRules()
    local C = F.Namespace().Core
    local first = C.Merge(nil, C.Observation("observed", false, 10, "fixture"), "fixture", 1)
    lu.assertEquals(first.last, F.Last("observed", false, 10, "fixture"))
    local verify = F.Unchanged(lu, first)
    local nextField = C.Merge(first, C.Observation("unknown", nil, 30, "fixture", "pending"), "new-build", 1)
    lu.assertEquals(nextField, F.Expected("unknown", F.Last("observed", false, 10, "fixture")))
    lu.assertNotIs(nextField.last, first.last)
    verify()
end

function S:testEquipmentAssertionsKillInheritanceTimestampAndOwnershipFaults()
    local C = F.Namespace().Core
    local real = C.MergeEquipment
    local function body(mode)
        equipment(C, "tool", "unknown", mode, true)
    end
    body("same")
    body("changed ID")
    for _, fault in ipairs({
        {
            "stale timestamp",
            "same",
            function(out)
                out.last.observedAt = 30
            end,
        },
        {
            "changed inheritance",
            "changed ID",
            function(out, previous)
                out.last = previous.last
            end,
        },
        {
            "collapsed ownership",
            "same",
            function(out, previous)
                out.last = previous.last
            end,
        },
    }) do
        K.Kill(lu, fault[1], C, "MergeEquipment", function(previous, ...)
            local out = real(previous, ...)
            fault[3](out, previous)
            return out
        end, function()
            body(fault[2])
        end, fault[1] == "collapsed ownership" and "prior equipment ownership" or "equipment record")
    end
    body("same")
    body("changed ID")
end

return { TestCoreValidation = T, TestCoreValidationSensitivity = S }
