local lu = ...
local F = assert(loadfile("tests/fixtures/dashboard_interaction.lua"))()
local H = assert(loadfile("tests/fixtures/cooking_enchant.lua"))()
local T, faults = {}, {}
local eq, same = lu.assertEquals, lu.assertIs

-- Fault probes replace real worker operations, never expectations or fixture setup.
local function act(key, operation, ...)
    return (faults[key] or operation)(...)
end

local function fixture(count)
    return F.new(lu, { count = count or 24 })
end

local function tick(ui, elapsed)
    ui.frame.scripts.OnUpdate(ui.frame, elapsed)
end

local function drag(ui, target)
    ui.scrollbar:SetValue(target)
end

local function wheel(ui, delta)
    ui.viewport.scripts.OnMouseWheel(ui.viewport, delta)
end

local function paints(ui, replace)
    local count, original = 0, ui.Render
    replace(ui, "Render", function(...)
        count = count + 1
        return original(...)
    end)
    return function(reset)
        local result = count
        if reset then
            count = 0
        end
        return result
    end
end

local function owner(ui)
    return { rows = ui.rows, completed = ui.completed, offset = ui.offset, job = ui.buildJob }
end

local function unchanged(ui, before)
    same(ui.rows, before.rows, "rows owner")
    same(ui.completed, before.completed, "completion owner")
    same(ui.buildJob, before.job, "job owner")
    eq(ui.offset, before.offset, "offset owner")
end

local function dispatch()
    local f = fixture(45)
    local ui, c = f.ui, f.collector
    F.scoped(function(replace)
        local p = paints(ui, replace)
        ui:ScrollTo(1)
        eq(p(true), 1)
        for _ = 1, 100 do
            ui:ScrollTo(1)
        end
        eq(p(), 0)
        for target = 2, 25 do
            drag(ui, target)
        end
        eq(ui.offset, 1)
        eq(p(), 0)
        act("dispatch", tick, ui, 0)
        eq(ui.offset, 25, "dispatch final target")
        eq(p(true), 1)
        for _ = 1, 100 do
            drag(ui, 25.001)
        end
        tick(ui, 0)
        drag(ui, 10)
        drag(ui, 25)
        tick(ui, 0)
        eq(p(), 0)
        drag(ui, 10)
        wheel(ui, 1)
        tick(ui, 0)
        eq(ui.offset, 22)
        eq(p(), 1)
        tick(ui, 0)
        eq(p(), 1)
        drag(ui, 4)
        ui:ScrollTo(22)
        tick(ui, 0)
        eq(p(), 1)

        local guard, earlier = f.accounting(true), F.saved(lu, f, true)
        local row = ui.rows[1]
        local value, state = row.concentrationValue, row.concentrationState
        replace(row, "concentrationValue", {
            quantity = 400,
            maxQuantity = 1000,
            rechargingCycleDurationMS = 1000,
            rechargingAmountPerCycle = 1,
        })
        replace(row, "concentrationState", { observedAt = 10 })
        local calls = 0
        replace(c, "Now", function()
            calls = calls + 1
            return 260
        end)
        ui:ScrollTo(0)
        local verify = F.saved(lu, f, true)
        p(true)
        calls = 0
        tick(ui, 29)
        eq(p(), 0)
        drag(ui, 1)
        tick(ui, 1)
        eq(p(), 1)
        eq(calls, 1)
        tick(ui, 29)
        eq(p(), 1)
        tick(ui, 1)
        eq(p(), 2)
        for _, elapsed in ipairs({ false, -1, 0 / 0, math.huge, -math.huge, "30" }) do
            local target = ui.offset == 1 and 2 or 1
            drag(ui, target)
            tick(ui, elapsed)
            eq(ui.offset, target)
        end
        drag(ui, 3)
        tick(ui, nil)
        eq(ui.offset, 3)
        replace(c, "Now", function()
            error("synthetic clock failure")
        end)
        drag(ui, 0)
        act("clockFallback", tick, ui, 0)
        eq(ui.offset, 0, "clock fault still commits scroll target")
        eq(ui.widgets[1].cells[f.ns.ViewModel.index.Concentration].estimate:IsShown(), false)
        replace(c, "Now", function()
            return 260
        end)
        drag(ui, 1)
        tick(ui, 0)
        drag(ui, 0)
        tick(ui, 0)
        eq(ui.widgets[1].cells[f.ns.ViewModel.index.Concentration].label:GetText(), "~650/1000")
        verify()
        row.concentrationValue, row.concentrationState = value, state
        earlier()
        guard()
    end)
