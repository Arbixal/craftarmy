local lu = ...
local O = assert(loadfile("tests/fixtures/native_observer.lua"))().Bind(lu)
local B = assert(loadfile("tests/fixtures/viewport_repair.lua"))().Bind({ check = O.Check, eq = lu.assertEquals })
local Surface = assert(loadfile("tests/fixtures/viewport_surface.lua"))()
local F = assert(loadfile("tests/fixtures/core_validation.lua"))()
local T = {}
local required = {
    "SetScrollChild",
    "GetScrollChild",
    "SetVerticalScroll",
    "GetVerticalScroll",
    "GetVerticalScrollRange",
    "UpdateScrollChildRect",
}
local function nativePath(f)
    O.Scope(function(set)
        set(f.env, "IsShiftKeyDown", function()
            return true
        end)
        f.ui.statusArea.scripts.OnEnter(f.ui.statusArea)
        local found = false
        for _, line in ipairs(f.env.GameTooltip.lines) do
            found = found or line == "Scroll path: native recycled viewport"
        end
        O.Check(found, "source refusal retains native capability diagnostic")
    end)
end
local function parity(hook)
    local f = B.New(13, { professions = true })
    local legacy = B.New(13, { professions = true }, true)
    local families, count = {}, 0
    for _, row in ipairs(f.ui.rows) do
        if not families[row.professionFamily] then
            families[row.professionFamily], count = true, count + 1
        end
    end
    lu.assertEquals(count, 13, "thirteen authored profession families")
    for _, w in ipairs(f.ui.widgets) do
        lu.assertEquals(#w.cells, 14, "complete fourteen-cell row")
        lu.assertEquals(#w.bars, 8, "complete eight tree slots")
        for _, key in ipairs({ "Accessory1", "Accessory2", "Tool" }) do
            O.Check(w.cells[f.ns.ViewModel.index[key]].itemIcon, "three gear surfaces")
        end
    end
    if hook then
        hook(f)
    end
    Surface.Equivalent(f.rowSurface(), legacy.rowSurface(), lu.assertEquals, O.Check)
    f.ui:ScrollTo(1)
    O.Frame(f)
    local destination = B.New(13, { professions = true, initialOffset = 1 }, true)
    Surface.Equivalent(f.rowSurface(), destination.rowSurface(), lu.assertEquals, O.Check)
    for _, row in ipairs(f.ui.rows) do
        if row.id == 2908 or row.id == 2911 then
            lu.assertEquals(row.cells[f.ns.ViewModel.index.Moxie], "—")
            lu.assertEquals(not not row.enchantMissing, row.id == 2908)
        end
    end
    for _, view in ipairs({ f, destination }) do
        view.ui.options.attention = "Missing enchant"
        view.ui:Refresh()
        view.settle()
    end
    local cooking, fishing = false, false
    for _, row in ipairs(f.ui.rows) do
        cooking, fishing = cooking or row.id == 2908, fishing or row.id == 2911
    end
    O.Check(cooking, "Cooking retains missing enchant")
    lu.assertFalse(fishing, "Fishing excluded from missing enchant")
end
function T.test_all_professions_complete_surfaces_and_secondary_filters()
    parity()
end
function T.test_unsupported_schema_nested_metatable_and_seventeen_options_decline()
    local schema = B.New(1, { schema1 = true })
    lu.assertEquals(schema.ui.viewport.kind, "Frame")
    lu.assertEquals(#schema.ui.widgets, 12)
    lu.assertNil(schema.ui.completed, "schema1 direct legacy path")
    local nested = B.New(13, { options = { extension = { safe = "legacy" } } })
    lu.assertEquals(nested.ui.viewport.kind, "Frame")
    lu.assertEquals(#nested.ui.widgets, 12, "nested-option legacy roster remains explicit")
    O.Check(nested.ui.completed or nested.ui.presentation, "inherited nested-options guard remains explicit")
    lu.assertEquals(nested.ui.options.extension.safe, "legacy", "nested options remain unflattened")
    -- User-approved N03-only read-only witness: this original classification
    -- cannot be distinguished through public decline/recovery behavior.
    local foundNative = false
    for i = 1, 100 do
        local name, value = debug.getupvalue(nested.ui.Render, i)
        if not name then
            break
        end
        if name == "native" then
            foundNative = true
            O.Check(type(value) == "table", "approved nested-options native witness must exist")
            O.Check(not value.capabilityRetired, "unsupported nested options are not a broken API")
            break
        end
    end
    O.Check(foundNative, "missing approved named native witness for N03 nested-options classification")
    local meta = B.New(0)
    meta.ui.options = setmetatable({}, {})
    meta.ui:ScrollTo(1)
    O.Check(not meta.ui:ActionsReady() or meta.ui.viewport.kind == "Frame")
    local options = {}
    for i = 1, 17 do
        options["extra" .. i] = i
    end
    local over = B.New(13, { options = options })
    lu.assertEquals(over.ui.viewport.kind, "Frame")
    O.Check(over.ui.completed and not over.ui.retained)
end
for _, name in ipairs(required) do
    local key = name
    T["test_required_method_identity_" .. key] = function()
        local f = B.New(48)
        O.Scope(function(set)
            local old = f.ui.viewport[key]
            set(f.ui.viewport, key, function(...)
                return old(...)
            end)
            O.Wheel(f)
            O.Frame(f)
            lu.assertEquals(f.ui.viewport.kind, "Frame", "replaced native identity declines")
        end)
    end
end
function T.test_delayed_current_ack_is_owned()
    local f = B.New(48)
    O.Scope(function(set)
        set(f.env.nativeControl, "delay", true)
        O.Wheel(f)
        O.Frame(f)
        lu.assertEquals(f.ui.offset, 3)
        lu.assertEquals(f.ui.viewport.kind, "ScrollFrame")
    end)
    for _, event in ipairs(f.env.nativeControl.queue) do
        event[1](unpack(event, 2))
    end
    lu.assertEquals(f.ui.viewport.kind, "ScrollFrame")
end
for name, value in pairs({ fractional = 0.5, nan = 0 / 0, infinite = math.huge, external = 28 }) do
    local offset = value
    T["test_unowned_offset_" .. name] = function()
        local f = B.New(48)
        f.ui.viewport.vertical = offset
        f.ui.viewport.scripts.OnVerticalScroll(f.ui.viewport, offset)
        lu.assertEquals(f.ui.viewport.kind, "Frame", "unowned physical offset refused")
    end
end
local function drift(mode, hook)
    local f = B.New(48)
    local sf, w = f.ui.viewport, f.ui.widgets[1]
    O.Scope(function(set)
        if mode == "serial" or mode == "revision" then
            set(f.collector, mode, f.collector[mode] + 1)
        elseif mode == "fresh" then
            set(f.collector, "fresh", {})
        elseif mode == "options" or mode == "guid" then
            set(
                f.ui.options,
                mode == "guid" and "currentPlayerGUID" or "attention",
                mode == "guid" and "different" or "Moxie"
            )
        elseif mode == "row" then
            set(w.row, "guid", "different")
        elseif mode == "roster" then
            set(f.ui.widgets, 1, f.ui.widgets[2])
        elseif mode == "binding" then
            set(w.nativeSlot, "generation", w.nativeSlot.generation + 1)
        else
            local r = w.row
            O.Check(f.ns.Storage.Apply(f.collector.db, { guid = r.guid, name = r.name, realm = r.realm }, {
                skillLineID = r.id,
                parentID = f.ns.Data.expansions[r.id].parentID,
                profession = r.professionFamily,
                expansionID = 11,
            }, { unspent = f.ns.Core.Observation("observed", 7, 201, "drift") }, 201, "fixture"))
        end
        f.ui:ScrollTo(3)
        O.Frame(f)
        if hook then
            hook(f)
        end
        O.Check(f.ui.retained or not f.ui.completed, "unsafe source cannot publish")
        lu.assertEquals(f.ui.offset, 0, "source drift rejects destination")
        lu.assertIs(f.ui.viewport, sf, "source drift is not API retirement")
        nativePath(f)
    end)
    f.ui:Refresh()
    f.settle()
    lu.assertIs(f.ui.viewport, sf, "restored source reuses native viewport")
    O.Check(f.ui.completed and not f.ui.retained, "restored source recovers")
    nativePath(f)
end
for _, value in ipairs({
    "serial",
    "revision",
    "fresh",
    "store",
    "options",
    "guid",
    "token",
    "row",
    "roster",
    "binding",
}) do
    local mode = value
    T["test_data_drift_" .. mode] = function()
        drift(mode)
    end
end
local function corrupt(mode, hook)
    local f = B.New(48)
    local row = f.ui.rows[1]
    local token = f.ns.Storage.Token(f.collector.db, row.guid, row.id)
    local g = f.root.characters[row.guid].professions[row.id].active
    if mode == "record" then
        g.fields.skill.last.value.skillLevel = -1
    else
        local found
        for key, field in pairs(g.fields) do
            if key:match("^tree:") then
                local path = f.root.catalogs[field.last.value.catalog].definition.paths[1]
                if mode == "catalogue" then
                    path.capacity = -1
                else
                    path.unexpected = function() end
                end
                found = true
                break
            end
        end
        O.Check(found, "actual selected catalogue corrupted")
    end
    lu.assertEquals(
        f.ns.Storage.Token(f.collector.db, row.guid, row.id),
        token,
        "unchanged token cannot certify corrupted graph"
    )
    local unchanged = F.Unchanged(lu, f.root)
    f.ui:Render()
    if hook then
        hook(f)
    end
    O.Check(f.ui.retained or not f.ui.completed, "corrupt selected source refused")
    for _, w in ipairs(f.ui.widgets) do
        O.Check(
            not w.shown or not w.cells[f.ns.ViewModel.index.Name].currentDot.shown,
            "corrupt source has no unsafe dot"
        )
        O.Check(
            not w.shown or not w.cells[f.ns.ViewModel.index.Concentration].estimate.shown,
            "corrupt source has no unsafe prediction"
        )
    end
    unchanged()
end
for _, value in ipairs({ "record", "catalogue", "raw" }) do
    local mode = value
    T["test_unchanged_token_corruption_" .. mode] = function()
        corrupt(mode)
    end
end
function T.test_faults_complete_hidden_surface_source_refusal_and_prediction()
    local hooks = {}
    O.Kill("N03 hidden surface", function(set)
        set(hooks, "surface", function(f)
            f.ui.widgets[1].cells[f.ns.ViewModel.index.Tool].qualityIcon:SetWidth(99)
        end)
    end, function()
        parity(hooks.surface)
    end, "surface.rows.1.cells.7.qualityIcon.width")
    O.Kill("N03 accepted drift destination", function(set)
        set(hooks, "drift", function(f)
            f.ui.offset = 3
        end)
    end, function()
        drift("serial", hooks.drift)
    end, "source drift rejects destination")
    O.Kill("N03 corrupted source dot", function(set)
        set(hooks, "corrupt", function(f)
            local w = f.ui.widgets[1]
            w:Show()
            w.cells[f.ns.ViewModel.index.Name].currentDot:Show()
        end)
    end, function()
        corrupt("record", hooks.corrupt)
    end, "corrupt source has no unsafe dot")
end
return { TestNativeQualification = T }
