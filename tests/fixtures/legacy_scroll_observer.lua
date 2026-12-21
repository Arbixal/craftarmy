-- The narrowly approved L01-L04 host-only exception. Never wrap Render.
local Observer = {}
local types = {
    productionRender = "function",
    sameOptions = "function",
    flatEqual = "function",
    readyScroll = "optional",
    setterLedger = "optional",
    writeEpoch = "number",
}

local function resolve(read)
    local slots, values, terminated = {}, {}, false
    for index = 1, 100 do
        local name, value = read(index)
        if not name then
            terminated = true
            break
        end
        local expected = types[name]
        if expected then
            assert(not slots[name], "duplicate direct Render witness: " .. name)
            assert(
                type(value) == expected or (expected == "optional" and (value == nil or type(value) == "table")),
                "wrong direct Render witness type: " .. name
            )
            if expected == "function" then
                assert(debug.getinfo(value, "S").what == "Lua", "non-Lua direct Render witness: " .. name)
            end
            slots[name], values[name] = index, value
        end
    end
    assert(terminated, "unterminated direct Render witnesses")
    for name in pairs(types) do
        assert(slots[name], "missing direct Render witness: " .. name)
    end
    assert(
        values.sameOptions ~= values.flatEqual
            and values.sameOptions ~= values.productionRender
            and values.flatEqual ~= values.productionRender,
        "aliased direct Render function witnesses"
    )
    return slots, values
end

-- Synthetic shape validation only: no caller-provided production closure or reader.
function Observer.ValidateSyntheticWitnesses(slots)
    resolve(function(index)
        local slot = slots[index]
        if slot then
            return slot[1], slot[2]
        end
    end)
    return true
end

local function integer(value, ceiling)
    return type(value) == "number" and value >= 0 and value % 1 == 0 and value <= ceiling
end

local function ledgerShape(ledger, epoch)
    if ledger == nil then
        return false
    end
    assert(type(ledger) == "table", "ledger container")
    assert(getmetatable(ledger) == nil, "ledger plain container")
    assert(rawget(ledger, "epoch") == epoch, "ledger epoch")
    assert(rawget(ledger, "valid") == true, "ledger valid")
    assert(rawget(ledger, "seen") == nil, "ledger seen")
    assert(integer(rawget(ledger, "entries"), 4096), "ledger entries bound")
    assert(integer(rawget(ledger, "widgets"), 2048), "ledger widgets bound")
    local settings = rawget(ledger, "settings")
    assert(type(settings) == "table", "ledger settings container")
    assert(getmetatable(settings) == nil, "ledger plain settings container")
    local widgets, entries = 0, 0
    for _, values in next, settings do
        widgets = widgets + 1
        assert(widgets <= 2048, "ledger 2049th widget")
        assert(type(values) == "table", "ledger widget container")
        assert(getmetatable(values) == nil, "ledger plain widget container")
        for _, entry in next, values do
            entries = entries + 1
            assert(entries <= 4096, "ledger 4097th entry")
            assert(type(entry) == "table", "ledger entry container")
            assert(getmetatable(entry) == nil, "ledger plain entry container")
            assert(type(rawget(entry, "fn")) == "function", "ledger setter function")
            assert(integer(rawget(entry, "n"), 4), "ledger setter arity")
        end
    end
    assert(rawget(ledger, "widgets") == widgets, "ledger widget accounting")
    assert(rawget(ledger, "entries") == entries, "ledger entry accounting")
    return true
end

function Observer.ValidateSyntheticLedger(ledger, epoch)
    return ledgerShape(ledger, epoch)
end

local function hookWindow(hook, body)
    local previous, mask, count = debug.gethook()
    assert(previous == nil, "existing profiling hook")
    local ok, why, replaced
    -- Everything needed for cleanup exists before installation.
    debug.sethook(hook, "c", 0)
    ok, why = xpcall(body, debug.traceback)
    local current, currentMask, currentCount = debug.gethook()
    replaced = current ~= hook or currentMask ~= "c" or currentCount ~= 0
    debug.sethook(previous, mask, count)
    if not ok then
        error(why, 0)
    end
    assert(not replaced, "unexpected profiling hook replacement")
end

local function scope(body)
    local previous, mask, count = debug.gethook()
    assert(previous == nil, "existing profiling hook")
    local ok, why = xpcall(body, debug.traceback)
    local current, currentMask, currentCount = debug.gethook()
    debug.sethook(previous, mask, count)
    if not ok then
        error(why, 0)
    end
    assert(
        current == previous and currentMask == mask and currentCount == count,
        "unexpected profiling hook replacement during setup"
    )
end

