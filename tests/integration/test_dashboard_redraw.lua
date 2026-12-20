local lu = ...
local F = assert(loadfile("tests/fixtures/dashboard_redraw.lua"))()
local H = assert(loadfile("tests/fixtures/cooking_enchant.lua"))()
local T = {}
local eq, same, pump = lu.assertEquals, lu.assertIs, F.redrawPump
local faults = {}

-- Mutation probes wrap the actual worker operation, separately from reentry stimuli.
local function invoke(key, ui, delegate, ...)
    if faults[key] then
        return faults[key](ui, delegate, ...)
    end
    return delegate(...)
end

-- Restore original raw slots (including absent/inherited methods), even for
-- overrides installed dynamically from within CreateFrame/GetThumbTexture.
local function scoped(body)
    local undo = {}
    local function replace(object, key, fn)
        local slot = rawget(object, key)
        undo[#undo + 1] = function()
            rawset(object, key, slot)
        end
        object[key] = fn
    end
    local ok, why = pcall(body, replace)
    for n = #undo, 1, -1 do
        undo[n]()
    end
    if not ok then
        error(why, 0)
    end
end

local function fixture()
    local ns = F.modules()
    local ui, env, state, cmd, packs = F.redrawFixture(ns, eq)
    return ui, env, cmd.collector, ns, packs, state, cmd
end

local function saved(env, rows, fresh)
    local root = env.CraftArmyDB
    local verify = F.frozen(lu, { root, rows, fresh })
    return function()
        same(env.CraftArmyDB, root, "saved root binding")
        verify()
    end
end

local function contains(text, fragment)
    lu.assertNotNil(text:find(fragment, 1, true), fragment)
end

local function refresh(ui)
    ui:Refresh()
    pump(ui)
end

function T.test_close()
    local ui, env, _, _, _, _, cmd = fixture()
    local rows, height, viewport = ui.rows, ui.frame:GetHeight(), ui.viewport:GetHeight()
    local verify = saved(env)
    invoke("close", ui, cmd.Event, cmd, "TRADE_SKILL_CLOSE")
    same(ui.rows, rows, "close retained identity")
    eq(#ui.rows, 8)
    eq(ui.frame:GetHeight(), height)
    eq(ui.viewport:GetHeight(), viewport)
    for n = 1, 8 do
        eq(ui.widgets[n]:IsShown(), true)
    end
    eq(ui.retained, true)
    contains(ui.reason:GetText(), "Previous saved view")
    pump(ui)
    eq(#ui.rows, 8)
    eq(ui.retained, false)
    verify()
end

function T.test_coalescing_and_supersession()
    local ui, env, c, ns = fixture()
    local verify, rows, clock = saved(env), ui.rows, 0
    scoped(function(replace)
        replace(env, "debugprofilestop", function()
            clock = clock + 1
            return clock
        end)
        ui:Refresh()
        local job = ui.buildJob
        ui.buildDriver.scripts.OnUpdate()
        local steps = job.steps
        for _ = 1, 4 do
            invoke("identical", ui, ui.Refresh, ui)
            same(ui.buildJob, job, "coalesced job")
            eq(job.steps, steps)
            same(ui.rows, rows)
        end
        for _, input in ipairs({
            { c, "serial", c.serial + 1 },
            { c, "revision", c.revision + 1 },
            { c, "fresh", {} },
            { ui.options, "character", "no matching character" },
            { ui.options, "professionFamily", 773 },
            { ui.options, "attention", "Moxie" },
            { ui.options, "sortColumn", ns.ViewModel.index.Name },
            { ui.options, "sortDescending", true },
            { ui.options, "archived", true },
        }) do
            local old, stale = ui.buildJob, ui.buildDriver.scripts.OnUpdate
            input[1][input[2]] = input[3]
            ui:Refresh()
            lu.assertNotIs(ui.buildJob, old)
            eq(old.status, "cancelled")
            same(ui.rows, rows)
            local successor = ui.buildJob
            stale()
            same(ui.buildJob, successor)
            same(ui.rows, rows)
            verify()
        end
        pump(ui)
        eq(#ui.rows, 0)
        same(ui.completed.rows, ui.rows)
        eq(ui.retained, false)
        local empty = ui.rows
        ui:Refresh()
        same(ui.rows, empty)
        pump(ui)
        eq(#ui.rows, 0)
        ui.options = {}
        refresh(ui)
        eq(#ui.rows, 8)
        verify()
    end)
end

function T.test_saved_revision()
    local ui, env, c, ns, packs = fixture()
    local rows = ui.rows
    ui:Refresh()
    local old, stale = ui.buildJob, ui.buildDriver.scripts.OnUpdate
    F.applyPack(ns, c.db, packs[1], nil, 900)
    local verify = saved(env)
    invoke("postWrite", ui, ui.Refresh, ui)
    lu.assertNotIs(ui.buildJob, old)
    same(ui.rows, rows, "no premature publication")
    eq(ui.retained, true)
    stale()
    same(ui.rows, rows)
    pump(ui)
    lu.assertNotIs(ui.rows, rows)
    eq(#ui.rows, 8)
    eq(ui.retained, false)
    verify()
end

local function scope(row)
    return { guid = row.guid, id = row.id, generation = row.generation }
end

function T.test_historical_hover()
    local ui, env, c, ns = fixture()
    local row, I, tip = ui.rows[1], ns.ViewModel.index, env.GameTooltip
    row.cells[I.Skill] = "|cffffbb00!|r 4/100"
    ui:Render()
    local verify = saved(env, ui.rows, c.fresh)
    tip:ClearLines()
    tip:SetHyperlink("item:19019")
    eq(tip.nativeLink, "item:19019")
    eq(#tip.lines, 2)
    tip:Hide()
    eq(tip.nativeLink, "item:19019")
    tip:ClearLines()
    eq(tip.nativeLink, nil)
    eq(#tip.lines, 0)
    tip:Show()
    ui.selected = row
    ui:Confirm(scope(row), "delete", "fixture")
    lu.assertIsTable(ui.confirmation)
    ui:Refresh()
    eq(tip:IsShown(), false)
    eq(ui.confirmation, nil)
    eq(ui.confirmPanel:IsShown(), false)
    eq(ui.widgets[1].cells[I.Skill].label:GetText(), "|cff999999!|r 4/100")
    local function historical(w)
        invoke("hover", ui, w.scripts.OnEnter, w, tip)
        eq(tip.nativeLink, nil, "historical native link")
        eq(#tip.lines, 1)
        contains(tip.lines[1], "Previous saved values")
    end
    for _, shift in ipairs({ false, true }) do
        scoped(function(replace)
            replace(env, "IsShiftKeyDown", function()
                return shift
            end)
            for _, w in ipairs(ui.widgets) do
                if w.row then
                    for _, cell in ipairs(w.cells) do
                        historical(cell)
                    end
                    for _, bar in ipairs(w.bars) do
                        if bar.tree then
                            historical(bar)
                        end
                    end
                end
            end
            ui.statusArea.scripts.OnEnter(ui.statusArea)
            contains(table.concat(tip.lines, "\n"), "Previous saved view")
            eq(tip.nativeLink, nil)
        end)
    end
    verify()
    pump(ui)
    eq(ui.retained, false)
    local name = ui.widgets[1].cells[I.Name]
    name.scripts.OnEnter(name)
    lu.assertNil(table.concat(tip.lines, "\n"):find("Previous saved values", 1, true))
    verify()
end

local function rejectStep(replace, job, tick)
    local fired = false
    replace(job, "Step", function()
        fired = true
        error("R01 failed work")
    end)
    tick()
    lu.assertTrue(fired, "Step fault reached")
end

local function staleActions(mode)
    local ui, env, c, ns, packs = fixture()
    local row = ui.rows[1]
    ui.selected = row
    invoke("confirmDelete", ui, ui.Lifecycle, ui, "delete")
    lu.assertIsTable(ui.confirmation, "delete confirmation created")
    if mode == "pending" or mode == "failed" then
        ui:Refresh()
        if mode == "failed" then
            scoped(function(replace)
                rejectStep(replace, ui.buildJob, ui.buildDriver.scripts.OnUpdate)
            end)
        end
    elseif mode == "serial" or mode == "revision" then
        c[mode] = c[mode] + 1
    elseif mode == "fresh" then
        c.fresh = {}
    elseif mode == "store" then
        F.applyPack(ns, c.db, packs[1], nil, 901)
    else
        ui.options.character = "no match"
    end
    local verify = saved(env)
    eq(invoke("stale", ui, ui.FinishConfirmation, ui, true), false, "stale refusal")
    eq(ui.confirmation, nil)
    ui.selected = row
    ui:Lifecycle("delete", true)
    eq(ui.confirmation, nil)
    ui:Confirm(scope(row), "delete", "stale")
    eq(ui.confirmation, nil)
    for _, w in ipairs(ui.widgets) do
        if w.row then
            for _, cell in ipairs(w.cells) do
                cell.scripts.OnMouseDown(cell, "LeftButton")
                eq(ui.details, nil)
                if ui.selected ~= nil then
                    same(ui.selected, row)
                end
            end
        end
    end
    invoke("graph", ui, verify, env)
end

function T.test_stale_actions()
    for _, mode in ipairs({ "pending", "failed", "serial", "revision", "fresh", "store", "options" }) do
        staleActions(mode)
    end
end

local function failure(mode, initial)
    local ui, env, ns, verify
    if initial then
        ns = F.modules()
        ui, env = F.direct(ns, eq, ns.Storage.New())
        ui:Create()
    else
        local _
        ui, env, _, ns = fixture()
        verify = saved(env)
    end
    local rows, fired = ui.rows, false
    local function fail()
        fired = true
        if initial and mode == "clock" then
            return nil
        end
        error("R01 " .. mode)
    end
    scoped(function(replace)
        if mode == "factory" then
            replace(ns.ViewModel, "NewBuildJob", fail)
        elseif mode == "frame" then
            ui.buildDriver = nil
            replace(env, "CreateFrame", fail)
        elseif mode == "clock" then
            replace(env, "debugprofilestop", fail)
        elseif mode == "setScript" or mode == "show" then
            replace(ui.buildDriver, mode == "show" and "Show" or "SetScript", fail)
        end
        if initial then
            ui:Toggle()
        else
            ui:Refresh()
        end
        if mode == "Step" or mode == "batch" then
            replace(mode == "Step" and ui.buildJob or ui.buildBatch, "Step", fail)
        elseif mode == "render" then
            replace(ui.widgets[1].cells[1].label, "SetText", fail)
        end
        pump(ui)
        eq(fired, mode ~= "empty", mode)
        if initial then
            eq(#ui.rows, 0)
            eq(ui.retained, false)
            if mode == "empty" then
                lu.assertIsTable(ui.completed)
                eq(ui:ActionsReady(), true)
            else
                eq(ui.completed, nil)
                eq(ui:ActionsReady(), false)
                contains(ui.reason:GetText(), mode == "frame" and "scheduler" or "failed")
            end
        else
            same(ui.rows, mode == "render" and ui.completed.rows or rows)
            eq(#ui.rows, 8)
            eq(ui.retained, true)
            eq(ui:ActionsReady(), false)
            contains(ui.reason:GetText(), "Previous saved view")
            verify()
        end
    end)
    invoke("retry", ui, refresh, ui)
    lu.assertIsTable(ui.completed, "retry completion published")
    if not initial then
        eq(#ui.rows, 8)
        eq(ui.retained, false, "retry published")
        verify()
    end
end

function T.test_retained_failures()
    for _, mode in ipairs({ "factory", "Step", "frame", "batch", "clock", "setScript", "show", "render" }) do
        failure(mode, false)
    end
end

function T.test_hidden_and_combat()
    local ui, env, c, ns, _, state = fixture()
    local rows, verify = ui.rows, saved(env)
    ui:Refresh()
    local job, callback = ui.buildJob, ui.buildDriver.scripts.OnUpdate
    local steps = job.steps
    state.combat = true
    callback()
    eq(job.steps, steps)
    same(ui.rows, rows)
    scoped(function(replace)
        replace(env, "InCombatLockdown", function()
            return nil
        end)
        callback()
        eq(job.steps, steps)
        same(ui.rows, rows)
    end)
    state.combat = false
    ui.frame:Hide()
    eq(ui.buildJob, nil)
    same(ui.rows, rows)
    eq(job.status, "cancelled")
    callback()
    same(ui.rows, rows)
    ui:Refresh()
    eq(ui.buildJob, nil)
    same(ui.rows, rows)
    eq(ui.retained, true)
    scoped(function(replace)
        local factory, count = ns.ViewModel.NewBuildJob, 0
        replace(ns.ViewModel, "NewBuildJob", function(...)
            count = count + 1
            return factory(...)
        end)
        ui:Toggle()
        eq(count, 1)
    end)
    pump(ui)
    eq(#ui.rows, 8)
    verify()
    local other = F.direct(ns, eq, c.db, true)
    other:Toggle()
    lu.assertIsTable(other.buildJob)
    pump(other)
    eq(#other.rows, 8)
end

local function detach(mode, env, c, ns)
    if mode == "nil" then
        c.db = nil
    elseif mode == "different" then
        c.db = ns.Storage.New()
    elseif mode == "invalid" then
        env.CraftArmyDB.characters = false
    else
        c.db = F.dbWith(ns, { unspent = 7 })
    end
end

function T.test_source_retirement()
    for _, mode in ipairs({ "nil", "different", "invalid", "schema1" }) do
        local ui, env, c, ns = fixture()
        ui:Refresh()
        local stale = ui.buildDriver.scripts.OnUpdate
        detach(mode, env, c, ns)
        if mode == "nil" then
            c.storagePending = true
        end
        ui:Refresh()
        eq(ui.completed, nil)
        eq(ui.selected, nil)
        eq(ui.confirmation, nil)
        stale()
        if mode == "schema1" then
            eq(#ui.rows, 1)
            eq(ui.rows[1].unspent, 7)
        else
            eq(#ui.rows, 0)
            for _, w in ipairs(ui.widgets) do
                eq(w:IsShown(), false)
            end
        end
        if mode == "different" then
            pump(ui)
            eq(#ui.rows, 0)
            lu.assertIsTable(ui.completed)
        end
    end
end

function T.test_page_and_generation()
    local ui, _, c, ns, packs = fixture()
    for n = 1, 16 do
        F.applyPack(ns, c.db, packs[1], "R01-page-" .. n)
    end
    refresh(ui)
    eq(#ui.rows, 24)
    eq(#ui.widgets, 12)
    local widgets = { unpack(ui.widgets) }
    ui.offset = 12
    ui:Render()
    local selected = ui.widgets[3].row
    ui.selected = selected
    ui:Refresh()
    eq(ui.selected, nil)
    eq(ui.offset, 12)
    pump(ui)
    eq(ui.offset, 12)
    eq(ui.selected.key, selected.key)
    ui.selected = ui.rows[1]
    refresh(ui)
    eq(ui.selected, nil)
    ui.selected = selected
    ui.options.character = "no match"
    refresh(ui)
    eq(#ui.rows, 0)
    eq(ui.offset, 0)
    eq(ui.selected, nil)
    for n, w in ipairs(widgets) do
        same(ui.widgets[n], w)
    end
    ui.options = {}
    refresh(ui)
    local row, applied = ui.rows[1], false
    ui.selected = row
    ui:Refresh()
    assert(ns.Storage.Archive(c.db, row.guid, row.id, 1000, "fixture generation change"))
    for _, p in ipairs(packs) do
        if p[2].skillLineID == row.id then
            F.applyPack(ns, c.db, p, row.guid, 1001)
            applied = true
            break
        end
    end
    lu.assertTrue(applied)
    invoke("generation", ui, refresh, ui, row)
    eq(ui.selected, nil, "generation selection refused")
end

local function lifecycle(action)
    local ui = fixture()
    local rows, row = ui.rows, ui.rows[1]
    ui.selected = row
    ui:Lifecycle(action == "retire" and "retire" or "delete", action == "character")
    lu.assertIsTable(ui.confirmation)
    if action == "failed" then
        ui.confirmation.scope.generation = 99999
    end
    local result = ui:FinishConfirmation(action ~= "cancel")
    if action == "cancel" then
        eq(result, false)
        same(ui.rows, rows)
        eq(ui.retained, false)
    elseif action == "failed" then
        eq(result, false)
        same(ui.rows, rows)
        pump(ui)
        eq(#ui.rows, 8)
    else
        eq(result, true)
        eq(ui.completed, nil)
        eq(#ui.rows, 0)
        eq(ui.restoreKey, nil)
        scoped(function(replace)
            invoke("replacement", ui, rejectStep, replace, ui.buildJob, ui.buildDriver.scripts.OnUpdate, rows)
        end)
        eq(#ui.rows, 0, "retired cache stays empty")
        ui.frame:Hide()
        ui:Toggle()
        pump(ui)
        eq(#ui.rows, 7)
        for _, r in ipairs(ui.rows) do
            lu.assertNotEquals(r.key, row.key)
        end
    end
end

function T.test_lifecycle()
    for _, action in ipairs({ "retire", "generation", "character", "cancel", "failed" }) do
        lifecycle(action)
    end
end

local function after(replace, object, key, change, when)
    local original = object[key]
    replace(object, key, function(...)
        local result = original(...)
        if not when or when(...) then
            change()
        end
        return result
    end)
end

local function setupHook(replace, boundary, ui, env, ns, change)
    if boundary == "factory" then
        after(replace, ns.ViewModel, "NewBuildJob", change)
    elseif boundary == "batchFactory" then
        after(replace, ns.Storage, "NewFrameBatch", change)
    elseif boundary == "frame" then
        ui.buildDriver = nil
        after(replace, env, "CreateFrame", change)
    elseif boundary == "setScript" then
        after(replace, ui.buildDriver, "SetScript", change, function(_, _, fn)
            return fn ~= nil
        end)
    elseif boundary == "show" then
        after(replace, ui.buildDriver, "Show", change)
    elseif boundary == "status" then
        after(replace, ui.reason, "SetText", change)
    elseif boundary == "Render" then
        local render = ui.Render
        replace(ui, "Render", function(...)
            change()
            return render(...)
        end)
    else
        after(replace, ui.widgets[1].cells[1].label, "SetText", change, function()
            return ui.publishing
        end)
    end
end

local function cleanupHook(replace, boundary, ui, change)
    if boundary == "Cancel" then
        after(replace, ui.buildJob, "Cancel", change)
    elseif boundary == "setScript" then
        after(replace, ui.buildDriver, "SetScript", change, function(_, _, fn)
            return not fn
        end)
    else
        after(replace, ui.buildDriver, "Hide", change)
    end
end

local function reenter(path, boundary, action)
    local ui, env, c, ns = fixture()
    local original = ui.rows
    local fired, job, rows, reason, callback = false
    local function change()
        if fired then
            return
        end
        fired = true
        if action == "Refresh" then
            ui.options.character = "no match"
            ui:Refresh()
        elseif action == "Hide" then
            ui.frame:Hide()
        else
            c.db = ns.Storage.New()
            ui:Refresh()
        end
        job, rows, reason = ui.buildJob, ui.rows, ui.reason:GetText()
    end
    local function successor()
        same(ui.buildJob, job, path .. " successor job")
        same(ui.rows, rows)
        eq(ui.reason:GetText(), reason)
    end
    scoped(function(replace)
        local function drive()
            local ticks = 0
            while not fired and ui.buildJob do
                ticks = ticks + 1
                assert(ticks < 10000)
                callback()
            end
        end
        local function launch()
            if path == "setup" then
                setupHook(replace, boundary, ui, env, ns, change)
                ui:Refresh()
                callback = not fired and ui.buildDriver and ui.buildDriver.scripts.OnUpdate
                drive()
            else
                ui:Refresh()
                callback = ui.buildDriver.scripts.OnUpdate
                cleanupHook(replace, boundary, ui, change)
                if path == "cancel" then
                    ui.options.sortColumn = ns.ViewModel.index.Realm
                    ui:Refresh()
                elseif path == "failure" then
                    rejectStep(replace, ui.buildJob, drive)
                else
                    drive()
                end
            end
        end
        invoke(path, ui, launch)
        lu.assertTrue(fired, path .. "/" .. boundary .. "/" .. action)
        successor()
        if callback then
            callback()
            successor()
        end
        if path ~= "setup" then
            eq(ui.selected, nil)
            eq(ui.confirmation, nil)
        elseif action == "source" then
            eq(#ui.rows, 0)
            eq(ui.selected, nil)
        else
            eq(#ui.rows, 8)
            eq(ui.retained, true)
            eq(ui:ActionsReady(), false)
            if boundary ~= "cell" then
                same(ui.rows, original)
            end
        end
    end)
    if action == "Hide" then
        ui:Toggle()
    end
    pump(ui)
    eq(#ui.rows, action == "Hide" and 8 or 0)
    if path ~= "setup" then
        local published, text = ui.rows, ui.reason:GetText()
        callback()
        same(ui.rows, published)
        eq(ui.reason:GetText(), text)
    end
end

function T.test_setup_reentry()
    local boundaries = { "factory", "batchFactory", "frame", "setScript", "show", "status", "Render", "cell" }
    for _, boundary in ipairs(boundaries) do
        for _, action in ipairs({ "Refresh", "Hide", "source" }) do
            reenter("setup", boundary, action)
        end
    end
end

function T.test_cleanup_reentry()
    for _, path in ipairs({ "cancel", "complete", "failure" }) do
        for _, boundary in ipairs({ "Cancel", "setScript", "Hide" }) do
            for _, action in ipairs({ "Refresh", "Hide", "source" }) do
                reenter(path, boundary, action)
            end
        end
    end
end

local function finalHide(mode)
    local ui, env, c, ns, _, state = fixture()
    ui:Refresh()
    local job, fired = ui.buildJob, false
    scoped(function(replace)
        after(replace, ui.buildDriver, "Hide", function()
            if not fired and job.status == "complete" then
                fired = true
                if mode == "combat" then
                    state.combat = true
                elseif mode == "unknown" then
                    replace(env, "InCombatLockdown", function()
                        return nil
                    end)
                else
                    detach(mode, env, c, ns)
                end
            end
        end)
        local n = 0
        while not fired and ui.buildJob do
            n = n + 1
            assert(n < 10000)
            ui.buildDriver.scripts.OnUpdate()
        end
        lu.assertTrue(fired)
        eq(ui.buildJob, nil)
        eq(invoke("unsafe", ui, ui.ActionsReady, ui), false, "final safety refusal")
        if mode == "combat" or mode == "unknown" then
            eq(#ui.rows, 8)
            eq(ui.retained, true)
        else
            eq(#ui.rows, 0)
            eq(ui.completed, nil)
        end
        eq(ui.selected, nil)
        eq(ui.confirmation, nil)
    end)
end

function T.test_final_cleanup_without_refresh()
    for _, mode in ipairs({ "nil", "different", "invalid", "combat", "unknown" }) do
        finalHide(mode)
    end
end

local function thumb(mode)
    local ns = F.modules()
    local ui, env, c = F.direct(ns, eq, F.dbWith(ns, {}), true)
    if not mode then
        lu.assertTrue(invoke("thumb", ui, ui.Create, ui))
        eq(ui.scrollThumb.texture, "Interface\\Buttons\\WHITE8X8", "opaque thumb asset")
        local rgb = ui.scrollThumb.style.SetColorTexture
        eq(rgb[1], 0.45)
        eq(rgb[2], 0.50)
        eq(rgb[3], 0.58)
        eq(rgb[4], 1, "opaque thumb alpha")
        return
    end
    local db, create = c.db, env.CreateFrame
    local verify = F.frozen(lu, db)
    local fired, alpha, rows, frame, job = false
    scoped(function(replace)
        replace(env, "CreateFrame", function(kind, ...)
            local w = create(kind, ...)
            if kind == "Slider" then
                local get = w.GetThumbTexture
                replace(w, "GetThumbTexture", function(host)
                    local texture = get(host)
                    local color = texture.SetColorTexture
                    replace(texture, "SetColorTexture", function(t, ...)
                        color(t, ...)
                        alpha = select(4, ...)
                        fired = true
                        if mode == "fault" then
                            error("thumb creation fault")
                        end
                        ui:StopBuild()
                        rows = {}
                        frame = create("Frame", nil, env.UIParent)
                        job = { Cancel = function() end, status = "running" }
                        ui.rows, ui.frame, ui.buildJob = rows, frame, job
                    end)
                    return texture
                end)
            end
            return w
        end)
        eq(invoke("thumbCreate", ui, pcall, ui.Create, ui), false)
        lu.assertTrue(fired)
        eq(alpha, 1)
        if mode == "reentry" then
            same(ui.rows, rows, "thumb successor rows")
            same(ui.frame, frame)
            same(ui.buildJob, job)
        end
        same(c.db, db)
        verify()
    end)
end

function T.test_initial_and_thumb()
    thumb()
    thumb("fault")
    thumb("reentry")
    for _, mode in ipairs({ "empty", "factory", "frame", "clock" }) do
        failure(mode, true)
    end
end

function T.test_hover_and_confirmation_reentry()
    local methods = { owner = "SetOwner", hyperlink = "SetHyperlink", append = "AddLine", show = "Show" }
    for _, boundary in ipairs({
        "shift",
        "owner",
        "hyperlink",
        "append",
        "show",
        "confirmText",
        "confirmHide",
        "confirmCombat",
    }) do
        local ui, env, c, ns = fixture()
        local row, tip, I = ui.rows[1], env.GameTooltip, ns.ViewModel.index
        local verify, fired, observed = saved(env), false
        local function change()
            if not fired then
                fired = true
                observed = tip.nativeLink
                c.revision = c.revision + 1
                ui:Refresh()
            end
        end
        scoped(function(replace)
            if boundary:match("^confirm") then
                ui.selected = row
                ui:Lifecycle("delete")
                lu.assertIsTable(ui.confirmation)
                if boundary == "confirmText" then
                    after(replace, ui.confirmText, "SetText", change)
                    ui:Lifecycle("delete")
                else
                    if boundary == "confirmHide" then
                        after(replace, ui.confirmPanel, "Hide", change)
                    else
                        replace(env, "InCombatLockdown", function()
                            change()
                            return false
                        end)
                    end
                    eq(ui:FinishConfirmation(true), false)
                end
                eq(ui.confirmation, nil)
            else
                if boundary == "shift" then
                    replace(env, "IsShiftKeyDown", function()
                        change()
                        return true
                    end)
                else
                    after(replace, tip, methods[boundary], change)
                end
                local cell = ui.widgets[1].cells[boundary == "hyperlink" and I.Tool or I.Name]
                if boundary == "hyperlink" then
                    row.gear.tool.link = "item:19019"
                end
                cell.scripts.OnEnter(cell)
                if boundary == "hyperlink" then
                    eq(observed, "item:19019")
                end
                eq(tip.nativeLink, nil)
                if tip:IsShown() then
                    contains(table.concat(tip.lines, "\n"), "Previous saved values")
                end
            end
            lu.assertTrue(fired, boundary)
            eq(ui.retained, true)
            eq(ui:ActionsReady(), false)
            verify()
        end)
        pump(ui)
        verify()
    end
end

function T.test_fault_sensitivity()
    local function kill(key, worker, mutation, marker)
        H.Kill(lu, "redraw " .. key, faults, key, mutation, worker, marker)
    end
    local function loseJob(ui, delegate, ...)
        delegate(...)
        ui.buildJob = nil
    end
    kill("close", T.test_close, function(ui, delegate, ...)
        delegate(...)
        ui.rows = { unpack(ui.rows) }
    end, "close retained identity")
    kill("identical", T.test_coalescing_and_supersession, loseJob, "coalesced job")
    kill("postWrite", T.test_saved_revision, function(ui, delegate, ...)
        delegate(...)
        ui.rows = {}
    end, "no premature publication")
    kill("hover", T.test_historical_hover, function(_, delegate, cell, tip)
        delegate(cell)
        tip:SetHyperlink("item:19019")
    end, "historical native link")
    local function allow(_, delegate, ...)
        delegate(...)
        return true
    end
    local function pending()
        staleActions("pending")
    end
    kill("confirmDelete", pending, function(ui, delegate, ...)
        delegate(...)
        ui.confirmation = false
    end, "delete confirmation created")
    kill("stale", pending, allow, "stale refusal")
    kill("graph", pending, function(_, verify, env)
        local root = env.CraftArmyDB
        local replacement = {}
        for k, v in pairs(root.characters) do
            replacement[k] = v
        end
        root.characters = replacement
        verify()
    end, "raw graph edge")
    kill("retry", function()
        failure("factory", true)
    end, function(ui, delegate, ...)
        delegate(...)
        ui.completed = false
    end, "retry completion published")
    kill("retry", function()
        failure("factory", false)
    end, function(ui, delegate, ...)
        delegate(...)
        ui.retained = true
    end, "retry published")
    kill("generation", T.test_page_and_generation, function(ui, delegate, view, old)
        delegate(view)
        ui.selected = old
    end, "generation selection refused")
    kill("replacement", function()
        lifecycle("retire")
    end, function(ui, delegate, replace, job, tick, old)
        delegate(replace, job, tick)
        ui.rows = old
    end, "retired cache stays empty")
    kill("setup", function()
        reenter("setup", "factory", "Refresh")
    end, loseJob, "setup successor job")
    kill("cancel", function()
        reenter("cancel", "Cancel", "Refresh")
    end, loseJob, "cancel successor job")
    kill("unsafe", function()
        finalHide("combat")
    end, allow, "final safety refusal")
    kill("thumb", thumb, function(ui, delegate, ...)
        local result = delegate(...)
        ui.scrollThumb.texture = "wrong"
        return result
    end, "opaque thumb asset")
    kill("thumb", thumb, function(ui, delegate, ...)
        local result = delegate(...)
        ui.scrollThumb.style.SetColorTexture[4] = 0
        return result
    end, "opaque thumb alpha")
    kill("thumbCreate", function()
        thumb("reentry")
    end, function(ui, delegate, ...)
        local result = delegate(...)
        ui.rows = {}
        return result
    end, "thumb successor rows")
end

return T
