-- Inert public-call observer. No private state, legacy host or source evaluation.
local Observer = {}
function Observer.Bind(lu)
    local O = {}
    function O.Check(value, why)
        lu.assertTrue(not not value, why)
    end
    function O.Scope(body)
        local saved = {}
        local function set(object, key, value)
            saved[#saved + 1] = { object, key, rawget(object, key), object[key] }
            rawset(object, key, value)
        end
        local ok, why = pcall(body, set)
        for i = #saved, 1, -1 do
            local b = saved[i]
            rawset(b[1], b[2], b[3])
        end
        for _, b in ipairs(saved) do
            -- Nested overrides of the same slot are checked at their outermost state.
            local first = true
            for _, earlier in ipairs(saved) do
                if earlier == b then
                    break
                end
                if earlier[1] == b[1] and earlier[2] == b[2] then
                    first = false
                end
            end
            if first then
                lu.assertIs(rawget(b[1], b[2]), b[3], "observer raw-slot restored")
                lu.assertIs(b[1][b[2]], b[4], "observer method identity restored")
            end
        end
        if not ok then
            error(why, 0)
        end
    end
    function O.Frame(f, elapsed)
        f.ui.frame.scripts.OnUpdate(f.ui.frame, elapsed or 0.016)
    end
    function O.Wheel(f)
        f.ui.viewport.scripts.OnMouseWheel(f.ui.viewport, -1)
    end
    function O.Clipped(f, w)
        local ui = f.ui
        local canvas = ui.viewport.child
        if not w.shown or not canvas or w.parent ~= canvas then
            return false
        end
        local p = w.points[1]
        local top = (p and -p[#p] or 0) - ui.viewport.vertical
        return top >= 0 and top + w.height <= ui.viewport.height
    end
    function O.Visible(f)
        for i, w in ipairs(f.ui.widgets) do
            O.Check(O.Clipped(f, w), "whole physical row clipped")
            lu.assertIs(w.row, f.ui.rows[f.ui.offset + i], "destination row reference")
        end
    end
    function O.Measure(f, body)
        local s = {}
        for _, key in ipairs({
            "widget",
            "Check",
            "Token",
            "Active",
            "Read",
            "Copy",
            "Clock",
            "Estimate",
            "Progress",
            "Palette",
            "Render",
            "Build",
            "Sort",
            "Create",
            "width",
            "bindings",
        }) do
            s[key] = 0
        end
        local slots, before, widgetsSeen, slotsSeen = {}, {}, {}, {}
        lu.assertEquals(#f.originals, 16, "all sixteen installation-original physical slots")
        for i, w in ipairs(f.originals) do
            lu.assertNil(widgetsSeen[w], "distinct installation-original widget")
            lu.assertNil(slotsSeen[w.nativeSlot], "distinct installation-original slot")
            widgetsSeen[w], slotsSeen[w.nativeSlot] = true, true
            slots[i], before[i] = w.nativeSlot, w.nativeSlot.generation
        end
        local start = f.env.nativeControl.calls or 0
        O.Scope(function(set)
            local function wrap(object, key, label)
                local old = object[key]
                lu.assertEquals(type(old), "function", "public observer boundary " .. key)
                set(object, key, function(...)
                    s[label] = s[label] + 1
                    return old(...)
                end)
            end
            local methods = getmetatable(f.env.UIParent).__index
            local keys = {}
            for key, value in pairs(methods) do
                if type(value) == "function" then
                    keys[#keys + 1] = key
                end
            end
            for _, key in ipairs(keys) do
                wrap(methods, key, "widget")
                if key == "GetStringWidth" then
                    wrap(methods, key, "width")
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
            body(s)
        end)
        s.widget = s.widget + (f.env.nativeControl.calls or 0) - start
        lu.assertEquals(#f.originals, 16, "complete installation-original census retained")
        for i, w in ipairs(f.originals) do
            lu.assertTrue(widgetsSeen[w], "installation-original widget identity")
            lu.assertIs(w.nativeSlot, slots[i], "installation-original slot identity")
            if slots[i].generation ~= before[i] then
                s.bindings = s.bindings + 1
            end
        end
        return s
    end
    function O.Bounds(s, k)
        for _, key in ipairs({ "Render", "Active", "Read", "Copy", "Clock", "Build", "Create", "Sort" }) do
            lu.assertEquals(s[key], 0, "zero movement " .. key)
        end
        O.Check(s.widget <= 256 + 1024 * k, "bounded widget work")
        O.Check(s.Check <= 2 * s.widget + 256, "bounded root checks")
        O.Check(s.Token <= 48, "bounded token work")
        O.Check(s.bindings <= k, "bounded changed slot generations")
        O.Check(s.width <= k, "bounded width work")
        if k == 0 then
            for _, key in ipairs({ "Progress", "Estimate", "Palette" }) do
                lu.assertEquals(s[key], 0, "zero warm " .. key)
            end
        end
    end
    -- Only intended LuaUnit assertion errors count; restore hooks even when body throws.
    function O.Kill(id, install, body, marker)
        body()
        local ok, why = pcall(function()
            O.Scope(function(set)
                install(set)
                body()
            end)
        end)
        lu.assertFalse(ok, id .. " fault survived")
        lu.assertEquals(type(why), "string", id .. " assertion error")
        lu.assertNotNil(why:find(lu.FAILURE_PREFIX, 1, true), id .. " not a runtime fault")
        lu.assertNotNil(why:find(marker, 1, true), id .. " intended assertion")
        body()
        print("EXPECTED RED " .. id .. "; assertion=" .. marker .. "; restored GREEN")
    end
    return O
end
return Observer
