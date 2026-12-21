local lu = ...
local F = assert(loadfile("tests/fixtures/dashboard_interaction.lua"))()
local H = assert(loadfile("tests/fixtures/cooking_enchant.lua"))()
local T, faults = {}, {}
local eq, same = lu.assertEquals, lu.assertIs

local function act(key, operation, ...)
    return (faults[key] or operation)(...)
end

local function refresh(ui)
    ui:Refresh()
end

local function footer(ui, enabled, phase)
    for n = 1, 3 do
        eq(ui.footer[n].style.SetEnabled[1], enabled, phase .. " footer " .. n)
    end
end

local function lifecycle()
    local f = F.new(lu)
    local ui, c = f.ui, f.collector
    local saved, guard = F.saved(lu, f), f.accounting()
    eq(#ui.rows, 8)
    eq(ui:ActionsReady(), true)
    footer(ui, true, "initial")
    F.scoped(function(replace)
        local requests, scans = 0, 0
        replace(c, "Request", function()
            requests = requests + 1
            error("cleanup must not request collection")
        end)
        replace(c, "Scan", function()
            scans = scans + 1
            error("cleanup must not scan")
        end)
        local rows, completed = ui.rows, ui.completed
        local immutable = F.saved(lu, f, true)
        act("refresh", refresh, ui)
        footer(ui, false, "pending")
        local job = ui.buildJob
        lu.assertNotNil(job, "refresh installs asynchronous job")
        eq(job.status, "running")
        eq(ui.retained, true)
        eq(ui:ActionsReady(), false)
        same(ui.rows, rows, "pending rows")
        same(ui.completed, completed, "pending completion")
        local steps = job.steps
        ui:Render()
        same(ui.buildJob, job, "render keeps pending job")
        eq(job.steps, steps, "render does not step")
        footer(ui, false, "render")
        for _ = 1, 3 do
            act("coalesce", refresh, ui)
            same(ui.buildJob, job, "repeated refresh coalesces")
            eq(job.steps, steps, "repeated refresh does not step")
            same(ui.rows, rows, "coalesced rows")
            same(ui.completed, completed, "coalesced completion")
            eq(ui.retained, true)
            eq(ui:ActionsReady(), false)
            footer(ui, false, "coalesced")
        end
        immutable()
        eq(requests, 0, "zero collection requests")
        eq(scans, 0, "zero collection scans")
        F.pump(ui)
        eq(job.status, "complete")
        eq(ui.buildJob, nil)
        lu.assertFalse(rawequal(ui.rows, rows), "completed rows published")
        same(ui.completed.rows, ui.rows)
        eq(#ui.rows, 8)
        eq(ui.retained, false)
        eq(ui:ActionsReady(), true)
        footer(ui, true, "completed")
        eq(requests, 0, "zero collection requests after pump")
        eq(scans, 0, "zero collection scans after pump")
        saved()

        ui:Refresh()
        lu.assertNotNil(ui.buildJob)
        eq(ui.retained, true, "source loss begins already retained")
        eq(#ui.rows, 8)
        footer(ui, false, "source pending")
        replace(c, "db", nil)
        local ready = act("source", ui.ActionsReady, ui)
        eq(ready, false, "source loss blocks actions")
        eq(#ui.rows, 0, "source loss clears rows")
        eq(ui.completed, nil, "source loss clears completion")
        eq(requests, 0)
        eq(scans, 0)
        saved()
        guard()
    end)
end

local function invoke(callback)
    callback()
end

local function reentry(boundary)
    local f = F.new(lu)
    local ui = f.ui
    local saved, guard = F.saved(lu, f), f.accounting()
    local rows = ui.rows
    eq(#rows, 8)
    ui:Refresh()
    local old, callback = ui.buildJob, ui.buildDriver.scripts.OnUpdate
    lu.assertNotNil(old)
    eq(old.status, "running")
    local immutable = F.saved(lu, f, true)
    F.scoped(function(replace)
        local object = boundary == "visibility" and ui.frame or f.env
        local method = boundary == "visibility" and "IsShown" or "InCombatLockdown"
        local original, fired, successor = object[method], false
        replace(object, method, function(...)
            -- Earlier visibility/combat checks must not arm this replacement.
            if not fired and old.status == "complete" and ui.buildJob == nil then
                fired = true
                ui.options.character = "no matching character"
                ui:Refresh()
                successor = ui.buildJob
                lu.assertNotNil(successor, "post-cleanup successor installed")
                lu.assertFalse(rawequal(successor, old), "distinct successor")
                eq(successor.status, "running")
            end
            return original(...)
        end)
        local ticks = 0
        while not fired do
            ticks = ticks + 1
            lu.assertTrue(ticks < 10000, "post-cleanup driver bound")
            act("drive", invoke, callback)
        end
        replace(object, method, original)
        eq(old.status, "complete", "old job really completed")
        eq(ui.buildDriver.scripts.OnUpdate == callback, false, "successor owns driver")
        act(boundary .. "Continuation", function() end, ui)
        same(ui.rows, rows, boundary .. " continuation rows")
        same(ui.buildJob, successor, boundary .. " continuation job")
        eq(ui.retained, true)
        eq(ui:ActionsReady(), false)
        footer(ui, false, boundary .. " successor")
        immutable()
        act(boundary .. "Replay", invoke, callback, ui)
        same(ui.rows, rows, boundary .. " replay rows")
        same(ui.buildJob, successor, boundary .. " replay job")
        eq(ui.retained, true)
        eq(ui:ActionsReady(), false)
        immutable()
        F.pump(ui)
        eq(successor.status, "complete")
        eq(ui.buildJob, nil)
        eq(#ui.rows, 0, "successor publishes no matching rows")
        lu.assertFalse(rawequal(ui.rows, rows))
        same(ui.completed.rows, ui.rows)
        eq(ui.retained, false)
        saved()
        guard()
    end)
end

T.test_lifecycle = lifecycle
function T.test_post_cleanup_visibility()
    reentry("visibility")
end
function T.test_post_cleanup_combat()
    reentry("combat")
end

function T.test_fault_sensitivity()
    local probes = {}
    for n = 1, 3 do
        local index = n
        probes[#probes + 1] = {
            "refresh",
            function(ui)
                ui:Refresh()
                ui.footer[index]:SetEnabled(true)
            end,
            lifecycle,
            "pending footer " .. index,
        }
    end
    for _, method in ipairs({ "Request", "Scan" }) do
        local key = method
        probes[#probes + 1] = {
            "coalesce",
            function(ui)
                ui:Refresh()
                pcall(ui.collector[key], ui.collector)
            end,
            lifecycle,
            key == "Request" and "zero collection requests" or "zero collection scans",
        }
    end
    probes[#probes + 1] = {
        "coalesce",
        function(ui)
            ui:StopBuild()
            ui:Refresh()
        end,
        lifecycle,
        "repeated refresh coalesces",
    }
    probes[#probes + 1] = {
        "source",
        function()
            return false
        end,
        lifecycle,
        "source loss clears rows",
    }
    probes[#probes + 1] = {
        "source",
        function(ui)
            ui.rows = {}
            return false
        end,
        lifecycle,
        "source loss clears completion",
    }
    probes[#probes + 1] = {
        "source",
        function(ui)
            ui:ActionsReady()
            return true
        end,
        lifecycle,
        "source loss blocks actions",
    }
    for _, boundary in ipairs({ "visibility", "combat" }) do
        local selected = boundary
        for _, phase in ipairs({ "Continuation", "Replay" }) do
            local point = phase
            for _, binding in ipairs({ "rows", "job" }) do
                local target = binding
                probes[#probes + 1] = {
                    selected .. point,
                    function(first, ui)
                        if point == "Replay" then
                            first()
                        else
                            ui = first
                        end
                        if target == "rows" then
                            ui.rows = {}
                        else
                            ui.buildJob = nil
                        end
                    end,
                    function()
                        reentry(selected)
                    end,
                    selected .. (point == "Replay" and " replay " or " continuation ") .. target,
                }
            end
        end
    end
    probes[#probes + 1] = {
        "drive",
        function() end,
        function()
            reentry("visibility")
        end,
        "post-cleanup driver bound",
    }
    for n, probe in ipairs(probes) do
        H.Kill(lu, "cleanup-" .. n, faults, probe[1], probe[2], probe[3], probe[4])
    end
end

return T
