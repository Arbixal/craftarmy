-- Lazy native recipe. The one fixed painter sensitivity probe is intentionally retained.
local Native = {}

function Native.Bind(options)
    local check, eq = options.check, options.eq
    local Surface = assert(loadfile("tests/fixtures/viewport_surface.lua"))()
    local function frame(ui)
        ui.frame.scripts.OnUpdate(ui.frame, 0.016)
    end
    local function private(fn, name)
        for i = 1, 100 do
            local k, v = debug.getupvalue(fn, i)
            if not k then
                break
            end
            if k == name then
                return v
            end
        end
        error("missing private state " .. name)
    end
    local function newview(count, control, fallback)
        local ns = {}
        for _, name in ipairs({
            "Core",
            "Storage",
            "Data",
            "Knowledge",
            "Collectors",
            "KnowledgeCheck",
            "Details",
            "ViewModel",
            "Dashboard",
        }) do
            local chunk
            if name == "Dashboard" and control and control.omitNativeLetters then
                -- Sensitivity ONLY: fixed current native painter mutation, never a baseline.
                local f = assert(io.open("CraftArmy/Dashboard.lua", "r"))
                local source = f:read("*a")
                f:close()
                local start = assert(source:find("    local function nativePaint(", 1, true))
                local finish = assert(source:find("    nativeInvalidate = function(", start, true))
                local painter = source:sub(start, finish - 1)
                local statement = 'local letter = role == "tool" and exists and gear.toolLetter or nil'
                local at = assert(painter:find(statement, 1, true), "exact native letter statement")
                check(not painter:find(statement, at + #statement, true), "one native-only statement")
                painter = painter:sub(1, at - 1) .. "local letter=nil" .. painter:sub(at + #statement)
                chunk = assert(
                    loadstring(
                        source:sub(1, start - 1) .. painter .. source:sub(finish),
                        "@U16c-F5-native-omission-probe"
                    )
                )
            else
                chunk = assert(loadfile("CraftArmy/" .. name .. ".lua"))
            end
            chunk("CraftArmy", ns)
        end
        local function letterTool(slot, category)
            return {
                role = "tool",
                slot = slot,
                exists = true,
                metadataReady = true,
                itemID = 123,
                icon = 123,
                link = "item:123:0:0",
                rarity = 3,
                rank = 3,
                enchant = { status = "observed", present = false, id = 0 },
                toolStat = {
                    status = "observed",
                    observedAt = 100,
                    attemptedAt = 100,
                    source = "C_Item.GetItemStats:unenchant-link-v1",
                    value = category,
                },
            }
        end
        local function toolFixture(fields, index, gathering)
            if not (control and control.positiveLetters) then
                return fields
            end
            fields = assert(ns.Core.Copy(fields))
            local mode = control.recycleLetter and index > 16 and control.recycleLetter
            if mode then
                fields.tool = ns.Core.Observation(mode, nil, 100, "explicit synthetic display state")
            else
                fields.tool = ns.Core.Observation(
                    "observed",
                    letterTool(gathering and 23 or 20, gathering and "Finesse" or "Resourcefulness"),
                    100,
                    "existing intrinsic metadata fixture"
                )
            end
            return fields
        end
        local db, root = ns.Storage.New()
        if control and control.schema1 then
            db = { schema = 1, characters = {} }
            root = db
        end
        for n = 1, count do
            if control and control.professions and n > 8 then
                local all =
                    { { 2912, 182, 4 }, { 2916, 186, 6 }, { 2917, 393, 11 }, { 2908, 185, 5 }, { 2911, 356, 10 } }
                local spec = all[(n - 9) % 5 + 1]
                local id = { skillLineID = spec[1], parentID = spec[2], profession = spec[3], expansionID = 11 }
                local fields = {
                    skill = ns.Core.Observation(
                        "observed",
                        { skillLevel = 80, maxSkillLevel = 100, skillModifier = 5 },
                        100,
                        "native fixture"
                    ),
                }
                fields.tool = ns.Core.Observation("observed", {
                    role = "tool",
                    slot = spec[3] == 5 and 26 or spec[3] == 10 and 28 or 23,
                    exists = true,
                    metadataReady = true,
                    itemID = 123,
                    icon = 123,
                    link = "item:123:0:0",
                    rarity = 3,
                    rank = 3,
                    enchant = { status = "observed", present = false, id = 0 },
                }, 100, "native fixture")
                if spec[3] ~= 5 and spec[3] ~= 10 then
                    fields = toolFixture(fields, n, true)
                end
                check(
                    ns.Storage.Apply(
                        db,
                        { guid = "native-" .. n, name = "Secondary" .. n, realm = "Fixture", classToken = "MAGE" },
                        id,
                        fields,
                        100,
                        "fixture"
                    )
                )
            else
                local p = options.getPacks()[(n - 1) % 8 + 1]
                local who = assert(ns.Core.Copy(p[1]))
                who.guid = "native-" .. n
                local fields = p[3]
                if control and control.unknown then
                    fields = assert(ns.Core.Copy(fields))
                    fields.skill = ns.Core.Observation("unknown", nil, 100, "fixture unknown")
                    fields.concentration = ns.Core.Observation("unknown", nil, 100, "fixture unknown")
                end
                fields = toolFixture(fields, n, false)
                check(ns.Storage.Apply(db, who, p[2], fields, p[4], p[5]))
            end
        end
        local st = { at = 200, guid = "native-1", combat = false }
        local e = {
            nativeControl = control or {},
            UnitGUID = function()
                return st.guid
            end,
            InCombatLockdown = function()
                return st.combat
            end,
            C_ClassColor = {
                GetClassColor = function()
                    return { r = 0.25, g = 0.50, b = 0.75 }
                end,
            },
        }
        if fallback then
            options.installLegacyWidgets(e)
        else
            options.installNativeWidgets(e)
        end
        local c = { db = db, fresh = {}, serial = 0, revision = 0, reason = "native fixture" }
        function c:Now()
            st.clocks = (st.clocks or 0) + 1
            return st.at
        end
        for _, k in ipairs({ "Request", "Scan", "Context" }) do
            c[k] = function()
                error("unexpected acquisition " .. k)
            end
        end
        local ui = ns.Dashboard.New(e, c)
        if control and control.options then
            ui.options = control.options
        end
        ui:Toggle()
        ui.offset = control and control.initialOffset or 0
        local function settle()
            local ticks = 0
            while ui.buildJob do
                ticks = ticks + 1
                check(ticks < 20000)
                ui.buildDriver.scripts.OnUpdate(ui.buildDriver, 0.016)
            end
        end
        settle()
        return ui, e, c, st, root, ns, settle
    end
    local function clipped(ui, w)
        if not w.shown then
            return false
        end
        local canvas = ui.viewport.child
        if not canvas or w.parent ~= canvas then
            return false
        end
        local point = w.points[1]
        local top = point and -point[#point] or 0
        local localTop = top - ui.viewport.vertical
        return localTop >= 0 and localTop + w.height <= ui.viewport.height
    end
    return {
        newview = newview,
        frame = frame,
        private = private,
        clipped = clipped,
        surface = Surface.Surface,
        equivalent = function(a, b, path)
            return Surface.Equivalent(a, b, eq, check, path)
        end,
    }
end

return Native
