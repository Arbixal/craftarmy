-- Synthetic contracts only; actual Collector -> Storage -> ViewModel -> Dashboard code.
local lu = ...
local F = assert(loadfile("tests/fixtures/cooking_enchant.lua"))()
local T, Sensitivity = {}, {}
local schemas = { 1, 2 }
local unknownModes = {
    "unknown-existence",
    "loading",
    "missing-link",
    "missing-id",
    "cache-error",
    "item-error",
    "missing-cache-api",
    "stats-error",
    "conflict",
    "malformed-enchant",
    "missing-enchant-field",
    "missing-slots",
    "missing-tool",
}
local changedModes = {
    "new-loading",
    "new-conflict",
    "missing-link",
    "unknown-existence",
    "missing-slots",
    "missing-tool",
}

local function make(schema, spec, link, ns, expectedNeutral)
    local f = F.Pipeline(schema, spec, link, ns, expectedNeutral)
    for _, name in ipairs({ "SelfTests", "Commands", "KnowledgeCheck", "Details" }) do
        lu.assertNil(f.ns[name], "minimal pipeline excludes " .. name)
    end
    return f
end
local function scan(f)
    lu.assertTrue(f.collector:Scan(), "scan setup: " .. tostring(f.collector.reason))
end
local function active(f)
    return f.ns.Storage.Active(f.db, f.char.guid, f.identity.skillLineID)
end
local function rows(f, fresh, options, db)
    db = db or f.db
    if f.ns.Storage.IsHandle(db) then
        return F.Drain(lu, f.ns.ViewModel.NewBuildJob(db, fresh or {}, options or {}, 200)).rows
    end
    return f.ns.ViewModel.Build(db, fresh or {}, options or {}, 200)
