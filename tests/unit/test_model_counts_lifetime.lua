-- Kept at the existing owned path; this now tests public-boundary instrumentation,
-- not private-upvalue lifetime or a production crash fix.
local lu = ...
local modelCounts = assert(loadfile("tests/fixtures/display_counts.lua"))()
local T = {}

local function pack(...)
    return { n = select("#", ...), ... }
end

local function sameValues(actual, expected, label)
    lu.assertEquals(actual.n, expected.n, label .. " arity")
    for index = 1, expected.n do
        lu.assertIs(actual[index], expected[index], label .. " value " .. index)
    end
end

local function fixture()
    local f = {
        ns = { Storage = {}, ViewModel = {} },
        received = {},
        token = {},
        answer = {},
        sentinel = {},
        records = 3,
        catalogues = 2,
        output = true,
    }
    f.display = { work = { records = 7, catalogues = 11 } }
    f.strict = {}
    local function called(key, ...)
        f.received[key] = pack(...)
        if f.throw == key then
            error(f.sentinel, 0)
        end
    end
    local function response()
        if f.failed then
            return nil, "refused", false, nil
        end
        return nil, false, f.answer, nil
    end
    function f.display:Step(...)
        called("displayStep", self, ...)
        if not f.failed then
            self.record = f.output and f.answer or nil
            self.work.records = self.work.records + f.records
            self.work.catalogues = self.work.catalogues + f.catalogues
        end
        return response()
    end
    function f.strict:Step(...)
        called("strictStep", self, ...)
        if not f.failed then
            self.item = f.output and f.answer or nil
        end
        return response()
    end
    function f.display:RequestRecord(...)
        called("request", self, ...)
        return response()
    end
    for _, key in ipairs({ "NewDisplayIterator", "NewIterator" }) do
        f.ns.Storage[key] = function(...)
            called(key, ...)
            if f.failed then
                return nil, "refused", false, nil
            end
            return key == "NewDisplayIterator" and f.display or f.strict, nil, false, f.answer, nil
        end
    end
    for _, key in ipairs({ "Row", "Active", "Read" }) do
        (key == "Row" and f.ns.ViewModel or f.ns.Storage)[key] = function(...)
            called(key, ...)
            return response()
        end
    end
    f.originals = {
        NewDisplayIterator = f.ns.Storage.NewDisplayIterator,
        NewIterator = f.ns.Storage.NewIterator,
        Row = f.ns.ViewModel.Row,
        Active = f.ns.Storage.Active,
        Read = f.ns.Storage.Read,
        displayStep = f.display.Step,
        strictStep = f.strict.Step,
        request = f.display.RequestRecord,
    }
    return f
end

local function restored(f)
    for _, key in ipairs({ "NewDisplayIterator", "NewIterator", "Row", "Active", "Read" }) do
        lu.assertIs((key == "Row" and f.ns.ViewModel or f.ns.Storage)[key], f.originals[key], "restored " .. key)
    end
    lu.assertIs(f.display.Step, f.originals.displayStep, "retained display Step restored")
    lu.assertIs(f.strict.Step, f.originals.strictStep, "retained strict Step restored")
    lu.assertIs(f.display.RequestRecord, f.originals.request, "retained RequestRecord restored")
end

local function snapshot(s)
    local out = {}
    for key, value in pairs(s) do
        out[key] = value
    end
    return out
end

local function reset(s)
    for key in pairs(s) do
        s[key] = 0
    end
end

local function zeroWork(s)
    lu.assertEquals(s.directory, 0, "zero-work constructor")
    lu.assertEquals(s.requests, 0, "zero-work request")
    lu.assertEquals(s.expanded, 0, "zero-work expansion")
    lu.assertEquals(s.Row, 0, "zero-work Row")
end

local function reuse(f)
    f.throw, f.failed = nil, false
    local s = modelCounts(f.ns, function(state)
        zeroWork(state)
        local display = f.ns.Storage.NewDisplayIterator()
        display:RequestRecord()
        display:Step()
        f.ns.ViewModel.Row()
        f.ns.Storage.Active()
        f.ns.Storage.Read()
    end)
    lu.assertEquals(s.directory, 1, "fresh reuse directory")
    lu.assertEquals(s.requests, 1, "fresh reuse request")
    lu.assertEquals(s.expanded, 1, "fresh reuse output")
    lu.assertEquals(s.Row, 1)
    lu.assertEquals(s.Active, 1)
    lu.assertEquals(s.Read, 1)
    for _, key in ipairs({ "NewDisplayIterator", "Row", "Active", "Read" }) do
        sameValues(f.received[key], pack(), "fresh reuse zero arguments " .. key)
    end
    sameValues(f.received.request, pack(f.display), "fresh reuse request self")
    sameValues(f.received.displayStep, pack(f.display), "fresh reuse Step self")
    restored(f)
    return s
