local lu = ...
local F = assert(loadfile("tests/fixtures/core_validation.lua"))()
local H = assert(loadfile("tests/fixtures/cooking_enchant.lua"))()
local T = {}
local function allow()
    return true
end
local function job(limit, work)
    return {
        status = "running",
        steps = 0,
        Step = function(self)
            self.steps = self.steps + 1
            if work then
                work()
            end
            if limit and self.steps == limit then
                self.status = "complete"
            end
        end,
    }
end
local function absorbing(b, j, expected, reason)
    lu.assertEquals(b.status, "failed", "failed closed")
    lu.assertEquals(type(reason), "string", "sanitized reason")
    lu.assertNil(reason:find("PRIVATE_", 1, true), "private payload")
    lu.assertEquals(j.steps, expected, "failure work")
    local frames = b.work.frames
    local ok, again = b:Step(j, allow)
    lu.assertFalse(ok, "absorbing failure")
    lu.assertEquals(again, reason, "stable reason")
    lu.assertEquals(j.steps, expected, "no recovery work")
    lu.assertEquals(b.work.frames, frames, "no recovery frame")
end
local function caps(S)
    local alternate = 0
    local b = S.NewFrameBatch({
        debugprofilestop = function()
            return 0
        end,
        GetTimePreciseSec = function()
            alternate = alternate + 1
            return 0
        end,
    })
    local j = job(33)
    for i, n in ipairs({ 16, 16, 1 }) do
        local ok, units = b:Step(j, allow)
        lu.assertTrue(ok, "cap success")
        lu.assertEquals(units, n, "exact unit cap")
        lu.assertEquals(b.work.lastSteps, n, "last units")
        lu.assertEquals(b.status, i == 3 and "terminal" or "unit-cap", "cap status")
    end
    lu.assertEquals(j.steps, 33, "terminal units")
    lu.assertEquals(b.work.frames, 3)
    lu.assertEquals(b.work.steps, 33)
    lu.assertEquals(b.work.maxSteps, 16)
    lu.assertEquals(b.mode, "profile-ms", "profile selection")
    lu.assertEquals(alternate, 0, "no alternate clock")
    b, j = S.NewFrameBatch({}), job(10)
    local ok, n = b:Step(j, allow)
    lu.assertTrue(ok)
    lu.assertEquals(n, 1, "clockless one unit")
    lu.assertEquals(j.steps, 1, "clockless work")
    lu.assertEquals(b.status, "clockless-one-step")
    lu.assertEquals(b.mode, "clockless-one-step")
    lu.assertNil(b.work.lastElapsed, "clockless elapsed")
end
local function budget(S, seconds, cost, expected)
    local ms = 0
    local b = S.NewFrameBatch({
        [seconds and "GetTimePreciseSec" or "debugprofilestop"] = function()
            return seconds and ms / 1000 or ms
        end,
    })
    local j = job(nil, function()
        ms = ms + cost
    end)
    local ok, n = b:Step(j, allow)
    lu.assertTrue(ok)
    lu.assertEquals(n, expected, "budget units")
    lu.assertEquals(j.steps, expected, "indivisible work")
    lu.assertEquals(b.work.lastElapsed, cost * expected, "elapsed milliseconds")
    lu.assertEquals(b.work.steps, expected)
    lu.assertEquals(b.work.frames, 1)
    lu.assertEquals(b.work.maxSteps, expected)
    lu.assertEquals(b.status, "budget")
    lu.assertEquals(b.mode, seconds and "precise-seconds" or "profile-ms")
end
local function preunit(S)
    local reads = 0
    local b = S.NewFrameBatch({
        debugprofilestop = function()
            reads = reads + 1
            return reads == 1 and 0 or 2
        end,
    })
    local j = job()
    local ok, n = b:Step(j, allow)
    lu.assertTrue(ok)
    lu.assertEquals(n, 0, "preunit budget")
    lu.assertEquals(j.steps, 0)
    lu.assertEquals(b.status, "budget")
