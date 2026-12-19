local lu = ...
local F = assert(loadfile("tests/fixtures/core_validation.lua"))()
local H = assert(loadfile("tests/fixtures/cooking_enchant.lua"))()
local Runtime = assert(loadfile("tests/fixtures/viewport_runtime.lua"))()
local W = assert(loadfile("tests/fixtures/viewport_widgets.lua"))()
local T = {}

local function modules()
    local ns = Runtime.Modules()
    assert(loadfile("CraftArmy/Commands.lua"))("CraftArmy", ns)
    lu.assertNil(ns.SelfTests, "no embedded fixture acquisition")
    return ns
end

-- All temporary public bindings, including setup wrappers and delegate failures,
-- are restored on every exit. Assertions run outside production protected calls.
local function scope(body)
    local bindings = {}
    local function wrap(object, key, delegate)
        local original = object[key]
        bindings[#bindings + 1] = { object, key, original }
        object[key] = function(...)
            return delegate(original, ...)
        end
        return original
    end
    local ok, why = pcall(body, wrap)
    for n = #bindings, 1, -1 do
        local b = bindings[n]
        b[1][b[2]] = b[3]
        lu.assertIs(b[1][b[2]], b[3], "exact public binding restoration")
    end
    if not ok then
        error(why, 0)
    end
end

local function environment(root)
    local state = { combat = false, at = 100 }
    local env = {
        CraftArmyDB = root,
        UnitGUID = function()
            return "Player-Fixture-A"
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
        DEFAULT_CHAT_FRAME = { AddMessage = function() end },
    }
    W.Native(env, function(e)
        W.Legacy(e, lu.assertEquals)
    end, lu.assertEquals)
    return env, state
end

local function fixture(ns, hooks, wrap)
    ns = ns or modules()
    local raw = F.DB(ns.Core, { unspent = 0 })
    local env, state = environment(raw)
    return {
        ns = ns,
        raw = raw,
        verify = F.Unchanged(lu, raw),
        env = env,
        state = state,
        cmd = ns.Commands.New(env),
        hooks = hooks or {},
        wrap = wrap,
        trace = {},
        cleanupSources = {},
        late = {},
    }
end

local function tick(f, callback, phase)
    if f.hooks.tick then
        return f.hooks.tick(f, callback, phase)
    end
    return callback()
end

local function untilTrue(body, done)
    local n = 0
    while not done() do
        n = n + 1
        lu.assertTrue(n < 10000, "bounded real lifecycle")
        body()
    end
end

local function status(f)
    local c, ui = f.cmd.collector, f.cmd.dashboard
    return { pending = c.storagePending, block = c.blockReason, reason = c.reason, label = ui.reason:GetText() }
end

local function capture(f)
    return { job = f.cmd.storageJob, frame = f.cmd.storageFrame, batch = f.cmd.storageBatch, status = status(f) }
end

local function sanitized(f)
    for _, value in pairs(status(f)) do
        if type(value) == "string" then
            lu.assertNil(value:find("PRIVATE_", 1, true), "sanitized startup status")
        end
    end
end

local function start(f)
    f.cmd:Login()
    f.cmd.dashboard:Toggle()
    f.old = capture(f)
    f.callback = f.old.frame.scripts.OnUpdate
    lu.assertEquals(type(f.callback), "function", "real startup callback")
end

local function pending(f, owner)
    local cmd, s = f.cmd, owner.status
    sanitized(f)
    lu.assertIs(cmd.storageJob, owner.job, "replacement job ownership")
    lu.assertIs(cmd.storageFrame, owner.frame, "replacement frame ownership")
    lu.assertIs(cmd.storageBatch, owner.batch, "replacement batch ownership")
    lu.assertEquals(owner.job.status, "running", "replacement running")
    lu.assertEquals(owner.batch.status, "ready", "replacement batch ready")
    lu.assertNil(cmd.collector.db, "writes disabled while pending")
    lu.assertTrue(cmd.collector.storagePending, "replacement pending flag")
    lu.assertEquals(cmd.collector.blockReason, s.block, "replacement block explanation")
    lu.assertEquals(cmd.collector.reason, s.reason, "replacement raw explanation")
    lu.assertEquals(cmd.dashboard.reason:GetText(), s.label, "replacement visible explanation")
    lu.assertEquals(s.reason, s.block, "coherent pending explanation")
    lu.assertNotNil(s.block:find("pending", 1, true), "authored pending explanation")
    lu.assertNotNil(s.label:find("pending", 1, true), "visible pending explanation")
    lu.assertIs(f.env.CraftArmyDB, f.raw, "pending root ownership")
    f.verify()
end

local function replace(f, direct)
    if f.fired then
        return
    end
    f.fired = true
    f.retiredJob = f.cmd.storageJob
    f.inReplacement = true
    if direct then
        f.cmd:StartStorage()
    else
        f.cmd:Run("storage retry")
    end
    f.inReplacement = false
    f.replacement = capture(f)
end

local function event(f, name)
    if not f.inReplacement then
        f.trace[#f.trace + 1] = name
        f.cleanupSources[#f.cleanupSources + 1] = { root = f.env.CraftArmyDB, db = f.cmd.collector.db }
        if f.replacement then
            f.late[#f.late + 1] = name
        end
    end
end

local function watch(f, job, frame, boundary, action)
    f.wrap(job, "Cancel", function(original, self)
        event(f, "cancel")
        original(self)
        if boundary == "jobCancel" then
            action()
        end
    end)
    f.wrap(frame, "SetScript", function(original, self, key, fn)
        if key == "OnUpdate" and fn == nil then
            event(f, "set")
        end
        original(self, key, fn)
        if key == "OnUpdate" and fn == nil and boundary == "setScript" then
            action()
        end
    end)
    f.wrap(frame, "Hide", function(original, self)
        event(f, "hide")
        original(self)
        if boundary == "hide" then
            action()
        end
    end)
end

local function cleanupOrder(f, cancel, boundary)
    local expected = {}
    for _, entry in ipairs(cancel and { "cancel", "set", "hide" } or { "set", "hide" }) do
        expected[#expected + 1] = entry
        if entry == ({ jobCancel = "cancel", setScript = "set", hide = "hide" })[boundary] then
            break
        end
    end
    lu.assertEquals(f.trace, expected, "cleanup order and owner rechecks")
    lu.assertEquals(f.late, {}, "no obsolete cleanup after successor")
    for _, source in ipairs(f.cleanupSources) do
        lu.assertNil(source.db, "cleanup precedes handle publication")
        lu.assertTrue(source.root == f.raw or source.root == f.other, "cleanup precedes root publication")
    end
end

local function completed(f, owner)
    local S, cmd = f.ns.Storage, f.cmd
    sanitized(f)
    lu.assertTrue(S.IsHandle(cmd.collector.db), "genuine successor handle")
    lu.assertIs(f.env.CraftArmyDB, owner.job.savedRoot, "successful successor root")
    lu.assertNotIs(f.env.CraftArmyDB, f.raw, "migration publishes new root")
    lu.assertEquals(owner.job.status, "complete")
    lu.assertIs(cmd.storageJob, owner.job)
    lu.assertNil(cmd.collector.storagePending)
    lu.assertNil(cmd.collector.blockReason)
    lu.assertNotNil(cmd.collector.reason:find("ready", 1, true), "successful raw status")
    lu.assertNil(owner.frame.scripts.OnUpdate, "successor driver disarmed")
    lu.assertFalse(owner.frame.shown, "successor driver hidden")
    local g = S.Active(cmd.collector.db, F.Character().guid, 2913)
    lu.assertNotNil(g, "successor retained record")
    lu.assertEquals(g.generation, 1)
    lu.assertEquals(g.scannedAt, 10)
    lu.assertEquals(g.fields.unspent.last.value, 0)
    lu.assertEquals(g.fields.unspent.last.observedAt, 10)
    f.verify()
end

local function completeReplacement(f)
    local owner = f.replacement
    lu.assertNotNil(owner, "actual replacement reached")
    lu.assertNotIs(owner.job, f.old.job, "distinct replacement job")
    lu.assertNotIs(owner.job, f.retiredJob, "distinct abandoned invocation")
    pending(f, owner)
    local steps, frames = owner.job.steps, owner.batch.work.frames
    tick(f, f.callback, "stalePending")
    pending(f, owner)
    lu.assertEquals(owner.job.steps, steps, "stale callback pending steps")
    lu.assertEquals(owner.batch.work.frames, frames, "stale callback pending frames")
    untilTrue(function()
        lu.assertEquals(type(owner.frame.scripts.OnUpdate), "function", "successor armed before completion")
        tick(f, owner.frame.scripts.OnUpdate, "successor")
        lu.assertTrue(owner.batch.work.lastSteps <= 16, "successor callback bound")
    end, function()
        return f.ns.Storage.IsHandle(f.cmd.collector.db)
    end)
    completed(f, owner)
    local saved, handle, s = f.env.CraftArmyDB, f.cmd.collector.db, status(f)
    local unchanged = F.Unchanged(lu, saved)
    steps, frames = owner.job.steps, owner.batch.work.frames
    tick(f, f.callback, "staleComplete")
    lu.assertIs(f.env.CraftArmyDB, saved, "stale callback completed root")
    lu.assertIs(f.cmd.collector.db, handle, "stale callback completed handle")
    lu.assertIs(f.cmd.storageJob, owner.job, "stale callback completed job")
    lu.assertIs(f.cmd.storageFrame, owner.frame, "stale callback completed frame")
    lu.assertIs(f.cmd.storageBatch, owner.batch, "stale callback completed batch")
    lu.assertEquals(status(f), s, "stale callback completed status")
    lu.assertEquals(owner.job.steps, steps, "stale callback completed steps")
    lu.assertEquals(owner.batch.work.frames, frames, "stale callback completed frames")
    unchanged()
    lu.assertEquals(f.late, {}, "stale callbacks perform no obsolete cleanup")
    -- Successful publication is not merely a handle-shaped certificate: real writes work.
    lu.assertNotNil(f.ns.Storage.Apply(handle, F.Character(), F.Identity(), {}, 50, "successor write"))
    lu.assertEquals(f.ns.Storage.Active(handle, F.Character().guid, 2913).scannedAt, 50)
end

local function currentDrift(f, other)
    local c, ui = f.cmd.collector, f.cmd.dashboard
    sanitized(f)
    lu.assertIs(f.env.CraftArmyDB, other, "drifted source ownership")
    lu.assertNil(c.db, "source drift writes disabled")
    lu.assertTrue(c.storagePending)
    lu.assertNotNil(c.blockReason:find("source", 1, true), "current source drift explanation")
    lu.assertEquals(c.reason, c.blockReason, "current raw source explanation")
    lu.assertNotNil(ui.reason:GetText():find("source", 1, true), "visible source drift explanation")
    f.verify()
end

local function startup(ns, family, mode, boundary, hooks)
    scope(function(wrap)
        local f = fixture(ns, hooks, wrap)
        local cmd, env = f.cmd, f.env
        if family == "setup" then
            start(f)
            cmd:Run("storage cancel")
            local originalCreate = env.CreateFrame
            wrap(env, "CreateFrame", function(_, ...)
                local frame = originalCreate(...)
                if f.fired then
                    return frame
                end
                if mode == "createReturn" or mode == "createThrow" then
                    replace(f, true)
                    if mode == "createThrow" then
                        error("PRIVATE_SETUP_CREATE")
                    end
                end
                wrap(frame, "SetScript", function(original, self, key, fn)
                    if key == "OnUpdate" and fn == nil then
                        event(f, "set")
                    end
                    original(self, key, fn)
                    if key == "OnUpdate" and fn and not f.fired then
                        f.callback = fn
                        f.old = capture(f)
                        wrap(f.old.job, "Cancel", function(cancel, job)
                            event(f, "cancel")
                            return cancel(job)
                        end)
                        if mode == "setReturn" or mode == "setThrow" then
                            replace(f, true)
                            if mode == "setThrow" then
                                error("PRIVATE_SETUP_SET")
                            end
                        elseif mode == "failureSet" then
                            error("PRIVATE_SETUP_SET_FAILURE")
                        end
                    elseif key == "OnUpdate" and not fn and mode == "failureSet" and not f.fired then
                        replace(f, true)
                    end
                end)
                wrap(frame, "Show", function(original, self)
                    original(self)
                    if not f.fired then
                        if mode == "showReturn" or mode == "showThrow" then
                            replace(f, true)
                            if mode == "showThrow" then
                                error("PRIVATE_SETUP_SHOW")
                            end
                        elseif mode == "failureHide" then
                            error("PRIVATE_SETUP_SHOW_FAILURE")
                        end
                    end
                end)
                wrap(frame, "Hide", function(original, self)
                    event(f, "hide")
                    original(self)
                    if mode == "failureHide" and not f.fired then
                        replace(f, true)
                    end
                end)
                return frame
            end)
            cmd:Run("storage retry")
            lu.assertTrue(f.fired, "setup boundary reached " .. mode)
            if mode == "failureHide" or mode == "failureSet" then
                cleanupOrder(f, true, mode == "failureSet" and "setScript" or "hide")
            else
                lu.assertEquals(f.trace, {}, "obsolete setup cleanup stopped")
                lu.assertEquals(f.late, {}, "no obsolete setup cleanup after successor")
            end
            completeReplacement(f)
            return
        end
        local other = H.Copy(f.raw)
        f.other = other
        local otherUnchanged = F.Unchanged(lu, other)
        if family == "source" and mode == "setupShow" then
            -- Login creates the dashboard first. Install only on the storage frame,
            -- after the dashboard's genuine creation, not an incidental widget Show.
            cmd:Login()
            cmd:Run("storage cancel")
            cmd.dashboard:Toggle()
            wrap(env, "CreateFrame", function(original, ...)
                local frame = original(...)
                watch(f, cmd.storageJob, frame, nil, function() end)
                wrap(frame, "Show", function(show, self)
                    show(self)
                    if not f.drifted then
                        f.drifted = true
                        env.CraftArmyDB = other
                    end
                end)
                return frame
            end)
            cmd:Run("storage retry")
            lu.assertTrue(f.drifted, "setup source drift reached")
            currentDrift(f, other)
            cleanupOrder(f, true, "hide")
            otherUnchanged()
            return
        end
        if family == "combined" or (family == "source" and mode == "terminalClock") then
            wrap(env, "debugprofilestop", function()
                if not f.drifted and cmd.storageJob and cmd.storageJob.status == "complete" then
                    f.drifted = true
                    if family == "combined" then
                        error("PRIVATE_TERMINAL_CLOCK_ERROR")
                    end
                    env.CraftArmyDB = other
                end
                return 0
            end)
        end
        start(f)
        local old = f.old
        local triggerBoundary = boundary or "hide"
        watch(f, old.job, old.frame, triggerBoundary, function()
            if family == "source" then
                if mode == "finishHide" and not f.drifted and old.job.status == "complete" then
                    f.drifted = true
                    env.CraftArmyDB = other
                end
                if f.drifted and mode ~= "noRetry" then
                    env.CraftArmyDB = f.raw
                    replace(f)
                end
            elseif family ~= "combined" or f.drifted then
                replace(f)
            end
        end)
        if family == "source" and (mode == "beforeBatch" or mode == "noRetry") then
            f.drifted = true
            env.CraftArmyDB = other
        end
        if family == "action" then
            if mode == "cancel" then
                cmd:Run("storage cancel")
            else
                cmd:StartStorage()
            end
        else
            if family == "work" and mode == "workError" then
                wrap(old.batch, "Step", function()
                    error("PRIVATE_STORAGE_WORK")
                end)
            elseif family == "work" and mode == "batchFailure" then
                wrap(old.batch, "Step", function()
                    return false, "Fixture batch failed"
                end)
            end
            untilTrue(function()
                tick(f, f.callback, "terminal")
            end, function()
                return f.fired or (family == "source" and mode == "noRetry" and old.job.status ~= "running")
            end)
        end
        if family == "source" and mode == "noRetry" then
            currentDrift(f, other)
            lu.assertIs(cmd.storageJob, old.job)
            local s = status(f)
            local frames, steps = old.batch.work.frames, old.job.steps
            tick(f, f.callback, "staleDrift")
            lu.assertEquals(status(f), s, "retired drift status")
            lu.assertEquals(old.batch.work.frames, frames, "retired drift frames")
            lu.assertEquals(old.job.steps, steps, "retired drift steps")
            cleanupOrder(f, true, "hide")
        else
            local needsCancel = family ~= "work" or mode ~= "finish"
            if family == "source" and mode == "finishHide" then
                needsCancel = false
            end
            cleanupOrder(f, needsCancel, triggerBoundary)
            completeReplacement(f)
        end
        otherUnchanged()
    end)
end

local function render(ns, mode, hooks)
    scope(function(wrap)
        ns = ns or modules()
        local S, C = ns.Storage, ns.Core
        local h, root = S.New()
        local who, id = F.Character(), F.Identity()
        local values = { unspent = C.Observation("observed", 0, 10, "fixture") }
        lu.assertNotNil(S.Apply(h, who, id, values, 10, "fixture"))
        local unchanged = F.Unchanged(lu, root)
        local env, state = environment(root)
        local c = ns.Collectors.New(env, h)
        local ui = ns.Dashboard.New(env, c)
        local f = { env = env, cmd = { dashboard = ui, collector = c }, hooks = hooks or {}, state = state }
        local fired, successor
        local function change()
            fired = true
            if mode == "clockError" then
                error("PRIVATE_RENDER_CLOCK")
            elseif mode == "contextClock" then
                c.revision = c.revision + 1
            elseif mode == "hiddenClock" then
                ui.frame:Hide()
            elseif mode == "writeClock" then
                S.Apply(h, who, id, {}, 200, "clock write")
            elseif mode == "combatCleanup" then
                state.combat = true
            else
                ui.options.character = "no such name"
                f.inChange = mode == "retryCleanup"
                ui:Refresh()
                f.inChange = false
                successor =
                    { job = ui.buildJob, batch = ui.buildBatch, driver = ui.buildDriver, label = ui.reason:GetText() }
            end
        end
        wrap(env, "debugprofilestop", function()
            if
                not fired
                and mode ~= "retryCleanup"
                and mode ~= "combatCleanup"
                and ui.buildJob
                and ui.buildJob.status == "complete"
            then
                change()
            end
            return 0
        end)
        ui:Toggle()
        local job, batch, driver = ui.buildJob, ui.buildBatch, ui.buildDriver
        local callback = driver.scripts.OnUpdate
        local cleanup, cleanupRows, tracking = {}, {}, true
        local function observed(name)
            if tracking and not f.inChange then
                cleanup[#cleanup + 1] = name
                cleanupRows[#cleanupRows + 1] = #ui.rows
            end
        end
        wrap(job, "Cancel", function(original, self)
            observed("cancel")
            return original(self)
        end)
        wrap(driver, "SetScript", function(original, self, key, fn)
            if key == "OnUpdate" and fn == nil then
                observed("set")
            end
            return original(self, key, fn)
        end)
        wrap(driver, "Hide", function(original, self)
            observed("hide")
            original(self)
            if not fired and job.status == "complete" and (mode == "retryCleanup" or mode == "combatCleanup") then
                change()
            end
        end)
        untilTrue(function()
            tick(f, callback, "renderTerminal")
        end, function()
            return fired
        end)
        tracking = false
        lu.assertEquals(cleanup, { "cancel", "set", "hide" }, "render cleanup order")
        lu.assertEquals(cleanupRows, { 0, 0, 0 }, "render cleanup precedes publication")
        lu.assertEquals(#ui.rows, 0, "unsafe render publication")
        lu.assertIs(c.db, h, "render store handle ownership")
        lu.assertIs(env.CraftArmyDB, root, "render saved root ownership")
        if successor then
            lu.assertNotIs(successor.job, job, "render replacement distinct")
            lu.assertIs(ui.buildJob, successor.job, "render replacement job")
            lu.assertIs(ui.buildBatch, successor.batch, "render replacement batch")
            lu.assertIs(ui.buildDriver, successor.driver, "render replacement driver")
            lu.assertEquals(ui.reason:GetText(), successor.label, "render replacement status")
            lu.assertNotNil(successor.label:find("Building", 1, true))
            local steps, frames = successor.job.steps, successor.batch.work.frames
            tick(f, callback, "renderStalePending")
            lu.assertIs(ui.buildJob, successor.job, "render stale pending job")
            lu.assertEquals(successor.job.steps, steps, "render stale pending steps")
            lu.assertEquals(successor.batch.work.frames, frames, "render stale pending frames")
            lu.assertEquals(ui.reason:GetText(), successor.label, "render stale pending explanation")
            local callbacks = 0
            untilTrue(function()
                lu.assertIs(ui.buildJob, successor.job, "stable successor render")
                callbacks = callbacks + 1
                successor.driver.scripts.OnUpdate()
                lu.assertTrue(successor.batch.work.lastSteps <= 16)
            end, function()
                return ui.buildJob == nil
            end)
            lu.assertEquals(successor.job.status, "complete")
            lu.assertEquals(successor.batch.work.frames, callbacks, "render frame accounting")
            lu.assertEquals(successor.batch.work.steps, successor.job.steps, "render step accounting")
            lu.assertEquals(#ui.rows, 0, "filter successor rows")
            local rows, reason = ui.rows, ui.reason:GetText()
            frames = successor.batch.work.frames
            tick(f, callback, "renderStaleComplete")
            lu.assertIs(ui.rows, rows, "render stale completed rows")
            lu.assertIs(ui.buildBatch, successor.batch, "render stale completed batch")
            lu.assertEquals(successor.batch.work.frames, frames, "render stale completed frames")
            lu.assertEquals(ui.reason:GetText(), reason, "render stale completed reason")
        else
            lu.assertNil(ui.buildJob, "unsafe render retired")
            local frames, steps, reason = batch.work.frames, job.steps, ui.reason:GetText()
            tick(f, callback, "renderStaleComplete")
            lu.assertEquals(#ui.rows, 0, "retired render stays empty")
            lu.assertIs(ui.buildBatch, batch, "retired render batch")
            lu.assertEquals(batch.work.frames, frames, "retired render frames")
            lu.assertEquals(job.steps, steps, "retired render steps")
            lu.assertEquals(ui.reason:GetText(), reason, "retired render status")
            if mode == "clockError" then
                lu.assertEquals(batch.status, "failed", "render clock failure")
                lu.assertNil(ui.reason:GetText():find("PRIVATE_", 1, true), "sanitized render failure")
            elseif mode == "writeClock" then
                lu.assertEquals(S.Active(h, who.guid, 2913).scannedAt, 200, "persisted clock write")
            elseif mode == "combatCleanup" then
                tick(f, callback, "renderCombat")
                lu.assertEquals(#ui.rows, 0, "combat publication refused")
                state.combat = false
                tick(f, callback, "renderCombat")
                lu.assertEquals(#ui.rows, 0, "combat clearing does not retry")
                ui:Refresh()
                local recoveryJob, recoveryBatch, callbacks = ui.buildJob, ui.buildBatch, 0
                untilTrue(function()
                    lu.assertIs(ui.buildJob, recoveryJob, "stable combat recovery")
                    callbacks = callbacks + 1
                    ui.buildDriver.scripts.OnUpdate()
                    lu.assertTrue(recoveryBatch.work.lastSteps <= 16)
                end, function()
                    return ui.buildJob == nil
                end)
                lu.assertEquals(#ui.rows, 1, "explicit combat recovery")
                lu.assertEquals(ui.rows[1].key, who.guid .. ":2913:1")
                lu.assertEquals(recoveryJob.status, "complete")
                lu.assertEquals(recoveryBatch.work.frames, callbacks, "recovery frame accounting")
                lu.assertEquals(recoveryBatch.work.steps, recoveryJob.steps, "recovery step accounting")
            end
        end
        if mode ~= "writeClock" then
            unchanged()
        end
    end)
end

for _, name in ipairs({
    "optionsClock",
    "contextClock",
    "clockError",
    "hiddenClock",
    "writeClock",
    "retryCleanup",
    "combatCleanup",
}) do
    local mode = name
    T["test_render_" .. mode] = function()
        render(nil, mode)
    end
end
T.test_combined_terminal_clock_error = function()
    startup(nil, "combined")
end
for _, name in ipairs({ "beforeBatch", "terminalClock", "finishHide", "noRetry", "setupShow" }) do
    local mode = name
    T["test_source_" .. mode] = function()
        startup(nil, "source", mode)
    end
end
for _, name in ipairs({
    "createReturn",
    "createThrow",
    "setReturn",
    "setThrow",
    "showReturn",
    "showThrow",
    "failureHide",
    "failureSet",
}) do
    local mode = name
    T["test_setup_" .. mode] = function()
        startup(nil, "setup", mode)
    end
end
for _, name in ipairs({ "cancel", "entry", "workError", "finish", "batchFailure" }) do
    for _, edge in ipairs({ "jobCancel", "setScript", "hide" }) do
        local mode, boundary = name, edge
        if mode ~= "finish" or boundary ~= "jobCancel" then
            T["test_" .. mode .. "_" .. boundary] = function()
                startup(nil, (mode == "cancel" or mode == "entry") and "action" or "work", mode, boundary)
            end
        end
    end
end

function T.test_fault_sensitivity()
    local ns, hooks = modules(), {}
    local function kill(id, worker, mutate, marker)
        H.Kill(lu, id, hooks, "tick", function(f, original, phase)
            original()
            mutate(f, phase)
        end, function()
            worker(ns, hooks)
        end, marker)
    end
    local function combined(n, h)
        startup(n, "combined", nil, nil, h)
    end
    kill("stale root overwrite", combined, function(f, phase)
        if phase == "terminal" and f.replacement then
            f.env.CraftArmyDB = f.old.job.savedRoot
        end
    end, "pending root ownership")
    kill("stale job overwrite", combined, function(f, phase)
        if phase == "terminal" and f.replacement then
            f.cmd.storageJob = f.old.job
        end
    end, "replacement job ownership")
    kill("stale visible status overwrite", combined, function(f, phase)
        if phase == "terminal" and f.replacement then
            f.cmd.dashboard.reason:SetText("Old failure")
        end
    end, "replacement visible explanation")
    kill("leaked private startup error", combined, function(f, phase)
        if phase == "terminal" and f.replacement then
            f.cmd.collector.reason = f.cmd.collector.reason .. " PRIVATE_TERMINAL_CLOCK_ERROR"
        end
    end, "sanitized startup status")
    kill("stale callback work", combined, function(f, phase)
        if phase == "stalePending" then
            f.replacement.job:Step()
        end
    end, "stale callback pending steps")
    kill("surviving armed driver", combined, function(f, phase)
        if phase == "successor" and f.cmd.collector.db then
            f.replacement.frame:SetScript("OnUpdate", f.callback)
        end
    end, "successor driver disarmed")
    kill("lost source drift explanation", function(n, h)
        startup(n, "source", "noRetry", nil, h)
    end, function(f, phase)
        if phase == "terminal" then
            f.cmd.collector.blockReason = "Unknown"
        end
    end, "current source drift explanation")
    kill("leaked private render error", function(n, h)
        render(n, "clockError", h)
    end, function(f, phase)
        if phase == "renderTerminal" then
            f.cmd.dashboard.reason:SetText("PRIVATE_RENDER_CLOCK")
        end
    end, "sanitized render failure")
end

function T.test_wrapper_cleanup_on_errors()
    for _, phase in ipairs({ "setup", "delegate", "body" }) do
        local object = {
            api = function()
                error("delegate")
            end,
        }
        local original = object.api
        local ok, why = pcall(function()
            scope(function(wrap)
                wrap(object, "api", function(delegate)
                    return delegate()
                end)
                if phase == "delegate" then
                    object.api()
                end
                error(phase)
            end)
        end)
        lu.assertFalse(ok)
        lu.assertNotNil(why:find(phase, 1, true))
        lu.assertIs(object.api, original, "failure path binding restoration")
    end
end

return T