end

function T:testAllPublicArgumentsAndCompleteMultipleReturnArity()
    local f = fixture()
    local args = pack(f.token, nil, false, nil)
    local s = modelCounts(f.ns, function()
        for _, entry in ipairs({
            { "NewDisplayIterator", f.display },
            { "NewIterator", f.strict },
        }) do
            sameValues(
                pack(f.ns.Storage[entry[1]](unpack(args, 1, args.n))),
                pack(entry[2], nil, false, f.answer, nil),
                entry[1]
            )
            sameValues(f.received[entry[1]], args, entry[1] .. " arguments")
        end
        for _, entry in ipairs({
            { f.display, "RequestRecord", "request" },
            { f.display, "Step", "displayStep" },
            { f.strict, "Step", "strictStep" },
        }) do
            sameValues(
                pack(entry[1][entry[2]](entry[1], unpack(args, 1, args.n))),
                pack(nil, false, f.answer, nil),
                entry[3]
            )
            sameValues(f.received[entry[3]], pack(entry[1], f.token, nil, false, nil), entry[3] .. " arguments")
        end
        for _, key in ipairs({ "Row", "Active", "Read" }) do
            local owner = key == "Row" and f.ns.ViewModel or f.ns.Storage
            sameValues(pack(owner[key](unpack(args, 1, args.n))), pack(nil, false, f.answer, nil), key)
            sameValues(f.received[key], args, key .. " arguments")
        end
    end)
    lu.assertEquals(s, {
        directory = 2,
        displayDirectories = 1,
        strictDirectories = 1,
        requests = 1,
        steps = 2,
        expanded = 2,
        Row = 1,
        Active = 1,
        Read = 1,
        records = 3,
        catalogues = 2,
    })
    restored(f)
    local before = snapshot(s)
    f.display:RequestRecord()
    f.display:Step()
    f.strict:Step()
    lu.assertEquals(s, before, "retained methods no longer change completed stats")
    lu.assertNotIs(reuse(f), s, "fresh scope stats")
end

function T:testEachReturnedMethodIsInstrumentedOnlyOncePerScope()
    local f = fixture()
    modelCounts(f.ns, function(s)
        local it = f.ns.Storage.NewDisplayIterator()
        local step, request = it.Step, it.RequestRecord
        lu.assertIs(f.ns.Storage.NewDisplayIterator(), it)
        lu.assertIs(it.Step, step)
        lu.assertIs(it.RequestRecord, request)
        it:RequestRecord()
        it:Step()
        lu.assertEquals(s.directory, 2)
        lu.assertEquals(s.requests, 1)
        lu.assertEquals(s.steps, 1)
        lu.assertEquals(s.expanded, 1)
    end)
    restored(f)
    reuse(f)
end

function T:testSupplementaryWorkDeltasAreNotRequestsOrObservedRecords()
    local f = fixture()
    f.output, f.records, f.catalogues = false, 0, 5
    f.display.item, f.strict.record = f.token, f.token
    local s = modelCounts(f.ns, function()
        local it = f.ns.Storage.NewDisplayIterator()
        local strict = f.ns.Storage.NewIterator()
        it:RequestRecord()
        it:RequestRecord()
        it:Step()
        strict:Step()
    end)
    lu.assertEquals(s.requests, 2)
    lu.assertEquals(s.steps, 2)
    lu.assertEquals(s.expanded, 0)
    lu.assertEquals(s.records, 0)
    lu.assertEquals(s.catalogues, 5, "delta excludes initial work and is not a request count")
    restored(f)
    f.output = true
    reuse(f)
end

local function boundary(f, key)
    if key == "request" or key == "displayStep" then
        local it = f.ns.Storage.NewDisplayIterator()
        return it[key == "request" and "RequestRecord" or "Step"](it)
    elseif key == "strictStep" then
        return f.ns.Storage.NewIterator():Step()
    end
    return (key == "Row" and f.ns.ViewModel or f.ns.Storage)[key]()
end

function T:testDelegatedErrorsCountAttemptsPropagateOriginalObjectAndRestoreForReuse()
    for _, entry in ipairs({
        { "NewDisplayIterator", "displayDirectories" },
        { "NewIterator", "strictDirectories" },
        { "request", "requests" },
        { "displayStep", "steps" },
        { "strictStep", "steps" },
        { "Row", "Row" },
        { "Active", "Active" },
        { "Read", "Read" },
    }) do
        local f, captured = fixture()
        f.throw = entry[1]
        local ok, why = pcall(modelCounts, f.ns, function(s)
            captured = s
            boundary(f, entry[1])
        end)
        lu.assertFalse(ok, entry[1] .. " must throw")
        lu.assertIs(why, f.sentinel, entry[1] .. " original error object")
        lu.assertEquals(captured[entry[2]], 1, entry[1] .. " attempted boundary")
        local publicOnly = entry[1] == "Row" or entry[1] == "Active" or entry[1] == "Read"
        lu.assertEquals(captured.directory, publicOnly and 0 or 1)
        lu.assertEquals(captured.expanded, 0)
        lu.assertEquals(captured.records, 0)
        lu.assertEquals(captured.catalogues, 0)
        restored(f)
        reuse(f)
    end