end

local function counts()
    local f = F.new(lu, { counts = true })
    local ui, template = f.ui, f.ui.rows[1]
    lu.assertNotNil(template)
    F.scoped(function(replace)
        local p = paints(ui, replace)
        for _, count in ipairs({ 0, 1, 12, 13, 37, 5000 }) do
            ui:StopBuild()
            ui.rows, ui.offset = {}, 0
            for n = 1, count do
                ui.rows[n] = template
            end
            lu.assertTrue(ui:Render())
            local maximum = math.max(0, count - 12)
            eq(ui.scrollbar.minimum, 0)
            eq(ui.scrollbar.maximum, maximum)
            eq(ui.scrollThumb.style.SetColorTexture[4], 1)
            p(true)
            for _ = 1, 100 do
                ui:ScrollTo(0)
            end
            eq(p(), 0)
            drag(ui, count)
            eq(ui.offset, 0)
            eq(p(), 0)
            act("counts", tick, ui, 0)
            eq(ui.offset, maximum, "counts bottom target")
            eq(p(true), maximum > 0 and 1 or 0)
            eq(
                ui.rowRange:GetText(),
                count == 0 and "No matching rows" or "Rows " .. (maximum + 1) .. "–" .. count .. " of " .. count
            )
            drag(ui, 0)
            tick(ui, 0)
            eq(ui.offset, 0)
            eq(p(true), maximum > 0 and 1 or 0)
            for _ = 1, 100 do
                drag(ui, 0)
            end
            tick(ui, 0)
            eq(p(), 0)
            if maximum > 0 then
                drag(ui, maximum)
                ui.frame:Hide()
                tick(ui, 0)
                eq(p(), 0)
                eq(ui.offset, 0)
                ui.frame:Show()
                tick(ui, 0)
                eq(p(), 0)
            end
            eq(#ui.widgets, 12)
        end
    end)
end

local invalidations = {
    Hide = function(f)
        f.ui.frame:Hide()
    end,
    Retain = function(f)
        f.ui:Retain("interaction")
    end,
    StopBuild = function(f)
        f.ui:StopBuild()
    end,
    DropCompleted = function(f)
        f.ui:DropCompleted()
    end,
    filter = function(f)
        f.ui.options.character = "no match"
        f.ui:Refresh()
    end,
    archived = function(f)
        f.ui.options.archived = true
        f.ui:Refresh()
    end,
    source = function(f)
        f.collector.db = f.ns.Storage.New()
    end,
    GUID = function(f)
        f.ui.options.currentPlayerGUID = "Player-Replacement"
    end,
    options = function(f)
        f.ui.options = assert(f.ns.Core.Copy(f.ui.options))
    end,
    rows = function(f)
        f.ui.rows = { unpack(f.ui.rows) }
    end,
    completed = function(f)
        f.ui.completed = { rows = f.ui.rows, context = f.ui.completed.context }
    end,
    serial = function(f)
        f.collector.serial = f.collector.serial + 1
    end,
    fresh = function(f)
        f.collector.fresh = {}
    end,
    revision = function(f)
        f.collector.revision = f.collector.revision + 1
    end,
}

local function owners()
    for _, name in ipairs({
        "Hide",
        "Retain",
        "StopBuild",
        "DropCompleted",
        "filter",
        "archived",
        "source",
        "GUID",
        "options",
        "rows",
        "completed",
        "serial",
        "fresh",
        "revision",
    }) do
        local f = fixture()
        local ui = f.ui
        drag(ui, 3)
        invalidations[name](f)
        local before = owner(ui)
        F.scoped(function(replace)
            local p = paints(ui, replace)
            act("owners", tick, ui, 0)
            tick(ui, 0)
            eq(p(), 0, "owners stale callback")
            unchanged(ui, before)
        end)
    end
    local f = fixture()
    local ui = f.ui
    ui:Refresh()
    eq(ui.retained, true)
    local job, verify = ui.buildJob, F.saved(lu, f)
    F.scoped(function(replace)
        local p = paints(ui, replace)
        drag(ui, 3)
        tick(ui, 0)
        eq(p(), 1)
        eq(ui.offset, 3)
        same(ui.buildJob, job)
        eq(ui:ActionsReady(), false)
        for n = 1, 3 do
            eq(ui.footer[n].style.SetEnabled[1], false)
        end
        local cell = ui.widgets[1].cells[f.ns.ViewModel.index.Name]
        cell.scripts.OnEnter(cell)
        lu.assertNotNil(table.concat(f.env.GameTooltip.lines, "\n"):find("Previous saved values", 1, true))
        verify()
    end)
end

local function boundary(f, name)
    local ui = f.ui
    local sites = {
        visibility = { ui.frame, "IsShown" },
        combat = { f.env, "InCombatLockdown" },
        clock = { f.collector, "Now" },
        range = { ui.scrollbar, "SetMinMaxValues" },
        value = { ui.scrollbar, "SetValue" },
        label = { ui.widgets[1].cells[f.ns.ViewModel.index.Name].label, "SetText" },
        text = { ui.rowRange, "SetText" },
    }
    return unpack(assert(sites[name]))
end

local function nativeOwners(mode, only)
    for _, name in ipairs(only or { "visibility", "combat", "clock", "range", "value", "label", "text" }) do
        local f = fixture()
        local ui, fired, successor, nextTarget = f.ui, false
        local verify = F.saved(lu, f)
        drag(ui, 3)
        F.scoped(function(replace)
            local p = paints(ui, replace)
            local target, method = boundary(f, name)
            local original = target[method]
            replace(target, method, function(...)
                local result = original(...)
                if not fired then
                    fired = true
                    if mode == "fault" then
                        error("synthetic native fault")
                    elseif mode == "return" or mode == "throw" then
                        ui.options.sortColumn = f.ns.ViewModel.index.Name
                        ui:Refresh()
                        F.pump(ui)
                        successor = owner(ui)
                        nextTarget = ui.offset == 4 and 5 or 4
                        drag(ui, nextTarget)
                        if mode == "throw" then
                            error("old owner throws after successor")
                        end
                    else
                        tick(ui, 30)
                    end
                end
                return result
            end)
            tick(ui, 30)
            replace(target, method, original)
            eq(fired, true)
            if successor then
                unchanged(ui, successor)
                p(true)
                act(mode == "return" and "successorReturn" or "successorThrow", tick, ui, 0)
                eq(p(), 1, "successor " .. mode .. " next paint")
                eq(ui.offset, nextTarget)
            elseif mode == "reentry" then
                eq(p(), 1)
                eq(ui.offset, 3)
            else
                lu.assertTrue(p() <= 1)
                p(true)
                tick(ui, 0)
                eq(p(), 0)
                ui:Refresh()
                F.pump(ui)
                p(true)
                drag(ui, ui.offset == 3 and 4 or 3)
                tick(ui, 0)
                eq(p(), 1)
            end
            verify()
        end)
    end
end

local function noAcquisition()
    local f = fixture(45)
    local ui, c, v = f.ui, f.collector, f.ns.ViewModel
    local guard, verify = f.accounting(true), F.saved(lu, f, true)
    F.scoped(function(replace)
        local forbiddenCalls = 0
        local function forbidden()
            forbiddenCalls = forbiddenCalls + 1
            error("presentation attempted acquisition/build")
        end
        for _, key in ipairs({ "Build", "NewBuildJob", "Row" }) do
            replace(v, key, forbidden)
        end
        replace(table, "sort", forbidden)
        for _, key in ipairs({ "Scan", "Request", "Context", "Login" }) do
            replace(c, key, forbidden)
        end
        replace(f.env, "UnitGUID", forbidden)
        local clocks = 0
        replace(c, "Now", function()
            clocks = clocks + 1
            return 500
        end)
        ui:ScrollTo(1)
        eq(clocks, 1)
        for _ = 1, 100 do
            act("noAcquisition", ui.ScrollTo, ui, 1)
        end
        eq(clocks, 1, "presentation repeated offset clock")
        local row, text = ui.widgets[1].row, ui.rowRange:GetText()
        for target = 2, 25 do
            drag(ui, target)
        end
        same(ui.widgets[1].row, row)
        eq(ui.rowRange:GetText(), text)
        eq(ui.offset, 1)
        eq(clocks, 1)
        tick(ui, 30)
        eq(clocks, 2)
        same(ui.widgets[1].row, ui.rows[26])
        eq(ui.offset, 25)
        wheel(ui, 1)
        tick(ui, 0)
        eq(clocks, 3)
        eq(ui.offset, 22)
        eq(#ui.widgets, 12)
        eq(forbiddenCalls, 0)
        guard()
        verify()
    end)
end

local function sameOwner(throws, only)
    for _, name in ipairs(only or { "queueVisibility", "flushVisibility", "combat", "clock", "paint" }) do
        local f = fixture()
        local ui, fired = f.ui, false
        F.scoped(function(replace)
            local p = paints(ui, replace)
            if name ~= "queueVisibility" then
                drag(ui, 3)
            end
            local site = (name == "queueVisibility" or name == "flushVisibility") and "visibility"
                or name == "paint" and "text"
                or name
            local target, method = boundary(f, site)
            local original = target[method]
            replace(target, method, function(...)
                local result = original(...)
                if not fired then
                    fired = true
                    drag(ui, 5)
                    if throws then
                        error("same owner callback throws")
                    end
                end
                return result
            end)
            if name == "queueVisibility" then
                drag(ui, 3)
            else
                tick(ui, 30)
            end
            replace(target, method, original)
            eq(fired, true)
            local before = p()
            act(throws and "sameThrow" or "sameReturn", tick, ui, 0)
            if throws and name == "paint" then
                eq(ui.retained, true)
                eq(p(), before)
            else
                eq(ui.offset, 5, "same owner " .. tostring(throws) .. " target")
                eq(p(), before + 1)
            end
            tick(ui, 0)
            eq(p(), (throws and name == "paint") and before or before + 1)
        end)
    end
end

local function staleTimer()
    local f = fixture()
    local ui = f.ui
    drag(ui, 3)
    ui.options = assert(f.ns.Core.Copy(ui.options))
    F.scoped(function(replace)
        local p = paints(ui, replace)
        act("staleTimer", tick, ui, 30)
        eq(p(), 1, "stale queue ordinary timer")
        eq(ui.offset, 0)
        tick(ui, 0)
        eq(p(), 1)
    end)
end

local function drift()
    for _, site in ipairs({ "visibility", "clock", "value", "text" }) do
        for _, action in ipairs({ "source", "GUID", "Hide", "Retain" }) do
            local f = fixture()
            local ui, fired = f.ui, false
            local verify = F.saved(lu, f)
            drag(ui, 3)
            F.scoped(function(replace)
                local target, method = boundary(f, site)
                local original = target[method]
                replace(target, method, function(...)
                    local result = original(...)
                    if not fired then
                        fired = true
                        invalidations[action](f)
                    end
                    return result
                end)
                tick(ui, 0)
                replace(target, method, original)
                eq(fired, true)
                local before, p = owner(ui), paints(ui, replace)
                act("drift", tick, ui, 0)
                eq(p(), 0, "drift retires queue")
                unchanged(ui, before)
                eq(ui:ActionsReady(), false)
                verify()
                if action == "Hide" then
                    ui:Toggle()
                    F.pump(ui)
                    p(true)
                    tick(ui, 0)
                    eq(p(), 0)
                end
            end)
        end
    end
end

local function wheelFault()
    local f = fixture()
    local ui = f.ui
    drag(ui, 3)
    F.scoped(function(replace)
        local original = ui.frame.IsShown
        replace(ui.frame, "IsShown", function()
            error("wheel visibility throws")
        end)
        act("wheelFault", wheel, ui, -1)
        replace(ui.frame, "IsShown", original)
        local p = paints(ui, replace)
        tick(ui, 0)
        eq(p(), 0, "failed wheel revokes drag")
        eq(ui.offset, 0)
        ui:ScrollTo(3)
        eq(p(), 1)
        eq(ui.offset, 3)
    end)
end

T.test_dispatch = dispatch
T.test_counts = counts
T.test_owners_and_pending_retained = owners
T.test_no_acquisition = noAcquisition
T.test_same_owner_return = function()
    sameOwner(false)
end
T.test_same_owner_throw = function()
    sameOwner(true)
end
T.test_stale_timer = staleTimer
T.test_drift = drift
T.test_wheel_fault = wheelFault
function T.test_saved_display_live_binding_faults()
    local f = F.new(lu)
    local verify = F.saved(lu, f, true)
    for _, binding in ipairs({
        { f.collector, "fresh" },
        { f.ui, "rows" },
    }) do
        local object, key = unpack(binding)
        local original = object[key]
        local copy = assert(f.ns.Core.Copy(original))
        eq(copy, original, "equal-content replacement")
        lu.assertFalse(rawequal(copy, original), "distinct replacement identity")
        H.Kill(lu, "U14-live-" .. key, object, key, copy, verify, "live " .. key .. " binding")
    end
    verify()
end

function T.test_support_small_seed_no_toggle_and_protected_raw_cleanup()
    local f = F.new(lu, { toggle = false })
    eq(f.ui.frame, nil, "creation probes can install before Toggle")
    local guard, verify = f.accounting(), F.saved(lu, f)
    f.ui:Toggle()
    F.pump(f.ui)
    eq(#f.ui.rows, 8)
    eq(#f.ui.widgets, 12)
    guard()
    verify()
    local presentation = f.accounting(true)
    f.ui:Render()
    presentation()
    local object = setmetatable({}, { __index = { inherited = function() end } })
    local originalSort, marker = table.sort, "cleanup assertion sentinel"
    local ok, why = pcall(function()
        F.scoped(function(replace)
            replace(object, "inherited", false)
            replace(object, "inherited", true)
            replace(table, "sort", function()
                error("must restore")
            end)
            lu.assertTrue(false, marker)
        end)
    end)
    eq(ok, false)
    lu.assertNotNil(why:find(lu.FAILURE_PREFIX, 1, true))
    lu.assertNotNil(why:find(marker, 1, true))
    eq(rawget(object, "inherited"), nil)
    same(table.sort, originalSort)
end
for _, mode in ipairs({ "fault", "return", "throw", "reentry" }) do
    local selected = mode
    T["test_native_owner_" .. selected] = function()
        nativeOwners(selected)
    end
end

function T.test_fault_sensitivity()
    local function omit() end
    local function forcePaint(ui)
        ui:Render()
    end
    local probes = {
        { "dispatch", omit, dispatch, "dispatch final target" },
        { "clockFallback", omit, dispatch, "clock fault still commits scroll target" },
        { "counts", omit, counts, "counts bottom target" },
        { "owners", forcePaint, owners, "owners stale callback" },
        { "noAcquisition", forcePaint, noAcquisition, "presentation repeated offset clock" },
        {
            "sameReturn",
            omit,
            function()
                sameOwner(false, { "clock" })
            end,
            "same owner false target",
        },
        {
            "sameThrow",
            omit,
            function()
                sameOwner(true, { "clock" })
            end,
            "same owner true target",
        },
        {
            "staleTimer",
            function(ui)
                tick(ui, 0)
            end,
            staleTimer,
            "stale queue ordinary timer",
        },
        { "drift", forcePaint, drift, "drift retires queue" },
        { "wheelFault", omit, wheelFault, "failed wheel revokes drag" },
        {
            "successorReturn",
            omit,
            function()
                nativeOwners("return", { "clock" })
            end,
            "successor return next paint",
        },
        {
            "successorThrow",
            omit,
            function()
                nativeOwners("throw", { "clock" })
            end,
            "successor throw next paint",
        },
    }
    for _, probe in ipairs(probes) do
        H.Kill(lu, "U14-" .. probe[1], faults, probe[1], probe[2], probe[3], probe[4])
    end
end

return T
