-- Synthetic public-boundary parity and authored truth, not client/native evidence.
local lu = ...
local Factory = assert(loadfile("tests/fixtures/scroll_performance.lua"))()
local Surface = assert(loadfile("tests/fixtures/viewport_surface.lua"))()
local eq = lu.assertIs
local function check(value, message)
    lu.assertTrue(not not value, message)
end
local F = Factory.Bind({ check = check, eq = eq })
local T = {}
local parts = {
    "label",
    "fill",
    "bar",
    "estimate",
    "currentDot",
    "itemBorder",
    "itemIcon",
    "qualityIcon",
    "qualityDigit",
    "qualityFrame",
    "statLetter",
    "statBacking",
    "enchantBadge",
}
local function copy(value)
    if type(value) ~= "table" then
        return value
    end
    local result = {}
    for key, child in pairs(value) do
        result[key] = copy(child)
    end
    return result
end
local function equivalent(a, b, marker)
    Surface.Equivalent(a, b, eq, check, marker)
end
-- The shared projection intentionally has a selected style vocabulary. Supplement
-- it locally with EVERY old style key, detached even for hidden original parts.
local function surface(ui)
    local result = { shared = Surface.Surface(ui), styles = {} }
    for i, widget in ipairs(ui.widgets) do
        local row = { key = widget.row and widget.row.key, shown = widget.shown, cells = {}, bars = {} }
        result.styles[i] = row
        for n, cell in ipairs(widget.cells) do
            local styles = {}
            row.cells[n] = styles
            for _, part in ipairs(parts) do
                if cell[part] then
                    styles[part] = copy(cell[part].style)
                end
            end
        end
        for n, bar in ipairs(widget.bars) do
            row.bars[n] = { copy(bar.style), copy(bar.label.style) }
        end
    end
    return result
