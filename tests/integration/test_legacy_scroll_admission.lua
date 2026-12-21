local lu = ...
local Factory = assert(loadfile("tests/fixtures/legacy_scroll.lua"))()
local Observer = assert(loadfile("tests/fixtures/legacy_scroll_observer.lua"))()
local eq = lu.assertIs
local function check(value, message)
    lu.assertTrue(not not value, message)
end
local F = Factory.Bind({ eq = eq, check = check })
local T = {}

local function intendedFailure(body, marker)
    local ok, why = pcall(body)
    eq(ok, false, "ordinary admission oracle rejects fault")
    check(tostring(why):find(marker, 1, true), tostring(why))
end

-- Verify raw absent/inherited slots and the complete hook tuple even on oracle RED.
local function restored(f, body)
    local slots = {
        { f.ui, "Render" },
        { f.ui, "Retain" },
        { f.ui, "DropCompleted" },
        { f.ui.rowRange, "hook" },
        { f.ns.Storage, "Check" },
        { f.ns.Storage, "Token" },
        { f.ns.Storage, "Active" },
        { f.collector, "Now" },
        { f.collector, "serial" },
        { f.collector, "revision" },
        { f.collector, "fresh" },
        { f.ui, "options" },
        { f.ui.options, "character" },
        { f.ui.completed, "context" },
        { f.root, "characters" },
    }
    for _, slot in ipairs(slots) do
        slot.value = rawget(slot[1], slot[2])
    end
    local hook, mask, count = debug.gethook()
    local ok, why = xpcall(body, debug.traceback)
    for _, slot in ipairs(slots) do
        eq(rawget(slot[1], slot[2]), slot.value, "exact raw admission slot restored: " .. slot[2])
    end
    local actualHook, actualMask, actualCount = debug.gethook()
    eq(actualHook, hook, "admission hook restored")
    eq(actualMask, mask, "admission hook mask restored")
    eq(actualCount, count, "admission hook count restored")
    if not ok then
        error(why, 0)
    end
end

local function recover(f)
    f.ui:Refresh()
    f.settle()
    check(f.ui.completed and not f.ui.retained, "same-instance public recovery")
    f.ui:ScrollTo(0)
end

-- Assertions remain outside the protected production call. No Render measurement wrapper.
local function audit(f, clockFails, fault)
    f.ui:ScrollTo(0)
    local observer = Observer.Capture(f)
    local clockReached, faultReached, painted = false, false, false
    restored(f, function()
        local ok, why = pcall(function()
            observer.Audit(function()
                f.ui:ScrollTo(3)
            end, function(replace)
                local now, token, checking = f.collector.Now, f.ns.Storage.Token, f.ns.Storage.Check
                replace(f.ui.rowRange, "hook", function(_, key)
                    painted = painted or key == "SetText"
                end)
                replace(f.collector, "Now", function(...)
                    clockReached = true
                    if fault == "extraCheck" then
                        faultReached = true
                        checking(f.collector.db)
                    end
                    if clockFails then
                        error("L03 throwing clock")
                    end
                    return now(...)
                end)
                if fault == "visible" then
                    replace(f.ns.Storage, "Token", function(...)
                        local result = token(...)
                        if painted then
                            faultReached = true
                            return {}
                        end
                        return result
                    end)
                elseif fault == "final" then
                    replace(f.ns.Storage, "Check", function(...)
                        if painted then
                            faultReached = true
                            error("L03 public final certification failure")
                        end
                        return checking(...)
                    end)
                end
            end)
        end)
        check(clockReached, "audit clock callback reached outside production protection")
        if fault then
            check(faultReached, "audit fault callback reached outside production protection")
        end
        if not ok then
            error(why, 0)
        end
        check(not f.ui.retained, "audited paint not retained")
    end)
end

