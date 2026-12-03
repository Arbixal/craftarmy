-- Pure injected fixtures only. No native environment, DB, or APIs are consulted.
-- Each suite Step resumes at most one fixture slice; capture pumping yields per unit.
local _, NS = ...
local C = NS.Core
local cases = {}
local fixtureViolation = false
local function case(name, fn)
    cases[#cases + 1] = { name = name, run = fn }
end
local function eq(a, b)
    if a ~= b then
        error("fixture equality failed: " .. tostring(a) .. " != " .. tostring(b), 0)
    end
end
local function yes(value)
    eq(not not value, true)
end
local function pause()
    coroutine.yield()
end

local function fixture()
    local s = {
        guid = "PRIVATE_PLAYER_GUID",
        combat = false,
        shown = true,
        orderShown = true,
        near = true,
        source = 1,
        config = 7,
        staged = false,
        clock = 1,
        orders = {},
        calls = {},
        forbidden = 0,
        info = {
            recipeID = 101,
            skillLineAbilityID = 201,
            learned = true,
            firstCraft = false,
            craftable = false,
            disabled = false,
            numSkillUps = 0,
            canSkillUp = false,
            maxTrivialLevel = 0,
        },
        schematic = {
            recipeID = 101,
            recipeType = 1,
            outputItemID = 301,
            quantityMin = 2,
            quantityMax = 3,
            isRecraft = false,
            hasCraftingOperationInfo = true,
            reagentSlotSchematics = {
                {
                    slotIndex = 1,
                    dataSlotIndex = 1,
                    dataSlotType = 1,
                    reagentType = 1,
                    required = true,
                    hiddenInCraftingForm = false,
                    quantityRequired = 4,
                    reagents = { { itemID = 401 }, { currencyID = 501 } },
                    variableQuantities = { { reagent = { currencyID = 501 }, quantity = 2 } },
                },
            },
        },
    }
    local e = {}
    local function bind(t, name, fn)
        t[name] = function(...)
            s.calls[name] = (s.calls[name] or 0) + 1
            if s.hook then
                s.hook(name)
            end
            return fn(...)
        end
    end
    bind(e, "UnitGUID", function(unit)
        eq(unit, "player")
        return s.guid
    end)
    bind(e, "InCombatLockdown", function()
        return s.combat
    end)
    bind(e, "debugprofilestop", function()
        s.clock = s.clock + 0.001
        return s.clock
    end)
    bind(e, "issecretvalue", function(v)
        return type(v) == "table" and rawequal(v, s.secret)
    end)
    bind(e, "GetBuildInfo", function()
        return "12.1.5", "70961", "PRIVATE_DATE", 120105
    end)
    bind(e, "GetLocale", function()
        return "enUS"
    end)
    bind(e, "GetServerTime", function()
        return 12345
    end)
    bind(e, "GetProfessions", function()
        return 1
    end)
    bind(e, "GetProfessionInfo", function(i)
        eq(i, 1)
        return "PRIVATE_NAME", 0, 1, 100, 0, 0, 773
    end)
    e.ProfessionsFrame = {}
    bind(e.ProfessionsFrame, "IsShown", function()
        return s.shown
    end)
    e.ProfessionsFrame.OrdersPage = {}
    e.ProfessionsFrame.OrdersPage.IsShown = function()
        return s.orderShown
    end
    local t = {}
    e.C_TradeSkillUI = t
    for _, name in ipairs({
        "IsTradeSkillLinked",
        "IsTradeSkillGuild",
        "IsTradeSkillGuildMember",
        "IsNPCCrafting",
        "IsDataSourceChanging",
    }) do
        bind(t, name, function()
            return false
        end)
    end
    bind(t, "IsTradeSkillReady", function()
        return true
    end)
    bind(t, "GetBaseProfessionInfo", function()
        return { professionID = 773 }
    end)
    bind(t, "GetChildProfessionInfo", function()
        return {
            professionID = 2913,
            parentProfessionID = 773,
            profession = 13,
            isPrimaryProfession = true,
            sourceCounter = s.source,
        }
    end)
    bind(t, "IsNearProfessionSpellFocus", function(p)
        eq(p, 13)
        return s.near
    end)
    bind(t, "IsRecipeInSkillLine", function(id, line)
        eq(id, 101)
        eq(line, 2913)
        return true
    end)
    bind(t, "GetRecipeInfo", function(id)
        eq(id, 101)
        return s.info
    end)
    bind(t, "GetRecipeSchematic", function(id, recraft)
        eq(id, 101)
        eq(recraft, false)
        return s.schematic
    end)
    bind(t, "IsRecipeFirstCraft", function()
        return false
    end)
    bind(t, "GetRecipeRequirements", function()
        return { { name = "PRIVATE_REQUIREMENT", met = false } }
    end)
    bind(t, "GetItemReagentQualityByItemInfo", function(id)
        eq(id, 401)
        return s.quality
    end)
    e.C_ProfSpecs = {
        GetConfigIDForSkillLine = function(id)
            eq(id, 2913)
            return s.config
        end,
    }
    e.C_Traits = {
        ConfigHasStagedChanges = function(id)
            eq(id, s.config)
            return s.staged
        end,
    }
    e.C_Item = {}
    bind(e.C_Item, "GetItemCount", function(id, bank, uses, reagentBank, account)
        eq(id, 401)
        eq(uses, false)
        eq(bank, reagentBank)
        if account then
            eq(bank, true)
            return 19
        end
        return bank and 12 or 5
    end)
    e.Enum = { BankType = { Character = 23, Account = 47 } }
    e.C_Bank = {}
    bind(e.C_Bank, "CanViewBank", function(v)
        yes(v == 23 or v == 47)
        return true
    end)
    bind(e.C_Bank, "CanUseBank", function(v)
        yes(v == 23 or v == 47)
        return false
    end)
    e.C_CraftingOrders = {}
    bind(e.C_CraftingOrders, "GetCrafterOrders", function()
        return s.orders
    end)
    bind(e.C_CraftingOrders, "GetClaimedOrder", function()
        return s.claimed
    end)
    e.C_AddOns = {}
    bind(e.C_AddOns, "GetAddOnMetadata", function(addon, key)
        eq(addon, "Auctionator")
        eq(key, "Version")
        return "357"
    end)
    bind(e.C_AddOns, "IsAddOnLoaded", function()
        return true, false
    end)
    local function forbidden()
        s.forbidden = s.forbidden + 1
        fixtureViolation = true
        error("FORBIDDEN_PRIVATE_PAYLOAD", 0)
    end
    e.Auctionator = {
        API = {
            v1 = {
                CreateShoppingList = forbidden,
                ConvertToSearchString = forbidden,
                GetShoppingListItems = forbidden,
                ConvertFromSearchString = forbidden,
            },
        },
    }
    -- Spies are deliberately outside every allowed read path. Exact method presence is
    -- tested without invoking them. Environment has no fallback to real globals.
    for _, name in ipairs({
        "CraftRecipe",
        "RecraftRecipe",
        "CraftSalvage",
        "CraftEnchant",
        "SetRecipeFavorite",
        "GetCraftingOperationInfo",
        "GetCraftingOperationInfoForOrder",
        "SetRecipeSourceTypeFilter",
        "SetRecipeCategoryFilter",
        "SetOnlyShowMakeableRecipes",
        "OpenTradeSkill",
    }) do
        t[name] = forbidden
    end
    for _, name in ipairs({ "RequestCrafterOrders", "ClaimOrder", "FulfillOrder", "ReleaseOrder", "CancelOrder" }) do
        e.C_CraftingOrders[name] = forbidden
    end
    for _, name in ipairs({
        "CreateFrame",
        "LoadAddOn",
        "BuyMerchantItem",
        "BuyTrainerService",
        "SendAddonMessage",
        "UnitName",
        "GetRealmName",
        "GetItemInfo",
        "RequestLoadItemDataByID",
        "SetClipboardText",
    }) do
        e[name] = forbidden
    end
    e.C_AddOns.LoadAddOn = forbidden
    e.C_ChatInfo = { SendAddonMessage = forbidden }
    e.CraftArmyDB = setmetatable({}, { __index = forbidden, __newindex = forbidden })
    e.CraftArmyDiagnosticsDB = e.CraftArmyDB
    return e, s
end

local function pump(p, token)
    for _ = 1, 514 do
        if not p.Step(token) then
            return p.Status()
        end
        pause()
    end
    error("fixture did not terminate", 0)
end
local function capture(p, kind, id, warband)
    local ok, token = p.Start(kind, id, warband)
    eq(ok, true)
    return pump(p, token)
end
local function complete(p, kind, id, warband)
    local status = capture(p, kind, id, warband)
    eq(status.status, "complete")
    return p.View()
end
local function failed(p, kind, id, reason)
    local status = capture(p, kind, id)
    eq(status.status, "incomplete")
    if reason then
        eq(status.reason, reason)
    end
    eq(p.View(), nil)
end
local function sampleOrder()
    return {
        orderID = "PRIVATE_ORDER_ID",
        customerGuid = "PRIVATE_CUSTOMER_GUID",
        customerName = "PRIVATE_CUSTOMER",
        crafterName = "PRIVATE_CRAFTER",
        customerNotes = "PRIVATE_NOTE",
        outputItemHyperlink = "PRIVATE_LINK",
        spellID = 101,
        skillLineAbilityID = 201,
        itemID = 301,
        orderType = 1,
        orderState = 2,
        expirationTime = 1,
        claimEndTime = 0,
        minQuality = 1,
        isRecraft = false,
        isFulfillable = false,
        reagentState = 0,
        tipAmount = 0,
        consortiumCut = 0,
        reagents = {
            {
                slotIndex = 1,
                source = 2,
                isBasicReagent = true,
                reagentInfo = { dataSlotIndex = 3, quantity = 4, reagent = { itemID = 401 } },
            },
        },
        npcOrderRewards = { { currencyType = 501, count = 2 }, { itemLink = "PRIVATE_REWARD_LINK", count = 1 } },
    }
end

local function uiFixture()
    local e, s = fixture()
    s.widgets, s.messages = {}, {}
    local make
    make = function(kind, parent)
        local w = { kind = kind, parent = parent, scripts = {}, events = {}, visible = false }
        s.widgets[#s.widgets + 1] = w
        if kind == "Frame" then
            s.window = w
        end
        if kind == "EditBox" then
            s.edit = w
        end
        local names = {
            "Hide",
            "Show",
            "SetSize",
            "SetPoint",
            "SetFrameStrata",
            "SetBackdrop",
            "SetBackdropColor",
            "SetBackdropBorderColor",
            "CreateFontString",
            "SetText",
            "SetWidth",
            "SetMultiLine",
            "SetAutoFocus",
            "SetFontObject",
            "SetMaxLetters",
            "SetScrollChild",
            "SetScript",
            "EnableKeyboard",
            "SetPropagateKeyboardInput",
            "UnregisterAllEvents",
            "RegisterEvent",
            "SetFocus",
            "HighlightText",
        }
        for _, name in ipairs(names) do
            w[name] = function(self, a, b, c)
                eq(self, w)
                local result
                if name == "SetScript" then
                    w.scripts[a] = b
                elseif name == "RegisterEvent" then
                    w.events[a] = true
                    result = true
                elseif name == "UnregisterAllEvents" then
                    w.events = {}
                elseif name == "SetText" then
                    w.text = a
                    if w.scripts.OnTextChanged then
                        w.scripts.OnTextChanged(w, false)
                    end
                elseif name == "Show" then
                    w.visible = true
                    if w.scripts.OnShow then
                        w.scripts.OnShow(w)
                    end
                elseif name == "Hide" then
                    local was = w.visible
                    w.visible = false
                    if was and w.scripts.OnHide then
                        w.scripts.OnHide(w)
                    end
                elseif name == "CreateFontString" then
                    result = make("FontString", w)
                elseif name == "SetScrollChild" then
                    w.child = a
                elseif name == "SetFocus" then
                    w.focus = true
                elseif name == "HighlightText" then
                    w.highlight = true
                elseif name == "SetMaxLetters" then
                    w.maxLetters = a
                end
                if s.uiHook then
                    s.uiHook(name, w, a, b, c)
                end
                return result
            end
        end
        return w
    end
    e.CreateFrame = function(kind, name, parent)
        eq(name, nil)
        local w = make(kind, parent)
        if s.uiHook then
            s.uiHook("CreateFrame", w)
        end
        return w
    end
    e.print = function(text)
        s.messages[#s.messages + 1] = text
    end
    return e, s
end
local function driveController(controller, state, limit)
    for _ = 1, limit or 514 do
        local callback = state.window and state.window.scripts.OnUpdate
        if not callback then
            return controller.Status()
        end
        callback(state.window, 0.01)
        pause()
    end
    error("controller fixture did not terminate", 0)
end
local function event(state, name)
    local callback = state.window.scripts.OnEvent
    if callback then
        callback(state.window, name, "PRIVATE_EVENT_PAYLOAD")
    end
end

case("recipe nested schema, false and zero retained, no preview", function()
    local e, s = fixture()
    local p = NS.NewCapture(e)
    local v = complete(p, "recipe", 101)
    eq(v.info.learned, true)
    eq(v.info.canSkillUp, false)
    eq(v.info.numSkillUps, 0)
    eq(v.info.previousRecipeID, "unknown")
    eq(v.firstCraftAPI, false)
    eq(v.schematic.quantityMin, 2)
    eq(v.schematic.quantityMax, 3)
    local slot = v.schematic.slots[1]
    eq(slot.reagents[1].itemID, 401)
    eq(slot.reagents[1].quality, "unknown")
    eq(slot.reagents[2].currencyID, 501)
    eq(slot.variableQuantities[1].reagent.currencyID, 501)
    eq(slot.variableQuantities[1].quantity, 2)
    eq(v.requirements[1].met, false)
    eq(v.operationPreview, "not collected")
    eq(s.forbidden, 0)
    yes(#p.Export() < 65536)
    eq(p.Export():find("PRIVATE", 1, true), nil)
end)
case("unlearned is an observation, not absent or route credit", function()
    local e, s = fixture()
    s.info.learned = false
    s.info.firstCraft = true
    local v = complete(NS.NewCapture(e), "recipe", 101)
    eq(v.info.learned, false)
    eq(v.info.firstCraft, true)
    eq(v.rewardAndFutureSkillGain, "unknown")
end)
case("quality API absent is unsupported, rarity never substituted", function()
    local e, s = fixture()
    e.C_TradeSkillUI.GetItemReagentQualityByItemInfo = nil
    s.schematic.reagentSlotSchematics[1].reagents[1].rarity = 4
    local v = complete(NS.NewCapture(e), "recipe", 101)
    eq(v.schematic.slots[1].reagents[1].quality, "unsupported")
end)
case("observed reagent quality comes from exact item read", function()
    local e, s = fixture()
    s.quality = 2
    local v = complete(NS.NewCapture(e), "recipe", 101)
    eq(v.schematic.slots[1].reagents[1].quality, 2)
    eq(s.calls.GetItemReagentQualityByItemInfo, 1)
end)
case("closed context avoids profession reads and reports unknown presence", function()
    local e, s = fixture()
    s.shown = false
    local v = complete(NS.NewCapture(e), "context")
    eq(v.profession.visible, false)
    yes(v.profession.readiness:find("unknown", 1, true))
    eq(s.calls.GetChildProfessionInfo, nil)
    eq(s.calls.GetProfessions, nil)
end)
case("missing frame context is unknown, not profession absence", function()
    local e, s = fixture()
    e.ProfessionsFrame = nil
    eq(complete(NS.NewCapture(e), "context").profession.visible, "unknown")
    eq(s.calls.GetChildProfessionInfo, nil)
end)
case("Auctionator loading and loaded are distinct; presence only", function()
    local e, s = fixture()
    local p = NS.NewCapture(e)
    local v = complete(p, "context")
    eq(v.auctionator.loadedOrLoading, true)
    eq(v.auctionator.loaded, false)
    eq(v.auctionator.version, "357")
    eq(v.auctionator.methods.CreateShoppingList, true)
    eq(s.forbidden, 0)
    eq(p.Export():find("PRIVATE", 1, true), nil)
end)
case("optional Auctionator metadata missing does not invent version", function()
    local e = fixture()
    e.C_AddOns = nil
    e.Auctionator = nil
    local v = complete(NS.NewCapture(e), "context")
    eq(v.auctionator.version, "unknown")
    eq(v.auctionator.loaded, "unknown")
    eq(v.auctionator.v1Present, false)
end)
case("inventory counts overlap; no Warband access without opt in", function()
    local e, s = fixture()
    s.shown = false
    local v = complete(NS.NewCapture(e), "inventory", 401)
    eq(v.counts.bags, 5)
    eq(v.counts.personalInclusive, 12)
    eq(v.counts.warbandInclusive, "not collected")
    eq(v.bank.Account, nil)
    eq(v.bank.Character.bankType, 23)
    eq(v.bank.Character.canUse, false)
    eq(s.calls.GetItemCount, 2)
    eq(s.calls.CanViewBank, 1)
    eq(s.calls.GetProfessions, nil)
end)
case("explicit Warband inclusive count and runtime enum", function()
    local e, s = fixture()
    local v = complete(NS.NewCapture(e), "inventory", 401, true)
    eq(v.counts.warbandInclusive, 19)
    eq(v.bank.Account.bankType, 47)
    eq(s.calls.GetItemCount, 3)
    eq(s.calls.CanUseBank, 2)
end)
case("unknown bank capability never becomes false or zero", function()
    local e, s = fixture()
    e.Enum = nil
    local v = complete(NS.NewCapture(e), "inventory", 401, true)
    eq(v.bank.Character.canView, "unknown")
    eq(v.bank.Account.bankType, "unknown")
    eq(s.calls.CanViewBank, nil)
end)
case("optional bank nil stays unknown", function()
    local e = fixture()
    e.C_Bank.CanViewBank = function() end
    local v = complete(NS.NewCapture(e), "inventory", 401)
    eq(v.bank.Character.canView, "unknown")
end)
case("empty cached orders are not current absence", function()
    local e, s = fixture()
    local v = complete(NS.NewCapture(e), "orders")
    eq(next(v.entries), nil)
    eq(v.availability, "unknown")
    eq(v.coverage, "unknown")
    eq(v.claimed, "unknown; no qualified claimed observation")
    eq(s.forbidden, 0)
end)
case("expired cached order nested fields and private identities redacted", function()
    local e, s = fixture()
    s.orders = { sampleOrder() }
    s.claimed = sampleOrder()
    local p = NS.NewCapture(e)
    local v = complete(p, "orders")
    eq(v.entries[1].expirationTime, 1)
    eq(v.entries[1].reagents[1].reagentInfo.quantity, 4)
    eq(v.entries[1].reagents[1].reagentInfo.reagent.itemID, 401)
    eq(v.entries[1].npcRewards[1].currencyType, 501)
    eq(v.entries[1].npcRewards[2].itemID, "unknown")
    eq(v.claimedCacheMatch, "not inferred")
    eq(v.shoppingReduction, "not applied")
    eq(p.Export():find("PRIVATE", 1, true), nil)
    eq(s.forbidden, 0)
end)

for _, name in ipairs({
    "IsTradeSkillLinked",
    "IsTradeSkillGuild",
    "IsTradeSkillGuildMember",
    "IsNPCCrafting",
    "IsDataSourceChanging",
    "IsTradeSkillReady",
}) do
    for _, mode in ipairs({ "opposite", "nil", "throw" }) do
        case("profession guard " .. name .. " " .. mode, function()
            local e = fixture()
            e.C_TradeSkillUI[name] = function()
                if mode == "throw" then
                    error("PRIVATE_THROW", 0)
                end
                if mode == "nil" then
                    return nil
                end
                return name ~= "IsTradeSkillReady"
            end
            local p = NS.NewCapture(e)
            failed(p, "recipe", 101)
            eq(p.Export():find("PRIVATE", 1, true), nil)
        end)
    end
end
local unsafe = {
    {
        "closed",
        function(_, s)
            s.shown = false
        end,
    },
    {
        "combat",
        function(_, s)
            s.combat = true
        end,
    },
    {
        "combat nil",
        function(e)
            e.InCombatLockdown = function() end
        end,
    },
    {
        "wrong expansion",
        function(e)
            e.C_TradeSkillUI.GetChildProfessionInfo = function()
                return {
                    professionID = 2828,
                    parentProfessionID = 773,
                    profession = 13,
                    isPrimaryProfession = true,
                    sourceCounter = 1,
                }
            end
        end,
    },
    {
        "wrong base",
        function(e)
            e.C_TradeSkillUI.GetBaseProfessionInfo = function()
                return { professionID = 164 }
            end
        end,
    },
    {
        "unlearned primary",
        function(e)
            e.GetProfessionInfo = function()
                return "ignored", 0, 0, 0, 0, 0, 164
            end
        end,
    },
    {
        "staged",
        function(_, s)
            s.staged = true
        end,
    },
    {
        "staged unknown",
        function(_, s)
            s.staged = nil
        end,
    },
    {
        "source nil",
        function(_, s)
            s.source = nil
        end,
    },
    {
        "config zero",
        function(_, s)
            s.config = 0
        end,
    },
    {
        "GUID nil",
        function(_, s)
            s.guid = nil
        end,
    },
    {
        "GUID secret",
        function(_, s)
            s.secret = {}
            s.guid = s.secret
        end,
    },
    {
        "orders closed",
        function(_, s)
            s.orderShown = false
        end,
        "orders",
    },
    {
        "orders frame missing",
        function(e)
            e.ProfessionsFrame.OrdersPage = nil
        end,
        "orders",
    },
    {
        "orders focus unknown",
        function(_, s)
            s.near = nil
        end,
        "orders",
    },
}
for _, spec in ipairs(unsafe) do
    case("unsafe context " .. spec[1], function()
        local e, s = fixture()
        spec[2](e, s)
        if spec[3] then
            failed(NS.NewCapture(e), spec[3])
        else
            failed(NS.NewCapture(e), "recipe", 101)
        end
    end)
end
for _, mode in ipairs({ "nil", "false", "zero", "negative", "nan", "infinite", "string", "secret", "throw" }) do
    case("required count primitive " .. mode, function()
        local e, s = fixture()
        s.secret = {}
        e.C_Item.GetItemCount = function()
            if mode == "nil" then
                return nil
            elseif mode == "false" then
                return false
            elseif mode == "zero" then
                return 0
            elseif mode == "negative" then
                return -1
            elseif mode == "nan" then
                return 0 / 0
            elseif mode == "infinite" then
                return math.huge
            elseif mode == "string" then
                return "0"
            elseif mode == "secret" then
                return s.secret
            else
                error("PRIVATE_ERROR", 0)
            end
        end
        local p = NS.NewCapture(e)
        if mode == "zero" then
            eq(complete(p, "inventory", 401).counts.bags, 0)
        else
            failed(p, "inventory", 401)
        end
        eq(p.Export():find("PRIVATE", 1, true), nil)
    end)
end
local malformed = {
    {
        "recipe missing",
        function(e)
            e.C_TradeSkillUI.GetRecipeInfo = nil
        end,
    },
    {
        "recipe nil",
        function(_, s)
            s.info = nil
        end,
    },
    {
        "recipe variant",
        function(_, s)
            s.info.recipeID = 102
        end,
        "variant_mismatch",
    },
    {
        "schematic variant",
        function(_, s)
            s.schematic.recipeID = 102
        end,
        "variant_mismatch",
    },
    {
        "unverified membership",
        function(e)
            e.C_TradeSkillUI.IsRecipeInSkillLine = function()
                return false
            end
        end,
        "membership",
    },
    {
        "required output nil",
        function(_, s)
            s.schematic.quantityMax = nil
        end,
    },
    {
        "inverted output",
        function(_, s)
            s.schematic.quantityMax = 1
        end,
    },
    {
        "native metatable",
        function(_, s)
            setmetatable(s.info, {
                __index = function()
                    error("PRIVATE")
                end,
            })
        end,
    },
    {
        "sparse slots",
        function(_, s)
            s.schematic.reagentSlotSchematics[3] = s.schematic.reagentSlotSchematics[1]
        end,
    },
    {
        "cyclic schema",
        function(_, s)
            local slots = s.schematic.reagentSlotSchematics
            slots[1].reagents = slots
        end,
    },
    {
        "item plus currency",
        function(_, s)
            s.schematic.reagentSlotSchematics[1].reagents[1].currencyID = 1
        end,
    },
    {
        "flat variable schema",
        function(_, s)
            s.schematic.reagentSlotSchematics[1].variableQuantities = { { itemID = 401, quantity = 1 } }
        end,
    },
    {
        "oversized list",
        function(_, s)
            s.schematic.reagentSlotSchematics[129] = {}
        end,
    },
    {
        "secret learned flag",
        function(_, s)
            s.secret = {}
            s.info.learned = s.secret
        end,
    },
    {
        "quality error",
        function(e)
            e.C_TradeSkillUI.GetItemReagentQualityByItemInfo = function()
                error("PRIVATE")
            end
        end,
    },
}
for _, spec in ipairs(malformed) do
    case("malformed capture " .. spec[1], function()
        local e, s = fixture()
        spec[2](e, s)
        local p = NS.NewCapture(e)
        failed(p, "recipe", 101, spec[3])
        eq(p.Export():find("PRIVATE", 1, true), nil)
    end)
end
case("orders over20 explicitly incomplete without publishing", function()
    local e, s = fixture()
    for i = 1, 21 do
        s.orders[i] = sampleOrder()
    end
    failed(NS.NewCapture(e), "orders", nil, "orders_truncated")
end)
case("large projected order response exceeds model fields without limit changes", function()
    local e, s = fixture()
    for i = 1, 20 do
        s.orders[i] = sampleOrder()
    end
    failed(NS.NewCapture(e), "orders", nil, "field_budget")
end)
case("private arbitrary unknown fields and cycles are never traversed", function()
    local e, s = fixture()
    s.info.private = s.info
    s.info.name = string.rep("PRIVATE", 10000)
    local p = NS.NewCapture(e)
    complete(p, "recipe", 101)
    eq(p.Export():find("PRIVATE", 1, true), nil)
end)
case("five retained successes; public mutations never poison old report", function()
    local e = fixture()
    local p = NS.NewCapture(e)
    for _ = 1, 7 do
        complete(p, "inventory", 401)
        pause()
    end
    eq(p.Status().retained, 5)
    local before = p.Export()
    local view = p.View()
    view.counts.bags = 999
    view.player = "POISON"
    local status = p.Status()
    status.retained = 999
    eq(before, p.Export())
    eq(p.View().counts.bags, 5)
end)
case("failed attempts preserve successful capture and observed time", function()
    local e, s = fixture()
    local p = NS.NewCapture(e)
    complete(p, "inventory", 401)
    s.combat = true
    eq(capture(p, "recipe", 101).status, "incomplete")
    eq(p.View().kind, "inventory")
    eq(p.View().observedTime, 12345)
    eq(p.Status().retained, 1)
end)

for _, name in ipairs({
    "GetRecipeInfo",
    "GetRecipeSchematic",
    "IsRecipeFirstCraft",
    "GetRecipeRequirements",
    "GetItemReagentQualityByItemInfo",
}) do
    for _, mode in ipairs({ "alt", "source", "relearned", "close", "combat", "cancel", "replace" }) do
        case("read bracket drift " .. name .. " " .. mode, function()
            local e, s = fixture()
            local p = NS.NewCapture(e)
            local fired = false
            s.hook = function(called)
                if called ~= name or fired then
                    return
                end
                fired = true
                if mode == "alt" then
                    s.guid = "OTHER_PRIVATE_GUID"
                elseif mode == "source" then
                    s.source = s.source + 1
                elseif mode == "relearned" then
                    s.config = s.config + 1
                elseif mode == "close" then
                    s.shown = false
                elseif mode == "combat" then
                    s.combat = true
                elseif mode == "cancel" then
                    p.Cancel()
                else
                    p.Start("inventory", 401)
                end
            end
            local status = capture(p, "recipe", 101)
            yes(fired)
            eq(p.View(), nil)
            if mode == "replace" then
                eq(status.kind, "inventory")
                eq(status.status, "running")
            else
                eq(status.status, "incomplete")
            end
        end)
    end
end
case("yield drift before publication cannot commit", function()
    local control = NS.NewCapture(fixture())
    complete(control, "inventory", 401)
    local e, s = fixture()
    local p = NS.NewCapture(e)
    local _, token = p.Start("inventory", 401)
    for _ = 1, control.Status().units - 1 do
        yes(p.Step(token))
        pause()
    end
    s.guid = "OTHER_PRIVATE_GUID"
    eq(pump(p, token).reason, "identity_drift")
    eq(p.View(), nil)
end)
case("stale frame tokens cannot advance replacement", function()
    local e = fixture()
    local p = NS.NewCapture(e)
    local _, old = p.Start("recipe", 101)
    yes(p.Step(old))
    local _, new = p.Start("inventory", 401)
    eq(p.Step(old), false)
    eq(p.Status().units, 0)
    eq(pump(p, new).status, "complete")
    eq(p.View().kind, "inventory")
end)
case("reentrant Step on native callback does not resume busy coroutine", function()
    local e, s = fixture()
    local p = NS.NewCapture(e)
    local _, token = p.Start("inventory", 401)
    s.hook = function(name)
        if name == "GetItemCount" then
            eq(p.Step(token), false)
        end
    end
    eq(pump(p, token).status, "complete")
end)
for _, scope in ipairs({ "inventory", "profession", "orders", "combat", "close" }) do
    case("explicit invalidation " .. scope, function()
        local e = fixture()
        local p = NS.NewCapture(e)
        local kind = scope == "inventory" and "inventory" or "orders"
        local _, token = p.Start(kind, kind == "inventory" and 401 or nil)
        yes(p.Step(token))
        p.Invalidate(scope)
        eq(p.Step(token), false)
        eq(p.Status().reason, "invalidated")
        eq(p.View(), nil)
    end)
end
case("unrelated stock event does not retire context metadata observation", function()
    local e = fixture()
    local p = NS.NewCapture(e)
    local _, token = p.Start("context")
    p.Invalidate("inventory")
    eq(pump(p, token).status, "complete")
end)
for _, mode in ipairs({ "missing", "backward", "nan", "throw", "slow", "replace", "secret" }) do
    case("safe clock " .. mode, function()
        local e, s = fixture()
        local p = NS.NewCapture(e)
        local n = 0
        s.secret = {}
        if mode == "missing" then
            e.debugprofilestop = nil
        else
            e.debugprofilestop = function()
                n = n + 1
                if mode == "throw" then
                    error("PRIVATE_CLOCK")
                elseif mode == "nan" then
                    return 0 / 0
                elseif mode == "secret" then
                    return s.secret
                elseif mode == "backward" then
                    return 10 - n
                elseif mode == "slow" then
                    return n * 101
                elseif mode == "replace" and n == 3 then
                    p.Start("inventory", 401)
                end
                return n
            end
        end
        local st = capture(p, "inventory", 401)
        eq(p.View(), nil)
        if mode == "replace" then
            eq(st.status, "running")
            eq(st.units, 0)
        else
            eq(st.status, "incomplete")
        end
        eq(p.Export():find("PRIVATE", 1, true), nil)
    end)
end
case("precise-seconds fallback and idle frame gaps are not callback time", function()
    local e, s = fixture()
    e.debugprofilestop = nil
    e.GetTimePreciseSec = function()
        s.clock = s.clock + 0.000001
        return s.clock
    end
    local p = NS.NewCapture(e)
    local _, token = p.Start("inventory", 401)
    yes(p.Step(token))
    s.clock = s.clock + 3
    pause()
    eq(pump(p, token).status, "complete")
end)
case("slow captured native callback stops after return", function()
    local e, s = fixture()
    local p = NS.NewCapture(e)
    s.hook = function(name)
        if name == "GetItemCount" then
            s.clock = s.clock + 101
        end
    end
    failed(p, "inventory", 401, "timing_budget")
    eq(s.calls.GetItemCount, 1)
end)
case("reentrant secret checker cancels without retiring replacement", function()
    local e = fixture()
    local p = NS.NewCapture(e)
    local fired = false
    e.issecretvalue = function()
        if not fired then
            fired = true
            p.Start("inventory", 401)
        end
        return false
    end
    local st = capture(p, "recipe", 101)
    eq(st.status, "running")
    eq(st.kind, "inventory")
    eq(st.units, 0)
    eq(p.View(), nil)
end)

-- Pure model budgets are tested independently of the stricter 512 scheduled units.
local function encode(model)
    return C.Encode(model, pause)
end
case("deterministic export and control character escaping", function()
    local a = encode({ b = false, a = '"\\\n\0', c = 0 })
    local b = encode({ c = 0, a = '"\\\n\0', b = false })
    eq(a, b)
    yes(a:find("\\u000a", 1, true))
    yes(a:find("\\u0000", 1, true))
end)
local modelBudgets = {
    {
        "string_budget",
        function()
            return { a = string.rep("a", 1025) }
        end,
    },
    {
        "table_budget",
        function()
            local v = {}
            for i = 1, 129 do
                v[i] = 1
            end
            return v
        end,
    },
    {
        "depth_budget",
        function()
            local v = {}
            local p = v
            for _ = 1, 8 do
                p.x = {}
                p = p.x
            end
            return v
        end,
    },
    {
        "field_budget",
        function()
            local v = {}
            for i = 1, 5 do
                v[i] = {}
                for k = 1, 110 do
                    v[i][k] = 0
                end
            end
            return v
        end,
    },
    {
        "byte_budget",
        function()
            local v = {}
            for i = 1, 70 do
                v[i] = string.rep("a", 1024)
            end
            return v
        end,
    },
    {
        "invalid_model",
        function()
            local v = {}
            v.x = v
            return v
        end,
    },
}
for _, spec in ipairs(modelBudgets) do
    case("model budget " .. spec[1], function()
        local thread = coroutine.create(function()
            return encode(spec[2]())
        end)
        for _ = 1, 600 do
            local ok, why = coroutine.resume(thread)
            if not ok then
                eq(why, spec[1])
                return
            end
            if coroutine.status(thread) == "dead" then
                error("budget did not fail", 0)
            end
            pause()
        end
        error("budget fixture did not terminate", 0)
    end)
end
case("status and export never advance capture or read native APIs", function()
    local e, s = fixture()
    local p = NS.NewCapture(e)
    p.Start("inventory", 401)
    p.Status()
    p.View()
    p.Export()
    eq(next(s.calls), nil)
    eq(p.Status().units, 0)
    eq(s.forbidden, 0)
end)
case("invalid pure requests do not replace or read", function()
    local e, s = fixture()
    local p = NS.NewCapture(e)
    for _, id in ipairs({ 0, -1, 1.5, "401", math.huge, 2147483648 }) do
        eq(p.Start("inventory", id), false)
    end
    eq(p.Start("context", 1), false)
    eq(p.Start("recipe", 101, true), false)
    eq(p.Start("inventory", 401, "warband"), false)
    eq(next(s.calls), nil)
end)

case("at most one captured API unit per frame", function()
    local e, s = fixture()
    local p = NS.NewCapture(e)
    local captureNames = {
        GetBuildInfo = true,
        GetLocale = true,
        GetServerTime = true,
        IsRecipeInSkillLine = true,
        GetRecipeInfo = true,
        GetRecipeSchematic = true,
        IsRecipeFirstCraft = true,
        GetRecipeRequirements = true,
        GetItemReagentQualityByItemInfo = true,
    }
    local count = 0
    s.hook = function(name)
        if captureNames[name] then
            count = count + 1
            yes(count <= 1)
        end
    end
    local _, token = p.Start("recipe", 101)
    repeat
        count = 0
        local more = p.Step(token)
        pause()
    until not more
    eq(p.Status().status, "complete")
end)
case("cancel at every inventory yield, including serialization/publication boundary", function()
    local e = fixture()
    local control = NS.NewCapture(e)
    complete(control, "inventory", 401)
    local units = control.Status().units
    for stop = 1, units - 1 do
        local env = fixture()
        local p = NS.NewCapture(env)
        local _, token = p.Start("inventory", 401)
        for _ = 1, stop do
            yes(p.Step(token))
            pause()
        end
        p.Cancel()
        eq(p.Step(token), false)
        eq(p.View(), nil)
        eq(p.Status().reason, "cancelled")
        pause()
    end
end)
case("source drift at every recipe yield cannot publish partial observation", function()
    local e = fixture()
    local control = NS.NewCapture(e)
    complete(control, "recipe", 101)
    local units = control.Status().units
    for stop = 1, units - 1 do
        local env, s = fixture()
        local p = NS.NewCapture(env)
        local _, token = p.Start("recipe", 101)
        for _ = 1, stop do
            yes(p.Step(token))
            pause()
        end
        s.source = 2
        eq(p.Step(token), false)
        eq(p.View(), nil)
        eq(p.Status().reason, "source_drift")
        pause()
    end
end)
case("frame method reentrancy cannot overwrite replacement", function()
    local e = fixture()
    local p = NS.NewCapture(e)
    local fired = false
    e.ProfessionsFrame.IsShown = function()
        if not fired then
            fired = true
            p.Start("inventory", 401)
        end
        return true
    end
    local st = capture(p, "recipe", 101)
    eq(st.kind, "inventory")
    eq(st.status, "running")
    eq(st.units, 0)
    eq(p.View(), nil)
end)
case("inventory event cancels recipe flags that depend on stock", function()
    local e = fixture()
    local p = NS.NewCapture(e)
    local _, token = p.Start("recipe", 101)
    yes(p.Step(token))
    p.Invalidate("inventory")
    eq(p.Step(token), false)
    eq(p.Status().reason, "invalidated")
end)
case("missing optional field is unknown, invalid optional field is incomplete", function()
    local e, s = fixture()
    s.info.learned = nil
    local p = NS.NewCapture(e)
    eq(complete(p, "recipe", 101).info.learned, "unknown")
    s.info.learned = "false"
    eq(capture(p, "recipe", 101).status, "incomplete")
    eq(p.View().info.learned, "unknown")
    eq(p.Status().retained, 1)
end)
case("only token-form optional metadata is exported", function()
    local e = fixture()
    e.C_AddOns.GetAddOnMetadata = function()
        return "PRIVATE Person - Realm"
    end
    local p = NS.NewCapture(e)
    eq(complete(p, "context").auctionator.version, "unknown")
    eq(p.Export():find("PRIVATE", 1, true), nil)
end)
case("enum values are validated, never assumed from similar constants", function()
    local e = fixture()
    e.Enum.BankType.Character = "23"
    failed(NS.NewCapture(e), "inventory", 401, "invalid_primitive")
end)
case("missing secret-value safety primitive fails closed", function()
    local e = fixture()
    e.issecretvalue = nil
    failed(NS.NewCapture(e), "inventory", 401, "unavailable")
end)
case("secret-value safety primitive error fails closed without payload", function()
    local e = fixture()
    e.issecretvalue = function()
        error("PRIVATE_SECRET_ERROR")
    end
    local p = NS.NewCapture(e)
    failed(p, "inventory", 401, "secret")
    eq(p.Export():find("PRIVATE", 1, true), nil)
end)
case("malformed required order reagent structure is incomplete", function()
    local e, s = fixture()
    s.orders = { sampleOrder() }
    s.orders[1].reagents[1].reagentInfo = nil
    failed(NS.NewCapture(e), "orders", nil, "invalid_structure")
end)

for _, input in ipairs({
    "r 101",
    "recipe",
    "recipe 0",
    "recipe -1",
    "recipe 1.5",
    "recipe 1e2",
    "recipe 0x65",
    "recipe 2147483648",
    "recipe 101junk",
    "recipe 101 extra",
    "recipe 101;CraftRecipe()",
    "recipe +101",
    "inventory",
    "inventory 0",
    "inventory 401 true",
    "inventory 401 Warband",
    "inventory 401 warband extra",
    "context extra",
    "orders 1",
    "status extra",
    "cancel extra",
    "export extra",
    "selftest extra",
    "help extra",
    "context\n",
    "context\0",
    "recipe\n101",
    "recipe\127101",
    "unknown",
    "RECIPE 101",
    string.rep("x", 129),
}) do
    case("strict rejected command " .. input:gsub("%c", "?"), function()
        eq(NS.ParseCommand(input), nil)
        local e, s = uiFixture()
        local p = NS.NewController(e)
        eq(p.Handle(input), false)
        eq(#s.widgets, 0)
        eq(p.Status().status, "idle")
        eq(s.calls.UnitGUID, nil)
        eq(s.calls.InCombatLockdown, nil)
        eq(s.calls.debugprofilestop, nil)
        eq(#s.messages, 1)
        eq(s.messages[1]:find("PRIVATE", 1, true), nil)
    end)
end
for _, input in ipairs({
    "",
    "help",
    "context",
    "orders",
    "status",
    "cancel",
    "export",
    "selftest",
    "recipe 1",
    "recipe 2147483647",
    "inventory 401",
    "inventory 401 warband",
    "\t recipe\t101 ",
}) do
    case("strict accepted command " .. input, function()
        yes(NS.ParseCommand(input))
    end)
end
case("controller is lazy and only manual frame callbacks advance capture", function()
    local e, s = uiFixture()
    local p = NS.NewController(e)
    eq(#s.widgets, 0)
    eq(next(s.calls), nil)
    eq(p.Handle("inventory 401").status, "running")
    eq(s.calls.GetItemCount, nil)
    eq(p.Handle("status").units, 0)
    eq(s.calls.GetItemCount, nil)
    local st = driveController(p, s)
    eq(st.status, "complete")
    eq(st.retained, 1)
    eq(s.calls.GetItemCount, 2)
    eq(s.window.scripts.OnUpdate, nil)
    eq(s.window.scripts.OnEvent, nil)
    eq(next(s.window.events), nil)
    eq(p.Export():find("PRIVATE", 1, true), nil)
end)
case("controller Warband opt in registers account invalidation only explicitly", function()
    local e, s = uiFixture()
    local p = NS.NewController(e)
    p.Handle("inventory 401")
    eq(s.window.events.PLAYER_ACCOUNT_BANK_TAB_SLOTS_CHANGED, nil)
    eq(driveController(p, s).status, "complete")
    eq(s.calls.GetItemCount, 2)
    p.Handle("inventory 401 warband")
    eq(s.window.events.PLAYER_ACCOUNT_BANK_TAB_SLOTS_CHANGED, true)
    eq(driveController(p, s).status, "complete")
    eq(s.calls.GetItemCount, 5)
end)
case("readonly copy text restores user edits, selects on export, and does not advance", function()
    local e, s = uiFixture()
    local p = NS.NewController(e)
    p.Handle("inventory 401")
    driveController(p, s)
    local text = p.Export()
    p.Handle("export")
    eq(s.edit.text, text)
    eq(s.edit.maxLetters, 65536)
    eq(s.edit.focus, true)
    eq(s.edit.highlight, true)
    s.edit.text = "PRIVATE_INJECTED_TEXT"
    s.edit.scripts.OnTextChanged(s.edit, true)
    eq(s.edit.text, text)
    eq(p.Export(), text)
    local st = p.Status()
    st.retained = 999
    eq(p.Status().retained, 1)
end)
for _, mode in ipairs({ "cancel", "close", "escape", "edit escape", "hide", "button" }) do
    case("controller retirement " .. mode, function()
        local e, s = uiFixture()
        local p = NS.NewController(e)
        p.Handle("inventory 401")
        driveController(p, s)
        p.Handle("recipe 101")
        local stale = s.window.scripts.OnUpdate
        if mode == "cancel" then
            p.Handle("cancel")
        elseif mode == "close" then
            p.Close()
        elseif mode == "escape" then
            s.window.scripts.OnKeyDown(s.window, "ESCAPE")
        elseif mode == "edit escape" then
            s.edit.scripts.OnEscapePressed(s.edit)
        elseif mode == "hide" then
            s.window:Hide()
        else
            for _, w in ipairs(s.widgets) do
                if w.kind == "Button" then
                    w.scripts.OnClick(w)
                end
            end
        end
        local before = s.calls.GetRecipeInfo
        stale()
        eq(s.calls.GetRecipeInfo, before)
        eq(s.window.scripts.OnUpdate, nil)
        eq(next(s.window.events), nil)
        eq(p.Status().status, "incomplete")
        eq(p.Status().retained, 1)
        if mode ~= "cancel" then
            eq(s.window.visible, false)
        end
        p.Handle("export")
        eq(p.Status().retained, 1)
        eq(p.Export():find('"kind":"inventory"', 1, true) ~= nil, true)
    end)
end
local eventGroups = {
    inventory = {
        "BAG_UPDATE",
        "BAG_UPDATE_DELAYED",
        "BANKFRAME_OPENED",
        "BANKFRAME_CLOSED",
        "BANK_TABS_CHANGED",
        "PLAYERBANKSLOTS_CHANGED",
    },
    recipe = {
        "TRADE_SKILL_CLOSE",
        "TRADE_SKILL_DATA_SOURCE_CHANGING",
        "TRADE_SKILL_DATA_SOURCE_CHANGED",
        "TRADE_SKILL_LIST_UPDATE",
        "TRADE_SKILL_DETAILS_UPDATE",
        "NEW_RECIPE_LEARNED",
        "BAG_UPDATE",
    },
    orders = {
        "CRAFTINGORDERS_CAN_REQUEST",
        "CRAFTINGORDERS_HIDE_CRAFTER",
        "CRAFTINGORDERS_CLAIMED_ORDER_ADDED",
        "CRAFTINGORDERS_CLAIMED_ORDER_REMOVED",
        "CRAFTINGORDERS_CLAIMED_ORDER_UPDATED",
        "CRAFTINGORDERS_UPDATE_ORDER_COUNT",
        "CRAFTINGORDERS_UPDATE_REWARDS",
        "CRAFTINGORDERS_UNEXPECTED_ERROR",
        "BAG_UPDATE",
    },
}
for kind, names in pairs(eventGroups) do
    for _, name in ipairs(names) do
        case("controller event invalidation " .. kind .. " " .. name, function()
            local e, s = uiFixture()
            local p = NS.NewController(e)
            p.Handle(kind .. (kind == "orders" and "" or kind == "recipe" and " 101" or " 401"))
            eq(s.window.events[name], true)
            local stale = s.window.scripts.OnUpdate
            event(s, name)
            eq(p.Status().status, "incomplete")
            eq(p.Status().reason, "invalidated")
            eq(s.window.scripts.OnUpdate, nil)
            eq(next(s.window.events), nil)
            stale()
            eq(p.Status().retained, 0)
            eq(s.calls.GetRecipeInfo, nil)
        end)
    end
end
case("controller account stock event invalidates opted in inventory", function()
    local e, s = uiFixture()
    local p = NS.NewController(e)
    p.Handle("inventory 401 warband")
    event(s, "PLAYER_ACCOUNT_BANK_TAB_SLOTS_CHANGED")
    eq(p.Status().reason, "invalidated")
    eq(s.window.scripts.OnUpdate, nil)
end)
case("controller combat safety and event require no automatic restart", function()
    local e, s = uiFixture()
    local p = NS.NewController(e)
    s.combat = true
    eq(p.Handle("selftest").reason, "combat")
    eq(#s.widgets, 0)
    s.combat = false
    p.Handle("inventory 401")
    s.combat = true
    event(s, "PLAYER_IN_COMBAT_CHANGED")
    eq(p.Status().status, "incomplete")
    s.combat = false
    eq(s.window.scripts.OnUpdate, nil)
    eq(s.calls.GetItemCount, nil)
end)
for _, target in ipairs({ "SetText", "SetScript", "RegisterEvent", "Show" }) do
    case("controller reentrant UI replacement " .. target, function()
        local e, s = uiFixture()
        local p = NS.NewController(e)
        p.Handle("export")
        local fired = false
        s.uiHook = function(name)
            if name == target and not fired then
                fired = true
                p.Handle("inventory 401")
            end
        end
        p.Handle("recipe 101")
        yes(fired)
        eq(p.Status().request, "inventory 401")
        eq(p.Status().status, "running")
        eq(driveController(p, s).status, "complete")
        eq(s.calls.GetRecipeInfo, nil)
        eq(p.Status().retained, 1)
    end)
end
case("reentrant event during registration cannot leave a background callback", function()
    local e, s = uiFixture()
    local p = NS.NewController(e)
    p.Handle("export")
    local fired = false
    s.uiHook = function(name, _, value)
        if name == "RegisterEvent" and not fired then
            fired = true
            event(s, value)
        end
    end
    p.Handle("recipe 101")
    yes(fired)
    eq(p.Status().status, "incomplete")
    eq(s.window.scripts.OnUpdate, nil)
    eq(next(s.window.events), nil)
end)
case("reentrant creation refuses partial-window publication requests", function()
    local e, s = uiFixture()
    local p = NS.NewController(e)
    local fired = false
    s.uiHook = function(name)
        if name == "CreateFrame" and not fired then
            fired = true
            eq(p.Handle("recipe 101"), false)
        end
    end
    p.Handle("inventory 401")
    yes(fired)
    eq(driveController(p, s).status, "complete")
    eq(p.Status().request, "inventory 401")
    eq(s.calls.GetRecipeInfo, nil)
end)
case("stale controller frame and event callbacks cannot retire replacement", function()
    local e, s = uiFixture()
    local p = NS.NewController(e)
    p.Handle("recipe 101")
    local staleFrame, staleEvent = s.window.scripts.OnUpdate, s.window.scripts.OnEvent
    p.Handle("inventory 401")
    staleFrame()
    staleEvent(s.window, "TRADE_SKILL_CLOSE")
    eq(p.Status().request, "inventory 401")
    eq(p.Status().status, "running")
    eq(driveController(p, s).status, "complete")
end)
case("native read reentering slash replacement preserves latest controller owner", function()
    local e, s = uiFixture()
    local p = NS.NewController(e)
    local fired = false
    s.hook = function(name)
        if name == "GetRecipeInfo" and not fired then
            fired = true
            p.Handle("inventory 401")
        end
    end
    p.Handle("recipe 101")
    eq(driveController(p, s).status, "complete")
    yes(fired)
    eq(p.Status().request, "inventory 401")
    eq(p.Status().retained, 1)
end)
case("selftest is deferred and bounded on the same cancellable frame driver", function()
    local e, s = uiFixture()
    local steps = 0
    local p = NS.NewController(e, function()
        return {
            Step = function()
                steps = steps + 1
                return steps < 3
            end,
            Status = function()
                return { passed = steps == 3 and 2 or 0, total = 2 }
            end,
        }
    end)
    p.Handle("selftest")
    eq(steps, 0)
    eq(s.calls.GetRecipeInfo, nil)
    local callback = s.window.scripts.OnUpdate
    callback()
    eq(steps, 1)
    p.Handle("status")
    eq(steps, 1)
    eq(driveController(p, s).status, "complete")
    eq(steps, 3)
    eq(p.Status().passed, 2)
    eq(p.Status().retained, 0)
    eq(s.calls.UnitGUID, nil)
end)
case("actual shared pure fixture runner starts asynchronously and can cancel", function()
    local e, s = uiFixture()
    local p = NS.NewController(e)
    p.Handle("selftest")
    eq(p.Status().units, 0)
    s.window.scripts.OnUpdate()
    yes(p.Status().units <= 1)
    p.Handle("cancel")
    eq(p.Status().status, "incomplete")
    eq(s.window.scripts.OnUpdate, nil)
end)
case("selftest failed totals are incomplete, never native PASS", function()
    local e, s = uiFixture()
    local p = NS.NewController(e, function()
        return {
            Step = function()
                return false
            end,
            Status = function()
                return { passed = 1, total = 2 }
            end,
        }
    end)
    p.Handle("selftest")
    eq(driveController(p, s).reason, "fixture_failure")
end)
case("selftest runner reentrancy cannot overwrite replacement", function()
    local e, s = uiFixture()
    local p
    p = NS.NewController(e, function()
        return {
            Step = function()
                p.Handle("inventory 401")
                return false
            end,
            Status = function()
                error("must not query stale runner", 0)
            end,
        }
    end)
    p.Handle("selftest")
    eq(driveController(p, s).status, "complete")
    eq(p.Status().request, "inventory 401")
end)
case("unavailable event registration fails closed without raw host errors", function()
    local e, s = uiFixture()
    local p = NS.NewController(e)
    p.Handle("export")
    s.window.RegisterEvent = function()
        error("PRIVATE_REGISTER_ERROR", 0)
    end
    eq(p.Handle("inventory 401").reason, "api_error")
    eq(s.window.scripts.OnUpdate, nil)
    eq(p.Export():find("PRIVATE", 1, true), nil)
end)
case("slow UI callback stops active capture without further units", function()
    local e, s = uiFixture()
    local p = NS.NewController(e)
    p.Handle("export")
    local fired = false
    s.uiHook = function(name)
        if name == "SetText" and not fired then
            fired = true
            s.clock = s.clock + 101
        end
    end
    eq(p.Handle("inventory 401").status, "incomplete")
    yes(fired)
    eq(p.Status().reason, "timing_budget")
    eq(s.window.scripts.OnUpdate, nil)
    eq(s.calls.GetItemCount, nil)
end)
case("slash registration is host-conditional and lazy", function()
    local e, s = uiFixture()
    e.SlashCmdList = {}
    NS.RegisterSlash(e)
    eq(e.SLASH_CRAFTARMYGUIDEPROBE1, "/cagprobe")
    eq(#s.widgets, 0)
    eq(next(s.calls), nil)
    e.SlashCmdList.CRAFTARMYGUIDEPROBE("inventory 401")
    yes(s.window)
    eq(s.calls.GetItemCount, nil)
end)
case("raw presence ignores Auctionator metatable getters", function()
    local e, s = fixture()
    e.Auctionator = setmetatable({}, {
        __index = function()
            error("PRIVATE_META")
        end,
    })
    local p = NS.NewCapture(e)
    local v = complete(p, "context")
    eq(v.auctionator.v1Present, false)
    eq(p.Export():find("PRIVATE", 1, true), nil)
    eq(s.forbidden, 0)
end)
for _, flag in ipairs({ "isRecraft", "isSalvageRecipe", "isEnchantingRecipe", "isGatheringRecipe", "isDummyRecipe" }) do
    case("recipe type flag is observation only " .. flag, function()
        local e, s = fixture()
        s.info[flag] = true
        local v = complete(NS.NewCapture(e), "recipe", 101)
        eq(v.info[flag], true)
        eq(s.forbidden, 0)
    end)
end
case("bounded partial cache record never implies reward or availability", function()
    local e, s = fixture()
    s.orders = { { reagents = {}, npcOrderRewards = {} } }
    local v = complete(NS.NewCapture(e), "orders")
    eq(v.entries[1].spellID, "unknown")
    eq(v.coverage, "unknown")
    eq(v.rewardCredit, "unknown")
end)
case("serialized export including latest-attempt metadata stays within all report bounds", function()
    local e = fixture()
    local p = NS.NewCapture(e)
    complete(p, "recipe", 101)
    local text, depth, maximum, fields, quoted, escaped = p.Export(), 0, 0, 0, false, false
    for i = 1, #text do
        local ch = text:sub(i, i)
        if quoted then
            if escaped then
                escaped = false
            elseif ch == "\\" then
                escaped = true
            elseif ch == '"' then
                quoted = false
            end
        elseif ch == '"' then
            quoted = true
        elseif ch == "{" then
            depth = depth + 1
            maximum = math.max(maximum, depth)
        elseif ch == "}" then
            depth = depth - 1
        elseif ch == ":" then
            fields = fields + 1
        end
        if i % 1024 == 0 then
            pause()
        end
    end
    eq(quoted, false)
    eq(depth, 0)
    yes(maximum <= 8)
    yes(fields <= 512)
    yes(#text <= 65536)
end)
case("overlong object-key string is bounded too", function()
    local thread = coroutine.create(function()
        return encode({ [string.rep("x", 1025)] = 1 })
    end)
    for _ = 1, 3 do
        local ok, why = coroutine.resume(thread)
        if not ok then
            eq(why, "string_budget")
            return
        end
        pause()
    end
    error("key string budget did not fail", 0)
end)
case("128 nested entries and 1024-byte observed strings are allowed, not raised limits", function()
    local v = {}
    for i = 1, 128 do
        v[i] = false
    end
    local text = encode({ entries = v, token = string.rep("x", 1024) })
    yes(#text < 65536)
end)
case("exact field budget reserves the attempt envelope", function()
    local v = {}
    for i = 1, 5 do
        v[i] = {}
        for k = 1, 99 do
            v[i][k] = 0
        end
    end
    local _, fields = encode(v)
    eq(fields, 500)
end)
for _, mode in ipairs({ "staged", "config" }) do
    case("config safety at every recipe yield " .. mode, function()
        local e = fixture()
        local control = NS.NewCapture(e)
        complete(control, "recipe", 101)
        for stop = 1, control.Status().units - 1 do
            local env, s = fixture()
            local p = NS.NewCapture(env)
            local _, token = p.Start("recipe", 101)
            for _ = 1, stop do
                yes(p.Step(token))
                pause()
            end
            if mode == "staged" then
                s.staged = true
            else
                s.config = 8
            end
            eq(p.Step(token), false)
            eq(p.View(), nil)
            eq(p.Status().status, "incomplete")
            pause()
        end
    end)
end
for _, mode in ipairs({ "slow", "replace", "source", "throw" }) do
    case("publication observer cannot publish unsafe final unit " .. mode, function()
        local e = fixture()
        local control = NS.NewCapture(e)
        complete(control, "recipe", 101)
        local final = control.Status().units
        local env, s = fixture()
        local p = NS.NewCapture(env)
        complete(p, "inventory", 401)
        local _, token = p.Start("recipe", 101)
        for _ = 1, final - 1 do
            yes(p.Step(token))
            pause()
        end
        eq(
            p.Step(token, function()
                if mode == "slow" then
                    s.clock = s.clock + 101
                elseif mode == "source" then
                    s.source = 2
                elseif mode == "throw" then
                    error("PRIVATE_OBSERVER_ERROR", 0)
                else
                    p.Start("inventory", 401)
                end
            end),
            false
        )
        eq(p.View().kind, "inventory")
        eq(p.Status().retained, 1)
        if mode == "replace" then
            eq(p.Status().status, "running")
            eq(p.Status().units, 0)
        else
            eq(p.Status().status, "incomplete")
        end
        eq(p.Export():find("PRIVATE", 1, true), nil)
    end)
end
case("UI progress reentrancy on a running frame cannot publish its old capture", function()
    local e, s = uiFixture()
    local p = NS.NewController(e)
    p.Handle("recipe 101")
    local fired = false
    s.uiHook = function(name)
        if name == "SetText" and not fired then
            fired = true
            p.Handle("inventory 401")
        end
    end
    eq(driveController(p, s).status, "complete")
    yes(fired)
    eq(p.Status().request, "inventory 401")
    eq(p.Status().retained, 1)
end)
case("selftest clock reversal stops the same frame driver", function()
    local e, s = uiFixture()
    local p = NS.NewController(e)
    p.Handle("selftest")
    s.window.scripts.OnUpdate()
    s.clock = 0
    s.window.scripts.OnUpdate()
    eq(p.Status().reason, "clock_backward")
    eq(s.window.scripts.OnUpdate, nil)
end)
case("controller clock callback replacement cannot retire latest owner", function()
    local e, s = uiFixture()
    local p = NS.NewController(e)
    local fired = false
    s.hook = function(name)
        if name == "debugprofilestop" and not fired then
            fired = true
            p.Handle("inventory 401")
        end
    end
    p.Handle("recipe 101")
    yes(fired)
    eq(driveController(p, s).status, "complete")
    eq(p.Status().request, "inventory 401")
    eq(s.calls.GetRecipeInfo, nil)
end)
case("reentrant frame callback is busy-suppressed, not recursively advanced", function()
    local e, s = uiFixture()
    local p = NS.NewController(e)
    p.Handle("inventory 401")
    local fired = false
    s.hook = function(name)
        if name == "GetItemCount" and not fired then
            fired = true
            s.window.scripts.OnUpdate()
        end
    end
    eq(driveController(p, s).status, "complete")
    yes(fired)
    eq(s.calls.GetItemCount, 2)
end)
case("secret registration return is never compared or exposed", function()
    local e, s = uiFixture()
    local p = NS.NewController(e)
    p.Handle("export")
    s.secret = {}
    s.window.RegisterEvent = function()
        return s.secret
    end
    eq(p.Handle("inventory 401").reason, "secret")
    eq(s.window.scripts.OnUpdate, nil)
end)
case("secret array key fails before numeric iteration", function()
    local e, s = fixture()
    s.secret = {}
    s.orders[s.secret] = sampleOrder()
    failed(NS.NewCapture(e), "orders", nil, "secret")
end)
case("explicit registration rejection is unavailable rather than presumed supported", function()
    local e, s = uiFixture()
    local p = NS.NewController(e)
    p.Handle("export")
    s.window.RegisterEvent = function()
        return false
    end
    eq(p.Handle("inventory 401").reason, "unavailable")
    eq(s.window.scripts.OnUpdate, nil)
end)
case("unknown registration result cannot certify invalidation support", function()
    local e, s = uiFixture()
    local p = NS.NewController(e)
    p.Handle("export")
    s.window.RegisterEvent = function()
        return nil
    end
    eq(p.Handle("inventory 401").reason, "unavailable")
    eq(s.window.scripts.OnUpdate, nil)
end)
case("reentrant copy restoration cannot leave editing guard owned by old work", function()
    local e, s = uiFixture()
    local p = NS.NewController(e)
    p.Handle("inventory 401")
    driveController(p, s)
    local fired = false
    s.uiHook = function(name, w)
        if name == "SetText" and w.kind == "EditBox" and not fired then
            fired = true
            p.Handle("recipe 101")
        end
    end
    p.Handle("export")
    yes(fired)
    s.edit.text = "PRIVATE_USER_EDIT"
    s.edit.scripts.OnTextChanged(s.edit, true)
    eq(s.edit.text:find("PRIVATE", 1, true), nil)
    p.Handle("cancel")
end)

-- GP01-A1 explicitly amends these six providers: context mutation must notify in
-- the same callback. Original silent-provider source/RED receipt is quoted in the
-- validation guide, not skipped or relabelled as passing unchanged.
for _, callback in ipairs({ "clock", "clock secret" }) do
    for _, drift in ipairs({ "combat", "GUID", "source" }) do
        case("A1 final " .. callback .. " notified " .. drift .. " preserves success", function()
            local kind = drift == "source" and "recipe" or "inventory"
            local id = kind == "recipe" and 101 or 401
            local controlEnv, controlState = fixture()
            local control = NS.NewCapture(controlEnv)
            complete(control, "inventory", 401)
            complete(control, kind, id)
            local finalClock = controlState.calls.debugprofilestop
            local e, s = fixture()
            local p = NS.NewCapture(e)
            complete(p, "inventory", 401)
            local prior = encode(p.View())
            local pending, fired = false, false
            local function mutate()
                fired = true
                if drift == "combat" then
                    s.combat = true
                elseif drift == "GUID" then
                    s.guid = "OTHER_PRIVATE_GUID"
                else
                    s.source = s.source + 1
                end
                p.Invalidate(drift == "combat" and "combat" or drift == "GUID" and "close" or "profession")
            end
            s.hook = function(name)
                if name == "debugprofilestop" and s.calls.debugprofilestop == finalClock then
                    if callback == "clock" then
                        mutate()
                    else
                        pending = true
                    end
                elseif name == "issecretvalue" and pending then
                    pending = false
                    mutate()
                end
            end
            local result = capture(p, kind, id)
            yes(fired)
            eq(result.status, "incomplete")
            eq(p.Status().retained, 1)
            eq(p.View().observedTime, 12345)
            eq(encode(p.View()), prior)
            eq(p.Export():find("PRIVATE", 1, true), nil)
        end)
    end
end

-- Qualify the actual last context getter in the successful closing envelope.
-- Only these new fixtures wrap the selected pure fake; old274 intents are intact.
local function closingGetterFixture(kind)
    local e, s = fixture()
    local receiver, key = e, "InCombatLockdown"
    if kind == "recipe" then
        receiver, key = e.C_Traits, "ConfigHasStagedChanges"
    elseif kind == "orders" then
        receiver, key = e.C_TradeSkillUI, "IsNearProfessionSpellFocus"
    elseif kind == "context" then
        receiver, key = e.ProfessionsFrame, "IsShown"
        s.shown = false
    end
    local getter, check = receiver[key], e.issecretvalue
    s.getterCalls = 0
    receiver[key] = function(...)
        s.getterCalls = s.getterCalls + 1
        local value = getter(...)
        s.getterSecretPending = true
        if s.getterHook then
            s.getterHook("getter", s.getterCalls)
        end
        return value
    end
    e.issecretvalue = function(value)
        -- Ignore the numeric timing-secret check between the native getter and
        -- validation of its boolean result; this targets the result-secret check.
        if s.getterSecretPending and type(value) == "boolean" then
            s.getterSecretPending = false
            if s.getterHook then
                s.getterHook("getter secret", s.getterCalls)
            end
        end
        return check(value)
    end
    return e, s
end
for _, kind in ipairs({ "inventory", "recipe", "orders", "context" }) do
    for _, callback in ipairs({ "getter", "getter secret" }) do
        for _, action in ipairs({ "notify", "replace" }) do
            case("A1 final context " .. kind .. " " .. callback .. " " .. action, function()
                local id = kind == "inventory" and 401 or kind == "recipe" and 101 or nil
                local controlEnv, controlState = closingGetterFixture(kind)
                local control = NS.NewCapture(controlEnv)
                complete(control, "inventory", 401)
                complete(control, kind, id)
                local finalGetter = controlState.getterCalls
                local e, s = closingGetterFixture(kind)
                local p = NS.NewCapture(e)
                complete(p, "inventory", 401)
                local prior = encode(p.View())
                local fired, replacement = false, nil
                s.getterHook = function(phase, ordinal)
                    if fired or phase ~= callback or ordinal ~= finalGetter then
                        return
                    end
                    fired = true
                    if action == "replace" then
                        local accepted
                        accepted, replacement = p.Start("inventory", 401)
                        yes(accepted)
                    else
                        p.Invalidate(
                            kind == "inventory" and "inventory" or kind == "orders" and "orders" or "profession"
                        )
                    end
                end
                local result = capture(p, kind, id)
                yes(fired)
                eq(p.Status().retained, 1)
                eq(encode(p.View()), prior)
                if action == "replace" then
                    eq(result.status, "running")
                    eq(result.units, 0)
                    eq(result.kind, "inventory")
                    eq(pump(p, replacement).status, "complete")
                    eq(p.Status().retained, 2)
                else
                    eq(result.status, "incomplete")
                    eq(result.reason, "invalidated")
                end
                eq(p.Export():find("PRIVATE", 1, true), nil)
            end)
        end
    end
end
for _, callback in ipairs({ "clock", "clock secret" }) do
    case("A1 final " .. callback .. " replacement cannot retire newer owner", function()
        local controlEnv, controlState = fixture()
        local control = NS.NewCapture(controlEnv)
        complete(control, "inventory", 401)
        complete(control, "recipe", 101)
        local finalClock = controlState.calls.debugprofilestop
        local e, s = fixture()
        local p = NS.NewCapture(e)
        complete(p, "inventory", 401)
        local prior = encode(p.View())
        local fired, pending, replacement = false, false, nil
        local function replace()
            fired = true
            local accepted
            accepted, replacement = p.Start("inventory", 401)
            yes(accepted)
        end
        s.hook = function(name)
            if fired then
                return
            end
            if name == "debugprofilestop" and s.calls.debugprofilestop == finalClock then
                if callback == "clock" then
                    replace()
                else
                    pending = true
                end
            elseif name == "issecretvalue" and pending then
                pending = false
                replace()
            end
        end
        local result = capture(p, "recipe", 101)
        yes(fired)
        eq(result.status, "running")
        eq(result.units, 0)
        eq(p.Status().retained, 1)
        eq(encode(p.View()), prior)
        eq(pump(p, replacement).status, "complete")
        eq(p.Status().retained, 2)
    end)
end
for _, timer in ipairs({ "profile", "precise fallback" }) do
    for _, fault in ipairs({ "slow", "backward" }) do
        case("A1 actual final clock " .. timer .. " " .. fault .. " preserves success", function()
            local function timedFixture()
                local e, s = fixture()
                if timer == "precise fallback" then
                    local milliseconds = e.debugprofilestop
                    e.debugprofilestop = nil
                    e.GetTimePreciseSec = function()
                        return milliseconds() / 1000
                    end
                end
                return e, s
            end
            local controlEnv, controlState = timedFixture()
            local control = NS.NewCapture(controlEnv)
            complete(control, "inventory", 401)
            complete(control, "recipe", 101)
            local finalClock = controlState.calls.debugprofilestop
            local e, s = timedFixture()
            local p = NS.NewCapture(e)
            complete(p, "inventory", 401)
            local prior = encode(p.View())
            local fired = false
            s.hook = function(name)
                if name ~= "debugprofilestop" or s.calls.debugprofilestop ~= finalClock then
                    return
                end
                fired = true
                if fault == "slow" then
                    s.clock = s.clock + 101
                else
                    s.clock = 0
                end
            end
            local result = capture(p, "recipe", 101)
            yes(fired)
            eq(result.status, "incomplete")
            eq(result.reason, fault == "slow" and "timing_budget" or "clock_backward")
            eq(p.Status().retained, 1)
            eq(encode(p.View()), prior)
        end)
    end
end
case("A1 final secret is followed by no provider callback during local commit", function()
    local controlEnv, controlState = fixture()
    local control = NS.NewCapture(controlEnv)
    complete(control, "inventory", 401)
    complete(control, "recipe", 101)
    local finalSecret = controlState.calls.issecretvalue
    local e, s = fixture()
    local p = NS.NewCapture(e)
    complete(p, "inventory", 401)
    local fenced = false
    s.hook = function(name)
        if fenced then
            fixtureViolation = true
            error("provider callback after final secret", 0)
        end
        if name == "issecretvalue" and s.calls.issecretvalue == finalSecret then
            fenced = true
        end
    end
    eq(capture(p, "recipe", 101).status, "complete")
    yes(fenced)
    eq(p.Status().retained, 2)
end)

for _, failure in ipairs({ "combat", "missing clock", "window preflight", "detach preflight" }) do
    case("R2 retained success then " .. failure .. " exports new incomplete request", function()
        local e, s = uiFixture()
        local p = NS.NewController(e)
        p.Handle("inventory 401")
        eq(driveController(p, s).status, "complete")
        local reads = s.calls.GetItemCount
        if failure == "combat" then
            s.combat = true
        elseif failure == "missing clock" then
            e.debugprofilestop = nil
        elseif failure == "window preflight" then
            s.window.Show = function()
                error("PRIVATE_WINDOW_ERROR", 0)
            end
        else
            s.window.UnregisterAllEvents = function()
                error("PRIVATE_DETACH_ERROR", 0)
            end
        end
        local status = p.Handle("recipe 101")
        eq(status.status, "incomplete")
        eq(status.request, "recipe 101")
        eq(status.retained, 1)
        eq(status.lastObservedTime, 12345)
        eq(s.calls.GetRecipeInfo, nil)
        eq(s.calls.GetItemCount, reads)
        local text = p.Export()
        yes(
            text:find(
                '"latestAttempt":{"status":"incomplete","kind":"recipe","request":"recipe 101","units":0',
                1,
                true
            )
        )
        yes(text:find('"kind":"inventory"', 1, true))
        yes(text:find('"requestedID":401', 1, true))
        yes(text:find('"observedTime":12345', 1, true))
        eq(text:find("PRIVATE", 1, true), nil)
    end)
end
case("R2 initial UI construction failure exports the uncollected request", function()
    local e = uiFixture()
    local p = NS.NewController(e)
    e.CreateFrame = function()
        error("PRIVATE_CREATE_ERROR", 0)
    end
    eq(p.Handle("recipe 101").reason, "api_error")
    local text = p.Export()
    yes(text:find('"request":"recipe 101"', 1, true))
    yes(text:find('"status":"incomplete"', 1, true))
    yes(text:find('"capture":null', 1, true))
    eq(text:find("PRIVATE", 1, true), nil)
end)
case("R2 preflight replacement does not cancel or relabel the newer attempt", function()
    local e, s = uiFixture()
    local p = NS.NewController(e)
    p.Handle("inventory 401")
    driveController(p, s)
    local fired = false
    s.hook = function(name)
        if name == "InCombatLockdown" and not fired then
            fired = true
            p.Handle("inventory 401 warband")
        end
    end
    p.Handle("recipe 101")
    yes(fired)
    eq(p.Status().request, "inventory 401 warband")
    eq(p.Status().status, "running")
    eq(driveController(p, s).status, "complete")
    eq(p.Status().retained, 2)
    yes(p.Export():find('"request":"inventory 401 warband"', 1, true))
    eq(s.calls.GetRecipeInfo, nil)
end)

-- B1 checkpoint1: counters are scheduler instrumentation here. Export/controller
-- diagnostic wiring and its full envelope/failure-phase matrix belong to task3.
local function localWork(w)
    return w.projections + w.listSteps + w.encodedNodes
end
local function boundedPump(p, token, observe)
    local before = p.Status()
    for frame = 1, 513 do
        local more = p.Step(token)
        local after = p.Status()
        eq(after.units, math.min(frame, 512))
        yes(after.work.apiReads - before.work.apiReads <= 1)
        yes(localWork(after.work) - localWork(before.work) <= 8)
        yes(after.work.apiReads <= 512)
        yes(localWork(after.work) <= 4096)
        for key, value in pairs(after.work) do
            yes(C.Integer(value))
            yes(value >= before.work[key])
        end
        if observe then
            observe(before, after)
        end
        -- Busy/stale callbacks, public queries and copied work must not claim
        -- allowance, even immediately after a quantum/phase transition.
        local saved = encode(after.work)
        eq(p.Step(token + 1), false)
        p.View()
        p.Export()
        after.work.apiReads = 99999
        eq(encode(p.Status().work), saved)
        if not more then
            return p.Status()
        end
        before = p.Status()
        pause()
    end
    error("bounded capture did not stop", 0)
end
local function shapedOrder(reagents, rewards)
    local v = sampleOrder()
    v.reagents, v.npcOrderRewards = {}, {}
    for i = 1, reagents do
        v.reagents[i] = sampleOrder().reagents[1]
    end
    for i = 1, rewards do
        v.npcOrderRewards[i] = { currencyType = 501, count = i }
    end
    return v
end
local function projectedOrder(v, ordinal)
    local out = { ordinal = ordinal, reagents = {}, npcRewards = {} }
    for _, key in ipairs({
        "spellID",
        "skillLineAbilityID",
        "itemID",
        "orderType",
        "orderState",
        "expirationTime",
        "claimEndTime",
        "minQuality",
        "isRecraft",
        "isFulfillable",
        "reagentState",
        "tipAmount",
        "consortiumCut",
    }) do
        out[key] = v[key] == nil and "unknown" or v[key]
    end
    for i, r in ipairs(v.reagents) do
        out.reagents[i] = {
            slotIndex = r.slotIndex,
            source = r.source,
            isBasicReagent = r.isBasicReagent,
            reagentInfo = {
                dataSlotIndex = r.reagentInfo.dataSlotIndex,
                quantity = r.reagentInfo.quantity,
                reagent = { itemID = r.reagentInfo.reagent.itemID or "unknown", currencyID = "unknown" },
            },
        }
    end
    for i, r in ipairs(v.npcOrderRewards) do
        out.npcRewards[i] = { currencyType = r.currencyType, count = r.count, itemID = "unknown" }
    end
    return out
end
for _, shape in ipairs({
    { 14, 0, 0 },
    { 20, 0, 0 },
    { 7, 1, 2 },
    { 4, 4, 2 },
    { 5, 1, 2, true },
    { 6, 1, 2, true },
}) do
    case(
        "B1 full model equivalence/quantum I1 shape "
            .. table.concat({ shape[1], shape[2], shape[3] }, "/")
            .. (shape[4] and " claimed" or " cached"),
        function()
            local n, r, w = shape[1], shape[2], shape[3]
            local expected = complete(NS.NewCapture(fixture()), "orders")
            local e, s = fixture()
            local p = NS.NewCapture(e)
            expected.entries = {}
            for i = 1, n do
                s.orders[i] = shapedOrder(r, w)
                expected.entries[i] = projectedOrder(s.orders[i], i)
            end
            if shape[4] then
                s.claimed = shapedOrder(r, w)
                expected.claimed = projectedOrder(s.claimed, 1)
            end
            local reads, frameReads = 0, 0
            s.hook = function(name)
                if
                    name == "GetBuildInfo"
                    or name == "GetLocale"
                    or name == "GetServerTime"
                    or name == "GetCrafterOrders"
                    or name == "GetClaimedOrder"
                then
                    frameReads = frameReads + 1
                    reads = reads + 1
                    yes(frameReads <= 1)
                end
            end
            local transitions, fullBatches = 0, 0
            local _, token = p.Start("orders")
            local status = boundedPump(p, token, function(a, b)
                frameReads = 0
                if a.phase ~= b.phase then
                    transitions = transitions + 1
                end
                if localWork(b.work) - localWork(a.work) == 8 then
                    fullBatches = fullBatches + 1
                end
            end)
            eq(status.status, "complete")
            yes(status.units < 512)
            eq(reads, 5)
            eq(status.work.apiReads, 5)
            yes(transitions >= 3)
            yes(fullBatches > 0)
            eq(encode(p.View()), encode(expected))
            local _, fields = encode(expected)
            local count = n + (shape[4] and 1 or 0)
            eq(fields, 31 + n * (17 + 10 * r + 4 * w) + (shape[4] and (16 + 10 * r + 4 * w) or 0))
            eq(status.work.projections, count * (13 + 7 * r + 3 * w))
            eq(status.work.listSteps, 1 + 2 * n + count * (2 + 2 * r + 2 * w))
            eq(status.work.encodedNodes, fields + 1)
            eq(p.Export():find("PRIVATE", 1, true), nil)
            eq(s.forbidden, 0)
        end
    )
end
for _, kind in ipairs({ "context", "recipe", "inventory", "orders" }) do
    case("B1 every frame/phase quantum and single resume " .. kind, function()
        local e, s = fixture()
        local p = NS.NewCapture(e)
        local _, token = p.Start(kind, (kind == "recipe" and 101 or kind == "inventory" and 401 or nil))
        -- Count actual resumes independent of the scheduler's work counters. The
        -- wrapper is removed before any fixture pause or assertion can escape it.
        local resume, _ = coroutine.resume, 0
        local resumes
        for _ = 1, 513 do
            local a = p.Status()
            resumes = 0
            rawset(coroutine, "resume", function(...)
                resumes = resumes + 1
                return resume(...)
            end)
            local more = p.Step(token)
            rawset(coroutine, "resume", resume)
            local b = p.Status()
            eq(resumes, 1)
            eq(b.units, a.units + 1)
            yes(localWork(b.work) - localWork(a.work) <= 8)
            yes(b.work.apiReads - a.work.apiReads <= 1)
            if not more then
                eq(b.status, "complete")
                break
            end
            pause()
        end
        eq(p.Status().status, "complete")
        eq(s.forbidden, 0)
        if kind == "context" then
            eq(p.Status().work.projections, 6)
        end
    end)
end
case("B1 bounded oversized projection still exhausts 512frames before encoding", function()
    local e, s = fixture()
    local p = NS.NewCapture(e)
    complete(p, "inventory", 401)
    local prior = encode(p.View())
    for i = 1, 20 do
        s.orders[i] = shapedOrder(128, 0)
    end
    local _, token = p.Start("orders")
    local st = boundedPump(p, token)
    eq(st.status, "incomplete")
    eq(st.reason, "unit_budget")
    eq(st.units, 512)
    eq(st.phase, "orders_project")
    eq(st.work.encodedNodes, 0)
    eq(st.work.apiReads, 4)
    eq(s.calls.GetClaimedOrder, nil)
    eq(encode(p.View()), prior)
    eq(st.retained, 1)
end)
for _, extra in ipairs({ 0, 1 }) do
    case("B1 deterministic exact " .. (512 + extra) .. " scheduled-frame boundary", function()
        local e = fixture()
        local p = NS.NewCapture(e)
        complete(p, "inventory", 401)
        local prior = encode(p.View())
        local original = C.Encode
        -- Seven inventory reads occupy frames1..7. No earlier local work; the
        -- final read and first encoding checkpoint share frame7. 506*8 nodes
        -- then exactly fit frames7..512; one more requires frame513 and must fail.
        local function syntheticEncode(model, step)
            local text, fields = original(model, function() end)
            for _ = 1, 4048 + extra do
                step()
            end
            return text, fields
        end
        local _, token = p.Start("inventory", 401)
        local result
        for _ = 1, 513 do
            local before = p.Status()
            C.Encode = syntheticEncode
            local more = p.Step(token)
            local after = p.Status()
            -- Restore before assertions/fixture pauses while keeping the pending
            -- coroutine's already captured wrapper/step references intact.
            C.Encode = original
            yes(localWork(after.work) - localWork(before.work) <= 8)
            yes(after.work.apiReads - before.work.apiReads <= 1)
            if not more then
                result = after
                break
            end
            pause()
        end
        eq(result.units, 512)
        eq(result.work.apiReads, 7)
        eq(result.work.encodedNodes, 4048)
        if extra == 0 then
            eq(result.status, "complete")
            eq(result.retained, 2)
        else
            eq(result.status, "incomplete")
            eq(result.reason, "unit_budget")
            eq(result.retained, 1)
        end
        eq(encode(p.View()), prior)
    end)
end
case("B1 501model fields fail while 500 still fit reserved12", function()
    local model = {}
    for i = 1, 5 do
        model[i] = {}
        for k = 1, 99 do
            model[i][k] = 0
        end
    end
    local _, fields = encode(model)
    eq(fields + 12, 512)
    model.extra = true
    local co = coroutine.create(function()
        return encode(model)
    end)
    for _ = 1, 505 do
        local ok, why = coroutine.resume(co)
        if not ok then
            eq(why, "field_budget")
            return
        end
        yes(coroutine.status(co) ~= "dead")
        pause()
    end
    error("501 field model did not fail", 0)
end)

for _, counter in ipairs({ "projections", "listSteps", "encodedNodes" }) do
    for _, callback in ipairs({ "debugprofilestop", "issecretvalue" }) do
        -- A1 still applies to the trusted clock's own last secret check: a
        -- synthetic silent change to its already-returned sample is not a
        -- qualified timing scenario. Local-field latency is covered below.
        local actions = callback == "issecretvalue" and { "cancel", "replace", "invalidate" }
            or { "cancel", "replace", "invalidate", "slow", "backward" }
        for _, action in ipairs(actions) do
            case("B1 every intra-batch boundary " .. counter .. " " .. callback .. " " .. action, function()
                for boundary = 1, 8 do
                    local e, s = fixture()
                    local p = NS.NewCapture(e)
                    complete(p, "inventory", 401)
                    local prior = encode(p.View())
                    s.orders = { shapedOrder(1, 2) }
                    local fired, at, replacement, token = false, nil, nil, nil
                    s.hook = function(name)
                        local st = p.Status()
                        if fired or name ~= callback or st.work[counter] ~= boundary then
                            return
                        end
                        fired = true
                        at = C.Copy(st.work)
                        eq(p.Step(token), false)
                        for key, value in pairs(p.Status().work) do
                            eq(value, at[key])
                        end
                        if action == "cancel" then
                            p.Cancel()
                        elseif action == "invalidate" then
                            s.source = s.source + 1
                            p.Invalidate("profession")
                        elseif action == "replace" then
                            local ok
                            ok, replacement = p.Start("inventory", 401)
                            yes(ok)
                        elseif action == "slow" then
                            s.clock = s.clock + 101
                        elseif action == "backward" then
                            s.clock = 0
                        else
                            e.debugprofilestop = nil
                        end
                    end
                    local accepted
                    accepted, token = p.Start("orders")
                    yes(accepted)
                    local st = pump(p, token)
                    yes(fired)
                    eq(encode(p.View()), prior)
                    eq(st.retained, 1)
                    if action == "replace" then
                        eq(st.status, "running")
                        eq(st.units, 0)
                        eq(localWork(st.work), 0)
                        eq(st.work.apiReads, 0)
                        s.hook = nil
                        eq(pump(p, replacement).status, "complete")
                    else
                        eq(st.status, "incomplete")
                        local reasons = {
                            cancel = "cancelled",
                            invalidate = "invalidated",
                            slow = "timing_budget",
                            backward = "clock_backward",
                            absent = "clock_unavailable",
                        }
                        eq(st.reason, reasons[action])
                        eq(encode(st.work), encode(at))
                    end
                    eq(p.Export():find("PRIVATE", 1, true), nil)
                    pause()
                end
            end)
        end
    end
end
for _, fault in ipairs({ "slow", "backward", "absent" }) do
    case("B1 local-field secret return before next checkpoint " .. fault, function()
        for boundary = 1, 8 do
            local e, s = fixture()
            local p = NS.NewCapture(e)
            complete(p, "inventory", 401)
            s.orders = { shapedOrder(1, 2) }
            local check, fired, at = e.issecretvalue, false, nil
            e.issecretvalue = function(value)
                local result = check(value)
                local st = p.Status()
                -- This is the projection's plain-table check, AFTER its claim,
                -- not validation of a clock sample already returned by clock().
                if not fired and rawequal(value, s.orders[1]) and st.work.projections == boundary then
                    fired = true
                    at = st.work
                    if fault == "slow" then
                        s.clock = s.clock + 101
                    elseif fault == "backward" then
                        s.clock = 0
                    else
                        e.debugprofilestop = nil
                    end
                end
                return result
            end
            local result = capture(p, "orders")
            yes(fired)
            eq(result.status, "incomplete")
            eq(encode(result.work), encode(at))
            local reason = { slow = "timing_budget", backward = "clock_backward", absent = "clock_unavailable" }
            eq(result.reason, reason[fault])
            eq(result.retained, 1)
            eq(p.View().kind, "inventory")
            pause()
        end
    end)
end
for _, callback in ipairs({ "GetCrafterOrders", "IsShown", "progress" }) do
    for _, action in ipairs({ "cancel", "replace", "invalidate", "slow" }) do
        case("B1 captured/frame/progress batch boundary " .. callback .. " " .. action, function()
            local e, s = fixture()
            local p = NS.NewCapture(e)
            complete(p, "inventory", 401)
            local prior = encode(p.View())
            s.orders = { shapedOrder(1, 2) }
            local fired, at = false, nil
            local function mutate()
                if fired then
                    return
                end
                fired = true
                at = p.Status().work
                if action == "cancel" then
                    p.Cancel()
                elseif action == "replace" then
                    p.Start("inventory", 401)
                elseif action == "invalidate" then
                    p.Invalidate("orders")
                else
                    s.clock = s.clock + 101
                end
            end
            s.hook = function(name)
                if name == callback and p.Status().work.projections > 0 then
                    mutate()
                end
                if name == "GetCrafterOrders" and callback == name then
                    mutate()
                end
            end
            local _, token = p.Start("orders")
            for _ = 1, 513 do
                local more = p.Step(token, function()
                    if callback == "progress" and p.Status().work.projections > 0 then
                        mutate()
                    end
                end)
                if not more then
                    break
                end
                pause()
            end
            yes(fired)
            eq(encode(p.View()), prior)
            eq(p.Status().retained, 1)
            if action == "replace" then
                eq(p.Status().status, "running")
                eq(p.Status().units, 0)
            else
                eq(p.Status().status, "incomplete")
                eq(encode(p.Status().work), encode(at))
            end
        end)
    end
end

-- B1 task3: fixed diagnostics are tested as serialized data as well as copied
-- state, including transitions that keep a previous, maximally bounded model.
case("B1 source provenance remains separate from observed client metadata", function()
    local p = NS.NewCapture(fixture())
    local model = complete(p, "inventory", 401)
    eq(model.probeVersion, "0.1.2-dev")
    eq(model.schema, 1)
    eq(model.interface, 120105)
    eq(model.version, "12.1.5")
    eq(model.build, "70961")
    yes(model.developmentOnly)
end)
local function reportBounds(text)
    local depth, maximum, fields, quoted, escaped = 0, 0, 0, false, false
    for i = 1, #text do
        local ch = text:sub(i, i)
        if quoted then
            if escaped then
                escaped = false
            elseif ch == "\\" then
                escaped = true
            elseif ch == '"' then
                quoted = false
            end
        elseif ch == '"' then
            quoted = true
        elseif ch == "{" then
            depth = depth + 1
            maximum = math.max(maximum, depth)
        elseif ch == "}" then
            depth = depth - 1
        elseif ch == ":" then
            fields = fields + 1
        end
        if i % 1024 == 0 then
            pause()
        end
    end
    eq(quoted, false)
    eq(depth, 0)
    yes(maximum <= 8)
    yes(fields <= 512)
    yes(#text <= 65536)
    return fields, maximum
end
local function diagnostics(p, expectedPhase)
    local st, text = p.Status(), p.Export()
    eq(st.phase, expectedPhase)
    yes(text:find(',"phase":"' .. expectedPhase .. '"', 1, true))
    local w = st.work
    eq(type(w), "table")
    yes(C.Integer(w.apiReads, 0, 512))
    yes(localWork(w) <= 4096)
    for _, key in ipairs({ "projections", "listSteps", "encodedNodes" }) do
        yes(C.Integer(w[key], 0, 4096))
    end
    local fragment = ',"work":{"apiReads":'
        .. w.apiReads
        .. ',"projections":'
        .. w.projections
        .. ',"listSteps":'
        .. w.listSteps
        .. ',"encodedNodes":'
        .. w.encodedNodes
        .. "}"
    yes(text:find(fragment, 1, true))
    eq(text:find("PRIVATE", 1, true), nil)
    reportBounds(text)
    local before = p.Export()
    st.work.apiReads = 999
    st.work.listSteps = -1
    st.phase = "PRIVATE_PHASE"
    eq(p.Export(), before)
    eq(p.Status().phase, expectedPhase)
    return p.Status()
end
case("B1 zero-work start/cancel and repeated export are pure copied diagnostics", function()
    local e, s = fixture()
    local p = NS.NewCapture(e)
    eq(p.Export(), '{"latestAttempt":{"status":"idle"},"capture":null}')
    local _, token = p.Start("inventory", 2147483647, true)
    local st = diagnostics(p, "context")
    eq(st.units, 0)
    eq(localWork(st.work), 0)
    eq(st.work.apiReads, 0)
    eq(next(s.calls), nil)
    p.Cancel()
    eq(p.Step(token), false)
    st = diagnostics(p, "context")
    eq(st.reason, "cancelled")
    eq(st.units, 0)
    eq(next(s.calls), nil)
end)
local diagnosticFailures = {
    {
        "context",
        "orders",
        "unsafe_context",
        function(_, s)
            s.combat = true
        end,
    },
    {
        "metadata",
        "orders",
        "unavailable",
        function(e)
            e.GetLocale = nil
        end,
    },
    {
        "recipe",
        "recipe",
        "api_error",
        function(e)
            e.C_TradeSkillUI.GetRecipeInfo = function()
                error("PRIVATE_ERROR", 0)
            end
        end,
    },
    {
        "inventory",
        "inventory",
        "secret",
        function(e, s)
            s.secret = {}
            e.C_Item.GetItemCount = function()
                return s.secret
            end
        end,
    },
    {
        "orders_scan",
        "orders",
        "orders_truncated",
        function(_, s)
            for i = 1, 21 do
                s.orders[i] = sampleOrder()
            end
        end,
    },
    {
        "orders_project",
        "orders",
        "invalid_structure",
        function(_, s)
            s.orders = { sampleOrder() }
            s.orders[1].reagents[1].reagentInfo = nil
        end,
    },
    {
        "claimed",
        "orders",
        "invalid_structure",
        function(_, s)
            s.claimed = {}
        end,
    },
    {
        "encoding",
        "orders",
        "field_budget",
        function(_, s)
            for i = 1, 20 do
                s.orders[i] = sampleOrder()
            end
        end,
    },
    { "publish", "orders", "invalidated", function() end },
}
for _, spec in ipairs(diagnosticFailures) do
    for _, retained in ipairs({ false, true }) do
        case("B1 failure phase/counters " .. spec[1] .. (retained and " retained" or " initial"), function()
            local e, s = fixture()
            local p = NS.NewCapture(e)
            if retained then
                complete(p, "inventory", 401)
            end
            local prior = p.View() and encode(p.View())
            spec[4](e, s)
            local _, token = p.Start(spec[2], spec[2] == "recipe" and 101 or spec[2] == "inventory" and 401 or nil)
            for _ = 1, 513 do
                local more = p.Step(token, function()
                    if spec[1] == "publish" and p.Status().phase == "publish" then
                        p.Invalidate("orders")
                    end
                end)
                if not more then
                    break
                end
                pause()
            end
            local st = diagnostics(p, spec[1])
            eq(st.status, "incomplete")
            eq(st.reason, spec[3])
            eq(st.retained, retained and 1 or 0)
            if retained then
                eq(encode(p.View()), prior)
                eq(st.lastObservedTime, 12345)
            else
                eq(p.View(), nil)
            end
            if spec[1] == "context" then
                eq(localWork(st.work), 0)
                eq(st.work.apiReads, 0)
            end
            if spec[1] == "publish" then
                yes(st.work.encodedNodes > 0)
            end
        end)
    end
end
for _, phase in ipairs({
    "context",
    "metadata",
    "recipe",
    "inventory",
    "orders_scan",
    "orders_project",
    "claimed",
    "encoding",
    "publish",
}) do
    for _, action in ipairs({ "cancel", "replace" }) do
        case("B1 retirement diagnostics " .. phase .. " " .. action, function()
            local e, s = fixture()
            local p = NS.NewCapture(e)
            complete(p, "inventory", 401)
            local kind = phase == "recipe" and "recipe" or phase == "inventory" and "inventory" or "orders"
            s.orders = { shapedOrder(1, 2) }
            local fired, at, replacement = false, nil, nil
            s.hook = function()
                local st = p.Status()
                if fired or st.phase ~= phase then
                    return
                end
                fired = true
                at = st.work
                if action == "cancel" then
                    p.Cancel()
                else
                    local ok
                    ok, replacement = p.Start("inventory", 401)
                    yes(ok)
                end
            end
            local _, token = p.Start(kind, kind == "recipe" and 101 or kind == "inventory" and 401 or nil)
            pump(p, token)
            yes(fired)
            eq(p.Status().retained, 1)
            eq(p.View().kind, "inventory")
            if action == "cancel" then
                local st = diagnostics(p, phase)
                eq(st.reason, "cancelled")
                eq(encode(st.work), encode(at))
            else
                local st = diagnostics(p, "context")
                eq(st.status, "running")
                eq(st.units, 0)
                eq(st.work.apiReads, 0)
                eq(localWork(st.work), 0)
                eq(p.Step(token), false)
                eq(p.Status().units, 0)
                s.hook = nil
                eq(pump(p, replacement).status, "complete")
                diagnostics(p, "publish")
            end
        end)
    end
end
for _, failure in ipairs({ "combat", "clock", "show", "detach", "create" }) do
    case("B1 controller preflight zero diagnostics " .. failure, function()
        local e, s = uiFixture()
        local p = NS.NewController(e)
        if failure ~= "create" then
            p.Handle("inventory 401")
            driveController(p, s)
        end
        if failure == "combat" then
            s.combat = true
        elseif failure == "clock" then
            e.debugprofilestop = nil
        elseif failure == "show" then
            s.window.Show = function()
                error("PRIVATE_SHOW", 0)
            end
        elseif failure == "detach" then
            s.window.UnregisterAllEvents = function()
                error("PRIVATE_DETACH", 0)
            end
        else
            e.CreateFrame = function()
                error("PRIVATE_CREATE", 0)
            end
        end
        p.Handle("recipe 101")
        local st = diagnostics(p, "context")
        eq(st.status, "incomplete")
        eq(st.units, 0)
        eq(st.work.apiReads, 0)
        eq(localWork(st.work), 0)
        eq(s.calls.GetRecipeInfo, nil)
    end)
end
case("B1 controller live/final status and progress expose copied work without advancing", function()
    local e, s = uiFixture()
    local p = NS.NewController(e)
    p.Handle("recipe 101")
    local frames, seen = 0, {}
    while s.window.scripts.OnUpdate do
        s.window.scripts.OnUpdate()
        frames = frames + 1
        local st = p.Status()
        seen[st.phase] = true
        local oldReads = s.calls.GetRecipeInfo
        local before = p.Export()
        st.work.projections = 9999
        st.phase = "PRIVATE"
        local current = p.Handle("status")
        eq(current.units, frames)
        eq(s.calls.GetRecipeInfo, oldReads)
        eq(p.Export(), before)
        yes(s.messages[#s.messages]:find("; phase " .. current.phase .. "; work api ", 1, true))
        pause()
    end
    yes(seen.recipe)
    yes(seen.encoding)
    yes(seen.publish)
    local st = diagnostics(p, "publish")
    eq(st.status, "complete")
    eq(st.units, frames)
    yes(s.edit.text:find(',"phase":"publish"', 1, true))
    eq(s.edit.text, p.Export())
end)
for _, action in ipairs({ "cancel", "replace", "invalidate" }) do
    case("B1 progress UI reentrancy preserves diagnostics " .. action, function()
        local e, s = uiFixture()
        local p = NS.NewController(e)
        p.Handle("inventory 401")
        driveController(p, s)
        p.Handle("recipe 101")
        local stale = s.window.scripts.OnUpdate
        local fired = false
        s.uiHook = function(name)
            if fired or name ~= "SetText" or not p.Status().work or p.Status().work.projections < 1 then
                return
            end
            fired = true
            if action == "cancel" then
                p.Handle("cancel")
            elseif action == "replace" then
                p.Handle("inventory 401")
            else
                event(s, "TRADE_SKILL_LIST_UPDATE")
            end
        end
        for _ = 1, 50 do
            if fired then
                break
            end
            local callback = s.window.scripts.OnUpdate
            yes(callback)
            callback()
            pause()
        end
        yes(fired)
        local st = p.Status()
        local before = p.Export()
        stale()
        eq(p.Export(), before)
        eq(p.Status().units, st.units)
        eq(st.retained, 1)
        if action == "replace" then
            eq(st.units, 0)
            eq(st.phase, "context")
            eq(localWork(st.work), 0)
        else
            eq(st.status, "incomplete")
            eq(st.phase, "recipe")
            yes(st.work.projections > 0)
        end
    end)
end
case("B1 512frame saturation copies actual captured attempts, not pending reads", function()
    local e, s = fixture()
    local p = NS.NewCapture(e)
    complete(p, "inventory", 401)
    local slot = s.schematic.reagentSlotSchematics[1]
    slot.reagents, slot.variableQuantities = {}, {}
    for i = 1, 128 do
        slot.reagents[i] = { itemID = 401 }
    end
    s.schematic.reagentSlotSchematics = {}
    for i = 1, 5 do
        s.schematic.reagentSlotSchematics[i] = C.Copy(slot)
    end
    local _, token = p.Start("recipe", 101)
    local st = boundedPump(p, token)
    eq(st.status, "incomplete")
    eq(st.reason, "unit_budget")
    eq(st.units, 512)
    -- Full upfront128-key validation also spends frames: apiReads is not units.
    -- Six earlier captured metadata/recipe reads plus the actual quality spies.
    eq(st.work.apiReads, 6 + s.calls.GetItemReagentQualityByItemInfo)
    yes(st.work.apiReads <= 512)
    eq(st.work.encodedNodes, 0)
    eq(st.retained, 1)
    diagnostics(p, "recipe")
end)
case("B1 actual500field retained model plus12field failed metadata equals512", function()
    local e, s = fixture()
    s.orders = { shapedOrder(44, 3) }
    local p = NS.NewCapture(e)
    local model = complete(p, "orders")
    local _, fields = encode(model)
    eq(fields, 500)
    local prior = encode(model)
    diagnostics(p, "publish")
    s.combat = true
    eq(capture(p, "recipe", 101).status, "incomplete")
    diagnostics(p, "context")
    eq(encode(p.View()), prior)
    eq(reportBounds(p.Export()), 512)
    s.combat = false
    s.orders = { shapedOrder(42, 4), shapedOrder(0, 0) }
    local st = capture(p, "orders")
    eq(st.reason, "field_budget")
    diagnostics(p, "encoding")
    eq(encode(p.View()), prior)
    eq(reportBounds(p.Export()), 512)
    eq(st.retained, 1)
end)
case("B1 worst diagnostic envelope fits1024bytes independently of retained model", function()
    local longestReason, longestPhase = "", "orders_project"
    for reason in pairs(C.Reasons) do
        if #reason > #longestReason then
            longestReason = reason
        end
    end
    -- Conservative independent maxima: each local counter gets four digits,
    -- even though their sum is actually limited4096. Including capture:null is
    -- conservative for the smaller no-retained branch as well.
    local worst = {
        latestAttempt = {
            status = "incomplete",
            kind = "inventory",
            request = "inventory 2147483647 warband",
            units = 512,
            reason = longestReason,
            phase = longestPhase,
            work = { apiReads = 512, projections = 4096, listSteps = 4096, encodedNodes = 4096 },
        },
        capture = "null",
    }
    local text, fields = encode(worst)
    eq(fields, 13)
    yes(#text < 1024)
    for _, phase in ipairs({
        "context",
        "metadata",
        "recipe",
        "inventory",
        "orders_scan",
        "orders_project",
        "claimed",
        "encoding",
        "publish",
    }) do
        yes(#phase <= #longestPhase)
    end
end)
case("B1 exact64512byte retained model remains bounded after worst request failure", function()
    local synthetic = { observedTime = 12345, pad = "" }
    for i = 1, 62 do
        synthetic[i] = string.rep("x", 1024)
    end
    local text = encode(synthetic)
    synthetic.pad = string.rep("x", 64512 - #text)
    yes(#synthetic.pad <= 1024)
    eq(#encode(synthetic), 64512)
    local original = C.Encode
    local e, _ = fixture()
    local p = NS.NewCapture(e)
    local _, token = p.Start("inventory", 401)
    local function injected(model, step)
        -- Pure synthetic observation-model boundary, not an asserted native shape.
        for key in pairs(model) do
            model[key] = nil
        end
        for key, value in pairs(synthetic) do
            model[key] = value
        end
        return original(model, step)
    end
    for _ = 1, 513 do
        C.Encode = injected
        local more = p.Step(token)
        C.Encode = original
        if not more then
            break
        end
        pause()
    end
    eq(p.Status().status, "complete")
    reportBounds(p.Export())
    local prior = p.Export():match("},(.*)$")
    p.Start("inventory", 2147483647, true)
    p.Cancel("invalid_primitive")
    diagnostics(p, "context")
    reportBounds(p.Export())
    eq(p.Export():match("},(.*)$"), prior)
    eq(p.Status().lastObservedTime, 12345)
    eq(p.Status().retained, 1)
end)
case("B1 observation depth8 is unchanged by sibling work container", function()
    local e = fixture()
    local p = NS.NewCapture(e)
    complete(p, "recipe", 101)
    -- Core's depth includes scalar leaves: seven object levels plus leaf8.
    local _, depth = reportBounds(p.Export())
    eq(depth, 7)
    p.Start("orders")
    p.Cancel("invalid_structure")
    local fields, afterDepth = reportBounds(p.Export())
    eq(afterDepth, 7)
    yes(fields <= 512)
    diagnostics(p, "context")
    local co = coroutine.create(function()
        return encode({ wrapper = p.View() })
    end)
    for _ = 1, 200 do
        local ok, why = coroutine.resume(co)
        if not ok then
            eq(why, "depth_budget")
            return
        end
        yes(coroutine.status(co) ~= "dead")
        pause()
    end
    error("extra observation wrapper did not exceed leaf depth8", 0)
end)

-- B1-R1: the last pre-read context result's secret validation can consume
-- callback time AFTER tick's sample. Qualify again before captured dispatch.
for _, timer in ipairs({ "profile", "precise fallback" }) do
    for _, fault in ipairs({ "slow", "backward", "unavailable" }) do
        case("B1-R1 final pre-read context-secret " .. timer .. " " .. fault, function()
            local e, s = fixture()
            local p = NS.NewCapture(e)
            if timer == "precise fallback" then
                local milliseconds = e.debugprofilestop
                e.debugprofilestop = nil
                e.GetTimePreciseSec = function()
                    return milliseconds() / 1000
                end
            end
            complete(p, "inventory", 401)
            local prior = encode(p.View())
            local focus, check = e.C_TradeSkillUI.IsNearProfessionSpellFocus, e.issecretvalue
            local pending, fired = false, false
            e.C_TradeSkillUI.IsNearProfessionSpellFocus = function(...)
                local result = focus(...)
                local st = p.Status()
                -- Claim4 is the cached-order read. Earlier Step/run guards and
                -- the waiting yield have only3captured claims, so cannot arm it.
                if st.phase == "orders_scan" and st.work.apiReads == 4 then
                    pending = true
                end
                return result
            end
            e.issecretvalue = function(value)
                local result = check(value)
                -- Ignore the numeric clock-secret check inside invoke; delay
                -- the focus getter's boolean RESULT check, with context stable.
                if pending and value == true and not fired then
                    pending, fired = false, true
                    if fault == "slow" then
                        s.clock = s.clock + 101
                    elseif fault == "backward" then
                        s.clock = 0
                    else
                        e.debugprofilestop, e.GetTimePreciseSec = nil, nil
                    end
                end
                return result
            end
            local st = capture(p, "orders")
            yes(fired)
            eq(s.calls.GetCrafterOrders, nil)
            eq(s.calls.GetClaimedOrder, nil)
            eq(st.status, "incomplete")
            local reasons = { slow = "timing_budget", backward = "clock_backward", unavailable = "clock_unavailable" }
            eq(st.reason, reasons[fault])
            eq(st.phase, "orders_scan")
            eq(st.work.apiReads, 4)
            eq(localWork(st.work), 0)
            eq(st.retained, 1)
            eq(st.lastObservedTime, 12345)
            eq(encode(p.View()), prior)
            diagnostics(p, "orders_scan")
            eq(s.forbidden, 0)
        end)
    end
end

-- C1 capture checkpoint: additive fixtures; all original414 cases/bodies above
-- remain unchanged. Command/version/checker integration belongs to piece3.
local catalogueIDs = {
    1230016,
    1230017,
    1230018,
    1230019,
    1230020,
    1230021,
    1230022,
    1230026,
    1230027,
    1230028,
    1230029,
    1230030,
    1230031,
    1230032,
    1230033,
    1230034,
    1230035,
    1230036,
    1230037,
    1230038,
    1230039,
    1230040,
    1230041,
    1230042,
    1230050,
    1230055,
    1230056,
    1230057,
    1230058,
}
local function catalogueFixture(makeFixture)
    local e, s = (makeFixture or fixture)()
    s.members, s.infos, s.firsts, s.readIDs = {}, {}, {}, {}
    local function bind(name, fn)
        e.C_TradeSkillUI[name] = function(id, line)
            s.calls[name] = (s.calls[name] or 0) + 1
            s.readIDs[#s.readIDs + 1] = { name = name, id = id }
            if s.hook then
                s.hook(name)
            end
            return fn(id, line)
        end
    end
    bind("IsRecipeInSkillLine", function(id, line)
        eq(line, 2913)
        if s.members[id] == "unknown" then
            return nil
        end
        if s.members[id] ~= nil then
            return s.members[id]
        end
        return true
    end)
    bind("GetRecipeInfo", function(id)
        if s.infos[id] == false then
            return nil
        end
        if s.infos[id] ~= nil then
            return s.infos[id]
        end
        local info = C.Copy(s.info)
        info.recipeID = id
        return info
    end)
    bind("IsRecipeFirstCraft", function(id)
        if s.firsts[id] == "unknown" then
            return nil
        end
        if s.firsts[id] ~= nil then
            return s.firsts[id]
        end
        return false
    end)
    local function forbidden()
        s.forbidden = s.forbidden + 1
        fixtureViolation = true
        error("PRIVATE_C1_FORBIDDEN", 0)
    end
    for _, key in ipairs({
        "GetRecipeSchematic",
        "GetRecipeRequirements",
        "GetItemReagentQualityByItemInfo",
        "GetAllRecipeIDs",
        "GetFilteredRecipeIDs",
        "SetRecipeSourceTypeFilter",
        "SetRecipeCategoryFilter",
        "SetOnlyShowSkillUpRecipes",
        "SetRecipeItemNameFilter",
        "SetOnlyShowLearnedRecipes",
        "SetOnlyShowUnlearnedRecipes",
        "SetRecipeRepeatCount",
        "SetRecipeConcentration",
        "SelectRecipe",
    }) do
        e.C_TradeSkillUI[key] = forbidden
    end
    e.C_ProfSpecs.ApplyConfig, e.C_Traits.PurchaseRank, e.C_Traits.ResetTree = forbidden, forbidden, forbidden
    e.C_EquipmentSet = { UseEquipmentSet = forbidden }
    e.C_Item.GetItemCount, e.C_Bank.CanViewBank, e.C_Bank.CanUseBank = forbidden, forbidden, forbidden
    e.C_CraftingOrders.GetCrafterOrders, e.C_CraftingOrders.GetClaimedOrder = forbidden, forbidden
    e.C_AddOns.GetAddOnMetadata, e.C_AddOns.IsAddOnLoaded = forbidden, forbidden
    -- Orders UI/focus is deliberately unavailable, not required for catalogue.
    e.ProfessionsFrame.OrdersPage, e.C_TradeSkillUI.IsNearProfessionSpellFocus = nil, forbidden
    return e, s
end
for page = 1, 8 do
    case("C1 fixed page identity/order/quantum " .. page, function()
        local e, s = catalogueFixture()
        local p = NS.NewCapture(e)
        local _, token = p.Start("catalogue", page)
        eq(next(s.calls), nil)
        eq(p.Status().request, "catalogue " .. page)
        local frameReads = 0
        s.hook = function(name)
            if
                name == "GetBuildInfo"
                or name == "GetLocale"
                or name == "GetServerTime"
                or name == "IsRecipeInSkillLine"
                or name == "GetRecipeInfo"
                or name == "IsRecipeFirstCraft"
            then
                frameReads = frameReads + 1
                yes(frameReads <= 1)
            end
        end
        local st = boundedPump(p, token, function()
            frameReads = 0
        end)
        eq(st.status, "complete")
        yes(st.units < 512)
        local v = p.View()
        local first, last = (page - 1) * 4 + 1, math.min(page * 4, 29)
        eq(v.kind, "catalogue")
        eq(v.inventoryVersion, 1)
        eq(v.page, page)
        eq(v.pageCount, 8)
        eq(v.candidateTotal, 29)
        eq(v.startOrdinal, first)
        eq(v.endOrdinal, last)
        eq(v.requestedCount, last - first + 1)
        eq(v.processedCount, v.requestedCount)
        eq(#v.rows, v.requestedCount)
        eq(v.requestedID, nil)
        eq(v.coverage, "curated candidates; not exhaustive")
        eq(v.dataCompleteness, "not certified")
        eq(v.profession.child, 2913)
        eq(v.profession.parent, 773)
        eq(v.profession.expansion, 11)
        eq(v.profession.profession, 13)
        eq(v.profession.staged, false)
        eq(v.version, "12.1.5")
        eq(v.observedTime, 12345)
        eq(v.developmentOnly, true)
        for i, row in ipairs(v.rows) do
            eq(row.recipeID, catalogueIDs[first + i - 1])
            eq(row.info.recipeID, row.recipeID)
            eq(row.status, "qualified")
            eq(row.membership, true)
            eq(row.firstCraftAPI, false)
            eq(row.info.skillLineAbilityID, 201)
            eq(row.info.relativeDifficulty, "unknown")
            for offset, name in ipairs({ "IsRecipeInSkillLine", "GetRecipeInfo", "IsRecipeFirstCraft" }) do
                eq(s.readIDs[(i - 1) * 3 + offset].name, name)
                eq(s.readIDs[(i - 1) * 3 + offset].id, row.recipeID)
            end
        end
        eq(#s.readIDs, v.requestedCount * 3)
        eq(st.work.apiReads, 3 + v.requestedCount * 3)
        eq(st.work.listSteps, v.requestedCount)
        eq(st.work.projections, v.requestedCount * 19)
        local _, fields = encode(v)
        eq(st.work.encodedNodes, fields + 1)
        local text, calls = p.Export(), #s.readIDs
        v.rows[1].info.learned = "POISON"
        v.page = 99
        eq(p.Export(), text)
        for _ = 1, 3 do
            eq(p.Step(token), false)
            p.Status()
            p.Export()
            pause()
        end
        eq(#s.readIDs, calls)
        eq(s.forbidden, 0)
        reportBounds(text)
        eq(text:find("PRIVATE", 1, true), nil)
    end)
end
for _, id in ipairs({ false, 0, -1, 1.5, 8.1, 9, 2147483647, math.huge, 0 / 0, "1", {}, "" }) do
    case("C1 pure invalid page " .. tostring(id), function()
        local e, s = catalogueFixture()
        local p = NS.NewCapture(e)
        local _, token = p.Start("catalogue", 1)
        eq(p.Start("catalogue", id), false)
        eq(p.Start("catalogue", 1, false), false)
        eq(p.Status().request, "catalogue 1")
        eq(p.Status().units, 0)
        eq(next(s.calls), nil)
        eq(pump(p, token).status, "complete")
        local before = p.Export()
        eq(p.Start("catalogue", id), false)
        eq(before, p.Export())
    end)
end
case("C1 missing page never starts or replaces", function()
    local e, s = catalogueFixture()
    local p = NS.NewCapture(e)
    eq(p.Start("catalogue"), false)
    eq(p.Status().status, "idle")
    eq(next(s.calls), nil)
end)
case("C1 excluded unknown nil-info and learnedfalse remain distinct", function()
    local e, s = catalogueFixture()
    local p = NS.NewCapture(e)
    s.members[1230016], s.members[1230017], s.infos[1230018] = false, "unknown", false
    s.info.learned, s.info.firstCraft, s.firsts[1230019] = false, true, false
    s.firsts[1230018] = true
    local v = complete(p, "catalogue", 1)
    eq(v.processedCount, 4)
    eq(#v.rows, 4)
    eq(v.rows[1].membership, false)
    eq(v.rows[1].status, "excluded")
    eq(v.rows[2].membership, "unknown")
    eq(v.rows[2].status, "unknown")
    for i = 1, 2 do
        eq(v.rows[i].info, "not collected")
        eq(v.rows[i].firstCraftAPI, "not collected")
    end
    eq(v.rows[3].info, "unknown")
    eq(v.rows[3].status, "unknown")
    eq(v.rows[3].firstCraftAPI, true)
    eq(v.rows[4].info.learned, false)
    eq(v.rows[4].info.firstCraft, true)
    eq(v.rows[4].firstCraftAPI, false)
    eq(s.calls.IsRecipeInSkillLine, 4)
    eq(s.calls.GetRecipeInfo, 2)
    eq(s.calls.IsRecipeFirstCraft, 2)
    for _, r in ipairs(s.readIDs) do
        if r.id == 1230016 or r.id == 1230017 then
            eq(r.name, "IsRecipeInSkillLine")
        end
    end
end)
for _, kind in ipairs({ "recipe", "catalogue" }) do
    for _, value in ipairs({ 0, 1, 2, 3, "missing" }) do
        case("C1 difficulty/source/category observation " .. kind .. " " .. value, function()
            local e, s
            if kind == "recipe" then
                e, s = fixture()
            else
                e, s = catalogueFixture()
            end
            s.info.relativeDifficulty = value ~= "missing" and value or nil
            s.info.sourceType, s.info.categoryID = 0, 0
            local v = complete(NS.NewCapture(e), kind, kind == "recipe" and 101 or 8)
            local info = kind == "recipe" and v.info or v.rows[1].info
            eq(info.relativeDifficulty, value == "missing" and "unknown" or value)
            eq(info.sourceType, 0)
            eq(info.categoryID, 0)
            eq(info.maxTrivialLevel, 0)
            eq(info.canSkillUp, false)
            eq(info.numSkillUps, 0)
        end)
    end
    for _, key in ipairs({ "relativeDifficulty", "sourceType", "categoryID" }) do
        for _, mode in ipairs({ "negative", "fraction", "nan", "infinity", "false", "string", "secret", "table" }) do
            case("C1 invalid optional " .. kind .. " " .. key .. " " .. mode, function()
                local e, s
                if kind == "recipe" then
                    e, s = fixture()
                else
                    e, s = catalogueFixture()
                end
                s.secret = {}
                local values = {
                    negative = -1,
                    fraction = 0.5,
                    nan = 0 / 0,
                    infinity = math.huge,
                    ["false"] = false,
                    string = "0",
                    secret = s.secret,
                    table = {},
                }
                s.info[key] = values[mode]
                -- Avoid copying the secret sentinel in the catalogue fixture.
                if kind == "catalogue" then
                    s.infos[1230058] = s.info
                    s.info.recipeID = 1230058
                end
                local p = NS.NewCapture(e)
                failed(p, kind, kind == "recipe" and 101 or 8, mode == "secret" and "secret" or "invalid_primitive")
                eq(p.Export():find("PRIVATE", 1, true), nil)
            end)
        end
    end
    case("C1 difficulty above3 fails " .. kind, function()
        local e, s
        if kind == "recipe" then
            e, s = fixture()
        else
            e, s = catalogueFixture()
        end
        s.info.relativeDifficulty = 4
        failed(NS.NewCapture(e), kind, kind == "recipe" and 101 or 8, "invalid_primitive")
    end)
end
for _, key in ipairs({
    "recipeID",
    "skillLineAbilityID",
    "previousRecipeID",
    "nextRecipeID",
    "learned",
    "firstCraft",
    "craftable",
    "disabled",
    "numSkillUps",
    "canSkillUp",
    "maxTrivialLevel",
    "isRecraft",
    "isSalvageRecipe",
    "isEnchantingRecipe",
    "isGatheringRecipe",
    "isDummyRecipe",
    "relativeDifficulty",
    "sourceType",
    "categoryID",
}) do
    for _, mode in ipairs({ "missing", "secret", "malformed" }) do
        case("C1 page info field " .. key .. " " .. mode, function()
            local e, s = catalogueFixture()
            s.secret = {}
            local info = C.Copy(s.info)
            info.recipeID = 1230058
            s.infos[1230058] = info
            if mode == "missing" then
                info[key] = nil
            elseif mode == "secret" then
                info[key] = s.secret
            else
                info[key] = {}
            end
            local p = NS.NewCapture(e)
            if mode == "missing" and key ~= "recipeID" then
                eq(complete(p, "catalogue", 8).rows[1].info[key], "unknown")
            else
                failed(p, "catalogue", 8, mode == "secret" and "secret" or "invalid_primitive")
            end
        end)
    end
end
for _, method in ipairs({ "IsRecipeInSkillLine", "GetRecipeInfo", "IsRecipeFirstCraft" }) do
    for _, mode in ipairs({ "unavailable", "throw", "secret", "malformed" }) do
        case("C1 page API failure " .. method .. " " .. mode, function()
            local e, s = catalogueFixture()
            s.secret = {}
            if mode == "unavailable" then
                e.C_TradeSkillUI[method] = nil
            else
                e.C_TradeSkillUI[method] = function()
                    if mode == "throw" then
                        error("PRIVATE_C1_ERROR", 0)
                    end
                    return mode == "secret" and s.secret or "invalid"
                end
            end
            local p = NS.NewCapture(e)
            failed(p, "catalogue", 1)
            eq(p.Export():find("PRIVATE", 1, true), nil)
        end)
    end
end
for _, mode in ipairs({ "variant", "zeroID", "metatable", "privateCycle", "firstCraftUnknown" }) do
    case("C1 page returned structure " .. mode, function()
        local e, s = catalogueFixture()
        local info = C.Copy(s.info)
        info.recipeID = 1230058
        s.infos[1230058] = info
        if mode == "variant" then
            info.recipeID = 1230016
        elseif mode == "zeroID" then
            info.recipeID = 0
        elseif mode == "metatable" then
            setmetatable(info, {
                __index = function()
                    error("PRIVATE")
                end,
            })
        elseif mode == "privateCycle" then
            info.name = string.rep("PRIVATE", 10000)
            info.private = info
        else
            s.firsts[1230058] = "unknown"
        end
        local p = NS.NewCapture(e)
        if mode == "privateCycle" or mode == "firstCraftUnknown" then
            local row = complete(p, "catalogue", 8).rows[1]
            if mode == "firstCraftUnknown" then
                eq(row.firstCraftAPI, "unknown")
            end
        else
            failed(p, "catalogue", 8)
        end
        eq(p.Export():find("PRIVATE", 1, true), nil)
    end)
end
for _, spec in ipairs(unsafe) do
    if not spec[3] then
        case("C1 page unsafe context " .. spec[1], function()
            local e, s = catalogueFixture()
            spec[2](e, s)
            failed(NS.NewCapture(e), "catalogue", 1)
            eq(s.calls.IsRecipeInSkillLine, nil)
        end)
    end
end
for _, name in ipairs({
    "IsTradeSkillLinked",
    "IsTradeSkillGuild",
    "IsTradeSkillGuildMember",
    "IsNPCCrafting",
    "IsDataSourceChanging",
    "IsTradeSkillReady",
}) do
    for _, mode in ipairs({ "opposite", "nil", "throw" }) do
        case("C1 page profession guard " .. name .. " " .. mode, function()
            local e, s = catalogueFixture()
            e.C_TradeSkillUI[name] = function()
                if mode == "throw" then
                    error("PRIVATE", 0)
                elseif mode == "nil" then
                    return nil
                end
                return name ~= "IsTradeSkillReady"
            end
            failed(NS.NewCapture(e), "catalogue", 1)
            eq(s.calls.IsRecipeInSkillLine, nil)
        end)
    end
end
local function catalogueDrift(p, s, action)
    if action == "identity" then
        s.guid = "OTHER_PRIVATE_GUID"
    elseif action == "source" then
        s.source = s.source + 1
    elseif action == "config" then
        s.config = s.config + 1
    elseif action == "staged" then
        s.staged = true
    elseif action == "close" then
        s.shown = false
    elseif action == "combat" then
        s.combat = true
    elseif action == "cancel" then
        p.Cancel()
    elseif action == "replace" then
        p.Start("catalogue", 8)
    else
        p.Invalidate(action)
    end
end
for _, method in ipairs({ "IsRecipeInSkillLine", "GetRecipeInfo", "IsRecipeFirstCraft" }) do
    for _, action in ipairs({
        "identity",
        "source",
        "config",
        "staged",
        "close",
        "combat",
        "cancel",
        "replace",
        "inventory",
    }) do
        case("C1 page read bracket " .. method .. " " .. action, function()
            local e, s = catalogueFixture()
            local p = NS.NewCapture(e)
            complete(p, "catalogue", 8)
            local prior = encode(p.View())
            local fired = false
            s.hook = function(name)
                if fired or name ~= method then
                    return
                end
                fired = true
                catalogueDrift(p, s, action)
            end
            local st = capture(p, "catalogue", 1)
            yes(fired)
            eq(encode(p.View()), prior)
            eq(st.retained, 1)
            eq(st.status, action == "replace" and "running" or "incomplete")
            if action == "replace" then
                eq(st.request, "catalogue 8")
                eq(st.units, 0)
            end
        end)
    end
end
for _, action in ipairs({
    "identity",
    "source",
    "config",
    "staged",
    "close",
    "combat",
    "cancel",
    "replace",
    "inventory",
    "profession",
}) do
    case("C1 page every yield drift " .. action, function()
        local control = NS.NewCapture(catalogueFixture())
        complete(control, "catalogue", 1)
        for stop = 1, control.Status().units - 1 do
            local e, s = catalogueFixture()
            local p = NS.NewCapture(e)
            local _, token = p.Start("catalogue", 1)
            for _ = 1, stop do
                yes(p.Step(token))
                pause()
            end
            catalogueDrift(p, s, action)
            eq(p.Step(token), false)
            eq(p.View(), nil)
            eq(p.Status().status, action == "replace" and "running" or "incomplete")
            if action == "replace" then
                eq(p.Status().units, 0)
            end
            pause()
        end
    end)
end
for _, kind in ipairs({ "recipe", "inventory", "orders", "catalogue" }) do
    case("C1 failed page retains previous " .. kind, function()
        local e, _ = fixture()
        local p = NS.NewCapture(e)
        if kind == "catalogue" then
            e, _ = catalogueFixture()
            p = NS.NewCapture(e)
        end
        complete(p, kind, kind == "recipe" and 101 or kind == "inventory" and 401 or kind == "catalogue" and 8 or nil)
        local prior = encode(p.View())
        e.C_TradeSkillUI.IsRecipeInSkillLine = function()
            error("PRIVATE", 0)
        end
        eq(capture(p, "catalogue", 1).status, "incomplete")
        eq(encode(p.View()), prior)
        eq(p.Status().retained, 1)
        eq(p.Status().lastObservedTime, 12345)
        diagnostics(p, "catalogue")
    end)
end
case("C1 page history remains five copied coherent successes", function()
    local p = NS.NewCapture(catalogueFixture())
    for page = 1, 8 do
        complete(p, "catalogue", page)
        pause()
    end
    eq(p.Status().retained, 5)
    eq(p.View().page, 8)
    local text = p.Export()
    local view = p.View()
    view.rows[1] = nil
    eq(text, p.Export())
    p.Start("catalogue", 1)
    p.Cancel()
    eq(p.Status().retained, 5)
    eq(p.View().page, 8)
end)
for _, phase in ipairs({ "catalogue", "encoding", "publish" }) do
    for _, action in ipairs({ "inventory", "replace", "cancel", "slow", "backward" }) do
        case("C1 page final/projection boundary " .. phase .. " " .. action, function()
            local e, s = catalogueFixture()
            local p = NS.NewCapture(e)
            complete(p, "catalogue", 8)
            local prior = encode(p.View())
            local fired = false
            local function mutate()
                if fired or p.Status().phase ~= phase then
                    return
                end
                if phase == "catalogue" and p.Status().work.projections < 1 then
                    return
                end
                fired = true
                if action == "slow" then
                    s.clock = s.clock + 101
                elseif action == "backward" then
                    s.clock = 0
                else
                    catalogueDrift(p, s, action)
                end
            end
            s.hook = function(name)
                if name == "debugprofilestop" then
                    mutate()
                end
            end
            local _, token = p.Start("catalogue", 1)
            for _ = 1, 513 do
                local more = p.Step(token, mutate)
                if not more then
                    break
                end
                pause()
            end
            yes(fired)
            eq(encode(p.View()), prior)
            eq(p.Status().retained, 1)
            eq(p.Status().status, action == "replace" and "running" or "incomplete")
            if action == "slow" then
                eq(p.Status().reason, "timing_budget")
            elseif action == "backward" then
                eq(p.Status().reason, "clock_backward")
            end
        end)
    end
end
-- Synthetic Encode instrumentation exercises the SAME retained page model and
-- shared quotas, not impossible native page sizes or native timing evidence.
for _, boundary in ipairs({ "field500", "field501", "byte64512", "byte64513", "frame512", "frame513" }) do
    case("C1 page shared synthetic quota " .. boundary, function()
        local e = catalogueFixture()
        local p = NS.NewCapture(e)
        complete(p, "catalogue", 8)
        local prior = encode(p.View())
        local original = C.Encode
        local _, token = p.Start("catalogue", 1)
        local frameBefore
        local function instrument(model, step)
            if boundary == "frame512" or boundary == "frame513" then
                -- Measure actual phase entry, never reset local/frame allowance.
                local st = p.Status()
                local remaining = (512 - st.units) * 8 + 8 - (localWork(st.work) - localWork(frameBefore.work))
                for _ = 1, remaining + (boundary == "frame513" and 1 or 0) do
                    step()
                end
                return original(model, function() end)
            elseif boundary == "field500" or boundary == "field501" then
                local _, fields = original(model, function() end)
                model.synthetic = {}
                local target = boundary == "field500" and 500 or 501
                local n, group = fields + 1, 0
                while n < target do
                    group = group + 1
                    model.synthetic[group] = {}
                    n = n + 1
                    for i = 1, math.min(100, target - n) do
                        model.synthetic[group][i] = 0
                        n = n + 1
                    end
                end
            else
                model.synthetic = {}
                local target = boundary == "byte64512" and 64512 or 64513
                local text = original(model, function() end)
                while #text + 1035 < target do
                    model.synthetic[#model.synthetic + 1] = string.rep("x", 1024)
                    text = original(model, function() end)
                end
                model.pad = ""
                text = original(model, function() end)
                model.pad = string.rep("x", target - #text)
            end
            return original(model, step)
        end
        for _ = 1, 513 do
            local a = p.Status()
            frameBefore = a
            C.Encode = instrument
            local more = p.Step(token)
            C.Encode = original
            local b = p.Status()
            yes(localWork(b.work) - localWork(a.work) <= 8)
            yes(b.work.apiReads - a.work.apiReads <= 1)
            if not more then
                break
            end
            pause()
        end
        local st = p.Status()
        if boundary == "field500" or boundary == "byte64512" or boundary == "frame512" then
            eq(st.status, "complete")
            eq(p.View().processedCount, 4)
            eq(#p.View().rows, 4)
            reportBounds(p.Export())
            local text, fields = encode(p.View())
            if boundary == "field500" then
                eq(fields, 500)
            elseif boundary == "byte64512" then
                eq(#text, 64512)
            end
        else
            eq(st.status, "incomplete")
            eq(encode(p.View()), prior)
            eq(st.retained, 1)
            local reasons = { field501 = "field_budget", byte64513 = "byte_budget", frame513 = "unit_budget" }
            eq(st.reason, reasons[boundary])
        end
        if boundary == "frame512" or boundary == "frame513" then
            eq(st.units, 512)
        end
    end)
end

for _, kind in ipairs({ "recipe", "catalogue" }) do
    for _, key in ipairs({ "sourceType", "categoryID" }) do
        for _, value in ipairs({ 2147483647, 2147483648 }) do
            case("C1 source/category integer boundary " .. kind .. " " .. key .. " " .. value, function()
                local e, s
                if kind == "recipe" then
                    e, s = fixture()
                else
                    e, s = catalogueFixture()
                end
                s.info[key] = value
                local p = NS.NewCapture(e)
                if value == 2147483647 then
                    local v = complete(p, kind, kind == "recipe" and 101 or 8)
                    eq((kind == "recipe" and v.info or v.rows[1].info)[key], value)
                else
                    failed(p, kind, kind == "recipe" and 101 or 8, "invalid_primitive")
                end
            end)
        end
    end
end
for _, value in ipairs({ 0, 1, "true", {}, math.huge }) do
    case("C1 membership rejects nonbool " .. tostring(value), function()
        local e, s = catalogueFixture()
        s.members[1230016] = value
        failed(NS.NewCapture(e), "catalogue", 1, "invalid_primitive")
        eq(s.calls.GetRecipeInfo, nil)
        eq(s.calls.IsRecipeFirstCraft, nil)
    end)
end
for _, mode in ipairs({ "excluded", "unknown" }) do
    for page = 1, 8 do
        case("C1 full terminal page " .. mode .. " " .. page, function()
            local e, s = catalogueFixture()
            for _, id in ipairs(catalogueIDs) do
                if mode == "excluded" then
                    s.members[id] = false
                else
                    s.members[id] = "unknown"
                end
            end
            local p = NS.NewCapture(e)
            local v = complete(p, "catalogue", page)
            eq(v.processedCount, page == 8 and 1 or 4)
            eq(#v.rows, v.processedCount)
            for _, row in ipairs(v.rows) do
                eq(row.status, mode)
                eq(row.info, "not collected")
            end
            eq(s.calls.GetRecipeInfo, nil)
            eq(s.calls.IsRecipeFirstCraft, nil)
            eq(s.calls.IsRecipeInSkillLine, v.requestedCount)
            eq(s.forbidden, 0)
        end)
    end
end
case("C1 last-row failure cannot publish three prior qualified rows", function()
    local e, s = catalogueFixture()
    local p = NS.NewCapture(e)
    complete(p, "catalogue", 8)
    local prior = encode(p.View())
    s.infos[1230019] = { recipeID = 1230018 }
    local st = capture(p, "catalogue", 1)
    eq(st.reason, "variant_mismatch")
    eq(st.retained, 1)
    eq(encode(p.View()), prior)
    eq(s.calls.GetRecipeInfo, 5)
    eq(s.calls.IsRecipeFirstCraft, 4)
end)
for _, action in ipairs({ "inventory", "profession", "combat", "close", "replace" }) do
    for _, callback in ipairs({ "clock", "clock secret" }) do
        case("C1 A1 final callback " .. callback .. " " .. action, function()
            local ce, cs = catalogueFixture()
            local control = NS.NewCapture(ce)
            complete(control, "catalogue", 8)
            complete(control, "catalogue", 1)
            local finalClock = cs.calls.debugprofilestop
            local e, s = catalogueFixture()
            local p = NS.NewCapture(e)
            complete(p, "catalogue", 8)
            local prior = encode(p.View())
            local fired, pending = false, false
            local function mutate()
                fired = true
                if action == "replace" then
                    p.Start("catalogue", 8)
                else
                    p.Invalidate(action)
                end
            end
            s.hook = function(name)
                if fired then
                    return
                end
                if name == "debugprofilestop" and s.calls.debugprofilestop == finalClock then
                    if callback == "clock" then
                        mutate()
                    else
                        pending = true
                    end
                elseif name == "issecretvalue" and pending then
                    pending = false
                    mutate()
                end
            end
            local st = capture(p, "catalogue", 1)
            yes(fired)
            eq(encode(p.View()), prior)
            eq(st.retained, 1)
            eq(st.status, action == "replace" and "running" or "incomplete")
            if action == "replace" then
                eq(st.units, 0)
            else
                eq(st.reason, "invalidated")
            end
        end)
    end
end
for _, fault in ipairs({ "slow", "backward", "unavailable" }) do
    case("C1 B1 pre-read context-secret qualification " .. fault, function()
        local e, s = catalogueFixture()
        local p = NS.NewCapture(e)
        local staged, check = e.C_Traits.ConfigHasStagedChanges, e.issecretvalue
        local pending, fired = false, false
        e.C_Traits.ConfigHasStagedChanges = function(...)
            local result = staged(...)
            if p.Status().work.apiReads == 4 then
                pending = true
            end
            return result
        end
        e.issecretvalue = function(value)
            local result = check(value)
            if pending and value == false and not fired then
                pending, fired = false, true
                if fault == "slow" then
                    s.clock = s.clock + 101
                elseif fault == "backward" then
                    s.clock = 0
                else
                    e.debugprofilestop = nil
                end
            end
            return result
        end
        failed(p, "catalogue", 1)
        yes(fired)
        eq(s.calls.IsRecipeInSkillLine, nil)
        eq(s.calls.GetRecipeInfo, nil)
        local reasons = { slow = "timing_budget", backward = "clock_backward", unavailable = "clock_unavailable" }
        eq(p.Status().reason, reasons[fault])
        eq(p.Status().work.apiReads, 4)
    end)
end

-- C1 piece3: parser/controller/window coverage on the same isolated fakes.
for _, input in ipairs({
    "catalogue",
    "catalog",
    "cat 1",
    "Catalogue 1",
    "catalogue all",
    "catalogue 0",
    "catalogue 9",
    "catalogue -1",
    "catalogue +1",
    "catalogue 1.0",
    "catalogue .1",
    "catalogue 1e0",
    "catalogue 0x1",
    "catalogue 1junk",
    "catalogue 1230016",
    "catalogue 2147483648",
    "catalogue 00000000001",
    "catalogue 1 extra",
    "catalogue 1 warband",
    "catalogue 1 2 3",
    "catalogue\n1",
    "catalogue\0 1",
    "catalogue 1;CraftRecipe()",
    "catalogue 1\127",
    "catalogue 1\r",
}) do
    case("C1 rejected catalogue slash " .. input:gsub("%c", "?"), function()
        eq(NS.ParseCommand(input), nil)
        local e, s = catalogueFixture(uiFixture)
        local p = NS.NewController(e)
        eq(p.Handle(input), false)
        eq(#s.widgets, 0)
        eq(s.calls.UnitGUID, nil)
        eq(s.calls.debugprofilestop, nil)
        p.Handle("catalogue 8")
        eq(driveController(p, s).status, "complete")
        local before = p.Export()
        local reads = #s.readIDs
        eq(p.Handle(input), false)
        eq(p.Export(), before)
        eq(#s.readIDs, reads)
        p.Handle("catalogue 1")
        local status = p.Status()
        eq(p.Handle(input), false)
        eq(p.Status().request, status.request)
        eq(p.Status().units, 0)
        p.Handle("cancel")
    end)
end
for page = 1, 8 do
    case("C1 catalogue controller manual page/window " .. page, function()
        local e, s = catalogueFixture(uiFixture)
        local p = NS.NewController(e)
        eq(p.Handle("help"), false)
        yes(s.messages[1]:find("catalogue <1..8>", 1, true))
        eq(#s.widgets, 0)
        eq(s.calls.UnitGUID, nil)
        eq(s.calls.debugprofilestop, nil)
        local r = NS.ParseCommand("\t catalogue\t0" .. page .. " ")
        eq(r.kind, "catalogue")
        eq(r.id, page)
        eq(r.warband, false)
        local st = p.Handle("catalogue " .. page)
        eq(st.status, "running")
        eq(st.request, "catalogue " .. page)
        eq(st.units, 0)
        eq(#s.readIDs, 0)
        eq(p.Handle("status").units, 0)
        eq(#s.readIDs, 0)
        eq(s.window.events.BAG_UPDATE, true)
        eq(s.window.events.TRADE_SKILL_CLOSE, true)
        eq(s.window.events.CRAFTINGORDERS_CAN_REQUEST, nil)
        eq(s.window.events.PLAYER_ACCOUNT_BANK_TAB_SLOTS_CHANGED, nil)
        local frames = 0
        while s.window.scripts.OnUpdate do
            local before = p.Status()
            s.window.scripts.OnUpdate()
            frames = frames + 1
            st = p.Status()
            eq(st.units, frames)
            yes(st.work.apiReads - before.work.apiReads <= 1)
            yes(localWork(st.work) - localWork(before.work) <= 8)
            local reads, text = #s.readIDs, p.Export()
            p.Handle("status")
            eq(#s.readIDs, reads)
            eq(p.Export(), text)
            pause()
        end
        eq(st.status, "complete")
        eq(st.retained, 1)
        eq(st.kind, "catalogue")
        eq(s.window.scripts.OnEvent, nil)
        eq(next(s.window.events), nil)
        local text = p.Export()
        eq(s.edit.text, text)
        yes(text:find('"page":' .. page, 1, true))
        yes(text:find('"probeVersion":"0.1.2-dev"', 1, true))
        yes(text:find('"coverage":"curated candidates; not exhaustive"', 1, true))
        yes(s.messages[#s.messages]:find("catalogue " .. page .. ": complete", 1, true))
        p.Handle("export")
        eq(s.edit.text, text)
        eq(s.edit.focus, true)
        eq(s.edit.highlight, true)
        s.edit.text = "PRIVATE_EDIT"
        s.edit.scripts.OnTextChanged(s.edit, true)
        eq(s.edit.text, text)
        local reads = #s.readIDs
        p.Close()
        p.Handle("export")
        eq(p.Export(), text)
        eq(#s.readIDs, reads)
        eq(p.Status().lastObservedTime, 12345)
        eq(s.window.scripts.OnUpdate, nil)
        eq(s.forbidden, 0)
        reportBounds(text)
    end)
end
for _, name in ipairs({
    "TRADE_SKILL_CLOSE",
    "TRADE_SKILL_DATA_SOURCE_CHANGING",
    "TRADE_SKILL_DATA_SOURCE_CHANGED",
    "TRADE_SKILL_LIST_UPDATE",
    "TRADE_SKILL_DETAILS_UPDATE",
    "NEW_RECIPE_LEARNED",
    "BAG_UPDATE",
    "BAG_UPDATE_DELAYED",
    "BANKFRAME_OPENED",
    "BANKFRAME_CLOSED",
    "BANK_TABS_CHANGED",
    "PLAYERBANKSLOTS_CHANGED",
    "PLAYER_IN_COMBAT_CHANGED",
}) do
    case("C1 catalogue controller event " .. name, function()
        local e, s = catalogueFixture(uiFixture)
        local p = NS.NewController(e)
        p.Handle("catalogue 8")
        driveController(p, s)
        local old = p.Export():match("},(.*)$")
        p.Handle("catalogue 1")
        eq(s.window.events[name], true)
        local stale = s.window.scripts.OnUpdate
        event(s, name)
        eq(p.Status().status, "incomplete")
        eq(p.Status().reason, "invalidated")
        eq(p.Status().retained, 1)
        eq(p.Export():match("},(.*)$"), old)
        local reads = #s.readIDs
        stale()
        eq(#s.readIDs, reads)
        eq(s.window.scripts.OnUpdate, nil)
        eq(next(s.window.events), nil)
    end)
end
for _, mode in ipairs({ "cancel", "close", "escape", "edit escape", "hide", "button" }) do
    case("C1 catalogue controller retirement " .. mode, function()
        local e, s = catalogueFixture(uiFixture)
        local p = NS.NewController(e)
        p.Handle("catalogue 8")
        driveController(p, s)
        local old = p.Export():match("},(.*)$")
        p.Handle("catalogue 1")
        local stale = s.window.scripts.OnUpdate
        s.window.scripts.OnUpdate()
        pause()
        if mode == "cancel" then
            p.Handle("cancel")
        elseif mode == "close" then
            p.Close()
        elseif mode == "escape" then
            s.window.scripts.OnKeyDown(s.window, "ESCAPE")
        elseif mode == "edit escape" then
            s.edit.scripts.OnEscapePressed(s.edit)
        elseif mode == "hide" then
            s.window:Hide()
        else
            for _, w in ipairs(s.widgets) do
                if w.kind == "Button" then
                    w.scripts.OnClick(w)
                end
            end
        end
        eq(p.Status().status, "incomplete")
        eq(p.Status().retained, 1)
        local reads = #s.readIDs
        stale()
        p.Handle("export")
        eq(#s.readIDs, reads)
        eq(p.Export():match("},(.*)$"), old)
        eq(s.window.scripts.OnUpdate, nil)
        eq(next(s.window.events), nil)
        eq(p.Status().lastObservedTime, 12345)
    end)
end
for _, method in ipairs({ "SetText", "Show", "SetScript", "RegisterEvent" }) do
    case("C1 catalogue UI replacement " .. method, function()
        local e, s = catalogueFixture(uiFixture)
        local p = NS.NewController(e)
        p.Handle("export")
        local fired = false
        s.uiHook = function(name)
            if fired or name ~= method then
                return
            end
            fired = true
            p.Handle("catalogue 8")
        end
        p.Handle("catalogue 1")
        yes(fired)
        eq(p.Status().request, "catalogue 8")
        eq(driveController(p, s).status, "complete")
        eq(p.Status().retained, 1)
        eq(#s.readIDs, 3)
        eq(s.readIDs[1].id, 1230058)
        eq(s.forbidden, 0)
    end)
end
for _, mode in ipairs({ "inventory", "replace", "slow", "throw" }) do
    case("C1 catalogue final UI progress " .. mode, function()
        local e, s = catalogueFixture(uiFixture)
        local p = NS.NewController(e)
        p.Handle("catalogue 8")
        driveController(p, s)
        local prior = p.Export():match("},(.*)$")
        local fired = false
        s.uiHook = function(name)
            if fired or name ~= "SetText" or p.Status().phase ~= "publish" then
                return
            end
            fired = true
            if mode == "inventory" then
                event(s, "BAG_UPDATE")
            elseif mode == "replace" then
                p.Handle("catalogue 8")
            elseif mode == "slow" then
                s.clock = s.clock + 101
            else
                error("PRIVATE_UI_ERROR", 0)
            end
        end
        p.Handle("catalogue 1")
        driveController(p, s)
        yes(fired)
        if mode == "replace" then
            eq(p.Status().status, "complete")
            eq(p.Status().retained, 2)
        else
            eq(p.Status().status, "incomplete")
            eq(p.Status().retained, 1)
        end
        eq(p.Export():match("},(.*)$"), prior)
        eq(p.Export():find("PRIVATE", 1, true), nil)
    end)
end

-- C1-R1 additive correction regressions: exact controller boundaries, not
-- captured context reads or silent mutation of a trusted clock sample.
for _, boundary in ipairs({ "frame combat", "preflight detach", "preflight combat" }) do
    for _, request in ipairs({ "catalogue 1", "inventory 401", "selftest" }) do
        for _, timer in ipairs({ "profile", "precise fallback" }) do
            case("C1-R1 slow " .. boundary .. " " .. request .. " " .. timer, function()
                local e, s = uiFixture()
                local steps, factories = 0, 0
                if timer == "precise fallback" then
                    local milliseconds = e.debugprofilestop
                    e.debugprofilestop = nil
                    e.GetTimePreciseSec = function()
                        return milliseconds() / 1000
                    end
                end
                local p = NS.NewController(e, function()
                    factories = factories + 1
                    return {
                        Step = function()
                            steps = steps + 1
                            return true
                        end,
                        Status = function()
                            return { passed = 0, total = 1 }
                        end,
                    }
                end)
                p.Handle("inventory 401")
                eq(driveController(p, s).status, "complete")
                local prior = p.Export():match("},(.*)$")
                local oldBuild = s.calls.GetBuildInfo
                local fired, subsequent, armed, stale = false, false, false, nil
                local function slow()
                    if fired then
                        return
                    end
                    fired = true
                    s.clock = s.clock + 101
                end
                local function arm()
                    armed = true
                    s.hook = function(name)
                        if fired and name == "GetBuildInfo" then
                            subsequent = true
                        end
                        if name == "InCombatLockdown" and boundary ~= "preflight detach" then
                            slow()
                        end
                    end
                    s.uiHook = function(name, _, a, b)
                        if name == "SetScript" and a == "OnUpdate" and b == nil and boundary == "preflight detach" then
                            slow()
                        end
                    end
                end
                if boundary ~= "frame combat" then
                    arm()
                end
                local st = p.Handle(request)
                if boundary == "frame combat" then
                    eq(st.status, "running")
                    stale = s.window.scripts.OnUpdate
                    arm()
                    stale()
                    st = p.Status()
                end
                yes(armed)
                yes(fired)
                eq(st.status, "incomplete")
                eq(st.reason, "timing_budget")
                eq(st.units, 0)
                eq(subsequent, false)
                eq(s.calls.GetBuildInfo, oldBuild)
                eq(steps, 0)
                eq(factories, request == "selftest" and boundary == "frame combat" and 1 or 0)
                eq(st.retained, 1)
                eq(st.lastObservedTime, 12345)
                eq(s.window.scripts.OnUpdate, nil)
                eq(s.window.scripts.OnEvent, nil)
                eq(next(s.window.events), nil)
                if request ~= "selftest" then
                    eq(st.work.apiReads, 0)
                    eq(localWork(st.work), 0)
                    eq(st.phase, "context")
                    yes(p.Export():find('"reason":"timing_budget"', 1, true))
                end
                local text = p.Export()
                if stale then
                    stale()
                    eq(p.Export(), text)
                end
                eq(p.Export():match("},(.*)$"), prior)
                eq(p.Export():find("PRIVATE", 1, true), nil)
                p.Handle("export")
                eq(s.edit.text, p.Export())
                eq(s.forbidden, 0)
            end)
        end
    end
end
for _, boundary in ipairs({ "frame combat", "preflight detach", "preflight combat" }) do
    for _, request in ipairs({ "catalogue 1", "inventory 401", "selftest" }) do
        case("C1-R1 slow replacement owns newer work " .. boundary .. " " .. request, function()
            local e, s = uiFixture()
            local p = NS.NewController(e)
            p.Handle("inventory 401")
            driveController(p, s)
            local fired = false
            local function replace()
                if fired then
                    return
                end
                fired = true
                s.clock = s.clock + 101
                p.Handle("inventory 401 warband")
            end
            local function arm()
                s.hook = function(name)
                    if name == "InCombatLockdown" and boundary ~= "preflight detach" then
                        replace()
                    end
                end
                s.uiHook = function(name, _, a, b)
                    if name == "SetScript" and a == "OnUpdate" and b == nil and boundary == "preflight detach" then
                        replace()
                    end
                end
            end
            if boundary ~= "frame combat" then
                arm()
            end
            p.Handle(request)
            if boundary == "frame combat" then
                local stale = s.window.scripts.OnUpdate
                arm()
                stale()
            end
            yes(fired)
            eq(p.Status().status, "running")
            eq(p.Status().request, "inventory 401 warband")
            eq(p.Status().units, 0)
            eq(p.Status().retained, 1)
            s.hook, s.uiHook = nil, nil
            eq(driveController(p, s).status, "complete")
            eq(p.Status().retained, 2)
            eq(p.Export():find("PRIVATE", 1, true), nil)
        end)
    end
end

function NS.NewSelfTests()
    local index, passed, failures, thread = 0, 0, {}, nil
    local runner = {}
    function runner.Step()
        if not thread then
            index = index + 1
            if not cases[index] then
                return false
            end
            fixtureViolation = false
            thread = coroutine.create(cases[index].run)
        end
        local ok, why = coroutine.resume(thread)
        if fixtureViolation then
            ok, why = false, "forbidden-call spy invoked"
        end
        if not ok then
            failures[#failures + 1] = cases[index].name .. ": " .. tostring(why)
            thread = nil
        elseif coroutine.status(thread) == "dead" then
            passed = passed + 1
            thread = nil
        end
        return thread ~= nil or index < #cases
    end
    function runner.Status()
        return {
            passed = passed,
            total = #cases,
            finished = index >= #cases and thread == nil,
            failures = C.Copy(failures),
        }
    end
    return runner
end
