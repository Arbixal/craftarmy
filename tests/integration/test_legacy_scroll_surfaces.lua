local lu = ...
local Factory = assert(loadfile("tests/fixtures/legacy_scroll.lua"))()
local Observer = assert(loadfile("tests/fixtures/legacy_scroll_observer.lua"))()
local eq = lu.assertIs
local function check(value, message)
    lu.assertTrue(not not value, message)
end
local F = Factory.Bind({ eq = eq, check = check })
local T = {}

local function guard(f)
    return F.Unchanged(f.root, f.collector.fresh, f.ui.rows)
end
local function bounds(stats)
    eq(stats.Render, 1, "actual admitted paint")
    check(stats.Check <= 24, "root certification budget")
    check(stats.widget <= 700, "widget budget")
    eq(stats.Clock, 1, "one clock per admitted paint")
    check(stats.Estimate <= 12, "bounded estimates")
    for _, category in ipairs({ "Active", "Read", "Heavy", "Build", "Sort", "Create" }) do
        eq(stats[category], 0, "no " .. category)
    end
end
local function resetTooltip(tip)
    tip:Hide()
    tip:ClearLines()
    tip.link = nil
    tip.style.SetOwner = nil
end
local function bindingOracle(f, previous, transitions)
    for i, widget in ipairs(f.ui.widgets) do
        local row = f.ui.rows[f.ui.offset + i]
        eq(widget.row, row, "destination row binding")
        eq(#widget.cells, 14, "all physical cells")
        eq(#widget.bars, 8, "all physical tree slots")
        for n, bar in ipairs(widget.bars) do
            local tree = row and row.trees[n]
            eq(bar.tree, tree, "destination tree binding")
            eq(bar.shown, tree ~= nil, "hidden/visible tree slot")
            if previous then
                local old = previous[bar]
                if old and old.tree ~= tree then
                    transitions.rebound = transitions.rebound + 1
                    if old.tree and not tree then
                        transitions.toHidden = transitions.toHidden + 1
                    elseif not old.tree and tree then
                        transitions.fromHidden = transitions.fromHidden + 1
                    end
                end
                if not tree then
                    transitions.hidden = transitions.hidden + 1
                end
                previous[bar] = { tree = tree }
            end
        end
    end
end

-- Ordinary worker shared by baseline, stale-binding/content probes and recovery.
local function treeHovers(f)
    bindingOracle(f)
    local out, tip = {}, f.env.GameTooltip
    Factory.Restoring(function(replace)
        for i, widget in ipairs(f.ui.widgets) do
            local row = f.ui.rows[f.ui.offset + i]
            local result = { key = row and row.key, trees = {} }
            out[i] = result
            for n, bar in ipairs(widget.bars) do
                local tree = row and row.trees[n]
                check(
                    type(bar.scripts.OnEnter) == "function" and type(bar.scripts.OnLeave) == "function",
                    "tree handlers"
                )
                local entry = { id = tree and tree.id, name = tree and tree.name }
                result.trees[n] = entry
                for _, shift in ipairs({ false, true }) do
                    replace(f.env, "IsShiftKeyDown", function()
                        return shift
                    end)
                    resetTooltip(tip)
                    bar.scripts.OnEnter(bar)
                    eq(bar.tree, tree, "hover preserves destination tree binding")
                    local expected = {}
                    for _, line in ipairs(tree and (shift and tree.tooltip or tree.summaryTooltip) or {}) do
                        expected[#expected + 1] = f.ns.Dashboard.PlainTooltip(line)
                    end
                    F.Equivalent(tip.lines, expected, "tree hover complete content/provenance")
                    eq(tip.link, nil, "tree cannot inherit item hyperlink")
                    eq(tip.shown, tree ~= nil, "hidden tree cannot expose stale hover")
                    if tree then
                        eq(tip.style.SetOwner[1], bar, "tree tooltip destination owner")
                    else
                        eq(tip.style.SetOwner, nil, "hidden slot cannot acquire tooltip owner")
                    end
                    entry[shift and "shift" or "normal"] = {
                        lines = assert(f.ns.Core.Copy(tip.lines)),
                        shown = tip.shown,
                        link = tip.link,
                    }
                    bar.scripts.OnLeave(bar)
                    check(not tip.shown, "tree leave dismisses hover")
                end
            end
        end
    end)
    return out
end
local function cellHovers(f)
    local out, tip = {}, f.env.GameTooltip
    Factory.Restoring(function(replace)
        for _, shift in ipairs({ false, true }) do
            replace(f.env, "IsShiftKeyDown", function()
                return shift
            end)
            local result = {}
            out[shift and "shift" or "normal"] = result
            for col, cell in ipairs(f.ui.widgets[1].cells) do
                if cell.scripts.OnEnter then
                    resetTooltip(tip)
                    cell.scripts.OnEnter(cell)
                    result[col] = {
                        lines = assert(f.ns.Core.Copy(tip.lines)),
                        link = tip.link,
                        shown = tip.shown,
                    }
                    if cell.scripts.OnLeave then
                        cell.scripts.OnLeave(cell)
                    end
                end
            end
        end
    end)
    return out
end

-- Authored from the fixed Inscription input: nine 30-point branches, zero
-- purchased, observed at 100, native shared-spent evidence 264. Not a captured
-- renderer output or a second call to production formatting.
local inscriptionNormal = {
    "Unknown branch: 0/30",
    "  Unknown branch: 0/30",
    "    Unknown branch: 0/30",
    "    Unknown branch: 0/30",
    "    Unknown branch: 0/30",
    "  Unknown branch: 0/30",
    "    Unknown branch: 0/30",
    "    Unknown branch: 0/30",
    "    Unknown branch: 0/30",
}
local inscriptionShift = {
    "Native fixture 1122",
    "tree:1122: observed; attempted 100; observed 100; snapshot/last observed; Knowledge.Evaluate",
    "Observed tree at 100",
    "Raw diagnostic payload is not retained in compact saved snapshots.",
    "Tree purchased/capacity: 0/270",
    "Native rank points / shared-spent reconciled; NOT verified future/all-rank costs",
    "Shared currency 3902: spent 264; compared ONCE to profession total 264; quantity 0 (unspent shown separately)",
    "Source pin: 297d7aaaa736f346b3e036f38ee088eaf7f8c07f",
    "Path 106192: 0/30; lock=false; availability=true (observed personal state)",
    " Path 106191: 0/30; lock=false; availability=true (observed personal state)",
    "  Path 106190: 0/30; lock=true; availability=true (observed personal state)",
    "  Path 106189: 0/30; lock=false; availability=true (observed personal state)",
    "  Path 106188: 0/30; lock=true; availability=true (observed personal state)",
    " Path 106187: 0/30; lock=true; availability=true (observed personal state)",
    "  Path 106186: 0/30; lock=true; availability=true (observed personal state)",
    "  Path 106185: 0/30; lock=true; availability=true (observed personal state)",
    "  Path 106184: 0/30; lock=true; availability=true (observed personal state)",
    "Coverage: 9 paths; complete=true",
}
local function authoredPresentation(f, mode, hovers)
    local ui, index = f.ui, f.ns.ViewModel.index
    for _, widget in ipairs(ui.widgets) do
        eq(widget.cells[index.Name].label.text, "Fixture", "authored character presentation")
        eq(widget.cells[index.Realm].label.text, "Fixture", "authored realm presentation")
    end
    if ui.offset == 0 then
        local first = ui.widgets[1]
        eq(first.row.guid, "u19-1", "authored current-first ordering")
        eq(first.row.id, 2913, "authored Inscription identity")
        eq(first.cells[index.Profession].label.text, "Inscription", "authored profession presentation")
        eq(first.bars[1].label.text, "0/270", "authored tree aggregate presentation")
        local expectedNormal = {}
        for i, line in ipairs(inscriptionNormal) do
            expectedNormal[i] = line
        end
        if mode == "archived" then
            expectedNormal[#expectedNormal + 1] = "Archived"
        end
        F.Equivalent(hovers[1].trees[1].normal.lines, expectedNormal, "authored normal branch content")
        F.Equivalent(hovers[1].trees[1].shift.lines, inscriptionShift, "authored Shift provenance")
    end
end

local function strictParity(f, mode)
    local before = F.Surface(f.ui)
    eq(#before.rows, 12, "complete visible physical page")
    for _, row in ipairs(before.rows) do
        eq(#row.cells, 14, "complete fourteen-cell serializer")
        eq(#row.trees, 8, "complete eight-tree serializer")
    end
    local cells, trees = cellHovers(f), treeHovers(f)
    authoredPresentation(f, mode, trees)
    check(f.ui:Render(), "same-clock strict Render")
    F.Equivalent(F.Surface(f.ui), before, "complete same-clock strict surface")
    F.Equivalent(treeHovers(f), trees, "complete same-clock strict tree hovers")
    F.Equivalent(cellHovers(f), cells, "complete same-clock strict cell hovers")
    authoredPresentation(f, mode, trees)
end

for _, path in ipairs({ "legacy", "fallback" }) do
    for _, mode in ipairs({
        "rich",
        "zero",
        "full",
        "unknown",
        "empty",
        "not_applicable",
        "secondary",
        "stale",
        "archived",
    }) do
        T["testCompleteSameClockSurfacesAndHovers_" .. path .. "_" .. mode] = function()
            local f = F.New(48, path, mode)
            local verify = guard(f)
            for _, clock in ipairs({ 200, 0, 99, 1000000, false }) do
                f.state.at = clock
                for _, destination in ipairs({ 3, 0, 15 }) do
                    f.ui:ScrollTo(destination)
                    eq(f.ui.offset, destination, "matrix destination")
                    strictParity(f, mode)
                end
            end
            verify()
        end
    end
    for _, count in ipairs({ 48, 96 }) do
        for _, mode in ipairs({ "rich", "secondary" }) do
            T["testAdmittedRecycledBindings_" .. path .. count .. "_" .. mode] = function()
                local f = F.New(count, path, mode)
                local observer, verify = Observer.Capture(f), guard(f)
                local previous, transitions = {}, { rebound = 0, toHidden = 0, fromHidden = 0, hidden = 0 }
                bindingOracle(f, previous, transitions)
                for _, destination in ipairs({ 3, count - 12, 0 }) do
                    local stats = observer.Work(function()
                        f.ui:ScrollTo(destination)
                    end)
                    bounds(stats)
                    eq(f.ui.offset, destination, "admitted destination")
                    bindingOracle(f, previous, transitions)
                    local before = treeHovers(f)
                    authoredPresentation(f, mode, before)
                    check(f.ui:Render(), "recycled same-clock strict Render")
                    F.Equivalent(treeHovers(f), before, "recycled complete strict tree hovers")
                end
                check(transitions.rebound > 0 and transitions.hidden > 0, "changed bindings and hidden slots reached")
                if mode == "secondary" then
                    check(
                        transitions.toHidden > 0 and transitions.fromHidden > 0,
                        "both populated/hidden reuse directions"
                    )
                end
                verify()
            end
        end
    end
end

local function intendedFailure(body, marker)
    local ok, why = pcall(body)
    eq(ok, false, "ordinary oracle rejects injected fault")
    check(tostring(why):find(marker, 1, true) ~= nil, tostring(why))
end
for _, path in ipairs({ "legacy", "fallback" }) do
    T["testPixelBlindBindingContentAndPresentationSensitivity_" .. path] = function()
        local f = F.New(48, path, "secondary")
        local verify, probes = guard(f), 0
        local stats = Observer.Capture(f).Work(function()
            f.ui:ScrollTo(3)
        end)
        bounds(stats)
        local active, hidden, stale
        for _, widget in ipairs(f.ui.widgets) do
            for _, bar in ipairs(widget.bars) do
                if bar.tree then
                    active = active or bar
                else
                    hidden = hidden or bar
                end
            end
        end
        check(active and hidden, "populated and hidden sensitivity slots reached")
        for _, row in ipairs(f.ui.rows) do
            for _, tree in ipairs(row.trees) do
                if tree ~= active.tree then
                    stale = tree
                    break
                end
            end
            if stale then
                break
            end
        end
        check(stale and stale ~= active.tree, "distinct stale tree reached")
        treeHovers(f)
        for _, bar in ipairs({ active, hidden }) do
            local rawTree, pixels = rawget(bar, "tree"), F.Surface(f.ui)
            Factory.Restoring(function(replace)
                replace(bar, "tree", stale)
                F.Equivalent(F.Surface(f.ui), pixels, "pixel serializer blind to stale binding")
                intendedFailure(function()
                    treeHovers(f)
                end, "destination tree binding")
            end)
            eq(rawget(bar, "tree"), rawTree, "exact raw tree binding restored")
            treeHovers(f)
            probes = probes + 1
        end
        for _, shift in ipairs({ false, true }) do
            local tip, reached = f.env.GameTooltip, false
            local rawAddLine = rawget(tip, "AddLine")
            Factory.Restoring(function(replace)
                local original = tip.AddLine
                replace(tip, "AddLine", function(self, line, ...)
                    -- Corrupt non-title evidence, separately in normal and Shift mode.
                    if
                        f.env.IsShiftKeyDown() == shift
                        and (shift and line:find("snapshot/last observed", 1, true) or not shift and #self.lines >= 1)
                    then
                        reached = true
                        line = line .. " [stale provenance]"
                    end
                    return original(self, line, ...)
                end)
                intendedFailure(function()
                    treeHovers(f)
                end, "tree hover complete content/provenance")
            end)
            check(reached, "tooltip corruption callback reached outside production calls")
            eq(rawget(tip, "AddLine"), rawAddLine, "absent/inherited AddLine restored")
            treeHovers(f)
            probes = probes + 1
        end
        f.ui:ScrollTo(0)
        local label = f.ui.widgets[1].cells[f.ns.ViewModel.index.Name].label
        local rawSetter, rawText = rawget(label, "SetText"), rawget(label, "text")
        local function presentationParity()
            f.ui:ScrollTo(0)
            local admitted = Observer.Capture(f).Work(function()
                f.ui:ScrollTo(3)
            end)
            bounds(admitted) -- Original Render, zero Active and <=24 Check: genuinely admitted.
            eq(f.ui.offset, 3, "presentation probe admitted destination")
            local fast = F.Surface(f.ui)
            local cells, trees = cellHovers(f), treeHovers(f)
            check(f.ui:Render(), "presentation probe actual same-clock strict Render")
            F.Equivalent(F.Surface(f.ui), fast, "presentation probe complete fast/strict surface parity")
            F.Equivalent(cellHovers(f), cells, "presentation probe complete fast/strict cell hover parity")
            F.Equivalent(treeHovers(f), trees, "presentation probe complete fast/strict tree hover parity")
            return fast, trees
        end
        local _, cleanHovers = presentationParity()
        authoredPresentation(f, "secondary", cleanHovers)
        Factory.Restoring(function(replace)
            local original, writes = label.SetText, 0
            replace(label, "SetText", function(self, text)
                writes = writes + 1
                return original(self, text == "Fixture" and "Wrong character" or text)
            end)
            -- Prime with the stable public setter identity. Ready reuse may omit
            -- an unchanged SetText; strict painting must also reproduce the fault.
            check(f.ui:Render(), "prime public presentation setter")
            check(writes > 0, "public setter fault reached during prime")
            local primedWrites = writes
            local corrupted, hovers = presentationParity()
            check(writes > primedWrites, "public setter fault reached in actual strict Render")
            eq(
                corrupted.rows[1].cells[f.ns.ViewModel.index.Name].label.text,
                "Wrong character",
                "admitted paint preserves common presentation fault"
            )
            eq(label.text, "Wrong character", "strict Render reproduces common presentation fault")
            -- Complete parity above is GREEN despite the common defect. Only the
            -- unchanged independent ordinary presentation assertion must go RED.
            intendedFailure(function()
                authoredPresentation(f, "secondary", hovers)
            end, "authored character presentation")
        end)
        eq(rawget(label, "SetText"), rawSetter, "presentation raw setter slot restored")
        check(f.ui:Render(), "restore clean production presentation")
        eq(rawget(label, "text"), rawText, "presentation raw slot restored")
        local _, restoredHovers = presentationParity()
        authoredPresentation(f, "secondary", restoredHovers)
        probes = probes + 1
        eq(probes, 5, "five intended assertion RED/restored GREEN probes per path")
        verify()
    end
end

return { TestLegacyScrollSurfaces = T }
