local lu = ...
local F = assert(loadfile("tests/fixtures/dashboard_interaction.lua"))()
local H = assert(loadfile("tests/fixtures/cooking_enchant.lua"))()
local T, faults = {}, {}
local eq, same = lu.assertEquals, lu.assertIs

local function act(key, operation, ...)
    return (faults[key] or operation)(...)
end

local function tick(ui, elapsed)
    ui.frame.scripts.OnUpdate(ui.frame, elapsed)
end

local function render(ui)
    return ui:Render()
end

local function refresh(ui)
    ui:Refresh()
end

local function empty(ui, complete)
    ui.options.character = "no matching character"
    ui:Refresh()
    local job = ui.buildJob
    lu.assertNotNil(job, "successor installed")
    if complete then
        F.pump(ui)
        eq(#ui.rows, 0)
    end
    return { frame = ui.frame, rows = ui.rows, job = ui.buildJob }
end

local function owns(ui, successor)
    lu.assertTrue(rawequal(ui.frame, successor.frame), "successor frame")
    lu.assertTrue(rawequal(ui.rows, successor.rows), "successor rows")
    lu.assertTrue(rawequal(ui.buildJob, successor.job), "successor job")
end

local function normal(ui)
    ui.options.character = nil
    ui:Refresh()
    F.pump(ui)
end

local function paints(ui, replace)
    local n, original = 0, ui.Render
    replace(ui, "Render", function(...)
        n = n + 1
        return original(...)
    end)
    return function()
        return n
    end
end

local function moxieRetain(modes)
    for _, mode in ipairs(modes or { "normal", "renderFault", "colorFault", "hideFault", "reentry" }) do
        local f = F.new(lu)
        local ui, I = f.ui, f.ns.ViewModel.index
        local widget = ui.widgets[1]
        local label = widget.cells[I.Moxie].label
        eq(widget.row.moxie, 601)
        eq(label.style.SetTextColor, { 0.20, 0.78, 0.30 })
        local verify, successor = F.saved(lu, f)
        F.scoped(function(replace)
            replace(widget.row, "moxieState", { known = true, fresh = true })
            lu.assertTrue(ui:Render())
            eq(label.style.SetTextColor, { 0.20, 0.78, 0.30 })
            if mode == "renderFault" then
                replace(widget.cells[I.Name].label, "SetText", function()
                    error("name paint")
                end)
            elseif mode == "colorFault" or mode == "hideFault" then
                replace(label, "SetTextColor", function()
                    error("moxie color")
                end)
                if mode == "hideFault" then
                    replace(label, "Hide", function()
                        error("moxie hide")
                    end)
                end
            elseif mode == "reentry" then
                local original = label.SetTextColor
                replace(label, "SetTextColor", function(...)
                    original(...)
                    if not successor then
                        successor = false
                        -- The inner refresh may revisit this boundary.
                        replace(label, "SetTextColor", original)
                        successor = empty(ui, true)
                    end
                end)
            end
            act("moxie", refresh, ui)
            if mode == "reentry" then
                lu.assertNotNil(successor, "moxie successor fired")
                owns(ui, successor)
                eq(#ui.rows, 0)
            else
                eq(ui.retained, true, "moxie retained")
                if mode == "normal" or mode == "renderFault" then
                    eq(label.style.SetTextColor, { 0.20, 0.78, 0.30 })
                else
                    lu.assertTrue(not widget:IsShown() or not label:IsShown(), "moxie hidden on fault")
                end
            end
            verify()
        end)
    end
end

local function estimateTimer()
    local f = F.new(lu)
    local ui, c = f.ui, f.collector
    local verify, guard = F.saved(lu, f, true), f.accounting(true)
    F.scoped(function(replace)
        local p = paints(ui, replace)
        tick(ui, 29)
        eq(p(), 0)
        act("timer", tick, ui, 1)
        eq(p(), 1, "timer thirty seconds")
        tick(ui, 300)
        eq(p(), 2, "timer no catchup")
        for _, bad in ipairs({ -1, math.huge, -math.huge, 0 / 0, false, "30" }) do
            tick(ui, bad)
        end
        tick(ui, nil)
        eq(p(), 2)
        for _, mode in ipairs({ "hidden", "retained", "publishing", "combat", "unknown", "serial" }) do
            F.scoped(function(set)
                if mode == "hidden" then
                    set(ui.frame, "IsShown", function()
                        return false
                    end)
                elseif mode == "combat" or mode == "unknown" then
                    set(f.env, "InCombatLockdown", function()
                        if mode == "combat" then
                            return true
                        end
                    end)
                elseif mode == "serial" then
                    set(c, "serial", c.serial + 1)
                else
                    set(ui, mode, true)
                end
                tick(ui, 30)
                eq(p(), 2, mode .. " timer suppressed")
            end)
        end
        verify()
        guard()
    end)
    for _, query in ipairs({ "visibility", "combat", "clock" }) do
        F.scoped(function(replace)
            local object = query == "visibility" and ui.frame or query == "combat" and f.env or c
            local method = query == "visibility" and "IsShown" or query == "combat" and "InCombatLockdown" or "Now"
            local original, fired, successor = object[method], false
            replace(object, method, function(...)
                if not fired then
                    fired = true
                    successor = empty(ui)
                end
                return original(...)
            end)
            act("timerSuccessor", tick, ui, 30)
            replace(object, method, original)
            eq(fired, true, "timer query successor fired")
            owns(ui, successor)
            F.pump(ui)
            eq(#ui.rows, 0)
            normal(ui)
        end)
    end
end

local estimateSites = { "ClearAllPoints", "SetPoint", "SetSize", "SetColorTexture", "SetShown", "Now" }
local function estimateNative(sites, modes)
    for _, site in ipairs(sites or estimateSites) do
        for _, mode in ipairs(modes or { "fault", "reentry" }) do
            local f = F.new(lu)
            local ui, c = f.ui, f.collector
            local gain = ui.widgets[1].cells[f.ns.ViewModel.index.Concentration].estimate
            F.scoped(function(replace)
                replace(c, "Now", function()
                    return 260
                end)
                lu.assertTrue(ui:Render())
                eq(gain:IsShown(), true, "positive cyan")
                local row = ui.widgets[1].row
                eq(row.concentrationValue.quantity, 400)
                eq(row.concentrationValue.maxQuantity, 1000)
                eq(row.concentrationState.observedAt, 10)
                local target = site == "Now" and c or gain
                local original, fired, successor = target[site], false
                replace(target, site, function(...)
                    fired = true
                    -- Estimate faults are deliberately before delegation.
                    if mode == "fault" then
                        error("estimate native")
                    end
                    local result = original(...)
                    if not successor then
                        successor = false
                        replace(target, site, original)
                        successor = empty(ui)
                    end
                    return result
                end)
                local verify = F.saved(lu, f)
                act("estimate", render, ui)
                replace(target, site, original)
                if mode == "reentry" then
                    owns(ui, successor)
                elseif site ~= "Now" then
                    eq(ui.retained, true, "estimate fault retained")
                end
                lu.assertTrue(not ui.widgets[1]:IsShown() or not gain:IsShown(), "estimate cyan retired")
                eq(fired, true, "estimate boundary fired")
                verify()
            end)
        end
    end
end

local sliderSites = { "SetMinMaxValues", "SetValue", "SetSize", "SetEnabled", "SetShown", "LayoutSize", "RangeText" }
local function sliderNative(sites, modes)
    for _, site in ipairs(sites or sliderSites) do
        for _, mode in ipairs(modes or { "fault", "reentry" }) do
            local f = F.new(lu, { count = 24 })
            local ui = f.ui
            local object = site == "SetSize" and ui.scrollThumb or site == "RangeText" and ui.rowRange or ui.scrollbar
            local method = site == "LayoutSize" and "SetSize" or site == "RangeText" and "SetText" or site
            F.scoped(function(replace)
                local original, fired, successor = object[method], false
                replace(object, method, function(...)
                    local result = original(...)
                    fired = true
                    if mode == "fault" then
                        error("slider after delegate")
                    end
                    if not successor then
                        successor = false
                        replace(object, method, original)
                        successor = empty(ui)
                    end
                    return result
                end)
                local verify = F.saved(lu, f)
                act("slider", render, ui)
                replace(object, method, original)
                if mode == "fault" then
                    eq(ui.retained, true, "slider fault retained")
                else
                    owns(ui, successor)
                end
                eq(fired, true, "slider boundary fired")
                verify()
                normal(ui)
                ui.scrollbar:SetValue(3)
                tick(ui, 0)
                eq(ui.offset, 3, "slider feedback recovered")
                verify()
            end)
        end
    end
end

local function guidUI()
    local f = F.new(lu)
    local ui, env, I = f.ui, f.env, f.ns.ViewModel.index
    local target, reads = ui.rows[#ui.rows].guid, 0
    F.scoped(function(replace)
        replace(env, "UnitGUID", function(unit)
            eq(unit, "player")
            reads = reads + 1
            return target
        end)
        ui.options.sortColumn, ui.options.sortDescending = I.Name, true
        local before = reads
        act("guidUI", refresh, ui)
        F.pump(ui)
        eq(reads - before, 1, "GUID UI refresh read")
        eq(ui.rows[1].guid, target, "current before descending name")
        local cell = ui.widgets[1].cells[I.Name]
        local dot, label = cell.currentDot, cell.label
        eq(dot:GetText(), "•")
        eq(dot:IsShown(), true)
        eq({ dot.width, dot.height, dot.font[2], label.width }, { 8, 14, 10, 96 })
        lu.assertTrue(rawequal(dot.points[1][2], label), "dot relative label")
        eq(dot.points[1][4], math.min(96, label:GetStringWidth()) + 2)
        eq(dot.kind, "FontString")
        eq(dot.style.EnableMouse, nil)
        eq(next(dot.scripts), nil)
        local row, text = ui.rows[1], ui.rows[1].cells[I.Name]
        local verify = F.saved(lu, f)
        for _, sample in ipairs({ "Short", "Éléonore世界", string.rep("W", 200), "|cffff0000Hostile|r" }) do
            replace(row.cells, I.Name, sample)
            lu.assertTrue(ui:Render())
            eq(label:GetText(), (sample:gsub("|", "||")))
            lu.assertTrue(dot.points[1][4] >= 2 and dot.points[1][4] <= 98)
        end
        replace(row.cells, I.Name, text)
        F.scoped(function(set)
            for _, bad in ipairs({ "throw", 0 / 0, math.huge, -math.huge, false, "missing", -100, 500 }) do
                if bad == "missing" then
                    set(label, "GetStringWidth", false)
                else
                    set(label, "GetStringWidth", function()
                        if bad == "throw" then
                            error("width query")
                        end
                        return bad
                    end)
                end
                lu.assertTrue(ui:Render())
                eq(dot.points[1][4], bad == -100 and 2 or 98)
            end
        end)
        for _, guid in ipairs({ ui.rows[2].guid, target }) do
            target = guid
            before = reads
            ui:Refresh()
            F.pump(ui)
            eq(reads - before, 1)
            eq(ui.rows[1].guid, target)
            for _, widget in ipairs(ui.widgets) do
                if widget.row then
                    local name = widget.cells[I.Name]
                    eq(name.currentDot:IsShown(), widget.row.guid == target)
                    eq(name.label.width, widget.row.guid == target and 96 or 106)
                end
            end
        end
        ui:Refresh()
        eq(dot:IsShown(), true, "pending refresh keeps coherent dot")
        F.pump(ui)
        for _, bad in ipairs({ false, 7, "", string.rep("x", 129), "bad\n", "throw", "missing" }) do
            F.scoped(function(set)
                if bad == "missing" then
                    set(env, "UnitGUID", nil)
                else
                    set(env, "UnitGUID", function()
                        if bad == "throw" then
                            error("GUID query")
                        end
                        return bad
                    end)
                end
                ui:Refresh()
                F.pump(ui)
                eq(ui.options.currentPlayerGUID, nil)
                for _, widget in ipairs(ui.widgets) do
                    eq(widget.cells[I.Name].currentDot:IsShown(), false)
                    eq(widget.cells[I.Name].label.width, 106)
                end
            end)
        end
        for _, site in ipairs({ "GUID", "GetStringWidth", "SetPoint", "SetText", "SetShown", "SetWidth" }) do
            normal(ui)
            cell = ui.widgets[1].cells[I.Name]
            local object = site == "GUID" and env
                or (site == "GetStringWidth" or site == "SetWidth") and cell.label
                or cell.currentDot
            local method = site == "GUID" and "UnitGUID" or site
            F.scoped(function(set)
                local original, fired, successor = object[method], false
                set(object, method, function(...)
                    local result = original(...)
                    if not fired then
                        fired = true
                        successor = empty(ui)
                    end
                    return result
                end)
                if site == "GUID" then
                    ui:Refresh()
                else
                    ui:Render()
                end
                set(object, method, original)
                eq(fired, true)
                owns(ui, successor)
                F.pump(ui)
                eq(#ui.rows, 0)
            end)
        end
        verify()
    end)
end

local function guidBounds()
    local f = F.new(lu, { count = 24 })
    local ui, reads = f.ui, 0
    F.scoped(function(replace)
        local original = f.env.UnitGUID
        replace(f.env, "UnitGUID", function(...)
            reads = reads + 1
            return original(...)
        end)
        local guard, verify = f.accounting(), F.saved(lu, f)
        act("guidBounds", refresh, ui)
        eq(reads, 1, "GUID bounds refresh read")
        local job = ui.buildJob
        lu.assertNotNil(job)
        local steps = job.steps
        ui:StartBuild()
        eq(reads, 2)
        same(ui.buildJob, job)
        eq(job.steps, steps)
        for n = 1, 3 do
            ui:Refresh()
            eq(reads, 2 + n)
            same(ui.buildJob, job)
            eq(job.steps, steps)
        end
        F.pump(ui)
        guard()
        local presentation = f.accounting(true)
        ui:Render()
        ui:ScrollTo(0)
        ui.viewport.scripts.OnMouseWheel(ui.viewport, -1)
        tick(ui, 30)
        tick(ui, 300)
        eq(reads, 5)
        presentation()
        verify()
    end)
end

local markerSites =
    { "SetShown", "SetText", "ClearAllPoints", "SetPoint", "SetWidth", "GetStringWidth", "Hide", "IsShown" }
local function markerNative(sites, modes)
    for _, site in ipairs(sites or markerSites) do
        for _, mode in ipairs(modes or { "fault", "reentry" }) do
            local f = F.new(lu)
            local ui, env, I = f.ui, f.env, f.ns.ViewModel.index
            F.scoped(function(replace)
                local guid = ui.rows[1].guid
                replace(env, "UnitGUID", function()
                    return guid
                end)
                normal(ui)
                local widget = ui.widgets[1]
                local cell = widget.cells[I.Name]
                local dot = cell.currentDot
                eq(dot:IsShown(), true)
                local object = (site == "SetWidth" or site == "GetStringWidth") and cell.label or dot
                local original, fired, successor = object[site], false
                replace(object, site, function(...)
                    local result = original(...)
                    fired = true
                    if mode == "fault" then
                        error("marker after delegate")
                    end
                    if not successor then
                        successor = false
                        replace(object, site, original)
                        successor = empty(ui, true)
                    end
                    return result
                end)
                local verify = F.saved(lu, f)
                local function dispatch()
                    if site == "Hide" or site == "IsShown" then
                        ui.options.character = "unsafe filter change"
                        ui:Refresh()
                    else
                        ui:Render()
                    end
                end
                act("marker", dispatch)
                replace(object, site, original)
                if mode == "reentry" then
                    owns(ui, successor)
                    eq(#ui.rows, 0)
                elseif site == "GetStringWidth" then
                    eq(dot.points[1][4], 98)
                else
                    lu.assertTrue(not widget:IsShown() or not dot:IsShown(), "marker retired on fault")
                end
                eq(fired, true, "marker boundary fired")
                verify()
            end)
        end
    end
end

local creationSites = {
    marker = { "CreateFontString", "SetJustifyH", "SetWordWrap", "SetSize", "SetFont", "SetTextColor", "Hide" },
    slider = {
        "CreateFrame",
        "SetSize",
        "SetPoint",
        "SetOrientation",
        "SetValueStep",
        "SetObeyStepOnDrag",
        "SetThumbTexture",
        "GetThumbTexture",
        "SetScript",
    },
    track = { "CreateTexture", "SetAllPoints", "SetColorTexture" },
    estimate = { "CreateTexture", "SetColorTexture", "Hide" },
    timer = { "SetScript" },
    range = { "CreateFontString", "SetWidth", "SetJustifyH", "SetWordWrap", "SetPoint" },
    moxie = { "SetJustifyH" },
}

-- Arm the exact semantic widget, after its factory has delegated. In particular,
-- marker is the SECOND font on a 110px name cell; range is root font FOUR.
local function creationCell(group, method, mode)
    local f = F.new(lu, { toggle = false })
    local ui, env = f.ui, f.env
    local verify = F.saved(lu, f)
    F.scoped(function(replace)
        local create, fired, successor = env.CreateFrame, false
        local function trip()
            if fired then
                return
            end
            fired = true
            if mode == "fault" then
                error("creation delegated fault")
            end
            ui:StopBuild()
            successor = {
                frame = create("Frame", nil, env.UIParent),
                rows = {},
                job = { status = "running", Cancel = function() end },
            }
            ui.frame, ui.rows, ui.buildJob = successor.frame, successor.rows, successor.job
        end
        local function arm(object, key, predicate)
            local original = object[key]
            lu.assertEquals(type(original), "function", "creation method exists")
            replace(object, key, function(host, ...)
                local result = original(host, ...)
                if not predicate or predicate(...) then
                    trip()
                end
                return result
            end)
        end
        local function childFactory(widget, factory, accept)
            local original, count = widget[factory], 0
            replace(widget, factory, function(host, ...)
                local child = original(host, ...)
                count = count + 1
                if accept(host, count, ...) then
                    if method == factory then
                        trip()
                    else
                        arm(child, method, group == "moxie" and function(justify)
                            return justify == "CENTER"
                        end or nil)
                    end
                end
                return child
            end)
        end
        replace(env, "CreateFrame", function(kind, name, parent, template)
            local widget = create(kind, name, parent, template)
            local root = parent == env.UIParent and template == "BackdropTemplate"
            if group == "slider" and kind == "Slider" then
                if method == "CreateFrame" then
                    trip()
                else
                    arm(widget, method)
                end
            elseif group == "timer" and root then
                arm(widget, method, function(event)
                    return event == "OnUpdate"
                end)
            elseif group == "track" and kind == "Slider" then
                childFactory(widget, "CreateTexture", function()
                    return true
                end)
            elseif group == "estimate" and kind == "StatusBar" then
                childFactory(widget, "CreateTexture", function(host, _, _, layer)
                    return host.width == 92 and layer == "ARTWORK"
                end)
            elseif group == "range" and root then
                childFactory(widget, "CreateFontString", function(_, count)
                    return count == 4
                end)
            elseif (group == "marker" or group == "moxie") and kind == "Frame" then
                childFactory(widget, "CreateFontString", function(host, count)
                    return host.parent
                        and host.parent.parent == ui.viewport
                        and host.width == (group == "marker" and 110 or 56)
                        and (group ~= "marker" or count == 2)
                end)
            end
            return widget
        end)
        local ok = act("creationAbort", pcall, ui.Create, ui)
        eq(fired, true, "creation site fired " .. group .. "/" .. method)
        eq(ok, false, "creation must abort")
        if mode == "reentry" then
            act("creationSuccessor", function() end, ui)
            owns(ui, successor)
        end
        verify()
    end)
end

local function creationNative()
    local cells = 0
    for _, group in ipairs({ "marker", "slider", "track", "estimate", "timer", "range", "moxie" }) do
        for _, method in ipairs(creationSites[group]) do
            for _, mode in ipairs({ "fault", "reentry" }) do
                creationCell(group, method, mode)
                cells = cells + 1
            end
        end
    end
    eq(cells, 58)
end

local function visibleBounds()
    local f = F.new(lu, { count = 33 })
    local ui, c, V = f.ui, f.collector, f.ns.ViewModel
    eq(#ui.rows, 33)
    eq(#ui.widgets, 12)
    local verify, guard = F.saved(lu, f, true), f.accounting(true)
    F.scoped(function(replace)
        local clocks = 0
        replace(c, "Now", function()
            clocks = clocks + 1
            return 500
        end)
        local forbiddenCalls = 0
        local function forbidden()
            forbiddenCalls = forbiddenCalls + 1
            error("presentation acquisition/build")
        end
        for _, key in ipairs({ "Request", "Scan", "Context", "Login" }) do
            replace(c, key, forbidden)
        end
        replace(V, "NewBuildJob", forbidden)
        replace(V, "Row", forbidden)
        lu.assertTrue(act("visible", render, ui))
        eq(clocks, 1, "visible one shared clock")
        local p = paints(ui, replace)
        for _, site in ipairs({ "visibility", "combat" }) do
            F.scoped(function(set)
                local object = site == "visibility" and ui.frame or f.env
                set(object, site == "visibility" and "IsShown" or "InCombatLockdown", function()
                    error("timer query")
                end)
                tick(ui, 30)
                eq(p(), 0)
            end)
        end
        tick(ui, 30)
        eq(p(), 1)
        eq(clocks, 2)
        replace(c, "Now", function()
            error("shared clock")
        end)
        lu.assertTrue(ui:Render())
        for _, widget in ipairs(ui.widgets) do
            if widget.row then
                eq(widget.cells[V.index.Concentration].estimate:IsShown(), false)
            end
        end
        eq(forbiddenCalls, 0)
        guard()
        verify()
    end)
end

T.test_moxie_retained = moxieRetain
T.test_estimate_timer = estimateTimer
T.test_estimate_native = estimateNative
T.test_slider_native = sliderNative
T.test_guid_ui = guidUI
T.test_guid_bounds = guidBounds
T.test_marker_native = markerNative
T.test_creation_native = creationNative
T.test_visible_bounds = visibleBounds

function T.test_fault_sensitivity()
    local function omit() end
    local probes = {
        {
            "moxie",
            omit,
            function()
                moxieRetain({ "normal" })
            end,
            "moxie retained",
        },
        { "timer", omit, estimateTimer, "timer thirty seconds" },
        {
            "timerSuccessor",
            function(ui, elapsed)
                tick(ui, elapsed)
                ui.buildJob = nil
            end,
            estimateTimer,
            "successor job",
        },
        {
            "estimate",
            omit,
            function()
                estimateNative({ "SetPoint" }, { "fault" })
            end,
            "estimate fault retained",
        },
        {
            "slider",
            omit,
            function()
                sliderNative({ "SetValue" }, { "fault" })
            end,
            "slider fault retained",
        },
        { "guidUI", omit, guidUI, "GUID UI refresh read" },
        { "guidBounds", omit, guidBounds, "GUID bounds refresh read" },
        {
            "marker",
            omit,
            function()
                markerNative({ "SetText" }, { "fault" })
            end,
            "marker retired on fault",
        },
        {
            "creationAbort",
            function(call, ...)
                pcall(call, ...)
                return true
            end,
            function()
                creationCell("marker", "SetFont", "fault")
            end,
            "creation must abort",
        },
        {
            "creationSuccessor",
            function(ui)
                ui.buildJob = nil
            end,
            function()
                creationCell("slider", "SetSize", "reentry")
            end,
            "successor job",
        },
        {
            "visible",
            function(ui)
                ui:Render()
                return ui:Render()
            end,
            visibleBounds,
            "visible one shared clock",
        },
    }
    for _, probe in ipairs(probes) do
        H.Kill(lu, "U13-" .. probe[1], faults, probe[1], probe[2], probe[3], probe[4])
    end
end

return T
