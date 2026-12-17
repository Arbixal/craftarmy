-- Host-only factories; importing this support does not load addon code.
local F = {}
local chunks = {}

function F.IEEE(n)
    return n == n and n > -math.huge and n < math.huge
end

function F.Isolated()
    local counters = { pcalls = 0, args = {} }
    local env = setmetatable({}, {
        __index = function(_, key)
            if key ~= "math" then
                return _G[key]
            end
        end,
    })
    local function reset()
        local library = {}
        for k, v in pairs(math) do
            library[k] = v
        end
        library.isfinite = nil
        env.math = library
        counters.pcalls, counters.args = 0, {}
    end
    env.pcall = function(...)
        counters.pcalls = counters.pcalls + 1
        return pcall(...)
    end
    reset()
    local ns = {}
    local chunk = assert(loadfile("CraftArmy/Core.lua"))
    setfenv(chunk, env)
    chunk("CraftArmy", ns)
    return ns.Core, env, counters, reset
end

function F.Install(env, counters, behavior)
    env.math.isfinite = function(n)
        counters.args[#counters.args + 1] = n
        return behavior(n, #counters.args)
    end
end

function F.Class(why)
    if why == nil then
        return nil
    end
    for _, name in ipairs({ "invalid/cyclic data", "invalid key", "data traversal limit" }) do
        if why:find(name, 1, true) then
            return name
        end
    end
    error("unexpected rejection class: " .. tostring(why))
end

function F.Equal(a, b)
    if type(a) ~= type(b) then
        return false
    end
    if type(a) == "number" and a ~= a and b ~= b then
        return true
    end
    if type(a) ~= "table" then
        return a == b
    end
    for k, v in pairs(a) do
        if not F.Equal(v, b[k]) then
            return false
        end
    end
    for k in pairs(b) do
        if a[k] == nil then
            return false
        end
    end
    return true
end

function F.Namespace(storage)
    local ns = {}
    for _, name in ipairs(storage and { "Core", "Storage" } or { "Core" }) do
        chunks[name] = chunks[name] or assert(loadfile("CraftArmy/" .. name .. ".lua"))
        chunks[name]("CraftArmy", ns)
    end
    return ns
end

function F.Fill(t, count)
    for i = 1, count do
        t[i] = 0
    end
    return t
end

-- Count occurrences, not distinct tables. An ancestor set rejects cycles without
-- collapsing aliases. This is a test oracle for payload size, not a data copier.
function F.Occurrences(root)
    local ancestors = {}
    local function count(v)
        if type(v) ~= "table" then
            return 1
        end
        assert(not ancestors[v], "cyclic fixture")
        ancestors[v] = true
        local n = 1
        for _, child in pairs(v) do
            n = n + count(child)
        end
        ancestors[v] = nil
        return n
    end
    return count(root)
end

-- NaN-safe, identity-aware assertions: never use Core.Copy to inspect inputs.
function F.Unchanged(lu, root)
    local records = {}
    local function visit(v)
        if type(v) ~= "table" or records[v] then
            return
        end
        local r = { meta = getmetatable(v), entries = {} }
        records[v] = r
        for k, x in pairs(v) do
            r.entries[k] = x
            visit(k)
            visit(x)
        end
    end
    visit(root)
    return function()
        for t, r in pairs(records) do
            lu.assertIs(getmetatable(t), r.meta)
            for k, v in pairs(r.entries) do
                if type(v) == "number" and v ~= v then
                    lu.assertTrue(type(t[k]) == "number" and t[k] ~= t[k])
                else
                    lu.assertIs(t[k], v)
                end
            end
            for k in pairs(t) do
                lu.assertNotNil(r.entries[k], "graph unchanged")
            end
        end
    end
end

function F.AliasBoundary()
    local shared = F.Fill({}, 12000)
    return { schema = 1, characters = {}, a = shared, b = shared, padding = F.Fill({}, 25994) }
end

function F.Character()
    return { guid = "Player-Fixture-A", name = "Fixture", realm = "Synthetic" }
end

function F.Identity()
    return {
        skillLineID = 2913,
        parentID = 773,
        profession = 13,
        expansionID = 11,
        name = "Inscription",
        expansionName = "Midnight",
    }
end

function F.Values()
    return {
        unspent = 0,
        skill = { skillLevel = 0, maxSkillLevel = 100, skillModifier = 0 },
        moxie = { id = 3261, quantity = 0 },
        tool = {
            slot = 20,
            role = "tool",
            exists = true,
            metadataReady = true,
            itemID = 90020,
            link = "item:90020:0:0",
            rarity = 3,
            rank = 5,
            stats = { ITEM_MOD_MULTICRAFT_SHORT = 0 },
            enchant = { status = "observed", present = false, id = 0 },
        },
        slots = { indices = { 20, 21, 22 }, complete = true },
        environment = { version = "fixture", locale = "fixture" },
    }
end

function F.DB(C, values)
    local db = C.Open(nil)
    local observations = {}
    for key, value in pairs(values or F.Values()) do
        observations[key] = C.Observation("observed", value, 10, "fixture")
    end
    local g = assert(C.Apply(db, F.Character(), F.Identity(), observations, 10, "fixture"))
    return db, g
end

function F.WithCopy(C, replacement, body)
    local original = C.Copy
    C.Copy = replacement
    local ok, why = pcall(body)
    C.Copy = original
    if not ok then
        error(why, 0)
    end
end

function F.CountCopies(C, body)
    local original, calls = C.Copy, {}
    F.WithCopy(C, function(value)
        calls[#calls + 1] = value
        return original(value)
    end, body)
    return calls
end

F.Statuses = { "observed", "empty", "not_applicable", "unknown", "unsupported", "error" }

function F.Gear(key, mode)
    if mode == "nil" then
        return nil
    end
    local slot, role = key == "slot33" and 33 or 20, key ~= "slot33" and key or nil
    if mode == "removed" then
        return { slot = slot, role = role, exists = false, metadataReady = false }
    end
    local v = F.Values().tool
    v.slot, v.role = slot, role
    if mode ~= "full" then
        v.stats, v.rarity, v.rank, v.metadataReady = nil, nil, nil, false
    end
    if mode == "changed ID" then
        v.itemID, v.link = 90021, "item:90021:0:0"
    elseif mode == "changed link" then
        v.link = "item:90020:1:0"
    elseif mode == "unidentified" then
        v.itemID, v.link = nil, nil
    end
    return v
end

-- Declarative expected records, never derived from a production merge.
function F.Last(status, value, at, build)
    return { status = status, value = value, observedAt = at, build = build, generation = 1 }
end

function F.Expected(status, last)
    return {
        attempt = { status = status, attemptedAt = 30, source = "fixture", reason = "pending" },
        last = last,
    }
end

function F.Success(status)
    return status == "observed" or status == "empty" or status == "not_applicable"
end

return F
