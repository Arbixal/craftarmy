local lu = ...
local F = assert(loadfile("tests/fixtures/startup_recovery.lua"))()
local T, Sensitivity = {}, {}
local boundaries = {
    "owner",
    "revision",
    "flat-options",
    "flat-context",
    "matches",
    "shown",
    "combat",
    "clock",
    "integer",
}
local clockModes = {
    { "nil" },
    { "missing" },
    { "throw" },
    { "nan", 0 / 0 },
    { "positive-infinity", math.huge },
    { "negative-infinity", -math.huge },
    { "negative", -1 },
    { "fraction", 200.5 },
    { "false", false },
    { "string", "200" },
    { "table", {} },
    { "zero", 0, true },
    { "integer", 200, true },
}

local function denied(c, marker)
    lu.assertNotEquals(c.Admit(), true, marker)
end

function T:testSupportImportIsLazyAndEveryNamespaceAndRecordIsFresh()
    local loader = assert(loadfile("tests/fixtures/startup_recovery.lua"))
    local env = setmetatable({
        loadfile = function()
            error("support import loaded addon", 0)
        end,
    }, { __index = _G })
    setfenv(loader, env)
    local ok, support = pcall(loader)
    env.loadfile = nil
    lu.assertTrue(ok, "lazy support import")
    local a, b = support.Case(), support.Case()
    for _, key in ipairs({ "Core", "Storage", "Data", "ViewModel", "Dashboard" }) do
        lu.assertNotIs(a.ns[key], b.ns[key], "fresh module " .. key)
    end
    for _, key in ipairs({ "SelfTests", "Commands", "Collectors", "Knowledge" }) do
        lu.assertNil(a.ns[key], "no eager subsystem " .. key)
    end
    lu.assertNotIs(a.q, b.q)
    lu.assertNotIs(a.q.options, b.q.options)
    lu.assertNotIs(a.s, b.s)
    a.q.options.family = "changed"
    a.s.owner = false
    lu.assertEquals(b.q.options.family, "all")
    lu.assertTrue(b.Admit(), "independent clean namespace")
end

function T:testValidAdmissionExactCallbackOrderArgumentsAndNoRecordWrites()
    local c = F.Case()
    local options, contextOptions, values, db = c.q.options, c.q.contextOptions, c.q.values, c.q.db
    lu.assertTrue(c.Admit(), "valid admission")
    lu.assertEquals(c.s.events, {
        "owner",
        "revision",
        "owner",
        "owner",
        "flat-options",
        "owner",
        "revision",
        "owner",
        "owner",
        "flat-context",
        "owner",
        "revision",
        "owner",
        "owner",
        "revision",
        "owner",
        "revision",
        "owner",
        "owner",
        "matches",
        "owner",
        "revision",
        "owner",
        "owner",
        "shown",
        "owner",
        "revision",
        "owner",
        "owner",
        "combat",
        "owner",
        "revision",
        "owner",
        "owner",
        "clock",
        "owner",
        "revision",
        "owner",
        "owner",
        "integer",
        "owner",
        "revision",
        "owner",
        "owner",
    }, "ordered admission callbacks")
    lu.assertEquals(c.s.calls.owner, 27)
    lu.assertEquals(c.s.calls.revision, 10)
    lu.assertIs(c.s.args.revision[1], db)
    lu.assertIs(c.s.args["flat-options"][1], options)
    lu.assertIs(c.s.args["flat-context"][1], contextOptions)
    lu.assertIs(c.s.args["flat-context"][2], values)
    lu.assertIs(c.s.args.matches[1], c.q.context)
    lu.assertIs(c.s.args.shown[1], c.q.frame)
    lu.assertIs(c.s.args.clock[1], c.collector)
    lu.assertEquals(c.s.args.integer, { n = 2, 200, 0 })
    lu.assertIs(c.q.options, options)
    lu.assertIs(c.q.contextOptions, contextOptions)
    lu.assertIs(c.q.values, values)
    lu.assertIs(c.q.db, db)
    lu.assertEquals(options, { family = "all", descending = false, guid = "unit-guid" })
    lu.assertEquals(contextOptions, options)
    lu.assertEquals(values, options)
    lu.assertNil(next(db), "no saved observations acquired or written")
end

function T:testCompleteThirteenModeClockAdmissionDomain()
    for _, mode in ipairs(clockModes) do
        local c = F.Case()
        c.s.clock = mode[2]
        if mode[1] == "missing" then
            c.collector.Now = nil
        elseif mode[1] == "throw" then
            c.s.actions.clock = function()
                error("fixture clock error", 0)
            end
        end
        local ok, result = pcall(c.Admit)
        lu.assertTrue(ok, "protected admission clock " .. mode[1])
        lu.assertEquals(result == true, mode[3] == true, "clock admission " .. mode[1])
        lu.assertEquals(c.s.calls.clock or 0, mode[1] == "missing" and 0 or 1, "one clock query " .. mode[1])
        lu.assertEquals(c.s.calls.integer or 0, (mode[1] == "missing" or mode[1] == "throw") and 0 or 1)
    end
end

