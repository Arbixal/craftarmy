-- Small interaction fixtures: real storage/collector/dashboard, legacy capabilities.
-- No startup, scans, rich seed, or SelfTests execution.
local R = assert(loadfile("tests/fixtures/dashboard_redraw.lua"))()
local F = { modules = R.modules, pump = R.redrawPump, frozen = R.frozen }

-- Restore raw slots, not resolved inherited methods, on every exit path.
function F.scoped(body)
    local undo = {}
    local function replace(object, key, value)
        local original = rawget(object, key)
        undo[#undo + 1] = function()
            rawset(object, key, original)
        end
        rawset(object, key, value)
    end
    local ok, why = pcall(body, replace)
    for n = #undo, 1, -1 do
        undo[n]()
    end
    if not ok then
        error(why, 0)
    end
end

local function accounting(env, lu)
    local reads, acquired, guid = 0, 0, 0
    local function wrap(owner, key, identity)
        local original = owner and owner[key]
        if type(original) ~= "function" then
            return
        end
        owner[key] = function(...)
            reads = reads + 1
            if identity then
                guid = guid + 1
            else
                acquired = acquired + 1
            end
            return original(...)
        end
    end
    wrap(env, "UnitGUID", true)
    for _, name in ipairs({
        "C_TradeSkillUI",
        "C_Item",
        "C_CurrencyInfo",
        "C_ProfSpecs",
        "C_Traits",
        "C_TooltipInfo",
    }) do
        for key in pairs(env[name] or {}) do
            wrap(env[name], key)
        end
    end
    wrap(env, "GetProfessions")
    wrap(env, "GetProfessionInfo")
    wrap(env.ItemLocation, "CreateFromEquipmentSlot")
    return function(presentation)
        local r, a, g = reads, acquired, guid
        return function()
            lu.assertEquals(acquired, a, "no acquisition")
            lu.assertEquals(reads - r, guid - g, "only own GUID reads")
            if presentation then
                lu.assertEquals(guid, g, "presentation has no GUID reads")
            end
        end
    end
end

function F.new(lu, options)
    options = options or {}
    local ns = F.modules()
    local db, root
    if options.counts then
        db = R.dbWith(ns, { moxie = { id = 3261, quantity = 601 } })
        root = db
    else
        db, root = ns.Storage.New()
        local identity = {
            skillLineID = 2913,
            parentID = 773,
            profession = 13,
            expansionID = 11,
            name = "Inscription",
            expansionName = "Midnight",
        }
        for n = 1, options.count or 8 do
            local observations = {
                moxie = ns.Core.Observation("observed", { id = 3261, quantity = 601 }, 10, "fixture"),
            }
            if n == 1 then
                observations.concentration = ns.Core.Observation("observed", {
                    id = 50001,
                    quantity = 400,
                    maxQuantity = 1000,
                    rechargingCycleDurationMS = 1000,
                    rechargingAmountPerCycle = 1,
                }, 10, "fixture")
            end
            assert(ns.Storage.Apply(db, {
                guid = n == 1 and "Player-Fixture-A" or string.format("Player-Interaction-%03d", n),
                name = string.format("Interaction %03d", n),
                realm = "Synthetic",
            }, identity, observations, 10, "fixture-build"))
        end
    end
    local ui, env, collector = R.direct(ns, lu.assertEquals, db, options.counts)
    env.CraftArmyDB = root
    local guard = accounting(env, lu)
    if options.toggle ~= false then
        ui:Toggle()
        F.pump(ui)
    end
    return { ns = ns, ui = ui, env = env, collector = collector, root = root, accounting = guard }
end

function F.saved(lu, f, display)
    local fresh, rows = f.collector.fresh, f.ui.rows
    local verify = F.frozen(lu, display and { f.root, fresh, rows } or f.root)
    return function()
        lu.assertIs(f.env.CraftArmyDB, f.root, "saved root binding")
        if display then
            lu.assertTrue(rawequal(f.collector.fresh, fresh), "live fresh binding")
            lu.assertTrue(rawequal(f.ui.rows, rows), "live rows binding")
        end
        verify()
    end
end

return F