end
local failures = { "nil", "false", "string", "nan", "infinity", "throw", "backward", "seconds", "elapsed" }
local function invalid(S, mode)
    local reads, alternate, ms = 0, 0, -1e308
    local function clock()
        reads = reads + 1
        if mode == "seconds" then
            return 1e308
        elseif mode == "elapsed" then
            return ms
        elseif reads < 3 then
            return 10
        elseif mode == "nil" then
            return nil
        elseif mode == "false" then
            return false
        elseif mode == "string" then
            return "10"
        elseif mode == "nan" then
            return 0 / 0
        elseif mode == "infinity" then
            return math.huge
        elseif mode == "throw" then
            error("PRIVATE_CLOCK")
        end
        return 9
    end
    local env = {
        debugprofilestop = clock,
        GetTimePreciseSec = function()
            alternate = alternate + 1
            return 10
        end,
    }
    if mode == "seconds" then
        env.debugprofilestop, env.GetTimePreciseSec = nil, clock
    end
    local b = S.NewFrameBatch(env)
    local j = job(nil, function()
        ms = 1e308
    end)
    local ok, why = b:Step(j, allow)
    lu.assertFalse(ok, "selected clock rejected")
    lu.assertEquals(alternate, 0, "no alternate clock")
    absorbing(b, j, mode == "seconds" and 0 or 1, why)
end
local function guards(S)
    local b = S.NewFrameBatch({
        debugprofilestop = function()
            return 0
        end,
    })
    local safe = false
    local j = job(nil, function()
        safe = false
    end)
    local function guard()
        return safe
    end
    local ok, n = b:Step(j, guard)
    lu.assertTrue(ok)
    lu.assertEquals(n, 0, "initial guard")
    lu.assertEquals(b.status, "paused")
    safe = true
    ok, n = b:Step(j, guard)
    lu.assertTrue(ok)
    lu.assertEquals(n, 1, "postunit guard")
    lu.assertEquals(b.status, "paused")
    safe = true
    lu.assertTrue(b:Step(j, guard))
    lu.assertEquals(j.steps, 2, "permission resumes")
end
local function reentry(S, mode)
    local b, j, reached, nestedOK, nestedWhy
    local function nested()
        reached = true
        nestedOK, nestedWhy = b:Step(j, allow)
    end
    b = S.NewFrameBatch({
        debugprofilestop = function()
            if mode == "clock" then
                nested()
            end
            return 0
        end,
    })
    j = job(nil, function()
        if mode == "job" then
            nested()
        elseif mode == "jobError" then
            reached = true
            error("PRIVATE_JOB")
        end
    end)
    local ok, why = b:Step(j, function()
        if mode == "guard" then
            nested()
        elseif mode == "guardError" then
            reached = true
            error("PRIVATE_GUARD")
        end
        return true
    end)
    -- Deliberately outside Storage's protected callbacks: assertions cannot be swallowed.
    lu.assertTrue(reached, "callback reached")
    if mode ~= "guardError" and mode ~= "jobError" then
        lu.assertFalse(nestedOK, "nested refused")
        lu.assertEquals(type(nestedWhy), "string")
    end
    lu.assertFalse(ok, "reentry rejected")
    absorbing(b, j, (mode == "job" or mode == "jobError") and 1 or 0, why)
end
function T.test_caps_and_clockless()
    caps(F.Namespace(true).Storage)
end
function T.test_budget_boundaries()
    local S = F.Namespace(true).Storage
    budget(S, false, 0.5, 4)
    budget(S, true, 0.5, 4)
    budget(S, false, 7, 1)
    preunit(S)
end
function T.test_clock_failures_and_cross_frame_monotonicity()
    local S = F.Namespace(true).Storage
    for _, mode in ipairs(failures) do
        invalid(S, mode)
    end
    local ms = 100
    local b, j =
        S.NewFrameBatch({
            debugprofilestop = function()
                return ms
            end,
        }), job()
    lu.assertTrue(b:Step(j, allow))
    ms = 99
    local ok, why = b:Step(j, allow)
    lu.assertFalse(ok)
    absorbing(b, j, 16, why)
end
function T.test_guards_and_reentry()
    local S = F.Namespace(true).Storage
    guards(S)
    for _, mode in ipairs({ "clock", "guard", "job", "guardError", "jobError" }) do
        reentry(S, mode)
    end
