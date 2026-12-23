-- Host-only authored inputs. Importing this file performs no work or global reads.
local Native = {}

function Native.Specs()
    return {
        { skillLineID = 2913, parentID = 773, profession = 13, currencyID = 3902 },
        { skillLineID = 2909, parentID = 333, profession = 9, currencyID = 4056 },
        { skillLineID = 2906, parentID = 171, profession = 3, currencyID = 4030 },
        { skillLineID = 2907, parentID = 164, profession = 1, currencyID = 3750 },
        { skillLineID = 2914, parentID = 755, profession = 12, currencyID = 3989 },
        { skillLineID = 2910, parentID = 202, profession = 8, currencyID = 3903 },
        { skillLineID = 2915, parentID = 165, profession = 2, currencyID = 4085 },
        { skillLineID = 2918, parentID = 197, profession = 7, currencyID = 3736 },
    }
end

function Native.Identity(spec)
    return {
        skillLineID = spec.skillLineID,
        parentID = spec.parentID,
        profession = spec.profession,
        expansionID = 11,
        name = "静かな手 Écriture " .. spec.skillLineID,
        expansionName = "Midnight",
    }
end

local function copy(v)
    if type(v) ~= "table" then
        return v
    end
    local out = {}
    for k, x in pairs(v) do
        out[k] = copy(x)
    end
    return out
end

local function graph(spec)
    local g = {
        tabs = {},
        nodes = {},
        entries = {},
        children = {},
        unlock = {},
        spend = {},
        currency = {},
        costs = {},
        currencies = {},
    }
    for i = 1, 4 do
        g.tabs[i] = { id = 100 + i, root = i * 10, name = "Branche 静 " .. i }
        g.currencies[100 + i] = {
            { traitCurrencyID = spec.currencyID, quantity = 0, spent = 5 },
            { traitCurrencyID = 60001, quantity = 0, spent = 4, maxQuantity = 4 },
            { traitCurrencyID = 60002, quantity = 0, spent = 1, maxQuantity = 1 },
        }
    end
    for i, input in ipairs({ { 10, 3, 5 }, { 11, 0, 4 }, { 12, 1, 3 }, { 20, 3, 3 }, { 30, 2, 2 }, { 40, 1, 6 } }) do
        local id, bought, maximum = unpack(input)
        local un, sp = 1000 + 2 * i, 1001 + 2 * i
        g.children[id] = id == 10 and { 11, 12 } or {}
        g.unlock[id], g.spend[id], g.currency[id] = un, sp, spec.currencyID
        g.entries[un] = { type = 9, maxRanks = 1, definitionID = un + 10000, entryCost = {} }
        g.entries[sp] = { type = 7, maxRanks = maximum - 1, definitionID = sp + 10000, entryCost = {} }
        local active = { entryID = bought > 1 and sp or un, rank = bought > 1 and bought - 1 or bought }
        g.nodes[id] = {
            ID = id,
            type = 1,
            flags = 0,
            isAvailable = true,
            ranksPurchased = bought,
            currentRank = bought,
            activeRank = bought,
            ranksIncreased = 0,
            maxRanks = maximum,
            totalMaxRanks = maximum,
            activeEntry = active,
            nextEntry = bought < maximum
                    and { entryID = bought == 0 and un or sp, rank = bought <= 1 and 1 or bought + 1 }
                or nil,
            entryIDs = { un, sp },
            entryIDsWithCommittedRanks = bought == 0 and {} or { active.entryID },
            entryIDToRanksIncreased = { [un] = 0, [sp] = 0 },
        }
        g.costs[id] = { { ID = bought == 0 and 60002 or spec.currencyID, amount = 1 } }
    end
    return g
end

function Native.Raw(spec)
    local g = graph(spec)
    local raw = {
        policy = "native-rank-reconciled-v1",
        identity = Native.Identity(spec),
        configID = 800000 + spec.skillLineID,
        sourceCounter = 1,
        nativeComplete = true,
        tabsComplete = true,
        stable = true,
        stagedStart = false,
        stagedEnd = false,
        tabs = {},
    }
    for i, input in ipairs(g.tabs) do
        local tab = {
            id = input.id,
            name = input.name,
            root = input.root,
            coverageComplete = true,
            currenciesComplete = true,
            currencies = copy(g.currencies[input.id]),
            paths = {},
        }
        local function add(id)
            local un, sp = copy(g.entries[g.unlock[id]]), copy(g.entries[g.spend[id]])
            un.entryCostComplete, sp.entryCostComplete = true, true
            tab.paths[id] = {
                name = "静かな手 Écriture " .. g.entries[g.nodes[id].activeEntry.entryID].definitionID,
                costRule = "unknown",
                metadataComplete = true,
                childrenComplete = true,
                children = copy(g.children[id]),
                node = copy(g.nodes[id]),
                unlockEntryID = g.unlock[id],
                spendEntryID = g.spend[id],
                spendCurrencyID = g.currency[id],
                unlock = un,
                spend = sp,
                costs = copy(g.costs[id]),
            }
            for _, child in ipairs(g.children[id]) do
                add(child)
            end
        end
        add(input.root)
        raw.tabs[i] = tab
    end
    return raw