local function wrappedStrict(f, newPermit)
    f.ui:ScrollTo(0)
    local production, checks, reached = f.ui.Render, 0, false
    restored(f, function()
        Factory.Restoring(function(replace)
            replace(f.ui, "Render", function(self)
                reached = true
                self.Render = production
                if newPermit then
                    -- Public faulty dispatch substitutes a fresh cheap scroll for
                    -- the strict delegate. This is not a private permit mutation.
                    return self:ScrollTo(6)
                end
                return production(self)
            end)
            local checking = f.ns.Storage.Check
            replace(f.ns.Storage, "Check", function(...)
                checks = checks + 1
                return checking(...)
            end)
            f.ui:ScrollTo(3)
            eq(f.ui.Render, production, "wrapper restored original before delegation")
        end)
        check(reached, "strict wrapper dispatch reached")
        check(checks > 700, "actual wrapped dispatch stays strict")
        check(not f.ui.retained, "strict wrapper not retained")
    end)
end

local function nestedStrict(f, newPermit)
    f.ui:ScrollTo(0)
    local active, reached, result = 0, false, nil
    restored(f, function()
        Factory.Restoring(function(replace)
            local original = f.ns.Storage.Active
            replace(f.ns.Storage, "Active", function(...)
                active = active + 1
                return original(...)
            end)
            replace(f.ui.rowRange, "hook", function(_, key)
                if key == "SetText" and not reached then
                    reached = true
                    if newPermit then
                        f.ui:ScrollTo(9)
                        result = true
                    else
                        result = f.ui:Render()
                    end
                end
            end)
            f.ui:ScrollTo(6)
        end)
        check(reached, "nested direct callback reached outside production protection")
        check(result, "nested direct Render completed")
        eq(active, 12, "nested direct receives no outer permit")
        check(not f.ui.retained, "nested strict not retained")
    end)
end

local driftModes = {
    "serial",
    "revision",
    "fresh",
    "options",
    "options-ref",
    "context",
    "root",
    "store",
    "token",
    "evidence",
    "clockless",
}

-- Original domain worker: first delegated postpaint Token return, not an
-- earlier paint callback. Public faults only, except the observer's one evidence fault.
local function drift(f, mode, suppressRetirement)
    local ui, c, ns = f.ui, f.collector, f.ns
    local observer = Observer.Capture(f)
    local painted, reached, boundary, applied, distinct, clockReached = false, false, false, nil, nil, false
    local optionsBefore, optionsAfter, storeBefore, storeAfter
    restored(f, function()
        Factory.Restoring(function(replace)
            if suppressRetirement then
                -- Unsafe-acceptance sensitivity via public failure-policy facades.
                -- The original Render and all its guards still execute unchanged.
                replace(ui, "Retain", function() end)
                replace(ui, "DropCompleted", function() end)
            end
            if mode == "clockless" then
                replace(c, "Now", function()
                    clockReached = true
                    error("L03 clockless drift")
                end)
            end
            if mode == "evidence" then
                observer.WithEvidenceFault(function()
                    ui:ScrollTo(3)
                end, function()
                    reached, boundary = true, true
                end)
            else
                replace(ui.rowRange, "hook", function(_, key)
                    painted = painted or key == "SetText"
                end)
                local token = ns.Storage.Token
                replace(ns.Storage, "Token", function(db, guid, id)
                    local result = token(db, guid, id)
                    if painted and not reached then
                        reached = true
                        local row = ui.rows[4]
                        boundary = ui.offset == 3
                            and ui.widgets[1].row == row
                            and db == c.db
                            and guid == row.guid
                            and id == row.id
                        if mode == "serial" or mode == "revision" then
                            replace(c, mode, c[mode] + 1)
                        elseif mode == "fresh" then
                            replace(c, "fresh", {})
                        elseif mode == "options" or mode == "clockless" then
                            replace(ui.options, "character", "no-match")
                        elseif mode == "options-ref" then
                            local copy = assert(ns.Core.Copy(ui.options))
                            optionsBefore, optionsAfter = ui.options, copy
                            distinct = copy ~= ui.options
                            replace(ui, "options", copy)
                        elseif mode == "context" then
                            replace(ui.completed, "context", { db = c.db })
                        elseif mode == "root" then
                            replace(f.root, "characters", {})
                        elseif mode == "store" then
                            storeBefore = ns.Storage.Revision(c.db)
                            applied = ns.Storage.Apply(
                                c.db,
                                { guid = "new-source", name = "Fixture", realm = "Fixture", classToken = "MAGE" },
                                { skillLineID = 2913, parentID = 773, profession = 13, expansionID = 11 },
                                {
                                    skill = ns.Core.Observation(
                                        "observed",
                                        { skillLevel = 80, maxSkillLevel = 100, skillModifier = 5 },
                                        100,
                                        "fixture"
                                    ),
                                },
                                100,
                                "fixture"
                            )
                            storeAfter = ns.Storage.Revision(c.db)
                        elseif mode == "token" then
                            -- Public facade result mismatch, never a private token mutation.
                            return {}
                        end
                    end
                    return result
                end)
                ui:ScrollTo(3)
            end
        end)
        check(reached, "final drift callback reached: " .. mode)
        check(boundary, "first delegated destination Token return: " .. mode)
        if mode == "store" then
            check(applied, "public source insertion succeeded")
            eq(storeAfter, storeBefore + 1, "store revision drift independent of collector revision")
        elseif mode == "options-ref" then
            check(distinct, "equal options value with distinct reference")
            F.Equivalent(optionsBefore, optionsAfter, "options identity drift preserves complete value")
        elseif mode == "clockless" then
            check(clockReached, "throwing clock reached before final drift")
        end
        eq(observer.LedgerIdentity(), nil, "no reusable failed boundary: " .. mode)
        check(ui.retained or not ui.completed, "failed boundary retires view: " .. mode)
    end)
