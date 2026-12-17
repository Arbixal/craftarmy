-- K7 oversized-data safety: fixture recipes, not a validation algorithm.
local F = assert(loadfile("tests/fixtures/core_validation.lua"))()
local O = { F = F, Private = "K7_PRIVATE_NATIVE_PAYLOAD" }
local hostMath, hostNative = math, rawget(math, "isfinite")

function O.Array(n, value)
    local t = {}
    for i = 1, n do
        t[i] = value == nil and 0 or value
    end
    return t
end

function O.Own(t)
    local n = 0
    for _ in next, t do
        n = n + 1
    end
    return n
end

function O.Chain(t, n)
    for _ = 1, n do
        t = { t }
    end
    return t
end

function O.Holey(lu)
    local t = O.Array(50000)
    for i = 1, 32000 do
        t[i] = nil
    end
    lu.assertTrue(#t >= 50000, "original sparse high-length fixture")
    lu.assertEquals(O.Own(t), 18000)
    return t
end

-- Explicit recipes emit native arguments lazily. Sibling order is the host's
-- pairs order, never an assumed ascending array order. A rejected final edge
-- contributes key/lower-bound calls but no numeric leaf call.
function O.Leaves(t, accepted, rejectedEdge)
    return function(emit)
        local n = 0
        for k, v in pairs(t) do
            n = n + 1
            if n > accepted then
                if rejectedEdge then
                    emit(k)
                    emit(0)
                end
                break
            end
            emit(k)
            emit(0)
            emit(v)
        end
    end
end

function O.Wrap(recipe, n)
    return function(emit)
        for _ = 1, n do
            emit(1)
            emit(0)
        end
        recipe(emit)
    end
end

function O.Siblings(t, recipes)
    return function(emit)
        for k in pairs(t) do
            emit(k)
            emit(0)
            recipes[k](emit)
        end
    end
end

function O.None() end

function O.Fresh()
    local C, env, counters = F.Isolated()
    local trace = { calls = 0, hinted = 0, tables = {} }
    env.next = function(t, k)
        trace.calls = trace.calls + 1
        trace.tables[t] = true
        if getmetatable(t) == nil and #t >= 50000 then
            trace.hinted = trace.hinted + 1
        end
        return next(t, k)
    end
    return C, env, counters, trace
end

-- No assertions inside production pcall or callbacks: mismatches are state.
-- Do not use Install's growing args array for the large streams.
function O.Stream(env, counters, recipe, behavior)
    local expected
    local state = {}
    function state.Reset()
        expected = coroutine.create(function()
            recipe(coroutine.yield)
        end)
        state.calls, state.mismatch = 0, nil
    end
    state.Reset()
    env.math.isfinite = function(n)
        state.calls = state.calls + 1
        local ok, want = coroutine.resume(expected)
        if not ok or coroutine.status(expected) == "dead" or n ~= want then
            state.mismatch = state.mismatch or state.calls
        end
        return (behavior or F.IEEE)(n, state.calls)
    end
    counters.args = {}
    function state.Verify(lu, count)
        lu.assertNil(state.mismatch, "native argument/order mismatch")
        local ok, extra = coroutine.resume(expected)
        lu.assertTrue(ok, "expected stream completes")
        lu.assertNil(extra, "native stream consumed")
        lu.assertEquals(coroutine.status(expected), "dead")
        lu.assertEquals(state.calls, count, "native count")
    end
    return state
end

function O.Host(lu)
    lu.assertIs(math, hostMath)
    lu.assertIs(rawget(math, "isfinite"), hostNative)
end

local function context(spec)
    local C, env, counters, trace = O.Fresh()
    local stream = O.Stream(env, counters, spec.recipe or O.None, spec.behavior)
    return { C = C, env = env, counters = counters, trace = trace, stream = stream }
end

function O.Case(lu, spec, instance)
    local ctx = instance or context(spec)
    local C, counters, trace, stream = ctx.C, ctx.counters, ctx.trace, ctx.stream
    local unchanged = F.Unchanged(lu, spec.input)
    counters.pcalls, counters.args = 0, {}
    trace.calls, trace.hinted, trace.tables = 0, 0, {}
    stream.Reset() -- Reset observations, never replace a possibly damaged binding.
    local value, why = C.Copy(spec.input)
    lu.assertEquals(F.Class(why), spec.error, spec.name)
    lu.assertFalse(why ~= nil and why:find(O.Private, 1, true) ~= nil, "sanitized")
    lu.assertEquals(counters.pcalls, 1, "one outer protected call")
    stream.Verify(lu, spec.native or 0)
    if spec.error then
        lu.assertNil(value, "no partial output")
    else
        lu.assertEquals(value, spec.expected or spec.input, "authored fixture value")
        lu.assertNotIs(value, spec.input, "owned result")
    end
    if spec.raw then
        lu.assertEquals(trace.calls, spec.raw, "raw-search calls")
    end
    if spec.hinted then
        lu.assertEquals(trace.hinted, spec.hinted, "confirmed hinted probes")
    end
    if spec.tables then
        lu.assertEquals(O.Own(trace.tables), spec.tables, "searched table bound")
    end
    unchanged()
    if spec.check then
        spec.check(value)
    end
    O.Host(lu)
    return value
end

function O.Sensitivity(lu, spec, fault, needle)
    local ctx = context(spec)
    local C, env = ctx.C, ctx.env
    local originalCopy, originalApply = C.Copy, C.Apply
    local originalNext, originalPcall = env.next, env.pcall
    local originalMath, originalNative = env.math, env.math.isfinite
    local cleanup = fault(C, env, ctx.counters, ctx.trace)
    local ok, why = pcall(O.Case, lu, spec, ctx)
    if cleanup then
        cleanup()
    end
    lu.assertFalse(ok, "intended ordinary assertion must be RED")
    lu.assertTrue(tostring(why):find(needle, 1, true) ~= nil, tostring(why))
    lu.assertIs(C.Copy, originalCopy, "restored Copy binding")
    lu.assertIs(C.Apply, originalApply, "restored Apply binding")
    lu.assertIs(env.next, originalNext, "restored next binding")
    lu.assertIs(env.pcall, originalPcall, "restored pcall binding")
    lu.assertIs(env.math, originalMath, "restored math binding")
    lu.assertIs(env.math.isfinite, originalNative, "restored native binding")
    O.Case(lu, spec, ctx) -- Identical ordinary assertions, same restored instance.
end

return O
