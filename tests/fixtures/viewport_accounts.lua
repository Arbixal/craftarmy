-- Maintained host API inputs adapted from the K2/K09 fixtures, not saved outputs.
-- Topology/rank/currency observations retain their original scope; labels/configs
-- and item APIs are synthetic. No SelfTests loading, scans or registration on import.
local Accounts = {}

local function fixtureAPI(character, eq)
    local state = {
        at = 100,
        shown = true,
        combat = false,
        linked = false,
        guild = false,
        npc = false,
        changing = false,
        ready = true,
        staged = false,
        requests = 0,
        reads = 0,
        slots = { 22, 20, 21 },
        timers = {},
    }
    local env = {
        Enum = { TooltipDataLineType = { ItemEnchantmentPermanent = 15 } },
        C_TradeSkillUI = {},
        C_ProfSpecs = {},
        C_Traits = {},
        C_Item = {},
        C_CurrencyInfo = {},
    }
    state.info = {
        profession = 13,
        professionID = 2913,
        parentProfessionID = 773,
        isPrimaryProfession = true,
        professionName = "Inscription",
        expansionName = "Midnight",
        sourceCounter = 1,
        skillLevel = 0,
        maxSkillLevel = 100,
        skillModifier = 40,
    }
    env.GetServerTime = function()
        return state.at
    end
    env.GetBuildInfo = function()
        return "fixture-version", "fixture-build"
    end
    env.GetLocale = function()
        return "fixture-locale"
    end
    env.UnitGUID = function(unit)
        eq(unit, "player")
        state.reads = state.reads + 1
        return character.guid
    end
    env.UnitName = function(unit)
        eq(unit, "player")
        return character.name
    end
    env.GetRealmName = function()
        return character.realm
    end
    env.InCombatLockdown = function()
        return state.combat
    end
    env.GetProfessions = function()
        return 1, nil
    end
    env.GetProfessionInfo = function(index)
        eq(index, 1)
        return "Inscription", 0, 100, 100, 0, 0, 773
    end
    env.ProfessionsFrame = {
        IsShown = function()
            return state.shown
        end,
    }
    local t = env.C_TradeSkillUI
    t.IsTradeSkillLinked = function()
        return state.linked
    end
    t.IsTradeSkillGuild = function()
        return state.guild
    end
    t.IsTradeSkillGuildMember = function()
        return false
    end
    t.IsNPCCrafting = function()
        return state.npc
    end
    t.IsDataSourceChanging = function()
        return state.changing
    end
    t.IsTradeSkillReady = function()
        return state.ready
    end
    t.GetChildProfessionInfo = function()
        return state.info
    end
    t.GetBaseProfessionInfo = function()
        return { professionID = 773 }
    end
    t.GetProfessionSlots = function(profession)
        eq(profession, 13)
        return state.slots
    end
    t.GetConcentrationCurrencyID = function(id)
        eq(id, 2913)
        return 50001
    end
    t.GetItemCraftedQualityByItemInfo = function()
        return state.rank or 5
    end
    t.GetItemCraftedQualityInfo = function()
        return { quality = 5, iconSmall = "fixture-atlas" }
    end
    env.C_CurrencyInfo.GetCurrencyInfo = function(id)
        assert(id == 50001 or id == 3261)
        return {
            quantity = 0,
            maxQuantity = id == 50001 and 1000 or 0,
            rechargingCycleDurationMS = 1000,
            rechargingAmountPerCycle = 1,
        }
    end
    env.ItemLocation = {
        CreateFromEquipmentSlot = function(_, slot)
            return { slot = slot }
        end,
    }
    local item = env.C_Item
    item.DoesItemExist = function(loc)
        return state.empty ~= loc.slot
    end
    item.GetItemID = function(loc)
        return state.itemID or (90000 + loc.slot)
    end
    item.GetItemLink = function(loc)
        if state.noLink then
            return nil
        end
        return "item:" .. (state.itemID or 90000 + loc.slot) .. ":" .. (state.enchantID or 0) .. ":0:0"
    end
    item.IsItemDataCached = function()
        return not state.loading
    end
    item.GetItemQuality = function()
        return state.rarity or 3
    end
    item.GetItemIcon = function()
        return 1234
    end
    item.GetItemStats = function()
        return { ITEM_MOD_MULTICRAFT_SHORT = 152, ITEM_MOD_RESOURCEFULNESS_SHORT = 12 }
    end
    item.RequestLoadItemData = function()
        state.requests = state.requests + 1
    end
    env.C_TooltipInfo = {
        GetInventoryItem = function(unit)
            eq(unit, "player")
            return { lines = state.positive and { { type = 15, leftText = "Synthetic enchant" } } or {} }
        end,
    }
    local p = env.C_ProfSpecs
    p.GetConfigIDForSkillLine = function()
        return 1001
    end
    p.GetCurrencyInfoForSkillLine = function()
        return { numAvailable = 0 }
    end
    env.C_Traits.ConfigHasStagedChanges = function()
        return state.staged
    end
    env.C_Timer = {
        After = function(seconds, fn)
            state.timers[#state.timers + 1] = { seconds = seconds, fn = fn }
        end,
    }
    local function forbidden()
        error("Forbidden gameplay/other-addon call")
    end
    env.CraftRecipe = forbidden
    env.EquipItemByName = forbidden
    env.Auctionator = { API = { v1 = { GetShoppingListItems = forbidden } } }
    env.CraftArmyDiagnosticsDB = { sentinel = true }
    for _, key in ipairs({ "PurchaseRank", "RefundRank", "CommitConfig", "SetSelection", "GetTreeNodes" }) do
        env.C_Traits[key] = forbidden
    end
    return env, state
end

local function topology()
    return {
        tabs = {},
        nodes = {},
        entries = {},
        children = {},
        costs = {},
        currencies = {},
        unlock = {},
        spend = {},
        currency = {},
    }
end

local function inscription(character, eq)
    local env, state = fixtureAPI(character, eq)
    local f = topology()
    -- tab, path, ordered children, purchased/native max, unlock, spend, cap, current cost.
    local data = {
        { 1122, 106192, { 106191, 106187 }, 1, 31, 130942, 130933, 30, 3902 },
        { 1122, 106191, { 106190, 106189, 106188 }, 1, 31, 130941, 130925, 30, 3902 },
        { 1122, 106187, { 106186, 106185, 106184 }, 0, 31, 130937, 130893, 30, 3912 },
        { 1122, 106190, {}, 0, 31, 130940, 130917, 30, 3911 },
        { 1122, 106189, {}, 1, 31, 130939, 130909, 30, 3902 },
        { 1122, 106188, {}, 0, 31, 130938, 130901, 30, 3911 },
        { 1122, 106186, {}, 0, 31, 130936, 130885, 30, 3907 },
        { 1122, 106185, {}, 0, 31, 130935, 130877, 30, 3907 },
        { 1122, 106184, {}, 0, 31, 130934, 130869, 30, 3907 },
        { 1124, 106280, { 106279, 106278, 106277 }, 11, 11, 131041, 131037, 10, 3902 },
        { 1124, 106279, {}, 1, 21, 131040, 131029, 20, 3902 },
        { 1124, 106278, {}, 21, 21, 131039, 131021, 20, 3902 },
        { 1124, 106277, {}, 21, 21, 131038, 131013, 20, 3902 },
        { 1182, 109660, { 109659, 109655 }, 31, 31, 135911, 135902, 30, 3902 },
        { 1182, 109659, { 109658, 109657, 109656 }, 31, 31, 135910, 135894, 30, 3902 },
        { 1182, 109655, { 109654, 109653, 109652 }, 31, 31, 135906, 135862, 30, 3902 },
        { 1182, 109658, {}, 31, 31, 135909, 135886, 30, 3902 },
        { 1182, 109657, {}, 1, 31, 135908, 135878, 30, 3902 },
        { 1182, 109656, {}, 5, 31, 135907, 135870, 30, 3902 },
        { 1182, 109654, {}, 31, 31, 135905, 135854, 30, 3902 },
        { 1182, 109653, {}, 31, 31, 135904, 135846, 30, 3902 },
        { 1182, 109652, {}, 31, 31, 135903, 135838, 30, 3902 },
        { 1125, 106358, { 106357, 106354, 106351, 106348 }, 1, 21, 131132, 131119, 20, 3902 },
        { 1125, 106357, { 106356, 106355 }, 0, 21, 131131, 131113, 20, 3936 },
        { 1125, 106354, { 106353, 106352 }, 0, 21, 131128, 131095, 20, 3936 },
        { 1125, 106351, { 106350, 106349 }, 0, 21, 131125, 131077, 20, 3936 },
        { 1125, 106348, { 106347, 106346 }, 0, 21, 131122, 131059, 20, 3936 },
        { 1125, 106356, {}, 0, 21, 131130, 131107, 20, 3935 },
        { 1125, 106355, {}, 0, 21, 131129, 131101, 20, 3935 },
        { 1125, 106353, {}, 0, 21, 131127, 131089, 20, 3932 },
        { 1125, 106352, {}, 0, 21, 131126, 131083, 20, 3932 },
        { 1125, 106350, {}, 0, 21, 131124, 131071, 20, 3929 },
        { 1125, 106349, {}, 0, 21, 131123, 131065, 20, 3929 },
        { 1125, 106347, {}, 0, 21, 131121, 131053, 20, 3926 },
        { 1125, 106346, {}, 0, 21, 131120, 131047, 20, 3926 },
    }
    local tabs = {}
    for _, row in ipairs(data) do
        local ti, id, ch, rp, max, un, sp, cap, cost = unpack(row)
        if not tabs[ti] then
            tabs[ti] = { id = ti, root = id }
            f.tabs[#f.tabs + 1] = tabs[ti]
        end
        f.children[id], f.unlock[id], f.spend[id], f.currency[id] = ch, un, sp, 3902
        f.entries[un] = { type = 9, maxRanks = 1, entryCost = {} }
        f.entries[sp] = { type = 7, maxRanks = cap, entryCost = {} }
        f.costs[id] = { { ID = cost, amount = 1 } }
        local active = { entryID = rp > 1 and sp or un, rank = rp > 1 and rp - 1 or rp }
        local nextEntry
        if rp < max then
            nextEntry = { entryID = rp == 0 and un or sp, rank = rp == 0 and 1 or rp == 1 and 1 or rp + 1 }
        end
        local committed = rp == 0 and {} or rp == max and { sp } or rp > 1 and { un, sp } or { un }
        f.nodes[id] = {
            ID = id,
            type = 1,
            flags = 0,
            isAvailable = true,
            ranksPurchased = rp,
            currentRank = rp,
            activeRank = rp,
            ranksIncreased = 0,
            maxRanks = max,
            totalMaxRanks = max,
            activeEntry = active,
            nextEntry = nextEntry,
            entryIDs = { un, sp },
            entryIDsWithCommittedRanks = committed,
            entryIDToRanksIncreased = { [un] = 0, [sp] = 0 },
        }
    end
    local currencyData = {
        [1122] = {
            { 3902, 0, 264 },
            { 3900, 0, 4 },
            { 3912, 0, 1 },
            { 3911, 0, 1 },
            { 3910, 0, 0 },
            { 3909, 0, 0 },
            { 3908, 0, 0 },
            { 3907, 0, 0 },
            { 3906, 0, 0 },
            { 3905, 0, 0 },
            { 3904, 0, 0 },
        },
        [1124] = { { 3902, 0, 264 }, { 3900, 0, 4 }, { 3923, 0, 3 }, { 3922, 0, 0 }, { 3921, 0, 0 }, { 3920, 0, 0 } },
        [1182] = {
            { 3902, 0, 264 },
            { 3900, 0, 4 },
            { 4204, 0, 2 },
            { 4203, 0, 3 },
            { 4202, 0, 0 },
            { 4201, 0, 0 },
            { 4200, 0, 0 },
            { 4199, 0, 3 },
            { 4198, 0, 0 },
            { 4197, 0, 0 },
            { 4196, 0, 0 },
        },
        [1125] = {
            { 3902, 0, 264 },
            { 3900, 0, 4 },
            { 3936, 1, 0 },
            { 3935, 0, 0 },
            { 3934, 0, 0 },
            { 3933, 0, 0 },
            { 3932, 0, 0 },
            { 3931, 0, 0 },
            { 3930, 0, 0 },
            { 3929, 0, 0 },
            { 3928, 0, 0 },
            { 3927, 0, 0 },
            { 3926, 0, 0 },
            { 3925, 0, 0 },
            { 3924, 0, 0 },
        },
    }
    for id, rows in pairs(currencyData) do
        f.currencies[id] = {}
        for i, row in ipairs(rows) do
            f.currencies[id][i] = { traitCurrencyID = row[1], quantity = row[2], spent = row[3] }
        end
    end
    local p, t = env.C_ProfSpecs, env.C_Traits
    p.GetSpecTabIDsForSkillLine = function()
        local out = {}
        for i, tab in ipairs(f.tabs) do
            out[i] = tab.id
        end
        return out
    end
    p.GetTabInfo = function(id)
        return { name = "Native fixture " .. id }
    end
    p.GetRootPathForTab = function(id)
        return tabs[id] and tabs[id].root
    end
    p.GetChildrenForPath = function(id)
        return f.children[id]
    end
    p.GetUnlockEntryForPath = function(id)
        return f.unlock[id]
    end
    p.GetSpendEntryForPath = function(id)
        return f.spend[id]
    end
    p.GetSpendCurrencyForPath = function(id)
        return f.currency[id]
    end
    t.GetNodeInfo = function(_, id)
        return f.nodes[id]
    end
    t.GetEntryInfo = function(_, id)
        return f.entries[id]
    end
    t.GetNodeCost = function(_, id)
        return f.costs[id]
    end
    t.GetTreeCurrencyInfo = function(_, id, exclude)
        eq(exclude, true)
        return f.currencies[id]
    end
    return env, state
end

local function specifications()
    -- skill line, parent, profession, spend currency, shared spent, unlock currency,
    -- ordered tree labels, path inputs, auxiliary currency inputs (quantity/spent/max).
    return {
        {
            2909,
            333,
            9,
            4056,
            443,
            4055,
            {
                "Elevating Equipment",
                "Transitories, Tonics, and Tools",
                "Disenchanting Delegate",
                "Spellbound Shatterer",
            },
            [[
1155 107769 107768,107764,107760 133105 133092 31/31 4056
1155 107768 107767,107766,107765 133104 133084 21/21 4056
1155 107764 107763,107762,107761 133100 133060 19/21 4056
1155 107760 107759,107758,107757 133096 133036 16/21 4056
1155 107767 - 133103 133078 1/21 4056
1155 107766 - 133102 133072 1/21 4056
1155 107765 - 133101 133066 1/21 4056
1155 107763 - 133099 133054 1/21 4056
1155 107762 - 133098 133048 1/21 4056
1155 107761 - 133097 133042 0/21 4078
1155 107759 - 133095 133030 1/21 4056
1155 107758 - 133094 133024 1/21 4056
1155 107757 - 133093 133018 0/21 4074
1154 107689 107688,107687,107684 133012 133006 31/31 4056
1154 107688 - 133011 132998 1/21 4056
1154 107687 107686,107685 133010 132992 21/21 4056
1154 107684 - 133007 132974 31/31 4056
1154 107686 - 133009 132986 21/21 4056
1154 107685 - 133008 132980 21/21 4056
1153 107649 107648,107647,107646 132966 132962 31/31 4056
1153 107648 - 132965 132954 31/31 4056
1153 107647 - 132964 132946 31/31 4056
1153 107646 - 132963 132938 31/31 4056
1152 107617 107616,107615,107614 132930 132926 31/31 4056
1152 107616 - 132929 132918 31/31 4056
1152 107615 - 132928 132910 31/31 4056
1152 107614 - 132927 132902 31/31 4056
]],
            [[
1155 4083:0/3/3,4082:0/3/3,4081:0/0/0,4080:0/0/0,4079:0/0/0,4078:0/2/2,4077:0/0/0,]]
                .. [[4076:0/0/0,4075:0/0/0,4074:0/2/2,4073:0/0/0,4072:0/0/0,4071:0/0/0
1154 4070:0/3/3,4069:0/0/0,4068:0/2/2,4067:0/0/0,4066:0/0/0,4065:0/0/0
1153 4064:0/3/3,4063:0/0/0,4062:0/0/0,4061:0/0/0
1152 4060:0/3/3,4059:0/0/0,4058:0/0/0,4057:0/0/0
]],
        },
        {
            2906,
            171,
            3,
            4030,
            401,
            4031,
            { "Potion Prowess", "Fluent in Flasks", "Alchemical Mastery", "Transmutation Authority" },
            [[
1140 107107 107106,107103 131980 131973 31/31 4030
1140 107106 107105,107104 131979 131965 31/31 4030
1140 107103 107102,107101 131976 131945 31/31 4030
1140 107105 - 131978 131957 21/21 4030
1140 107104 - 131977 131951 21/21 4030
1140 107102 - 131975 131937 21/21 4030
1140 107101 - 131974 131931 21/21 4030
1142 107214 107213,107210 132109 132102 31/31 4030
1142 107213 107212,107211 132108 132094 31/31 4030
1142 107210 107209,107208 132105 132074 22/31 4030
1142 107212 - 132107 132086 21/21 4030
1142 107211 - 132106 132080 21/21 4030
1142 107209 - 132104 132066 0/21 4042
1142 107208 - 132103 132060 21/21 4030
1144 107284 107283,107282,107281 132187 132183 31/31 4030
1144 107283 - 132186 132175 21/21 4030
1144 107282 - 132185 132169 21/21 4030
1144 107281 - 132184 132163 21/21 4030
1143 107257 107256,107255,107254 132156 132152 1/31 4030
1143 107256 - 132155 132144 0/21 4050
1143 107255 - 132154 132138 0/21 4050
1143 107254 - 132153 132132 0/21 4050
]],
            [[
1140 4038:0/2/2,4037:0/2/2,4036:0/0/0,4035:0/0/0,4034:0/2/2,4033:0/0/0,4032:0/0/0
1142 4046:0/2/2,4045:0/2/2,4044:0/0/0,4043:0/0/0,4042:0/1/1,4041:0/0/0,4040:0/0/0
1144 4054:0/3/3,4053:0/0/0,4052:0/0/0,4051:0/0/0
1143 4050:0/0/0,4049:0/0/0,4048:0/0/0,4047:0/0/0
]],
        },
        {
            2907,
            164,
            1,
            3750,
            293,
            3751,
            { "Craftsmithing", "The Old Ways", "Armorsmithing", "Weaponsmithing" },
            [[
1068 104258 104257,104256,104255 128862 128858 31/31 3750
1068 104257 - 128861 128850 26/26 3750
1068 104256 - 128860 128843 26/26 3750
1068 104255 - 128859 128836 1/26 3750
1069 104292 104291,104290,104289,104288 128901 128896 34/41 3750
1069 104291 - 128900 128886 1/21 3750
1069 104290 - 128899 128880 1/21 3750
1069 104289 - 128898 128874 1/21 3750
1069 104288 - 128897 128868 1/21 3750
1075 104576 104575,104571,104567 129221 129208 1/31 3750
1075 104575 104574,104573,104572 129220 129200 0/31 3803
1075 104571 104570,104569,104568 129216 129171 0/31 3803
1075 104567 104566,104565,104564 129212 129142 1/31 3750
1075 104574 - 129219 129192 0/26 3802
1075 104573 - 129218 129185 0/26 3802
1075 104572 - 129217 129178 0/26 3802
1075 104570 - 129215 129163 0/26 3798
1075 104569 - 129214 129156 0/26 3798
1075 104568 - 129213 129149 0/26 3798
1075 104566 - 129211 129134 0/26 3794
1075 104565 - 129210 129127 1/26 3750
1075 104564 - 129209 129120 0/26 3794
1076 104633 104632,104629,104626 129286 129278 31/31 3750
1076 104632 104631,104630 129285 129270 26/26 3750
1076 104629 104628,104627 129282 129249 26/26 3750
1076 104626 - 129279 129228 1/26 3750
1076 104631 - 129284 129263 26/26 3750
1076 104630 - 129283 129256 26/26 3750
1076 104628 - 129281 129242 26/26 3750
1076 104627 - 129280 129235 26/26 3750
]],
            [[
1068 3759:0/3/3,3758:0/0/0,3757:0/0/0,3756:0/0/0
1069 3764:0/4/4,3763:0/0/0,3762:0/0/0,3761:0/0/0,3760:0/0/0
1075 3803:0/1/1,3802:0/0/0,3801:0/0/0,3800:0/0/0,3799:0/0/0,3798:0/0/0,3797:0/0/0,]]
                .. [[3796:0/0/0,3795:0/0/0,3794:0/1/1,3793:0/0/0,3792:0/0/0,3791:0/0/0
1076 3811:0/3/3,3810:0/2/2,3809:0/0/0,3808:0/0/0,3807:1/2/3,3806:0/0/0,3805:0/0/0,3804:0/0/0
]],
        },
        {
            2914,
            755,
            12,
            3989,
            223,
            3990,
            { "Thoughtful Throughput", "Glamorous Gems", "Alluring Accessories", "Proficient Processor" },
            [[
1138 107015 107014,107013,107012 131877 131873 31/31 3989
1138 107014 - 131876 131865 31/31 3989
1138 107013 - 131875 131857 14/31 3989
1138 107012 - 131874 131849 1/31 3989
1136 106901 106900,106896,106891,106887 131749 131731 1/31 3989
1136 106900 106899,106898,106897 131748 131723 0/26 4008
1136 106896 106895,106894,106893 131744 131701 0/26 4008
1136 106891 106890,106889,106888 131739 131669 0/26 4008
1136 106887 106886,106885,106884 131735 131647 0/26 4008
1136 106899 - 131747 131716 0/16 4007
1136 106898 - 131746 131711 0/16 4007
1136 106897 - 131745 131706 0/16 4007
1136 106895 - 131743 131694 0/16 4003
1136 106894 - 131742 131689 0/16 4003
1136 106893 - 131741 131684 0/16 4003
1136 106890 - 131738 131662 0/16 3998
1136 106889 - 131737 131657 0/16 3998
1136 106888 - 131736 131652 0/16 3998
1136 106886 - 131734 131640 0/16 3994
1136 106885 - 131733 131635 0/16 3994
1136 106884 - 131732 131630 0/16 3994
1139 107059 107058,107057,107056 131925 131921 31/31 3989
1139 107058 - 131924 131913 41/41 3989
1139 107057 - 131923 131903 41/41 3989
1139 107056 - 131922 131893 41/41 3989
1137 106983 106982,106977,106976 131841 131831 1/31 3989
1137 106982 106981,106980,106979,106978 131840 131823 0/31 4018
1137 106977 - 131835 131783 0/41 4018
1137 106976 106975,106974 131834 131773 0/31 4018
1137 106981 - 131839 131815 0/2 4017
1137 106980 - 131838 131807 0/2 4017
1137 106979 - 131837 131799 0/2 4017
1137 106978 - 131836 131791 0/2 4017
1137 106975 - 131833 131765 0/31 4011
1137 106974 - 131832 131757 0/31 4011
]],
            [[
1138 4022:0/3/3,4021:0/0/0,4020:0/0/0,4019:0/0/0
1136 4008:1/0/1,4007:0/0/0,4006:0/0/0,4005:0/0/0,4004:0/0/0,4003:0/0/0,4002:0/0/0,]]
                .. [[4001:0/0/0,4000:0/0/0,3998:0/0/0,3997:0/0/0,3996:0/0/0,3995:0/0/0,3994:0/0/0,]]
                .. [[3993:0/0/0,3992:0/0/0,3991:0/0/0
1139 4029:0/3/3,4028:0/0/0,4027:0/0/0,4026:0/0/0
1137 4018:0/0/0,4017:0/0/0,4016:0/0/0,4015:0/0/0,4014:0/0/0,4013:0/0/0,4012:0/0/0,4011:0/0/0,4010:0/0/0,4009:0/0/0
]],
        },
        {
            2910,
            202,
            8,
            3903,
            203,
            3901,
            { "Market Mobility", "Combat Analytics", "Recycling", "Bits and Bots" },
            [[
1131 106719 106718,106714 131540 131531 26/26 3903
1131 106718 106717,106716,106715 131539 131524 11/11 3903
1131 106714 106713,106712,106711 131535 131496 1/11 3903
1131 106717 - 131538 131520 31/31 3903
1131 106716 - 131537 131512 31/31 3903
1131 106715 - 131536 131504 1/31 3903
1131 106713 - 131534 131492 0/31 3975
1131 106712 - 131533 131484 0/31 3975
1131 106711 - 131532 131476 9/31 3903
1176 109141 109140,109139,109138,110352 135203 135199 1/26 3903
1176 109140 - 135202 135192 0/36 4177
1176 109139 - 135201 135183 0/36 4177
1176 109138 - 135200 135174 1/36 3903
1176 110352 - 136914 136913 0/36 4177
1132 106755 106754,106753,106752 131580 131576 31/31 3903
1132 106754 - 131579 131564 1/21 3903
1132 106753 - 131578 131556 21/21 3903
1132 106752 - 131577 131548 21/21 3903
1133 106789 106788,106787 131617 131614 1/31 3903
1133 106788 - 131616 131604 31/31 3903
1133 106787 - 131615 131592 0/31 3987
]],
            [[
1131 3980:0/2/2,3979:0/3/3,3978:0/0/0,3977:0/0/0,3976:0/0/0,3975:0/1/1,3974:0/0/0,3973:0/0/0,3972:0/0/0
1176 4177:0/1/1,4176:0/0/0,4175:0/0/0,4174:0/0/0,4236:0/0/0
1132 3984:0/3/3,3983:1/0/1,3982:0/0/0,3981:0/0/0
1133 3987:0/1/1,3986:0/0/0,3985:0/0/0
]],
        },
        {
            2915,
            165,
            2,
            4085,
            323,
            4084,
            { "Learned Leatherworker", "Lasting Leather", "Safeguarding Scales", "Flawless Fortes" },
            [[
1158 107921 107920,107919,107918 133278 133274 31/31 4085
1158 107920 - 133277 133266 31/31 4085
1158 107919 - 133276 133258 1/31 4085
1158 107918 - 133275 133250 14/31 4085
1157 107889 107888,107883 133242 133231 31/31 4085
1157 107888 107887,107886,107885,107884 133241 133223 31/31 4085
1157 107883 107882,107881,107880,107879 133236 133191 31/31 4085
1157 107887 - 133240 133215 21/21 4085
1157 107886 - 133239 133209 21/21 4085
1157 107885 - 133238 133203 21/21 4085
1157 107884 - 133237 133197 21/21 4085
1157 107882 - 133235 133183 21/21 4085
1157 107881 - 133234 133177 21/21 4085
1157 107880 - 133233 133171 21/21 4085
1157 107879 - 133232 133165 21/21 4085
1159 107993 107992,107987 133361 133350 1/31 4085
1159 107992 107991,107990,107989,107988 133360 133342 0/31 4117
1159 107987 107986,107985,107984,107983 133355 133310 0/31 4117
1159 107991 - 133359 133334 0/21 4116
1159 107990 - 133358 133328 0/21 4116
1159 107989 - 133357 133322 0/21 4116
1159 107988 - 133356 133316 0/21 4116
1159 107986 - 133354 133302 0/21 4111
1159 107985 - 133353 133296 0/21 4111
1159 107984 - 133352 133290 0/21 4111
1159 107983 - 133351 133284 0/21 4111
1156 107817 107816,107815 133159 133153 1/31 4085
1156 107816 - 133158 133145 0/31 4091
1156 107815 107814,107813,107812 133157 133137 0/31 4091
1156 107814 - 133156 133129 0/21 4089
1156 107813 - 133155 133123 0/21 4089
1156 107812 - 133154 133117 0/21 4089
]],
            [[
1158 4106:0/3/3,4105:0/0/0,4104:0/0/0,4103:0/0/0
1157 4102:0/2/2,4101:0/4/4,4100:1/0/1,4099:1/0/1,4098:1/0/1,4097:1/0/1,4096:0/4/4,]]
                .. [[4095:1/0/1,4094:1/0/1,4093:1/0/1,4092:1/0/1
1159 4117:0/0/0,4116:0/0/0,4115:0/0/0,4114:0/0/0,4113:0/0/0,4112:0/0/0,4111:0/0/0,]]
                .. [[4110:0/0/0,4109:0/0/0,4108:0/0/0,4107:0/0/0
1156 4091:0/0/0,4090:0/0/0,4089:0/0/0,4088:0/0/0,4087:0/0/0,4086:0/0/0
]],
        },
        {
            2918,
            197,
            7,
            3736,
            296,
            3735,
            { "Sin'dorei Finery", "Nimble Needlework", "Fabric Specialist", "Fiber Arts" },
            [[
1067 104216 104215,104211,104207 128816 128803 1/31 3736
1067 104215 104214,104213,104212 128815 128795 0/31 3749
1067 104211 104210,104209,104208 128811 128769 0/31 3749
1067 104207 104206,104205,104204 128807 128743 0/31 3749
1067 104214 - 128814 128787 0/21 3748
1067 104213 - 128813 128781 0/21 3748
1067 104212 - 128812 128775 0/21 3748
1067 104210 - 128810 128761 0/21 3744
1067 104209 - 128809 128755 0/21 3744
1067 104208 - 128808 128749 0/21 3744
1067 104206 - 128806 128735 0/21 3740
1067 104205 - 128805 128729 0/21 3740
1067 104204 - 128804 128723 0/21 3740
1070 104328 104327,104325 128942 128937 31/31 3736
1070 104327 104326 128941 128929 31/31 3736
1070 104325 104324 128939 128915 31/31 3736
1070 104326 - 128940 128921 21/21 3736
1070 104324 - 128938 128907 21/21 3736
1071 104350 104349,104348 128967 128964 31/31 3736
1071 104349 - 128966 128956 26/26 3736
1071 104348 - 128965 128949 26/26 3736
1072 104390 104389,104388,104387,104386 129012 129007 31/31 3736
1072 104389 - 129011 128999 31/31 3736
1072 104388 - 129010 128991 1/31 3736
1072 104387 - 129009 128983 1/31 3736
1072 104386 - 129008 128975 27/31 3736
]],
            [[
1067 3749:0/0/0,3748:0/0/0,3747:0/0/0,3746:0/0/0,3745:0/0/0,3744:0/0/0,3743:0/0/0,]]
                .. [[3742:0/0/0,3741:0/0/0,3740:0/0/0,3739:0/0/0,3738:0/0/0,3737:0/0/0
1070 3769:0/2/2,3768:0/1/1,3767:0/0/0,3766:0/1/1,3765:0/0/0
1071 3772:0/2/2,3771:0/0/0,3770:0/0/0
1072 3777:0/4/4,3776:0/0/0,3775:0/0/0,3774:0/0/0,3773:0/0/0
]],
        },
    }
end

local function profession(s, character, eq)
    local env, state = fixtureAPI(character, eq)
    state.guid = "K09-synthetic-" .. s[1]
    state.config = 800000 + s[1]
    state.unspent = 0
    state.info.professionID = s[1]
    state.info.parentProfessionID = s[2]
    state.info.profession = s[3]
    state.info.professionName = "Écriture 静かな手 " .. s[1]
    env.UnitGUID = function()
        return state.guid
    end
    env.GetProfessionInfo = function()
        return "Synthetic", 0, 100, 100, 0, 0, s[2]
    end
    env.C_TradeSkillUI.GetBaseProfessionInfo = function()
        return { professionID = s[2] }
    end
    env.C_TradeSkillUI.GetProfessionSlots = function(id)
        eq(id, s[3])
        return state.slots
    end
    env.C_TradeSkillUI.GetConcentrationCurrencyID = function(id)
        eq(id, s[1])
        return 50001
    end
    env.C_CurrencyInfo.GetCurrencyInfo = function()
        return { quantity = 0, maxQuantity = 1000 }
    end
    local f, tabs = topology(), {}
    for ti, id, ch, un, sp, rp, max, cost in s[8]:gmatch("(%d+) (%d+) (%S+) (%d+) (%d+) (%d+)/(%d+) (%d+)") do
        ti, id, un, sp, rp, max, cost =
            tonumber(ti), tonumber(id), tonumber(un), tonumber(sp), tonumber(rp), tonumber(max), tonumber(cost)
        if not tabs[ti] then
            local tab = { id = ti, root = id, name = s[7][#f.tabs + 1] }
            tabs[ti] = tab
            f.tabs[#f.tabs + 1] = tab
        end
        local children = {}
        for x in ch:gmatch("%d+") do
            children[#children + 1] = tonumber(x)
        end
        f.children[id], f.unlock[id], f.spend[id], f.currency[id] = children, un, sp, s[4]
        f.entries[un] = { type = 9, maxRanks = 1, definitionID = un + 900000, entryCost = {} }
        f.entries[sp] = { type = 7, maxRanks = max - 1, definitionID = sp + 900000, entryCost = {} }
        f.costs[id] = { { ID = cost, amount = 1 } }
        local active = { entryID = rp > 1 and sp or un, rank = rp > 1 and rp - 1 or rp }
        local nextEntry = rp < max and { entryID = rp == 0 and un or sp, rank = rp <= 1 and 1 or rp + 1 } or nil
        f.nodes[id] = {
            ID = id,
            type = 1,
            flags = 0,
            isAvailable = true,
            ranksPurchased = rp,
            currentRank = rp,
            activeRank = rp,
            ranksIncreased = 0,
            maxRanks = max,
            totalMaxRanks = max,
            activeEntry = active,
            nextEntry = nextEntry,
            entryIDs = { un, sp },
            entryIDsWithCommittedRanks = rp == 0 and {} or { active.entryID },
            entryIDToRanksIncreased = { [un] = 0, [sp] = 0 },
        }
    end
    for ti, text in s[9]:gmatch("(%d+) ([^\n]+)") do
        local rows = {
            { traitCurrencyID = s[4], quantity = 0, spent = s[5] },
            { traitCurrencyID = s[6], quantity = 0, spent = 4, maxQuantity = 4 },
        }
        for id, q, sp, max in text:gmatch("(%d+):(%d+)/(%d+)/(%d+)") do
            rows[#rows + 1] = {
                traitCurrencyID = tonumber(id),
                quantity = tonumber(q),
                spent = tonumber(sp),
                maxQuantity = tonumber(max),
            }
        end
        f.currencies[tonumber(ti)] = rows
    end
    local p, t = env.C_ProfSpecs, env.C_Traits
    p.GetConfigIDForSkillLine = function(id)
        eq(id, s[1])
        return state.config
    end
    p.GetCurrencyInfoForSkillLine = function(id)
        eq(id, s[1])
        return { numAvailable = state.unspent }
    end
    p.GetSpecTabIDsForSkillLine = function(id)
        eq(id, s[1])
        local out = {}
        for i, tab in ipairs(f.tabs) do
            out[i] = tab.id
        end
        return out
    end
    p.GetTabInfo = function(id)
        return { name = tabs[id].name }
    end
    p.GetRootPathForTab = function(id)
        return tabs[id] and tabs[id].root
    end
    p.GetChildrenForPath = function(id)
        return f.children[id]
    end
    p.GetUnlockEntryForPath = function(id)
        return f.unlock[id]
    end
    p.GetSpendEntryForPath = function(id)
        return f.spend[id]
    end
    p.GetSpendCurrencyForPath = function(id)
        return f.currency[id]
    end
    t.GetNodeInfo = function(config, id)
        eq(config, state.config)
        return f.nodes[id]
    end
    t.GetEntryInfo = function(config, id)
        eq(config, state.config)
        return f.entries[id]
    end
    t.GetDefinitionInfo = function(id)
        return { overrideName = "静かな手 Écriture " .. id }
    end
    t.GetNodeCost = function(config, id)
        eq(config, state.config)
        return f.costs[id]
    end
    t.GetTreeCurrencyInfo = function(config, id, exclude)
        eq(config, state.config)
        eq(exclude, true)
        return f.currencies[id]
    end
    return env, state
end

function Accounts.Packs(ns, character, eq)
    local packs, apply = {}, ns.Storage.Apply
    ns.Storage.Apply = function(db, who, id, obs, at, build)
        local g, why = apply(db, who, id, obs, at, build)
        if g then
            packs[#packs + 1] = assert(ns.Core.Copy({ who, id, obs, at, build }))
        end
        return g, why
    end
    local ok, why = xpcall(function()
        local function scan(env)
            local collector = ns.Collectors.New(env, ns.Core.Open(nil))
            assert(collector:Scan())
        end
        scan(inscription(character, eq))
        for _, spec in ipairs(specifications()) do
            scan(profession(spec, character, eq))
        end
        eq(#packs, 8, "host-derived packs")
    end, debug.traceback)
    ns.Storage.Apply = apply
    if not ok then
        error(why, 0)
    end
    return packs
end

-- A shared schema1 account captures exactly the eight genuine Core.Apply inputs,
-- without schema2's additional Core projections. Always restore the incoming hook.
function Accounts.K09Packs(ns, eq)
    local packs, apply = {}, ns.Core.Apply
    ns.Core.Apply = function(db, who, id, obs, at, build)
        local generation, reason = apply(db, who, id, obs, at, build)
        if generation then
            packs[#packs + 1] = assert(ns.Core.Copy({ who, id, obs, at, build }))
        end
        return generation, reason
    end
    local ok, why = xpcall(function()
        local who = { guid = "Player-Fixture-A", name = "Fixture", realm = "Synthetic" }
        local db = { schema = 1, characters = {} }
        local function scan(env)
            local collector = ns.Collectors.New(env, db)
            assert(collector:Scan())
        end
        scan(inscription(who, eq))
        for _, spec in ipairs(specifications()) do
            scan(profession(spec, who, eq))
        end
    end, debug.traceback)
    ns.Core.Apply = apply
    if not ok then
        error(why, 0)
    end
    return packs
end

Accounts.fixtureAPI = fixtureAPI
return Accounts
