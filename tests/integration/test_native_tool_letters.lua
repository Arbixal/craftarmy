local lu = ...
local H = assert(loadfile("tests/fixtures/cooking_enchant.lua"))()
local Repair = assert(loadfile("tests/fixtures/viewport_repair.lua"))()
local Surface = assert(loadfile("tests/fixtures/viewport_surface.lua"))()
local function check(value, why)
    lu.assertTrue(not not value, why)
end
local B = Repair.Bind({ check = check, eq = lu.assertEquals })
local T = {}
local gathering = { [2912] = true, [2916] = true, [2917] = true }

local function letters(native)
    lu.assertEquals(native.state.at, 200, "authored native epoch")
    local craftingCount, gatheringCount = 0, 0
    for _, w in ipairs(native.ui.widgets) do
        local row = w.row
        if row then
            -- Cooking/Fishing deliberately have no intrinsic stat in this fixture.
            local expected = row.id == 2908 or row.id == 2911
            expected = not expected and (gathering[row.id] and "F" or "R") or nil
            lu.assertEquals(row.gear.tool.toolLetter, expected, "independent intrinsic source letter")
            local cell = w.cells[native.ns.ViewModel.index.Tool]
            lu.assertEquals(cell.statLetter.text, expected or "", "positive intrinsic Tool letter")
            lu.assertEquals(cell.statLetter.shown, expected ~= nil, "intrinsic letter visibility")
            lu.assertEquals(cell.statBacking.shown, expected ~= nil, "intrinsic backing visibility")
            if expected then
                lu.assertEquals(
                    row.gear.tool.value.toolStat.value,
                    gathering[row.id] and "Finesse" or "Resourcefulness",
                    "authored intrinsic source category"
                )
                check(B.Effective(cell.statLetter), "positive letter physically visible")
                check(B.Effective(cell.statBacking), "positive backing physically visible")
                if gathering[row.id] then
                    gatheringCount = gatheringCount + 1
                else
                    craftingCount = craftingCount + 1
                end
            end
        end
    end
    lu.assertEquals(craftingCount, 8, "all crafting sources")
    lu.assertEquals(gatheringCount, 2, "gathering sources in the twelve-row viewport")
end

local function positive(native, legacy)
    letters(native)
    lu.assertEquals(legacy.state.at, 200, "same authored legacy epoch")
    Surface.Equivalent(native.rowSurface(), legacy.rowSurface(), lu.assertEquals, check)
end

local function pair()
    return B.New(13, { professions = true, positiveLetters = true }),
        B.New(13, { professions = true, positiveLetters = true }, true)
end

local function killSetText(id, letter, replacement, body, marker)
    local rawMethod, resolvedMethod = rawget(letter, "SetText"), letter.SetText
    local function restored()
        lu.assertIs(rawget(letter, "SetText"), rawMethod, "exact SetText raw-slot restoration")
        lu.assertIs(letter.SetText, resolvedMethod, "exact SetText resolved-method restoration")
    end
    H.Kill(lu, id, letter, "SetText", replacement, body, marker, function()
        rawset(letter, "SetText", rawMethod)
        restored()
    end)
    restored()
end

function T.test_positive_crafting_and_gathering_letters_match_complete_legacy_surface()
    local native, legacy = pair()
    positive(native, legacy)
end

function T.test_native_only_omission_is_assertion_red_then_restored_green()
    local native, legacy = pair()
    positive(native, legacy)
    local legacySurface = legacy.rowSurface()
    local cell = native.ui.widgets[1].cells[native.ns.ViewModel.index.Tool]
    local original = cell.statLetter.SetText
    local omissions = 0
    killSetText("N07 native-only Tool omission", cell.statLetter, function(self, text)
        if text == "R" or text == "F" then
            omissions = omissions + 1
            return original(self, "")
        end
        return original(self, text)
    end, function()
        native.ui:Refresh()
        native.settle()
        letters(native)
        Surface.Equivalent(legacy.rowSurface(), legacySurface, lu.assertEquals, check)
    end, "positive intrinsic Tool letter")
    check(omissions > 0, "real native public widget write fault reached")
end

function T.test_assertion_failure_restores_inherited_settext_lookup_then_green()
    local f = B.New(1, { positiveLetters = true })
    local letter = f.ui.widgets[1].cells[f.ns.ViewModel.index.Tool].statLetter
    lu.assertNil(rawget(letter, "SetText"), "real Tool SetText starts inherited")
    local original = letter.SetText
    killSetText("N07 inherited SetText cleanup", letter, function(self)
        return original(self, "")
    end, function()
        letter:SetText("R")
        lu.assertEquals(letter.text, "R", "inherited Tool setter ordinary assertion")
    end, "inherited Tool setter ordinary assertion")
    lu.assertNil(rawget(letter, "SetText"), "no raw override after assertion failure and GREEN")
    lu.assertIs(letter.SetText, original, "inherited setter identity after GREEN")
end

for _, state in ipairs({ "unknown", "empty", "not_applicable" }) do
    local mode = state
    T["test_same_positive_tool_recycled_into_" .. mode] = function()
        local f = B.New(48, { positiveLetters = true, recycleLetter = mode })
        local w = f.ui.widgets[1]
        local row, slot = w.row, w.nativeSlot
        local generation = slot.generation
        local cell = w.cells[f.ns.ViewModel.index.Tool]
        lu.assertEquals(cell.statLetter.text, "R", "authored initial crafting letter")
        check(B.Effective(cell.statLetter) and B.Effective(cell.statBacking), "positive Tool physically visible")
        local recycled = false
        for target = 12, 36, 12 do
            f.ui:ScrollTo(target)
            B.Frame(f)
            if w.row and w.row ~= row and w.nativeSlot.generation > generation then
                if w.row.gear.tool.toolLetter == nil then
                    recycled = true
                    lu.assertEquals(w.row.gear.tool.state.status, mode, "actual recycled source state")
                    lu.assertIs(w.nativeSlot, slot, "same physical native slot")
                    lu.assertIs(w.cells[f.ns.ViewModel.index.Tool], cell, "same physical Tool cell")
                    lu.assertEquals(cell.statLetter.text, "", "recycled positive text cleared")
                    lu.assertFalse(cell.statLetter.shown, "recycled positive letter hidden")
                    lu.assertFalse(cell.statBacking.shown, "recycled positive backing hidden")
                    break
                end
            end
        end
        check(recycled, "actual positive physical Tool generation recycled into " .. mode)
    end
end

return { TestNativeToolLetters = T }