end

function T:testCaughtDelegatedErrorsKeepSameScopeActiveWithoutDoubleWrapping()
    -- Two successful setup constructors, one caught failed attempt, then one
    -- successful call at every boundary. These totals are fixture-authored,
    -- independent of the observed stats and of the escaped-error test above.
    -- fault, directories, display directories, strict directories, requests,
    -- Steps, Row, Active, Read
    for _, trial in ipairs({
        { "NewDisplayIterator", 5, 3, 2, 1, 2, 1, 1, 1 },
        { "NewIterator", 5, 2, 3, 1, 2, 1, 1, 1 },
        { "request", 4, 2, 2, 2, 2, 1, 1, 1 },
        { "displayStep", 4, 2, 2, 1, 3, 1, 1, 1 },
        { "strictStep", 4, 2, 2, 1, 3, 1, 1, 1 },
        { "Row", 4, 2, 2, 1, 2, 2, 1, 1 },
        { "Active", 4, 2, 2, 1, 2, 1, 2, 1 },
        { "Read", 4, 2, 2, 1, 2, 1, 1, 2 },
    }) do
        local f = fixture()
        local args = pack(f.token, nil, false, nil)
        local expected = {
            directory = trial[2],
            displayDirectories = trial[3],
            strictDirectories = trial[4],
            requests = trial[5],
            steps = trial[6],
            expanded = 2,
            Row = trial[7],
            Active = trial[8],
            Read = trial[9],
            records = 3,
            catalogues = 2,
        }
        local function call(key, ...)
            if key == "request" then
                return f.display:RequestRecord(...)
            elseif key == "displayStep" then
                return f.display:Step(...)
            elseif key == "strictStep" then
                return f.strict:Step(...)
            end
            return (key == "Row" and f.ns.ViewModel or f.ns.Storage)[key](...)
        end
        local s = modelCounts(f.ns, function(state)
            for _, entry in ipairs({ { "NewDisplayIterator", f.display }, { "NewIterator", f.strict } }) do
                sameValues(
                    pack(call(entry[1], unpack(args, 1, args.n))),
                    pack(entry[2], nil, false, f.answer, nil),
                    "same-scope setup " .. entry[1]
                )
            end
            local wrapped = {
                NewDisplayIterator = f.ns.Storage.NewDisplayIterator,
                NewIterator = f.ns.Storage.NewIterator,
                request = f.display.RequestRecord,
                displayStep = f.display.Step,
                strictStep = f.strict.Step,
                Row = f.ns.ViewModel.Row,
                Active = f.ns.Storage.Active,
                Read = f.ns.Storage.Read,
            }
            for key, fn in pairs(wrapped) do
                lu.assertNotIs(fn, f.originals[key], "same-scope boundary initially wrapped " .. key)
            end
            f.throw = trial[1]
            local ok, why = pcall(call, trial[1], unpack(args, 1, args.n))
            lu.assertFalse(ok, trial[1] .. " caught inside body")
            lu.assertIs(why, f.sentinel, trial[1] .. " exact caught error object")
            f.throw = nil
            for _, key in ipairs({
                "NewDisplayIterator",
                "NewIterator",
                "request",
                "displayStep",
                "strictStep",
                "Row",
                "Active",
                "Read",
            }) do
                local result = pack(call(key, unpack(args, 1, args.n)))
                if key == "NewDisplayIterator" or key == "NewIterator" then
                    sameValues(
                        result,
                        pack(key == "NewDisplayIterator" and f.display or f.strict, nil, false, f.answer, nil),
                        "same-scope recovered " .. key
                    )
                else
                    sameValues(result, pack(nil, false, f.answer, nil), "same-scope recovered " .. key)
                end
                local receiver = key == "strictStep" and f.strict
                    or (key == "displayStep" or key == "request") and f.display
                sameValues(
                    f.received[key],
                    receiver and pack(receiver, f.token, nil, false, nil) or args,
                    "same-scope recovered arguments " .. key
                )
                local current = key == "request" and f.display.RequestRecord
                    or key == "displayStep" and f.display.Step
                    or key == "strictStep" and f.strict.Step
                    or (key == "Row" and f.ns.ViewModel or f.ns.Storage)[key]
                lu.assertIs(current, wrapped[key], "same-scope wrapper remains installed once " .. key)
            end
            lu.assertEquals(state, expected, "same-scope exact attempted counts after " .. trial[1])
        end)
        lu.assertEquals(s, expected, "same-scope returned stats after " .. trial[1])
        restored(f)
        local before = snapshot(s)
        f.display:RequestRecord()
        f.display:Step()
        f.strict:Step()
        lu.assertEquals(s, before, "caught-error scope no longer observes retained iterators")
        reuse(f)
    end
