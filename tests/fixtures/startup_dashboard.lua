-- Synthetic host contracts, not Retail API/visual/performance evidence.
-- Import is lazy: no addon loads, storage, widgets, observers or cases at top level.
local fixture = {}
local chunks, cooking = {}, nil
local function support()
    cooking = cooking or assert(loadfile("tests/fixtures/cooking_enchant.lua"))()
    return cooking
end
local function namespace()
    local ns = {}
    local modules = {
        "Core",
        "Storage",
        "Data",
        "Knowledge",
        "Collectors",
        "Details",
        "ViewModel",
        "Dashboard",
    }
    for _, name in ipairs(modules) do
        chunks[name] = chunks[name] or assert(loadfile("CraftArmy/" .. name .. ".lua"))
        chunks[name]("CraftArmy", ns)
    end
    return ns
end
local function pack(...)
    return { n = select("#", ...), ... }
end

-- Eight independently authored profession patterns. IDs are identity, not localized labels.
-- Amounts/topology/items below are synthetic, NOT observed client fixtures or base-stat proof.
local professions = {
    { 2913, 773, 13, "Inscription", 3902 },
    { 2909, 333, 9, "Enchanting", 4056 },
    { 2906, 171, 3, "Alchemy", 4030 },
    { 2907, 164, 1, "Blacksmithing", 3750 },
    { 2910, 202, 8, "Engineering", 3903 },
    { 2914, 755, 12, "Jewelcrafting", 3989 },
    { 2915, 165, 2, "Leatherworking", 4085 },
    { 2918, 197, 7, "Tailoring", 3736 },
}

local function tree(id, currency, purchased)
    local path = id * 10
    return {
        id = id,
        name = "Synthetic tree " .. id,
        root = path,
        complete = true,
        purchased = purchased,
        capacity = 10,
        coverage = { discovered = 1, captured = 1, limit = false },
        accountingPolicy = "native-rank-reconciled-v1",
        accountingEvidence = {
            currencyID = currency,
            spent = 20,
            quantity = 7,
            totalPurchased = 20,
            sourcePin = "297d7aaaa736f346b3e036f38ee088eaf7f8c07f",
        },
        currenciesComplete = true,
        currencies = { { traitCurrencyID = currency, quantity = 7, spent = 20 } },
        paths = {
            {
                id = path,
                name = "Synthetic path " .. path,
                purchased = purchased,
                capacity = 10,
                locked = false,
                available = true,
                children = {},
                childrenComplete = true,
                metadataComplete = true,
                costRule = "unknown",
                spendCurrencyID = currency,
                unlockEntryID = path + 1,
                spendEntryID = path + 2,
                unlock = { type = 9, maxRanks = 1, entryCostComplete = true, entryCost = {} },
                spend = { type = 7, maxRanks = 10, entryCostComplete = true, entryCost = {} },
                costs = { { ID = currency, amount = 1 } },
                node = {
                    ID = path,
                    type = 1,
                    flags = 0,
                    isAvailable = true,
                    ranksPurchased = purchased + 1,
                    currentRank = purchased + 1,
                    activeRank = purchased + 1,
                    ranksIncreased = 0,
                    maxRanks = 11,
                    totalMaxRanks = 11,
                    activeEntry = { entryID = path + 2, rank = purchased },
                    nextEntry = purchased < 10 and { entryID = path + 2, rank = purchased + 1 } or nil,
                    entryIDs = { path + 1, path + 2 },
                    entryIDsWithCommittedRanks = { path + 1, path + 2 },
                    entryIDToRanksIncreased = { [path + 1] = 0, [path + 2] = 0 },
                },
            },
        },
    }
end

