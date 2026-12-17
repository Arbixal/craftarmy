-- Inert private profession inputs and counted P01 harness; no cases on import.
local Profession = {}

function Profession.NewHarness()
    local checks, passed, failed = 0, 0, 0
    local function check(ok, why)
        checks = checks + 1
        assert(ok, why or "assertion failed")
    end
    local function eq(a, b, why)
        check(a == b, (why or "equality") .. ": " .. tostring(a) .. " ~= " .. tostring(b))
    end
    local function case(name, fn)
        local ok, why = pcall(fn)
        if ok then
            passed = passed + 1
            print("PASS P01 " .. name)
        else
            failed = failed + 1
            print("FAIL P01 " .. name .. ": " .. tostring(why))
        end
    end
    return {
        check = check,
        eq = eq,
        case = case,
        counts = function()
            return passed, failed, checks
        end,
    }
end

function Profession.Bind(options)
    local NS, check, eq = options.ns, options.check, options.eq
    local C, D, S, V = NS.Core, NS.Data, NS.Storage, NS.ViewModel
    local specs = { { 2912, 182, 4 }, { 2916, 186, 6 }, { 2917, 393, 11 }, { 2908, 185, 5 }, { 2911, 356, 10 } }
    local function identity(spec)
        return { skillLineID = spec[1], parentID = spec[2], profession = spec[3], expansionID = 11 }
    end
    local function unchanged(root)
        local saved = {}
        local function visit(t)
            if type(t) ~= "table" or saved[t] then
                return
            end
            local r = { meta = getmetatable(t), entries = {} }
            saved[t] = r
            for k, v in next, t do
                r.entries[k] = v
                visit(k)
                visit(v)
            end
        end
        visit(root)
        return function()
            for t, r in pairs(saved) do
                eq(getmetatable(t), r.meta, "metatable unchanged")
                for k, v in next, r.entries do
                    eq(rawget(t, k), v, "edge unchanged")
                end
                for k in next, t do
                    check(r.entries[k] ~= nil, "no added edge")
                end
            end
        end
    end
    local function api(spec)
        local i = identity(spec)
        local s = {
            at = 100,
            slots = spec[3] == 5 and { 27, 26 } or spec[3] == 10 and { 28, 29, 30 } or { 25, 23, 24 },
            reads = {},
            staged = false,
            loading = false,
            link = "item:90023:8033:0:0",
            itemID = 90023,
        }
        s.info = {
            professionID = i.skillLineID,
            parentProfessionID = i.parentID,
            profession = i.profession,
            isPrimaryProfession = spec[3] ~= 5 and spec[3] ~= 10,
            skillLevel = 1,
            maxSkillLevel = 100,
            skillModifier = 0,
            sourceCounter = 1,
            professionName = "Fixture profession",
            expansionName = "Midnight",
        }
        s.parents = { [1] = 182, [2] = 186, [4] = 356, [5] = 185 }
        if spec[3] == 11 then
            s.parents[2] = 393
        end
        s.roster = { 1, 2, nil, 4, 5 }
        local e = { C_TradeSkillUI = {}, C_Item = {}, C_ProfSpecs = {}, C_Traits = {}, C_CurrencyInfo = {} }
        e.GetServerTime = function()
            return s.at
        end
        e.GetBuildInfo = function()
            return "fixture", "fixture", "date", 120105
        end
        e.GetLocale = function()
            return "fixture"
        end
        e.UnitGUID = function()
            return "PRIVATE-GUID"
        end
        e.UnitName = function()
            return "PRIVATE-NAME"
        end
        e.GetRealmName = function()
            return "PRIVATE-REALM"
        end
        e.InCombatLockdown = function()
            return s.combat == true
        end
        e.ProfessionsFrame = {
            IsShown = function()
                return s.shown ~= false
            end,
        }
        e.GetProfessions = function()
            return unpack(s.roster, 1, 5)
        end
        e.GetProfessionInfo = function(index)
            return "Fixture", 0, 0, 0, 0, 0, s.parents[index]
        end
        local t = e.C_TradeSkillUI
        for _, key in ipairs({
            "IsTradeSkillLinked",
            "IsTradeSkillGuild",
            "IsTradeSkillGuildMember",
            "IsNPCCrafting",
            "IsDataSourceChanging",
        }) do
            local k = key
            t[k] = function()
                return s[k] == true
            end
        end
        t.IsTradeSkillReady = function()
            return s.ready ~= false
        end
        t.GetChildProfessionInfo = function()
            return s.info
        end
        t.GetBaseProfessionInfo = function()
            return { professionID = s.base or i.parentID }
        end
        t.GetProfessionSlots = function()
            return s.slots
        end
        t.GetConcentrationCurrencyID = function()
            s.concReads = (s.concReads or 0) + 1
            error("N/A concentration API called")
        end
        t.GetItemCraftedQualityByItemInfo = function()
            return 3
        end
        t.GetItemCraftedQualityInfo = function()
            return { quality = 3, iconSmall = "fixture" }
        end
        e.ItemLocation = {
            CreateFromEquipmentSlot = function(_, slot)
                s.reads[#s.reads + 1] = slot
                return { slot = slot }
            end,
        }
        local item = e.C_Item
        item.DoesItemExist = function()
            return s.exists ~= false
        end
        item.GetItemLink = function()
            return s.link
        end
        item.GetItemID = function()
            return s.itemID
        end
        item.IsItemDataCached = function()
            return not s.loading
        end
        item.GetItemQuality = function()
            return 3
        end
        item.GetItemIcon = function()
            return 123
        end
        item.GetItemInfo = function(link)
            return "fixture", link, 3, 1, 1, "", "", 1, "", 123, 0, 0, 0, 0, 11
        end
        item.GetItemStats = function(link)
            if s.statsHook then
                return s.statsHook(link)
            end
            return { ITEM_MOD_DEFTNESS_SHORT = link == s.link and 25 or 20 }
        end
        item.RequestLoadItemData = function()
            s.requests = (s.requests or 0) + 1
        end
        e.C_TooltipInfo = {
            GetInventoryItem = function(_, slot)
                check(slot ~= 1, "no Head reads")
                return { lines = {} }
            end,
        }
        e.C_Timer = {
            After = function(_, fn)
                s.timer = fn
            end,
        }
        local p, tr = e.C_ProfSpecs, e.C_Traits
        p.GetConfigIDForSkillLine = function()
            s.configReads = (s.configReads or 0) + 1
            return 77
        end
        p.GetCurrencyInfoForSkillLine = function()
            s.kpReads = (s.kpReads or 0) + 1
            return { numAvailable = 7 }
        end
        p.GetSpecTabIDsForSkillLine = function()
            s.graphReads = (s.graphReads or 0) + 1
            return { 100 }
        end
        p.GetTabInfo = function()
            return { name = "Fixture tree" }
        end
        p.GetRootPathForTab = function()
            return 101
        end
        p.GetChildrenForPath = function()
            return {}
        end
        p.GetUnlockEntryForPath = function()
            return 201
        end
        p.GetSpendEntryForPath = function()
            return 202
        end
        p.GetSpendCurrencyForPath = function()
            return 900
        end
        tr.ConfigHasStagedChanges = function()
            return s.staged
        end
        tr.GetTreeCurrencyInfo = function()
            return { { traitCurrencyID = 900, quantity = 7, spent = 0 } }
        end
        tr.GetNodeInfo = function()
            return {
                ID = 101,
                type = 1,
                flags = 0,
                currentRank = 0,
                activeRank = 0,
                ranksPurchased = 0,
                ranksIncreased = 0,
                maxRanks = 10,
                totalMaxRanks = 10,
                isAvailable = false,
                entryIDs = { 201, 202 },
                entryIDsWithCommittedRanks = {},
                entryIDToRanksIncreased = {},
            }
        end
        tr.GetEntryInfo = function(_, id)
            return { type = 1, maxRanks = id == 201 and 0 or 10, definitionID = id + 100, entryCost = {} }
        end
        tr.GetNodeCost = function()
            return { { ID = 900, amount = 1 } }
        end
        e.C_CurrencyInfo.GetCurrencyInfo = function(_unusedId)
            s.currencyReads = (s.currencyReads or 0) + 1
            return { name = "Candidate|\nname", quantity = 650, maxQuantity = nil }
        end
        e.ITEM_MOD_DEFTNESS_SHORT = "Localized|\nlabel"
        return e, s
    end
    local function drain(job)
        while job.status == "running" do
            job:Step()
            check(job.steps <= 10000, "bounded job")
        end
        return job
    end
    local function scan(spec, schema)
        local e, s = api(spec)
        local db = schema == 2 and S.New() or { schema = 1, characters = {} }
        local r = NS.Collectors.New(e, db)
        check(r:Scan(), r.reason)
        local g = schema == 2 and S.Active(db, "PRIVATE-GUID", spec[1])
            or db.characters["PRIVATE-GUID"].professions[spec[1]].active
        return e, s, r, g, db
    end
    return {
        NS = NS,
        C = C,
        D = D,
        S = S,
        V = V,
        specs = specs,
        identity = identity,
        unchanged = unchanged,
        api = api,
        drain = drain,
        scan = scan,
    }
end

return Profession