end
function T.test_fault_sensitivity()
    local S = F.Namespace(true).Storage
    local original = S.NewFrameBatch
    local function kill(id, body, mutate, marker)
        H.Kill(lu, id, S, "NewFrameBatch", function(env)
            local b = original(env)
            mutate(b, env)
            return b
        end, body, marker)
    end
    local function after(fn)
        return function(b)
            local step = b.Step
            b.Step = function(self, ...)
                local ok, n = step(self, ...)
                return fn(self, ok, n, ...)
            end
        end
    end
    kill(
        "cap 15",
        function()
            caps(S)
        end,
        after(function(_, ok, n)
            return ok, n == 16 and 15 or n
        end),
        "exact unit cap"
    )
    kill(
        "clockless extra work",
        function()
            caps(S)
        end,
        after(function(b, ok, n, j)
            if b.mode == "clockless-one-step" then
                j:Step()
                return ok, n + 1
            end
            return ok, n
        end),
        "clockless one unit"
    )
    for _, seconds in ipairs({ false, true }) do
        kill(
            "budget " .. tostring(seconds),
            function()
                budget(S, seconds, 0.5, 4)
            end,
            after(function(_, ok, n)
                return ok, n + 1
            end),
            "budget units"
        )
    end
    kill(
        "overshoot hidden",
        function()
            budget(S, false, 7, 1)
        end,
        after(function(b, ok, n)
            b.work.lastElapsed = 2
            return ok, n
        end),
        "elapsed milliseconds"
    )
    kill(
        "preunit work",
        function()
            preunit(S)
        end,
        after(function(_, ok, n)
            return ok, n + 1
        end),
        "preunit budget"
    )
    kill("alternate selected clock", function()
        caps(S)
    end, function(_, env)
        env.GetTimePreciseSec()
    end, "no alternate clock")
    H.Kill(lu, "seconds treated as milliseconds", S, "NewFrameBatch", function(env)
        local seconds = env.GetTimePreciseSec
        return original({ debugprofilestop = seconds })
    end, function()
        budget(S, true, 0.5, 4)
    end, "budget units")
    H.Kill(lu, "clockless upgraded to batching", S, "NewFrameBatch", function(env)
        if not env.debugprofilestop and not env.GetTimePreciseSec then
            env.debugprofilestop = function()
                return 0
            end
        end
        return original(env)
    end, function()
        caps(S)
    end, "clockless one unit")
    kill(
        "clock failure accepted",
        function()
            invalid(S, "throw")
        end,
        after(function(_, _, n)
            return true, n
        end),
        "selected clock rejected"
    )
    kill(
        "private clock leak",
        function()
            invalid(S, "throw")
        end,
        after(function(_, ok)
            return ok, "PRIVATE_CLOCK"
        end),
        "private payload"
    )
    kill("failed batch recovery", function()
        invalid(S, "nil")
    end, function(b)
        local step, calls = b.Step, 0
        b.Step = function(self, ...)
            calls = calls + 1
            if calls > 1 then
                return true, 0
            end
            return step(self, ...)
        end
    end, "absorbing failure")
    kill("guard ignored", function()
        guards(S)
    end, function(b)
        local step = b.Step
        b.Step = function(self, j)
            return step(self, j, allow)
        end
    end, "initial guard")
    kill("postunit guard ignored", function()
        guards(S)
    end, function(b)
        local step = b.Step
        b.Step = function(self, j, guard)
            local permitted = guard()
            return step(self, j, function()
                return permitted
            end)
        end
    end, "postunit guard")
    for _, mode in ipairs({ "clock", "guard", "job" }) do
        kill("work after " .. mode .. " reentry", function()
            reentry(S, mode)
        end, function(b)
            local step, depth, injecting = b.Step, 0, false
            b.Step = function(self, j, guard)
                depth = depth + 1
                local ok, n = step(self, j, guard)
                depth = depth - 1
                if depth == 0 and not ok and not injecting then
                    injecting = true
                    j:Step()
                    injecting = false
                end
                return ok, n
            end
        end, "failure work")
    end
end
return T
