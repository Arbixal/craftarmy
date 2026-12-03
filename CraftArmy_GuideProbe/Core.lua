-- Development-only, session-only probe. Never a production dependency.
local _, NS = ...
local C = {}
NS.Core = C

function C.Finite(v)
    return type(v) == "number" and v == v and v > -math.huge and v < math.huge
end

function C.Integer(v, minimum, maximum)
    return C.Finite(v) and v % 1 == 0 and v >= (minimum or 0) and v <= (maximum or 2147483647)
end

function C.Token(v)
    return type(v) == "string" and #v > 0 and #v <= 128 and v:match("^[%w_.%-]+$") ~= nil
end

-- Only used on our own projected, budget-checked model, never on native objects.
function C.Copy(v)
    if type(v) ~= "table" then
        return v
    end
    local out = {}
    for k, value in pairs(v) do
        out[k] = C.Copy(value)
    end
    return out
end

local function quote(v)
    return '"'
        .. v:gsub('[%z\1-\31\\"]', function(ch)
            if ch == '"' then
                return '\\"'
            end
            if ch == "\\" then
                return "\\\\"
            end
            return string.format("\\u%04x", string.byte(ch))
        end)
        .. '"'
end

-- Deterministic JSON object encoding (array ordinals are numeric object keys).
-- step claims one encoded-node checkpoint, not an arbitrary native callback.
-- The byte/field reserve leaves room for the bounded latest-attempt envelope at
-- export time: root + five attempt fields + phase + work container + four counters.
function C.Encode(model, step)
    local parts, bytes, fields, seen = {}, 0, 0, {}
    local function put(text)
        bytes = bytes + #text
        if bytes > 64512 then
            error("byte_budget", 0)
        end
        parts[#parts + 1] = text
    end
    local function visit(v, depth)
        step()
        if depth > 8 then
            error("depth_budget", 0)
        end
        local t = type(v)
        if t == "boolean" then
            put(v and "true" or "false")
        elseif t == "number" then
            if not C.Finite(v) then
                error("invalid_model", 0)
            end
            put(string.format("%.17g", v))
        elseif t == "string" then
            if #v > 1024 then
                error("string_budget", 0)
            end
            put(quote(v))
        elseif t == "table" then
            if getmetatable(v) ~= nil or seen[v] then
                error("invalid_model", 0)
            end
            seen[v] = true
            local keys = {}
            for k in pairs(v) do
                if type(k) ~= "string" and not C.Integer(k, 1) then
                    error("invalid_model", 0)
                end
                keys[#keys + 1] = k
                fields = fields + 1
                if #keys > 128 then
                    error("table_budget", 0)
                end
                if fields > 500 then
                    error("field_budget", 0)
                end
            end
            table.sort(keys, function(a, b)
                if type(a) == type(b) then
                    return a < b
                end
                return type(a) < type(b)
            end)
            put("{")
            for i, k in ipairs(keys) do
                if i > 1 then
                    put(",")
                end
                local key = tostring(k)
                if #key > 1024 then
                    error("string_budget", 0)
                end
                put(quote(key))
                put(":")
                visit(v[k], depth + 1)
            end
            put("}")
            seen[v] = nil
        else
            error("invalid_model", 0)
        end
    end
    visit(model, 1)
    return table.concat(parts), fields
end

-- All reason strings are fixed program tokens; raw native errors never reach here.
C.Reasons = {}
for token in
    (
        "cancelled replaced closed combat invalidated unsafe_context identity_drift source_drift "
        .. "unavailable api_error secret invalid_primitive invalid_structure variant_mismatch membership "
        .. "clock_unavailable clock_invalid clock_backward timing_budget unit_budget field_budget "
        .. "byte_budget table_budget depth_budget string_budget orders_truncated "
        .. "fixture_failure invalid_model internal_error"
    ):gmatch("%S+")
do
    C.Reasons[token] = true
end

function C.Reason(v)
    return type(v) == "string" and C.Reasons[v] and v or "internal_error"
end