function T:testValidationThrowsKeepTheirOriginalProtectedBoundary()
    for _, name in ipairs(boundaries) do
        local c = F.Case()
        c.s.actions[name] = function()
            error("fixture boundary " .. name, 0)
        end
        local ok, result = pcall(c.Admit)
        lu.assertEquals(ok, name == "clock" or name == "integer", "throw boundary " .. name)
        if ok then
            lu.assertNotEquals(result, true, "protected throw never admits " .. name)
        else
            lu.assertStrContains(result, "fixture boundary " .. name)
        end
        lu.assertEquals(c.s.calls[name], 1, "no boundary retry " .. name)
    end
end

function T:testEveryOwnerCheckCanRevokeAdmissionWithoutLaterCallbacks()
    for at = 1, 27 do
        local c = F.Case()
        c.s.actions.owner = function()
            if c.s.calls.owner == at then
                c.s.owner = false
            end
        end
        denied(c, "owner revocation " .. at)
        lu.assertEquals(c.s.calls.owner, at, "no later owner callback " .. at)
        lu.assertTrue((c.s.calls.clock or 0) <= 1)
    end
end

function T:testEachDependencyReentryRevokesBeforeAdmission()
    for _, name in ipairs(boundaries) do
        local c = F.Case()
        c.s.actions[name] = function()
            c.s.owner = false
        end
        denied(c, "post-callback owner admission " .. name)
        lu.assertEquals(c.s.calls[name], 1, "no reentrant dependency retry " .. name)
    end
end

function T:testCapturedReaderAndEveryRevisionReadAreChecked()
    for at = 1, 10 do
        local c = F.Case()
        local real = c.q.revisionReader
        c.q.revisionReader = function(db)
            local value = real(db)
            return c.s.calls.revision == at and value + 1 or value
        end
        denied(c, "captured reader mismatch " .. at)
        lu.assertTrue(c.s.calls.revision <= at + 1, "bounded reader rejection " .. at)
    end
    local c = F.Case()
    local captured, reads = c.ns.Storage.Revision, 0
    c.callbacks.ownerCurrent = function()
        return c.ns.Storage.Revision == captured
    end
    c.ns.Storage.Revision = function()
        reads = reads + 1
        error("opaque replacement reader executed", 0)
    end
    denied(c, "replacement reader owner rejection")
    lu.assertEquals(reads, 0)
    lu.assertNil(c.s.calls.revision, "owner loss precedes captured reader too")
end

function T:testFailedProvidersAndTruthinessVersusStrictShown()
    for _, label in ipairs({ "flat-options", "flat-context", "matches" }) do
        local c = F.Case()
        if label == "matches" then
            c.s.matches = false
        elseif label == "flat-options" then
            c.s.flatOptions = false
        else
            c.s.flatContext = false
        end
        denied(c, "failed provider " .. label)
        lu.assertEquals(c.s.calls[label], 1)
    end
    for _, shown in ipairs({ false, 0, "true", {} }) do
        local c = F.Case()
        c.s.shown = shown
        denied(c, "shown must be exactly true")
        lu.assertNil(c.s.calls.clock)
    end
    local c = F.Case()
    c.s.shown = nil
    denied(c, "nil visibility")
    for _, blocked in ipairs({ true, 0, "", {} }) do
        c = F.Case()
        c.s.blocked = blocked
        denied(c, "truthy combat blocks")
    end
    c = F.Case()
    c.s.blocked = nil
    c.callbacks.ownerCurrent = function()
        return 0
    end
    c.s.flatOptions, c.s.flatContext, c.s.matches = "valid", 0, "match"
    c.ns.Core.Integer = function()
        return 0
    end
    lu.assertTrue(c.Admit(), "non-strict predicates retain Lua truthiness")
end

function T:testFailedProviderStillRunsPostCallbackCurrentGuard()
    local c = F.Case()
    c.s.flatOptions = false
    c.s.actions.owner = function()
        if c.s.calls.owner == 4 then
            error("post-callback owner check", 0)
        end
    end
    local ok, why = pcall(c.Admit)
    lu.assertFalse(ok, "failed callback result does not bypass current guard")
    lu.assertStrContains(why, "post-callback owner check")
end

function T:testLateSourceAndSameReferenceOptionsDriftAtEveryBoundary()
    for _, name in ipairs(boundaries) do
        for _, mode in ipairs({ "source", "options", "context-options" }) do
            local c = F.Case()
            local options, contextOptions = c.q.options, c.q.contextOptions
            c.s.actions[name] = function()
                if mode == "source" then
                    c.s.sourceRevision = 18
                elseif mode == "options" then
                    c.q.options.descending = true
                else
                    c.q.contextOptions.descending = true
                end
            end
            denied(c, "late drift " .. name .. "/" .. mode)
            lu.assertIs(c.q.options, options)
            lu.assertIs(c.q.contextOptions, contextOptions)
        end
    end
end

