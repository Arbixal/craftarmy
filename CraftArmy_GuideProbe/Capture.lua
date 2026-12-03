-- Development-only allowlisted observation jobs. No reads or frames at chunk load.
local _, NS = ...
local C = NS.Core

-- G03's curated spell-link inventory, not API enumeration or exhaustive coverage.
-- Private and fixed: a request never follows chains or continues to another page.
local CANDIDATES = {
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
local RECIPE_INFO = {
    { "recipeID", "id", true },
    { "skillLineAbilityID", "id" },
    { "previousRecipeID", "id" },
    { "nextRecipeID", "id" },
    { "learned", "bool" },
    { "firstCraft", "bool" },
    { "craftable", "bool" },
    { "disabled", "bool" },
    { "numSkillUps", "number" },
    { "canSkillUp", "bool" },
    { "maxTrivialLevel", "number" },
    { "isRecraft", "bool" },
    { "isSalvageRecipe", "bool" },
    { "isEnchantingRecipe", "bool" },
    { "isGatheringRecipe", "bool" },
    { "isDummyRecipe", "bool" },
    { "relativeDifficulty", "difficulty" },
    { "sourceType", "int" },
    { "categoryID", "int" },
}

-- Raw access intentionally does not invoke metatable-provided APIs or schema fields.
local function raw(t, k)
    if type(t) == "table" then
        return rawget(t, k)
    end
    return nil
end
local function resolve(env, path)
    local value = env
    for key in path:gmatch("[^.]+") do
        value = raw(value, key)
    end
    return value
end

function NS.NewCapture(env)
    local active, serial, latest, history, attempt = nil, 0, nil, {}, { status = "idle" }
    local revision = { inventory = 0, orders = 0, profession = 0 }
    local api = {}

    local function owner(j)
        if active ~= j then
            error("replaced", 0)
        end
    end
    local function secret(j, value)
        owner(j)
        local fn = raw(env, "issecretvalue")
        if type(fn) ~= "function" then
            error("unavailable", 0)
        end
        local ok, result = pcall(fn, value)
        owner(j)
        if not ok or type(result) ~= "boolean" or result then
            error("secret", 0)
        end
        return value
    end
    local function clock(j)
        owner(j)
        local fn, scale = raw(env, "debugprofilestop"), 1
        if type(fn) ~= "function" then
            fn, scale = raw(env, "GetTimePreciseSec"), 1000
        end
        if type(fn) ~= "function" then
            error("clock_unavailable", 0)
        end
        local ok, value = pcall(fn)
        owner(j)
        if not ok then
            error("clock_invalid", 0)
        end
        secret(j, value)
        if not C.Finite(value) or value < 0 then
            error("clock_invalid", 0)
        end
        value = value * scale
        if not C.Finite(value) then
            error("clock_invalid", 0)
        end
        if j.clock and value < j.clock then
            error("clock_backward", 0)
        end
        j.clock = value
        if j.frameStart and value - j.frameStart > 100 then
            error("timing_budget", 0)
        end
        return value
    end
    local function invoke(j, path, ...)
        owner(j)
        local fn = resolve(env, path)
        if type(fn) ~= "function" then
            error("unavailable", 0)
        end
        local ok, a, b, c, d, e, f, g, h = pcall(fn, ...)
        owner(j)
        clock(j)
        if not ok then
            error("api_error", 0)
        end
        -- Even unexported return positions must not participate in secret comparisons.
        return secret(j, a),
            secret(j, b),
            secret(j, c),
            secret(j, d),
            secret(j, e),
            secret(j, f),
            secret(j, g),
            secret(j, h)
    end
    local function primitive(j, value, kind, optional)
        secret(j, value)
        if value == nil and optional then
            return "unknown"
        end
        if kind == "bool" and type(value) == "boolean" then
            return value
        end
        if kind == "id" and C.Integer(value, 1) then
            return value
        end
        if kind == "int" and C.Integer(value) then
            return value
        end
        if kind == "difficulty" and C.Integer(value, 0, 3) then
            return value
        end
        if kind == "number" and C.Finite(value) and value >= 0 then
            return value
        end
        if kind == "token" and C.Token(value) then
            return value
        end
        error("invalid_primitive", 0)
    end
    local function plain(j, value)
        secret(j, value)
        if type(value) ~= "table" or getmetatable(value) ~= nil then
            error("invalid_structure", 0)
        end
        return value
    end
    local function field(j, value, key, kind, optional)
        return primitive(j, rawget(plain(j, value), key), kind, optional)
    end
    local function shown(j, frame)
        secret(j, frame)
        if frame == nil then
            return "unknown"
        end
        -- Frames are the sole allowed method receivers; never project or enumerate them.
        local ok, method = pcall(function()
            return frame.IsShown
        end)
        owner(j)
        if not ok or type(method) ~= "function" then
            return "unknown"
        end
        local good, result = pcall(method, frame)
        owner(j)
        clock(j)
        if not good then
            error("api_error", 0)
        end
        return primitive(j, result, "bool")
    end
    local function context(j)
        local guid = invoke(j, "UnitGUID", "player")
        if type(guid) ~= "string" or #guid == 0 or #guid > 1024 then
            error("unsafe_context", 0)
        end
        if invoke(j, "InCombatLockdown") ~= false then
            error("unsafe_context", 0)
        end
        local ctx = { guid = guid }
        if j.kind == "inventory" then
            ctx.revision = revision.inventory
            return ctx
        end
        local frame = raw(env, "ProfessionsFrame")
        local visible = shown(j, frame)
        ctx.visible = visible
        ctx.revision = revision.profession
        if j.kind == "recipe" or j.kind == "catalogue" or j.kind == "orders" then
            ctx.inventoryRevision = revision.inventory
        end
        if j.kind == "context" and visible ~= true then
            return ctx
        end
        if visible ~= true then
            error("unsafe_context", 0)
        end
        for _, name in ipairs({
            "IsTradeSkillLinked",
            "IsTradeSkillGuild",
            "IsTradeSkillGuildMember",
            "IsNPCCrafting",
            "IsDataSourceChanging",
        }) do
            if invoke(j, "C_TradeSkillUI." .. name) ~= false then
                error("unsafe_context", 0)
            end
        end
        if invoke(j, "C_TradeSkillUI.IsTradeSkillReady") ~= true then
            error("unsafe_context", 0)
        end
        local base = invoke(j, "C_TradeSkillUI.GetBaseProfessionInfo")
        local child = invoke(j, "C_TradeSkillUI.GetChildProfessionInfo")
        if
            field(j, base, "professionID", "id") ~= 773
            or field(j, child, "professionID", "id") ~= 2913
            or field(j, child, "parentProfessionID", "id") ~= 773
            or field(j, child, "profession", "int") ~= 13
            or field(j, child, "isPrimaryProfession", "bool") ~= true
        then
            error("unsafe_context", 0)
        end
        ctx.source = field(j, child, "sourceCounter", "int")
        local a, b = invoke(j, "GetProfessions")
        local learned = false
        for _, index in pairs({ a, b }) do
            if not C.Integer(index, 1) then
                error("unsafe_context", 0)
            end
            local _, _, _, _, _, _, parent = invoke(j, "GetProfessionInfo", index)
            if C.Integer(parent, 1) and parent == 773 then
                learned = true
            end
        end
        if not learned then
            error("unsafe_context", 0)
        end
        ctx.config = primitive(j, invoke(j, "C_ProfSpecs.GetConfigIDForSkillLine", 2913), "id")
        if invoke(j, "C_Traits.ConfigHasStagedChanges", ctx.config) ~= false then
            error("unsafe_context", 0)
        end
        if j.kind == "orders" then
            if
                shown(j, raw(frame, "OrdersPage")) ~= true
                or invoke(j, "C_TradeSkillUI.IsNearProfessionSpellFocus", 13) ~= true
            then
                error("unsafe_context", 0)
            end
            ctx.orderRevision = revision.orders
        end
        return ctx
    end
    local function guard(j)
        owner(j)
        local now = context(j)
        local old = j.context
        if old then
            if old.guid ~= now.guid then
                error("identity_drift", 0)
            end
            if
                old.source ~= now.source
                or old.config ~= now.config
                or old.visible ~= now.visible
                or old.revision ~= now.revision
                or old.inventoryRevision ~= now.inventoryRevision
                or old.orderRevision ~= now.orderRevision
            then
                error("source_drift", 0)
            end
        else
            j.context = now
        end
    end
    local function tick(j, counter)
        counter = counter or "projections"
        owner(j)
        clock(j)
        local captured = counter == "apiReads"
        if captured and j.frameReads >= 1 or not captured and j.frameLocal >= 8 then
            coroutine.yield()
            -- Step has supplied fresh frame-wide allowance. Never resume/drain
            -- more than once per frame, or reset allowance at phase boundaries.
            owner(j)
            clock(j)
        end
        if captured then
            j.frameReads = j.frameReads + 1
        else
            j.frameLocal = j.frameLocal + 1
        end
        j.work[counter] = j.work[counter] + 1
    end
    -- Captured reads share one quota across the entire frame, independent of
    -- local work; context guards remain bounded read envelopes, not captures.
    local function read(j, path, ...)
        tick(j, "apiReads")
        guard(j)
        -- B1-R1: the guard's last result-secret callback is still timed work.
        -- Requalify AFTER it returns, BEFORE dispatching another captured read.
        clock(j)
        local a, b, c, d = invoke(j, path, ...)
        guard(j)
        return a, b, c, d
    end
    local function project(j, source, specs)
        plain(j, source)
        local out = {}
        for _, spec in ipairs(specs) do
            tick(j)
            out[spec[1]] = field(j, source, spec[1], spec[2], not spec[3])
        end
        return out
    end
    local function list(j, source, limit, visit)
        plain(j, source)
        if j.seen[source] then
            error("invalid_structure", 0)
        end
        j.seen[source] = true
        local count, max, key = 0, 0, nil
        -- Bounded validation also detects sparse/non-array keys without # on native data.
        repeat
            tick(j, "listSteps")
            key = next(source, key)
            if key ~= nil then
                secret(j, key)
                if not C.Integer(key, 1, limit) then
                    error(limit == 20 and "orders_truncated" or "table_budget", 0)
                end
                count, max = count + 1, math.max(max, key)
                if count > limit then
                    error("table_budget", 0)
                end
            end
        until key == nil
        if count ~= max then
            error("invalid_structure", 0)
        end
        local out = {}
        for i = 1, count do
            tick(j, "listSteps")
            out[i] = visit(rawget(source, i), i)
        end
        j.seen[source] = nil
        return out
    end
    local function reagent(j, value)
        local out = project(j, value, { { "itemID", "id" }, { "currencyID", "id" } })
        if (out.itemID == "unknown") == (out.currencyID == "unknown") then
            error("invalid_structure", 0)
        end
        if out.itemID ~= "unknown" then
            if type(resolve(env, "C_TradeSkillUI.GetItemReagentQualityByItemInfo")) == "function" then
                out.quality =
                    primitive(j, read(j, "C_TradeSkillUI.GetItemReagentQualityByItemInfo", out.itemID), "id", true)
            else
                out.quality = "unsupported"
            end
        else
            out.quality = "not applicable to currency"
        end
        return out
    end
    local function recipe(j, model)
        if read(j, "C_TradeSkillUI.IsRecipeInSkillLine", j.id, 2913) ~= true then
            error("membership", 0)
        end
        local info = read(j, "C_TradeSkillUI.GetRecipeInfo", j.id)
        model.info = project(j, info, RECIPE_INFO)
        if model.info.recipeID ~= j.id then
            error("variant_mismatch", 0)
        end
        local schematic = read(j, "C_TradeSkillUI.GetRecipeSchematic", j.id, false)
        model.schematic = project(j, schematic, {
            { "recipeID", "id", true },
            { "recipeType", "int", true },
            { "outputItemID", "id" },
            { "quantityMin", "number", true },
            { "quantityMax", "number", true },
            { "isRecraft", "bool" },
            { "hasCraftingOperationInfo", "bool" },
        })
        if model.schematic.recipeID ~= j.id then
            error("variant_mismatch", 0)
        end
        if model.schematic.quantityMin > model.schematic.quantityMax then
            error("invalid_structure", 0)
        end
        model.schematic.slots = list(j, rawget(schematic, "reagentSlotSchematics"), 128, function(slot)
            local out = project(j, slot, {
                { "slotIndex", "id", true },
                { "dataSlotIndex", "id", true },
                { "dataSlotType", "int", true },
                { "reagentType", "int", true },
                { "required", "bool", true },
                { "hiddenInCraftingForm", "bool", true },
                { "orderSource", "int" },
                { "quantityRequired", "number", true },
            })
            out.reagents = list(j, rawget(slot, "reagents"), 128, function(v)
                return reagent(j, v)
            end)
            out.variableQuantities = list(j, rawget(slot, "variableQuantities"), 128, function(v)
                local q = project(j, v, { { "quantity", "number", true } })
                q.reagent = reagent(j, rawget(v, "reagent"))
                return q
            end)
            return out
        end)
        model.firstCraftAPI = primitive(j, read(j, "C_TradeSkillUI.IsRecipeFirstCraft", j.id), "bool", true)
        model.requirements = list(j, read(j, "C_TradeSkillUI.GetRecipeRequirements", j.id), 128, function(v, i)
            return { ordinal = i, met = field(j, v, "met", "bool", true) }
        end)
        model.operationPreview = "not collected"
        model.rewardAndFutureSkillGain = "unknown"
    end
    local function catalogue(j, model)
        local first = (j.page - 1) * 4 + 1
        local last = math.min(first + 3, #CANDIDATES)
        model.inventoryVersion, model.page, model.pageCount, model.candidateTotal = 1, j.page, 8, 29
        model.startOrdinal, model.endOrdinal = first, last
        model.requestedCount, model.processedCount = last - first + 1, 0
        model.coverage, model.rows = "curated candidates; not exhaustive", {}
        for ordinal = first, last do
            tick(j, "listSteps")
            local id = CANDIDATES[ordinal]
            local member = primitive(j, read(j, "C_TradeSkillUI.IsRecipeInSkillLine", id, 2913), "bool", true)
            local row = {
                recipeID = id,
                membership = member,
                status = "unknown",
                info = "not collected",
                firstCraftAPI = "not collected",
            }
            if member == false then
                row.status = "excluded"
            elseif member == true then
                local info = read(j, "C_TradeSkillUI.GetRecipeInfo", id)
                if info == nil then
                    row.info = "unknown"
                else
                    row.info = project(j, info, RECIPE_INFO)
                    if row.info.recipeID ~= id then
                        error("variant_mismatch", 0)
                    end
                    row.status = "qualified"
                end
                row.firstCraftAPI = primitive(j, read(j, "C_TradeSkillUI.IsRecipeFirstCraft", id), "bool", true)
            end
            model.rows[#model.rows + 1] = row
            model.processedCount = model.processedCount + 1
        end
    end
    local function inventory(j, model)
        model.counts = {
            bags = primitive(j, read(j, "C_Item.GetItemCount", j.id, false, false, false, false), "int"),
            personalInclusive = primitive(j, read(j, "C_Item.GetItemCount", j.id, true, false, true, false), "int"),
            warbandInclusive = "not collected",
        }
        if j.warband then
            model.counts.warbandInclusive =
                primitive(j, read(j, "C_Item.GetItemCount", j.id, true, false, true, true), "int")
        end
        model.stockUsability, model.stockFreshness = "unknown", "unknown"
        model.countSemantics = "overlapping inclusive counts; never add or deduct"
        model.bank = {}
        for _, kind in ipairs(j.warband and { "Character", "Account" } or { "Character" }) do
            local enum = resolve(env, "Enum.BankType." .. kind)
            secret(j, enum)
            local bank = { canView = "unknown", canUse = "unknown", bankType = "unknown" }
            if enum ~= nil then
                bank.bankType = primitive(j, enum, "int")
                for method, key in pairs({ CanViewBank = "canView", CanUseBank = "canUse" }) do
                    if type(resolve(env, "C_Bank." .. method)) == "function" then
                        bank[key] = primitive(j, read(j, "C_Bank." .. method, enum), "bool", true)
                    end
                end
            end
            model.bank[kind] = bank
        end
    end
    local function order(j, value, ordinal)
        local out = project(j, value, {
            { "spellID", "id" },
            { "skillLineAbilityID", "id" },
            { "itemID", "id" },
            { "orderType", "int" },
            { "orderState", "int" },
            { "expirationTime", "number" },
            { "claimEndTime", "number" },
            { "minQuality", "number" },
            { "isRecraft", "bool" },
            { "isFulfillable", "bool" },
            { "reagentState", "int" },
            { "tipAmount", "number" },
            { "consortiumCut", "number" },
        })
        out.ordinal = ordinal
        out.reagents = list(j, rawget(value, "reagents"), 128, function(v)
            local r = project(
                j,
                v,
                { { "slotIndex", "id", true }, { "source", "int", true }, { "isBasicReagent", "bool", true } }
            )
            local ri = rawget(v, "reagentInfo")
            r.reagentInfo = project(j, ri, { { "dataSlotIndex", "id", true }, { "quantity", "number", true } })
            -- Order data never triggers extra quality queries or guesses usable allocation.
            r.reagentInfo.reagent = project(j, rawget(ri, "reagent"), { { "itemID", "id" }, { "currencyID", "id" } })
            local identity = r.reagentInfo.reagent
            if (identity.itemID == "unknown") == (identity.currencyID == "unknown") then
                error("invalid_structure", 0)
            end
            return r
        end)
        out.npcRewards = list(j, rawget(value, "npcOrderRewards"), 128, function(v)
            return project(j, v, { { "currencyType", "id" }, { "count", "number", true }, { "itemID", "id" } })
        end)
        return out
    end
    local function orders(j, model)
        model.provenance, model.availability, model.coverage = "cached; query and age unknown", "unknown", "unknown"
        -- A >20 response is incomplete, not a complete report with silently omitted orders.
        j.phase = "orders_scan"
        model.entries = list(j, read(j, "C_CraftingOrders.GetCrafterOrders"), 20, function(v, i)
            j.phase = "orders_project"
            return order(j, v, i)
        end)
        j.phase = "claimed"
        local claimed = read(j, "C_CraftingOrders.GetClaimedOrder")
        if claimed == nil then
            model.claimed = "unknown; no qualified claimed observation"
        else
            model.claimed = order(j, claimed, 1)
        end
        model.claimedCacheMatch, model.shoppingReduction, model.rewardCredit = "not inferred", "not applied", "unknown"
    end
    local function auctionator(j, model)
        local out = { version = "unknown", loadedOrLoading = "unknown", loaded = "unknown" }
        if type(resolve(env, "C_AddOns.GetAddOnMetadata")) == "function" then
            local v = read(j, "C_AddOns.GetAddOnMetadata", "Auctionator", "Version")
            secret(j, v)
            if C.Token(v) then
                out.version = v
            end
        end
        if type(resolve(env, "C_AddOns.IsAddOnLoaded")) == "function" then
            local loading, loaded = read(j, "C_AddOns.IsAddOnLoaded", "Auctionator")
            out.loadedOrLoading = primitive(j, loading, "bool", true)
            out.loaded = primitive(j, loaded, "bool", true)
        end
        tick(j)
        local namespace = raw(env, "Auctionator")
        secret(j, namespace)
        out.namespacePresent = type(namespace) == "table"
        tick(j)
        local v1 = raw(raw(namespace, "API"), "v1")
        secret(j, v1)
        out.v1Present = type(v1) == "table"
        out.methods = {}
        for _, name in ipairs({
            "ConvertToSearchString",
            "CreateShoppingList",
            "GetShoppingListItems",
            "ConvertFromSearchString",
        }) do
            tick(j)
            secret(j, raw(v1, name))
            out.methods[name] = type(raw(v1, name)) == "function"
        end
        out.usability = "unknown; no API invoked"
        model.auctionator = out
    end
    local function run(j)
        guard(j)
        local model = {
            developmentOnly = true,
            schema = 1,
            probeVersion = "0.1.2-dev",
            kind = j.kind,
            player = "current player",
            collection = "complete",
            dataCompleteness = "not certified",
            source = "manual session observation; native behavior unverified",
        }
        if j.id then
            model.requestedID = j.id
        end
        j.phase = "metadata"
        local version, build, _, interface = read(j, "GetBuildInfo")
        model.version = primitive(j, version, "token", true)
        model.build = primitive(j, build, "token", true)
        model.interface = primitive(j, interface, "int", true)
        model.locale = primitive(j, read(j, "GetLocale"), "token", true)
        model.observedTime = primitive(j, read(j, "GetServerTime"), "number")
        if j.kind ~= "inventory" then
            model.profession = { visible = j.context.visible, readiness = "unknown; no learned absence inferred" }
            if j.context.source then
                model.profession = {
                    visible = true,
                    child = 2913,
                    parent = 773,
                    profession = 13,
                    expansion = 11,
                    sourceCounter = j.context.source,
                    config = j.context.config,
                    staged = false,
                    learnedPrimary = true,
                }
            end
        end
        j.phase = j.kind
        if j.kind == "recipe" then
            recipe(j, model)
        elseif j.kind == "catalogue" then
            catalogue(j, model)
        elseif j.kind == "inventory" then
            inventory(j, model)
        elseif j.kind == "orders" then
            orders(j, model)
        else
            auctionator(j, model)
        end
        -- Serialization shares the frame's remaining local allowance, even when
        -- collection completes mid-frame. Each node claims exactly one checkpoint.
        j.phase = "encoding"
        local text = C.Encode(model, function()
            tick(j, "encodedNodes")
        end)
        j.phase = "publish"
        guard(j)
        owner(j)
        return model, text
    end
    local function snapshot(j, status, reason)
        return {
            status = status,
            kind = j.kind,
            request = j.request,
            units = j.units,
            reason = reason,
            phase = j.phase,
            work = C.Copy(j.work),
        }
    end
    local function retire(j, reason)
        if active ~= j then
            return
        end
        active = nil
        attempt = snapshot(j, "incomplete", C.Reason(reason))
    end
    function api.Start(kind, id, warband)
        if
            kind ~= "context"
            and kind ~= "recipe"
            and kind ~= "inventory"
            and kind ~= "orders"
            and kind ~= "catalogue"
        then
            return false
        end
        if (kind == "recipe" or kind == "inventory") and not C.Integer(id, 1) then
            return false
        end
        if kind == "catalogue" and not C.Integer(id, 1, 8) then
            return false
        end
        if kind ~= "recipe" and kind ~= "inventory" and kind ~= "catalogue" and id ~= nil then
            return false
        end
        if warband ~= nil and (kind ~= "inventory" or type(warband) ~= "boolean") then
            return false
        end
        serial = serial + 1
        -- Derived only from validated enum/ID/boolean inputs, never raw slash text.
        local request = kind .. (id and " " .. id or "") .. (warband and " warband" or "")
        local j = {
            serial = serial,
            kind = kind,
            id = kind ~= "catalogue" and id or nil,
            page = kind == "catalogue" and id or nil,
            request = request,
            warband = warband == true,
            units = 0,
            seen = {},
            phase = "context",
            work = { apiReads = 0, projections = 0, listSteps = 0, encodedNodes = 0 },
        }
        j.thread = coroutine.create(function()
            return run(j)
        end)
        active = j
        attempt = snapshot(j, "running")
        return true, serial
    end
    function api.Step(expectedSerial, afterUnit)
        local j = active
        if not j or j.busy or expectedSerial ~= j.serial then
            return false
        end
        j.busy = true
        if j.units >= 512 then
            j.busy = false
            retire(j, "unit_budget")
            return false
        end
        j.units = j.units + 1
        j.frameLocal, j.frameReads = 0, 0
        local ok, reason = pcall(function()
            j.frameStart = nil
            j.frameStart = clock(j)
            guard(j)
        end)
        if not ok then
            j.busy = false
            retire(j, reason)
            return false
        end
        local good, model, text = coroutine.resume(j.thread)
        if active ~= j then
            j.busy = false
            return false
        end
        -- The controller's guarded progress callback is part of the timed unit,
        -- including the last unit, BEFORE any candidate can replace success.
        if good and afterUnit ~= nil then
            local observed, problem
            if type(afterUnit) == "function" then
                observed, problem = pcall(afterUnit, j.units)
            end
            if active ~= j then
                j.busy = false
                return false
            end
            if not observed then
                good, model = false, C.Reason(problem)
            end
        end
        local safe, why = pcall(function()
            clock(j)
            guard(j)
            clock(j)
        end)
        j.busy = false
        if not good then
            retire(j, model)
            return false
        end
        if not safe then
            retire(j, why)
            return false
        end
        if coroutine.status(j.thread) == "dead" then
            -- GP01-A1: all provider/progress/context/timing/secret callbacks have
            -- returned. Trusted read-only primitives cannot silently change prior
            -- observations; actual changes must synchronously invalidate ownership
            -- or these private witnesses. This is not native atomicity evidence.
            local ctx = j.context
            local current = j.kind == "inventory" and revision.inventory or revision.profession
            if
                active ~= j
                or not ctx
                or ctx.revision ~= current
                or (j.kind == "recipe" or j.kind == "catalogue" or j.kind == "orders") -- Inventory-sensitive jobs.
                    and ctx.inventoryRevision ~= revision.inventory
                or j.kind == "orders" and ctx.orderRevision ~= revision.orders
            then
                retire(j, "source_drift")
                return false
            end
            -- Callback-free closing fence above; no injected callback or yield
            -- between it and this private model/history/attempt commit.
            latest = { model = model, text = text }
            history[#history + 1] = latest
            if #history > 5 then
                table.remove(history, 1)
            end
            attempt = snapshot(j, "complete")
            active = nil
            return false
        end
        attempt = snapshot(j, "running")
        return true
    end
    function api.Cancel(reason)
        if active then
            retire(active, reason and C.Reason(reason) or "cancelled")
        end
    end
    function api.Invalidate(scope)
        if revision[scope] ~= nil then
            revision[scope] = revision[scope] + 1
        end
        local j = active
        if
            j
            and (
                scope == "combat"
                or scope == "close"
                or scope == j.kind
                or scope == "inventory" and (j.kind == "recipe" or j.kind == "catalogue" or j.kind == "orders")
                or scope == "profession" and j.kind ~= "inventory"
            )
        then
            retire(j, "invalidated")
        end
    end
    function api.Status()
        local out = active and snapshot(active, "running") or C.Copy(attempt)
        out.retained = #history
        if latest then
            out.lastObservedTime = latest.model.observedTime
        end
        return out
    end
    function api.View()
        return latest and C.Copy(latest.model) or nil
    end
    function api.Export()
        -- No callbacks/native reads/serialization walk on the command stack.
        local a = attempt
        local meta = '{"status":"' .. a.status .. '"'
        if a.kind then
            meta = meta .. ',"kind":"' .. a.kind .. '"'
        end
        if a.request then
            meta = meta .. ',"request":"' .. a.request .. '"'
        end
        if a.units then
            meta = meta .. ',"units":' .. tostring(a.units)
        end
        if a.reason then
            meta = meta .. ',"reason":"' .. a.reason .. '"'
        end
        if a.phase then
            meta = meta .. ',"phase":"' .. a.phase .. '"'
        end
        if a.work then
            -- Private fixed counters/tokens only: no report walk, callback, native
            -- value or caller-owned reference. Worst envelope fits the 1024byte/
            -- 12field reserve independently of any retained observation model.
            local w = a.work
            meta = meta
                .. ',"work":{"apiReads":'
                .. tostring(w.apiReads)
                .. ',"projections":'
                .. tostring(w.projections)
                .. ',"listSteps":'
                .. tostring(w.listSteps)
                .. ',"encodedNodes":'
                .. tostring(w.encodedNodes)
                .. "}"
        end
        -- Merge at the root, not an extra wrapper level: the depth8 report budget
        -- includes this latest-attempt metadata and nested variable reagent IDs.
        if latest then
            return '{"latestAttempt":' .. meta .. "}," .. latest.text:sub(2)
        end
        return '{"latestAttempt":' .. meta .. '},"capture":null}'
    end
    return api
end