local function payload(ns, i)
    local p = professions[(i - 1) % #professions + 1]
    local who =
        { guid = "startup-" .. i, name = string.format("Startup%02d", i), realm = "Synthetic", classToken = "MAGE" }
    local identity = { skillLineID = p[1], parentID = p[2], profession = p[3], expansionID = 11, name = p[4] }
    local obs = {}
    local function observed(key, value)
        obs[key] = ns.Core.Observation("observed", value, 100, "TR06 explicit synthetic payload")
    end
    observed("skill", { skillLevel = 50 + i, maxSkillLevel = 100, skillModifier = 5 })
    observed("concentration", {
        id = 90000 + i,
        name = "Synthetic concentration",
        quantity = 400 + i,
        maxQuantity = 1000,
        rechargingCycleDurationMS = i <= 2 and 1000 or 0,
        rechargingAmountPerCycle = i <= 2 and 1 or 0,
    })
    observed("moxie", { id = 91000 + i, name = "Synthetic moxie", quantity = 700 + i })
    observed("unspent", 7)
    observed("slots", { complete = true, indices = { 20, 21, 22 } })
    for n, role in ipairs({ "tool", "accessory1", "accessory2" }) do
        local item = 92000 + i * 10 + n
        local gear = {
            role = role,
            slot = 19 + n,
            exists = true,
            metadataReady = true,
            itemID = item,
            link = "item:" .. item .. ":7977:0:0",
            icon = item,
            rarity = 3,
            rarityStatus = "observed",
            rank = 3,
            rankStatus = "observed",
            statsStatus = "observed",
            stats = { ITEM_MOD_MULTICRAFT_SHORT = 8, ITEM_MOD_RESOURCEFULNESS_SHORT = 11 },
            enchant = { status = "observed", present = true, id = 7977, category = "Resourcefulness" },
            itemExpansion = {
                status = "observed",
                value = 11,
                observedAt = 100,
                attemptedAt = 100,
                source = "C_Item.GetItemInfo",
            },
        }
        if role == "tool" then
            gear.toolStat = {
                status = "observed",
                value = "Multicraft",
                observedAt = 100,
                attemptedAt = 100,
                source = "C_Item.GetItemStats:unenchant-link-v1",
            }
        end
        observed(role, gear)
    end
    local index = {}
    -- One/four/eight trees exercise shown and hidden physical slots, including slot8.
    local count = ({ 4, 8, 1, 4, 1, 4, 1, 4 })[(i - 1) % 8 + 1]
    for n = 1, count do
        local id = 6000 + n
        index[n] = { id = id, name = "Synthetic tree " .. id, root = id * 10 }
        observed("tree:" .. id, tree(id, p[5], n % 3 + 1))
    end
    observed("knowledgeIndex", index)
    observed("knowledgeRaw", { tabsComplete = true, tabs = {} })
    observed("environment", { version = "synthetic", locale = "enUS" })
    return who, identity, obs
end

-- H09 legacy rendering projection, transcribed from the approved 4S source table.
-- Independent of the rich patterns above; NOT the historical scanner/full tree topology.
-- Columns: skill line, parent, family, trait currency, Moxie currency.
local legacyProfessions = {
    { 2913, 773, 13, 3902, 3261 },
    { 2909, 333, 9, 4056, 3258 },
    { 2906, 171, 3, 4030, 3256 },
    { 2907, 164, 1, 3750, 3257 },
    { 2914, 755, 12, 3989, 3262 },
    { 2910, 202, 8, 3903, 3259 },
    { 2915, 165, 2, 4085, 3263 },
    { 2918, 197, 7, 3736, 3266 },
}
local legacyTabs = {
    { 1122, 1124, 1182, 1125 },
    { 1155, 1154, 1153, 1152 },
    { 1140, 1142, 1144, 1143 },
    { 1068, 1069, 1075, 1076 },
    { 1138, 1136, 1139, 1137 },
    { 1131, 1176, 1132, 1133 },
    { 1158, 1157, 1159, 1156 },
    { 1067, 1070, 1071, 1072 },
}
local legacyPurchased = {
    { 0, 50, 214, 0 },
    { 83, 120, 120, 120 },
    { 170, 141, 90, 0 },
    { 80, 33, 0, 180 },
    { 73, 0, 150, 0 },
    { 103, 0, 70, 30 },
    { 73, 250, 0, 0 },
    { 0, 130, 80, 86 },
}
local legacyCapacity = {
    { 270, 70, 270, 260 },
    { 270, 140, 120, 120 },
    { 170, 170, 90, 90 },
    { 105, 120, 345, 205 },
    { 120, 310, 150, 194 },
    { 225, 165, 90, 90 },
    { 120, 250, 250, 150 },
    { 300, 130, 80, 150 },
}
local function legacyTree(id, currency, purchased, capacity, total)
    local path = id * 10
    -- One representative branch, not a claim to reproduce native unlock/cost topology.
    return {
        id = id,
        name = "Budget tree " .. id,
        root = path,
        complete = true,
        purchased = purchased,
        capacity = capacity,
        coverage = { discovered = 1, captured = 1, limit = false },
        accountingPolicy = "native-rank-reconciled-v1",
        accountingEvidence = {
            currencyID = currency,
            spent = total,
            quantity = 0,
            totalPurchased = total,
            sourcePin = "297d7aaaa736f346b3e036f38ee088eaf7f8c07f",
        },
        currenciesComplete = true,
        currencies = { { traitCurrencyID = currency, quantity = 0, spent = total } },
        paths = {
            {
                id = path,
                name = "Budget path " .. path,
                purchased = purchased,
                capacity = capacity,
                locked = false,
                available = true,
                children = {},
                childrenComplete = true,
                metadataComplete = true,
                costRule = "unknown",
                spendCurrencyID = currency,
                unlockEntryID = path + 1,
                spendEntryID = path + 2,
                unlock = { type = 9, maxRanks = 1, entryCostComplete = true, entryCost = {} },
                spend = { type = 7, maxRanks = capacity, entryCostComplete = true, entryCost = {} },
                costs = { { ID = currency, amount = 1 } },
                node = {
                    ID = path,
                    type = 1,
                    flags = 0,
                    isAvailable = true,
                    ranksPurchased = purchased + 1,
                    currentRank = purchased + 1,
                    activeRank = purchased + 1,
                    ranksIncreased = 0,
                    maxRanks = capacity + 1,
                    totalMaxRanks = capacity + 1,
                    activeEntry = purchased == 0 and { entryID = path + 1, rank = 1 }
                        or { entryID = path + 2, rank = purchased },
                    nextEntry = purchased < capacity and { entryID = path + 2, rank = purchased + 1 } or nil,
                    entryIDs = { path + 1, path + 2 },
                    entryIDsWithCommittedRanks = { path + 1, path + 2 },
                    entryIDToRanksIncreased = { [path + 1] = 0, [path + 2] = 0 },
                },
            },
        },
    }
end
local function legacyPayload(ns, i)
    local pattern = (i - 1) % 8 + 1
    local p = legacyProfessions[pattern]
    local who = { guid = "u22-" .. i, name = "Fixture", realm = "Fixture", classToken = "MAGE" }
    local identity = {
        skillLineID = p[1],
        parentID = p[2],
        profession = p[3],
        expansionID = 11,
        name = pattern == 1 and "Inscription" or ("Écriture 静かな手 " .. p[1]),
    }
    local obs = {}
    local function observed(key, value)
        obs[key] = ns.Core.Observation("observed", value, 100, "TR06 legacy render-demand projection")
    end
    observed("skill", { skillLevel = 0, maxSkillLevel = 100, skillModifier = 40 })
    local concentration = { id = 50001, quantity = 0, maxQuantity = 1000 }
    if pattern == 1 then
        concentration.rechargingCycleDurationMS, concentration.rechargingAmountPerCycle = 1000, 1
    end
    observed("concentration", concentration)
    observed("moxie", { id = p[5], quantity = 0 })
    observed("unspent", 0)
    observed("slots", { complete = true, indices = { 22, 20, 21 } })
    for n, role in ipairs({ "tool", "accessory1", "accessory2" }) do
        local slot = 19 + n
        local gear = {
            role = role,
            slot = slot,
            exists = true,
            metadataReady = true,
            itemID = 90000 + slot,
            link = "item:" .. (90000 + slot) .. ":0:0:0",
            icon = 1234,
            rarity = 3,
            rarityStatus = "observed",
            rank = 5,
            rankStatus = "observed",
            quality = { quality = 5, iconSmall = "fixture-atlas" },
            statsStatus = "observed",
            stats = { ITEM_MOD_MULTICRAFT_SHORT = 152, ITEM_MOD_RESOURCEFULNESS_SHORT = 12 },
            enchant = { status = "observed", present = true, id = 7977, category = "Resourcefulness" },
            itemExpansion = {
                status = "observed",
                value = 11,
                observedAt = 100,
                attemptedAt = 100,
                source = "C_Item.GetItemInfo",
            },
        }
        if role == "tool" then
            gear.toolStat = {
                status = "observed",
                value = "Multicraft",
                observedAt = 100,
                attemptedAt = 100,
                source = "C_Item.GetItemStats:unenchant-link-v1",
            }
        end
        observed(role, gear)
    end
    local index, total = {}, 0
    for _, purchased in ipairs(legacyPurchased[pattern]) do
        total = total + purchased
    end
    for n, id in ipairs(legacyTabs[pattern]) do
        index[n] = { id = id, name = "Budget tree " .. id, root = id * 10 }
        observed("tree:" .. id, legacyTree(id, p[4], legacyPurchased[pattern][n], legacyCapacity[pattern][n], total))
    end
    observed("knowledgeIndex", index)
    observed("knowledgeRaw", { tabsComplete = true, tabs = {} })
    observed("environment", { version = "fixture-version", build = "fixture-build", locale = "fixture-locale" })
    return who, identity, obs
end

-- Explicit ScrollFrame overlay on the frozen exported widget helper. No private reads.
local function widgets(lu, e, f)
    support().Widgets(lu, e)
    local m = getmetatable(e.UIParent).__index
    function m:SetParent(parent)
        -- Refuse the real row migration AFTER the native fault, never initial setup.
        if f.mode == "migration" and f.faults > 0 and self.cells and #self.cells == 14 then
            f.parentRefusals = f.parentRefusals + 1
            return
        end
        self.parent = parent
    end
    function m:GetParent()
        return self.parent
    end
    for _, name in ipairs({ "Show", "Hide" }) do
        local original, shown = m[name], name == "Show"
        m[name] = function(w)
            local changed = w.shown ~= shown
            original(w)
            if changed and w.scripts["On" .. name] then
                w.scripts["On" .. name](w)
            end
        end
    end
    local create = e.CreateFrame
    local function invoke(w, key, body, ...)
        f.nativeCalls = f.nativeCalls + 1
        f.nativeTrace[#f.nativeTrace + 1] = key
        if f.beforeNative then
            f.beforeNative(w, key, ...)
        end
        return body(...)
    end
    local function event(w, key, ...)
        if w.scripts[key] then
            w.scripts[key](w, ...)
        end
    end
    e.CreateFrame = function(kind, name, parent, template)
        local w = create(kind, name, parent)
        f.createdFrames[#f.createdFrames + 1] = w
        if kind == "ScrollFrame" then
            f.nativeFrames[#f.nativeFrames + 1] = w
            f.templates[#f.templates + 1] = template or false
            w.vertical = 0
            function w:SetScrollChild(child)
                return invoke(self, "SetScrollChild", function()
                    self.child = child
                    child:SetParent(self)
                end)
            end
            function w:GetScrollChild()
                return invoke(self, "GetScrollChild", function()
                    return self.child
                end)
            end
            function w:GetVerticalScrollRange()
                return invoke(self, "GetVerticalScrollRange", function()
                    return f.nativeRange ~= nil and f.nativeRange
                        or math.max(0, (self.child and self.child.height or 0) - self.height)
                end)
            end
            function w:GetVerticalScroll()
                return invoke(self, "GetVerticalScroll", function()
                    return self.vertical
                end)
            end
            function w:UpdateScrollChildRect()
                return invoke(self, "UpdateScrollChildRect", function()
                    local range = math.max(0, (self.child and self.child.height or 0) - self.height)
                    if self.range ~= range then
                        self.range = range
                        event(self, "OnScrollRangeChanged", 0, range)
                    end
                end)
            end
            function w:SetVerticalScroll(value)
                return invoke(self, "SetVerticalScroll", function()
                    local v =
                        math.max(0, math.min(math.max(0, (self.child and self.child.height or 0) - self.height), value))
                    if self.vertical ~= v then
                        self.vertical = v
                        event(self, "OnVerticalScroll", v)
                    end
                end)
            end
            if f.mode == "decline" then
                w.GetScrollChild = false
            end
        end
        return w
    end
end

function fixture.Frame(f)
    local ui = f.ui
    if ui.frame.scripts.OnUpdate then
        ui.frame.scripts.OnUpdate(ui.frame, 0.016)
    end
end
function fixture.Settle(lu, f)
    local frames = 0
    while f.ui.buildJob do
        frames = frames + 1
        lu.assertTrue(frames < 20000, "bounded actual build driver")
        local driver = f.ui.buildDriver
        lu.assertEquals(type(driver and driver.scripts.OnUpdate), "function", "actual scheduled source build")
        driver.scripts.OnUpdate(driver, 0.016)
    end
end

local function rowCount(size)
    if size == nil then
        return 17
    end
    assert(size == 17 or size == 48 or size == 96, "synthetic row count must be 17, 48 or 96")
    return size
end

local function newFixture(lu, mode, inject, size, makePayload, guid)
    size = rowCount(size)
    local f = {
        size = size,
        ns = namespace(),
        mode = mode or "healthy",
        nativeFrames = {},
        templates = {},
        nativeTrace = {},
        nativeCalls = 0,
        faults = 0,
        faultStages = {},
        readbackFaults = 0,
        parentRefusals = 0,
        acquisition = 0,
        jobs = 0,
        jobObservations = {},
        clockReads = 0,
        admissions = {},
        revisionReads = 0,
        createdFrames = {},
        state = { at = 200, guid = guid, combat = false },
        tokens = {},
    }
    local ns = f.ns
    f.db, f.root = ns.Storage.New()
    for i = 1, size do
        local who, identity, observations = makePayload(ns, i)
        local applied, why = ns.Storage.Apply(f.db, who, identity, observations, 100, "TR06 synthetic")
        lu.assertNotNil(applied, "explicit payload accepted: " .. tostring(why))
        f.tokens[i] = {
            guid = who.guid,
            id = identity.skillLineID,
            value = ns.Storage.Token(f.db, who.guid, identity.skillLineID),
        }
    end
    local revision = ns.Storage.Revision
    -- Genuine pre-capture pass-through provider. No replacement q/reader/owner/guard bypass.
    ns.Storage.Revision = function(...)
        local result = pack(revision(...))
        if f.inAdmission then
            f.revisionReads = f.revisionReads + 1
            if f.boundary then
                f.boundary("Revision", "return")
            end
        end
        return unpack(result, 1, result.n)
    end
    f.revisionProvider = ns.Storage.Revision
    local newJob = ns.ViewModel.NewBuildJob
    ns.ViewModel.NewBuildJob = function(...)
        f.jobs = f.jobs + 1
        f.jobObservations[#f.jobObservations + 1] = { clockReads = f.clockReads, now = select(4, ...) }
        return newJob(...)
    end
    local admit = ns.Dashboard.AdmitStartupRecovery
    ns.Dashboard.AdmitStartupRecovery = function(q, owner, flatEqual, matches, combat, collector)
        local trace = {
            q = q,
            owner = owner,
            ownerAtEntry = owner(),
            reader = q.revisionReader,
            flatCalls = 0,
            matchesCalls = 0,
            clockReadsBefore = f.clockReads,
        }
        f.admissions[#f.admissions + 1] = trace
        local function adapter(fn, name)
            return function(...)
                local result = pack(fn(...))
                trace[name .. "Calls"] = trace[name .. "Calls"] + 1
                if f.boundary then
                    f.boundary(name == "flat" and "flatEqual" or "matches", "return")
                end
                if inject and not trace.injected then
                    trace.injected = name
                    inject(f, trace, name)
                end
                return unpack(result, 1, result.n)
            end
        end
        f.inAdmission = true
        -- Clear observation window even on a propagated dependency error; assertions live outside.
        local result =
            pack(pcall(admit, q, owner, adapter(flatEqual, "flat"), adapter(matches, "matches"), combat, collector))
        f.inAdmission = false
        trace.clockReads = f.clockReads - trace.clockReadsBefore
        trace.qUnchanged = trace.q == q
        trace.ownerUnchanged = trace.owner == owner
        trace.returned, trace.result = result[1], result[2]
        if not result[1] then
            error(result[2], 0)
        end
        return unpack(result, 2, result.n)
    end
    local st = f.state
    f.env = {
        UnitGUID = function()
            return st.guid
        end,
        InCombatLockdown = function()
            return st.combat
        end,
        C_ClassColor = {
            GetClassColor = function()
                return { r = 0.25, g = 0.5, b = 0.75 }
            end,
        },
    }
    widgets(lu, f.env, f)
    f.collector = { db = f.db, fresh = {}, serial = 0, revision = 0, reason = "TR06 explicit synthetic saved input" }
    function f.collector:Now()
        f.clockReads = f.clockReads + 1
        return st.at
    end
    for _, key in ipairs({ "Scan", "Request", "Context" }) do
        f.collector[key] = function()
            f.acquisition = f.acquisition + 1
            error("forbidden acquisition " .. key)
        end
    end
    local rootUnchanged = support().Unchanged(lu, f.root, "saved root identity including initial UI build")
    local freshUnchanged = support().Unchanged(lu, f.collector.fresh, "fresh identity including initial UI build")
    f.ui = ns.Dashboard.New(f.env, f.collector)
    f.beforeNative = function(w, key)
        if key == "UpdateScrollChildRect" and f.mode == "persistent" and f.faults > 0 then
            f.faults = f.faults + 1
            error("TR06 persistent native fault")
        end
        local rich = f.ui.publishing and #f.ui.rows == size and w.child and w.child.height > 28
        if rich and key == "GetVerticalScrollRange" and (f.mode == "stale" or f.mode == "deferred") then
            f.readbackFaults = f.readbackFaults + 1
            f.nativeRange = 0
        end
        if
            f.faults == 0
            and key == "UpdateScrollChildRect"
            and (
                (rich and (f.mode == "throw" or f.mode == "persistent" or f.mode == "migration" or f.mode == "invalid"))
                or (f.mode == "incomplete" and not f.ui.completed)
            )
        then
            f.faults = f.faults + 1
            f.faultStages[#f.faultStages + 1] = {
                completed = f.ui.completed ~= nil,
                publishing = f.ui.publishing == true,
                rows = f.ui.rows and #f.ui.rows or nil,
            }
            if f.mode == "invalid" then
                f.collector.db = { rejectedSyntheticHandle = true }
            end
            error("TR06 completed-publication native fault")
        end
    end
    f.ui:Toggle()
    fixture.Settle(lu, f)
    if f.mode == "deferred" then
        f.nativeRange, f.beforeNative = nil, nil
        f.deferredReleased = true
    end
    rootUnchanged()
    freshUnchanged()
    f.physicalRows = {}
    for _, w in ipairs(f.createdFrames) do
        if w.cells and #w.cells == 14 then
            f.physicalRows[#f.physicalRows + 1] = w
        end
    end
    f.savedChecks = {
        rootUnchanged,
        freshUnchanged,
        support().Unchanged(lu, f.ui.options, "options identity"),
    }
    f.savedOptions, f.savedFresh = f.ui.options, f.collector.fresh
    return f
end

function fixture.New(lu, mode, inject, size)
    return newFixture(lu, mode, inject, size, payload, "startup-1")
end

function fixture.NewLegacyBudget(lu, mode, size, qualifyInput)
    assert(type(qualifyInput) == "function", "legacy budget requires independent input qualification")
    assert(size == 48 or size == 96, "legacy budget row count must be 48 or 96")
    assert(
        mode == "throw" or mode == "persistent" or mode == "stale" or mode == "deferred" or mode == "decline",
        "legacy budget mode must be a recovery fault or decline"
    )
    local function qualifiedPayload(ns, ordinal)
        local character, identity, observations = legacyPayload(ns, ordinal)
        qualifyInput(ordinal, character, identity, observations)
        return character, identity, observations
    end
    return newFixture(lu, mode, nil, size, qualifiedPayload, "u22-1")
end

function fixture.Verify(lu, f)
    for _, check in ipairs(f.savedChecks) do
        check()
    end
    lu.assertIs(f.ui.options, f.savedOptions, "options reference")
    lu.assertIs(f.collector.fresh, f.savedFresh, "fresh reference")
    lu.assertEquals(f.acquisition, 0, "zero acquisition")
    for _, t in ipairs(f.tokens) do
        lu.assertIs(f.ns.Storage.Token(f.db, t.guid, t.id), t.value, "all saved tokens unchanged")
    end
end

-- Purpose-specific checks for tests whose authored INPUT replaces fresh/options references.
-- Verify itself is never disabled/rebaselined; original root and original fresh stay protected.
function fixture.VerifyKnownData(lu, f)
    f.savedChecks[1]()
    f.savedChecks[2]()
    lu.assertEquals(f.acquisition, 0, "zero acquisition after deliberate input")
    for _, t in ipairs(f.tokens) do
        lu.assertIs(f.ns.Storage.Token(f.db, t.guid, t.id), t.value, "unaffected saved token")
    end
end

function fixture.RawSnapshot(lu, value, marker)
    local records = {}
    local function visit(t)
        if type(t) ~= "table" or records[t] then
            return
        end
        local r = { meta = getmetatable(t), entries = {} }
        records[t] = r
        for k, v in next, t do
            r.entries[k] = v
            visit(k)
            visit(v)
        end
    end
    visit(value)
    return function()
        for t, r in next, records do
            lu.assertTrue(rawequal(getmetatable(t), r.meta), marker .. " raw metatable")
            for k, v in next, r.entries do
                lu.assertTrue(rawequal(rawget(t, k), v), marker .. " raw edge")
            end
            for k in next, t do
                lu.assertTrue(rawget(r.entries, k) ~= nil, marker .. " raw added edge")
            end
        end
    end
end

-- Q1 controlled dependency adapters; only public interfaces, no debug/private observation.
-- Revision and flat/matches adapters above are installed before ticket capture.
function fixture.Boundaries(f, callback, insideNow)
    local restores = {}
    local clockReturned = false
    local function wrap(object, key, name, call)
        local original = object[key]
        restores[#restores + 1] = function()
            object[key] = original
        end
        object[key] = function(...)
            if f.inAdmission and call then
                callback(name, "call")
            end
            if f.inAdmission and insideNow and name == "clock-callback" then
                insideNow()
            end
            local result = pack(original(...))
            if f.inAdmission then
                if name == "clock-callback" then
                    clockReturned = true
                end
                if not call and (name ~= "clock-validation" or clockReturned) then
                    callback(name, "return")
                end
            end
            return unpack(result, 1, result.n)
        end
    end
    f.boundary = callback
    wrap(f.ui.frame, "IsShown", "visibility")
    wrap(f.env, "InCombatLockdown", "combat")
    wrap(f.ns.Storage, "Check", "Check", true)
    wrap(f.collector, "Now", "clock-callback")
    wrap(f.ns.Core, "Integer", "clock-validation")
    return function()
        f.boundary = nil
        for i = #restores, 1, -1 do
            restores[i]()
        end
    end
end

function fixture.Idle(lu, f)
    local jobs, admissions = f.jobs, #f.admissions
    for _ = 1, 300 do
        fixture.Frame(f)
    end
    lu.assertEquals(f.jobs, jobs, "no idle source build")
    lu.assertEquals(#f.admissions, admissions, "no idle ticket retry")
    fixture.Verify(lu, f)
end

function fixture.Contained(lu, f)
    lu.assertFalse(f.ui:ActionsReady() == true, "unsafe pool interaction gate")
    for _, w in ipairs(f.physicalRows) do
        lu.assertTrue(not w.shown or (w.parent and not w.parent.shown), "failed migration physical containment")
    end
end

-- Compare actual rendered properties; object roles only translate cross-instance identities.
-- No removal/normalisation of hidden dimensions, colors, fonts, values or movement histories.
function fixture.Surface(ui)
    local roles, out =
        { [ui.viewport] = "viewport", [ui.frame] = "frame" },
        { range = ui.rowRange.text, selection = ui.selection.text, rows = {} }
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
    local function role(w, name)
        if w then
            roles[w] = name
        end
    end
    for i, w in ipairs(ui.widgets) do
        role(w, "row" .. i)
        role(w.bg, "row" .. i .. ".bg")
        for col, cell in ipairs(w.cells) do
            local name = "row" .. i .. ".cell" .. col
            role(cell, name)
            for _, part in ipairs(parts) do
                role(cell[part], name .. "." .. part)
            end
            if cell.bar then
                role(cell.bar:GetStatusBarTexture(), name .. ".bar.texture")
                role(cell.bar.background, name .. ".bar.background")
            end
            if cell.enchantBadge then
                role(cell.enchantBadge.backing, name .. ".badge.back")
                role(cell.enchantBadge.label, name .. ".badge.label")
            end
        end
        for n, b in ipairs(w.bars) do
            local name = "row" .. i .. ".tree" .. n
            role(b, name)
            role(b:GetStatusBarTexture(), name .. ".texture")
            role(b.background, name .. ".background")
            role(b.label, name .. ".label")
        end
    end
    local function value(v)
        if type(v) ~= "table" then
            return v
        end
        if roles[v] then
            return roles[v]
        end
        assert(not v.kind, "unmapped widget in complete surface")
        local t = {}
        for k, x in pairs(v) do
            t[k] = value(x)
        end
        return t
    end
    local function snap(w)
        if not w then
            return false
        end
        local t = {}
        for _, key in ipairs({
            "kind",
            "text",
            "shown",
            "width",
            "height",
            "value",
            "minimum",
            "maximum",
            "texture",
            "atlas",
            "font",
            "points",
            "style",
        }) do
            t[key] = value(w[key])
        end
        return t
    end
    for i, w in ipairs(ui.widgets) do
        local row = { key = w.row and w.row.key, frame = snap(w), bg = snap(w.bg), cells = {}, trees = {} }
        out.rows[i] = row
        for col, cell in ipairs(w.cells) do
            local t = { frame = snap(cell) }
            for _, part in ipairs(parts) do
                t[part] = snap(cell[part])
            end
            if cell.bar then
                t.barTexture, t.barBackground = snap(cell.bar:GetStatusBarTexture()), snap(cell.bar.background)
            end
            if cell.enchantBadge then
                t.badgeBacking, t.badgeLabel = snap(cell.enchantBadge.backing), snap(cell.enchantBadge.label)
            end
            row.cells[col] = t
        end
        for n, b in ipairs(w.bars) do
            row.trees[n] = {
                frame = snap(b),
                texture = snap(b:GetStatusBarTexture()),
                background = snap(b.background),
                label = snap(b.label),
            }
        end
    end
    return out
end

function fixture.Tooltips(lu, f)
    local ui, e, out = f.ui, f.env, {}
    local previousShift = e.IsShiftKeyDown
    local function probe(w)
        local result = {}
        for _, shift in ipairs({ false, true }) do
            e.IsShiftKeyDown = function()
                return shift
            end
            local tip = e.GameTooltip
            tip:Hide()
            tip:ClearLines()
            tip.style.SetOwner = nil
            if w.scripts.OnEnter then
                w.scripts.OnEnter(w)
            end
            result[shift and "Shift" or "normal"] = {
                lines = support().Copy(tip.lines),
                link = tip.link,
                shown = tip.shown,
                owner = tip.style.SetOwner and tip.style.SetOwner[1] == w or false,
            }
            if w.scripts.OnLeave then
                w.scripts.OnLeave(w)
            end
        end
        return result
    end
    -- Restore even when a tooltip/assertion fails. The ordinary caller asserts after callbacks.
    local ok, why = pcall(function()
        for i, w in ipairs(ui.widgets) do
            lu.assertIs(w.row, ui.rows[ui.offset + i], "destination row binding")
            local result = { cells = {}, trees = {} }
            out[i] = result
            lu.assertEquals(#w.cells, 14, "all fourteen cells")
            for col, cell in ipairs(w.cells) do
                result.cells[col] = probe(cell)
            end
            lu.assertEquals(#w.bars, 8, "all eight physical tree slots")
            for n, b in ipairs(w.bars) do
                local treeValue = w.row and w.row.trees[n]
                lu.assertIs(b.tree, treeValue, "exact destination tree binding")
                lu.assertEquals(b.shown, treeValue ~= nil, "hidden/visible tree slot")
                result.trees[n] = probe(b)
            end
        end
    end)
    e.IsShiftKeyDown = previousShift
    if not ok then
        error(why, 0)
    end
    return out
end

-- Shared case bodies are instantiated lazily. Each suite owns its mutable fixture facade;
-- sensitivity replacement of New/Boundaries/NewOriginal never changes this base or a peer.
function fixture.Suite(lu, size)
    size = rowCount(size)
    local F = {}
    for key, value in pairs(fixture) do
        F[key] = value
    end
    F.New = function(assertions, mode, inject)
        return fixture.New(assertions, mode, inject, size)
    end
    local T = {}
    -- Equal historical warning priorities: current GUID first, then lexical GUID tie-break.
    -- Only authored input GUIDs participate, never model rows or rendered output.
    local defaultOrder = {}
    for i = 1, size do
        defaultOrder[i] = i
    end
    table.sort(defaultOrder, function(a, b)
        if a == 1 or b == 1 then
            return a == 1 and b ~= 1
        end
        return "startup-" .. a < "startup-" .. b
    end)

    local function contains(lines, text)
        for _, line in ipairs(lines) do
            if line:find(text, 1, true) then
                return true
            end
        end
        return false
    end
    local function ready(f)
        local ui = f.ui
        lu.assertNotNil(ui.completed, "completed saved view")
        lu.assertFalse(ui.retained, "normal nonretained saved view")
        lu.assertNil(ui.buildJob, "source build settled")
        lu.assertFalse(ui.publishing == true, "publication settled")
        lu.assertTrue(ui:ActionsReady(), "normal row actions ready")
        lu.assertEquals(#ui.rows, size, "seventeen explicit saved rows")
        F.Verify(lu, f)
    end
    local function decorations(f, dots, cyan)
        local d, c, bars = 0, 0, 0
        for i, w in ipairs(f.ui.widgets) do
            lu.assertIs(w.row, f.ui.rows[f.ui.offset + i], "destination row binding")
            local cell = w.cells[10]
            -- Input-defined account order/amounts, not candidate row -> candidate bar parity.
            local ordinal, cap = defaultOrder[f.ui.offset + i], 1000
            local quantity = 400 + ordinal
            lu.assertEquals(w.row.guid, "startup-" .. ordinal, "independent destination GUID")
            lu.assertEquals(w.row.concentrationValue.quantity, quantity, "independent observed quantity")
            lu.assertEquals(w.row.concentrationValue.maxQuantity, cap, "independent concentration cap")
            lu.assertEquals(cell.bar.value, quantity / cap, "independent observed bar ratio")
            if cell.bar.shown then
                bars = bars + 1
            end
            if cell.estimate.shown then
                c = c + 1
            end
            if w.cells[1].currentDot.shown then
                d = d + 1
                lu.assertEquals(w.row.guid, "startup-1", "GUID qualified dot")
            end
        end
        lu.assertEquals({ d, c, bars }, { dots, cyan, 12 }, "GUID dots / supported cyan / observed bars")
    end

    function T:testImportIsLazyAndEveryRuntimeStateIsFresh()
        local loader = assert(loadfile("tests/fixtures/startup_dashboard.lua"))
        local captured = {}
        local helperAllowed = false
        setfenv(
            loader,
            setmetatable({
                loadfile = function(path)
                    -- Factory/facade qualification only: capture the public helper argument
                    -- without executing a case, addon or real sensitivity probe here.
                    assert(helperAllowed and path == "tests/fixtures/cooking_enchant.lua", "eager fixture import")
                    return function()
                        return {
                            Kill = function(_, _, object)
                                captured[#captured + 1] = object
                            end,
                        }
                    end
                end,
            }, { __index = _G })
        )
        local lazy = loader()
        lu.assertEquals(type(lazy.New), "function", "lazy import needs no addon/helper execution")
        local first, second = lazy.Suite(lu, size), lazy.Suite(lu, size)
        local firstTests, secondTests =
            first.TestStartupDashboardQualification, second.TestStartupDashboardQualification
        lu.assertNotIs(first, second, "fresh suite tables")
        lu.assertNotIs(firstTests, secondTests, "fresh method tables")
        local count = 0
        for name, method in pairs(firstTests) do
            count = count + 1
            lu.assertEquals(type(secondTests[name]), "function", "same method identity in independent suite")
            lu.assertNotIs(method, secondTests[name], "fresh case closures")
        end
        lu.assertEquals(count, 194, "preserved method identities without test inflation")
        local defaultSuite = lazy.Suite(lu)
        lu.assertEquals(type(defaultSuite.TestStartupDashboardQualification), "table", "lazy default suite")
        for _, invalid in ipairs({ 0, "17" }) do
            lu.assertFalse(pcall(lazy.Suite, lu, invalid), "reject invalid suite size without fallback")
            lu.assertFalse(
                pcall(lazy.New, lu, "decline", nil, invalid),
                "reject invalid fixture size before addon load"
            )
        end
        helperAllowed = true
        firstTests:testActualClockRefusalAssertionKillsPublicIntegerFaultAndRestores()
        secondTests:testActualClockRefusalAssertionKillsPublicIntegerFaultAndRestores()
        helperAllowed = false
        lu.assertEquals(#captured, 2, "two own fixture facades observed through helper argument")
        local own, peer = captured[1], captured[2]
        lu.assertNotIs(own, peer, "fresh per-suite fixture facade")
        lu.assertNotIs(own, lazy, "facade is not base fixture")
        local ownNew, ownBoundary, ownOriginal = own.New, own.Boundaries, own.NewOriginal
        local peerNew, peerBoundary, peerOriginal = peer.New, peer.Boundaries, peer.NewOriginal
        local baseNew, baseBoundary = lazy.New, lazy.Boundaries
        own.New, own.Boundaries, own.NewOriginal = false, false, "own-only"
        local isolated = peer.New == peerNew
            and peer.Boundaries == peerBoundary
            and peer.NewOriginal == peerOriginal
            and lazy.New == baseNew
            and lazy.Boundaries == baseBoundary
            and lazy.NewOriginal == nil
        own.New, own.Boundaries, own.NewOriginal = ownNew, ownBoundary, ownOriginal
        lu.assertTrue(isolated, "New/Boundaries/NewOriginal replacements isolated and restored")
        local a, b = F.New(lu, "decline"), F.New(lu, "decline")
        local modules = {
            "Core",
            "Storage",
            "Data",
            "Knowledge",
            "Collectors",
            "Details",
            "ViewModel",
            "Dashboard",
        }
        for _, key in ipairs(modules) do
            lu.assertNotIs(a.ns[key], b.ns[key], "fresh module " .. key)
        end
        for _, key in ipairs({ "SelfTests", "Commands", "KnowledgeCheck" }) do
            lu.assertNil(a.ns[key], "minimal modules " .. key)
        end
        for _, key in ipairs({ "db", "root", "collector", "ui", "env", "state", "tokens", "admissions" }) do
            lu.assertNotIs(a[key], b[key], "fresh fixture " .. key)
        end
        lu.assertNotIs(a.ui.widgets[1], b.ui.widgets[1], "fresh widgets")
        lu.assertNotIs(a.tokens[1].value, b.tokens[1].value, "fresh private storage token")
        a.state.at, a.env.GameTooltip.link = 999, "only a"
        lu.assertEquals(b.state.at, 200, "clock isolation")
        lu.assertNil(b.env.GameTooltip.link, "tooltip isolation")
        F.Verify(lu, a)
        F.Verify(lu, b)
    end

    function T:testRichPayloadAndTooltipsAreIndependentlyNonblank()
        local f = F.New(lu, "decline")
        ready(f)
        decorations(f, 1, 2)
        local row, second = f.ui.rows[1], f.ui.rows[2]
        lu.assertEquals(row.guid, "startup-1", "independent row identity")
        lu.assertEquals(row.cells[1], "Startup01", "independent character label")
        lu.assertEquals(row.cells[2], "Synthetic", "independent realm label")
        lu.assertEquals(row.cells[3], "Inscription", "independent profession label")
        lu.assertEquals({ row.id, row.professionFamily }, { 2913, 13 }, "independent profession identity")
        lu.assertEquals(row.cells[4], "51/100", "independent observed skill")
        lu.assertEquals(row.cells[10], "401/1000", "independent concentration")
        lu.assertEquals(row.cells[11], "701", "independent moxie")
        lu.assertEquals(row.cells[13], "7", "independent unspent knowledge")
        for column = 1, 14 do
            lu.assertFalse(row.notApplicableColumns[column] == true, "craft field applicability " .. column)
            if column ~= 12 then -- Knowledge is rendered by inline trees, not a text placeholder.
                lu.assertTrue(type(row.cells[column]) == "string" and #row.cells[column] > 0, "rich cell " .. column)
            end
        end
        lu.assertEquals(#row.trees, 4, "first pattern four trees")
        lu.assertEquals(#second.trees, 8, "second pattern reaches eighth physical tree slot")
        lu.assertEquals(#f.ui.rows[3].trees, 1, "third pattern hides seven tree slots")
        for _, role in ipairs({ "accessory1", "accessory2", "tool" }) do
            local gear = row.gear[role]
            lu.assertNotNil(gear, "rich equipment role")
            lu.assertTrue(gear.value.enchant.present, "positive enchant, not unknown or missing")
            lu.assertEquals(gear.value.enchant.id, 7977, "independent positive enchant ID")
            lu.assertTrue(gear.enchanted, "positive enchant badge model")
            lu.assertEquals(gear.value.itemExpansion.value, 11, "independent item expansion")
            lu.assertEquals(gear.value.itemExpansion.source, "C_Item.GetItemInfo", "item metadata provenance")
        end
        lu.assertEquals(row.gear.tool.value.toolStat.value, "Multicraft", "independent intrinsic Tool category")
        lu.assertEquals(row.gear.tool.value.stats.ITEM_MOD_MULTICRAFT_SHORT, 8, "synthetic observed total")
        lu.assertEquals(row.trees[1].name, "Synthetic tree 6001", "independent tree label")
        lu.assertEquals(row.trees[1].purchased, 2, "independent purchased ranks")
        lu.assertEquals(row.trees[1].capacity, 10, "independent tree capacity")
        local tips = F.Tooltips(lu, f)
        -- Normal summary is branch name/ranks; Shift adds the tree title and provenance.
        lu.assertTrue(contains(tips[1].trees[1].normal.lines, "Synthetic path 60010: 2/10"), "nonblank tree summary")
        lu.assertTrue(contains(tips[1].trees[1].Shift.lines, "Synthetic tree 6001"), "Shift tree title")
        -- Detailed diagnostics use the path ID and personal lock state, not its summary name.
        lu.assertTrue(
            contains(tips[1].trees[1].Shift.lines, "Path 60010: 2/10; lock=false; availability=true"),
            "nonblank detailed path"
        )
        lu.assertTrue(
            contains(tips[1].trees[1].Shift.lines, "TR06 explicit synthetic payload"),
            "Shift tree observation provenance"
        )
        lu.assertTrue(
            contains(
                tips[1].trees[1].Shift.lines,
                "Shared currency 3902: spent 20; compared ONCE to profession total 20"
            ),
            "independent shared knowledge accounting"
        )
        lu.assertTrue(contains(tips[1].cells[10].normal.lines, "401"), "concentration tooltip observation")
        lu.assertTrue(
            contains(tips[1].cells[10].Shift.lines, "TR06 explicit synthetic payload"),
            "Shift field provenance"
        )
        lu.assertEquals(tips[1].cells[7].normal.link, "item:92011:7977:0:0", "correct item tooltip link")
        lu.assertTrue(tips[1].cells[7].normal.owner, "item tooltip owner")
        lu.assertNil(tips[1].trees[1].normal.link, "tree never inherits item link")
        lu.assertTrue(tips[1].trees[1].normal.owner, "tree tooltip owner")
        lu.assertFalse(tips[3].trees[8].normal.shown, "hidden slot has no tooltip")
        lu.assertNil(f.env.IsShiftKeyDown, "probe restores Shift API")
        F.Verify(lu, f)
    end

    function T:testHealthyNativeOverflowAndSetupDeclineDoNotArmRecovery()
        local healthy, decline = F.New(lu, "healthy"), F.New(lu, "decline")
        ready(healthy)
        ready(decline)
        lu.assertEquals(healthy.ui.viewport.kind, "ScrollFrame", "healthy native viewport")
        lu.assertEquals(#healthy.physicalRows, 16, "native physical pool from own created widget objects")
        lu.assertEquals(#healthy.ui.widgets, 12, "native visible roster")
        lu.assertTrue(#healthy.ui.rows > #healthy.physicalRows, "seventeen crosses sixteen pool slots")
        lu.assertTrue(healthy.nativeFrames[1].range > 0, "positive native overflow")
        lu.assertEquals(healthy.templates, { false }, "template-free native creation")
        lu.assertEquals(decline.ui.viewport.kind, "Frame", "setup decline legacy viewport")
        lu.assertEquals(#decline.ui.widgets, 12, "legacy visible rows")
        healthy.ui:ScrollTo(3)
        F.Frame(healthy)
        lu.assertEquals(healthy.ui.offset, 3, "real native scroll input")
        lu.assertIs(healthy.ui.widgets[1].row, healthy.ui.rows[4], "native destination binding")
        F.Tooltips(lu, healthy)
        healthy.ui:ScrollTo(0)
        F.Frame(healthy)
        lu.assertEquals(healthy.ui.offset, 0, "real native return scroll input")
        lu.assertIs(healthy.ui.widgets[1].row, healthy.ui.rows[1], "native return destination binding")
        for _, f in ipairs({ healthy, decline }) do
            F.Idle(lu, f)
            lu.assertEquals(f.jobs, 1, "one initial source job only")
            lu.assertEquals(#f.admissions, 0, "no healthy/setup-decline admission")
        end
        print("SCENARIO N03.healthy PASS; SCENARIO N03.decline PASS")
    end

    local function recovery(mode)
        local auto, decline, manual = F.New(lu, mode), F.New(lu, "decline"), F.New(lu, mode)
        if mode == "throw" or mode == "persistent" then
            lu.assertEquals(auto.faults, 1, "completed publication fault reached")
            lu.assertEquals(auto.faultStages[1], { completed = true, publishing = true, rows = size }, "fault stage")
        else
            lu.assertTrue(auto.readbackFaults > 0, "completed publication zero-range readback reached")
            lu.assertEquals(auto.faults, 0, "readback refusal is not a thrown native method")
        end
        if mode == "deferred" then
            lu.assertTrue(auto.deferredReleased, "deferred range restored after first refusal")
            lu.assertNil(auto.nativeRange, "later native readback would now be healthy")
        elseif mode == "stale" then
            lu.assertEquals(auto.nativeRange, 0, "stale range remains installed")
        end
        lu.assertEquals(auto.jobs, 1, "only initial ordinary job before recovery frame")
        lu.assertEquals(#auto.admissions, 0, "no admission before next frame")
        lu.assertTrue(auto.ui.retained, "fault retains observed values")
        decorations(auto, 0, 0)
        local pool = auto.ui.widgets
        local beforeCalls = auto.nativeCalls
        local installedFault = auto.beforeNative
        F.Frame(auto)
        F.Settle(lu, auto)
        manual.ui:Refresh()
        F.Settle(lu, manual)
        decline.ui:Refresh()
        F.Settle(lu, decline)
        ready(auto)
        lu.assertIs(auto.ui.widgets, pool, "physical pool table retained after auto recovery")
        lu.assertEquals(auto.jobs, 2, "exactly one automatic ordinary source job")
        lu.assertEquals(#auto.admissions, 1, "genuine admission facade reached once")
        local trace = auto.admissions[1]
        lu.assertTrue(trace.ownerAtEntry, "original conjunction includes consumed ticket at facade entry")
        lu.assertTrue(trace.qUnchanged and trace.ownerUnchanged, "original q/owner forwarded unchanged")
        lu.assertIs(trace.reader, auto.revisionProvider, "actual pre-capture Revision identity")
        lu.assertTrue(trace.returned and trace.result, "actual policy admitted")
        lu.assertTrue(
            trace.flatCalls > 0 and trace.matchesCalls > 0 and auto.revisionReads > 0,
            "real callback delegates reached"
        )
        lu.assertEquals(auto.ui.viewport.kind, "Frame", "automatic permanent legacy recovery")
        for _, offset in ipairs({ 0, 3, 0 }) do
            for _, f in ipairs({ auto, decline, manual }) do
                f.ui:ScrollTo(offset)
                ready(f)
                lu.assertEquals(f.ui.offset, offset, "matching movement history")
            end
            lu.assertEquals(F.Surface(auto.ui), F.Surface(decline.ui), "full declined surface, no normalization")
            lu.assertEquals(F.Surface(auto.ui), F.Surface(manual.ui), "full manual-refresh surface, no normalization")
            lu.assertEquals(F.Tooltips(lu, auto), F.Tooltips(lu, decline), "all fourteen cells/eight trees vs decline")
            lu.assertEquals(F.Tooltips(lu, auto), F.Tooltips(lu, manual), "all fourteen cells/eight trees vs manual")
            if offset == 0 then
                decorations(auto, 1, 2)
            end
        end
        lu.assertEquals(auto.nativeCalls, beforeCalls, "retired native never invoked after failure")
        for _, w in ipairs(auto.ui.widgets) do
            lu.assertIs(w:GetParent(), auto.ui.viewport, "same migrated physical row parent")
        end
        F.Idle(lu, auto)
        lu.assertEquals(auto.jobs, 2, "no duplicate job after idle")
        lu.assertEquals(#manual.admissions, 0, "manual refresh cancels old ticket")
        if mode == "persistent" then
            lu.assertIs(auto.beforeNative, installedFault, "persistent fault stays installed")
            lu.assertEquals(auto.faults, 1, "persistent native trap never retried")
        end
        F.Idle(lu, decline)
        F.Idle(lu, manual)
        print(
            "QUALIFIED synthetic rows="
                .. size
                .. " nativePool=16 legacyRows=12 cells=14 treeSlots=8"
                .. " histories=0/3/0 autoJobs=2 acquisition=0"
        )
        print("SCENARIO N02." .. mode .. " PASS")
    end

    function T:testAutomaticRecoveryMatchesDeclineAndManualRefreshWithExactHistories()
        recovery("throw")
    end

    function T:testPersistentNativeFaultHasOneShotRichRecovery()
        recovery("persistent")
    end

    function T:testStaleReadbackHasOneShotRichRecovery()
        recovery("stale")
    end

    function T:testDeferredReadbackHasOneShotRichRecovery()
        recovery("deferred")
    end

    function T:testDelegatedFlatBoundaryPreservesActualNewRetainAndLaterLiveness()
        local f = F.New(lu, "throw", function(current, trace, name)
            if name == "flat" then
                current.ui:Retain("TR06 newer retain owner")
                trace.after = {
                    rows = current.ui.rows,
                    completed = current.ui.completed,
                    presentation = current.ui.presentation,
                    retained = current.ui.retained,
                }
            end
        end)
        F.Frame(f)
        local trace = f.admissions[1]
        lu.assertNotNil(trace, "genuine facade reached")
        lu.assertTrue(trace.ownerAtEntry, "consume conjunction before delegated action")
        lu.assertEquals(trace.injected, "flat", "delegated real flat closure return boundary reached")
        lu.assertTrue(trace.flatCalls > 0, "real flat closure delegated before action")
        lu.assertFalse(trace.result == true, "old continuation denied after actual newer Retain")
        lu.assertEquals(f.jobs, 1, "old continuation cannot create another source job")
        lu.assertIs(f.ui.rows, trace.after.rows, "newer rows preserved")
        lu.assertIs(f.ui.completed, trace.after.completed, "newer completed state preserved")
        lu.assertEquals(f.ui.presentation, trace.after.presentation, "newer presentation preserved")
        lu.assertEquals(f.ui.retained, trace.after.retained, "newer retain preserved")
        F.Idle(lu, f)
        f.ui:Refresh()
        F.Settle(lu, f)
        ready(f)
        f.ui:ScrollTo(3)
        F.Tooltips(lu, f)
        f.ui:ScrollTo(0)
        F.Verify(lu, f)
        print(
            "QUALIFIED dependency-injected flat return / actual newer Retain;"
                .. " assertions outside production pcalls; no private scalar equality claim"
        )
    end

    function T:testBindingAssertionRejectsCorruptionThenRestoresAndReruns()
        local f = F.New(lu, "decline")
        local helper = assert(loadfile("tests/fixtures/cooking_enchant.lua"))()
        local widget = f.ui.widgets[1]
        helper.Kill(lu, "QF01", widget, "row", f.ui.rows[2], function()
            F.Tooltips(lu, f)
        end, "destination row binding")
        lu.assertNil(f.env.IsShiftKeyDown, "error path restores Shift provider")
        ready(f)
    end

    local function failClosed(mode)
        local f = F.New(lu, mode)
        lu.assertEquals(f.faults, 1, "fail-closed native fault reached")
        lu.assertEquals(f.jobs, 1, "fail-closed initial source job only")
        lu.assertEquals(#f.admissions, 0, "fail-closed cannot arm an admission")
        lu.assertNotNil(f.faultStages[1], "complete fault-stage trace reached outside protected callback")
        lu.assertEquals(f.faultStages[1].completed, mode ~= "incomplete", "pre/post-completion fault distinction")
        if mode == "migration" then
            lu.assertTrue(f.parentRefusals > 0, "real SetParent migration refusal reached")
        elseif mode == "invalid" then
            lu.assertNotIs(f.collector.db, f.db, "source handle deliberately rejected")
            lu.assertFalse(f.ns.Storage.IsHandle(f.collector.db), "actual invalid handle")
            lu.assertNil(f.ui.completed, "invalid source has no completed observation")
            lu.assertEquals(#f.ui.rows, 0, "rejected view is not usable zero observations")
        end
        if mode ~= "incomplete" then
            F.Contained(lu, f)
        end
        F.Idle(lu, f)
        lu.assertEquals(f.jobs, 1, "fail-closed no later ordinary job")
        lu.assertEquals(#f.admissions, 0, "fail-closed no later admission")
        if mode ~= "incomplete" then
            F.Contained(lu, f)
        end
        print("SCENARIO N04." .. mode .. " PASS")
    end

    function T:testIncompleteNativeFailureNeverArmsRecovery()
        failClosed("incomplete")
    end

    function T:testFailedPhysicalMigrationStaysContainedAndNeverArms()
        failClosed("migration")
    end

    function T:testInvalidHandleDuringNativeFailureIsRejectedNotZero()
        failClosed("invalid")
    end

    function T:testOrdinaryRetainedNativeErrorNeverArmsRecovery()
        local f = F.New(lu, "healthy")
        f.ui:Retain("ordinary historical state")
        local reached = {}
        f.beforeNative = function(_, key)
            if key == "UpdateScrollChildRect" then
                reached[#reached + 1] = { publishing = f.ui.publishing == true, completed = f.ui.completed ~= nil }
                error("TR06 ordinary retained native fault")
            end
        end
        f.ui:Render()
        lu.assertEquals(
            reached,
            { { publishing = false, completed = true } },
            "retained error outside publication reached"
        )
        lu.assertTrue(f.ui.retained, "ordinary historical state remains retained")
        lu.assertEquals(#f.admissions, 0, "retained render error cannot arm")
        local nativeCalls = f.nativeCalls
        F.Idle(lu, f)
        lu.assertEquals(f.jobs, 1, "retained error cannot start another job")
        lu.assertEquals(#reached, 1, "retained native method never retried")
        lu.assertEquals(f.nativeCalls, nativeCalls, "retained retired native stays unused")
        f.ui:Refresh()
        F.Settle(lu, f)
        ready(f)
        print("SCENARIO N05.retained-error PASS")
    end

    function T:testGenuineSourceRejectionDoesNotRetireNativeCapability()
        local f = F.New(lu, "healthy")
        local viewport = f.ui.viewport
        f.collector.revision = 1
        f.ui:Render()
        lu.assertIs(f.ui.viewport, viewport, "source rejection preserves native viewport identity")
        lu.assertEquals(f.ui.viewport.kind, "ScrollFrame", "source rejection is not native capability evidence")
        lu.assertFalse(f.ui:ActionsReady() == true, "stale completed context gates interaction")
        F.Idle(lu, f)
        lu.assertEquals(f.collector.revision, 1, "newer collector source epoch preserved")
        lu.assertEquals(f.jobs, 1, "source rejection cannot add an automatic job")
        lu.assertEquals(#f.admissions, 0, "source rejection cannot arm an admission")
        f.ui:Refresh()
        F.Settle(lu, f)
        ready(f)
        lu.assertIs(f.ui.viewport, viewport, "explicit fresh context still uses original native viewport")
        f.ui:ScrollTo(3)
        F.Frame(f)
        lu.assertEquals(f.ui.offset, 3, "later native input remains live")
        F.Tooltips(lu, f)
        f.ui:ScrollTo(0)
        F.Frame(f)
        F.Verify(lu, f)
        print("SCENARIO N05.source-reject PASS")
    end

    function T:testEarlierHoverAllowsRecoveryButExplicitPendingJobSupersedesTicket()
        local f = F.New(lu, "throw")
        local cell = f.ui.widgets[1].cells[1]
        cell.scripts.OnEnter(cell)
        cell.scripts.OnLeave(cell)
        F.Frame(f)
        F.Settle(lu, f)
        ready(f)
        lu.assertEquals(f.jobs, 2, "ordinary earlier hover permits one automatic job")
        lu.assertEquals(#f.admissions, 1, "ordinary earlier hover permits one admission")
        lu.assertTrue(f.admissions[1].ownerAtEntry, "post-hover consume conjunction")
        F.Idle(lu, f)
        local pending = F.New(lu, "throw")
        pending.ui:Refresh()
        local job = pending.ui.buildJob
        lu.assertNotNil(job, "explicit ordinary source job is genuinely pending")
        lu.assertEquals(pending.jobs, 2, "explicit Refresh creates the sole second source job")
        F.Frame(pending)
        lu.assertIs(pending.ui.buildJob, job, "pending ordinary job owner survives frame")
        lu.assertEquals(pending.jobs, 2, "pending source job cannot receive duplicate startup job")
        lu.assertEquals(#pending.admissions, 0, "explicit pending Refresh cancelled old ticket")
        F.Settle(lu, pending)
        ready(pending)
        F.Idle(lu, pending)
        print("SCENARIO N05.hover-pending PASS")
    end

    function T:testFailClosedAndNoRetryAssertionsRejectFaultsRestoreAndRerun()
        local helper = assert(loadfile("tests/fixtures/cooking_enchant.lua"))()
        local migration = F.New(lu, "migration")
        helper.Kill(lu, "NF01", migration.ui, "ActionsReady", function()
            return true
        end, function()
            F.Contained(lu, migration)
        end, "unsafe pool interaction gate")
        F.Verify(lu, migration)
        local incomplete = F.New(lu, "incomplete")
        local original = incomplete.ui.frame.scripts.OnUpdate
        local entered = false
        helper.Kill(lu, "NF02", incomplete.ui.frame.scripts, "OnUpdate", function(w, elapsed)
            if original then
                original(w, elapsed)
            end
            if not entered then
                entered = true
                incomplete.ui:Refresh() -- A real extra job, not an edited observer counter.
                F.Settle(lu, incomplete)
            end
        end, function()
            F.Idle(lu, incomplete)
        end, "no idle source build")
        lu.assertTrue(entered, "intentional extra-public-job fault reached")
        ready(incomplete)
    end

    local function protected(body, cleanup)
        local ok, why = pcall(body)
        local cleaned, cleanupError = pcall(cleanup, ok)
        lu.assertTrue(cleaned, "test dependency cleanup: " .. tostring(cleanupError))
        if not ok then
            error(why, 0)
        end
    end

    local function accepted(f)
        local count = 0
        for _, trace in ipairs(f.admissions) do
            if trace.returned and trace.result == true then
                count = count + 1
            end
        end
        return count
    end

    local function idleAfterInput(f, verify)
        local jobs, attempts = f.jobs, #f.admissions
        for _ = 1, 300 do
            F.Frame(f)
        end
        lu.assertEquals(f.jobs, jobs, "no post-input idle job")
        lu.assertEquals(#f.admissions, attempts, "no post-input idle admission retry")
        verify()
    end

    local cancellationCauses = {
        "Refresh",
        "Retain",
        "StopBuild",
        "DropCompleted",
        "hide",
        "source",
        "fresh",
        "serial",
        "revision",
        "options-reference",
        "options-value",
        "GUID",
        "rows",
        "completed",
        "context",
        "viewport",
        "roster",
        "frame",
        "scroll-request",
        "offset",
        "write-epoch",
        "wrapped-Refresh",
        "wrapped-StartBuild",
        "combat",
    }

    local function cancellation(cause)
        local f = F.New(lu, "throw")
        local helper = assert(loadfile("tests/fixtures/cooking_enchant.lua"))()
        local oldOptions = helper.Copy(f.ui.options)
        local originalRefresh, originalStart = f.ui.Refresh, f.ui.StartBuild
        local opaque, target, targetValue = 0, nil, nil
        protected(function()
            if cause == "Refresh" then
                f.ui:Refresh()
                F.Settle(lu, f)
                ready(f)
            elseif cause == "Retain" then
                f.ui:Retain("new lifecycle retention")
            elseif cause == "StopBuild" then
                f.ui:StopBuild()
            elseif cause == "DropCompleted" then
                f.ui:DropCompleted()
            elseif cause == "hide" then
                f.ui.frame:Hide()
            elseif cause == "source" then
                f.collector.db = { deliberatelyInvalidInput = true }
            elseif cause == "fresh" then
                f.collector.fresh = {}
            elseif cause == "serial" or cause == "revision" then
                f.collector[cause] = 1
            elseif cause == "options-reference" then
                f.ui.options = helper.Copy(f.ui.options)
            elseif cause == "options-value" then
                f.ui.options.sortDescending = true
            elseif cause == "GUID" then
                f.ui.options.currentPlayerGUID = "other"
            elseif cause == "rows" or cause == "completed" or cause == "viewport" then
                f.ui[cause] = {}
                target, targetValue = cause, f.ui[cause]
            elseif cause == "context" then
                f.ui.completed.context = helper.Copy(f.ui.completed.context)
                target, targetValue = "context", f.ui.completed.context
            elseif cause == "roster" then
                f.ui.widgets = {}
                target, targetValue = "widgets", f.ui.widgets
            elseif cause == "frame" then
                f.ui.frame = {
                    scripts = f.ui.frame.scripts,
                    IsShown = function()
                        return true
                    end,
                }
                target, targetValue = "frame", f.ui.frame
            elseif cause == "scroll-request" then
                f.ui:ScrollTo(0)
            elseif cause == "offset" then
                f.ui.offset = 3
                target, targetValue = "offset", 3
            elseif cause == "write-epoch" then
                f.ui:Render()
            elseif cause == "wrapped-Refresh" then
                f.ui.Refresh = function(...)
                    opaque = opaque + 1
                    return originalRefresh(...)
                end
            elseif cause == "wrapped-StartBuild" then
                f.ui.StartBuild = function(...)
                    opaque = opaque + 1
                    return originalStart(...)
                end
            elseif cause == "combat" then
                f.state.combat = true
            else
                error("unknown cancellation input")
            end
            -- Validate exactly the authored input delta BEFORE taking post-input guards.
            local expectedOptions = helper.Copy(oldOptions)
            if cause == "options-value" then
                expectedOptions.sortDescending = true
            end
            if cause == "GUID" then
                expectedOptions.currentPlayerGUID = "other"
            end
            lu.assertEquals(f.ui.options, expectedOptions, "only named option input changed")
            if cause ~= "options-value" and cause ~= "GUID" then
                f.savedChecks[3]()
            end
            local source, fresh, options = f.collector.db, f.collector.fresh, f.ui.options
            local serial, revision = f.collector.serial, f.collector.revision
            local postOptions = F.RawSnapshot(lu, options, "post-input options graph")
            local postFresh = F.RawSnapshot(lu, fresh, "post-input fresh graph")
            local function verifyInput()
                F.VerifyKnownData(lu, f) -- Original root/fresh graph and every original token.
                postOptions()
                postFresh()
                lu.assertIs(f.collector.db, source, "post-input source reference preserved")
                lu.assertIs(f.collector.fresh, fresh, "post-input fresh reference preserved")
                lu.assertIs(f.ui.options, options, "post-input options reference preserved")
                lu.assertEquals(
                    { f.collector.serial, f.collector.revision },
                    { serial, revision },
                    "source epochs preserved"
                )
                if target == "context" then
                    lu.assertIs(f.ui.completed.context, targetValue, "authored new context preserved")
                elseif target then
                    lu.assertIs(f.ui[target], targetValue, "authored new public state preserved")
                end
            end
            local jobs = f.jobs
            lu.assertEquals(jobs, cause == "Refresh" and 2 or 1, "expected authored ordinary work only")
            F.Frame(f)
            lu.assertEquals(f.jobs, jobs, "cancelled ticket cannot start old job")
            lu.assertEquals(accepted(f), 0, "cancelled ticket cannot gain admission")
            lu.assertEquals(opaque, 0, "never invoke or bypass opaque public wrappers")
            verifyInput()
            idleAfterInput(f, verifyInput)
            print(
                "CANCEL N06."
                    .. cause
                    .. " facadeAttempts="
                    .. #f.admissions
                    .. " accepted="
                    .. accepted(f)
                    .. " jobsAtOldTick="
                    .. jobs
            )
            if
                cause == "Refresh"
                or cause == "Retain"
                or cause == "StopBuild"
                or cause == "DropCompleted"
                or cause == "serial"
                or cause == "revision"
                or cause == "scroll-request"
                or cause == "write-epoch"
            then
                f.ui:Refresh()
                F.Settle(lu, f)
                ready(f)
            end
            print("SCENARIO N06." .. cause .. " PASS")
        end, function()
            f.ui.Refresh, f.ui.StartBuild = originalRefresh, originalStart
            f.state.combat = false
        end)
    end

    for _, cause in ipairs(cancellationCauses) do
        local name = cause
        T["testCancellation_" .. name:gsub("-", "_")] = function()
            cancellation(name)
        end
    end

    function T:testSavedObservationAdvancesRealTokenAndPreservesUpdatedState()
        local f = F.New(lu, "throw")
        local S = f.ns.Storage
        local oldToken, oldRevision = S.Token(f.db, "startup-1", 2913), S.Revision(f.db)
        local unaffected, tokens, characters = {}, {}, {}
        local directory, catalogs, nextCatalog = f.root.characters, f.root.catalogs, f.root.nextCatalog
        for i = 2, size do
            local key = "startup-" .. i
            characters[i] = f.root.characters[key]
            unaffected[i] = F.RawSnapshot(lu, f.root.characters[key], "unaffected character " .. i)
            tokens[i] = f.tokens[i].value
        end
        local catalog = F.RawSnapshot(lu, f.root.catalogs, "generic update cannot change catalogues")
        local fresh = F.RawSnapshot(lu, f.collector.fresh, "saved update cannot change session map")
        local options = F.RawSnapshot(lu, f.ui.options, "saved update cannot change options")
        local applied, why = S.Apply(
            f.db,
            { guid = "startup-1", name = "Startup01", realm = "Synthetic", classToken = "MAGE" },
            { skillLineID = 2913, parentID = 773, profession = 13, expansionID = 11, name = "Inscription" },
            { unspent = f.ns.Core.Observation("observed", 37, 101, "TR06 intentional source update") },
            101,
            "TR06 synthetic"
        )
        lu.assertNotNil(applied, "authored valid same-handle observation: " .. tostring(why))
        local newToken = S.Token(f.db, "startup-1", 2913)
        lu.assertNotIs(newToken, oldToken, "real saved token advanced")
        lu.assertEquals(S.Revision(f.db), oldRevision + 1, "real storage revision advanced")
        local updated = F.RawSnapshot(lu, f.root, "post-WRITE saved graph must not revert")
        local function verifyUpdate()
            updated()
            catalog()
            fresh()
            options()
            lu.assertEquals(f.acquisition, 0, "saved update no acquisition")
            lu.assertIs(f.collector.db, f.db, "same collector handle after deliberate write")
            lu.assertIs(f.collector.fresh, f.savedFresh, "unaffected session reference preserved")
            lu.assertIs(f.ui.options, f.savedOptions, "unaffected options reference preserved")
            lu.assertIs(f.root.characters, directory, "unaffected character directory reference")
            lu.assertIs(f.root.catalogs, catalogs, "unaffected catalogue reference")
            lu.assertEquals(f.root.nextCatalog, nextCatalog, "generic update adds no catalogue")
            lu.assertIs(S.Token(f.db, "startup-1", 2913), newToken, "new token preserved, not old token restored")
            local active = S.Active(f.db, "startup-1", 2913)
            lu.assertEquals(active.fields.unspent.last.value, 37, "authored new saved observation preserved")
            lu.assertEquals(
                active.fields.unspent.attempt.source,
                "TR06 intentional source update",
                "new source provenance"
            )
            lu.assertEquals(active.fields.skill.last.value.skillLevel, 51, "unaffected target skill observation")
            for i = 2, size do
                unaffected[i]()
                lu.assertIs(f.root.characters[f.tokens[i].guid], characters[i], "other character reference intact")
                lu.assertIs(S.Token(f.db, f.tokens[i].guid, f.tokens[i].id), tokens[i], "other profession token intact")
            end
        end
        F.Frame(f)
        lu.assertEquals(f.jobs, 1, "saved source advance denies old ordinary job")
        lu.assertEquals(accepted(f), 0, "saved source advance denies admission")
        verifyUpdate()
        idleAfterInput(f, verifyUpdate)
        print(
            "SAVEDUPDATE N07.saved-token revisionOld="
                .. oldRevision
                .. " revisionNew="
                .. S.Revision(f.db)
                .. " observedUnspent=37 unaffectedTokens="
                .. (size - 1)
        )
        print("SCENARIO N07.saved-token PASS")
    end

    local clockDomain = {
        { "nil" },
        { "missing" },
        { "throw" },
        { "nan", 0 / 0 },
        { "positive-infinity", math.huge },
        { "negative-infinity", -math.huge },
        { "negative", -1 },
        { "fraction", 200.5 },
        { "false", false },
        { "string", "200" },
        { "table", {} },
        { "zero", 0, true },
        { "integer", 200, true },
    }

    local function clockCase(entry, silent)
        local f = F.New(lu, "throw")
        local original = f.collector.Now
        local reads = 0
        if entry[1] == "missing" then
            f.collector.Now = nil
        else
            f.collector.Now = function()
                reads = reads + 1
                f.clockReads = f.clockReads + 1
                if entry[1] == "throw" then
                    error("TR06 admission clock throw")
                end
                return entry[2]
            end
        end
        protected(function()
            F.Frame(f)
            local trace = f.admissions[1]
            lu.assertNotNil(trace, "actual clock admission facade reached")
            lu.assertEquals(trace.clockReads, entry[1] == "missing" and 0 or 1, "bounded actual admission clock window")
            if not entry[3] then
                lu.assertEquals(f.jobs, 1, "invalid admission clock must not enter ordinary job")
                lu.assertEquals(reads, entry[1] == "missing" and 0 or 1, "no later build clock after refusal")
                lu.assertEquals(accepted(f), 0, "invalid clock cannot gain admission")
                lu.assertTrue(f.ui.retained and not f.ui:ActionsReady(), "invalid clock retained and gated")
                decorations(f, 0, 0)
            else
                lu.assertEquals(accepted(f), 1, "valid clock admitted once")
                lu.assertEquals(f.jobs, 2, "valid clock enters actual ordinary job")
                lu.assertTrue(
                    f.jobObservations[2].clockReads > trace.clockReadsBefore + 1,
                    "later build reads separate"
                )
                F.Settle(lu, f)
                ready(f)
                decorations(f, 1, entry[2] == 0 and 0 or 2)
            end
            local beforeIdle = reads
            F.Idle(lu, f)
            lu.assertEquals(reads, beforeIdle, "idle cannot retry admission clock preflight")
            if not silent then
                print(
                    "CLOCKWINDOW N09."
                        .. entry[1]
                        .. " admissionReads="
                        .. trace.clockReads
                        .. " laterReads="
                        .. (beforeIdle - trace.clockReads)
                        .. " totalBeforeIdle="
                        .. beforeIdle
                )
            end
            f.collector.Now = original
            f.ui:Refresh()
            F.Settle(lu, f)
            ready(f)
            lu.assertEquals(f.ui.viewport.kind, "Frame", "safe explicit recovery stays legacy")
            if not silent then
                print("SCENARIO N09." .. entry[1] .. " PASS")
            end
        end, function(ok)
            f.collector.Now = original
            if f.restoreClockFault then
                f.restoreClockFault()
            end
            if not ok then
                f.ui:StopBuild()
            end
        end)
    end

    for _, entry in ipairs(clockDomain) do
        local mode = entry
        T["testAdmissionClock_" .. mode[1]:gsub("-", "_")] = function()
            clockCase(mode)
        end
    end

    local function failedRebuild(mode)
        local f = F.New(lu, "throw")
        local originalNow = f.collector.Now
        local driver, reached = f.ui.buildDriver, 0
        local originalScript = driver.SetScript
        local labels = {}
        for _, w in ipairs(f.ui.widgets) do
            labels[w.cells[1].label] = w.cells[1].label.SetText
        end
        local function restore()
            f.collector.Now = originalNow
            driver.SetScript = originalScript
            for label, fn in pairs(labels) do
                label.SetText = fn
            end
        end
        protected(function()
            if mode == "clock" then
                f.collector.Now = function()
                    reached = reached + 1
                    f.clockReads = f.clockReads + 1
                    return nil
                end
            elseif mode == "scheduler" then
                driver.SetScript = function()
                    reached = reached + 1
                    error("TR06 scheduler SetScript fault")
                end
            else
                for label in pairs(labels) do
                    label.SetText = function()
                        reached = reached + 1
                        error("TR06 legacy label SetText fault")
                    end
                end
            end
            F.Frame(f)
            F.Settle(lu, f)
            lu.assertTrue(reached > 0, "actual failing rebuild dependency reached")
            lu.assertEquals(accepted(f), mode == "clock" and 0 or 1, "refusal versus entered rebuild admission")
            lu.assertEquals(f.jobs, mode == "clock" and 1 or 2, "actual failed rebuild source job count")
            lu.assertFalse(f.ui:ActionsReady() == true, "failed rebuild remains gated")
            if mode == "clock" then
                decorations(f, 0, 0)
            end
            F.Idle(lu, f)
            print(
                "REBUILD N08."
                    .. mode
                    .. " dependencyHits="
                    .. reached
                    .. " admissionReads="
                    .. f.admissions[1].clockReads
                    .. " jobsBeforeManual="
                    .. f.jobs
            )
            restore()
            f.ui:Refresh()
            F.Settle(lu, f)
            ready(f)
            lu.assertEquals(f.ui.viewport.kind, "Frame", "manual repair never re-enables native")
            f.ui:ScrollTo(3)
            F.Tooltips(lu, f)
            f.ui:ScrollTo(0)
            F.Verify(lu, f)
            print("SCENARIO N08." .. mode .. " PASS")
        end, restore)
    end

    for _, name in ipairs({ "clock", "scheduler", "legacy-paint" }) do
        local mode = name
        T["testFailedRebuild_" .. mode:gsub("-", "_")] = function()
            failedRebuild(mode)
        end
    end

    function T:testLaterClockLossIsObservedOnlyAfterSuccessfulAdmission()
        local f = F.New(lu, "throw")
        local original, reads = f.collector.Now, 0
        f.collector.Now = function()
            reads = reads + 1
            f.clockReads = f.clockReads + 1
            if reads == 1 then
                return 200
            end
        end
        protected(function()
            F.Frame(f)
            F.Settle(lu, f)
            lu.assertEquals(accepted(f), 1, "initial valid clock permits admission")
            lu.assertEquals(f.admissions[1].clockReads, 1, "single admission query before later clock loss")
            lu.assertTrue(reads > 1, "clock disappears only during ordinary build")
            lu.assertEquals(f.jobs, 2, "one actual additional ordinary job")
            ready(f)
            decorations(f, 1, 0)
            local before = reads
            F.Idle(lu, f)
            lu.assertEquals(reads, before, "later clock loss does not revive admission")
            print(
                "CLOCKWINDOW N10.later-clock-loss admissionReads="
                    .. f.admissions[1].clockReads
                    .. " laterReads="
                    .. (before - f.admissions[1].clockReads)
                    .. " totalBeforeIdle="
                    .. before
            )
            f.collector.Now = original
            f.ui:Refresh()
            F.Settle(lu, f)
            ready(f)
            decorations(f, 1, 2)
            print("SCENARIO N10.later-clock-loss PASS")
        end, function()
            f.collector.Now = original
        end)
    end

    function T:testActualClockRefusalAssertionKillsPublicIntegerFaultAndRestores()
        local helper = assert(loadfile("tests/fixtures/cooking_enchant.lua"))()
        local originalFactory = F.New
        helper.Kill(lu, "CK01", F, "New", function(...)
            local f = originalFactory(...)
            local integer = f.ns.Core.Integer
            f.ns.Core.Integer = function(value, low)
                if value == 200.5 and low == 0 then
                    return true
                end
                return integer(value, low)
            end
            f.restoreClockFault = function()
                f.ns.Core.Integer = integer
            end
            return f
        end, function()
            clockCase({ "fraction", 200.5 }, true)
        end, "invalid admission clock must not enter ordinary job")
        lu.assertIs(F.New, originalFactory, "factory restored after intended clock assertion")
    end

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
    local function rawIs(a, b, marker)
        lu.assertTrue(rawequal(a, b), marker)
    end
    local function publicGuard(f)
        local ui, c = f.ui, f.collector
        local saved = {}
        local function edge(object, key)
            saved[#saved + 1] = { object, key, rawget(object, key) }
        end
        for _, key in ipairs({
            "rows",
            "completed",
            "buildJob",
            "presentation",
            "retained",
            "offset",
            "selected",
            "frame",
            "viewport",
            "widgets",
            "options",
        }) do
            edge(ui, key)
        end
        for _, key in ipairs({ "db", "fresh", "serial", "revision" }) do
            edge(c, key)
        end
        edge(ui.selection, "text")
        if ui.completed then
            edge(ui.completed, "context")
            edge(ui.completed.context, "options")
        end
        local tooltip = f.env.GameTooltip
        for _, key in ipairs({ "shown", "text", "lines" }) do
            edge(tooltip, key)
        end
        -- Frozen Widgets implements actual SetOwner arguments in style, not an owner scalar.
        edge(tooltip.style, "SetOwner")
        local tooltipOwner = F.RawSnapshot(lu, tooltip.style.SetOwner, "physical tooltip SetOwner arguments")
        for _, widget in ipairs(ui.widgets) do
            edge(widget, "row")
        end
        local lines = F.RawSnapshot(lu, tooltip.lines, "physical tooltip content")
        local surface = F.Surface(ui)
        return function()
            for _, e in ipairs(saved) do
                rawIs(rawget(e[1], e[2]), e[3], "new public state preserved: " .. e[2])
            end
            lines()
            tooltipOwner()
            lu.assertEquals(F.Surface(ui), surface, "new presentation/bindings preserved")
        end
    end
    local function entryEvidence(f, readerBefore)
        local t = f.admissions[1]
        lu.assertNotNil(t, "genuine admission facade reached")
        lu.assertEquals(
            t.ownerAtEntry,
            not readerBefore,
            "original owner conjunction; pre-entry reader replacement must already reject"
        )
        lu.assertTrue(t.qUnchanged and t.ownerUnchanged, "original q and owner forwarded")
        rawIs(t.reader, f.revisionProvider, "actual pre-capture Revision identity retained")
        return t
    end
    local function laterLive(f)
        F.Settle(lu, f)
        -- The authored new empty source is valid but has no rich rows. Restore explicit original
        -- valid fixture handle only AFTER preservation/no-retry checks for that new source.
        f.collector.db = f.db
        f.ui:Refresh()
        F.Settle(lu, f)
        lu.assertTrue(f.ui:ActionsReady(), "later explicit owner live")
        lu.assertEquals(#f.ui.rows, size, "explicit valid fixture restoration for rich hover")
        f.ui:ScrollTo(3)
        F.Tooltips(lu, f)
        f.ui:ScrollTo(0)
    end
    local function reentryCase(boundary, throws, action, silent)
        local f = F.New(lu, "throw")
        local fired, captured, actionJobs, observed, actionDone = false, nil, nil, nil, false
        local selected = { key = "TR06 newer selection" }
        local restore = F.Boundaries(f, function(name, event)
            if fired or name ~= boundary then
                return
            end
            fired = true -- BEFORE action: recursive callbacks must never reinject.
            observed = { name = name, event = event, reads = f.clockReads }
            if action == "new-job" then
                f.ui:Refresh()
            elseif action == "new-source" then
                f.collector.db = f.ns.Storage.New()
                f.ui:Refresh()
            elseif action == "new-paint" then
                f.ui:Render()
            elseif action == "new-retain" then
                f.ui:Retain("TR06 newer retention")
            elseif action == "new-hover" then
                local cell = f.ui.widgets[1].cells[1]
                cell.scripts.OnEnter(cell)
            else
                f.ui:ScrollTo(0)
            end
            f.ui.selected = selected
            captured, actionJobs = publicGuard(f), f.jobs
            actionDone = true
            if throws then
                error("TR06 callback AFTER new action")
            end
        end)
        protected(function()
            F.Frame(f)
            lu.assertTrue(
                fired and actionDone and captured ~= nil,
                "real boundary/action/capture reached outside pcall"
            )
            local trace = entryEvidence(f)
            lu.assertEquals(observed.event, boundary == "Check" and "call" or "return", "approved callback phase")
            if boundary == "flatEqual" then
                lu.assertTrue(trace.flatCalls > 0, "original flat delegate reached")
            end
            if boundary == "matches" or boundary == "Check" then
                lu.assertTrue(trace.flatCalls >= 2, "original flat delegates before matches/Check")
            end
            if boundary == "matches" then
                lu.assertTrue(trace.matchesCalls > 0, "original matches delegate returned")
            end
            if boundary == "Revision" then
                lu.assertTrue(f.revisionReads > 0, "original captured accessor returned")
            end
            if boundary == "clock-callback" or boundary == "clock-validation" then
                lu.assertEquals(observed.reads - trace.clockReadsBefore, 1, "one real Now before callback action")
            end
            lu.assertEquals(
                actionJobs,
                (action == "new-job" or action == "new-source") and 2 or 1,
                "only actual authored new-owner job"
            )
            lu.assertEquals(f.jobs, actionJobs, "old continuation cannot add job after new owner")
            lu.assertEquals(accepted(f), 0, "old continuation cannot gain successful admission")
            rawIs(f.ui.selected, selected, "selected identity after new action")
            captured()
            idleAfterInput(f, function()
                captured()
                F.Verify(lu, f)
            end)
            restore()
            laterLive(f)
            F.Verify(lu, f)
            if not silent then
                print("SCENARIO N11." .. boundary .. "." .. tostring(throws) .. "." .. action .. " PASS")
                print(
                    "REENTRY "
                        .. boundary
                        .. " phase="
                        .. observed.event
                        .. " action="
                        .. action
                        .. " throw="
                        .. tostring(throws)
                        .. " ownerAtEntry=true actionJobs="
                        .. actionJobs
                        .. " flat="
                        .. trace.flatCalls
                        .. " matches="
                        .. trace.matchesCalls
                )
            end
        end, function(ok)
            restore()
            if not ok then
                f.ui:StopBuild()
            end
        end)
    end
    for _, boundary in ipairs(boundaries) do
        for _, throws in ipairs({ false, true }) do
            for _, action in ipairs(actions) do
                local b, t, a = boundary, throws, action
                T["testReentry_" .. b:gsub("-", "_") .. "_" .. tostring(t) .. "_" .. a:gsub("-", "_")] = function()
                    reentryCase(b, t, a)
                end
            end
        end
    end

    local function driftCase(boundary, mode, throws, silent)
        local f = F.New(lu, "throw")
        local S, ui = f.ns.Storage, f.ui
        local contextOptions = ui.completed.context.options
        local cheap = publicGuard(f)
        local oldOptions = F.RawSnapshot(lu, ui.options, "unaffected ui options")
        local oldContext = F.RawSnapshot(lu, contextOptions, "unaffected context options")
        local expectedOptions, expectedContext = {}, {}
        for k, v in next, ui.options do
            expectedOptions[k] = v
        end
        for k, v in next, contextOptions do
            expectedContext[k] = v
        end
        local catalogGuard = F.RawSnapshot(lu, f.root.catalogs, "unaffected catalog graph")
        local nextCatalog = f.root.nextCatalog
        local oldToken, oldRevision = S.Token(f.db, "startup-1", 2913), S.Revision(f.db)
        local originalRevision = S.Revision
        local unaffected, tokens, refs = {}, {}, {}
        local directory, catalogs = f.root.characters, f.root.catalogs
        for i = 2, size do
            refs[i] = f.root.characters[f.tokens[i].guid]
            unaffected[i] = F.RawSnapshot(lu, refs[i], "unaffected source character")
            tokens[i] = f.tokens[i].value
        end
        local fired, updated, token, revision, calls, traps = false, nil, nil, nil, 0, 0
        local authored = {}
        local function mutate()
            if fired then
                return
            end
            fired = true
            if mode == "source" then
                local applied, why = S.Apply(
                    f.db,
                    { guid = "startup-1", name = "Startup01", realm = "Synthetic", classToken = "MAGE" },
                    { skillLineID = 2913, parentID = 773, profession = 13, expansionID = 11, name = "Inscription" },
                    { unspent = f.ns.Core.Observation("observed", 37, 201, "TR06 N12 deliberate update") },
                    201,
                    "TR06 synthetic"
                )
                authored.applied, authored.why = applied, why
                token, revision = S.Token(f.db, "startup-1", 2913), originalRevision(f.db)
            elseif mode == "options" or mode == "context-options" then
                local target = mode == "options" and ui.options or contextOptions
                authored.before = rawget(target, "sortDescending")
                target.sortDescending = true
                authored.after = rawget(target, "sortDescending")
                local expected = mode == "options" and expectedOptions or expectedContext
                expected.sortDescending = true
            elseif mode == "reader" then
                S.Revision = function(...)
                    calls = calls + 1
                    return originalRevision(...)
                end
            else
                local function trap()
                    traps = traps + 1
                    error("TR06 raw trap must not run")
                end
                if mode == "added" then
                    contextOptions.tr06extra = true
                    expectedContext.tr06extra = true
                elseif mode == "removed" then
                    authored.removed, authored.value = next(contextOptions)
                    contextOptions[authored.removed] = nil
                    expectedContext[authored.removed] = nil
                elseif mode == "table" then
                    authored.table = setmetatable({}, { __eq = trap })
                    contextOptions.tr06extra = authored.table
                    expectedContext.tr06extra = authored.table
                elseif mode == "oversize" then
                    for i = 1, 17 do
                        contextOptions["tr06extra" .. i] = true
                        expectedContext["tr06extra" .. i] = true
                    end
                else
                    authored.meta =
                        { __index = trap, __eq = trap, __metatable = mode == "false-metatable" and false or "locked" }
                    -- Lua's and/or idiom cannot preserve false.
                    if mode == "false-metatable" then
                        authored.meta.__metatable = false
                    end
                    setmetatable(contextOptions, authored.meta)
                end
            end
            updated = {
                F.RawSnapshot(lu, f.root, "post-input saved graph"),
                F.RawSnapshot(lu, f.collector.fresh, "post-input fresh"),
                F.RawSnapshot(lu, ui.options, "post-input ui options"),
                F.RawSnapshot(lu, contextOptions, "post-input context options"),
            }
            if throws then
                error("TR06 N12 AFTER authored mutation/capture")
            end
        end
        local target = ({ clock = "clock-callback", integer = "clock-validation" })[boundary] or boundary
        local restore = F.Boundaries(f, function(name)
            if name == target and boundary ~= "actual-Now" and boundary ~= "before" then
                mutate()
            end
        end, boundary == "actual-Now" and mutate or nil)
        protected(function()
            if boundary == "before" then
                mutate()
            end
            F.Frame(f)
            lu.assertTrue(fired and updated ~= nil, "actual mutation and post-input capture reached outside pcall")
            local trace = entryEvidence(f, mode == "reader" and boundary == "before")
            lu.assertEquals(f.jobs, 1, "old ticket must refuse drift/raw/reader without job")
            lu.assertEquals(accepted(f), 0, "old ticket must refuse drift/raw/reader admission")
            local function verify()
                cheap()
                -- Independent shallow expected deltas: never deep-compare trapped graphs.
                for _, pair in ipairs({ { ui.options, expectedOptions }, { contextOptions, expectedContext } }) do
                    for k, v in next, pair[2] do
                        rawIs(rawget(pair[1], k), v, "only authored option delta")
                    end
                    for k, v in next, pair[1] do
                        rawIs(rawget(pair[2], k), v, "no unapproved option key")
                    end
                end
                f.savedChecks[2]()
                catalogGuard()
                lu.assertEquals(f.root.nextCatalog, nextCatalog, "no incidental catalog allocation")
                for _, check in ipairs(updated) do
                    check()
                end
                lu.assertTrue(ui.retained and not ui:ActionsReady(), "drift refusal retained and gated")
                lu.assertEquals(f.acquisition, 0, "drift no acquisition")
                lu.assertEquals(traps, 0, "raw metamethod traps must remain zero")
                lu.assertEquals(calls, 0, "opaque replaced reader must never be called")
                rawIs(f.root.characters, directory, "same source directory")
                rawIs(f.root.catalogs, catalogs, "same source catalogues")
                if mode == "source" then
                    lu.assertNotNil(authored.applied, "valid actual source update: " .. tostring(authored.why))
                    lu.assertFalse(rawequal(token, oldToken), "real source token advanced")
                    lu.assertEquals(revision, oldRevision + 1, "real source revision advanced")
                    rawIs(S.Token(f.db, "startup-1", 2913), token, "new source token preserved")
                    local active = S.Active(f.db, "startup-1", 2913)
                    lu.assertEquals(active.fields.unspent.last.value, 37, "real new observation retained")
                    lu.assertEquals(
                        active.fields.unspent.attempt.attemptedAt,
                        201,
                        "real new observation time retained"
                    )
                    oldOptions()
                    oldContext()
                else
                    F.VerifyKnownData(lu, f)
                    if mode ~= "options" then
                        oldOptions()
                    end
                    if mode == "options" or mode == "context-options" then
                        lu.assertFalse(authored.before == true, "independent old sort delta")
                        lu.assertTrue(authored.after, "authored true sort delta")
                        if mode == "options" then
                            oldContext()
                        end
                    elseif mode == "reader" then
                        oldContext()
                    elseif mode == "added" then
                        lu.assertTrue(rawget(contextOptions, "tr06extra"))
                    elseif mode == "removed" then
                        lu.assertNotNil(authored.value, "real existing key removed")
                        lu.assertNil(rawget(contextOptions, authored.removed), "removed key stays absent")
                    elseif mode == "table" then
                        rawIs(rawget(contextOptions, "tr06extra"), authored.table, "raw table delta")
                    elseif mode == "oversize" then
                        for i = 1, 17 do
                            lu.assertTrue(rawget(contextOptions, "tr06extra" .. i), "all17added keys")
                        end
                    else
                        if mode == "false-metatable" then
                            rawIs(getmetatable(contextOptions), false, "false metatable remains distinct from nil")
                        else
                            rawIs(getmetatable(contextOptions), "locked", "metatable marker")
                        end
                    end
                end
                for i = 2, size do
                    unaffected[i]()
                    rawIs(f.root.characters[f.tokens[i].guid], refs[i], "unaffected character identity")
                    rawIs(S.Token(f.db, f.tokens[i].guid, f.tokens[i].id), tokens[i], "unaffected token")
                end
            end
            verify()
            idleAfterInput(f, verify)
            restore()
            S.Revision = originalRevision
            if not silent then
                print("SCENARIO N12." .. boundary .. "." .. mode .. "." .. tostring(throws) .. " PASS")
                print(
                    "DRIFT "
                        .. boundary
                        .. "/"
                        .. mode
                        .. " throw="
                        .. tostring(throws)
                        .. " ownerAtEntry="
                        .. tostring(trace.ownerAtEntry)
                        .. " reads="
                        .. trace.clockReads
                        .. " traps="
                        .. traps
                        .. " readerCalls="
                        .. calls
                        .. " revision="
                        .. tostring(revision)
                )
            end
        end, function(ok)
            restore()
            S.Revision = originalRevision
            if not ok then
                ui:StopBuild()
            end
        end)
    end
    for _, boundary in ipairs({ "visibility", "combat", "clock", "integer" }) do
        for _, mode in ipairs({ "options", "context-options", "source" }) do
            for _, throws in ipairs({ false, true }) do
                local b, m, t = boundary, mode, throws
                T["testDrift_" .. b .. "_" .. m:gsub("-", "_") .. "_" .. tostring(t)] = function()
                    driftCase(b, m, t)
                end
            end
        end
    end
    for _, mode in ipairs({ "options", "source" }) do
        for _, throws in ipairs({ false, true }) do
            local m, t = mode, throws
            T["testActualNowDrift_" .. m .. "_" .. tostring(t)] = function()
                driftCase("actual-Now", m, t)
            end
        end
    end
    for _, boundary in ipairs({ "before", "actual-Now" }) do
        local b = boundary
        T["testReplacedReader_" .. b:gsub("-", "_")] = function()
            driftCase(b, "reader", false)
        end
    end
    for _, mode in ipairs({ "added", "removed", "table", "metatable", "false-metatable", "oversize" }) do
        local m = mode
        T["testRawContext_" .. m:gsub("-", "_")] = function()
            driftCase("actual-Now", m, false)
        end
    end

    local function extraJobFault(...)
        local f = F.NewOriginal(...)
        local original = f.ns.Dashboard.AdmitStartupRecovery
        f.ns.Dashboard.AdmitStartupRecovery = function(...)
            local result = original(...)
            f.ui:Refresh() -- Actual forbidden extra work, NOT a fake q/owner/reader or return value.
            return result
        end
        return f
    end
    local function killExtra(id, body, marker)
        local helper = assert(loadfile("tests/fixtures/cooking_enchant.lua"))()
        F.NewOriginal = F.New
        protected(function()
            helper.Kill(lu, id, F, "New", extraJobFault, body, marker)
        end, function()
            F.NewOriginal = nil
        end)
    end
    function T:testStaleOwnerAssertionSensitivityRestores()
        killExtra("RO01", function()
            reentryCase("combat", false, "new-retain", true)
        end, "old continuation cannot add job after new owner")
    end
    function T:testDriftRefusalAssertionSensitivityRestores()
        killExtra("DR01", function()
            driftCase("clock", "options", false, true)
        end, "old ticket must refuse drift/raw/reader without job")
    end
    function T:testRawTrapAssertionSensitivityRestores()
        local helper = assert(loadfile("tests/fixtures/cooking_enchant.lua"))()
        local original = F.Boundaries
        helper.Kill(lu, "RT01", F, "Boundaries", function(f, callback, insideNow)
            return original(f, callback, function()
                insideNow()
                local ignored = f.ui.completed.context.options.TR06_missing_key
                return ignored
            end)
        end, function()
            driftCase("actual-Now", "metatable", false, true)
        end, "raw metamethod traps must remain zero")
    end

    return { TestStartupDashboardQualification = T }
end

return fixture