end

local function entryMismatch(f, mode)
    local ui, c = f.ui, f.collector
    Factory.Restoring(function(replace)
        if mode == "serial" then
            replace(c, "serial", c.serial + 1)
        elseif mode == "options" then
            replace(ui.options, "character", "none")
        else
            replace(f.root, "characters", {})
        end
        F.Wheel(ui)
        F.Frame(ui)
        eq(ui.offset, 0, "entry mismatch prevents destination movement: " .. mode)
    end)
end

for _, path in ipairs({ "legacy", "fallback" }) do
    for _, clockFails in ipairs({ false, true }) do
        T["testFinalAudit_" .. path .. (clockFails and "_throwing" or "_returning")] = function()
            local f = F.New(48, path)
            audit(f, clockFails)
            intendedFailure(function()
                audit(f, clockFails, "extraCheck")
            end, "audit scan before 24 Tokens")
            audit(f, clockFails)
        end
    end
    T["testSkippedVisibleAndFinalAuditSensitivity_" .. path] = function()
        local f = F.New(48, path)
        for _, fault in ipairs({ "visible", "final" }) do
            audit(f, false)
            intendedFailure(function()
                audit(f, false, fault)
            end, fault == "visible" and "audit exactly 24 Tokens" or "audit final certifications")
            recover(f)
            audit(f, false)
        end
    end
    T["testWrappedDispatchStrictPermission_" .. path] = function()
        local f = F.New(48, path)
        wrappedStrict(f, false)
        intendedFailure(function()
            wrappedStrict(f, true)
        end, "actual wrapped dispatch stays strict")
        wrappedStrict(f, false)
    end
    T["testNestedDirectStrictPermission_" .. path] = function()
        local f = F.New(48, path)
        nestedStrict(f, false)
        intendedFailure(function()
            nestedStrict(f, true)
        end, "nested direct receives no outer permit")
        nestedStrict(f, false)
    end
    for _, mode in ipairs(driftModes) do
        T["testFinalDrift_" .. path .. "_" .. mode:gsub("-", "_")] = function()
            local f = F.New(48, path)
            drift(f, mode, false)
            recover(f)
            intendedFailure(function()
                drift(f, mode, true)
            end, "failed boundary retires view: " .. mode)
            recover(f)
            drift(f, mode, false)
        end
    end
    for _, mode in ipairs({ "serial", "options", "root" }) do
        T["testEntryMismatch_" .. path .. "_" .. mode] = function()
            entryMismatch(F.New(48, path), mode)
        end
    end
end

return { TestLegacyScrollAdmission = T }