end

function Native.Environment(spec)
    local g = graph(spec)
    local state = {
        at = 100,
        shown = true,
        config = 800000 + spec.skillLineID,
        unspent = 0,
        staged = false,
        guid = "Native-" .. spec.skillLineID,
        info = {
            professionID = spec.skillLineID,
            parentProfessionID = spec.parentID,
            profession = spec.profession,
            isPrimaryProfession = true,
            professionName = Native.Identity(spec).name,
            expansionName = "Midnight",
            sourceCounter = 1,
            skillLevel = 0,
            maxSkillLevel = 100,
            skillModifier = 0,
        },
    }
    local env = { C_TradeSkillUI = {}, C_ProfSpecs = {}, C_Traits = {}, C_CurrencyInfo = {} }
    local function no()
        return false
    end
    env.InCombatLockdown = no
    env.GetServerTime = function()
        return state.at
    end
    env.UnitGUID = function(unit)
        assert(unit == "player")
        return state.guid
    end
    env.UnitName = function()
        return "Native"
    end
    env.GetRealmName = function()
        return "Synthetic"
    end
    env.GetBuildInfo = function()
        return "native-fixture", "1"
    end
    env.GetLocale = function()
        return "fixture"
    end
    env.GetProfessions = function()
        return 1
    end
    env.GetProfessionInfo = function()
        return "Learned", 0, 100, 100, 0, 0, spec.parentID
    end
    env.ProfessionsFrame = {
        IsShown = function()
            return state.shown
        end,
    }
    local trade, prof, traits = env.C_TradeSkillUI, env.C_ProfSpecs, env.C_Traits
    for _, key in ipairs({
        "IsTradeSkillLinked",
        "IsTradeSkillGuild",
        "IsTradeSkillGuildMember",
        "IsNPCCrafting",
        "IsDataSourceChanging",
    }) do
        trade[key] = no
    end
    trade.IsTradeSkillReady = function()
        return true
    end
    trade.GetChildProfessionInfo = function()
        return state.info
    end
    trade.GetBaseProfessionInfo = function()
        return { professionID = spec.parentID }
    end
    trade.GetProfessionSlots = function()
        return {}
    end
    trade.GetConcentrationCurrencyID = function()
        return 50001
    end
    env.C_CurrencyInfo.GetCurrencyInfo = function()
        return { quantity = 0, maxQuantity = 1000 }
    end
    prof.GetConfigIDForSkillLine = function()
        return state.config
    end
    prof.GetCurrencyInfoForSkillLine = function()
        return { numAvailable = state.unspent }
    end
    prof.GetSpecTabIDsForSkillLine = function()
        local ids = {}
        for i, tab in pairs(g.tabs) do
            ids[i] = tab.id
        end
        return ids
    end
    local function tab(id)
        for _, t in pairs(g.tabs) do
            if t.id == id then
                return t
            end
        end
    end
    prof.GetTabInfo = function(id)
        return tab(id) and { name = tab(id).name }
    end
    prof.GetRootPathForTab = function(id)
        return tab(id) and tab(id).root
    end
    prof.GetChildrenForPath = function(id)
        return g.children[id]
    end
    prof.GetUnlockEntryForPath = function(id)
        return g.unlock[id]
    end
    prof.GetSpendEntryForPath = function(id)
        return g.spend[id]
    end
    prof.GetSpendCurrencyForPath = function(id)
        return g.currency[id]
    end
    traits.ConfigHasStagedChanges = function()
        return state.staged
    end
    traits.GetNodeInfo = function(_, id)
        return g.nodes[id]
    end
    traits.GetEntryInfo = function(_, id)
        return g.entries[id]
    end
    traits.GetDefinitionInfo = function(id)
        return { overrideName = "静かな手 Écriture " .. id }
    end
    traits.GetNodeCost = function(_, id)
        return g.costs[id]
    end
    traits.GetTreeCurrencyInfo = function(_, id)
        return g.currencies[id]
    end
    for _, key in ipairs({ "PurchaseRank", "RefundRank", "CommitConfig", "SetSelection", "GetTreeNodes" }) do
        traits[key] = function()
            error("forbidden native gameplay/tree enumeration")
        end
    end
    return env, state, g
end

return Native
