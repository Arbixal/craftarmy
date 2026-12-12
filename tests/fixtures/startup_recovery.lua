-- Host-only lazy factories. No addon load, registration, UI or scan at support import.
local F, chunks = {}, {}

local function namespace()
    local ns = {}
    for _, name in ipairs({ "Core", "Storage", "Data", "ViewModel", "Dashboard" }) do
        if not chunks[name] then
            chunks[name] = assert(loadfile("CraftArmy/" .. name .. ".lua"))
        end
        chunks[name]("CraftArmy", ns)
    end
    return ns
end

function F.Copy(values)
    local result = {}
    for k, v in pairs(values) do
        result[k] = v
    end
    return result
end

function F.Options(c, values)
    c.q.values = F.Copy(values)
    c.q.options = F.Copy(values)
    c.q.contextOptions = F.Copy(values)
    c.q.context.options = c.q.contextOptions
end

function F.Case()
    local ns = namespace()
    local s = {
        owner = true,
        sourceRevision = 17,
        clock = 200,
        shown = true,
        blocked = false,
        flatOptions = true,
        flatContext = true,
        matches = true,
        calls = {},
        events = {},
        args = {},
        actions = {},
    }
    local q = { db = {}, sourceRevision = 17, frame = {}, context = {} }
    local c = { ns = ns, s = s, q = q, callbacks = {}, collector = {} }
    F.Options(c, { family = "all", descending = false, guid = "unit-guid" })
    local function boundary(name, ...)
        s.calls[name] = (s.calls[name] or 0) + 1
        s.events[#s.events + 1] = name
        s.args[name] = { n = select("#", ...), ... }
        if s.actions[name] then
            s.actions[name](c)
        end
    end
    c.callbacks.ownerCurrent = function()
        local value = s.owner
        boundary("owner")
        return value and s.owner
    end
    q.revisionReader = function(db)
        local value = s.sourceRevision
        boundary("revision", db)
        return value
    end
    c.callbacks.flatEqual = function(options, values)
        local which = options == q.options and "flat-options" or "flat-context"
        local value
        if which == "flat-options" then
            value = s.flatOptions
        else
            value = s.flatContext
        end
        -- Independent ordinary map comparator, not the admission policy's raw/type/limit guards.
        if type(options) == "table" and type(values) == "table" then
            for k, v in pairs(options) do
                if values[k] ~= v then
                    value = false
                end
            end
            for k, v in pairs(values) do
                if options[k] ~= v then
                    value = false
                end
            end
        else
            value = false
        end
        boundary(which, options, values)
        return value
    end
    c.callbacks.matches = function(context)
        local value = s.matches
        boundary("matches", context)
        return value
    end
    q.frame.IsShown = function(frame)
        local value = s.shown
        boundary("shown", frame)
        return value
    end
    c.callbacks.combat = function()
        local value = s.blocked
        boundary("combat")
        return value
    end
    c.collector.Now = function(collector)
        local value = s.clock
        boundary("clock", collector)
        return value
    end
    local integer = ns.Core.Integer
    ns.Core.Integer = function(...)
        local value = integer(...)
        boundary("integer", ...)
        return value
    end
    function c.Reset()
        s.calls, s.events, s.args = {}, {}, {}
    end
    function c.Admit()
        return ns.Dashboard.AdmitStartupRecovery(
            q,
            c.callbacks.ownerCurrent,
            c.callbacks.flatEqual,
            c.callbacks.matches,
            c.callbacks.combat,
            c.collector
        )
    end
    return c
end

-- Exercise the SAME behavior assertion green, with a plain dependency fault, then restored.
-- Runtime/setup errors and a different assertion are never accepted as fault kills.
function F.Kill(lu, id, object, key, replacement, body, marker)
    body()
    local original = object[key]
    object[key] = replacement
    local ok, why = pcall(body)
    object[key] = original
    lu.assertIs(object[key], original, id .. " restored binding")
    lu.assertFalse(ok, id .. " fault survived")
    lu.assertEquals(type(why), "string", id .. " assertion error type")
    lu.assertNotNil(why:find(lu.FAILURE_PREFIX, 1, true), id .. " expected assertion, not runtime/setup error")
    lu.assertNotNil(why:find(marker, 1, true), id .. " intended behavior assertion: " .. marker)
    body()
    print("EXPECTED RED " .. id .. "; assertion=" .. marker .. "; restored GREEN")
end

return F