end
local function missing(f, fresh, wanted, confirmed, db)
    local row = rows(f, fresh, nil, db)[1]
    lu.assertNotNil(row, "actual view row")
    lu.assertEquals(row.enchantMissing == true, wanted, "Missing enchant value")
    lu.assertEquals(row.enchantAttention == true, wanted, "Missing enchant attention")
    lu.assertEquals(#rows(f, fresh, { attention = "Missing enchant" }, db), wanted and 1 or 0, "Missing enchant filter")
    local count = 0
    for _, warning in ipairs(row.warnings) do
        if warning.category == "Missing enchant" then
            count = count + 1
            lu.assertEquals(warning.fresh, confirmed, "Missing enchant freshness")
            lu.assertEquals(
                warning.label,
                confirmed and "confirmed Missing enchant" or "last observed Missing enchant",
                "Missing enchant label"
            )
        end
    end
    lu.assertEquals(count, wanted and 1 or 0, "Missing enchant warning count")
    return row
end
local function reopen(f, wanted)
    local verify = F.Unchanged(lu, f.saved, "reopen no-write")
    local db = F.Drain(lu, f.ns.Storage.NewOpenJob(f.saved)).result
    missing(f, nil, wanted, false, db)
    verify()
    return db
end
local function archive(f)
    lu.assertTrue(f.ns.Storage.Archive(f.db, f.char.guid, f.identity.skillLineID, 200, "synthetic archive"))
    local verify = F.Unchanged(lu, f.saved, "archive read no-write")
    local row = rows(f, {}, { archived = true })[1]
    lu.assertTrue(row.archived, "archive flag")
    lu.assertEquals(#row.warnings, 0, "archive warnings suppressed")
    lu.assertFalse(row.enchantAttention == true, "archive attention suppressed")
    lu.assertEquals(#rows(f, {}, { archived = true, attention = "Missing enchant" }), 0, "archive filter suppressed")
    verify()
end

local function absentCase(schema, link, ns)
    local f = make(schema, "cooking", link, ns)
    scan(f)
    local enchant = active(f).fields.tool.last.value.enchant
    lu.assertEquals(enchant.present, false, "stored absent presence")
    lu.assertEquals(enchant.id, 0, "stored absent ID")
    missing(f, f.collector.fresh, true, true)
end
local positiveNeutral = "item:123:0:0:0:0:0:0:0:0:0:0:2:42:43"
local function hasQuery(queries, wanted)
    for _, query in ipairs(queries) do
        if query == wanted then
            return true
        end
    end
    return false
end
local function positiveCase(schema, id, ns, observe)
    local link = "item:123:" .. id .. ":0:0:0:0:0:0:0:0:0:2:42:43"
    local f = make(schema, "cooking", link, ns, positiveNeutral)
    if observe then
        observe(f)
    end
    scan(f)
    local row = missing(f, f.collector.fresh, false)
    local value = active(f).fields.tool.last.value
    lu.assertEquals(value.enchant.present, true, "stored positive presence")
    lu.assertEquals(value.enchant.id, id, "stored positive ID")
    lu.assertEquals(value.enchant.category, ({ [8005] = "Multicraft", [7977] = "Resourcefulness" })[id])
    lu.assertTrue(row.gear.tool.enchanted, "positive badge")
    lu.assertNil(row.gear.tool.toolLetter, "no guessed Cooking letter")
    lu.assertNil(value.toolStat, "no guessed single intrinsic category")
    lu.assertEquals(value.stats.ITEM_MOD_MULTICRAFT_SHORT, 8, "raw total independent of neutral query")
    lu.assertEquals(value.stats.ITEM_MOD_RESOURCEFULNESS_SHORT, 11)
    lu.assertEquals(f.ns.Collectors.ToolStatLink(f.state.link), positiveNeutral, "exact neutral payload")
    lu.assertTrue(hasQuery(f.state.queries, positiveNeutral), "exact neutral query reached API")
    reopen(f, false)
end
local function unknownCase(schema, mode, ns)
    local f = make(schema, nil, nil, ns)
    F.Unavailable(f, mode)
    scan(f)
    local row = missing(f, f.collector.fresh, false)
    lu.assertFalse(row.gear.tool.enchanted == true, "unknown is not enchanted")
    if mode == "conflict" then
        local enchant = active(f).fields.tool.last.value.enchant
        lu.assertEquals(enchant.status, "unknown")
        lu.assertNil(enchant.present)
        lu.assertEquals(enchant.reason, "link/typed-line conflict")
    elseif mode == "missing-tool" then
        lu.assertTrue(row.gear.tool.empty, "confirmed Tool empty")
    end
    reopen(f, false)
end
local function historyCase(schema, id, mode, ns)
    local f = make(schema, "cooking", "item:123:" .. id .. ":0:0", ns)
    scan(f)
    missing(f, f.collector.fresh, id == 0, id == 0 and true or nil)
    f.state.at = 200
    F.Unavailable(f, mode)
    scan(f)
    local row = missing(f, f.collector.fresh, id == 0, false)
    local tool = active(f).fields.tool
    lu.assertEquals(tool.last.observedAt, 100, "no borrowed successful timestamp")
    lu.assertEquals(tool.last.value.enchant.id, id)
    lu.assertEquals(tool.last.value.enchant.present, id > 0)
    lu.assertFalse(row.gear.tool.state.fresh, "history not fresh")
    lu.assertTrue(row.gear.tool.state.stale, "history stale")
    reopen(f, id == 0)
end
local function changedCase(schema, id, mode, ns)
    local f = make(schema, "cooking", "item:123:" .. id .. ":0:0", ns)
    scan(f)
    f.state.at = 200
    if mode == "new-loading" or mode == "new-conflict" then
        f.state.link, f.state.itemID = "item:124:0:0:0", 124
        f.state.neutralLink = "item:124:0:0:0"
        f.state.loading = mode == "new-loading"
        f.state.conflict = mode == "new-conflict"
    else
        F.Unavailable(f, mode)
    end
    scan(f)
    local row = missing(f, f.collector.fresh, false)
    lu.assertFalse(row.gear.tool.enchanted == true, "no borrowed badge")
    if mode == "new-loading" or mode == "new-conflict" then
        lu.assertEquals(row.gear.tool.value.itemID, 124, "known replacement ID")
    end
    reopen(f, false)
end
local function lifecycleCase(schema, ns)
    local f = make(schema, nil, nil, ns)
    scan(f)
    missing(f, f.collector.fresh, true, true)
    local verify = F.Unchanged(lu, f.saved, "cached read no-write")
    missing(f, nil, true, false)
    verify()
    f.db = reopen(f, true)
    f.collector.db = f.db
    archive(f)
    f.state.at, f.state.loading = 300, true
    scan(f)
    missing(f, f.collector.fresh, false)
    f.state.at, f.state.loading = 400, false
    scan(f)
    missing(f, f.collector.fresh, true, true)
    lu.assertEquals(active(f).generation, 2, "fresh generation after relearn")
end
local function transitionsCase(schema, ns)
    local f = make(schema, nil, nil, ns)
    for n, field in ipairs({ "0", "8005", "987654", "", "7977", "0" }) do
        f.state.at, f.state.link = n * 100, "item:123:" .. field .. ":0:0"
        scan(f)
        local tool = active(f).fields.tool.last
        lu.assertEquals(tool.observedAt, f.state.at, "successful transition timestamp")
        lu.assertEquals(tool.value.link, f.state.link, "successful transition link")
        local absent = field == "0" or field == ""
        lu.assertEquals(tool.value.enchant.present, not absent, "successful transition presence")
        local row = missing(f, f.collector.fresh, absent, absent and true or nil)
        lu.assertEquals(row.gear.tool.enchanted, not absent, "successful transition badge")
    end
    reopen(f, true)
end
local function emptySlotCase(schema, slot)
    local f = make(schema, "cooking", "item:123:8005:0:0")
    f.state.emptySlot = slot
    scan(f)
    local row = missing(f, f.collector.fresh, false)
    lu.assertEquals(row.gear.tool.empty == true, slot == 26)
    lu.assertEquals(row.gear.accessory1.empty == true, slot == 27)
    lu.assertEquals(row.gear.tool.enchanted == true, slot ~= 26)
    lu.assertTrue(row.gear.accessory2.notApplicable)
    reopen(f, false)
end
local function fishingCase(schema, mode, ns)
    local link = mode == "positive" and "item:123:8005:0:0" or mode == "empty" and "item:123::0:0" or nil
    local f = make(schema, "fishing", link, ns)
    F.Unavailable(f, mode)
    scan(f)
    local row = missing(f, f.collector.fresh, false)
    lu.assertEquals(
        f.ns.Data.Capabilities(f.identity).enchantAttentionMode,
        "pending",
        "Fishing pending not ineligible"
    )
    for _, slot in ipairs(f.state.reads) do
        lu.assertEquals(slot, 28, "Fishing rod only, never29/30/Head")
    end
    lu.assertTrue(row.gear.accessory1.notApplicable)
    lu.assertTrue(row.gear.accessory2.notApplicable)
    if mode == "zero" or mode == "empty" then
        lu.assertEquals(active(f).fields.tool.last.value.enchant.present, false)
    elseif mode == "positive" then
        lu.assertTrue(row.gear.tool.enchanted)
        lu.assertEquals(row.gear.tool.toolLetter, "P")
    end
    reopen(f, false)
    archive(f)
end
local function secondaryCase(schema, spec, invalid, ns, observe)
    local f = make(schema, spec, nil, ns)
    if observe then
        observe(f)
    end
    scan(f)
    local row, g, V = rows(f, f.collector.fresh)[1], active(f), f.ns.ViewModel
    local seen = {}
    for _, slot in ipairs(f.state.reads) do
        seen[slot] = true
        lu.assertTrue(slot == (spec == "cooking" and 26 or 28) or spec == "cooking" and slot == 27)
    end
    lu.assertTrue(seen[spec == "cooking" and 26 or 28])
    if spec == "cooking" then
        lu.assertTrue(seen[27])
        lu.assertEquals(g.fields.accessory1.last.value.slot, 27)
    end
    lu.assertEquals(g.fields.tool.last.value.slot, spec == "cooking" and 26 or 28)
    lu.assertTrue(row.gear.accessory2.notApplicable)
    lu.assertEquals(g.fields.accessory2.attempt.status, "not_applicable")
    for _, column in ipairs({ V.index.Moxie, V.index.Concentration, V.index.Knowledge, V.index.Unspent }) do
        lu.assertEquals(row.cells[column], "—")
        lu.assertNil(row.sortValues[column])
    end
    lu.assertEquals(f.state.currencyReads, 0, "secondary no currency acquisition")
    lu.assertEquals(#rows(f, f.collector.fresh, { attention = "Moxie" }), 0)
    lu.assertEquals(#rows(f, f.collector.fresh, { attention = "Progression" }), 1)
    lu.assertEquals(g.fields.skill.last.value.skillLevel, 1)
    lu.assertEquals(g.fields.skill.last.value.maxSkillLevel, 100)
    if invalid then
        local verify = F.Unchanged(lu, { f.saved, f.collector.fresh }, "invalid cap atomic no-write")
        f.state.at, f.state.invalidCap = 200, true
        lu.assertFalse(f.collector:Scan(), "invalid secondary cap rejected")
        verify()
    end
end
local function uiCase(schema, mode, ns, observe)
    ns = ns or F.PipelineNamespace(true)
    local spec = mode == "fishing" and "fishing" or "cooking"
    local f = make(schema, spec, mode == "positive" and "item:123:8005:0:0" or nil, ns)
    if observe then
        observe(f)
    end
    if mode == "unknown" then
        f.state.loading = true
    end
    scan(f)
    if mode == "history" then
        f.state.at, f.state.loading = 200, true
        scan(f)
    elseif mode == "archive" then
        archive(f)
    end
    F.Widgets(lu, f.env)
    local attempts = 0
    for _, key in ipairs({ "Scan", "Request", "Context" }) do
        f.collector[key] = function()
            attempts = attempts + 1
            error("UI acquisition forbidden")
        end
    end
    local verify = F.Unchanged(lu, { f.saved, f.collector.fresh }, "UI saved/session no-write")
    local S, V, st = ns.Storage, ns.ViewModel, f.state
    local token = S.Token(f.db, f.char.guid, f.identity.skillLineID)
    local queries, reads, currencies = #st.queries, #st.reads, st.currencyReads
    local ui = ns.Dashboard.New(f.env, f.collector)
    ui.options.archived = mode == "archive"
    ui:Toggle()
    F.Settle(lu, ui)
    lu.assertEquals(#ui.rows, 1)
    local row, cell = ui.widgets[1].row, ui.widgets[1].cells[V.index.Tool]
    local rowFrozen = F.Unchanged(lu, ui.rows, "UI row no-write")
    if mode ~= "unknown" then
        lu.assertNil(cell.label:GetText(), "icon-only native blank label")
    end
    lu.assertEquals(cell.statLetter.shown, spec == "fishing", "UI no guessed Cooking letter")
    lu.assertEquals(cell.enchantBadge.shown, mode == "positive", "UI positive badge only")
    local tip = f.env.GameTooltip
    f.env.IsShiftKeyDown = function()
        return false
    end
    cell.scripts.OnEnter(cell)
    if row.gear.tool.link then
        lu.assertEquals(tip.link, row.gear.tool.link)
        lu.assertEquals(
            tip.lines,
            { "Synthetic native item", "Synthetic third-party line" },
            "native normal hover preserved"
        )
    else
        lu.assertStrContains(table.concat(tip.lines), "unavailable", "unknown safety cue")
    end
    f.env.IsShiftKeyDown = function()
        return true
    end
    cell.scripts.OnEnter(cell)
    local text = table.concat(tip.lines, "\n")
    if mode == "absence" then
        lu.assertStrContains(text, "confirmed Missing enchant")
    elseif mode == "history" then
        lu.assertStrContains(text, "last observed Missing enchant")
        lu.assertStrContains(text, "Missing enchant")
        lu.assertNil(text:find("confirmed Missing enchant", 1, true), "no fresh history relabel")
    else
        lu.assertNil(text:find("Missing enchant", 1, true), "no false Shift warning")
    end
    if mode == "positive" then
        lu.assertStrContains(text, "Multicraft")
        lu.assertStrContains(text, "amount/rank unknown")
    end
    cell.scripts.OnLeave(cell)
    lu.assertFalse(tip.shown)
    lu.assertTrue(ui:Render())
    rowFrozen()
    ui.options.attention = "Missing enchant"
    ui:Refresh()
    F.Settle(lu, ui)
    lu.assertEquals(#ui.rows, (mode == "absence" or mode == "history") and 1 or 0)
    ui.options.attention = "Progression"
    ui:Refresh()
    F.Settle(lu, ui)
    lu.assertEquals(#ui.rows, mode == "archive" and 0 or 1)
    ui.options.attention, ui.options.sortColumn = "All", V.index.Enchant
    ui:Refresh()
    F.Settle(lu, ui)
    lu.assertEquals(#ui.rows, 1)
    ui:ScrollTo(0)
    ui:Render()
    verify()
    rowFrozen()
    lu.assertIs(S.Token(f.db, f.char.guid, f.identity.skillLineID), token, "UI Storage token unchanged")
    lu.assertEquals(attempts, 0, "UI no acquisition")
    lu.assertEquals(#st.queries, queries, "UI no stat reads")
    lu.assertEquals(#st.reads, reads, "UI no slot reads")
    lu.assertEquals(st.currencyReads, currencies, "UI no currency reads")
end

function T:testCookingAbsentEnchantIsFreshAndFilterable()
    for _, schema in ipairs(schemas) do
        for _, link in ipairs({ "item:123:0:0:0", "item:123::0:0" }) do
            absentCase(schema, link)
        end
    end
end
function T:testCookingPositiveEnchantsAndNeutralStatsRemainIndependent()
    for _, schema in ipairs(schemas) do
        for _, id in ipairs({ 8005, 7977, 987654 }) do
            positiveCase(schema, id)
        end
    end
end
function T:testUnknownFailureConflictAndEmptyToolNeverWarnMissing()
    for _, schema in ipairs(schemas) do
        for _, mode in ipairs(unknownModes) do
            unknownCase(schema, mode)
        end
    end
end
function T:testSameInstanceFailuresRetainOnlyHistoricalEnchant()
    for _, schema in ipairs(schemas) do
        for _, id in ipairs({ 0, 8005, 987654 }) do
            for _, mode in ipairs({ "loading", "stats-error", "cache-error" }) do
                historyCase(schema, id, mode)
            end
        end
    end
end
function T:testChangedOrUnidentifiableInstancesCannotBorrowEnchant()
    for _, schema in ipairs(schemas) do
        for _, id in ipairs({ 0, 8005 }) do
            for _, mode in ipairs(changedModes) do
                changedCase(schema, id, mode)
            end
        end
    end
end
function T:testReloadArchiveAndRelearnDoNotPromoteAbsence()
    for _, schema in ipairs(schemas) do
        lifecycleCase(schema)
    end
end
function T:testSuccessfulEnchantTransitionsReplaceObservationAndTime()
    for _, schema in ipairs(schemas) do
        transitionsCase(schema)
    end
end
function T:testToolAndAccessoryAbsenceAreIndependent()
    for _, schema in ipairs(schemas) do
        for _, slot in ipairs({ 26, 27 }) do
            emptySlotCase(schema, slot)
        end
    end
end
function T:testFishingPendingNeverWarnsAndReadsRodOnly()
    for _, schema in ipairs(schemas) do
        for _, mode in ipairs({ "zero", "empty", "positive", "loading", "conflict", "missing-tool" }) do
            fishingCase(schema, mode)
        end
    end
end
function T:testSecondarySlotsNAsAndBelowCapProgressionStayHonest()
    for _, schema in ipairs(schemas) do
        for _, spec in ipairs({ "cooking", "fishing" }) do
            secondaryCase(schema, spec, false)
        end
    end
end
function T:testInvalidSecondarySkillCapRejectsWithoutWrites()
    for _, schema in ipairs(schemas) do
        for _, spec in ipairs({ "cooking", "fishing" }) do
            secondaryCase(schema, spec, true)
        end
    end
end
function T:testDashboardBadgesHoversFiltersAndReadsAreObservationOnly()
    for _, schema in ipairs(schemas) do
        for _, mode in ipairs({ "absence", "positive", "unknown", "history", "archive", "fishing" }) do
            uiCase(schema, mode)
        end
    end
end

function Sensitivity:testPipelineAndReadOnlyFaultsAreRejected()
    local first, second = F.PipelineNamespace(false), F.PipelineNamespace(false)
    lu.assertNotIs(first.Storage, second.Storage, "fresh Storage module tables")
    local handle = first.Storage.New()
    lu.assertTrue(first.Storage.IsHandle(handle))
    lu.assertFalse(second.Storage.IsHandle(handle), "compiled chunks retain no private handle state")
    for _, schema in ipairs(schemas) do
        local ns = F.PipelineNamespace(false)
        local real = ns.Collectors.Resolve
        local parser, queryFixture = ns.Collectors.ToolStatLink, nil
        local malformed = positiveNeutral .. ":999"
        local queryReplacement = function(env, path)
            local fn = real(env, path)
            if path == "C_Item.GetItemStats" and type(fn) == "function" then
                return function(input)
                    return fn(input == positiveNeutral and malformed or input)
                end
            end
            return fn
        end
        local queryBody = function()
            positiveCase(schema, 8005, ns, function(f)
                queryFixture = f
            end)
        end
        local queryCleanup = function()
            lu.assertIs(ns.Collectors.ToolStatLink, parser, "M2 actual parser binding unchanged")
            lu.assertEquals(parser(queryFixture.state.link), positiveNeutral, "M2 parser remains correct")
            lu.assertTrue(hasQuery(queryFixture.state.queries, malformed), "M2 malformed query reached actual API")
            lu.assertFalse(hasQuery(queryFixture.state.queries, positiveNeutral), "M2 no exact neutral query")
            lu.assertNil(queryFixture.env.C_Item.GetItemStats(malformed), "M2 unknown query has no neutral response")
            print("M2 API witness schema" .. schema .. ": exact malformed query logged; real parser unchanged")
        end
        local queryId, queryMarker = "M2:query:schema" .. schema, "exact neutral query reached API"
        F.Kill(lu, queryId, ns.Collectors, "Resolve", queryReplacement, queryBody, queryMarker, queryCleanup)
        for _, spec in ipairs({ "cooking", "fishing" }) do
            ns = F.PipelineNamespace(false)
            real = ns.Collectors.New
            local policy, currencyFixture, undo = ns.Data.Capabilities, nil, {}
            local currencyReplacement = function(env, db)
                local collector = real(env, db)
                local context = collector.Context
                collector.Context = function(view, ...)
                    local ctx, why = context(view, ...)
                    if ctx then
                        ctx.capabilities = F.Copy(ctx.capabilities)
                        ctx.capabilities.concentration = true
                    end
                    return ctx, why
                end
                undo[#undo + 1] = function()
                    collector.Context = context
                    lu.assertIs(collector.Context, context, "M3 Context binding restored")
                end
                return collector
            end
            local currencyBody = function()
                secondaryCase(schema, spec, false, ns, function(f)
                    currencyFixture = f
                end)
            end
            local currencyCleanup = function()
                for n = #undo, 1, -1 do
                    undo[n]()
                end
                lu.assertIs(ns.Data.Capabilities, policy, "M3 display policy unchanged")
                lu.assertTrue(currencyFixture.state.concentrationIDReads > 0, "M3 valid mapping was read")
                lu.assertTrue(
                    hasQuery(currencyFixture.state.concentrationSkillLines, currencyFixture.identity.skillLineID),
                    "M3 exact secondary mapping input"
                )
                lu.assertTrue(hasQuery(currencyFixture.state.currencyQueries, 777), "M3 currency777 acquired")
                local observed = active(currencyFixture).fields.concentration.last.value
                lu.assertEquals(observed.id, 777, "M3 valid stored concentration ID")
                lu.assertEquals(observed.quantity, 500, "M3 valid stored concentration quantity")
                local V = ns.ViewModel
                local row = rows(currencyFixture, currencyFixture.collector.fresh)[1]
                lu.assertEquals(row.cells[V.index.Concentration], "—", "M3 display N/A still masks acquisition")
                print("M3 API witness schema" .. schema .. ":" .. spec .. ": currency777 observed despite display N/A")
            end
            local id = "M3:concentration:schema" .. schema .. ":" .. spec
            local marker = "secondary no currency acquisition"
            F.Kill(lu, id, ns.Collectors, "New", currencyReplacement, currencyBody, marker, currencyCleanup)
        end
        ns = F.PipelineNamespace(false)
        real = ns.ViewModel.Field
        F.Kill(lu, "F09:schema" .. schema, ns.ViewModel, "Field", function(g, key, session)
            local value, state = real(g, key, session)
            if key == "tool" and state.stale then
                state.fresh = true
            end
            return value, state
        end, function()
            historyCase(schema, 0, "loading", ns)
        end, "Missing enchant freshness")
        for _, id in ipairs({ 0, 8005 }) do
            ns = F.PipelineNamespace(false)
            real = ns.ViewModel.Tool
            F.Kill(lu, "F10:schema" .. schema .. ":prior" .. id, ns.ViewModel, "Tool", function(value, state)
                local out = real(value, state)
                if value and value.itemID == 124 then
                    if id == 0 then
                        out.enchant = { status = "observed", present = false, id = 0 }
                    else
                        out.enchanted = true
                    end
                end
                return out
            end, function()
                changedCase(schema, id, "new-loading", ns)
            end, id == 0 and "Missing enchant value" or "no borrowed badge")
        end
        ns = F.PipelineNamespace(false)
        real = ns.Storage.Apply
        F.Kill(lu, "F11:schema" .. schema, ns.Storage, "Apply", function(db, char, ident, observations, at, build)
            if at > 100 then
                observations = F.Copy(observations)
                observations.tool = nil
            end
            return real(db, char, ident, observations, at, build)
        end, function()
            transitionsCase(schema, ns)
        end, "successful transition timestamp")
        ns = F.PipelineNamespace(false)
        real = ns.ViewModel.Row
        F.Kill(lu, "F12:schema" .. schema, ns.ViewModel, "Row", function(guid, char, id, g, session, now)
            return real(guid, char, id, g, session, now, false)
        end, function()
            lifecycleCase(schema, ns)
        end, "archive flag")
        ns = F.PipelineNamespace(false)
        real = ns.Data.Capabilities
        F.Kill(lu, "F13:schema" .. schema, ns.Data, "Capabilities", function(ident)
            local cap = real(ident)
            if cap and ident.skillLineID == 2911 then
                cap.enchantAttentionMode = "enabled"
            end
            return cap
        end, function()
            fishingCase(schema, "zero", ns)
        end, "Missing enchant value")
        ns = F.PipelineNamespace(false)
        real = ns.ViewModel.Tool
        F.Kill(lu, "F14:schema" .. schema, ns.ViewModel, "Tool", function(value, state)
            local out = real(value, state)
            out.toolLetter = "M"
            return out
        end, function()
            positiveCase(schema, 8005, ns)
        end, "no guessed Cooking letter")
        ns = F.PipelineNamespace(true)
        real = ns.ViewModel.Tool
        F.Kill(lu, "F15:schema" .. schema, ns.ViewModel, "Tool", function(value, state)
            local out = real(value, state)
            out.tooltip[#out.tooltip + 1] = "confirmed Missing enchant"
            return out
        end, function()
            uiCase(schema, "positive", ns)
        end, "no false Shift warning")
        for _, variant in ipairs({ "saved", "session", "row", "stat", "slot", "currency" }) do
            ns = F.PipelineNamespace(true)
            real = ns.Dashboard.New
            local fixture, undo = nil, {}
            local replacement = function(env, collector)
                local ui = real(env, collector)
                local render = ui.Render
                undo[#undo + 1] = function()
                    ui.Render = render
                    lu.assertIs(ui.Render, render, "instance Render restored")
                end
                ui.Render = function(view, ...)
                    local result = render(view, ...)
                    local target = variant == "saved" and fixture.saved.characters[fixture.char.guid]
                        or variant == "session" and collector.fresh
                        or variant == "row" and view.rows and view.rows[1]
                    if target then
                        -- Keep the saved graph schema-valid: invalid root keys can be
                        -- rejected by Storage before reaching the intended no-write guard.
                        local key = variant == "saved" and "name" or "syntheticWrite"
                        local before = target[key]
                        target[key] = variant == "saved" and (before .. "x") or (before or 0) + 1
                        undo[#undo + 1] = function()
                            target[key] = before
                        end
                    elseif variant == "stat" then
                        env.C_Item.GetItemStats(fixture.state.link)
                    elseif variant == "slot" then
                        env.ItemLocation:CreateFromEquipmentSlot(26)
                    elseif variant == "currency" then
                        env.C_CurrencyInfo.GetCurrencyInfo(777)
                    end
                    return result
                end
                return ui
            end
            local body = function()
                uiCase(schema, "positive", ns, function(f)
                    fixture = f
                end)
            end
            local marker = variant == "row" and "UI row no-write"
                or (variant == "saved" or variant == "session") and "UI saved/session no-write"
                or "UI no " .. variant .. " reads"
            local cleanup = function()
                for n = #undo, 1, -1 do
                    undo[n]()
                end
            end
            local id = "F16:schema" .. schema .. ":" .. variant
            F.Kill(lu, id, ns.Dashboard, "New", replacement, body, marker, cleanup)
        end
    end
end

return { TestCookingEnchantIntegration = T, TestCookingEnchantSensitivity = Sensitivity }