function T:testRawMapsTypesMetatablesAndBidirectionalDriftReject()
    for _, field in ipairs({ "values", "options", "contextOptions" }) do
        for _, bad in ipairs({ false, 1, "table", function() end }) do
            local c = F.Case()
            c.q[field] = bad
            denied(c, "raw map type " .. field)
            if field == "options" and bad == false then
                -- Original and/or selection falls through to contextOptions here;
                -- the typed flat comparator still rejects false/nil q.options.
                lu.assertEquals(c.s.calls["flat-options"], 1)
            else
                lu.assertNil(c.s.calls["flat-options"])
            end
        end
        local c = F.Case()
        c.q[field] = nil
        denied(c, "nil map " .. field)
        if field == "options" then
            lu.assertEquals(c.s.calls["flat-options"], 1)
        else
            lu.assertNil(c.s.calls["flat-options"])
        end
        c = F.Case()
        setmetatable(c.q[field], {
            __index = function()
                error("raw admission invoked metamethod", 0)
            end,
        })
        denied(c, "metatable map " .. field)
        c = F.Case()
        setmetatable(c.q[field], { __metatable = false })
        denied(c, "hidden-false metatable map " .. field)
        c = F.Case()
        c.q[field].extra = "drift"
        denied(c, "extra raw key " .. field)
        c = F.Case()
        c.q[field].guid = nil
        denied(c, "missing raw key " .. field)
    end
end

function T:testRawKeyValueAndSixteenEntryPolicyWithoutNumericRedesign()
    for _, key in ipairs({ true, {}, function() end }) do
        local c = F.Case()
        F.Options(c, { [key] = "same" })
        denied(c, "nonprimitive raw key")
    end
    for _, value in ipairs({ {}, function() end, coroutine.create(function() end) }) do
        local c = F.Case()
        F.Options(c, { key = value })
        denied(c, "nonprimitive raw value")
    end
    local c = F.Case()
    F.Options(c, { [1.5] = false, [math.huge] = math.huge, text = "", zero = 0 })
    lu.assertTrue(c.Admit(), "primitive raw policy does not add finite/integer restrictions")
    c = F.Case()
    F.Options(c, { value = 0 / 0 })
    denied(c, "NaN raw value never equals its captured value")
    for _, count in ipairs({ 0, 16, 17 }) do
        c = F.Case()
        local values = {}
        for i = 1, count do
            values[i] = i
        end
        F.Options(c, values)
        lu.assertEquals(c.Admit() == true, count <= 16, "raw entry boundary " .. count)
    end
end

function Sensitivity:testDependencyFaultsKillOrdinaryAssertionsAndRestore()
    local c = F.Case()
    c.s.clock = 200.5
    F.Kill(lu, "R01-fraction", c.ns.Core, "Integer", function()
        return true
    end, function()
        c.Reset()
        denied(c, "fractional clock rejected")
    end, "fractional clock rejected")
    c = F.Case()
    c.s.actions.matches = function()
        c.s.owner = false
    end
    F.Kill(lu, "R02-owner", c.callbacks, "ownerCurrent", function()
        return true
    end, function()
        c.Reset()
        c.s.owner = true
        denied(c, "post-callback stale owner rejected")
    end, "post-callback stale owner rejected")
    c = F.Case()
    c.s.sourceRevision = 18
    F.Kill(lu, "R03-revision", c.q, "revisionReader", function()
        return 17
    end, function()
        c.Reset()
        denied(c, "changed source revision rejected")
    end, "changed source revision rejected")
    c = F.Case()
    c.s.matches = false
    F.Kill(lu, "R04-match", c.callbacks, "matches", function()
        return true
    end, function()
        c.Reset()
        denied(c, "failed context match rejected")
    end, "failed context match rejected")
    c = F.Case()
    c.q.options = false
    F.Kill(lu, "R05-false-options", c.callbacks, "flatEqual", function()
        return true
    end, function()
        c.Reset()
        denied(c, "raw map type options")
    end, "raw map type options")
end

function Sensitivity:testFaultHarnessRejectsRuntimeWrongAssertionAndSurvivorWithRestoration()
    for _, fault in ipairs({ "runtime", "wrong-assertion", "survivor" }) do
        local c = F.Case()
        c.s.clock = 200.5
        local original = c.ns.Core.Integer
        local replacement = fault == "survivor" and original
            or function()
                if fault == "runtime" then
                    -- Integer itself is protected, so force an unprotected callback error too.
                    c.s.actions.owner = function()
                        error("fixture setup/runtime error", 0)
                    end
                end
                return true
            end
        local ok, why = pcall(F.Kill, lu, "rejected " .. fault, c.ns.Core, "Integer", replacement, function()
            c.Reset()
            denied(c, "ordinary clock assertion")
        end, fault == "wrong-assertion" and "wrong marker" or "ordinary clock assertion")
        lu.assertFalse(ok, "invalid fault evidence refused " .. fault)
        lu.assertStrContains(why, lu.FAILURE_PREFIX)
        lu.assertIs(c.ns.Core.Integer, original)
        c.s.actions.owner = nil
        denied(c, "clean clock rejection after invalid fault probe")
    end
end

return { TestStartupRecoveryAdmission = T, TestStartupRecoverySensitivity = Sensitivity }
