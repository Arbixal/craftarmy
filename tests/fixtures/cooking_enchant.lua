-- Host-only explicit factories. Loading support never loads addon modules or runs cases.
local F = {}
-- Cache immutable compiled chunks lazily, not namespaces/module tables or API/storage state.
-- Every invocation still executes module top levels into a new private namespace.
local chunks = {}

local function namespace(modules)
    local ns = {}
    for _, name in ipairs(modules) do
        if not chunks[name] then
            chunks[name] = assert(loadfile("CraftArmy/" .. name .. ".lua"))
        end
        chunks[name]("CraftArmy", ns)
    end
    return ns
end

function F.Capabilities()
    return namespace({ "Data" })
end

function F.Parsers()
    return namespace({ "Core", "Data", "Collectors" })
end

function F.PipelineNamespace(ui)
    local modules = { "Core", "Storage", "Data", "Knowledge", "Collectors", "ViewModel" }
    if ui then
        modules[#modules + 1] = "Dashboard"
    end
    return namespace(modules)
end

function F.Identity(spec)
    local cooking = spec ~= "fishing"
    return {
        skillLineID = cooking and 2908 or 2911,
        parentID = cooking and 185 or 356,
        profession = cooking and 5 or 10,
        expansionID = 11,
    }
end

-- Synthetic own-character APIs. Stat amounts are deliberately NOT client/base-stat evidence.
function F.Pipeline(schema, spec, link, ns, expectedNeutral)
    ns = ns or F.PipelineNamespace(false)
    spec = spec or "cooking"
    local identity = F.Identity(spec)
    local db, saved
    if schema == 2 then
        db, saved = ns.Storage.New()
    else
        db = { schema = 1, characters = {} }
        saved = db
    end
    local char = { guid = "fixture-guid", name = "Fixture", realm = "Fixture" }
    local st = {
        at = 100,
        link = link or "item:123:0:0:0",
        neutralLink = expectedNeutral or "item:123:0:0:0",
        itemID = 123,
        reads = {},
        queries = {},
        currencyReads = 0,
        currencyQueries = {},
        concentrationIDReads = 0,
        concentrationSkillLines = {},
        slots = spec == "cooking" and { 26, 27 } or { 28, 29, 30 },
    }
    local e = { C_TradeSkillUI = {}, C_Item = {}, C_CurrencyInfo = {} }
    e.GetServerTime = function()
        return st.at
    end
    e.GetBuildInfo = function()
        return "fixture", "fixture", "fixture", 120105
    end
    e.GetLocale = function()
        return "fixture"
    end
    e.UnitGUID = function()
        return char.guid
    end
    e.UnitName = function()
        return char.name
    end
    e.GetRealmName = function()
        return char.realm
    end
    e.InCombatLockdown = function()
        return false
    end
    e.ProfessionsFrame = {
        IsShown = function()
            return true
        end,
    }
    e.GetProfessions = function()
        if spec == "cooking" then
            return nil, nil, nil, nil, 1
        end
        return nil, nil, nil, 1
    end
    e.GetProfessionInfo = function()
        return "Fixture", 0, 0, 0, 0, 0, identity.parentID
    end
    local t = e.C_TradeSkillUI
    for _, key in ipairs({
        "IsTradeSkillLinked",
        "IsTradeSkillGuild",
        "IsTradeSkillGuildMember",
        "IsNPCCrafting",
        "IsDataSourceChanging",
    }) do
        t[key] = function()
            return false
        end
    end
    t.IsTradeSkillReady = function()
        return true
    end
    t.GetChildProfessionInfo = function()
        return {
            professionID = identity.skillLineID,
            parentProfessionID = identity.parentID,
            profession = identity.profession,
            isPrimaryProfession = false,
            skillLevel = 1,
            maxSkillLevel = st.invalidCap and 0 or 100,
            skillModifier = 0,
            sourceCounter = 1,
        }
    end
    t.GetBaseProfessionInfo = function()
        return { professionID = identity.parentID }
    end
    t.GetProfessionSlots = function()
        return st.slots
    end
    t.GetConcentrationCurrencyID = function(skillLineID)
        st.concentrationIDReads = st.concentrationIDReads + 1
        st.concentrationSkillLines[#st.concentrationSkillLines + 1] = skillLineID
        return 777
    end
    t.GetItemCraftedQualityByItemInfo = function()
        return 3
    end
    t.GetItemCraftedQualityInfo = function()
        return { quality = 3, iconSmall = "fixture" }
    end
    e.ItemLocation = {
        CreateFromEquipmentSlot = function(_, slot)
            st.reads[#st.reads + 1] = slot
            return { slot = slot }
        end,
    }
    local item = e.C_Item
    item.DoesItemExist = function(location)
        if st.unknown then
            return nil
        end
        return st.exists ~= false and location.slot ~= st.emptySlot
    end
    item.GetItemLink = function()
        return st.link
    end
    item.GetItemID = function()
        return st.itemID
    end
    item.IsItemDataCached = function()
        return not st.loading
    end
    item.GetItemQuality = function()
        return 3
    end
    item.GetItemIcon = function()
        return 123
    end
    item.GetItemInfo = function(input)
        return "fixture", input, 3, 1, 1, "", "", 1, "", 123, 0, 0, 0, 0, 11
    end
    item.GetItemStats = function(input)
        st.queries[#st.queries + 1] = input
        if st.statsError then
            error("synthetic stats error")
        end
        if input ~= st.link and input ~= st.neutralLink then
            return nil -- Unrecognized queries are not synthetic neutral-stat evidence.
        end
        if spec == "fishing" then
            return { ITEM_MOD_PERCEPTION_SHORT = 17 }
        end
        -- Independent synthetic raw/neutral response, not implementation-derived expected stats.
        if input == st.neutralLink and input ~= st.link then
            return { ITEM_MOD_RESOURCEFULNESS_SHORT = 11, ITEM_MOD_CRAFTING_SPEED_SHORT = 13 }
        end
        return {
            ITEM_MOD_RESOURCEFULNESS_SHORT = 11,
            ITEM_MOD_CRAFTING_SPEED_SHORT = 13,
            ITEM_MOD_MULTICRAFT_SHORT = 8,
        }
    end
    item.RequestLoadItemData = function() end
    e.Enum = { TooltipDataLineType = { ItemEnchantmentPermanent = 99 } }
    e.C_TooltipInfo = {
        GetInventoryItem = function()
            return { lines = st.conflict and { { type = 99, leftText = "Fixture permanent enchant" } } or {} }
        end,
    }
    e.C_CurrencyInfo.GetCurrencyInfo = function(id)
        st.currencyReads = st.currencyReads + 1
        st.currencyQueries[#st.currencyQueries + 1] = id
        return { quantity = id == 777 and 500 or 700, maxQuantity = id == 777 and 1000 or 0 }
    end
    return {
        ns = ns,
        db = db,
        saved = saved,
        env = e,
        state = st,
        char = char,
        identity = identity,
        collector = ns.Collectors.New(e, db),
    }
end

function F.Unavailable(f, mode)
    local e, st = f.env, f.state
    if mode == "unknown-existence" then
        st.unknown = true
    elseif mode == "loading" then
        st.loading = true
    elseif mode == "missing-link" then
        st.link = nil
    elseif mode == "missing-id" then
        st.itemID = nil
    elseif mode == "cache-error" then
        e.C_Item.IsItemDataCached = function()
            error("synthetic cache error")
        end
    elseif mode == "item-error" then
        e.C_Item.DoesItemExist = function()
            error("synthetic existence error")
        end
    elseif mode == "missing-cache-api" then
        e.C_Item.IsItemDataCached = nil
    elseif mode == "stats-error" then
        st.statsError = true
    elseif mode == "conflict" then
        st.conflict = true
    elseif mode == "malformed-enchant" then
        st.link = "item:123:bad:0:0"
    elseif mode == "missing-enchant-field" then
        st.link = "item:123:"
    elseif mode == "missing-slots" then
        st.slots = {}
    elseif mode == "missing-tool" then
        st.exists = false
    end
end

function F.Drain(lu, job)
    while job.status == "running" do
        job:Step()
        lu.assertTrue(job.steps <= 10000, "bounded synthetic job")
    end
    lu.assertEquals(job.status, "complete", "job completion: " .. tostring(job.reason))
    return job
end

function F.Unchanged(lu, root, marker)
    local records = {}
    local function visit(t)
        if type(t) ~= "table" or records[t] then
            return
        end
        local record = { meta = getmetatable(t), entries = {} }
        records[t] = record
        for key, value in next, t do
            record.entries[key] = value
            visit(key)
            visit(value)
        end
    end
    visit(root)
    return function()
        for t, record in pairs(records) do
            lu.assertIs(getmetatable(t), record.meta, marker .. " metatable")
            for key, value in next, record.entries do
                lu.assertIs(rawget(t, key), value, marker .. " edge")
            end
            for key in next, t do
                lu.assertNotNil(record.entries[key], marker .. " added edge")
            end
        end
    end
end

-- Strict explicit widget contracts for real Dashboard dispatch, not native visuals.
function F.Widgets(lu, e)
    local m = {}
    local function new(kind, parent)
        return setmetatable({
            kind = kind,
            parent = parent,
            shown = true,
            scripts = {},
            style = {},
            points = {},
            width = 0,
            height = 14,
            text = "",
            lines = {},
        }, { __index = m })
    end
    function m:CreateTexture()
        return new("Texture", self)
    end
    function m:CreateFontString()
        return new("FontString", self)
    end
    function m:SetText(value)
        lu.assertEquals(type(value), "string", "native SetText contract")
        self.text = value
    end
    function m:GetText()
        if self.kind == "FontString" and self.text == "" then
            return nil
        end
        return self.text
    end
    function m:SetScript(key, value)
        self.scripts[key] = value
    end
    function m:SetSize(width, height)
        self.width, self.height = width, height
    end
    function m:SetWidth(value)
        self.width = value
    end
    function m:SetHeight(value)
        self.height = value
    end
    function m:GetWidth()
        return self.width
    end
    function m:GetHeight()
        return self.height
    end
    function m:SetScale(value)
        self.scale = value
    end
    function m:GetFrameLevel()
        return 1
    end
    function m:SetPoint(...)
        self.points[#self.points + 1] = { ... }
    end
    function m:ClearAllPoints()
        self.points = {}
    end
    function m:SetAllPoints(value)
        self.allPoints = value or self.parent
    end
    function m:Show()
        self.shown = true
    end
    function m:Hide()
        self.shown = false
    end
    function m:IsShown()
        return self.shown
    end
    function m:SetShown(value)
        self.shown = value
    end
    function m:SetTexture(value)
        self.texture = value
        return true
    end
    function m:SetAtlas(value)
        self.atlas = value
    end
    function m:SetFont(...)
        self.font = { ... }
    end
    function m:GetStatusBarTexture()
        self.textureWidget = self.textureWidget or new("Texture", self)
        return self.textureWidget
    end
    function m:SetValue(value)
        self.value = value
        if self.kind == "Slider" and self.scripts.OnValueChanged then
            self.scripts.OnValueChanged(self, value)
        end
    end
    function m:SetMinMaxValues(low, high)
        self.minimum, self.maximum = low, high
    end
    function m:SetThumbTexture(value)
        self.thumb = new("Texture", self)
        self.thumb:SetTexture(value)
    end
    function m:GetThumbTexture()
        return self.thumb
    end
    function m:GetStringWidth()
        return #self.text * 6
    end
    function m:ClearLines()
        self.lines, self.link = {}, nil
    end
    function m:SetHyperlink(value)
        self.link = value
        self.lines = { "Synthetic native item", "Synthetic third-party line" }
    end
    function m:AddLine(value)
        self.lines[#self.lines + 1] = value
    end
    function m:SetDefaultText(value)
        self.defaultText = value
    end
    function m:SetupMenu(fn)
        fn(self, { CreateRadio = function() end })
    end
    for _, key in ipairs({
        "SetMovable",
        "EnableMouse",
        "RegisterForDrag",
        "StartMoving",
        "StopMovingOrSizing",
        "EnableMouseWheel",
        "SetAutoFocus",
        "ClearFocus",
        "SetHighlightTexture",
        "SetJustifyH",
        "SetWordWrap",
        "SetStatusBarTexture",
        "SetStatusBarColor",
        "SetColorTexture",
        "SetBackdrop",
        "SetBackdropColor",
        "SetTextColor",
        "SetFrameStrata",
        "SetToplevel",
        "Raise",
        "SetBackdropBorderColor",
        "SetOrientation",
        "SetValueStep",
        "SetObeyStepOnDrag",
        "SetEnabled",
        "SetOwner",
        "SetFrameLevel",
    }) do
        local setter = key
        m[setter] = function(self, ...)
            self.style[setter] = { ... }
        end
    end
    e.UIParent = new("Frame")
    e.UIParent:SetSize(1920, 1080)
    e.GameTooltip = new("Tooltip")
    e.CreateFrame = function(kind, _, parent)
        return new(kind, parent)
    end
end

function F.Settle(lu, ui)
    local frames = 0
    while ui.buildJob do
        frames = frames + 1
        lu.assertTrue(frames < 10000, "bounded synthetic frames")
        local fn = ui.buildDriver and ui.buildDriver.scripts.OnUpdate
        lu.assertEquals(type(fn), "function", "actual build driver")
        fn(ui.buildDriver, 0.016)
    end
end

function F.Copy(value)
    if type(value) ~= "table" then
        return value
    end
    local out = {}
    for key, item in pairs(value) do
        out[key] = F.Copy(item)
    end
    return out
end

-- Run the SAME ordinary body green, faulted, then restored. Only an intended LuaUnit
-- behavior assertion is a kill: arbitrary loader/setup/runtime errors are not evidence.
function F.Kill(lu, id, object, key, replacement, body, marker, cleanup)
    body()
    local original = object[key]
    object[key] = replacement
    local ok, why = pcall(body)
    object[key] = original -- Protected cleanup before any assertion/reporting can throw.
    local cleaned, cleanupError = true, nil
    if cleanup then
        cleaned, cleanupError = pcall(cleanup)
    end
    lu.assertTrue(cleaned, id .. " cleanup: " .. tostring(cleanupError))
    lu.assertIs(object[key], original, id .. " restoration")
    lu.assertFalse(ok, id .. " fault survived")
    lu.assertEquals(type(why), "string", id .. " assertion error type")
    lu.assertNotNil(why:find(lu.FAILURE_PREFIX, 1, true), id .. " must be assertion, not setup/runtime error")
    local predicate = id .. " intended behavior assertion: " .. marker .. "; actual: " .. why
    lu.assertNotNil(why:find(marker, 1, true), predicate)
    body()
    print("EXPECTED RED " .. id .. "; assertion=" .. marker .. "; restored GREEN")
end

return F
