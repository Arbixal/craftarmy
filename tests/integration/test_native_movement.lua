local lu = ...
local Observer = assert(loadfile("tests/fixtures/native_observer.lua"))()
local Repair = assert(loadfile("tests/fixtures/viewport_repair.lua"))()
local Runtime = assert(loadfile("tests/fixtures/viewport_runtime.lua"))()
local Scroll = assert(loadfile("tests/fixtures/viewport_scroll.lua"))()
local Widgets = assert(loadfile("tests/fixtures/viewport_widgets.lua"))()
local F = assert(loadfile("tests/fixtures/core_validation.lua"))()
local O = Observer.Bind(lu)
local B = Repair.Bind({ check = O.Check, eq = lu.assertEquals })
local T = {}

local function rich()
    local ns = Runtime.Modules()
    local packs = Scroll.SeedPacks({ ns = ns, check = O.Check, eq = lu.assertEquals })
    local bindings = Scroll.Bind({
        refresh = Runtime.BindRefresh({ ns = ns, check = O.Check, eq = lu.assertEquals }),
        check = O.Check,
        eq = lu.assertEquals,
        getPacks = function()
            return packs
        end,
        installWidgets = function(e)
            Widgets.Native(e, function(env)
                Widgets.Legacy(env, lu.assertEquals)
            end, lu.assertEquals)
        end,
    })
    return bindings.rich(48)
end
local function richMove(kind, hooks)
    local ui, _, _, state = rich()
    lu.assertEquals(ui.viewport.kind, "ScrollFrame", "original rich recipe is native")
    lu.assertEquals(state.at, 200, "authored rich movement epoch")
    local before, renders = {}, 0
    for _, w in ipairs(ui.widgets) do
        before[w.row] = w
    end
    O.Scope(function(set)
        local old = ui.Render
        set(ui, "Render", function(...)
            renders = renders + 1
            return old(...)
        end)
        if kind == "wheel" then
            ui.viewport.scripts.OnMouseWheel(ui.viewport, -1)
        else
            ui.scrollbar.scripts.OnValueChanged(ui.scrollbar, 3)
        end
        ui.frame.scripts.OnUpdate(ui.frame, 0.016)
        if hooks then
            hooks(ui)
        end
        lu.assertEquals(ui.offset, 3, "actual rich native destination")
        lu.assertEquals(renders, 0, "rich native movement avoids Render")
        local overlap = 0
        for _, w in ipairs(ui.widgets) do
            if before[w.row] then
                overlap = overlap + 1
                lu.assertIs(w, before[w.row], "exact overlapping physical binding")
            end
        end
        lu.assertEquals(overlap, 9, "nine physical overlapping rows")
    end)
end
function T.test_rich_native_wheel_and_drag_avoid_render_and_keep_nine_bindings()
    richMove("wheel")
    richMove("drag")
