-- Extended ONLY. Registration is lazy; no fixture, observer or hook runs at load time.
-- Authored coverage is not execution evidence. Every real batch needs fresh user approval.
local lu = ...
local fixture = assert(loadfile("tests/fixtures/startup_dashboard.lua"))()
local rich, richPostAuto, budgets, safety = {}, {}, {}, {}
local sizes = { 48, 96 }
local failures = { "throw", "persistent", "stale", "deferred" }
local recoveryMethods = {
    throw = "testAutomaticRecoveryMatchesDeclineAndManualRefreshWithExactHistories",
    persistent = "testPersistentNativeFaultHasOneShotRichRecovery",
    stale = "testStaleReadbackHasOneShotRichRecovery",
    deferred = "testDeferredReadbackHasOneShotRichRecovery",
}
local failClosedMethods = {
    incomplete = "testIncompleteNativeFailureNeverArmsRecovery",
    migration = "testFailedPhysicalMigrationStaysContainedAndNeverArms",
    invalid = "testInvalidHandleDuringNativeFailureIsRejectedNotZero",
}
local clocks = {
    "nil",
    "missing",
    "throw",
    "nan",
    "positive-infinity",
    "negative-infinity",
    "negative",
    "fraction",
    "false",
    "string",
    "table",
    "zero",
    "integer",
}
local boundaries = {
    "visibility",
    "combat",
    "Check",
    "Revision",
    "flatEqual",
    "matches",
    "clock-callback",
    "clock-validation",
}
local actions = { "new-job", "new-source", "new-paint", "new-retain", "new-hover", "new-input" }
local rawModes = { "added", "removed", "table", "metatable", "false-metatable", "oversize" }
local function key(value)
    return (value:gsub("-", "_"))
end
local registered = {}
local registrationRows = 0
local function register(inventory, name, size, method, rows)
    assert(type(inventory[method]) == "function", "missing shared rich method: " .. method)
    assert(not registered[name], "duplicate rich registration: " .. name)
    registered[name] = true
    registrationRows = registrationRows + (rows or 1)
    rich[name] = function()
        -- A fresh suite/facade on EVERY invocation; registration inventories hold no account.
        local own = fixture.Suite(lu, size).TestStartupDashboardQualification
        assert(own[method], "missing rich method at invocation: " .. method)(own)
        print("E SCENARIO " .. name .. " rows=" .. size .. " PASS")
    end
end
for _, size in ipairs(sizes) do
    local inventory = fixture.Suite(lu, size).TestStartupDashboardQualification
    for _, mode in ipairs(failures) do
        register(inventory, "testE02_" .. mode .. "_" .. size, size, recoveryMethods[mode])
    end
    -- One complete method genuinely exercises BOTH controls; two domain rows, not two runs.
    register(
        inventory,
        "testE03_controls_" .. size,
        size,
        "testHealthyNativeOverflowAndSetupDeclineDoNotArmRecovery",
        2
    )
    for _, mode in ipairs({ "incomplete", "migration", "invalid" }) do
        register(inventory, "testE04_" .. mode .. "_" .. size, size, failClosedMethods[mode])
    end
    for _, mode in ipairs(clocks) do
        register(inventory, "testE09_" .. key(mode) .. "_" .. size, size, "testAdmissionClock_" .. key(mode))
    end
    register(
        inventory,
        "testE10_later_clock_loss_" .. size,
        size,
        "testLaterClockLossIsObservedOnlyAfterSuccessfulAdmission"
    )
    if size == 48 then
        for _, boundary in ipairs(boundaries) do
            for _, throws in ipairs({ false, true }) do
                for _, action in ipairs(actions) do
                    local suffix = key(boundary) .. "_" .. tostring(throws) .. "_" .. key(action)
                    register(inventory, "testE11_" .. suffix .. "_48", size, "testReentry_" .. suffix)
                end
            end
        end
    end
    for _, boundary in ipairs({ "visibility", "combat", "clock", "integer" }) do
        for _, mode in ipairs({ "options", "context-options", "source" }) do
            for _, throws in ipairs({ false, true }) do
                local suffix = boundary .. "_" .. key(mode) .. "_" .. tostring(throws)
                register(inventory, "testE12_late_" .. suffix .. "_" .. size, size, "testDrift_" .. suffix)
            end
        end
    end
    for _, mode in ipairs({ "options", "source" }) do
        for _, throws in ipairs({ false, true }) do
            local suffix = mode .. "_" .. tostring(throws)
            register(inventory, "testE12_actual_Now_" .. suffix .. "_" .. size, size, "testActualNowDrift_" .. suffix)
        end
    end
    for _, where in ipairs({ "before", "actual-Now" }) do
        register(inventory, "testE12_reader_" .. key(where) .. "_" .. size, size, "testReplacedReader_" .. key(where))
    end
    for _, mode in ipairs(rawModes) do
        register(inventory, "testE12_raw_" .. key(mode) .. "_" .. size, size, "testRawContext_" .. key(mode))
    end
end
assert(registrationRows == 214, "incomplete rich domain registration")