end

function T:testRefusedCallsPreserveReturnArityAndCountFailedAttempts()
    local f = fixture()
    local s = modelCounts(f.ns, function()
        f.failed = true
        for _, key in ipairs({ "NewDisplayIterator", "NewIterator" }) do
            sameValues(pack(f.ns.Storage[key]()), pack(nil, "refused", false, nil), key .. " refusal")
        end
        f.failed = false
        local display = f.ns.Storage.NewDisplayIterator()
        local strict = f.ns.Storage.NewIterator()
        f.failed = true
        for _, call in ipairs({
            function()
                return display:RequestRecord()
            end,
            function()
                return display:Step()
            end,
            function()
                return strict:Step()
            end,
            f.ns.ViewModel.Row,
            f.ns.Storage.Active,
            f.ns.Storage.Read,
        }) do
            sameValues(pack(call()), pack(nil, "refused", false, nil), "refusal")
        end
    end)
    lu.assertEquals(s.directory, 4)
    lu.assertEquals(s.displayDirectories, 2)
    lu.assertEquals(s.strictDirectories, 2)
    lu.assertEquals(s.requests, 1)
    lu.assertEquals(s.steps, 2)
    lu.assertEquals(s.expanded, 0)
    lu.assertEquals(s.Row, 1)
    lu.assertEquals(s.Active, 1)
    lu.assertEquals(s.Read, 1)
    restored(f)
    reuse(f)
end

function T:testBodyAndPartialSetupErrorsCleanUpBeforePropagationAndFreshReuse()
    local f = fixture()
    local ok, why = pcall(modelCounts, f.ns, function()
        f.ns.Storage.NewDisplayIterator()
        f.ns.Storage.NewIterator()
        error(f.sentinel, 0)
    end)
    lu.assertFalse(ok)
    lu.assertIs(why, f.sentinel)
    restored(f)
    reuse(f)
    f.ns.ViewModel.Row = false
    local called = false
    ok, why = pcall(modelCounts, f.ns, function()
        called = true
    end)
    lu.assertFalse(ok)
    lu.assertStrContains(why, "missing Row")
    lu.assertFalse(called, "failed setup must not enter body")
    lu.assertIs(f.ns.Storage.NewDisplayIterator, f.originals.NewDisplayIterator)
    lu.assertIs(f.ns.Storage.NewIterator, f.originals.NewIterator)
    lu.assertFalse(f.ns.ViewModel.Row, "setup leaves originally invalid binding untouched")
    f.ns.ViewModel.Row = f.originals.Row
    restored(f)
    reuse(f)
    f.display.RequestRecord = true
    ok, why = pcall(modelCounts, f.ns, function()
        f.ns.Storage.NewDisplayIterator()
    end)
    lu.assertFalse(ok)
    lu.assertStrContains(why, "missing RequestRecord")
    lu.assertIs(f.display.Step, f.originals.displayStep, "partial iterator setup Step restored")
    lu.assertTrue(f.display.RequestRecord, "invalid method left untouched")
    f.display.RequestRecord = f.originals.request
    restored(f)
    reuse(f)
end

function T:testOrdinaryZeroWorkOracleKillsForbiddenPublicBoundaryFaultsAndRestores()
    for _, fault in ipairs({ "constructor", "request", "expansion", "Row" }) do
        local f, captured = fixture()
        -- Deliberately uninformative work metrics: the boundary oracle must stand alone.
        f.records, f.catalogues = 0, 0
        zeroWork(modelCounts(f.ns, zeroWork))
        local ok, why = pcall(modelCounts, f.ns, function(s)
            local it = f.ns.Storage.NewDisplayIterator()
            reset(s)
            captured = s
            if fault == "constructor" then
                f.ns.Storage.NewIterator()
            elseif fault == "request" then
                f.failed = true
                it:RequestRecord()
            elseif fault == "expansion" then
                it:Step()
            else
                f.ns.ViewModel.Row()
            end
            zeroWork(s)
        end)
        lu.assertFalse(ok, fault .. " fault must fail ordinary oracle")
        lu.assertStrContains(why, "zero-work " .. fault, false, "intended sensitivity marker")
        lu.assertEquals(captured.records, 0)
        lu.assertEquals(captured.catalogues, 0)
        restored(f)
        reuse(f)
    end
end

return { TestPublicDisplayCounts = T }