end
local function scoped(body)
    local restores = {}
    local function replace(object, key, value)
        local own = rawget(object, key)
        restores[#restores + 1] = function()
            object[key] = own
        end
        object[key] = value
    end
    local ok, why = xpcall(function()
        body(replace)
    end, debug.traceback)
    for i = #restores, 1, -1 do
        restores[i]()
    end
    assert(ok, why)
end
local function red(marker, body)
    local ok, why = pcall(body)
    eq(ok, false, "intended assertion RED: " .. marker)
    check(tostring(why):find(marker, 1, true), tostring(why))
end
local function observe(f, body)
    return f.scroll.observe(f.ui, f.env, f.collector, body)
end
local function frame(f)
    f.ui.frame.scripts.OnUpdate(f.ui.frame, 0)
end
local function baseline(f)
    f.ui:Refresh()
    f.settle()
    f.ui:ScrollTo(0)
end
local function bindings(f)
    for i, widget in ipairs(f.ui.widgets) do
        eq(widget.row, f.ui.rows[f.ui.offset + i], "S02 physical row binding")
    end
end
local function hover(f, tool, shift)
    f.env.IsShiftKeyDown = function()
        return shift
    end
    tool.scripts.OnEnter(tool)
    return { lines = copy(f.env.GameTooltip.lines), link = f.env.GameTooltip.link }
end
local function parity(f, fault)
    local ui, V = f.ui, f.ns.ViewModel
    local verify = f.scroll.uiProof(ui, f.collector, f.root)
    local fastStats = observe(f, function()
        ui:ScrollTo(3)
    end)
    f.scroll.assertReadyStats(fastStats, 1)
    bindings(f)
    local fast = surface(ui)
    local tool = ui.widgets[1].cells[V.index.Tool]
    scoped(function(replace)
        local ownShift = rawget(f.env, "IsShiftKeyDown")
        replace(f.env, "IsShiftKeyDown", ownShift)
        local normal, shift = hover(f, tool, false), hover(f, tool, true)
        local stats = observe(f, function()
            check(ui:Render(), "S02 direct render completed")
        end)
        eq(stats.Active, 12, "S02 direct audits")
        eq(stats.Render, 1)
        eq(stats.Clock, 1)
        check(stats.Estimate <= 12, "S02 direct estimates")
        if fault then
            fault(f, tool)
        end
        equivalent(surface(ui), fast, "S02 complete parity")
        equivalent(hover(f, tool, false), normal, "S02 normal hover")
        equivalent(hover(f, tool, true), shift, "S02 Shift hover")
    end)
    bindings(f)
    verify()
end

function T.testRichCompleteSurfaceAndToolHoversAllSixClocks()
    for _, at in ipairs({ 200, 0, 99, 100, 1000000, false }) do
        local f = F.NewRich(48)
        local row = f.ui.rows[4]
        local who = f.root.characters[row.guid]
        check(
            f.ns.Storage.Apply(
                f.collector.db,
                { guid = row.guid, name = who.name, realm = who.realm, classToken = "MAGE" },
                who.professions[row.id].active.identity,
                {},
                201,
                "class truth"
            )
        )
        baseline(f)
        f.state.at = at
        f.env.RAID_CLASS_COLORS = { MAGE = { r = 0.2, g = 0.4, b = 0.9 } }
        f.env.C_ClassColor = {
            GetClassColor = function(token)
                eq(token, "MAGE", "S02 rich authored class token")
                return { r = 0.2, g = 0.4, b = 0.9 }
            end,
        }
        parity(f)
        eq(f.ui.widgets[1].row.guid, row.guid, "S02 authored class row reached")
        equivalent(
            f.ui.widgets[1].cells[f.ns.ViewModel.index.Name].label.style.SetTextColor,
            { 0.2, 0.4, 0.9 },
            "S02 rich authored class color"
        )
    end
end

local na = { [2908] = true, [2911] = true, [2912] = true, [2916] = true, [2917] = true }
local function prepare(f, mode)
    local obs = f.refresh.observation(mode == "zero" and 0 or mode == "full" and 1000 or 500)
    if mode == "unknown" then
        obs = f.ns.Core.Observation("unknown", nil, 201, "private unknown")
    elseif mode == "no-rate" then
        obs.value.rechargingAmountPerCycle = nil
    end
    f.refresh.write(f.collector, "concentration", obs)
    baseline(f)
    if mode == "backward" then
        f.state.at = 99
    end
end
local function modeParity(f, mode)
    local verify = f.scroll.uiProof(f.ui, f.collector, f.root)
    local stats = observe(f, function()
        f.ui:ScrollTo(1)
    end)
    f.scroll.assertReadyStats(stats, 1)
    local fast = surface(f.ui)
    stats = observe(f, function()
        check(f.ui:Render())
    end)
    eq(stats.Active, 12)
    eq(stats.Clock, 1)
    check(stats.Estimate <= 12)
    equivalent(surface(f.ui), fast, "S02 mode parity " .. mode)
    local seen = {}
    for _, widget in ipairs(f.ui.widgets) do
        if na[widget.row.id] then
            seen[widget.row.id] = true
            local cell = widget.cells[f.ns.ViewModel.index.Concentration]
            eq(cell.label.text, "—", "S02 explicit N/A")
            check(not cell.estimate.shown, "S02 N/A no cyan")
        end
    end
    for id in pairs(na) do
        check(seen[id], "S02 N/A ID reached " .. id)
    end
    bindings(f)
    verify()
end
function T.testAllFiveObservedModesAndEveryNAProfession()
    for _, mode in ipairs({ "zero", "full", "unknown", "no-rate", "backward" }) do
        local f = F.NewPlain()
        prepare(f, mode)
        modeParity(f, mode)
    end
end

-- Explicit inputs: 500/1000 at100, ten units per100 seconds. These expectations
-- are authored independently of both render paths and ConcentrationEstimate.
local function truth(f, expected, cyan)
    local V = f.ns.ViewModel
    local found = false
    for _, widget in ipairs(f.ui.widgets) do
        if widget.row.guid == "own" and widget.row.id == 2906 then
            found = true
            local cell = widget.cells[V.index.Concentration]
            eq(cell.label.text, expected, "S02 authored quantity truth")
            eq(cell.estimate.shown, cyan, "S02 authored cyan truth")
            equivalent(
                widget.cells[V.index.Name].label.style.SetTextColor,
                { 0.2, 0.4, 0.9 },
                "S02 authored class color"
            )
        end
    end
    check(found, "S02 truth row reached")
end
local function authored(f)
    check(
        f.ns.Storage.Apply(
            f.collector.db,
            { guid = "own", name = "Fixture", realm = "Fixture", classToken = "MAGE" },
            f.refresh.identity(f.refresh.specs[2]),
            { concentration = f.refresh.observation(500, 100) },
            101,
            "truth"
        )
    )
    f.env.RAID_CLASS_COLORS = { MAGE = { r = 0.2, g = 0.4, b = 0.9 } }
    f.env.C_ClassColor = {
        GetClassColor = function(token)
            eq(token, "MAGE", "S02 authored class token")
            return { r = 0.2, g = 0.4, b = 0.9 }
        end,
    }
    baseline(f)
end
function T.testAuthoredEstimatedObservedUnknownAndClassColorTruth()
    local f = F.NewPlain()
    authored(f)
    for _, input in ipairs({
        { 200, "~510/1000", true },
        { 0, "500/1000", false },
        { 99, "500/1000", false },
        { 100, "500/1000", false },
        { 1000000, "~1000/1000", true },
        { false, "500/1000", false },
    }) do
        f.state.at = input[1]
        f.ui:Render()
        truth(f, input[2], input[3])
    end
    for _, input in ipairs({
        { "zero", "~10/1000", true },
        { "full", "1000/1000", false },
        -- An unsuccessful attempt retains the preceding successful observation.
        { "unknown", "~510/1000", true },
        { "no-rate", "500/1000", false },
        { "backward", "500/1000", false },
    }) do
        local modeFixture = F.NewPlain()
        authored(modeFixture)
        prepare(modeFixture, input[1])
        modeFixture.ui:Render()
        truth(modeFixture, input[2], input[3])
    end
    -- A genuinely never-observed active generation has no successful quantity.
    check(f.ns.Storage.Archive(f.collector.db, "own", 2906, 201, "unknown truth"))
    f.refresh.write(f.collector, "concentration", f.ns.Core.Observation("unknown", nil, 202, "unknown truth"))
    f.state.at = 200
    baseline(f)
    truth(f, "?", false)
    modeParity(f, "never-observed unknown")
    f.ui:ScrollTo(0)
    truth(f, "?", false)
end

local function nested(f, fault)
    local ui, label = f.ui, f.ui.widgets[1].cells[f.ns.ViewModel.index.Skill].label
    local verify = f.scroll.uiProof(ui, f.collector, f.root)
    local reached = false
    scoped(function(replace)
        local render = ui.Render
        replace(ui, "Render", function(self)
            if fault and reached then
                return true
            end
            return render(self)
        end)
        local stats = observe(f, function()
            f.scroll.wheel(ui)
            frame(f)
        end)
        f.scroll.assertReadyStats(stats, 1)
        local setText = label.SetText
        replace(label, "SetText", function(self, ...)
            if not reached then
                reached = true
                if fault then
                    fault()
                end
                ui:Render()
            end
            return setText(self, ...)
        end)
        stats = observe(f, function()
            f.scroll.wheel(ui)
            frame(f)
        end)
        check(reached, "S02 nested boundary reached")
        eq(stats.Render, 2, "S02 nested render count")
        eq(stats.Active, 12, "S02 nested cannot borrow permission")
        check(not ui.retained, "S02 nested paint not retained")
    end)
    verify()
end
function T.testTransparentWrapperAndNestedPublicRenderPermission()
    nested(F.NewRich(48))
end

local function audits(f)
    f.ui:ScrollTo(3)
    f.ui:ScrollTo(0)
    local dot = f.ui.widgets[1].cells[f.ns.ViewModel.index.Name].currentDot
    check(dot.shown)
    local verify = f.refresh.unchanged({ f.root, f.collector.fresh, f.ui.rows })
    local reads = 0
    scoped(function(replace)
        local active = f.ns.Storage.Active
        replace(f.ns.Storage, "Active", function(...)
            reads = reads + 1
            return active(...)
        end)
        f.ui:Refresh()
        eq(reads, 12, "S02 refresh full audit")
        local job = f.ui.buildJob
        check(job and f.ui.retained, "S02 refresh continuity")
        local steps = job.steps
        for _ = 1, 3 do
            f.ui:Refresh()
            eq(f.ui.buildJob, job, "S02 coalesced job")
            eq(job.steps, steps, "S02 coalesced steps")
            eq(reads, 12, "S02 coalesced audits")
            check(dot.shown, "S02 coalesced dot")
        end
        frame(f)
        eq(reads, 12, "S02 pending frame no audit")
    end)
    verify()
    f.settle()
end
function T.testWarmRefreshAuditsAndThreeCoalescedRefreshes()
    audits(F.NewRich(48))
end

local function corruption(f, mode, fault)
    f.ui:ScrollTo(3)
    f.ui:ScrollTo(0)
    local row, S = f.ui.rows[1], f.ns.Storage
    local token = S.Token(f.collector.db, row.guid, row.id)
    local valid, character = S.Active(f.collector.db, row.guid, row.id)
    check(valid and character, "S02 valid pre-corruption source")
    local cached = {}
    for _, widget in ipairs(f.ui.widgets) do
        local r = widget.row
        local record, who = S.Active(f.collector.db, r.guid, r.id)
        cached[r.guid .. ":" .. r.id] = { copy(record), copy(who) }
    end
    local g = f.root.characters[row.guid].professions[row.id].active
    local object, key = g.fields.skill.last.value, "skillLevel"
    if mode == "catalogue" then
        object = nil
        for name, field in pairs(g.fields) do
            if name:match("^tree:") then
                object = f.root.catalogs[field.last.value.catalog].definition.paths[1]
                key = "capacity"
                break
            end
        end
        check(object, "S02 referenced catalogue reached")
    end
    local original = object[key]
    scoped(function(replace)
        replace(object, key, -1)
        eq(S.Token(f.collector.db, row.guid, row.id), token, "S02 unchanged poisoned token")
        local verify = f.refresh.unchanged(f.root)
        local reads, reached = 0, false
        local active = S.Active
        replace(S, "Active", function(...)
            reads = reads + 1
            local result, who = active(...)
            if fault then
                reached = true
                local saved = cached[select(2, ...) .. ":" .. select(3, ...)]
                if saved then
                    return saved[1], saved[2]
                end
            end
            return result, who
        end)
        f.ui:Refresh()
        if fault then
            check(reached, "S02 false acceptance boundary reached")
        end
        check(reads > 0 and reads <= 12, "S02 genuine bounded corruption audit")
        for _, widget in ipairs(f.ui.widgets) do
            if widget.shown then
                check(not widget.cells[f.ns.ViewModel.index.Name].currentDot.shown, "S02 corruption physically demoted")
                check(
                    not widget.cells[f.ns.ViewModel.index.Concentration].estimate.shown,
                    "S02 corruption physically demoted"
                )
            end
        end
        verify()
        eq(S.Token(f.collector.db, row.guid, row.id), token, "S02 poisoned token preserved")
    end)
    eq(object[key], original, "S02 poisoned input restored")
end
function T.testUnchangedTokenRecordAndReferencedCatalogueCorruption()
    for _, mode in ipairs({ "record", "catalogue" }) do
        local f = F.NewRich(48)
        corruption(f, mode)
        baseline(f)
        audits(f)
    end
end

function T.testBehavioralParityAndHoverFaultsRestoreSameFixture()
    local f = F.NewRich(48)
    for _, mode in ipairs({ "style", "normal", "Shift" }) do
        baseline(f)
        parity(f)
        baseline(f)
        local reached = false
        red(mode == "style" and "S02 complete parity" or "S02 " .. mode .. " hover", function()
            scoped(function(replace)
                parity(f, function(_, tool)
                    reached = true
                    if mode == "style" then
                        local label = f.ui.widgets[1].cells[1].label
                        replace(label.style, "SetJustifyH", { "RIGHT", "unexpected" })
                    else
                        local enter = tool.scripts.OnEnter
                        replace(tool.scripts, "OnEnter", function(self)
                            enter(self)
                            if f.env.IsShiftKeyDown() == (mode == "Shift") then
                                f.env.GameTooltip:AddLine("incorrect extra hover line")
                            end
                        end)
                    end
                end)
            end)
        end)
        check(reached, "S02 parity fault reached")
        baseline(f)
        parity(f)
    end
end
function T.testSharedPathWrongEstimateFailsAuthoredTruthAndRestores()
    local f = F.NewPlain()
    authored(f)
    local function worker()
        baseline(f)
        parity(f)
        f.ui:ScrollTo(0)
        truth(f, "~510/1000", true)
    end
    worker()
    local reached = false
    red("S02 authored quantity truth", function()
        scoped(function(replace)
            local estimate = f.ns.ViewModel.ConcentrationEstimate
            replace(f.ns.ViewModel, "ConcentrationEstimate", function(...)
                local result = estimate(...)
                if result then
                    reached = true
                    result.quantity = result.quantity + 1
                end
                return result
            end)
            worker()
        end)
    end)
    check(reached, "S02 shared wrong truth boundary reached")
    worker()
end
function T.testNestedMissingAuditFaultRestoresInheritedBindings()
    local f = F.NewRich(48)
    local label = f.ui.widgets[1].cells[f.ns.ViewModel.index.Skill].label
    local ownRender, ownText = rawget(f.ui, "Render"), rawget(label, "SetText")
    nested(f)
    baseline(f)
    local reached = false
    red("S02 nested cannot borrow permission", function()
        nested(f, function()
            reached = true
            -- A faulty public nested renderer reuses the ready surface rather
            -- than delegating the ordinary, unowned full-audit paint.
        end)
    end)
    check(reached, "S02 missing nested audit reached")
    eq(rawget(f.ui, "Render"), ownRender, "S02 Render raw restoration")
    eq(rawget(label, "SetText"), ownText, "S02 inherited setter raw restoration")
    baseline(f)
    nested(f)
end
function T.testMissingRefreshAuditFaultRestoresAndReuses()
    local f = F.NewRich(48)
    audits(f)
    baseline(f)
    local reached = false
    red("S02 refresh full audit", function()
        scoped(function(replace)
            replace(f.ui, "Refresh", function()
                reached = true
                return true
            end)
            audits(f)
        end)
    end)
    check(reached, "S02 missing refresh reached")
    baseline(f)
    audits(f)
end
function T.testFalseCorruptionAcceptanceFaultsRestoreAndReuse()
    for _, mode in ipairs({ "record", "catalogue" }) do
        local f = F.NewRich(48)
        corruption(f, mode)
        baseline(f)
        red("S02 corruption physically demoted", function()
            corruption(f, mode, true)
        end)
        baseline(f)
        corruption(f, mode)
        baseline(f)
        audits(f)
    end
end

function T.testScopedRestorationAfterPartialSetupBodyAndDelegatedFailures()
    local f = F.NewRich(48)
    local label = f.ui.widgets[1].cells[f.ns.ViewModel.index.Skill].label
    local meta = getmetatable(f.env.UIParent).__index
    local targets = {
        { f.ui, "Render" },
        { label, "SetText" },
        { table, "sort" },
        { meta, "SetText" },
        { f.ns.Storage, "Active" },
        { f.collector, "Now" },
    }
    local original = {}
    for i, target in ipairs(targets) do
        original[i] = { own = rawget(target[1], target[2]), method = target[1][target[2]] }
    end
    local function restored()
        for i, target in ipairs(targets) do
            eq(rawget(target[1], target[2]), original[i].own, "S02 cleanup raw binding")
            eq(target[1][target[2]], original[i].method, "S02 cleanup method")
        end
    end
    for _, mode in ipairs({ "setup", "body", "delegate" }) do
        local reached = false
        local ok, why = pcall(function()
            scoped(function(replace)
                for _, target in ipairs(targets) do
                    local old = target[1][target[2]]
                    replace(target[1], target[2], function(...)
                        if mode == "delegate" and target[1] == label then
                            reached = true
                            error("S02 cleanup delegated failure")
                        end
                        return old(...)
                    end)
                    if mode == "setup" and target[1] == label then
                        reached = true
                        error("S02 cleanup setup failure")
                    end
                end
                if mode == "body" then
                    reached = true
                    error("S02 cleanup body failure")
                end
                label:SetText("delegation")
            end)
        end)
        eq(ok, false)
        check(
            reached and tostring(why):find("S02 cleanup " .. (mode == "delegate" and "delegated" or mode), 1, true),
            "S02 cleanup intended failure reached"
        )
        restored()
        baseline(f)
        parity(f)
        baseline(f)
    end
    -- Omitted raw-presence cleanup is itself observable even when the inherited
    -- method value is unchanged. This is a real own-method shadow, not stats edits.
    scoped(function(replace)
        replace(label, "SetText", label.SetText)
        red("S02 cleanup raw binding", restored)
    end)
    restored()
    parity(f)
end

return { TestScrollSurfaces = T }