function Observer.Capture(fixture)
    local ui, env, collector, ns = fixture.ui, fixture.env, fixture.collector, fixture.ns
    local render = ui.Render
    assert(type(render) == "function", "original Render")
    local function read(index)
        return debug.getupvalue(render, index)
    end
    local indices, initial = resolve(read)
    assert(initial.productionRender == render, "original production Render identity")
    local function witnesses()
        assert(ui.Render == render, "original Render identity changed")
        local slots, values = resolve(read)
        for name, index in pairs(indices) do
            assert(slots[name] == index, "direct Render index changed: " .. name)
            local actualName = read(index)
            assert(actualName == name, "direct Render name changed: " .. name)
        end
        assert(values.productionRender == render, "production Render identity changed")
        assert(
            values.sameOptions == initial.sameOptions and values.flatEqual == initial.flatEqual,
            "scan identity changed"
        )
        return values
    end
    local Factory = assert(loadfile("tests/fixtures/legacy_scroll.lua"))()
    local work = {
        Render = render,
        Estimate = ns.ViewModel.ConcentrationEstimate,
        Check = ns.Storage.Check,
        Token = ns.Storage.Token,
        Active = ns.Storage.Active,
        Read = ns.Storage.Read,
        Copy = ns.Core.Copy,
        Sort = table.sort,
        Create = env.CreateFrame,
    }
    local builds = { ns.Storage.NewIterator, ns.ViewModel.NewBuildJob, ns.ViewModel.Build, ns.ViewModel.Row }
    local O = {}
    function O.Work(body, setup)
        local stats = {
            Render = 0,
            Check = 0,
            Token = 0,
            Active = 0,
            Read = 0,
            Copy = 0,
            Heavy = 0,
            Clock = 0,
            Estimate = 0,
            Build = 0,
            Sort = 0,
            Create = 0,
            widget = 0,
        }
        scope(function()
            Factory.Restoring(function(replace)
                assert(debug.gethook() == nil, "existing profiling hook")
                if setup then
                    setup(replace)
                end
                witnesses()
                local identities = {}
                local function add(fn, category)
                    if type(fn) == "function" then
                        assert(not identities[fn] or identities[fn] == category, "ambiguous counter category")
                        identities[fn] = category
                    end
                end
                for category, fn in pairs(work) do
                    add(fn, category)
                end
                add(collector.Now, "Clock")
                for _, fn in ipairs(builds) do
                    add(fn, "Build")
                end
                -- Exactly the original registry scope, not widget descendants.
                for _, widget in ipairs(env.fixtureWidgets or {}) do
                    for _, fn in pairs(widget) do
                        add(fn, "widget")
                    end
                end
                for _, fn in pairs(getmetatable(env.UIParent).__index) do
                    add(fn, "widget")
                end
                local function hook(event)
                    if event ~= "call" then
                        return
                    end
                    local category = identities[debug.getinfo(2, "f").func]
                    if category then
                        stats[category] = stats[category] + 1
                        if category == "Copy" then
                            local _, argument = debug.getlocal(2, 1)
                            if argument ~= ui.options then
                                stats.Heavy = stats.Heavy + 1
                            end
                        end
                    end
                end
                hookWindow(hook, function()
                    body(replace)
                end)
            end)
        end)
        return stats
    end
    function O.Audit(body, setup)
        local clock, tokens, finals, premature = false, 0, 0, false
        scope(function()
            Factory.Restoring(function(replace)
                assert(debug.gethook() == nil, "existing profiling hook")
                if setup then
                    setup(replace)
                end
                local values = witnesses()
                local now = collector.Now
                local function hook(event)
                    if event ~= "call" then
                        return
                    end
                    local fn = debug.getinfo(2, "f").func
                    if fn == now then
                        clock = true
                    elseif fn == work.Token then
                        tokens = tokens + 1
                    elseif clock and (fn == work.Check or fn == values.sameOptions or fn == values.flatEqual) then
                        premature = premature or tokens < 24
                        finals = finals + 1
                    end
                end
                hookWindow(hook, function()
                    body(replace)
                end)
            end)
        end)
        assert(clock, "audit clock reached")
        assert(tokens == 24, "audit exactly 24 Tokens")
        assert(not premature, "audit scan before 24 Tokens")
        assert(finals >= 3, "audit final certifications")
        return { tokens = tokens, finals = finals }
    end
    function O.LedgerIdentity()
        local values = witnesses()
        return values.setterLedger, values.writeEpoch
    end
    function O.AssertLedger()
        local values = witnesses()
        return ledgerShape(values.setterLedger, values.writeEpoch)
    end
    function O.AssertDirtyLedger(expected)
        local values = witnesses()
        assert(expected ~= nil and values.setterLedger == expected, "successor ledger identity")
        assert(type(expected) == "table" and getmetatable(expected) == nil, "successor plain ledger")
        local epoch = rawget(expected, "epoch")
        assert(type(epoch) == "number", "successor ledger epoch type")
        assert(epoch ~= values.writeEpoch, "old continuation dirties physical reuse")
        return true
    end
    -- Sole private fault. Cleanup retains the exact entry, even if its scope retires.
    function O.WithEvidenceFault(body, callback)
        local reached, captured, oldGeneration = false, nil, nil
        local ok, why = xpcall(function()
            Factory.Restoring(function(replace)
                local painted = false
                replace(ui.rowRange, "hook", function(_, key)
                    if key == "SetText" then
                        painted = true
                    end
                end)
                local token = ns.Storage.Token
                replace(ns.Storage, "Token", function(...)
                    local result = token(...)
                    if painted and not reached then
                        local values = witnesses()
                        local ready = values.readyScroll
                        assert(type(ready) == "table", "evidence ready scope")
                        local evidence = rawget(ready, "evidence")
                        local row = ui.rows[4]
                        assert(type(evidence) == "table" and type(row) == "table", "evidence destination")
                        assert(ui.offset == 3 and ui.widgets[1].row == row, "evidence painted destination")
                        local entry = rawget(evidence, row)
                        assert(type(entry) == "table", "evidence entry")
                        local generation = rawget(entry, "generation")
                        assert(type(generation) == "number" and generation ~= 999, "evidence generation")
                        captured, oldGeneration = entry, generation
                        reached = true
                        replace(entry, "generation", 999)
                        if callback then
                            callback()
                        end
                    end
                    return result
                end)
                body()
            end)
        end, debug.traceback)
        assert(not captured or rawget(captured, "generation") == oldGeneration, "exact captured evidence restored")
        assert(reached, "evidence fault boundary not reached")
        if not ok then
            error(why, 0)
        end
        return true
    end
    return O
end

return Observer
