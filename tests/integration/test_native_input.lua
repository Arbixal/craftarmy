local lu = ...
local H = assert(loadfile("tests/fixtures/cooking_enchant.lua"))()
local F = assert(loadfile("tests/fixtures/core_validation.lua"))()
local Repair = assert(loadfile("tests/fixtures/viewport_repair.lua"))()
local function check(v, why)
    lu.assertTrue(not not v, why)
end
local function eq(a, b, why)
    if type(a) == "table" or type(b) == "table" then
        lu.assertIs(a, b, why)
    else
        lu.assertEquals(a, b, why)
    end
end
local B, T = Repair.Bind({ check = check, eq = eq }), {}
local function oldOffset(mode, repair, hooks)
    B.Scope(function(set)
        local f = repair and B.Deferred(set) or B.New(48)
        local unchanged = F.Unchanged(lu, { f.root, f.collector.fresh, f.ui.rows })
        B.AtLast(f, set, repair, function()
            if mode == "direct" then
                f.ui:ScrollTo(0)
            elseif mode == "drag" then
                f.ui.scrollbar.scripts.OnValueChanged(f.ui.scrollbar, 0)
            else
                f.ui.viewport.scripts.OnMouseWheel(f.ui.viewport, 1)
            end
        end, function()
            if not repair then
                f.ui:QueueScroll(3)
            end
            B.Frame(f, hooks)
        end)
        lu.assertEquals(f.ui.offset, repair and 9 or 3, "one entered commit per callback")
        B.Frame(f, hooks)
        lu.assertEquals(f.ui.offset, 0, "old offset input survives next callback")
        B.Frame(f)
        lu.assertEquals(f.ui.offset, 0)
        check(f.ui:ActionsReady())
        unchanged()
    end)
end
for _, input in ipairs({ "direct", "drag", "wheel" }) do
    local mode = input
    T["test_native_old_offset_" .. mode] = function()
        oldOffset(mode, false)
    end
end
function T.test_repair_old_offset()
    oldOffset("drag", true)
end
for _, edge in ipairs({ "dequeued-source", "pretransaction-visibility" }) do
    local boundary = edge
    T["test_preentry_" .. boundary:gsub("%W", "_")] = function()
        B.Scope(function(set)
            local f, fired, absent = B.New(48), false, false
            f.ui:QueueScroll(3)
            local function submit()
                if fired then
                    return
                end
                fired = true
                absent = B.Inspect(f, "operation") == nil
                f.ui:QueueScroll(0)
            end
            if boundary == "dequeued-source" then
                local original = f.ns.Storage.Check
                set(f.ns.Storage, "Check", function(...)
                    submit()
                    return original(...)
                end)
            else
                set(f.ui.frame, "hook", function(_, key)
                    if key == "IsShown" then
                        submit()
                    end
                end)
            end
            B.Frame(f)
            check(fired, "pre-entry boundary reached")
            check(absent, "dequeued request precedes actual operation entry")
            lu.assertEquals(f.ui.offset, 3)
            B.Frame(f)
            lu.assertEquals(f.ui.offset, 0, "pre-entry old offset survives")
        end)
    end
end
local function idle(queued, hooks)
    local f = B.New(48)
    local unchanged = F.Unchanged(lu, { f.root, f.collector.fresh, f.ui.rows })
    if queued then
        f.ui:QueueScroll(3)
        check(B.Inspect(f, "request"), "ordinary request queued")
    end
    local stats = B.ObserveIdle(f, function()
        local function body()
            for _ = 1, 100 do
                f.ui:QueueScroll(0)
                f.ui:ScrollTo(0)
                f.ui.viewport.scripts.OnMouseWheel(f.ui.viewport, 1)
            end
        end
        if hooks and hooks.idle then
            hooks.idle(f, body)
        else
            body()
        end
    end)
    for label, value in pairs(stats) do
        lu.assertEquals(value, 0, "zero idle " .. label)
    end
    check(not B.Inspect(f, "request"), "true idle clears ordinary request")
    B.Frame(f)
    lu.assertEquals(f.ui.offset, 0)
    unchanged()
end
for _, pending in ipairs({ false, true }) do
    local queued = pending
    T["test_idle_" .. tostring(queued)] = function()
        idle(queued)
    end
