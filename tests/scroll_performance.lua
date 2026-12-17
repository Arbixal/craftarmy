-- U16a: actual production callbacks, private rich schema2 roots and native-compatible
-- widgets. Operation bounds are NOT native latency/API or estimate-accuracy evidence.
local function run()
    local Runtime = assert(loadfile("tests/fixtures/viewport_runtime.lua"))()
    local Scroll = assert(loadfile("tests/fixtures/viewport_scroll.lua"))()
    local NS = Runtime.Modules()
    local h = Runtime.NewHarness()
    local check, eq, case = h.check, h.eq, h.case
    local refreshBindings = Runtime.BindRefresh({ ns = NS, check = check, eq = eq })
    local C, S, V = refreshBindings.C, refreshBindings.S, refreshBindings.V
    local unchanged, withHook, pending = refreshBindings.unchanged, refreshBindings.withHook, refreshBindings.pending
    local fixture, identity, specs, observation =
        refreshBindings.fixture, refreshBindings.identity, refreshBindings.specs, refreshBindings.observation
    local write, fallen, indicators, frozenCalls =
        refreshBindings.write, refreshBindings.fallen, refreshBindings.indicators, refreshBindings.frozenCalls
    local Widgets = assert(loadfile("tests/fixtures/viewport_widgets.lua"))()
    local function widgets(e)
        Widgets.Legacy(e, eq)
    end
    local packs = Scroll.SeedPacks({ ns = NS, check = check, eq = eq })
    local scrollBindings = Scroll.Bind({
        refresh = refreshBindings,
        check = check,
        eq = eq,
        getPacks = function()
            return packs
        end,
        installWidgets = function(e)
            widgets(e)
        end,
    })
    local rich, observe, uiProof, wheel, assertReadyStats =
        scrollBindings.rich,
        scrollBindings.observe,
        scrollBindings.uiProof,
        scrollBindings.wheel,
        scrollBindings.assertReadyStats
    case("U16a rich48/96 five actual wheel paints reject old expansion and duplicate checks", function()
        local previous
        for _, count in ipairs({ 48, 96 }) do
            local ui, e, c, _, root = rich(count)
            local verify = uiProof(ui, c, root)
            local reused = { unpack(ui.widgets) }
            local deltas = {}
            local s = observe(ui, e, c, function(total)
                for _ = 1, 5 do
                    local before = {}
                    for k, v in pairs(total) do
                        before[k] = v
                    end
                    wheel(ui)
                    ui.frame.scripts.OnUpdate(ui.frame, 0)
                    local delta = {}
                    for k, v in pairs(total) do
                        delta[k] = v - before[k]
                    end
                    deltas[#deltas + 1] = delta
                end
            end)
            print(
                string.format(
                    "U16a wheel rows=%d paints=%d Active=%d Read=%d Check=%d Copy=%d heavy=%d "
                        .. "widgets=%d Estimate=%d Clock=%d",
                    count,
                    s.Render,
                    s.Active,
                    s.Read,
                    s.Check,
                    s.Copy,
                    s.heavy,
                    s.widget,
                    s.Estimate,
                    s.Clock
                )
            )
            for _, delta in ipairs(deltas) do
                assertReadyStats(delta, 1)
            end
            assertReadyStats(s, 5)
            check(s.Check <= 24000, "five paints check ceiling")
            eq(ui.offset, 15)
            if previous then
                for k, v in pairs(s) do
                    eq(v, previous[k], "48/96 identical work " .. k)
                end
            end
            previous = s
            verify()
            eq(#ui.widgets, 12)
            for n, w in ipairs(reused) do
                eq(ui.widgets[n], w, "same reused widget")
            end
        end
    end)
    case("U16a actual wheel rejects heavy generation copies independently", function()
        local ui, e, c = rich(48)
        local s = observe(ui, e, c, function()
            for _ = 1, 5 do
                wheel(ui)
                ui.frame.scripts.OnUpdate(ui.frame, 0)
            end
        end)
        eq(s.heavy, 0, "no heavy generation copies")
    end)
    case("U16a actual wheel rejects duplicate check workload independently", function()
        local ui, e, c = rich(48)
        local s = observe(ui, e, c, function()
            for _ = 1, 5 do
                wheel(ui)
                ui.frame.scripts.OnUpdate(ui.frame, 0)
            end
        end)
        check(s.Check <= 24000, "old duplicate check workload rejected: " .. s.Check)
        check(s.Check <= 2 * s.widget + 1280, "per-boundary check ceiling")
    end)
    case("U16a unchanged1000 offsets no paints or expansion", function()
        local ui, e, c, _, root = rich(48)
        local verify = uiProof(ui, c, root)
        local s = observe(ui, e, c, function()
            for _ = 1, 1000 do
                ui:ScrollTo(ui.offset)
            end
        end)
        eq(s.Render, 0)
        eq(s.Active, 0)
        eq(s.Read, 0)
        eq(s.heavy, 0)
        eq(s.Clock, 0)
        verify()
    end)
    case("U16a scalar row evidence bounded detached and built only for included rows", function()
        local job
        local ui, _, c, st, root = rich(48, function(j)
            job = j
        end)
        eq(job.status, "complete")
        eq(job.rows, ui.rows)
        local allowed = {
            guid = true,
            id = true,
            generation = true,
            family = true,
            token = true,
            eligible = true,
            concentration = true,
            provenance = true,
        }
        local provenanceKeys = {
            status = true,
            generation = true,
            observedAt = true,
            source = true,
            build = true,
            attemptedStatus = true,
            attemptedAt = true,
            attemptedSource = true,
            id = true,
            quantity = true,
            maxQuantity = true,
            rechargingCycleDurationMS = true,
            rechargingAmountPerCycle = true,
        }
        local count = 0
        for r, x in pairs(job.scrollEvidence) do
            count = count + 1
            check(r == ui.rows[count] or r.key, "row-reference map key")
            eq(x.guid, r.guid)
            eq(x.id, r.id)
            eq(x.generation, r.generation)
            eq(x.family, r.professionFamily)
            eq(x.token, S.Token(c.db, r.guid, r.id))
            eq(x.eligible, true)
            eq(x.concentration, true)
            local leaves = 0
            for k, v in pairs(x) do
                check(allowed[k], "no whole row/fields/g retention")
                if k ~= "token" then
                    if k == "provenance" then
                        local n = 0
                        for p, a in pairs(v) do
                            check(provenanceKeys[p])
                            check(type(a) ~= "table")
                            n = n + 1
                            leaves = leaves + 1
                        end
                        check(n <= 13)
                        check(v ~= r.concentrationValue and v ~= r.concentrationState)
                    else
                        check(type(v) ~= "table")
                        leaves = leaves + 1
                    end
                end
            end
            check(leaves <= 32, "compact scalar bound")
            check(x ~= r and x ~= root.characters[r.guid].professions[r.id].active)
        end
        eq(count, 48)
        local j = V.NewBuildJob(c.db, c.fresh, { character = "scroll-rich-1" }, st.at)
        while j.status == "running" do
            j:Step()
        end
        eq(j.status, "complete")
        local n = 0
        for r in pairs(j.scrollEvidence) do
            n = n + 1
            check(r.guid:find("scroll-rich-1", 1, true))
        end
        eq(n, #j.rows)
        check(n < 48)
    end)
    case("U16a evidence archive and N/A explicit eligibility with cancelled failed release", function()
        local _, _, c, st, _, _ = fixture()
        check(S.Archive(c.db, "own", 2906, 201, "private archive"))
        for _, archived in ipairs({ false, true }) do
            local j = V.NewBuildJob(c.db, c.fresh, { archived = archived }, st.at)
            while j.status == "running" do
                j:Step()
            end
            eq(j.status, "complete")
            for r, x in pairs(j.scrollEvidence) do
                eq(x.eligible, not archived)
                eq(x.concentration, not archived and (r.id == 2906 or r.id == 2913))
            end
        end
        local j = V.NewBuildJob(c.db, c.fresh, {}, st.at)
        check(j.scrollEvidence)
        j:Cancel()
        eq(j.status, "cancelled")
        eq(j.scrollEvidence, nil)
        eq(j.rows, nil)
        j = V.NewBuildJob(c.db, c.fresh, {}, st.at)
        while j.phase ~= "rows" do
            j:Step()
        end
        check(
            S.Apply(
                c.db,
                { guid = "own", name = "Fixture", realm = "Fixture" },
                identity(specs[1]),
                { unspent = C.Observation("observed", 1, 201, "fixture") },
                201,
                "fixture"
            )
        )
        j:Step()
        eq(j.status, "failed")
        eq(j.scrollEvidence, nil)
        eq(j.rows, nil)
    end)
    case("U16a metadata uses existing one-row units without extra expansion or preparation phase", function()
        local _, _, c, st, _ = rich(48)
        local reads, tokens, rows = 0, 0, 0
        local originalRead, originalActive, originalToken, originalRow = S.Read, S.Active, S.Token, V.Row
        withHook(S, "Read", function(old)
            return function(...)
                reads = reads + 1
                return old(...)
            end
        end, function()
            withHook(S, "Active", function(old)
                return function(...)
                    reads = reads + 1
                    return old(...)
                end
            end, function()
                withHook(S, "Token", function(old)
                    return function(...)
                        tokens = tokens + 1
                        return old(...)
                    end
                end, function()
                    withHook(V, "Row", function(old)
                        return function(...)
                            rows = rows + 1
                            return old(...)
                        end
                    end, function()
                        local j = V.NewBuildJob(c.db, c.fresh, {}, st.at)
                        while j.status == "running" do
                            local beforeToken, beforeRow = tokens, rows
                            check(
                                j.phase == "freshness"
                                    or j.phase == "rows"
                                    or j.phase == "sort"
                                    or j.phase == "verify-freshness"
                            )
                            j:Step()
                            check(tokens - beforeToken <= 1, "at most one evidence entry per existing Step")
                            check(rows - beforeRow <= 1, "at most one row per existing Step")
                            check(tokens - beforeToken <= rows - beforeRow, "no evidence-only work unit")
                        end
                        eq(j.status, "complete")
                        eq(tokens, 48)
                        eq(rows, 48)
                        eq(reads, 0, "no extra expansion API")
                        check(j.work.maxOperations <= 128, "unchanged merge-sort unit bound")
                    end)
                end)
            end)
        end)
        eq(S.Read, originalRead)
        eq(S.Active, originalActive)
        eq(S.Token, originalToken)
        eq(V.Row, originalRow)
    end)
    case("U16a ready qualification touches only twelve destination metadata entries without priming", function()
        local job
        local ui, e, c = rich(96, function(j)
            job = j
        end)
        local map = job.scrollEvidence
        local saved = {}
        for r, x in pairs(map) do
            saved[r] = x
            map[r] = nil
        end
        local accesses = 0
        local destination = {}
        for n = 4, 15 do
            destination[ui.rows[n]] = true
        end
        setmetatable(map, {
            __index = function(_, r)
                check(destination[r], "no offscreen map qualification/account scan")
                accesses = accesses + 1
                return saved[r]
            end,
        })
        local s = observe(ui, e, c, function()
            ui:ScrollTo(3)
        end)
        assertReadyStats(s, 1)
        eq(accesses, 36, "12 qualification plus bounded before/after finalization lookups")
    end)
    local function equal(a, b)
        if type(a) ~= type(b) then
            return false
        end
        if type(a) ~= "table" then
            return a == b
        end
        for k, v in pairs(a) do
            if not equal(v, b[k]) then
                return false
            end
        end
        for k in pairs(b) do
            if a[k] == nil then
                return false
            end
        end
        return true
    end
    local function surface(ui)
        local out = {}
        local function widget(w)
            return {
                shown = w.shown,
                text = w.text,
                width = w.width,
                height = w.height,
                value = w.value,
                texture = w.texture,
                atlas = w.atlas,
                font = w.font,
                style = w.style,
            }
        end
        for i, w in ipairs(ui.widgets) do
            local r = { key = w.row and w.row.key, shown = w.shown, cells = {}, bars = {} }
            out[i] = r
            for n, cell in ipairs(w.cells) do
                local x = {}
                r.cells[n] = x
                for _, key in ipairs({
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
                }) do
                    if cell[key] then
                        x[key] = widget(cell[key])
                    end
                end
            end
            for n, b in ipairs(w.bars) do
                r.bars[n] = { widget(b), widget(b.label) }
            end
        end
        return assert(C.Copy(out))
    end
    case("U16a visuals and normal Shift hovers match full direct Render at same time", function()
        for _, time in ipairs({ 200, 0, 99, 100, 1000000, false }) do
            local ui, e, c, st, root = rich(48)
            st.at = time
            e.RAID_CLASS_COLORS = { MAGE = { r = 0.2, g = 0.4, b = 0.9 } }
            local verify = uiProof(ui, c, root)
            ui:ScrollTo(3)
            local fast = surface(ui)
            local tool = ui.widgets[1].cells[V.index.Tool]
            local normal, shift
            e.IsShiftKeyDown = function()
                return false
            end
            tool.scripts.OnEnter(tool)
            normal = { lines = assert(C.Copy(e.GameTooltip.lines)), link = e.GameTooltip.link }
            e.IsShiftKeyDown = function()
                return true
            end
            tool.scripts.OnEnter(tool)
            shift = { lines = assert(C.Copy(e.GameTooltip.lines)), link = e.GameTooltip.link }
            local s = observe(ui, e, c, function()
                check(ui:Render(), "old direct path")
            end)
            eq(s.Active, 12, "direct path still full audits")
            eq(s.Clock, 1)
            check(s.Estimate <= 12)
            check(equal(surface(ui), fast), "same cell and tree surface at " .. tostring(time))
            e.IsShiftKeyDown = function()
                return false
            end
            tool.scripts.OnEnter(tool)
            check(equal(normal, { lines = e.GameTooltip.lines, link = e.GameTooltip.link }))
            e.IsShiftKeyDown = function()
                return true
            end
            tool.scripts.OnEnter(tool)
            check(equal(shift, { lines = e.GameTooltip.lines, link = e.GameTooltip.link }))
            verify()
        end
    end)
    case("U16a observed zero full unknown N/A invalid and backward clocks match ordinary surface", function()
        for _, mode in ipairs({ "zero", "full", "unknown", "no-rate", "backward" }) do
            local ui, e, c, st, root, settle = fixture()
            local obs = observation(mode == "zero" and 0 or mode == "full" and 1000 or 500)
            if mode == "unknown" then
                obs = C.Observation("unknown", nil, 201, "private unknown")
            elseif mode == "no-rate" then
                obs.value.rechargingAmountPerCycle = nil
            end
            write(c, "concentration", obs)
            ui:Refresh()
            settle()
            if mode == "backward" then
                st.at = 99
            end
            local verify = uiProof(ui, c, root)
            ui:ScrollTo(1)
            local fast = surface(ui)
            local s = observe(ui, e, c, function()
                ui:Render()
            end)
            eq(s.Active, 12)
            eq(s.Clock, 1)
            check(equal(surface(ui), fast), mode)
            for _, w in ipairs(ui.widgets) do
                if w.row.id == 2908 or w.row.id == 2911 or w.row.id == 2912 or w.row.id == 2916 or w.row.id == 2917 then
                    eq(w.cells[V.index.Concentration].label.text, "—")
                    check(not w.cells[V.index.Concentration].estimate.shown)
                end
            end
            verify()
        end
    end)
    case("U16a transparent self-only wrapper keeps permit but nested public Render never inherits", function()
        local ui, e, c, _, root = rich(48)
        local verify = uiProof(ui, c, root)
        local original = ui.Render
        ui.Render = function(self)
            return original(self)
        end
        local s = observe(ui, e, c, function()
            wheel(ui)
            ui.frame.scripts.OnUpdate(ui.frame, 0)
        end)
        assertReadyStats(s, 1)
        local fired = false
        local label = ui.widgets[1].cells[V.index.Skill].label
        withHook(label, "SetText", function(old)
            return function(w, ...)
                if not fired then
                    fired = true
                    check(ui:Render(), "nested unowned direct Render")
                end
                return old(w, ...)
            end
        end, function()
            s = observe(ui, e, c, function()
                wheel(ui)
                ui.frame.scripts.OnUpdate(ui.frame, 0)
            end)
        end)
        check(fired)
        eq(s.Render, 2)
        eq(s.Active, 12, "only nested direct paint expands records")
        check(not ui.retained)
        verify()
    end)
    case("U16a optimized cache still requires full refresh audits then coalesces frozen continuity", function()
        local ui, _, c, _, root, settle = rich(48)
        ui:ScrollTo(3)
        ui:ScrollTo(0)
        local dot = ui.widgets[1].cells[V.index.Name].currentDot
        check(dot.shown)
        local verify = unchanged({ root, c.fresh, ui.rows })
        local reads = 0
        withHook(S, "Active", function(old)
            return function(...)
                reads = reads + 1
                return old(...)
            end
        end, function()
            ui:Refresh()
            eq(reads, 12, "full selected-record/catalogue audits")
            local job = ui.buildJob
            check(job and ui.retained)
            local steps = job.steps
            for _ = 1, 3 do
                ui:Refresh()
                eq(ui.buildJob, job)
                eq(job.steps, steps)
                eq(reads, 12)
                check(dot.shown)
            end
            ui.frame.scripts.OnUpdate(ui.frame, 0)
            eq(reads, 12, "pending frame uses validated frozen cache")
        end)
        verify()
        settle()
    end)
    case("U16a unannounced selected compact record or catalogue corruption cannot borrow cache", function()
        for _, mode in ipairs({ "record", "catalogue" }) do
            local ui, _, c, _, root = rich(48)
            ui:ScrollTo(3)
            ui:ScrollTo(0)
            local row = ui.rows[1]
            local token = S.Token(c.db, row.guid, row.id)
            local g = root.characters[row.guid].professions[row.id].active
            if mode == "record" then
                g.fields.skill.last.value.skillLevel = -1
            else
                local found
                for k, f in pairs(g.fields) do
                    if k:match("^tree:") then
                        root.catalogs[f.last.value.catalog].definition.paths[1].capacity = -1
                        found = true
                        break
                    end
                end
                check(found, "selected referenced rich catalogue")
            end
            eq(S.Token(c.db, row.guid, row.id), token, "raw nested drift does not change token")
            local verify = unchanged(root)
            local reads = 0
            withHook(S, "Active", function(old)
                return function(...)
                    reads = reads + 1
                    return old(...)
                end
            end, function()
                ui:Refresh()
            end)
            check(reads > 0 and reads <= 12, "unchanged full audit rejected source")
            fallen(ui)
            verify()
            eq(S.Token(c.db, row.guid, row.id), token)
        end
    end)
    -- Inject only once AFTER the actual scroll enters its public Render wrapper;
    -- source checks in scroll request qualification are not the boundary under test.
    local function atPaint(ui, t, key, action, body)
        local armed, fired = false, false
        withHook(ui, "Render", function(old)
            return function(self)
                armed = true
                return old(self)
            end
        end, function()
            withHook(t, key, function(old)
                return function(...)
                    local result = { old(...) }
                    if armed and not fired then
                        fired = true
                        action()
                    end
                    return unpack(result)
                end
            end, body)
        end)
        check(fired, "actual ready paint reached " .. key)
    end
    case("U16a SAME_OWNER native queue then throw retains demotes and clears same-view queue", function()
        local ui, e, c, _, root, _ = fixture()
        local verify = uiProof(ui, c, root)
        atPaint(ui, ui.rowRange, "SetText", function()
            ui:QueueScroll(12)
            ui:QueueScroll(17)
            error("private SAME_OWNER native paint fault after newer same-view queue")
        end, function()
            ui:ScrollTo(1)
        end)
        check(ui.retained, "failed partial native paint must retain even after same-view queue")
        fallen(ui)
        eq(ui.offset, 1)
        local s = observe(ui, e, c, function()
            ui.frame.scripts.OnUpdate(ui.frame, 0)
        end)
        eq(s.Render, 0, "native paint failure cleared same-view queued targets")
        eq(ui.offset, 1)
        verify()
    end)
    case("U16a SAME_OWNER protected clock queue then throw paints observed and preserves latest queue", function()
        local ui, e, c, _, root = fixture()
        local verify = uiProof(ui, c, root)
        atPaint(ui, c, "Now", function()
            ui:QueueScroll(12)
            ui:QueueScroll(17)
            error("private SAME_OWNER protected clock fault after newer same-view queue")
        end, function()
            ui:ScrollTo(1)
        end)
        check(not ui.retained, "protected clock failure is not native paint failure")
        eq(ui.widgets[1].row, ui.rows[2], "observed destination must finish painting after failed clock")
        for _, w in ipairs(ui.widgets) do
            check(not w.cells[V.index.Concentration].estimate.shown, "no estimate without clock")
        end
        local s = observe(ui, e, c, function()
            ui.frame.scripts.OnUpdate(ui.frame, 0)
        end)
        assertReadyStats(s, 1)
        eq(ui.offset, 17, "latest same-view target survives protected clock failure")
        verify()
    end)
    case("U16a source directory options GUID freshness revisions rows completed drift revoke paint", function()
        for _, mode in ipairs({
            "detach",
            "replace-source",
            "root-directory",
            "options",
            "options-ref",
            "GUID",
            "fresh",
            "serial",
            "collector-revision",
            "storage-revision",
            "rows",
            "completed",
            "context",
        }) do
            local ui, _, c, _, root, _ = fixture()
            local oldRows = ui.rows
            atPaint(ui, S, "Check", function()
                if mode == "detach" then
                    c.db = nil
                elseif mode == "replace-source" then
                    c.db = S.New()
                elseif mode == "root-directory" then
                    root.characters = {}
                elseif mode == "options" then
                    ui.options.character = "no-match"
                elseif mode == "options-ref" then
                    ui.options = assert(C.Copy(ui.options))
                elseif mode == "GUID" then
                    ui.options.currentPlayerGUID = "other"
                elseif mode == "fresh" then
                    c.fresh = {}
                elseif mode == "serial" then
                    c.serial = c.serial + 1
                elseif mode == "collector-revision" then
                    c.revision = c.revision + 1
                elseif mode == "storage-revision" then
                    write(c, "unspent", C.Observation("observed", 1, 201, "fixture"))
                elseif mode == "rows" then
                    ui.rows = {}
                elseif mode == "completed" then
                    ui.completed = { rows = ui.rows, context = ui.completed.context }
                else
                    ui.completed.context = { db = c.db }
                end
            end, function()
                ui:ScrollTo(1)
            end)
            fallen(ui)
            check(ui.retained or not ui.completed, "no ready evidence after " .. mode)
            if mode == "rows" then
                check(ui.rows ~= oldRows, "no obsolete rows restored")
            end
        end
    end)
    case("U16a source Token clock and widget throws retire reusable paint safely", function()
        for _, boundary in ipairs({ "Check", "Token", "Clock", "Widget" }) do
            local ui, _, c, _, root, settle = fixture()
            local verify = unchanged(root)
            local object, key = S, boundary
            if boundary == "Clock" then
                object, key = c, "Now"
            elseif boundary == "Widget" then
                object, key = ui.widgets[1].cells[V.index.Skill].label, "SetText"
            end
            atPaint(ui, object, key, function()
                error("private " .. boundary .. " fault")
            end, function()
                check(pcall(ui.ScrollTo, ui, 1), "render protects actual failure")
            end)
            if boundary == "Clock" then
                check(not ui.retained, "clock failure retains observed display semantics")
                for _, w in ipairs(ui.widgets) do
                    check(not w.cells[V.index.Concentration].estimate.shown)
                end
            else
                fallen(ui)
                check(ui.retained, "fault retained old values")
            end
            -- No failed cache/fast record can grant continuity to a subsequent build.
            ui:Refresh()
            fallen(ui)
            settle()
            verify()
        end
    end)
    case("U16a changed token and row metadata cannot certify the prepared paint", function()
        for _, mode in ipairs({ "before-token", "after-token", "row-metadata", "missing-evidence" }) do
            local job
            local ui, e, c, _, _, settle = rich(48, function(j)
                job = j
            end)
            if mode == "row-metadata" or mode == "missing-evidence" then
                local target = ui.rows[4]
                if mode == "row-metadata" then
                    job.scrollEvidence[target].generation = 999
                else
                    job.scrollEvidence[target] = nil
                end
                local s = observe(ui, e, c, function()
                    ui:ScrollTo(3)
                end)
                eq(s.Active, 12, "metadata unavailable uses genuine ordinary path")
            else
                local original = ui.Render
                local armed = false
                local n = 0
                withHook(ui, "Render", function()
                    return function(self)
                        armed = true
                        return original(self)
                    end
                end, function()
                    withHook(S, "Token", function(old)
                        return function(...)
                            local t = old(...)
                            if armed then
                                n = n + 1
                                if n == (mode == "before-token" and 1 or 2) then
                                    return {}
                                end
                            end
                            return t
                        end
                    end, function()
                        ui:ScrollTo(3)
                    end)
                end)
                check(n > 0)
                fallen(ui)
                check(ui.retained)
                ui:Refresh()
                fallen(ui)
                settle()
            end
        end
    end)
    case("U16a Check Token clock widget reentry preserves newer build paint queue and source owner", function()
        for _, boundary in ipairs({ "Check", "Token", "Clock", "Widget" }) do
            for _, mode in ipairs({ "refresh", "paint", "queue", "hide", "source" }) do
                local ui, _, c, _, _, settle = fixture()
                local object, key = S, boundary
                if boundary == "Clock" then
                    object, key = c, "Now"
                elseif boundary == "Widget" then
                    object, key = ui.widgets[1].cells[V.index.Skill].label, "SetText"
                end
                local nextJob, nextRows, nextCompleted, nextStatus
                atPaint(ui, object, key, function()
                    if mode == "refresh" then
                        ui.options.character = "alt3"
                        ui:Refresh()
                    elseif mode == "paint" then
                        ui:ScrollTo(9)
                    elseif mode == "queue" then
                        ui:QueueScroll(17)
                    elseif mode == "hide" then
                        ui.frame:Hide()
                        ui.frame.scripts.OnHide(ui.frame)
                    else
                        c.db = S.New()
                        ui:Refresh()
                    end
                    nextJob, nextRows, nextCompleted, nextStatus = ui.buildJob, ui.rows, ui.completed, ui.presentation
                end, function()
                    ui:ScrollTo(1)
                end)
                eq(ui.buildJob, nextJob, "new job survives " .. boundary .. "/" .. mode)
                eq(ui.rows, nextRows)
                eq(ui.completed, nextCompleted)
                eq(ui.presentation, nextStatus)
                if mode == "queue" then
                    check(not ui.retained, "obsolete paint cannot Retain/clear new queue")
                    ui.frame.scripts.OnUpdate(ui.frame, 0)
                    eq(ui.offset, 17, "new queue survives old cleanup")
                elseif mode == "paint" then
                    eq(ui.offset, 9)
                    check(not ui.retained)
                elseif mode == "hide" then
                    fallen(ui)
                    check(not ui.frame.shown)
                else
                    check(nextJob, "replacement build pending")
                    settle()
                end
            end
        end
    end)
    case("U16a throwing public wrapper consumes no stale permit or newer cleanup ownership", function()
        for _, reenter in ipairs({ false, true }) do
            local ui, e, c, _, _, settle = fixture()
            local newJob
            withHook(ui, "Render", function(old)
                return function(self)
                    if reenter then
                        self.options.character = "alt3"
                        self.Render = old
                        self:Refresh()
                        newJob = self.buildJob
                    end
                    error("private pre-entry Render wrapper fault")
                end
            end, function()
                check(not pcall(ui.ScrollTo, ui, 1), "wrapper throw remains visible")
            end)
            if reenter then
                eq(ui.buildJob, newJob)
                check(newJob)
                settle()
            else
                fallen(ui)
                check(ui.retained)
                ui:Refresh()
                settle()
            end
            local s = observe(ui, e, c, function()
                ui:Render()
            end)
            check(s.Active > 0, "next unowned Render did not inherit scroll permission")
        end
    end)
    case("U16a Stop Retain Drop hide pending combat timer selection cannot reuse ready permission", function()
        for _, mode in ipairs({ "stop", "retain", "drop", "hide", "pending", "combat", "timer", "selection" }) do
            local ui, e, c, st, _, _ = fixture()
            if mode == "stop" then
                ui:StopBuild()
            elseif mode == "retain" then
                ui:Retain("private explicit retention")
            elseif mode == "drop" then
                ui:DropCompleted()
            elseif mode == "hide" then
                ui.frame:Hide()
                ui.frame.scripts.OnHide(ui.frame)
            elseif mode == "pending" then
                ui:Refresh()
            elseif mode == "combat" then
                st.combat = true
            end
            local s = observe(ui, e, c, function()
                if mode == "timer" then
                    ui.frame.scripts.OnUpdate(ui.frame, 30)
                elseif mode == "selection" then
                    local cell = ui.widgets[1].cells[V.index.Name]
                    cell.scripts.OnMouseDown(cell, "LeftButton")
                else
                    ui:ScrollTo(1)
                end
            end)
            if mode == "stop" or mode == "timer" or mode == "selection" then
                eq(s.Active, 12, "ordinary path " .. mode)
            elseif mode == "combat" then
                eq(s.Active, 0, "no cache candidate in combat")
                ui:Refresh()
                fallen(ui)
            else
                eq(s.Active, 0, "no ready cache candidate " .. mode)
                fallen(ui)
            end
        end
    end)
    case("U16a native nil icon labels and frozen cyan survive refresh after fast scroll", function()
        local ui, _, c, st, root, settle, step = fixture()
        write(
            c,
            "tool",
            C.Observation("observed", {
                slot = 20,
                role = "tool",
                exists = true,
                metadataReady = true,
                itemID = 123,
                link = "item:123:0:0",
                icon = 123, -- Authored intrinsic gear metadata.
            }, 201, "private icon fixture")
        )
        ui:Refresh()
        settle()
        ui:ScrollTo(3)
        ui:ScrollTo(0)
        local dot, estimate, label = indicators(ui)
        check(dot.shown and estimate.shown)
        local gear = ui.widgets[1].cells[V.index.Tool].label
        eq(gear:GetText(), nil, "native-compatible intentional blank icon label")
        local verify = unchanged({ root, c.fresh, ui.rows })
        frozenCalls(dot, estimate, label, function()
            ui:Refresh()
        end)
        pending(ui)
        local text = label.text
        st.at = 300
        while ui.buildJob do
            local job = ui.buildJob
            frozenCalls(dot, estimate, label, step, function()
                return ui.buildJob == job
            end)
            if ui.buildJob == job then
                pending(ui)
                eq(label.text, text)
            end
        end
        pending(ui)
        verify()
    end)
    case("U16a optimized paint then actual collector whole-cell handoff remains coherent", function()
        local Collection = assert(loadfile("tests/fixtures/collection_continuity.lua"))()
        local CollectorWidgets = assert(loadfile("tests/fixtures/viewport_widgets.lua"))()
        local collectorBindings = Collection.New({ installWidgets = CollectorWidgets.Legacy })
        local setup, renew, otherNS = collectorBindings.setup, collectorBindings.renew, collectorBindings.NS
        local ui, c, st, _, root, _, _, frame, _, w = setup()
        local otherS = otherNS.Storage
        local reads = 0
        withHook(otherS, "Active", function(old)
            return function(...)
                reads = reads + 1
                return old(...)
            end
        end, function()
            ui:ScrollTo(3)
            ui:ScrollTo(0)
            eq(reads, 0, "actual collector ready paints reuse evidence")
            local audited = false
            withHook(ui, "StartBuild", function(old)
                return function(self)
                    local before = reads
                    local result = old(self)
                    local audit = reads - before
                    check(audit <= 12, "per-handoff visible audit bound: " .. audit)
                    audited = audited or audit > 0
                    return result
                end
            end, function()
                st.quantity = 150
                renew(c, st, 210, 220)
            end)
            check(audited, "new handoff still full audit; collection reads are separate")
        end)
        local cc = w.cells[V.index.Concentration]
        check(w.cells[V.index.Name].currentDot.shown)
        check(cc.estimate.shown)
        eq(cc.label.text, "~160/1000")
        local verify = unchanged(root)
        local text = cc.label.text
        st.at = 300
        while ui.buildJob do
            frame()
            eq(cc.label.text, text)
            check(cc.estimate.shown)
            ui.buildDriver.scripts.OnUpdate(ui.buildDriver, 0.016)
        end
        verify()
        eq(cc.label.text, "~240/1000", "new observation projected normally after publication")
    end)
    local passed, failed, checks = h.counts()
    print(
        string.format(
            "U16a additive: %d groups passed; %d failed; %d assertions (synthetic, not " .. "native evidence)",
            passed,
            failed,
            checks
        )
    )
    return failed
end
local failed = run()
if failed > 0 then
    os.exit(1)
end
