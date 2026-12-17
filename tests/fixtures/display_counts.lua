-- Public-boundary attempts and observed output, not private validation/audit counts.
return function(ns, body)
    local s = {
        directory = 0,
        displayDirectories = 0,
        strictDirectories = 0,
        requests = 0,
        steps = 0,
        expanded = 0,
        Row = 0,
        Active = 0,
        Read = 0,
        records = 0,
        catalogues = 0,
    }
    local restore, seen = {}, {}
    local function pack(...)
        return { n = select("#", ...), ... }
    end
    local function wrap(t, key, make)
        seen[t] = seen[t] or {}
        if seen[t][key] then
            return
        end
        local old = t[key]
        assert(type(old) == "function", "display counts: missing " .. key)
        seen[t][key] = true
        restore[#restore + 1] = function()
            t[key] = old
        end
        t[key] = make(old)
    end
    local function instrument(it, display)
        if type(it) ~= "table" then
            return
        end
        wrap(it, "Step", function(old)
            return function(...)
                s.steps = s.steps + 1
                local self = ...
                local work = type(self) == "table" and self.work
                local records = display and work and work.records or 0
                local catalogues = display and work and work.catalogues or 0
                local result = pack(old(...))
                work = type(self) == "table" and self.work
                if display then
                    s.records = s.records + ((work and work.records or 0) - records)
                    s.catalogues = s.catalogues + ((work and work.catalogues or 0) - catalogues)
                end
                if type(self) == "table" and (display and self.record or not display and self.item) then
                    s.expanded = s.expanded + 1
                end
                return unpack(result, 1, result.n)
            end
        end)
        if display and it.RequestRecord then
            wrap(it, "RequestRecord", function(old)
                return function(...)
                    s.requests = s.requests + 1
                    return old(...)
                end
            end)
        end
    end
    -- Setup belongs inside the same protected scope as body/delegated failures.
    local ok, why = pcall(function()
        for _, key in ipairs({ "NewIterator", "NewDisplayIterator" }) do
            if ns.Storage[key] then
                local display = key == "NewDisplayIterator"
                wrap(ns.Storage, key, function(old)
                    return function(...)
                        s.directory = s.directory + 1
                        local counter = display and "displayDirectories" or "strictDirectories"
                        s[counter] = s[counter] + 1
                        local result = pack(old(...))
                        instrument(result[1], display)
                        return unpack(result, 1, result.n)
                    end
                end)
            end
        end
        for _, key in ipairs({ "Row", "Active", "Read" }) do
            wrap(key == "Row" and ns.ViewModel or ns.Storage, key, function(old)
                return function(...)
                    s[key] = s[key] + 1
                    return old(...)
                end
            end)
        end
        body(s)
    end)
    for index = #restore, 1, -1 do
        restore[index]()
    end
    if not ok then
        error(why, 0)
    end
    return s
end