end
local function incompatible(repair, mode, hooks)
    B.Scope(function(set)
        local f = repair and B.Deferred(set) or B.New(48)
        local successor, submitted, entered
        local dispatches, callback = 0, f.ui.frame.scripts.OnUpdate
        set(f.ui.frame.scripts, "OnUpdate", function(...)
            dispatches = dispatches + 1
            return callback(...)
        end)
        B.AtLast(f, set, repair, function()
            entered = B.Inspect(f, "operation")
            f.ui:QueueScroll(0)
            submitted = B.Inspect(f, "request")
            if mode == "serial" then
                f.collector.serial = f.collector.serial + 1
            elseif mode == "fresh" then
                f.collector.fresh = {}
            elseif mode == "guid" then
                f.ui.options.currentPlayerGUID = "different"
            else
                successor = B.Successor(f, 6)
                submitted = B.Inspect(f, "request")
            end
        end, function()
            if not repair then
                f.ui:QueueScroll(3)
            end
            f.phase = "firstCallback"
            B.Frame(f, hooks)
        end)
        -- Offset zero alone cannot distinguish rejection from an illegal early
        -- return-to-zero commit. Observe the REAL request and public dispatcher.
        lu.assertNotNil(entered, "LAST input submitted during entered operation")
        lu.assertNotNil(submitted, "real LAST request captured")
        lu.assertEquals(f.ui.offset, 0, "first callback cannot commit old entered destination or successor six")
        lu.assertIs(B.Inspect(f, "request"), submitted, "LAST request waits for next callback")
        lu.assertNil(B.Inspect(f, "operation"), "first operation retired")
        lu.assertEquals(dispatches, 1, "one first callback dispatch")
        if successor then
            lu.assertEquals(submitted.target, 6, "successor six still queued after first callback")
            lu.assertIs(f.ui.rows, successor.rows)
            lu.assertIs(f.ui.completed, successor.completed)
            lu.assertIs(f.ui.completed.context, successor.context)
        else
            lu.assertEquals(submitted.target, 0, "incompatible old-offset request not prematurely dequeued")
            lu.assertIs(submitted.parent, entered, "LAST old-offset operation ancestry")
            check(f.ui.retained or not f.ui:ActionsReady(), "first incompatible source stays unavailable")
        end
        f.phase = "nextCallback"
        B.Frame(f, hooks)
        if successor then
            lu.assertIs(f.ui.rows, successor.rows)
            lu.assertIs(f.ui.completed, successor.completed)
            lu.assertIs(f.ui.completed.context, successor.context)
            lu.assertEquals(f.ui.offset, 6, "only successor target six")
        else
            lu.assertEquals(f.ui.offset, 0, "incompatible entered destination rejected")
            check(f.ui.retained or not f.ui:ActionsReady(), "incompatible source stays unavailable")
        end
        lu.assertEquals(dispatches, 2, "one explicit next callback dispatch")
    end)
end
for _, repairing in ipairs({ false, true }) do
    for _, changing in ipairs({ "serial", "fresh", "guid", "publication" }) do
        local repair, mode = repairing, changing
        T["test_incompatible_" .. tostring(repair) .. "_" .. mode] = function()
            incompatible(repair, mode)
        end
    end
end
function T.test_fault_sensitivity()
    local hooks = {}
    H.Kill(lu, "dropped old offset", hooks, "frame", function(f, original)
        original()
        if f.ui.offset == 3 then
            f.ui:QueueScroll(3)
        end
    end, function()
        oldOffset("direct", false, hooks)
    end, "old offset input survives next callback")
    H.Kill(lu, "recursive old offset drain", hooks, "frame", function(f, original)
        original()
        if f.ui.offset == 3 then
            f.ui.frame.scripts.OnUpdate(f.ui.frame, 0.016)
        end
    end, function()
        oldOffset("drag", false, hooks)
    end, "one entered commit per callback")
    H.Kill(lu, "idle clock work", hooks, "idle", function(f, original)
        original()
        f.collector:Now()
    end, function()
        idle(true, hooks)
    end, "zero idle Clock")
    H.Kill(lu, "inherited old publication input", hooks, "frame", function(f, original)
        original()
        if f.phase == "nextCallback" then
            f.ui:QueueScroll(0)
            f.ui.frame.scripts.OnUpdate(f.ui.frame, 0.016)
        end
    end, function()
        incompatible(true, "publication", hooks)
    end, "only successor target six")
    for _, repairing in ipairs({ false, true }) do
        local repair = repairing
        H.Kill(lu, "early incompatible drain " .. tostring(repair), hooks, "frame", function(f, original)
            original()
            if f.phase == "firstCallback" then
                -- Run the real next callback early. In both cases offset remains
                -- zero: only request/dispatch evidence can detect this fault.
                f.ui.frame.scripts.OnUpdate(f.ui.frame, 0.016)
            end
        end, function()
            incompatible(repair, "serial", hooks)
        end, repair and "one first callback dispatch" or "LAST request waits for next callback")
    end
end
function T.test_scope_restores_errors()
    for _, phase in ipairs({ "setup", "delegate", "body" }) do
        local object = {
            api = function()
                error("delegate")
            end,
        }
        local original = object.api
        local ok, why = pcall(function()
            B.Scope(function(set)
                set(object, "api", function()
                    return original()
                end)
                if phase == "delegate" then
                    object.api()
                end
                error(phase)
            end)
        end)
        lu.assertFalse(ok)
        check(tostring(why):find(phase, 1, true))
        lu.assertIs(object.api, original, "repair scope restored after " .. phase)
    end
end
return T
