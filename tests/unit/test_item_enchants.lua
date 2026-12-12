local lu = ...
local F = assert(loadfile("tests/fixtures/cooking_enchant.lua"))()
local T, Sensitivity = {}, {}
local links = { "item:123:0:0:0", "item:123::0:0" }
local positiveIds = { 8005, 7977, 987654 }
local longLink = "item:123:8005:0:0:0:0:0:0:0:0:0:2:42:43"
local neutral = "item:123:0:0:0:0:0:0:0:0:0:0:2:42:43"
local unknownInputs = {
    { name = "unready", link = links[1], ready = false },
    { name = "nil link", ready = true },
    { name = "malformed", link = "item:123:bad:0:0", ready = true },
    { name = "missing field", link = "item:123:", ready = true },
}
local function absence(ns)
    for _, link in ipairs(links) do
        for _, input in ipairs({ { typed = false }, {} }) do
            -- false/nil are both non-positive typed evidence; true is tested as conflict.
            local value = ns.Collectors.Enchant(link, input.typed, true)
            lu.assertEquals(value.status, "observed", "absence status")
            lu.assertEquals(value.present, false, "absence presence")
            lu.assertEquals(value.id, 0, "absence ID")
        end
    end
end
local function positives(ns)
    for _, id in ipairs(positiveIds) do
        local value = ns.Collectors.Enchant("item:123:" .. id .. ":0:0", false, true)
        lu.assertEquals(value.status, "observed", "positive status")
        lu.assertEquals(value.present, true, "positive presence " .. id)
        lu.assertEquals(value.id, id, "positive ID")
        lu.assertEquals(
            value.category,
            ({ [8005] = "Multicraft", [7977] = "Resourcefulness" })[id],
            "positive category"
        )
    end
end
local function conflicts(ns)
    for _, link in ipairs(links) do
        local value = ns.Collectors.Enchant(link, true, true)
        lu.assertEquals(value.status, "unknown", "conflict status")
        lu.assertNil(value.present, "conflict presence")
        lu.assertEquals(value.reason, "link/typed-line conflict", "conflict reason")
    end
end
local function unknown(ns)
    for _, input in ipairs(unknownInputs) do
        local value = ns.Collectors.Enchant(input.link, false, input.ready)
        lu.assertEquals(value.status, "unknown", "unknown status " .. input.name)
        lu.assertNil(value.present, "unknown presence " .. input.name)
    end
end
local function neutralLink(ns)
    lu.assertEquals(ns.Collectors.ToolStatLink(longLink), neutral, "neutral exact payload")
    lu.assertEquals(
        ns.Collectors.ToolStatLink("|cffaabbcc|H" .. longLink .. "|h[Fixture]|h|r"),
        neutral,
        "neutral wrapped payload"
    )
    lu.assertEquals(ns.Collectors.ToolStatLink("item:123::0:0"), "item:123:0:0:0", "neutral empty field")
    lu.assertNil(ns.Collectors.ToolStatLink("item:123:bad:0:0"), "neutral malformed")
    lu.assertNil(ns.Collectors.ToolStatLink(nil), "neutral nil")
end

function T:setUp()
    self.ns = F.Parsers()
    lu.assertNil(self.ns.Storage, "no storage for pure parser")
    lu.assertNil(self.ns.Dashboard, "no UI for pure parser")
    lu.assertNil(self.ns.SelfTests, "no production test registration")
    lu.assertNil(self.ns.Commands, "no production command registration")
end
function T:testZeroAndEmptyFieldsMeanObservedAbsence()
    absence(self.ns)
end
function T:testPositiveKnownAndUncataloguedEnchantIds()
    positives(self.ns)
end
function T:testTypedPositiveConflictDoesNotMeanAbsence()
    conflicts(self.ns)
end
function T:testUnreadyAndMalformedLinksStayUnknown()
    unknown(self.ns)
end
function T:testNeutralStatQueryChangesOnlyEnchantField()
    neutralLink(self.ns)
end

function Sensitivity:testParserAndNeutralLinkFaultsAreRejected()
    local faults = {
        {
            "F04",
            absence,
            "absence status",
            function(real, ...)
                local value = real(...)
                if value.present == false then
                    return { status = "unknown" }
                end
                return value
            end,
        },
        {
            "F05",
            positives,
            "positive presence 987654",
            function(real, ...)
                local value = real(...)
                if value.id == 987654 then
                    value.present = false
                end
                return value
            end,
        },
        {
            "F06",
            conflicts,
            "conflict status",
            function()
                return { status = "observed", present = false, id = 0 }
            end,
        },
    }
    for _, fault in ipairs(faults) do
        local ns = F.Parsers()
        local real = ns.Collectors.Enchant
        F.Kill(lu, fault[1], ns.Collectors, "Enchant", function(...)
            return fault[4](real, ...)
        end, function()
            fault[2](ns)
        end, fault[3])
    end
    for _, input in ipairs(unknownInputs) do
        local ns = F.Parsers()
        local real = ns.Collectors.Enchant
        F.Kill(lu, "F07:" .. input.name, ns.Collectors, "Enchant", function(link, typed, ready)
            if link == input.link and ready == input.ready then
                return { status = "observed", present = false, id = 0 }
            end
            return real(link, typed, ready)
        end, function()
            unknown(ns)
        end, "unknown status " .. input.name)
    end
    for _, mode in ipairs({ "original", "truncated" }) do
        local ns = F.Parsers()
        F.Kill(lu, "F08:" .. mode, ns.Collectors, "ToolStatLink", function(link)
            return mode == "original" and link or "item:123:0"
        end, function()
            neutralLink(ns)
        end, "neutral exact payload")
    end
end

return { TestItemEnchants = T, TestItemEnchantsSensitivity = Sensitivity }
