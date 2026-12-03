-- Development-only manual controller. No frames, reads, clocks, or prints at load.
local _, NS = ...
local C = NS.Core
local USAGE = "DEVELOPMENT ONLY /cagprobe: help | context | recipe <ID> | catalogue <1..8> | "
    .. "inventory <ID> [warband] | orders | status | cancel | export | selftest"

function NS.ParseCommand(text)
    if type(text) ~= "string" or #text > 128 or text:find("[^%w%s]") then
        return nil
    end
    -- Only ordinary space/tab separates tokens; control/newline input is not a command.
    if text:find("[%z\1-\8\10-\31\127]") then
        return nil
    end
    local args = {}
    for word in text:gmatch("%S+") do
        args[#args + 1] = word
        if #args > 3 then
            return nil
        end
    end
    local verb = args[1] or "help"
    if verb == "recipe" or verb == "inventory" or verb == "catalogue" then
        local token = args[2]
        if not token or not token:match("^[0-9]+$") or #token > 10 then
            return nil
        end
        local id = tonumber(token)
        if not C.Integer(id, 1, verb == "catalogue" and 8 or nil) then
            return nil
        end
        if (verb == "recipe" or verb == "catalogue") and #args ~= 2 then
            return nil
        end
        if verb == "inventory" and (#args > 3 or args[3] ~= nil and args[3] ~= "warband") then
            return nil
        end
        return { kind = verb, id = id, warband = args[3] == "warband" }
    end
    if #args > 1 then
        return nil
    end
    if
        verb == "help"
        or verb == "context"
        or verb == "orders"
        or verb == "status"
        or verb == "cancel"
        or verb == "export"
        or verb == "selftest"
    then
        return { kind = verb }
    end
    return nil
end

-- Payloads are deliberately ignored: events invalidate, never attribute or collect.
-- Exact literals corroborated by pinned generated docs; see validation guide.
local EVENTS = {
    PLAYER_IN_COMBAT_CHANGED = "combat",
    TRADE_SKILL_CLOSE = "profession",
    TRADE_SKILL_DATA_SOURCE_CHANGING = "profession",
    TRADE_SKILL_DATA_SOURCE_CHANGED = "profession",
    TRADE_SKILL_LIST_UPDATE = "profession",
    TRADE_SKILL_DETAILS_UPDATE = "profession",
    NEW_RECIPE_LEARNED = "profession",
    BAG_UPDATE = "inventory",
    BAG_UPDATE_DELAYED = "inventory",
    BANKFRAME_OPENED = "inventory",
    BANKFRAME_CLOSED = "inventory",
    BANK_TABS_CHANGED = "inventory",
    PLAYERBANKSLOTS_CHANGED = "inventory",
    PLAYER_ACCOUNT_BANK_TAB_SLOTS_CHANGED = "warband",
    CRAFTINGORDERS_CAN_REQUEST = "orders",
    CRAFTINGORDERS_HIDE_CRAFTER = "orders",
    CRAFTINGORDERS_CLAIMED_ORDER_ADDED = "orders",
    CRAFTINGORDERS_CLAIMED_ORDER_REMOVED = "orders",
    CRAFTINGORDERS_CLAIMED_ORDER_UPDATED = "orders",
    CRAFTINGORDERS_UPDATE_ORDER_COUNT = "orders",
    CRAFTINGORDERS_UPDATE_REWARDS = "orders",
    CRAFTINGORDERS_UNEXPECTED_ERROR = "orders",
}

function NS.NewController(env, suiteFactory)
    local capture = NS.NewCapture(env)
    local epoch, job, ui, building, closed = 0, nil, nil, false, true
    local last = { status = "idle", request = "none", units = 0 }
    local controller = {}
    local function owns(g)
        if epoch ~= g then
            error("replaced", 0)
        end
    end
    local function invoke(g, fn, ...)
        owns(g)
        if type(fn) ~= "function" then
            error("unavailable", 0)
        end
        local ok, a, b = pcall(fn, ...)
        owns(g)
        if not ok then
            error("api_error", 0)
        end
        return a, b
    end
    local function nonsecret(g, value)
        local result = invoke(g, rawget(env, "issecretvalue"), value)
        if type(result) ~= "boolean" or result ~= false then
            error("secret", 0)
        end
        return value
    end
    local function method(g, object, name, ...)
        owns(g)
        local ok, fn = pcall(function()
            return object[name]
        end)
        owns(g)
        if not ok then
            error("api_error", 0)
        end
        return invoke(g, fn, object, ...)
    end
    local function clock(g, work)
        local fn, scale = rawget(env, "debugprofilestop"), 1
        if type(fn) ~= "function" then
            fn, scale = rawget(env, "GetTimePreciseSec"), 1000
        end
        local value = nonsecret(g, invoke(g, fn))
        if not C.Finite(value) or value < 0 or not C.Finite(value * scale) then
            error("clock_invalid", 0)
        end
        value = value * scale
        if work.clock and value < work.clock then
            error("clock_backward", 0)
        end
        work.clock = value
        if work.start and value - work.start > 100 then
            error("timing_budget", 0)
        end
        return value
    end
    local function combat(g)
        if nonsecret(g, invoke(g, rawget(env, "InCombatLockdown"))) ~= false then
            error("combat", 0)
        end
    end
    local function status()
        local out = C.Copy(last)
        local saved = capture.Status()
        out.retained, out.lastObservedTime = saved.retained, saved.lastObservedTime
        if out.request == saved.request then
            -- Capture owns live work/retirement counters. In particular progress
            -- runs before publication, and preflight failure still has zero work.
            out.kind, out.units, out.phase, out.work = saved.kind, saved.units, saved.phase, C.Copy(saved.work)
        end
        return out
    end
    local function statusText()
        local s = status()
        local text = "DEVELOPMENT ONLY — " .. s.request .. ": " .. s.status .. "; units " .. s.units
        if s.reason then
            text = text .. "; " .. s.reason
        end
        if s.phase then
            text = text .. "; phase " .. s.phase
        end
        if s.work then
            local w = s.work
            text = text
                .. "; work api "
                .. w.apiReads
                .. ", project "
                .. w.projections
                .. ", list "
                .. w.listSteps
                .. ", encode "
                .. w.encodedNodes
        end
        if s.total then
            text = text .. "; fixtures " .. s.passed .. "/" .. s.total .. " (pure, not client evidence)"
        end
        if s.lastObservedTime then
            text = text .. "; last coherent observed time " .. s.lastObservedTime
        end
        return text
    end
    local function progress(g)
        if not ui or closed then
            return
        end
        method(g, ui.progress, "SetText", statusText())
    end
    local function display(g)
        if not ui or closed then
            return
        end
        ui.buffer = capture.Export()
        ui.setting = g
        method(g, ui.edit, "SetText", ui.buffer)
        owns(g)
        ui.setting = false
        progress(g)
    end
    -- Retirement detaches this owner's callbacks. Every native call can reenter;
    -- after replacement, old cleanup immediately stops touching shared frame state.
    local function detach(g)
        if not ui then
            return
        end
        method(g, ui.frame, "SetScript", "OnUpdate", nil)
        method(g, ui.frame, "SetScript", "OnEvent", nil)
        method(g, ui.frame, "UnregisterAllEvents")
    end
    local function stop(g, reason)
        owns(g)
        if job then
            capture.Cancel(reason)
            last.status, last.reason = "incomplete", C.Reason(reason)
            job = nil
        end
        detach(g)
    end
    local function fail(g, why)
        if epoch ~= g then
            return
        end
        local reason = C.Reason(why)
        capture.Cancel(reason)
        job = nil
        last.status, last.reason = "incomplete", reason
        -- Best effort only; a failing/reentrant host must not trigger recursive errors.
        pcall(function()
            detach(g)
            progress(g)
        end)
        pcall(function()
            invoke(g, rawget(env, "print"), "DEVELOPMENT ONLY probe incomplete: " .. reason)
        end)
    end
    local function close()
        epoch = epoch + 1
        local g = epoch
        closed = true
        local ok, why = pcall(function()
            stop(g, "closed")
            if ui then
                method(g, ui.frame, "Hide")
            end
        end)
        if not ok then
            fail(g, why)
        end
    end
    local function ensure(g)
        if ui then
            return
        end
        if building then
            error("unavailable", 0)
        end
        building = true
        local localUI = {}
        local ok, why = pcall(function()
            local create = rawget(env, "CreateFrame")
            localUI.frame = invoke(g, create, "Frame", nil, rawget(env, "UIParent"), "BackdropTemplate")
            method(g, localUI.frame, "Hide")
            method(g, localUI.frame, "SetSize", 720, 500)
            method(g, localUI.frame, "SetPoint", "CENTER")
            method(g, localUI.frame, "SetFrameStrata", "DIALOG")
            method(
                g,
                localUI.frame,
                "SetBackdrop",
                { bgFile = "Interface/Buttons/WHITE8X8", edgeFile = "Interface/Buttons/WHITE8X8", edgeSize = 1 }
            )
            method(g, localUI.frame, "SetBackdropColor", 0.06, 0.06, 0.06, 1)
            method(g, localUI.frame, "SetBackdropBorderColor", 0.4, 0.4, 0.4, 1)
            localUI.title = method(g, localUI.frame, "CreateFontString", nil, "OVERLAY", "GameFontNormalLarge")
            method(g, localUI.title, "SetPoint", "TOPLEFT", 16, -16)
            method(
                g,
                localUI.title,
                "SetText",
                "CraftArmy Guide Probe — DEVELOPMENT ONLY; excluded from production releases"
            )
            localUI.progress = method(g, localUI.frame, "CreateFontString", nil, "OVERLAY", "GameFontHighlightSmall")
            method(g, localUI.progress, "SetPoint", "TOPLEFT", 16, -48)
            method(g, localUI.progress, "SetWidth", 680)
            localUI.scroll = invoke(g, create, "ScrollFrame", nil, localUI.frame, "UIPanelScrollFrameTemplate")
            method(g, localUI.scroll, "SetPoint", "TOPLEFT", 16, -100)
            method(g, localUI.scroll, "SetPoint", "BOTTOMRIGHT", -36, 48)
            localUI.edit = invoke(g, create, "EditBox", nil, localUI.scroll)
            method(g, localUI.edit, "SetMultiLine", true)
            method(g, localUI.edit, "SetAutoFocus", false)
            method(g, localUI.edit, "SetFontObject", "ChatFontNormal")
            method(g, localUI.edit, "SetWidth", 650)
            method(g, localUI.edit, "SetMaxLetters", 65536)
            method(g, localUI.scroll, "SetScrollChild", localUI.edit)
            localUI.buffer = ""
            localUI.close = invoke(g, create, "Button", nil, localUI.frame, "UIPanelButtonTemplate")
            method(g, localUI.close, "SetPoint", "BOTTOMRIGHT", -16, 12)
            method(g, localUI.close, "SetSize", 80, 24)
            method(g, localUI.close, "SetText", "Close")
            method(g, localUI.close, "SetScript", "OnClick", close)
            method(g, localUI.edit, "SetScript", "OnEscapePressed", close)
            method(g, localUI.frame, "EnableKeyboard", true)
            method(g, localUI.frame, "SetPropagateKeyboardInput", true)
            method(g, localUI.frame, "SetScript", "OnKeyDown", function(_, key)
                local current = epoch
                local safe, reason = pcall(function()
                    nonsecret(current, key)
                    method(current, localUI.frame, "SetPropagateKeyboardInput", key ~= "ESCAPE")
                    if key == "ESCAPE" then
                        close()
                    end
                end)
                if not safe then
                    fail(current, reason)
                end
            end)
            method(g, localUI.frame, "SetScript", "OnHide", function()
                if not closed then
                    close()
                end
            end)
            method(g, localUI.edit, "SetScript", "OnTextChanged", function(_, userInput)
                if localUI.setting == epoch or closed then
                    return
                end
                local current = epoch
                local safe, reason = pcall(function()
                    if nonsecret(current, userInput) ~= true then
                        return
                    end
                    localUI.setting = current
                    method(current, localUI.edit, "SetText", localUI.buffer)
                    owns(current)
                    localUI.setting = false
                end)
                if not safe then
                    fail(current, reason)
                end
            end)
            owns(g)
            ui = localUI
        end)
        building = false
        if not ok then
            error(why, 0)
        end
    end
    local function drive(g, work)
        if epoch ~= g or job ~= work or closed or work.busy then
            return
        end
        work.busy = true
        local ok, why = pcall(function()
            work.start = nil
            work.start = clock(g, work)
            combat(g)
            -- Combat/its result-secret callback is timed work too. Stop after
            -- it returns, BEFORE the capture's independent timer or runner starts.
            clock(g, work)
            if work.kind == "selftest" then
                local more = nonsecret(g, invoke(g, work.runner.Step))
                if type(more) ~= "boolean" then
                    error("invalid_structure", 0)
                end
                owns(g)
                local result = invoke(g, work.runner.Status)
                nonsecret(g, result)
                if type(result) ~= "table" or getmetatable(result) ~= nil then
                    error("invalid_structure", 0)
                end
                local passed, total = nonsecret(g, rawget(result, "passed")), nonsecret(g, rawget(result, "total"))
                if not C.Integer(passed) or not C.Integer(total, 1) or passed > total then
                    error("invalid_structure", 0)
                end
                last.units = last.units + 1
                last.passed, last.total = passed, total
                if not more then
                    last.status = passed == total and "complete" or "incomplete"
                    if last.status ~= "complete" then
                        last.reason = "fixture_failure"
                    end
                    job = nil
                end
            else
                local more = capture.Step(work.token, function(units)
                    owns(g)
                    last.units = units
                    progress(g)
                    clock(g, work)
                end)
                owns(g)
                local result = capture.Status()
                last.status, last.units, last.reason = result.status, result.units, result.reason
                if not more then
                    job = nil
                end
            end
            clock(g, work)
            if work.kind == "selftest" then
                progress(g)
            end
            clock(g, work)
            if not job then
                detach(g)
                display(g)
            end
        end)
        work.busy = false
        if not ok then
            fail(g, why)
        end
    end
    local function start(g, request)
        owns(g)
        -- Retire the old owner and record the new observation request using only
        -- pure state transitions BEFORE fallible detach/combat/clock/window calls.
        if job then
            capture.Cancel("replaced")
        end
        local label = request.kind .. (request.id and " " .. request.id or "") .. (request.warband and " warband" or "")
        last = { status = "running", request = label, units = 0 }
        local work = { kind = request.kind, warband = request.warband }
        if request.kind ~= "selftest" then
            local accepted, token =
                capture.Start(request.kind, request.id, request.kind == "inventory" and request.warband or nil)
            if not accepted then
                error("invalid_primitive", 0)
            end
            work.token = token
        end
        job = work
        -- Pure request/attempt ownership is already registered. Time all fallible
        -- preflight callbacks and requalify before beginning the next boundary.
        local timer = {}
        timer.start = clock(g, timer)
        detach(g)
        clock(g, timer)
        combat(g)
        clock(g, timer)
        ensure(g)
        owns(g)
        closed = false
        method(g, ui.frame, "Show")
        if request.kind == "selftest" then
            work.runner = invoke(g, suiteFactory or NS.NewSelfTests)
        end
        owns(g)
        method(g, ui.frame, "SetScript", "OnEvent", function(_, event)
            if epoch ~= g or job ~= work or closed then
                return
            end
            local safe, reason = pcall(function()
                nonsecret(g, event)
                local scope = EVENTS[event]
                if scope == "warband" then
                    scope = "inventory"
                end
                if scope then
                    local retire = work.kind == "selftest"
                    if not retire then
                        capture.Invalidate(scope)
                        retire = capture.Status().status ~= "running"
                    end
                    if retire then
                        epoch = epoch + 1
                        local current = epoch
                        local clean, failure = pcall(function()
                            stop(current, "invalidated")
                            progress(current)
                        end)
                        if not clean then
                            fail(current, failure)
                        end
                    else
                        progress(g)
                    end
                end
            end)
            if not safe then
                fail(g, reason)
            end
        end)
        for event, scope in pairs(EVENTS) do
            local relevant = scope == "combat"
                or scope == "profession" and request.kind ~= "inventory"
                or scope == "inventory" and request.kind ~= "context"
                or scope == "warband" and request.warband
                or scope == "orders" and request.kind == "orders"
            if relevant then
                local registered = nonsecret(g, method(g, ui.frame, "RegisterEvent", event))
                if registered ~= true then
                    error("unavailable", 0)
                end
            end
        end
        method(g, ui.frame, "SetScript", "OnUpdate", function()
            drive(g, work)
        end)
        progress(g)
        clock(g, timer)
    end
    function controller.Handle(input)
        local g = epoch
        local request
        local parsed = pcall(function()
            request = NS.ParseCommand(nonsecret(g, input))
        end)
        if not parsed or not request or request.kind == "help" then
            pcall(function()
                invoke(g, rawget(env, "print"), USAGE)
            end)
            return false
        end
        if request.kind == "status" then
            pcall(function()
                progress(g)
            end)
            pcall(function()
                invoke(g, rawget(env, "print"), statusText())
            end)
            return status()
        end
        if request.kind == "cancel" then
            epoch = epoch + 1
            g = epoch
            local ok, why = pcall(function()
                stop(g, "cancelled")
                display(g)
            end)
            if not ok then
                fail(g, why)
            end
            return status()
        end
        -- Reentrant requests during partial window construction fail closed. They
        -- cannot publish a partially configured frame or synchronously drain work.
        if building then
            return false
        end
        if request.kind == "export" then
            local ok, why = pcall(function()
                ensure(g)
                closed = false
                method(g, ui.frame, "Show")
                display(g)
                method(g, ui.edit, "SetFocus")
                method(g, ui.edit, "HighlightText")
            end)
            if not ok then
                fail(g, why)
            end
            return status()
        end
        epoch = epoch + 1
        g = epoch
        local ok, why = pcall(function()
            start(g, request)
        end)
        if not ok then
            fail(g, why)
        end
        return status()
    end
    function controller.Status()
        return status()
    end
    function controller.Export()
        return capture.Export()
    end
    controller.Close = close
    return controller
end

function NS.RegisterSlash(env)
    local host = rawget(env, "SlashCmdList")
    if type(host) ~= "table" then
        return
    end
    local controller
    rawset(env, "SLASH_CRAFTARMYGUIDEPROBE1", "/cagprobe")
    rawset(host, "CRAFTARMYGUIDEPROBE", function(input)
        if not controller then
            controller = NS.NewController(env)
        end
        return controller.Handle(input)
    end)
end

if type(_G) == "table" then
    NS.RegisterSlash(_G)
end