end
local function geometry(count, hooks)
    local f = B.New(count)
    O.Check(f.ui.completed and not f.ui.retained, "native publication")
    lu.assertEquals(f.ui.viewport.kind, "ScrollFrame")
    lu.assertEquals(#f.env.nativeFrames, 1)
    lu.assertEquals(#f.ui.widgets, math.min(12, count))
    lu.assertEquals(f.ui.viewport.child.height, math.max(1, math.min(16, count)) * 28)
    O.Check(#f.originals <= 16, "bounded installation-original pool")
    local originalSlots = {}
    for _, w in ipairs(f.originals) do
        O.Check(w.nativeSlot ~= nil, "installation-original slot exists")
        lu.assertNil(originalSlots[w.nativeSlot], "distinct geometry installation-original slots")
        originalSlots[w.nativeSlot] = w
    end
    local function ownedRoster()
        for _, w in ipairs(f.ui.widgets) do
            O.Check(originalSlots[w.nativeSlot] == w, "geometry roster uses exact installation-original slot")
        end
    end
    if hooks then
        hooks(f, "initial")
    end
    ownedRoster()
    O.Visible(f)
    if count > 12 then
        f.ui:ScrollTo(count)
        O.Frame(f)
        lu.assertEquals(f.ui.offset, count - 12, "clamped destination")
        lu.assertEquals(#f.ui.widgets, 12)
        if hooks then
            hooks(f, "destination")
        end
        ownedRoster()
        O.Visible(f)
    end
end
for _, size in ipairs({ 0, 1, 12, 13, 16, 48, 96, 240 }) do
    local count = size
    T["test_geometry_" .. count] = function()
        geometry(count)
    end
end
local function movement(count, hooks, configure)
    local f = B.New(count)
    local unchanged = F.Unchanged(lu, { f.root, f.collector.fresh, f.ui.rows })
    local function measured(target, k, label)
        local s = O.Measure(f, function()
            if label == "reverse" then
                f.ui:ScrollTo(target)
            else
                O.Wheel(f)
            end
            O.Frame(f)
            if hooks then
                hooks(f, label)
            end
        end)
        O.Bounds(s, k)
        O.Visible(f)
        return s
    end
    local cold, warm, again
    O.Scope(function(set)
        if configure then
            configure(f, set)
        end
        cold = measured(3, 3, "cold")
        lu.assertEquals(cold.bindings, 3, "exactly three cold generations")
        warm = measured(0, 0, "reverse")
        again = measured(3, 0, "forward")
    end)
    unchanged()
    return cold, warm, again
end
function T.test_faults_wheel_request_work_and_new_destination_slot()
    local hooks, wheelCalls, substitutions = {}, 0, 0
    O.Kill("N01 excess wheel request work", function(set)
        set(hooks, "wheel", function(f, restore)
            local scripts = f.ui.viewport.scripts
            local original = scripts.OnMouseWheel
            restore(scripts, "OnMouseWheel", function(...)
                wheelCalls = wheelCalls + 1
                f.ns.Core.Copy({})
                return original(...)
            end)
        end)
    end, function()
        movement(48, nil, hooks.wheel)
    end, "zero movement Copy")
    O.Check(wheelCalls > 0, "actual wheel request work fault reached")
    O.Kill("N01 newly substituted destination slot", function(set)
        set(hooks, "geometry", function(f, phase)
            if phase == "destination" then
                local w = f.ui.widgets[1]
                local replacement = {}
                for key, value in pairs(w.nativeSlot) do
                    replacement[key] = value
                end
                O.Check(replacement ~= w.nativeSlot, "nonaliasing destination slot fault")
                substitutions = substitutions + 1
                set(w, "nativeSlot", replacement)
            end
        end)
    end, function()
        geometry(13, hooks.geometry)
    end, "geometry roster uses exact installation-original slot")
    O.Check(substitutions > 0, "actual destination slot substitution reached")
end
function T.test_cold_and_both_warm_moves_account_independent()
    local a, b = movement(48)
    local c, d = movement(96)
    for _, key in ipairs({ "widget", "Check", "Token", "Estimate", "Progress", "Palette" }) do
        lu.assertEquals(c[key], a[key], "cold account independence " .. key)
        lu.assertEquals(d[key], b[key], "warm account independence " .. key)
    end
end
function T.test_faults_work_overlap_clipping_and_cold_warm_generations()
    local hooks = {}
    O.Kill("N01 extra Render work", function(set)
        set(hooks, "move", function(f)
            f.ui:Render()
        end)
    end, function()
        movement(48, hooks.move)
    end, "zero movement Render")
    O.Kill("N01 lost overlap", function(set)
        set(hooks, "rich", function(ui)
            ui.widgets[1] = ui.widgets[12]
        end)
    end, function()
        richMove("wheel", hooks.rich)
    end, "nine physical overlapping rows")
    O.Kill("N01 partial clipping", function(set)
        set(hooks, "geometry", function(f)
            f.ui.widgets[1].height = 1000
        end)
    end, function()
        geometry(48, hooks.geometry)
    end, "whole physical row clipped")
    for _, phase in ipairs({ "cold", "reverse" }) do
        local stage = phase
        O.Kill("N01 " .. stage .. " offscreen generation", function(set)
            set(hooks, "generation", function(f, label)
                if label == stage then
                    local slot = f.originals[16].nativeSlot
                    slot.generation = slot.generation + 1
                end
            end)
        end, function()
            movement(48, hooks.generation)
        end, "bounded changed slot generations")
    end
end
function T.test_observer_cleanup_after_assertion_and_runtime_throw()
    local f = B.New(48)
    local sort, method = table.sort, f.collector.Now
    local raw = rawget(f.ui, "Render")
    for _, assertion in ipairs({ true, false }) do
        local ok, why = pcall(function()
            O.Measure(f, function()
                if assertion then
                    lu.assertTrue(false, "intentional observer cleanup assertion")
                end
                error("intentional observer cleanup runtime")
            end)
        end)
        lu.assertFalse(ok)
        lu.assertNotNil(
            tostring(why):find(
                assertion and "intentional observer cleanup assertion" or "intentional observer cleanup runtime",
                1,
                true
            )
        )
        lu.assertIs(table.sort, sort)
        lu.assertIs(f.collector.Now, method)
        lu.assertIs(rawget(f.ui, "Render"), raw)
        O.Bounds(O.Measure(f, function() end), 0)
    end
end
function T.test_scope_restores_inherited_absence_and_nested_hooks_on_every_exit()
    local method = function()
        return "inherited"
    end
    local methods = { Read = method }
    local object = setmetatable({}, { __index = methods })
    for _, assertion in ipairs({ true, false }) do
        local ok, why = pcall(function()
            O.Scope(function(set)
                set(object, "Read", function()
                    return "first"
                end)
                set(object, "Read", function()
                    return "second"
                end)
                set(methods, "Read", function()
                    return "changed inheritance"
                end)
                if assertion then
                    lu.assertEquals(object:Read(), "inherited", "intentional inherited cleanup assertion")
                end
                error("intentional inherited cleanup runtime")
            end)
        end)
        lu.assertFalse(ok)
        O.Check(
            tostring(why):find(
                assertion and "intentional inherited cleanup assertion" or "intentional inherited cleanup runtime",
                1,
                true
            )
        )
        lu.assertNil(rawget(object, "Read"), "inherited raw-slot absence restored")
        lu.assertIs(object.Read, method, "inherited method identity restored")
        lu.assertIs(methods.Read, method, "metatable hook restored")
        lu.assertEquals(object:Read(), "inherited", "same-instance cleanup GREEN")
    end
end
return { TestNativeMovement = T }
