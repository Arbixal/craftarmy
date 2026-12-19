-- Lazy public-fixture composition. No legacy host evaluation or source extraction.
local Repair = {}
local Runtime = assert(loadfile("tests/fixtures/viewport_runtime.lua"))()
local Scroll = assert(loadfile("tests/fixtures/viewport_scroll.lua"))()
local Native = assert(loadfile("tests/fixtures/viewport_native.lua"))()
local Widgets = assert(loadfile("tests/fixtures/viewport_widgets.lua"))()
local Surface = assert(loadfile("tests/fixtures/viewport_surface.lua"))()

function Repair.Bind(options)
    local check, eq = options.check, options.eq
    local B, packs = {}, nil
    function B.Scope(body)
        local bindings = {}
        local function set(object, key, value)
            bindings[#bindings + 1] = { object, key, object[key] }
            object[key] = value
            return bindings[#bindings][3]
        end
        local ok, why = pcall(body, set)
        for i = #bindings, 1, -1 do
            local b = bindings[i]
            b[1][b[2]] = b[3]
            check(rawequal(b[1][b[2]], b[3]), "exact repair fixture restoration")
        end
        if not ok then
            error(why, 0)
        end
    end
    function B.Effective(w)
        local seen = {}
        while w do
            if seen[w] or not w.shown then
                return false
            end
            seen[w], w = true, w.parent
        end
        return true
    end
    -- Read-only, narrowly named certificates/witnesses; never export the pool or
    -- native owner and never replace/mutate any private binding or retained state.
    function B.Inspect(f, key)
        check(key == "lastPaint" or key == "request" or key == "operation", "approved read-only witness")
        local name = key == "lastPaint" and "lastPaint" or "native"
        for i = 1, 100 do
            local k, value = debug.getupvalue(f.ui.Render, i)
            if not k then
                break
            end
            if k == name then
                if key == "lastPaint" then
                    return value
                end
                return value[key]
            end
        end
        error("missing approved repair witness " .. key)
    end
    function B.New(count, control, legacy)
        check(not (control and control.omitNativeLetters), "no source-mutation recipe")
        local created, installs = {}, {}
        local function install(e, native)
            local function base(env)
                Widgets.Legacy(env, eq)
            end
            if native then
                Widgets.Native(e, base, eq)
            else
                base(e)
            end
            local create = e.CreateFrame
            installs[#installs + 1] = { e, create }
            e.CreateFrame = function(...)
                local w = create(...)
                created[#created + 1] = w
                return w
            end
        end
        local binding = Native.Bind({
            check = check,
            eq = eq,
            getPacks = function()
                if not packs then
                    packs = Scroll.SeedPacks({ ns = Runtime.Modules(), check = check, eq = eq })
                end
                return packs
            end,
            installNativeWidgets = function(e)
                install(e, true)
            end,
            installLegacyWidgets = function(e)
                install(e, false)
            end,
        })
        local result = { pcall(binding.newview, count, control, legacy) }
        for _, installed in ipairs(installs) do
            installed[1].CreateFrame = installed[2]
            check(rawequal(installed[1].CreateFrame, installed[2]), "installation observer restored")
        end
        if not result[1] then
            error(result[2], 0)
        end
        local ui, e, c, state, root, ns, settle = unpack(result, 2)
        local originals = {}
        for _, w in ipairs(created) do
            if w.nativeSlot then
                originals[#originals + 1] = w
            end
        end
        local viewport = e.nativeFrames and e.nativeFrames[1]
        return {
            ui = ui,
            env = e,
            collector = c,
            state = state,
            root = root,
            ns = ns,
            settle = settle,
            originals = originals,
            nativeViewport = viewport,
            canvas = viewport and viewport.child,
            rowSurface = function()
                return Surface.Surface(ui)
            end,
        }
    end
    function B.Frame(f, hooks)
        local fn = function()
            f.ui.frame.scripts.OnUpdate(f.ui.frame, 0.016)
        end
        if hooks and hooks.frame then
            return hooks.frame(f, fn)
        end
        return fn()
    end
    function B.Saved(f)
        return {
            rows = f.ui.rows,
            completed = f.ui.completed,
            context = f.ui.completed.context,
            selected = f.ui.selected,
            raw = f.collector.reason,
            status = f.ui.reason.text,
            presentation = f.ui.presentation,
        }
    end
    function B.Successor(f, target, status)
        f.ui:Refresh()
        f.settle()
        f.ui.selected = f.ui.rows[2]
        f.collector.reason = "new publication raw status"
        f.ui.presentation = {} -- reference ownership, not an equal-value certificate
        f.ui.reason:SetText(status or "new publication visible status")
        f.ui:QueueScroll(target)
        return B.Saved(f)
    end
    function B.Resume(f, set, place, throws, action)
        local victim = place == "slot" and f.originals[4] or place == "canvas" and f.canvas or f.nativeViewport
        local method = place == "slot" and "SetParent" or "Hide"
        if place == "alternative" then
            set(f.canvas, "Hide", function()
                error("alternative containment required")
            end)
        end
        local original, fired = victim[method], false
        set(victim, method, function(self, ...)
            if not fired then
                fired = true
                action()
            end
            local result = original(self, ...)
            victim[method] = original -- only the obsolete continuation may resume/fault
            if throws then
                error("retired physical continuation")
            end
            return result
        end)
        set(f.nativeViewport, "GetScrollChild", function()
            return nil
        end)
        return function()
            return fired
        end
    end
    function B.Deferred(set)
        local f = B.New(48)
        local beforeRows, beforeCompleted = f.ui.rows, f.ui.completed
        local reached = B.Resume(f, set, "canvas", false, function()
            f.ui:Refresh()
            f.settle()
            f.ui:QueueScroll(9)
        end)
        f.ui:ScrollTo(3)
        B.Frame(f)
        check(reached(), "genuine resumed Hide reached")
        check(f.ui.rows ~= beforeRows and f.ui.completed ~= beforeCompleted, "actual successor publication reached")
        check(not f.ui:ActionsReady(), "deferred physical repair unavailable")
        local request = B.Inspect(f, "request")
        check(request and request.target == 9, "exact deferred request retained")
        return f
    end
    function B.AtLast(f, set, repair, submit, body)
        local written, shown, fired, checks = false, false, false, 0
        local expected = repair and 3 or 1
        local rangeHook, frameHook, original = f.ui.rowRange.hook, f.ui.frame.hook, f.ns.Storage.Check
        set(f.ui.rowRange, "hook", function(w, key, ...)
            if rangeHook then
                rangeHook(w, key, ...)
            end
            if key == "SetText" then
                written = true
            end
        end)
        set(f.ui.frame, "hook", function(w, key, ...)
            if frameHook then
                frameHook(w, key, ...)
            end
            if written and key == "IsShown" then
                shown = true
            end
        end)
        set(f.ns.Storage, "Check", function(...)
            if shown and not fired then
                checks = checks + 1
                if checks == expected then
                    fired = true
                    submit()
                end
            end
            return original(...)
        end)
        body()
        check(fired and checks == expected, "actual LAST guard after final IsShown")
        f.ui.rowRange.hook, f.ui.frame.hook, f.ns.Storage.Check = rangeHook, frameHook, original
    end
    function B.DashboardSurface(f)
        local ui, e = f.ui, f.env
        local roles = { [e.UIParent] = "UIParent" }
        local objects = {
            frame = ui.frame,
            viewport = ui.viewport,
            scrollbar = ui.scrollbar,
            thumb = ui.scrollThumb,
            rowRange = ui.rowRange,
            selectionArea = ui.selectionArea,
            selection = ui.selection,
            empty = ui.empty,
            statusArea = ui.statusArea,
            reason = ui.reason,
        }
        for i, h in ipairs(ui.headers) do
            objects["header" .. i], objects["direction" .. i] = h, h.direction
        end
        for i, footer in ipairs(ui.footer) do
            objects["footer" .. i] = footer
        end
        for name, w in pairs(objects) do
            roles[w] = name
        end
        local function value(v)
            if type(v) ~= "table" then
                return v
            end
            if roles[v] then
                return roles[v]
            end
            check(not v.kind, "every geometry reference has a semantic identity")
            local out = {}
            for k, child in pairs(v) do
                out[k] = value(child)
            end
            return out
        end
        local result =
            { visibleRows = ui.visibleRows, selectionFull = ui.selectionFull, offset = ui.offset, objects = {} }
        for name, w in pairs(objects) do
            check(roles[w.parent] ~= nil, "known dashboard object parent")
            result.objects[name] = {
                parent = roles[w.parent],
                shown = w.shown,
                width = w.width,
                height = w.height,
                scale = w.scale,
                points = value(w.points),
                text = w.text,
                value = w.value,
                minimum = w.minimum,
                maximum = w.maximum,
                enabled = value(w.style.SetEnabled),
                step = value(w.style.SetValueStep),
                obeyStep = value(w.style.SetObeyStepOnDrag),
                mouseWheel = value(w.style.EnableMouseWheel),
            }
        end
        return result
    end
    function B.Compare(a, b, label)
        return Surface.Equivalent(a, b, eq, check, label)
    end
    function B.ObserveIdle(f, body)
        local stats = {}
        B.Scope(function(set)
            local function wrap(t, key, label)
                local original = t[key]
                check(type(original) == "function", "measured public function")
                stats[label] = stats[label] or 0
                set(t, key, function(...)
                    stats[label] = stats[label] + 1
                    return original(...)
                end)
            end
            local m = getmetatable(f.env.UIParent).__index
            for key, fn in pairs(m) do
                if type(fn) == "function" then
                    wrap(m, key, "widget")
                end
            end
            for _, key in ipairs({ "Check", "Token", "Active", "Read" }) do
                wrap(f.ns.Storage, key, key)
            end
            wrap(f.ns.Core, "Copy", "Copy")
            wrap(f.collector, "Now", "Clock")
            wrap(f.ns.ViewModel, "ConcentrationEstimate", "Estimate")
            wrap(f.ns.Dashboard, "SkillProgress", "Progress")
            wrap(f.ns.Dashboard, "ConcentrationProgress", "Progress")
            wrap(f.ns.Data, "TreeRGB", "Palette")
            wrap(f.ui, "Render", "Render")
            wrap(f.env, "CreateFrame", "Create")
            for _, key in ipairs({ "NewBuildJob", "Build", "Row" }) do
                wrap(f.ns.ViewModel, key, "Build")
            end
            wrap(f.ns.Storage, "NewIterator", "Build")
            wrap(table, "sort", "Sort")
            local nativeStart = f.env.nativeControl.calls or 0
            body()
            stats.widget = stats.widget + (f.env.nativeControl.calls or 0) - nativeStart
        end)
        return stats
    end
    return B
end

return Repair