-- Q2 exception: function-only resolution, nearest complete depth, no private table graph.
-- Unrelated upvalue values are never recorded/inspected except function edges for traversal.
local function resolve(render)
    local level, visited, functions, slots = { render }, {}, 0, 0
    for depth = 0, 16 do
        local nextLevel, found = {}, {}
        for _, fn in ipairs(level) do
            if not visited[fn] then
                visited[fn] = true
                functions = functions + 1
                assert(functions <= 256, "Q2 function resolution bound")
                local index = 1
                while true do
                    slots = slots + 1
                    assert(slots <= 4096, "Q2 upvalue resolution bound")
                    local name, value = debug.getupvalue(fn, index)
                    if not name then
                        break
                    end
                    if name == "setterLedger" or name == "setting" then
                        assert(not found[name], "ambiguous Q2 target: " .. name)
                        found[name] = { fn = fn, index = index, name = name }
                    elseif type(value) == "function" and not visited[value] then
                        nextLevel[#nextLevel + 1] = value
                    end
                    index = index + 1
                end
            end
        end
        if found.setterLedger or found.setting then
            assert(found.setterLedger and found.setting, "incomplete Q2 target depth")
            local name, setting = debug.getupvalue(found.setting.fn, found.setting.index)
            assert(name == "setting" and type(setting) == "function", "missing original setting constructor")
            found.constructor = setting
            found.functions, found.slots, found.depth = functions, slots, depth
            return found
        end
        assert(depth < 16 and #nextLevel > 0, "missing/over-depth Q2 targets")
        level = nextLevel
    end
    error("missing Q2 targets")
end
local function ledgerAt(observer)
    local descriptor = observer.setterLedger
    local name, value = debug.getupvalue(descriptor.fn, descriptor.index)
    assert(name == "setterLedger", "Q2 ledger descriptor changed")
    return value -- Re-read CURRENT ledger after every paint; never cache a prior ledger table.
end
local function flat(ledger)
    lu.assertTrue(type(ledger) == "table" and rawget(ledger, "valid") == true, "valid flat ledger")
    lu.assertNil(rawget(ledger, "seen"), "flat ledger has no seen")
    local settings = rawget(ledger, "settings")
    lu.assertEquals(type(settings), "table", "flat ledger settings")
    lu.assertTrue(
        type(ledger.widgets) == "number"
            and type(ledger.entries) == "number"
            and ledger.widgets <= 2048
            and ledger.entries <= 4096,
        "flat ledger size bounds"
    )
    local widgets, entries = 0, 0
    for _, values in next, settings do
        widgets = widgets + 1
        lu.assertTrue(widgets <= 2048 and type(values) == "table", "flat ledger size bounds")
        for _, entry in next, values do
            entries = entries + 1
            lu.assertTrue(entries <= 4096, "flat ledger size bounds")
            lu.assertEquals(type(entry), "table", "flat primitive immutable tuple")
            lu.assertEquals(type(rawget(entry, "fn")), "function", "flat primitive immutable tuple")
            for k, value in next, entry do
                lu.assertTrue(
                    k == "fn" and type(value) == "function"
                        or k ~= "fn"
                            and (type(value) == "number" or type(value) == "string" or type(value) == "boolean"),
                    "flat primitive immutable tuple"
                )
            end
        end
    end
    lu.assertEquals(ledger.widgets, widgets, "flat widget count agreement")
    lu.assertEquals(ledger.entries, entries, "flat entry count agreement")
end
local function bounds(stats)
    for _, name in ipairs({
        "Render",
        "Check",
        "widget",
        "Clock",
        "Estimate",
        "Active",
        "Read",
        "Heavy",
        "Build",
        "Sort",
        "Create",
    }) do
        local value = stats[name]
        lu.assertTrue(
            type(value) == "number" and value >= 0 and value < math.huge and value == math.floor(value),
            "post-AUTO counter evidence"
        )
    end
    lu.assertEquals(stats.Render, 1, "post-AUTO actual paints")
    lu.assertTrue(stats.Check <= 24, "post-AUTO root certification budget")
    lu.assertTrue(stats.widget <= 700, "post-AUTO widget budget")
    lu.assertEquals(stats.Clock, 1, "post-AUTO one clock")
    lu.assertTrue(stats.Estimate <= 12, "post-AUTO bounded estimates")
    for _, name in ipairs({ "Active", "Read", "Heavy", "Build", "Sort", "Create" }) do
        lu.assertEquals(stats[name], 0, "post-AUTO no " .. name)
    end
end
local function constructorBound(count)
    lu.assertTrue(
        type(count) == "number" and count >= 0 and count <= 200 and count == math.floor(count),
        "post-AUTO setting constructor budget"
    )
end
local function constructorEvidence(count)
    lu.assertTrue(
        type(count) == "number" and count >= 0 and count < math.huge and count == math.floor(count),
        "rich post-AUTO informational constructor evidence"
    )
end
local function focus(f, observer, body, constructorOnly)
    local ids, stats = {}, { setting = 0 }
    local function add(fn, label)
        assert(type(fn) == "function", "missing actual identity: " .. label)
        assert(not ids[fn] or ids[fn] == label, "ambiguous actual identity: " .. label)
        ids[fn] = label
        stats[label] = 0
    end
    if not constructorOnly then
        add(f.ui.Render, "Render")
        add(f.collector.Now, "Clock")
        add(f.ns.ViewModel.ConcentrationEstimate, "Estimate")
        for _, name in ipairs({ "Check", "Token", "Active", "Read" }) do
            add(f.ns.Storage[name], name)
        end
        add(f.ns.Core.Copy, "Copy")
        add(f.ns.Storage.NewIterator, "Build")
        for _, name in ipairs({ "NewBuildJob", "Build", "Row" }) do
            add(f.ns.ViewModel[name], "Build")
        end
        add(table.sort, "Sort")
        add(f.env.CreateFrame, "Create")
        local methods = getmetatable(f.env.UIParent).__index
        assert(type(methods) == "table", "missing own widget method identities")
        for _, fn in pairs(methods) do
            if type(fn) == "function" then
                add(fn, "widget")
            end
        end
        for _, widget in ipairs(f.createdFrames) do
            for _, fn in pairs(widget) do
                if type(fn) == "function" then
                    add(fn, "widget")
                end
            end
        end
        stats.Heavy = 0
    end
    local oldHook, oldMask, oldCount = debug.gethook()
    local function hook(event)
        if event ~= "call" then
            return
        end
        local fn = debug.getinfo(2, "f").func
        if fn == observer.constructor then
            stats.setting = stats.setting + 1
        end
        local label = ids[fn]
        if label then
            stats[label] = stats[label] + 1
            if label == "Copy" then
                -- Exactly ONE argument read, only at this original Copy function's CALL.
                local _, value = debug.getlocal(2, 1)
                if not rawequal(value, f.ui.options) then
                    stats.Heavy = stats.Heavy + 1
                end
            end
        end
    end
    local started = os.clock()
    debug.sethook(hook, "c")
    local ok, why = pcall(body)
    if oldHook then
        debug.sethook(oldHook, oldMask, oldCount)
    else
        debug.sethook()
    end
    local afterHook, afterMask, afterCount = debug.gethook()
    return {
        ok = ok,
        why = why,
        stats = stats,
        seconds = os.clock() - started,
        restored = rawequal(afterHook, oldHook) and afterMask == oldMask and afterCount == oldCount,
        constructorOnly = constructorOnly == true,
    }
end
local function windowOK(result)
    lu.assertTrue(result.restored, "focused window restored exact hook/mask/count")
    if not result.ok then
        error(result.why, 0)
    end
end
-- Independent expected projection, transcribed from the approved legacy source specification,
-- NOT imported from the fixture's templates or derived from ViewModel/rendered output.
local budgetIdentities = {
    { 2913, 773, 13, 3261, 3902 },
    { 2909, 333, 9, 3258, 4056 },
    { 2906, 171, 3, 3256, 4030 },
    { 2907, 164, 1, 3257, 3750 },
    { 2914, 755, 12, 3262, 3989 },
    { 2910, 202, 8, 3259, 3903 },
    { 2915, 165, 2, 3263, 4085 },
    { 2918, 197, 7, 3266, 3736 },
}
local budgetTrees = {
    { { 1122, 0, 270 }, { 1124, 50, 70 }, { 1182, 214, 270 }, { 1125, 0, 260 } },
    { { 1155, 83, 270 }, { 1154, 120, 140 }, { 1153, 120, 120 }, { 1152, 120, 120 } },
    { { 1140, 170, 170 }, { 1142, 141, 170 }, { 1144, 90, 90 }, { 1143, 0, 90 } },
    { { 1068, 80, 105 }, { 1069, 33, 120 }, { 1075, 0, 345 }, { 1076, 180, 205 } },
    { { 1138, 73, 120 }, { 1136, 0, 310 }, { 1139, 150, 150 }, { 1137, 0, 194 } },
    { { 1131, 103, 225 }, { 1176, 0, 165 }, { 1132, 70, 90 }, { 1133, 30, 90 } },
    { { 1158, 73, 120 }, { 1157, 250, 250 }, { 1159, 0, 250 }, { 1156, 0, 150 } },
    { { 1067, 0, 300 }, { 1070, 130, 130 }, { 1071, 80, 80 }, { 1072, 86, 150 } },
}
local budgetOrder = { 1, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 2, 20, 21, 22 }
local budgetColors = {
    { 0.20, 0.65, 0.95 },
    { 0.20, 0.78, 0.48 },
    { 0.98, 0.62, 0.20 },
    { 0.70, 0.42, 0.92 },
}
local function budgetDestination(f, offset, retained)
    lu.assertEquals(f.ui.offset, offset, "canonical independent destination")
    lu.assertEquals(#f.ui.widgets, 12, "canonical twelve visible rows")
    local dots, cyan = 0, 0
    for slot, widget in ipairs(f.ui.widgets) do
        local ordinal = budgetOrder[offset + slot]
        local pattern = (ordinal - 1) % 8 + 1
        local id = budgetIdentities[pattern][1]
        local row = widget.row
        lu.assertIs(row, f.ui.rows[offset + slot], "canonical physical row binding")
        lu.assertEquals(row.guid, "u22-" .. ordinal, "canonical independent GUID order")
        lu.assertEquals(row.id, id, "canonical independent profession order")
        lu.assertEquals(#widget.cells, 14, "canonical fourteen cells")
        lu.assertEquals(widget.cells[1].label.text, "Fixture", "canonical name label")
        lu.assertEquals(widget.cells[4].label.text, "0/100", "canonical skill label")
        lu.assertEquals(widget.cells[4].bar.value, 0, "canonical skill ratio")
        lu.assertEquals(widget.cells[4].bar.style.SetStatusBarColor, { 0.85, 0.20, 0.20 }, "canonical skill colour")
        lu.assertEquals(widget.cells[10].bar.value, 0, "canonical observed concentration ratio")
        lu.assertTrue(widget.cells[10].bar.shown, "canonical observed bar is not missing")
        lu.assertEquals(
            widget.cells[10].bar.style.SetStatusBarColor,
            { 0.20, 0.65, 0.95 },
            "canonical concentration colour"
        )
        local current = not retained and ordinal == 1
        local estimate = not retained and (ordinal == 1 or ordinal == 17)
        lu.assertEquals(widget.cells[1].currentDot.shown, current, "canonical GUID current marker")
        lu.assertEquals(widget.cells[10].estimate.shown, estimate, "canonical Inscription recharge only")
        lu.assertEquals(widget.cells[1].currentDot.text, current and "•" or "", "canonical dot label")
        lu.assertEquals(
            widget.cells[10].label.text,
            estimate and "~100/1000" or "0/1000",
            "canonical independently expected recharge gain"
        )
        if current then
            dots = dots + 1
        end
        if estimate then
            cyan = cyan + 1
            lu.assertAlmostEquals(widget.cells[10].estimate.width, 9.2, 1e-9, "canonical 100/1000 gain width")
            lu.assertEquals(
                widget.cells[10].estimate.style.SetColorTexture,
                { 0.10, 0.90, 1, 1 },
                "canonical estimate colour"
            )
        end
        for column = 5, 7 do
            local cell = widget.cells[column]
            lu.assertEquals(cell.itemIcon.texture, 1234, "canonical gear icon")
            lu.assertTrue(cell.itemIcon.shown, "canonical gear exists")
            lu.assertEquals(cell.qualityIcon.atlas, "fixture-atlas", "canonical atlas, not digit demand")
            lu.assertTrue(cell.qualityIcon.shown, "canonical quality atlas visible")
            lu.assertFalse(cell.qualityDigit.shown, "canonical quality digit hidden")
            lu.assertTrue(cell.enchantBadge.shown, "canonical enchanted badge")
            lu.assertEquals(
                cell.itemBorder.style.SetBackdropBorderColor,
                { 0, 112 / 255, 221 / 255, 1 },
                "canonical observed rarity colour"
            )
        end
        lu.assertEquals(widget.cells[7].statLetter.text, "M", "canonical intrinsic tool letter")
        lu.assertTrue(widget.cells[7].statLetter.shown, "canonical tool letter visible")
        lu.assertTrue(widget.cells[8].hiddenColumn, "canonical stat column hidden")
        lu.assertTrue(widget.cells[9].hiddenColumn, "canonical enchant column hidden")
        lu.assertEquals(#widget.bars, 8, "canonical eight physical tree slots")
        for n, bar in ipairs(widget.bars) do
            local expected = budgetTrees[pattern][n]
            lu.assertEquals(bar.shown, n <= 4, "canonical four active/four hidden tree slots")
            if expected then
                lu.assertEquals(bar.tree.id, expected[1], "canonical real tree ID")
                lu.assertEquals(bar.value, expected[2] / expected[3], "canonical tree ratio")
                lu.assertEquals(bar.label.text, expected[2] .. "/" .. expected[3], "canonical tree label")
                lu.assertEquals(bar.style.SetStatusBarColor, budgetColors[n], "canonical palette demand")
            else
                lu.assertNil(bar.tree, "canonical hidden slot has no foreign tree")
            end
        end
    end
    lu.assertEquals(dots, retained and 0 or (offset == 0 and 1 or 0), "canonical current dot count")
    lu.assertEquals(cyan, retained and 0 or (offset == 0 and 2 or 1), "canonical cyan count")
end
local function qualifyLegacy(f, size)
    lu.assertEquals(f.state.guid, "u22-1", "canonical current GUID input")
    lu.assertEquals(f.state.at, 200, "canonical collector clock input")
    lu.assertEquals({ f.collector.serial, f.collector.revision }, { 0, 0 }, "canonical collector identity")
    lu.assertNil(next(f.collector.fresh), "canonical empty fresh input")
    lu.assertEquals(#f.tokens, size, "canonical separate saved-token identities")
    for ordinal = 1, size do
        local pattern = (ordinal - 1) % 8 + 1
        local expected, guid = budgetIdentities[pattern], "u22-" .. ordinal
        local character = f.root.characters[guid]
        lu.assertEquals({ character.name, character.realm, character.classToken }, { "Fixture", "Fixture", "MAGE" })
        local active = f.ns.Storage.Active(f.db, guid, expected[1])
        lu.assertNotNil(active, "canonical actual saved generation")
        lu.assertEquals(active.scannedAt, 100, "canonical scan timestamp")
        local name = pattern == 1 and "Inscription" or ("Écriture 静かな手 " .. expected[1])
        lu.assertEquals(active.identity, {
            skillLineID = expected[1],
            parentID = expected[2],
            profession = expected[3],
            expansionID = 11,
            name = name,
        }, "canonical independent profession identity")
        local function field(fieldName)
            local record = active.fields[fieldName]
            lu.assertNotNil(record and record.last, "canonical observation " .. fieldName)
            lu.assertEquals(record.last.observedAt, 100, "canonical observation timestamp " .. fieldName)
            lu.assertEquals(record.attempt.status, "observed", "canonical observed, not unknown " .. fieldName)
            return record.last.value
        end
        lu.assertEquals(field("skill"), { skillLevel = 0, maxSkillLevel = 100, skillModifier = 40 })
        local concentration = field("concentration")
        lu.assertEquals({ concentration.id, concentration.quantity, concentration.maxQuantity }, { 50001, 0, 1000 })
        if pattern == 1 then
            lu.assertEquals(
                { concentration.rechargingCycleDurationMS, concentration.rechargingAmountPerCycle },
                { 1000, 1 }
            )
        else
            lu.assertNil(concentration.rechargingCycleDurationMS, "canonical missing recharge duration is not zero")
            lu.assertNil(concentration.rechargingAmountPerCycle, "canonical missing recharge amount is not zero")
        end
        local moxie = field("moxie")
        lu.assertEquals({ moxie.id, moxie.quantity }, { expected[4], 0 }, "canonical per-profession Moxie")
        lu.assertEquals(field("unspent"), 0)
        lu.assertEquals(field("slots"), { complete = true, indices = { 22, 20, 21 } })
        for n, role in ipairs({ "tool", "accessory1", "accessory2" }) do
            local gear, slot = field(role), 19 + n
            lu.assertEquals(
                { gear.role, gear.slot, gear.itemID, gear.link },
                { role, slot, 90000 + slot, "item:" .. (90000 + slot) .. ":0:0:0" },
                "canonical slot/item/link projection"
            )
            lu.assertTrue(gear.exists and gear.metadataReady, "canonical gear ready")
            lu.assertEquals({ gear.icon, gear.rarity, gear.rank }, { 1234, 3, 5 })
            lu.assertEquals(gear.quality, { quality = 5, iconSmall = "fixture-atlas" })
            lu.assertEquals(gear.stats, { ITEM_MOD_MULTICRAFT_SHORT = 152, ITEM_MOD_RESOURCEFULNESS_SHORT = 12 })
            lu.assertEquals(
                gear.enchant,
                { status = "observed", present = true, id = 7977, category = "Resourcefulness" }
            )
            lu.assertEquals(
                { gear.rarityStatus, gear.rankStatus, gear.statsStatus },
                { "observed", "observed", "observed" },
                "canonical known gear metadata"
            )
            lu.assertEquals(gear.itemExpansion.value, 11)
            if role == "tool" then
                lu.assertEquals(gear.toolStat.value, "Multicraft")
            end
        end
        local index = field("knowledgeIndex")
        lu.assertEquals(#index, 4, "canonical four real-ID aggregates")
        local total = 0
        for _, spec in ipairs(budgetTrees[pattern]) do
            total = total + spec[2]
        end
        for n, spec in ipairs(budgetTrees[pattern]) do
            lu.assertEquals(index[n].id, spec[1], "canonical original tab order")
            local value = field("tree:" .. spec[1])
            lu.assertEquals({ value.id, value.purchased, value.capacity }, spec, "canonical aggregate input")
            lu.assertTrue(
                value.complete and value.paths[1].childrenComplete,
                "canonical saved branch completeness reconstructed by Storage"
            )
            lu.assertEquals(
                { value.paths[1].id, value.paths[1].purchased, value.paths[1].capacity },
                { spec[1] * 10, spec[2], spec[3] },
                "canonical representative saved branch projection"
            )
            lu.assertEquals(value.accountingEvidence.currencyID, expected[5], "canonical trait currency")
            lu.assertEquals(
                { value.accountingEvidence.spent, value.accountingEvidence.totalPurchased },
                { total, total },
                "canonical aggregate accounting input"
            )
        end
    end
    -- Authored GUID order, not copied from the candidate's sort result.
    for slot, ordinal in ipairs(budgetOrder) do
        local row = f.ui.rows[slot]
        local pattern = (ordinal - 1) % 8 + 1
        lu.assertEquals({ row.guid, row.id }, { "u22-" .. ordinal, budgetIdentities[pattern][1] })
        lu.assertEquals({ row.cells[1], row.cells[2], row.cells[4] }, { "Fixture", "Fixture", "0/100" })
        lu.assertEquals(row.cells[3], pattern == 1 and "Inscription" or ("Écriture 静かな手 " .. row.id))
        lu.assertEquals({ row.cells[8], row.cells[9] }, { "Multicraft, Resourcefulness", "Resourcefulness" })
        lu.assertEquals({ row.cells[10], row.cells[11], row.cells[12], row.cells[13] }, { "0/1000", "0", "", "0" })
        lu.assertTrue(type(row.cells[14]) == "string" and #row.cells[14] > 0, "canonical snapshot cell")
        lu.assertEquals(#row.trees, 4)
        for n, spec in ipairs(budgetTrees[pattern]) do
            lu.assertEquals({ row.trees[n].id, row.trees[n].purchased, row.trees[n].capacity }, spec)
        end
    end
    budgetDestination(f, 0, false)
    fixture.Verify(lu, f)
end
local function newCostFixture(workload, mode, size)
    if workload == "legacy-budget" then
        -- Fresh for each auto/manual/decline construction; assert raw inputs before compaction.
        -- Do not retain input references or perform storage/UI/runtime work in this callback.
        local rows, trees, zeros, positives = 0, 0, 0, 0
        local function qualifyInput(ordinal, character, identity, observations)
            lu.assertEquals(ordinal, rows + 1, "canonical raw next ordinal")
            lu.assertTrue(
                type(ordinal) == "number" and ordinal % 1 == 0 and ordinal >= 1 and ordinal <= size,
                "canonical raw ordinal integer/range"
            )
            local pattern = (ordinal - 1) % 8 + 1
            local expected = budgetIdentities[pattern]
            lu.assertEquals(
                character,
                { guid = "u22-" .. ordinal, name = "Fixture", realm = "Fixture", classToken = "MAGE" },
                "canonical raw character identity"
            )
            lu.assertEquals(identity, {
                skillLineID = expected[1],
                parentID = expected[2],
                profession = expected[3],
                expansionID = 11,
                name = pattern == 1 and "Inscription" or ("Écriture 静かな手 " .. expected[1]),
            }, "canonical raw independent profession identity")
            lu.assertEquals(type(observations), "table", "canonical raw observations")
            for _, spec in ipairs(budgetTrees[pattern]) do
                local record = observations["tree:" .. spec[1]]
                lu.assertEquals(type(record), "table", "canonical raw tree observation")
                lu.assertEquals(record.status, "observed", "canonical raw tree observed")
                lu.assertEquals(record.attemptedAt, 100, "canonical raw tree timestamp")
                local value = record.value
                lu.assertEquals(type(value), "table", "canonical raw tree payload")
                lu.assertEquals({ value.id, value.purchased, value.capacity }, spec, "canonical raw aggregate")
                lu.assertEquals(value.complete, true, "canonical raw complete boolean")
                lu.assertEquals(type(value.paths), "table", "canonical raw paths")
                lu.assertEquals(#value.paths, 1, "canonical raw exactly one path")
                local path, pathID = value.paths[1], spec[1] * 10
                lu.assertEquals(type(path), "table", "canonical raw representative path")
                lu.assertEquals(
                    { path.id, path.purchased, path.capacity },
                    { pathID, spec[2], spec[3] },
                    "canonical raw independent path projection"
                )
                lu.assertEquals(path.childrenComplete, true, "canonical raw childrenComplete boolean")
                lu.assertEquals(
                    { path.unlockEntryID, path.spendEntryID },
                    { pathID + 1, pathID + 2 },
                    "canonical raw independent entry IDs"
                )
                lu.assertEquals(type(path.unlock), "table", "canonical raw unlock")
                lu.assertEquals(path.unlock.maxRanks, 1, "canonical raw unlock maximum rank")
                lu.assertEquals(type(path.node), "table", "canonical raw node")
                lu.assertEquals(path.node.ranksPurchased, spec[2] + 1, "canonical raw purchased node rank")
                lu.assertEquals(type(path.node.activeEntry), "table", "canonical raw actual activeEntry")
                if spec[2] == 0 then
                    lu.assertEquals(
                        path.node.activeEntry,
                        { entryID = pathID + 1, rank = 1 },
                        "canonical raw zero selects unlock/rank1"
                    )
                    zeros = zeros + 1
                else
                    lu.assertEquals(
                        path.node.activeEntry,
                        { entryID = pathID + 2, rank = spec[2] },
                        "canonical raw positive selects spend/purchased rank"
                    )
                    positives = positives + 1
                end
                trees = trees + 1
            end
            rows = rows + 1
        end
        local f = fixture.NewLegacyBudget(lu, mode, size, qualifyInput)
        lu.assertEquals(rows, size, "canonical raw all rows qualified")
        lu.assertEquals(trees, 4 * size, "canonical raw all trees qualified")
        lu.assertEquals(zeros, 10 * (size / 8), "canonical raw all zero entries qualified")
        lu.assertEquals(positives, 22 * (size / 8), "canonical raw all positive entries qualified")
        return f
    end
    assert(workload == nil or workload == "rich", "explicit cost workload")
    return fixture.New(lu, mode, nil, size)
end
local function autoReady(mode, size, workload)
    local f = newCostFixture(workload, mode, size)
    lu.assertTrue(f.ui.retained, "post-AUTO initial retained native failure")
    lu.assertEquals(f.jobs, 1, "post-AUTO initial ordinary job")
    if workload == "legacy-budget" then
        budgetDestination(f, 0, true)
    end
    fixture.Frame(f)
    fixture.Settle(lu, f)
    lu.assertTrue(
        f.ui.completed ~= nil
            and not f.ui.retained
            and not f.ui.buildJob
            and not f.ui.publishing
            and f.ui:ActionsReady(),
        "post-AUTO ready physical legacy"
    )
    lu.assertEquals(#f.ui.rows, size, "post-AUTO account size")
    lu.assertEquals(f.ui.viewport.kind, "Frame", "post-AUTO permanent legacy")
    lu.assertEquals(f.jobs, 2, "post-AUTO one actual ordinary recovery job")
    lu.assertEquals(#f.admissions, 1, "post-AUTO one admission")
    lu.assertTrue(
        f.admissions[1].ownerAtEntry and f.admissions[1].result == true,
        "post-AUTO original consumed owner conjunction and successful admission"
    )
    for _, widget in ipairs(f.ui.widgets) do
        lu.assertIs(widget:GetParent(), f.ui.viewport, "post-AUTO migrated physical parent")
    end
    fixture.Verify(lu, f)
    return f
end
-- Test-owned computed scalars ONLY; called after windowOK, never inside a hook.
local function reportWindow(workload, phase, mode, size, destination, result, observer)
    local function scalar(value)
        local kind = type(value)
        if kind == "string" then
            return kind .. ":" .. string.format("%q", value)
        end
        if kind == "number" or kind == "boolean" or kind == "nil" then
            return kind .. ":" .. tostring(value)
        end
        return kind .. ":<non-scalar>" -- Never stringify tables/functions or their metamethods.
    end
    local fields = {
        "E WINDOW workload=" .. scalar(workload),
        "phase=" .. scalar(phase),
        "mode=" .. scalar(mode),
        "rows=" .. scalar(size),
        "destination=" .. scalar(destination),
        "seconds=" .. scalar(result.seconds),
        "resolverFunctions=" .. scalar(observer.functions),
        "resolverSlots=" .. scalar(observer.slots),
        "resolverDepth=" .. scalar(observer.depth),
    }
    local counters = result.constructorOnly and { "setting" }
        or {
            "Render",
            "Check",
            "widget",
            "Clock",
            "Estimate",
            "Token",
            "Copy",
            "Active",
            "Read",
            "Heavy",
            "Build",
            "Sort",
            "Create",
        }
    for _, name in ipairs(counters) do
        fields[#fields + 1] = name .. "=" .. scalar(result.stats[name])
    end
    print(table.concat(fields, " "))
end
local function costCase(workload, mode, size)
    local canonical = workload == "legacy-budget"
    local f = autoReady(mode, size, workload)
    local manual, decline = newCostFixture(workload, mode, size), newCostFixture(workload, "decline", size)
    manual.ui:Refresh()
    fixture.Settle(lu, manual)
    decline.ui:Refresh()
    fixture.Settle(lu, decline)
    local nativeCalls, jobs, admissions = f.nativeCalls, f.jobs, #f.admissions
    local observer = resolve(f.ui.Render) -- ONCE, after startup; E-only whitelist descriptors.
    local function noRetry()
        lu.assertEquals(f.nativeCalls, nativeCalls, "post-AUTO no retired native call")
        lu.assertEquals(f.jobs, jobs, "post-AUTO no duplicate source job")
        lu.assertEquals(#f.admissions, admissions, "post-AUTO no admission retry")
    end
    local function parity(destination, advance)
        lu.assertEquals(f.ui.offset, destination, "post-AUTO independent destination")
        for _, oracle in ipairs({ manual, decline }) do
            if advance ~= false then
                oracle.ui:ScrollTo(destination) -- NEVER inside the actual counter window.
            end
            lu.assertEquals(oracle.ui.offset, destination, "post-AUTO matched oracle destination")
            lu.assertEquals(fixture.Surface(f.ui), fixture.Surface(oracle.ui), "post-AUTO full surface parity")
            lu.assertEquals(
                fixture.Tooltips(lu, f),
                fixture.Tooltips(lu, oracle),
                "post-AUTO all14/eight normalShift parity"
            )
            fixture.Verify(lu, oracle)
        end
        fixture.Verify(lu, f)
        noRetry()
    end
    if canonical then
        for _, own in ipairs({ f, manual, decline }) do
            qualifyLegacy(own, size)
        end
        for _, other in ipairs({ manual, decline }) do
            lu.assertNotIs(f.ns, other.ns, "canonical independent module namespace")
            lu.assertNotIs(f.db, other.db, "canonical independent storage handle")
            lu.assertNotIs(f.root, other.root, "canonical independent saved root")
            lu.assertNotIs(f.ui.options, other.ui.options, "canonical independent options")
            lu.assertNotIs(f.ui.widgets[1], other.ui.widgets[1], "canonical independent physical widgets")
        end
        lu.assertNotIs(manual.ns, decline.ns, "canonical oracles independent of each other")
        parity(0, false) -- Legacy initial hover/parity at 0, no ScrollTo warmup.
    end
    local first = focus(f, observer, function()
        f.ui:ScrollTo(3)
    end)
    windowOK(first)
    reportWindow(workload, "first-calls", mode, size, 3, first, observer)
    bounds(first.stats)
    flat(ledgerAt(observer))
    if canonical then
        -- Consecutive measured 3 -> 0: no hover, tooltip or oracle paint between windows.
        budgetDestination(f, 3, false)
        fixture.Verify(lu, f)
        noRetry()
    else
        parity(3)
    end
    local second = focus(f, observer, function()
        f.ui:ScrollTo(0)
    end, true)
    windowOK(second)
    reportWindow(workload, "return-construction", mode, size, 0, second, observer)
    if canonical then
        constructorBound(second.stats.setting)
    else
        constructorEvidence(second.stats.setting) -- Informational, NOT <=200 certification.
    end
    flat(ledgerAt(observer))
    if canonical then
        budgetDestination(f, 0, false)
        fixture.Verify(lu, f)
        noRetry()
        -- Only now give both independent oracles the SAME 3 -> 0 movement history.
        manual.ui:ScrollTo(3)
        decline.ui:ScrollTo(3)
    end
    parity(0)
    for _, own in ipairs({ f, manual, decline }) do
        fixture.Idle(lu, own)
    end
    lu.assertEquals(f.nativeCalls, nativeCalls, "post-AUTO idle no native retry")
    print(
        string.format(
            "E COST workload=%s phase=complete mode=%s rows=%d constructorPolicy=%s "
                .. "Render=%d Check=%d widget=%d Clock=%d Estimate=%d Token=%d Copy=%d "
                .. "Active=%d Read=%d Heavy=%d Build=%d Sort=%d Create=%d settingReturn=%d "
                .. "firstSeconds=%.6f secondSeconds=%.6f",
            workload,
            mode,
            size,
            canonical and "<=200" or "informational-no-ceiling",
            first.stats.Render,
            first.stats.Check,
            first.stats.widget,
            first.stats.Clock,
            first.stats.Estimate,
            first.stats.Token,
            first.stats.Copy,
            first.stats.Active,
            first.stats.Read,
            first.stats.Heavy,
            first.stats.Build,
            first.stats.Sort,
            first.stats.Create,
            second.stats.setting,
            first.seconds,
            second.seconds
        )
    )
end
for _, size in ipairs(sizes) do
    for _, mode in ipairs(failures) do
        local n, failure = size, mode
        budgets["testLegacyBudget_" .. failure .. "_" .. n] = function()
            costCase("legacy-budget", failure, n)
        end
        richPostAuto["testRichPostAuto_" .. failure .. "_" .. n] = function()
            costCase("rich", failure, n)
        end
    end
end

local function restoration(kind)
    for _, inherited in ipairs({ false, true }) do
        local f = autoReady("throw", 48) -- All startup/descriptor work BEFORE inherited test hook.
        local observer = resolve(f.ui.Render)
        local outerHook, outerMask, outerCount = debug.gethook()
        local benignCalls = 0
        local function benign()
            benignCalls = benignCalls + 1
        end
        local result
        local ok, why = pcall(function()
            if inherited then
                debug.sethook(benign, "c", 0)
            end
            result = focus(f, observer, function()
                f.ui:ScrollTo(3)
                if kind == "throw" then
                    error("Q2 controlled body throw")
                end
                if kind == "assertion" then
                    lu.assertTrue(false, "Q2 controlled failed assertion")
                end
            end)
        end)
        -- Restore the OUTER hook too, before every assertion/report, even if focus itself errored.
        if outerHook then
            debug.sethook(outerHook, outerMask, outerCount)
        else
            debug.sethook()
        end
        local h, m, c = debug.gethook()
        lu.assertTrue(rawequal(h, outerHook) and m == outerMask and c == outerCount, "outer exact hook restoration")
        lu.assertTrue(ok, "restoration setup: " .. tostring(why))
        lu.assertTrue(result.restored, "inherited exact hook restoration")
        lu.assertEquals(result.ok, kind == "return", "controlled body outcome")
        if kind ~= "return" then
            lu.assertEquals(type(result.why), "string", "controlled error type")
            local marker = kind == "throw" and "Q2 controlled body throw" or "Q2 controlled failed assertion"
            lu.assertNotNil(result.why:find(marker, 1, true), "controlled error marker")
            if kind == "assertion" then
                lu.assertNotNil(result.why:find(lu.FAILURE_PREFIX, 1, true), "assertion not setup/runtime failure")
            end
        end
        if inherited then
            lu.assertTrue(benignCalls > 0, "bounded inherited benign hook reached")
        end
        lu.assertEquals(f.ui.offset, 3, "restoration test real post-recovery move")
        fixture.Verify(lu, f)
    end
end
for _, kind in ipairs({ "return", "throw", "assertion" }) do
    local outcome = kind
    safety["testObserverRestores_" .. outcome] = function()
        restoration(outcome)
    end
end
function safety:testInvalidLedgerEvidenceHitsOrdinaryAssertionsAndRestores()
    local helper = assert(loadfile("tests/fixtures/cooking_enchant.lua"))()
    local ledger = {
        valid = true,
        widgets = 1,
        entries = 1,
        settings = { [{}] = { SetText = { method = "SetText", fn = function() end, n = 1, "text" } } },
    }
    for index, fault in ipairs({
        { "valid", false, "valid flat ledger" },
        { "seen", {}, "flat ledger has no seen" },
        { "widgets", 2, "flat widget count agreement" },
        { "entries", 2, "flat entry count agreement" },
        { "widgets", 2049, "flat ledger size bounds" },
        { "entries", 4097, "flat ledger size bounds" },
    }) do
        helper.Kill(lu, "EL01." .. index, ledger, fault[1], fault[2], function()
            flat(ledger)
        end, fault[3])
    end
    local values = select(2, next(ledger.settings))
    helper.Kill(lu, "EL02", values, "SetText", { method = "SetText", fn = false, n = 1, "text" }, function()
        flat(ledger)
    end, "flat primitive immutable tuple")
    helper.Kill(lu, "EL03", values.SetText, 1, {}, function()
        flat(ledger)
    end, "flat primitive immutable tuple")
end
function safety:testInvalidCounterEvidenceHitsOrdinaryAssertionsAndRestores()
    local helper = assert(loadfile("tests/fixtures/cooking_enchant.lua"))()
    local stats = {
        Render = 1,
        Check = 0,
        widget = 0,
        Clock = 1,
        Estimate = 0,
        Active = 0,
        Read = 0,
        Heavy = 0,
        Build = 0,
        Sort = 0,
        Create = 0,
    }
    helper.Kill(lu, "EC00", stats, "Check", nil, function()
        bounds(stats)
    end, "post-AUTO counter evidence")
    for _, fault in ipairs({
        { "Render", 0, "post-AUTO actual paints" },
        { "Check", 25, "post-AUTO root certification budget" },
        { "widget", 701, "post-AUTO widget budget" },
        { "Clock", 2, "post-AUTO one clock" },
        { "Estimate", 13, "post-AUTO bounded estimates" },
    }) do
        helper.Kill(lu, "EC01." .. fault[1], stats, fault[1], fault[2], function()
            bounds(stats)
        end, fault[3])
    end
    for _, name in ipairs({ "Active", "Read", "Heavy", "Build", "Sort", "Create" }) do
        helper.Kill(lu, "EC02." .. name, stats, name, 1, function()
            bounds(stats)
        end, "post-AUTO no " .. name)
    end
    local evidence = { setting = 0 }
    helper.Kill(lu, "EC03", evidence, "setting", 201, function()
        constructorBound(evidence.setting)
    end, "post-AUTO setting constructor budget")
end

return {
    TestStartupRichMatrices = rich,
    TestStartupRichPostAuto = richPostAuto,
    TestStartupLegacyBudgets = budgets,
    TestStartupObserverSafety = safety,
}
