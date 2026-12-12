local lu = ...
local F = assert(loadfile("tests/fixtures/cooking_enchant.lua"))()
local T, Sensitivity = {}, {}

-- Independent oracle, never enumerate implementation data to manufacture expectations.
local tuples = {
    { 2913, 773, 13, "crafting" },
    { 2909, 333, 9, "crafting" },
    { 2906, 171, 3, "crafting" },
    { 2907, 164, 1, "crafting" },
    { 2910, 202, 8, "crafting" },
    { 2914, 755, 12, "crafting" },
    { 2915, 165, 2, "crafting" },
    { 2918, 197, 7, "crafting" },
    { 2912, 182, 4, "gathering" },
    { 2916, 186, 6, "gathering" },
    { 2917, 393, 11, "gathering" },
    { 2908, 185, 5, "cooking" },
    { 2911, 356, 10, "fishing" },
}
local function identity(t)
    return { skillLineID = t[1], parentID = t[2], profession = t[3], expansionID = 11 }
end
local function policies(ns)
    local count = 0
    for _ in pairs(ns.Data.expansions) do
        count = count + 1
    end
    lu.assertEquals(count, 13, "exact policy inventory")
    for _, t in ipairs(tuples) do
        local cap = ns.Data.Capabilities(identity(t))
        local secondary = t[4] == "cooking" or t[4] == "fishing"
        lu.assertNotNil(cap, "exact tuple supported " .. t[1])
        lu.assertEquals(cap.roles.tool, true, "independent Tool role " .. t[1])
        lu.assertEquals(cap.primary, not secondary, "primary policy " .. t[1])
        lu.assertEquals(cap.concentration, t[4] == "crafting", "concentration policy " .. t[1])
        lu.assertEquals(cap.knowledgeMode, secondary and "not_applicable" or "enabled", "knowledge policy " .. t[1])
        lu.assertEquals(cap.moxieMode, secondary and "not_applicable" or "enabled", "moxie policy " .. t[1])
        lu.assertEquals(
            cap.enchantAttentionMode,
            t[4] == "fishing" and "pending" or "enabled",
            "attention policy " .. t[1]
        )
    end
end
local function rejected(ns)
    for _, t in ipairs(tuples) do
        for _, key in ipairs({ "skillLineID", "parentID", "profession", "expansionID" }) do
            local bad = identity(t)
            bad[key] = 999
            lu.assertNil(ns.Data.Capabilities(bad), "mismatched tuple " .. t[1] .. ":" .. key)
        end
    end
end
local function detached(ns)
    for _, t in ipairs(tuples) do
        local i = identity(t)
        local cap = ns.Data.Capabilities(i)
        local expected = F.Copy(cap)
        cap.enchantAttentionMode = "bad"
        cap.roles.tool = false
        cap.slotRoles[999] = "tool"
        local again = ns.Data.Capabilities(i)
        lu.assertEquals(again.enchantAttentionMode, expected.enchantAttentionMode, "detached outer capability")
        lu.assertEquals(again.roles, expected.roles, "detached nested roles")
        lu.assertEquals(again.slotRoles, expected.slotRoles, "detached nested slots")
        lu.assertNotIs(again, cap, "new capability table")
        lu.assertNotIs(again.roles, cap.roles, "new roles table")
        lu.assertNotIs(again.slotRoles, cap.slotRoles, "new slots table")
    end
end
local function slots(ns)
    local cooking = ns.Data.Capabilities(identity(tuples[12]))
    local fishing = ns.Data.Capabilities(identity(tuples[13]))
    lu.assertEquals(cooking.slotRoles, { [26] = "tool", [27] = "accessory1" }, "Cooking slots")
    lu.assertEquals(fishing.slotRoles, { [28] = "tool" }, "Fishing rod only")
    lu.assertEquals(cooking.roles, { tool = true, accessory1 = true, accessory2 = false }, "Cooking roles")
    lu.assertEquals(fishing.roles, { tool = true, accessory1 = false, accessory2 = false }, "Fishing roles")
    lu.assertEquals(cooking.enchantAttentionMode, "enabled", "Cooking attention")
    lu.assertEquals(fishing.enchantAttentionMode, "pending", "Fishing attention")
end

function T:setUp()
    self.ns = F.Capabilities()
    lu.assertNil(self.ns.Collectors, "Data-only fixture")
    lu.assertNil(self.ns.Core, "no whole-addon registration")
    local other = F.Capabilities()
    lu.assertNotIs(self.ns.Data, other.Data, "compiled chunks never share module tables")
    lu.assertNotIs(self.ns.Data.expansions, other.Data.expansions, "fresh mutable policy metadata")
end
function T:testAllThirteenExactPolicies()
    policies(self.ns)
end
function T:testMismatchedIdentityTupleRejected()
    rejected(self.ns)
end
function T:testCapabilitiesAreDetachedIncludingNestedRolesAndSlots()
    detached(self.ns)
end
function T:testCookingAndFishingSlotPolicies()
    slots(self.ns)
end

function Sensitivity:testPolicyAndCopyFaultsAreRejected()
    local ns = F.Capabilities()
    local real = ns.Data.Capabilities
    F.Kill(lu, "F01", ns.Data, "Capabilities", function(i)
        local cap = real(i)
        if cap and i.skillLineID == 2911 then
            cap.enchantAttentionMode = "enabled"
        end
        return cap
    end, function()
        policies(ns)
    end, "attention policy 2911")
    for _, tuple in ipairs(tuples) do
        ns = F.Capabilities()
        real = ns.Data.Capabilities
        F.Kill(lu, "M1:tool:" .. tuple[1], ns.Data, "Capabilities", function(i)
            local cap = real(i)
            if cap and i.skillLineID == tuple[1] then
                cap.roles.tool = false
            end
            return cap
        end, function()
            policies(ns)
        end, "independent Tool role " .. tuple[1])
    end
    for _, key in ipairs({ "skillLineID", "parentID", "profession", "expansionID" }) do
        ns = F.Capabilities()
        real = ns.Data.Capabilities
        F.Kill(lu, "F02:" .. key, ns.Data, "Capabilities", function(i)
            local fixed = F.Copy(i)
            if fixed[key] == 999 then
                fixed[key] = identity(tuples[1])[key]
            end
            return real(fixed)
        end, function()
            rejected(ns)
        end, "mismatched tuple 2913:" .. key)
    end
    for _, part in ipairs({ "outer", "roles", "slotRoles" }) do
        ns = F.Capabilities()
        real = ns.Data.Capabilities
        local cached
        local marker = part == "outer" and "detached outer capability"
            or part == "roles" and "detached nested roles"
            or "detached nested slots"
        F.Kill(lu, "F03:" .. part, ns.Data, "Capabilities", function(i)
            local cap = real(i)
            if not cached then
                cached = cap
            end
            if part == "outer" then
                return cached
            end
            cap[part] = cached[part]
            return cap
        end, function()
            detached(ns)
        end, marker)
    end
end

return { TestProfessionCapabilities = T, TestProfessionCapabilitiesSensitivity = Sensitivity }
