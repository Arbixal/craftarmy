local lu = ...
local F = assert(loadfile("tests/fixtures/core_validation.lua"))()
local H = assert(loadfile("tests/fixtures/cooking_enchant.lua"))()
local R = assert(loadfile("tests/fixtures/viewport_runtime.lua"))()
local W = assert(loadfile("tests/fixtures/viewport_widgets.lua"))()
local A = assert(loadfile("tests/fixtures/viewport_accounts.lua"))()
local T = {}
local function eq(a, b, why)
    lu.assertEquals(a, b, why)
end
local function modules()
    local ns = R.Modules()
    assert(loadfile("CraftArmy/Commands.lua"))("CraftArmy", ns)
    lu.assertNil(ns.SelfTests, "no incidental embedded suite loading")
    return ns
end
local function environment(root, rich)
    local state = { combat = false, at = 100, guid = "Player-Fixture-A", messages = {} }
    local env = {
        CraftArmyDB = root,
        UnitGUID = function()
            return state.guid
        end,
        GetServerTime = function()
            return state.at
        end,
        InCombatLockdown = function()
            return state.combat
        end,
        debugprofilestop = function()
            return 0
        end,
        DEFAULT_CHAT_FRAME = {
            AddMessage = function(_, text)
                state.messages[#state.messages + 1] = text
            end,
        },
    }
    if rich then
        W.Native(env, function(e)
            W.Legacy(e, eq)
        end, eq)
    else
        H.Widgets(lu, env)
    end
    return env, state
end
local function count(t)
    local n = 0
    for _ in pairs(t) do
        n = n + 1
    end
    return n
end
local function retired(frame)
    lu.assertNil(frame.scripts.OnUpdate, "retired callback")
    lu.assertFalse(frame.shown, "retired hidden")
end
local function pump(cmd, S)
    local job, batch, callbacks = cmd.storageJob, cmd.storageBatch, 0
    while not S.IsHandle(cmd.collector.db) do
        callbacks = callbacks + 1
        lu.assertTrue(callbacks < 100000, "bounded startup")
        lu.assertTrue(job.status == "running" or job.status == "complete", job.reason)
        lu.assertEquals(type(cmd.storageFrame.scripts.OnUpdate), "function", "live startup driver")
        cmd.storageFrame.scripts.OnUpdate()
        lu.assertTrue(batch.work.lastSteps <= 16, "callback cap")
    end
    eq(job.status, "complete")
    eq(batch.work.frames, callbacks, "startup frame accounting")
    eq(batch.work.steps, job.steps, "startup step accounting")
    retired(cmd.storageFrame)
    return callbacks, job.steps
end
-- Only fixture-owned public Step bindings are wrapped. Assertions are deferred until
-- AFTER the driver returns, outside both the job and batch production pcalls.
local function observe(C, job, hooks)
    local step = job.Step
    local result = { max = 0, distinct = {}, units = 0 }
    job.Step = function(self)
        local copy, definitions = C.Copy, {}
        local ok, why = pcall(function()
            C.Copy = function(v)
                if type(v) == "table" and (v.kind == "tree" or v.kind == "details") then
                    local found = false
                    for _, other in ipairs(definitions) do
                        if F.Equal(v, other) then
                            found = true
                        end
                    end
                    if not found then
                        definitions[#definitions + 1] = v
                    end
                    local seen = false
                    for _, other in ipairs(result.distinct) do
                        if F.Equal(v, other) then
                            seen = true
                        end
                    end
                    if not seen then
                        result.distinct[#result.distinct + 1] = v
                    end
                end
                return copy(v)
            end
            step(self)
            if hooks and hooks.unit then
                hooks.unit(C)
            end
        end)
        C.Copy = copy
        result.max = math.max(result.max, #definitions)
        result.units = result.units + 1
        if not ok then
            result.error = why
            error(why, 0)
        end
    end
    return function(body)
        local ok, a, b = pcall(body)
        job.Step = step
        if not ok then
            error(a, 0)
        end
        lu.assertNil(result.error, "observer Step success")
        lu.assertTrue(result.max <= 1, "individual catalogue budget")
        lu.assertTrue(count(result.distinct) > 1, "positive catalogue control")
        lu.assertTrue(result.units > 1, "multiple individual units")
        return a, b
    end
end
local function growth(ns, target, hooks)
    local C, S = ns.Core, ns.Storage
    local packs = A.K09Packs(ns, eq)
    eq(#packs, 8, "eight input packs")
    local legacy = { schema = 1, characters = {} }
    for i, p in ipairs(packs) do
        local who = H.Copy(p[1])
        who.guid = "B33-seed-" .. i
        lu.assertNotNil(C.Apply(legacy, who, p[2], p[3], p[4], p[5]))
    end
    eq(count(legacy.characters), 8, "initial eight characters")
    for _, char in pairs(legacy.characters) do
        eq(count(char.professions), 1, "initial one profession")
    end
    local unchanged = F.Unchanged(lu, legacy)
    local env = environment(legacy, true)
    local cmd = ns.Commands.New(env)
    cmd:Login()
    lu.assertNil(cmd.collector.db, "migration unpublished")
    lu.assertIs(env.CraftArmyDB, legacy, "original before migration")
    local verify = observe(C, cmd.storageJob, hooks)
    local migrationFrames, migrationSteps = verify(function()
        return pump(cmd, S)
    end)
    unchanged()
    lu.assertTrue(migrationFrames < migrationSteps, "migration batching")
    local h, root = cmd.collector.db, env.CraftArmyDB
    local function apply(p, guid)
        local who = H.Copy(p[1])
        who.guid, who.name = guid, guid
        lu.assertNotNil(S.Apply(h, who, p[2], p[3], p[4], p[5]))
    end
    for guid, char in pairs(root.characters) do
        local id = next(char.professions)
        for _, p in ipairs(packs) do
            if p[2].skillLineID ~= id then
                apply(p, guid)
                break
            end
        end
    end
    for n = 9, target do
        apply(packs[(2 * n - 2) % 8 + 1], "B33-growth-" .. n)
        apply(packs[(2 * n - 1) % 8 + 1], "B33-growth-" .. n)
    end
    eq(count(root.characters), target)
    for _, char in pairs(root.characters) do
        eq(count(char.professions), 2, "two professions per character")
    end
    local e = environment(root, true)
    local reload = ns.Commands.New(e)
    reload:Login()
    lu.assertNil(reload.collector.db, "reopen unpublished")
    verify = observe(C, reload.storageJob, hooks)
    local openFrames, openSteps = verify(function()
        return pump(reload, S)
    end)
    local ui = reload.dashboard
    ui:Toggle()
    local job, batch = ui.buildJob, ui.buildBatch
    verify = observe(C, job, hooks)
    local renderFrames = 0
    verify(function()
        while ui.buildJob do
            lu.assertIs(ui.buildJob, job, "stable render job")
            renderFrames = renderFrames + 1
            lu.assertTrue(renderFrames < 100000, "bounded render")
            ui.buildDriver.scripts.OnUpdate()
            lu.assertTrue(batch.work.lastSteps <= 16, "render callback cap")
        end
    end)
    eq(job.status, "complete")
    eq(batch.work.frames, renderFrames, "render frame accounting")
    eq(batch.work.steps, job.steps, "render step accounting")
    eq(#ui.rows, target * 2, "published rows")
    eq(count(e.CraftArmyDB.characters), target, "published characters")
    lu.assertTrue(openFrames < openSteps, "reopen batching")
    lu.assertTrue(renderFrames < job.steps, "render batching")
    eq(reload.storageBatch.mode, "profile-ms")
    eq(batch.mode, "profile-ms")
end
local function startup(ns, mode, hooks)
    local C, S = ns.Core, ns.Storage
    local legacy = F.DB(C, { skill = { skillLevel = 1, maxSkillLevel = 100, skillModifier = 0 } })
    local unchanged = F.Unchanged(lu, legacy)
    local env, state = environment(legacy)
    local cmd, fired, newJob, replacement
    local function change()
        fired = true
        if mode == "rootClock" then
            replacement = { schema = 99 }
            env.CraftArmyDB = replacement
        elseif mode == "clockError" then
            error("PRIVATE_TERMINAL_CLOCK")
        elseif mode == "combatClock" or mode == "combatCleanup" then
            state.combat = true
        elseif mode == "selftestClock" then
            cmd.selftest = {}
        else
            cmd:Run("storage cancel")
            cmd:Run("storage retry")
            newJob = cmd.storageJob
        end
    end
    env.debugprofilestop = function()
        if
            cmd
            and not fired
            and (
                mode == "retryClock"
                or (mode ~= "retryCleanup" and mode ~= "combatCleanup" and cmd.storageJob.status == "complete")
            )
        then
            change()
        end
        return 0
    end
    cmd = ns.Commands.New(env)
    cmd:Login()
    local oldJob, frame, oldBatch = cmd.storageJob, cmd.storageFrame, cmd.storageBatch
    local originalCallback, hide = frame.scripts.OnUpdate, frame.Hide
    local f = { cmd = cmd, env = env, state = state, oldJob = oldJob, frame = frame }
    local callback = hooks and hooks.callback and hooks.callback(f, originalCallback) or originalCallback
    if mode == "retryCleanup" or mode == "combatCleanup" then
        frame.Hide = function(w)
            hide(w)
            if not fired and oldJob.status == "complete" then
                change()
            end
        end
    end
    local ok, why = pcall(function()
        local callbacks = 0
        while not fired do
            callbacks = callbacks + 1
            lu.assertTrue(callbacks < 10000, "terminal reached")
            callback()
            if not fired then
                lu.assertNil(cmd.collector.db, "no premature handle")
                lu.assertIs(env.CraftArmyDB, legacy, "no premature root")
            end
        end
        lu.assertNil(cmd.collector.db, "unsafe publication")
        lu.assertIs(env.CraftArmyDB, replacement or legacy, "source ownership")
        unchanged()
        if mode == "retryClock" or mode == "retryCleanup" then
            lu.assertNotIs(newJob, oldJob, "distinct retry job")
            lu.assertIs(cmd.storageJob, newJob, "new pending survives")
            lu.assertNotNil(cmd.collector.blockReason:find("pending", 1, true), "pending explanation")
            lu.assertNotIs(cmd.storageBatch, oldBatch, "distinct retry batch")
            pump(cmd, S)
            local root, handle, batch, reason =
                env.CraftArmyDB, cmd.collector.db, cmd.storageBatch, cmd.collector.reason
            local frames, steps = batch.work.frames, batch.work.steps
            local verify = F.Unchanged(lu, root)
            callback()
            lu.assertIs(env.CraftArmyDB, root, "stale root")
            lu.assertIs(cmd.collector.db, handle, "stale handle")
            lu.assertIs(cmd.storageBatch, batch, "stale batch")
            eq(batch.work.frames, frames, "stale frames")
            eq(batch.work.steps, steps, "stale steps")
            eq(cmd.collector.reason, reason, "stale explanation")
            verify()
        elseif mode == "combatClock" or mode == "selftestClock" then
            eq(oldJob.status, "complete", "terminal paused")
            local steps = oldJob.steps
            state.combat, cmd.selftest = false, nil
            callback()
            lu.assertIs(env.CraftArmyDB, oldJob.savedRoot, "safe resumed root")
            lu.assertTrue(S.IsHandle(cmd.collector.db), "safe resumed handle")
            eq(oldJob.steps, steps, "publish without extra Steps")
            retired(frame)
        else
            retired(frame)
            local root, frames = env.CraftArmyDB, oldBatch.work.frames
            callback()
            lu.assertIs(env.CraftArmyDB, root, "retired root")
            lu.assertNil(cmd.collector.db, "retired handle")
            eq(oldBatch.work.frames, frames, "no idle retry")
            if mode == "clockError" then
                eq(oldBatch.status, "failed", "terminal clock failed")
                lu.assertNil(cmd.collector.blockReason:find("PRIVATE_", 1, true), "private terminal payload")
            elseif mode == "combatCleanup" then
                state.combat = false
                callback()
                lu.assertNil(cmd.collector.db, "clearing combat insufficient")
                cmd:Run("storage retry")
                lu.assertNotIs(cmd.storageJob, oldJob)
                pump(cmd, S)
            end
        end
        unchanged()
    end)
    frame.Hide = hide
    -- Fault wrappers never replace the stored callback binding.
    lu.assertIs(frame.Hide, hide, "exact Hide restoration")
    if not ok then
        error(why, 0)
    end
end
for _, target in ipairs({ 46, 100, 200 }) do
    local size = target
    T["test_growth_" .. size] = function()
        growth(modules(), size)
    end
end
local modes =
    { "rootClock", "clockError", "combatClock", "selftestClock", "retryClock", "retryCleanup", "combatCleanup" }
for _, name in ipairs(modes) do
    local mode = name
    T["test_startup_" .. mode] = function()
        startup(modules(), mode)
    end
end
function T.test_fault_sensitivity()
    local ns, hooks = modules(), {}
    local function kill(id, mode, mutate, marker)
        H.Kill(lu, id, hooks, "callback", function(f, original)
            return function()
                original()
                mutate(f)
            end
        end, function()
            startup(ns, mode, hooks)
        end, marker)
    end
    kill("unsafe handle", "combatClock", function(f)
        if f.state.combat then
            f.cmd.collector.db = f.oldJob.result
        end
    end, "unsafe publication")
    kill("replacement root overwritten", "rootClock", function(f)
        if f.env.CraftArmyDB.schema == 99 then
            f.env.CraftArmyDB = f.oldJob.savedRoot
        end
    end, "source ownership")
    kill("new pending overwritten", "retryCleanup", function(f)
        if f.cmd.storageJob ~= f.oldJob then
            f.cmd.storageJob = f.oldJob
        end
    end, "new pending survives")
    kill("stale callback mutates batch", "retryClock", function(f)
        if f.cmd.collector.db then
            f.cmd.storageBatch.work.frames = f.cmd.storageBatch.work.frames + 1
        end
    end, "stale frames")
    kill("terminal private error leak", "clockError", function(f)
        if f.cmd.storageBatch.status == "failed" then
            f.cmd.collector.blockReason = "PRIVATE_TERMINAL_CLOCK"
        end
    end, "private terminal payload")
    kill("cleanup left armed", "combatCleanup", function(f)
        if f.state.combat and f.oldJob.status == "complete" then
            f.frame.scripts.OnUpdate = function() end
        end
    end, "retired callback")
    H.Kill(lu, "per-unit catalogue enlargement", hooks, "unit", function(C)
        C.Copy({ kind = "tree", id = "fault one" })
        C.Copy({ kind = "details", id = "fault two" })
    end, function()
        growth(ns, 46, hooks)
    end, "individual catalogue budget")
end
function T.test_observer_restores_public_bindings_on_throw()
    local ns = modules()
    local root = F.DB(ns.Core, { skill = { skillLevel = 1, maxSkillLevel = 100, skillModifier = 0 } })
    local job = ns.Storage.NewOpenJob(root)
    local copy, step = ns.Core.Copy, job.Step
    local verify = observe(ns.Core, job, {
        unit = function()
            error("authored observer throw")
        end,
    })
    local ok, why = pcall(function()
        verify(function()
            job:Step()
        end)
    end)
    lu.assertFalse(ok)
    lu.assertNotNil(tostring(why):find("authored observer throw", 1, true))
    lu.assertIs(ns.Core.Copy, copy, "throw Copy restoration")
    lu.assertIs(job.Step, step, "throw Step restoration")
    -- The same genuine job remains usable after removing only the observer fault.
    while job.status == "running" do
        job:Step()
    end
    eq(job.status, "complete")
end
return T
