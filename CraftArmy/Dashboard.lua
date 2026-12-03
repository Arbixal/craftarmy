local _, NS = ...
local Dashboard, V, C, D = {}, NS.ViewModel, NS.Core, NS.Data
local loadedDashboardBuild = "0.2.0-mvp+u22.1"
NS.Dashboard = Dashboard
local I = V.index
local S = NS.Storage
local widths = { 110, 100, 150, 64, 34, 28, 34, 0, 0, 96, 56, 292, 74, 100 }
local G = {
    margin = 15,
    screenMargin = 30,
    rowHeight = 28,
    pageRows = 12,
    baseHeight = 194,
    headerTop = 96,
    headerHeight = 18,
    viewportTop = 118,
    toolbarTop = 60,
}
G.contentWidth = 0
for _, width in ipairs(widths) do
    G.contentWidth = G.contentWidth + width
end
G.outerWidth = G.contentWidth + 2 * G.margin + 16
local shortHeaders = { [I.Accessory1] = "Gear" }
local roleColumns = { [I.Accessory1] = "accessory1", [I.Accessory2] = "accessory2", [I.Tool] = "tool" }
local function clean(text)
    -- Labels are not executable markup. Item hyperlink rendering is separate.
    return tostring(text or ""):gsub("|", "||")
end
function Dashboard.SkillProgress(skill)
    if type(skill) ~= "table" or not C.Integer(skill.skillLevel, 0) or not C.Integer(skill.maxSkillLevel, 1) then
        return nil, 0.45, 0.50, 0.58
    end
    local ratio = math.min(1, math.max(0, skill.skillLevel / skill.maxSkillLevel))
    if ratio == 1 then
        return ratio, 0.20, 0.78, 0.30
    end
    if ratio <= 0.5 then
        local t = ratio * 2
        return ratio, 0.85 + 0.15 * t, 0.20 + 0.45 * t, 0.20 - 0.20 * t
    end
    local t = (ratio - 0.5) * 2
    return ratio, 1 - 0.80 * t, 0.65 + 0.13 * t, 0.30 * t
end
function Dashboard.ConcentrationProgress(value)
    if type(value) ~= "table" or not C.Integer(value.quantity, 0) or not C.Integer(value.maxQuantity, 1) then
        return nil, 0.45, 0.50, 0.58
    end
    local ratio = math.min(1, math.max(0, value.quantity / value.maxQuantity))
    if ratio == 1 then
        return ratio, 0.20, 0.78, 0.30
    end
    return ratio, 0.20, 0.65, 0.95
end
local function moxieRGB(row, _unusedRetained)
    if not C.Finite(row.moxie) then
        return 0.45, 0.50, 0.58
    end
    if row.moxie <= 600 then
        return 1, 1, 1
    end
    return 0.20, 0.78, 0.30
end
local function classRGB(env, token, guard)
    -- Protect both native lookup/ColorMixin access and scalar validation. No
    -- runtime color objects or RGB values cross the saved-data boundary.
    local ok, r, g, b = pcall(function()
        if not C.ValidClassToken(token) then
            return
        end
        local api = env.C_ClassColor
        if not api or type(api.GetClassColor) ~= "function" then
            return
        end
        if guard then
            guard()
        end
        local color = api.GetClassColor(token)
        if guard then
            guard()
        end
        if not color then
            return
        end
        local red, green, blue
        if type(color.GetRGB) == "function" then
            if guard then
                guard()
            end
            red, green, blue = color:GetRGB()
            if guard then
                guard()
            end
        else
            red, green, blue = color.r, color.g, color.b
        end
        for _, v in ipairs({ red, green, blue }) do
            if not C.Finite(v) or v < 0 or v > 1 then
                return
            end
        end
        if red == nil or green == nil or blue == nil then
            return
        end
        return red, green, blue
    end)
    if ok and r ~= nil and g ~= nil and b ~= nil then
        return r, g, b
    end
    return 1, 1, 1
end
function Dashboard.PlainTooltip(text)
    local raw = tostring(text or "")
    local out, pos = {}, 1
    while pos <= #raw do
        local pipe = raw:find("|", pos, true)
        if not pipe then
            out[#out + 1] = raw:sub(pos)
            break
        end
        out[#out + 1] = raw:sub(pos, pipe - 1)
        local code = raw:sub(pipe + 1, pipe + 1)
        if code == "|" then
            out[#out + 1] = "||"
            pos = pipe + 2 -- Already literal pipes are never icon openers.
        else
            local atlas = code == "A" and raw:sub(pipe + 2, pipe + 2) == ":"
            local bodyStart = pipe + (atlas and 3 or 2)
            local close = (atlas or code == "T") and raw:find("|", bodyStart, true) or nil
            local body = close and raw:sub(bodyStart, close - 1) or ""
            local complete = close
                and body ~= ""
                and body:sub(1, 1) ~= ":"
                and not body:match("^%s")
                and not body:find("[\r\n]")
                and raw:sub(close, close + 1) == (atlas and "|a" or "|t")
            if complete then
                pos = close + 2
            else
                out[#out + 1] = "|"
                pos = pipe + 1
            end
        end
    end
    return clean(table.concat(out))
end
local statuses = {
    TRADE_SKILL_CLOSE = "Profession closed — showing saved snapshots.",
    TRADE_SKILL_DATA_SOURCE_CHANGING = "Profession changing — wait for your own ready profession.",
    TRADE_SKILL_DATA_SOURCE_CHANGED = "Profession data changed — wait for your own ready profession.",
    PLAYER_REGEN_DISABLED = "In combat — collection deferred; showing saved snapshots.",
    ["Open your own profession to refresh"] = "Profession closed — showing saved snapshots. "
        .. "Open your own profession to refresh.",
    ["Combat/unknown safety; collection deferred"] = "Collection deferred: combat or safety status unknown. "
        .. "Showing saved snapshots.",
    ["Dashboard deferred until out of combat."] = "In combat — dashboard deferred; showing saved snapshots when safe.",
    ["Guarded snapshot collected; knowledge cost eligibility pending evidence."] = "Snapshot refreshed; "
        .. "knowledge totals pending verification.",
}
function Dashboard.StatusText(raw, blockReason)
    if blockReason ~= nil then
        return tostring(blockReason)
    end
    if raw == nil then
        return "No scan status; open your own profession to refresh."
    end
    return statuses[raw] or tostring(raw)
end

function Dashboard.New(env, collector)
    local uiState = { env = env, collector = collector, options = {}, selected = nil, offset = 0, widgets = {} }
    local displayCache = V.NewDisplayCache()
    local buildVersion, hoverVersion, renderVersion = 0, 0, 0
    local estimateTick = { elapsed = 0 }
    local scrollFeedback
    local pendingScroll, updateBusy, enteredScroll
    local scrollRequest = 0
    local guidQueryVersion = 0
    -- R02: private paint ownership, never observations or model state. Only the
    -- twelve visible widget/row pairs can lend decorations to ordinary pending work.
    local lastPaint, continuity
    -- U16a: a completed saved-view projection, NOT a certificate of live nested
    -- storage. Only an owned scroll dispatch can reuse its bounded row evidence.
    local readyScroll
    local readyScrollPermit = {}
    -- Successful addon-owned setters only; never a source/freshness certificate.
    local setterLedger, productionRender
    local writeEpoch = 0
    -- U16c is private UI state, never a live-source certificate. The pool is
    -- bounded independently of the number of prepared account rows.
    local startupRecovery, startupRecoveryTick, productionRefresh, productionStartBuild
    local native, nativeMove, nativeReconcile, nativeTick, nativeInvalidate, nativeFallback, nativeLeave, nativeRepair
    local nativeBusy = false
    local function nativeDispatch()
        return native
            and (
                not native.disabled
                or native.pendingMigration
                or native.physicalDirty
                or native.migrating
                or native.request
            )
    end
    local function nativeMember(w, generation)
        if nativeBusy then
            return false
        end
        if not native then
            return true
        end
        if native.pendingMigration or native.physicalDirty or native.migrating or native.unsafe then
            return false
        end
        if native.disabled then
            if not w or not w.nativeSlot or not w.nativeSlot.legacy then
                return false
            end
            for _, visible in ipairs(uiState.widgets) do
                if visible == w then
                    return true
                end
            end
            return false
        end
        if not w or not w.nativeSlot or w.nativeSlot.generation ~= generation then
            return false
        end
        local slot = w.nativeSlot
        return slot.widget == w
            and slot.visibleOrdinal
            and uiState.widgets[slot.visibleOrdinal] == w
            and slot.generation == slot.committedGeneration
            and w.row ~= nil
            and w.row == slot.row
            and w.row == slot.committedRow
    end
    local function lifecycleEpoch(fn)
        local function pack(...)
            return { n = select("#", ...), ... }
        end
        return function(...)
            local result = pack(pcall(fn, ...))
            writeEpoch = writeEpoch + 1
            if not result[1] then
                error(result[2], 0)
            end
            return unpack(result, 2, result.n)
        end
    end
    local setterGroups = {
        SetText = "SetText",
        SetTextColor = "SetTextColor",
        SetFont = "SetFont",
        SetBackdropBorderColor = "SetBackdropBorderColor",
        SetStatusBarColor = "SetStatusBarColor",
        SetEnabled = "SetEnabled",
        SetScale = "SetScale",
        SetColorTexture = "texture",
        SetTexture = "texture",
        SetAtlas = "texture",
        SetShown = "visibility",
        Show = "visibility",
        Hide = "visibility",
    }
    local function setting(method, fn, ...)
        local n = select("#", ...)
        if n > 4 or type(fn) ~= "function" then
            return
        end
        local entry = { method = method, fn = fn, n = n, ... }
        for i = 1, n do
            local v = entry[i]
            local kind = type(v)
            if kind ~= "nil" and kind ~= "boolean" and kind ~= "string" and kind ~= "number" then
                return
            end
            if kind == "number" and (v ~= v or v <= -math.huge or v >= math.huge) then
                return
            end
        end
        return entry
    end
    local function sameSetting(a, b)
        if not a or a.method ~= b.method or a.fn ~= b.fn or a.n ~= b.n then
            return false
        end
        for i = 1, b.n do
            if a[i] ~= b[i] then
                return false
            end
        end
        return true
    end
    local function matchingSetting(previous, method, fn, ...)
        local n = select("#", ...)
        if n > 4 or type(fn) ~= "function" then
            return false, false
        end
        local valid = true
        local hit = not not previous and previous.method == method and previous.fn == fn and previous.n == n
        for i = 1, n do
            local v = select(i, ...)
            local kind = type(v)
            if kind ~= "nil" and kind ~= "boolean" and kind ~= "string" and kind ~= "number" then
                valid = false
            end
            if kind == "number" and (v ~= v or v <= -math.huge or v >= math.huge) then
                valid = false
            end
            if hit and previous[i] ~= v then
                hit = false
            end
        end
        return valid, valid and hit
    end
    local function recordSetting(ledger, w, group, entry)
        if not ledger.valid then
            return
        end
        local values = ledger.settings[w]
        if not values then
            if ledger.widgets >= 2048 then
                ledger.valid = false
                return
            end
            values = {}
            ledger.settings[w] = values
            ledger.seen[w] = {}
            ledger.widgets = ledger.widgets + 1
        end
        if entry and not values[group] and ledger.entries >= 4096 then
            ledger.valid = false
            return
        end
        ledger.seen[w][group] = true
        if values[group] then
            ledger.entries = ledger.entries - 1
        end
        values[group] = entry
        if entry then
            ledger.entries = ledger.entries + 1
        end
    end
    local handoffBusy
    local keepPaint = {}
    local function preparationCurrent(owner)
        return not owner
            or (
                owner.version == buildVersion
                and owner.render == renderVersion
                and owner.hover == hoverVersion
                and (owner.queueIndependent or owner.scroll == scrollRequest)
            )
    end
    -- A public wrapper need only forward the original method arguments. Private
    -- ownership crosses that wrapper in a scoped, one-shot dispatch, NOT ambient
    -- inheritance: production entry consumes it before any native callback.
    local dispatch = {}
    local cleanupFailedPreparation
    local productionStopBuild
    local function consumeDispatch(method)
        local ticket = dispatch[method]
        dispatch[method] = nil
        if ticket then
            ticket.consumed = true
        end
        return ticket
    end
    local function ownedCall(method, owner, permit, ...)
        if not preparationCurrent(owner) then
            return false
        end
        local previous = dispatch[method]
        local ticket = { owner = owner, permit = permit, entryFunction = uiState[method] }
        dispatch[method] = ticket
        local entryFunction = ticket.entryFunction
        local ok, a, b = pcall(entryFunction, uiState, ...)
        if method ~= "Render" or entryFunction ~= productionRender or not preparationCurrent(owner) then
            writeEpoch = writeEpoch + 1 -- Opaque/retired continuation may write after a newer paint.
        end
        if dispatch[method] == ticket or dispatch[method] == nil then
            -- Restore only an unconsumed outer invocation, even if retired: its
            -- own entry must reject its stale owner, not become an unowned call.
            dispatch[method] = previous and not previous.consumed and previous or nil
        end
        if not ok then
            if owner and cleanupFailedPreparation then
                pcall(cleanupFailedPreparation, owner)
            end
            error(a, 0)
        end
        return a, b
    end
    local function capturePlayerGUID()
        guidQueryVersion = guidQueryVersion + 1
        local invocation, version, options, db = guidQueryVersion, buildVersion, uiState.options, collector.db
        local render, hover, scroll = renderVersion, hoverVersion, scrollRequest
        local ok, guid = pcall(function()
            if type(env.UnitGUID) == "function" then
                return env.UnitGUID("player")
            end
        end)
        if
            invocation ~= guidQueryVersion
            or version ~= buildVersion
            or options ~= uiState.options
            or db ~= collector.db
            or render ~= renderVersion
            or hover ~= hoverVersion
            or scroll ~= scrollRequest
        then
            return false
        end
        if not ok or type(guid) ~= "string" or #guid == 0 or #guid > 128 or guid:find("[%c]") then
            guid = nil
        end
        uiState.options.currentPlayerGUID = guid
        return true
    end
    local function normalizeSort()
        local col = uiState.options.sortColumn
        if C.Integer(col, 5) and col <= 9 then
            uiState.options.sortColumn = nil
            uiState.options.sortDescending = nil
        end
    end
    local function combat()
        return NS.Collectors.Call(env, "InCombatLockdown") ~= false
    end
    local historical = "Previous saved view / last observed; "
    local retainedHint = "Previous saved values pending replacement (or refresh failed). "
        .. "Detailed freshness and gear tooltips are temporarily unavailable."
    local function validSource(db)
        local ok, valid = pcall(function()
            return db ~= nil and collector.db == db and S.IsHandle(db) and S.Check(db) == db
        end)
        return ok and valid and collector.db == db
    end
    local function context()
        return {
            db = collector.db,
            fresh = collector.fresh,
            serial = collector.serial,
            revision = collector.revision,
            storeRevision = S.Revision(collector.db),
            options = assert(C.Copy(uiState.options)),
        }
    end
    local function matches(c)
        if
            not c
            or not validSource(c.db)
            or collector.fresh ~= c.fresh
            or collector.serial ~= c.serial
            or collector.revision ~= c.revision
            or S.Revision(c.db) ~= c.storeRevision
        then
            return false
        end
        for k, v in pairs(c.options) do
            if uiState.options[k] ~= v then
                return false
            end
        end
        for k, v in pairs(uiState.options) do
            if c.options[k] ~= v then
                return false
            end
        end
        return true
    end
    local function sameOptions(a, b)
        for k, v in pairs(a) do
            if b[k] ~= v then
                return false
            end
        end
        for k, v in pairs(b) do
            if a[k] ~= v then
                return false
            end
        end
        return true
    end
    local function handoff(ctx)
        local ok, h = pcall(function()
            if type(collector.DashboardHandoff) ~= "function" then
                return
            end
            local h = collector:DashboardHandoff()
            if
                type(h) ~= "table"
                or getmetatable(h) ~= nil
                or (h.kind ~= "requested" and h.kind ~= "observed")
                or h.db ~= ctx.db
                or h.fresh ~= ctx.fresh
                or h.serial ~= ctx.serial
                or h.revision ~= ctx.revision
                or h.storeRevision ~= ctx.storeRevision
                or not C.Integer(h.serial)
                or not C.Integer(h.revision)
                or (
                    h.kind == "observed"
                    and ( -- Observed handoff identity checks retain short-circuit order.
                        type(h.guid) ~= "string"
                        or #h.guid == 0
                        or not C.Integer(h.id, 1)
                        or not C.Integer(h.generation, 1)
                    )
                )
                or not matches(ctx)
            then
                return
            end
            return h
        end)
        return ok and h or nil
    end
    local function provenance(g)
        local f = g.fields and g.fields.concentration
        local l, a = f and f.last, f and f.attempt
        local v = l and l.value
        if not l or not a or l.status ~= "observed" or a.status ~= "observed" or type(v) ~= "table" then
            return
        end
        return {
            status = l.status,
            generation = l.generation,
            observedAt = l.observedAt,
            source = l.source,
            build = l.build,
            attemptedStatus = a.status,
            attemptedAt = a.attemptedAt,
            attemptedSource = a.source,
            id = v.id,
            quantity = v.quantity,
            maxQuantity = v.maxQuantity,
            rechargingCycleDurationMS = v.rechargingCycleDurationMS,
            rechargingAmountPerCycle = v.rechargingAmountPerCycle,
        }
    end
    local function activeIdentity(g, r)
        local id = g and g.identity
        local cap = id and D.Capabilities(id)
        return cap
            and not r.archived
            and not g.archived
            and g.generation == r.generation
            and id.skillLineID == r.id
            and id.profession == r.professionFamily
            and cap
    end
    local function rowProvenance(r, p)
        local s, v = r.concentrationState, r.concentrationValue
        return p
            and s
            and v
            and s.status == "observed"
            and s.lastStatus == "observed"
            and s.observedAt == p.observedAt
            and s.attemptedAt == p.attemptedAt
            and s.source == p.attemptedSource
            and v.id == p.id
            and v.quantity == p.quantity
            and v.maxQuantity == p.maxQuantity
            and v.rechargingCycleDurationMS == p.rechargingCycleDurationMS
            and v.rechargingAmountPerCycle == p.rechargingAmountPerCycle
    end
    local function continuityBase(q)
        local function owned()
            return q
                and continuity == q
                and q.version == buildVersion
                and q.cache == lastPaint
                and q.completed == uiState.completed
                and q.rows == uiState.rows
                and q.frame == uiState.frame
                and q.optionsRef == uiState.options
                and sameOptions(q.options, uiState.options)
                and q.context.db == collector.db
                and q.context.fresh == collector.fresh
                and q.context.serial == collector.serial
                and q.context.revision == collector.revision
                and (not q.job or uiState.buildJob == q.job)
                and preparationCurrent(q.preparing)
        end
        return owned() and q.context.storeRevision == S.Revision(collector.db) and owned()
    end
    local function continuityCurrent(q)
        if not continuityBase(q) then
            return false
        end
        if not matches(q.context) or not continuityBase(q) then
            return false
        end
        if q.signal and (handoff(q.context) ~= q.signal or not continuityBase(q)) then
            return false
        end
        local shown = q.frame:IsShown()
        if not continuityBase(q) or not shown then
            return false
        end
        local blocked = combat()
        if not continuityBase(q) or blocked then
            return false
        end
        for _, entry in ipairs(q.entries) do
            local r = entry.row
            if
                entry.widget.row ~= r
                or r.guid ~= entry.guid
                or r.id ~= entry.id
                or r.generation ~= entry.generation
                or r.professionFamily ~= entry.family
                or r.archived
                or (
                    (entry.estimate or entry.cell)
                    and entry.paint.provenance
                    and not rowProvenance(r, entry.paint.provenance)
                )
            then
                return false
            end
            local token = S.Token(q.context.db, entry.guid, entry.id)
            if not continuityBase(q) or not token or token ~= entry.token then
                return false
            end
        end
        return continuityBase(q)
    end
    local function preserved(q, w, r)
        if not q or not continuityCurrent(q) then
            return
        end
        local entry = q.byWidget[w]
        if entry and entry.row == r and w.row == r then
            return entry
        end
    end
    local function prepareContinuity(ctx, version, owner, previous, requiredSignal)
        local cache = lastPaint
        if
            not cache
            or cache.completed ~= uiState.completed
            or cache.rows ~= uiState.rows
            or cache.db ~= ctx.db
            or not ctx.options.currentPlayerGUID
            or ctx.options.archived
            or not sameOptions(cache.options, ctx.options)
        then
            return
        end
        local signal = handoff(ctx)
        if not preparationCurrent(owner) then
            return
        end
        if requiredSignal and signal ~= requiredSignal then
            lastPaint = nil
            return
        end
        local q = {
            version = version,
            cache = cache,
            completed = uiState.completed,
            rows = uiState.rows,
            frame = uiState.frame,
            context = ctx,
            options = ctx.options,
            optionsRef = uiState.options,
            offset = uiState.offset,
            entries = {},
            byWidget = {},
            preparing = owner,
            signal = signal,
        }
        continuity = q
        local ok = pcall(function()
            assert(continuityCurrent(q), "Unsafe pending paint")
            for _, entry in ipairs(cache.entries) do
                assert(continuityCurrent(q), "Superseded pending paint")
                local token = S.Token(ctx.db, entry.guid, entry.id)
                assert(token and continuityCurrent(q), "Unowned row")
                local g, why = S.Active(ctx.db, entry.guid, entry.id)
                assert(
                    continuityCurrent(q) and S.Token(ctx.db, entry.guid, entry.id) == token and continuityCurrent(q),
                    "Changed row during read"
                )
                assert(not (type(why) == "string" and why:find("Storage rejected:", 1, true)), "Invalid active row")
                local cap = activeIdentity(g, entry.row)
                if
                    cap
                    and entry.widget.row == entry.row
                    and entry.row.guid == entry.guid
                    and entry.row.id == entry.id
                    and entry.row.generation == entry.generation
                    and entry.row.professionFamily == entry.family
                then
                    local p = provenance(g)
                    local e = {
                        row = entry.row,
                        widget = entry.widget,
                        token = token,
                        guid = entry.guid,
                        id = entry.id,
                        generation = entry.generation,
                        family = entry.family,
                        dot = entry.dot and entry.row.guid == ctx.options.currentPlayerGUID,
                        estimate = entry.estimate and cap.concentration and p and entry.provenance and sameOptions(
                            p,
                            entry.provenance
                        ),
                        paint = entry,
                    }
                    local prior = previous and previous.cache == cache and previous.byWidget[entry.widget]
                    if cap.concentration and p and prior and prior.cell and sameOptions(p, prior.cell.provenance) then
                        e.cell = prior.cell
                        e.estimate = prior.estimate
                    elseif
                        cap.concentration
                        and p
                        and p.generation == entry.generation
                        and signal
                        and signal.kind == "observed"
                        and signal.guid == entry.guid
                        and signal.id == entry.id
                        and signal.generation == entry.generation
                        and (not entry.provenance or not sameOptions(p, entry.provenance))
                    then
                        -- Private scalar display only. Never alter cached rows or observations.
                        e.cell = {
                            provenance = p,
                            value = {
                                id = p.id,
                                quantity = p.quantity,
                                maxQuantity = p.maxQuantity,
                                rechargingCycleDurationMS = p.rechargingCycleDurationMS,
                                rechargingAmountPerCycle = p.rechargingAmountPerCycle,
                            },
                        }
                    end
                    q.entries[#q.entries + 1] = e
                    q.byWidget[entry.widget] = e
                end
            end
            assert(continuityCurrent(q), "Changed pending paint")
            if signal then
                assert(handoff(ctx) == signal and continuityCurrent(q), "Changed handoff")
            end
        end)
        if not ok then
            if continuity == q then
                continuity = nil
                lastPaint = nil
            end
            return
        end
        return q
    end
    local function validateContinuity()
        local q = continuity
        if not q then
            return
        end
        local render, hover, scroll = renderVersion, hoverVersion, scrollRequest
        local ok, valid = pcall(continuityCurrent, q)
        if
            (not ok or not valid)
            and continuity == q
            and q.version == buildVersion
            and render == renderVersion
            and hover == hoverVersion
            and scroll == scrollRequest
        then
            -- Only explicit ordinary collection drift may replace a pending job.
            -- One attempt per callback; a changed-again/reentrant signal fails closed.
            if not handoffBusy then
                local checked, signal = pcall(function()
                    if not matches(q.context) then
                        return handoff(context())
                    end
                end)
                if
                    checked
                    and signal
                    and continuity == q
                    and q.version == buildVersion
                    and render == renderVersion
                    and hover == hoverVersion
                    and scroll == scrollRequest
                then
                    handoffBusy = true
                    local worked = pcall(ownedCall, "StartBuild", nil, signal)
                    handoffBusy = nil
                    if worked and continuity ~= q then
                        return
                    end
                end
            end
            if
                continuity ~= q
                or q.version ~= buildVersion
                or render ~= renderVersion
                or hover ~= hoverVersion
                or scroll ~= scrollRequest
            then
                return
            end
            uiState:Retain("refresh continuity invalidated; showing last observed values")
        end
    end
    function uiState:ClearScope()
        self.selected = nil
        self.confirmation = nil
        if self.confirmPanel then
            self.confirmPanel:Hide()
        end
    end
    function uiState:DropCompleted()
        startupRecovery = nil
        if nativeInvalidate then
            nativeInvalidate(true)
        end
        readyScroll = nil
        setterLedger = nil
        continuity = nil
        lastPaint = nil
        pendingScroll = nil
        local version = buildVersion
        self.completed = nil
        self.restoreKey = nil
        self.rows = {}
        self.retained = false
        pcall(self.ClearScope, self)
        if version ~= buildVersion then
            return
        end
        -- Detached values must disappear even if a later formatting call fails.
        for _, w in ipairs(self.widgets) do
            w.row = nil
            pcall(w.Hide, w)
            if version ~= buildVersion then
                return
            end
        end
    end
    uiState.DropCompleted = lifecycleEpoch(uiState.DropCompleted)
    local function demoteVisible(owner)
        local version, completed, rows, render = buildVersion, uiState.completed, uiState.rows, renderVersion
        local function owns()
            return preparationCurrent(owner)
                and version == buildVersion
                and render == renderVersion
                and completed == uiState.completed
                and rows == uiState.rows
                and (not completed or validSource(completed.context.db))
                and version == buildVersion
                and render == renderVersion
                and completed == uiState.completed
                and rows == uiState.rows
                and preparationCurrent(owner)
        end
        -- Presentation only: inspect at most12*14 current labels, not the row list.
        -- Every call is isolated so an early broken label cannot strand later !s.
        for _, w in ipairs(uiState.widgets) do
            for col, cell in ipairs(w.cells) do
                if not owns() then
                    return
                end
                local label = cell.label
                local ok, value = pcall(label.GetText, label)
                if not owns() then
                    return
                end
                -- Native FontString returns nil for empty text.
                if ok and value == nil then
                    value = ""
                end
                if ok and type(value) == "string" then
                    local safe, n = value:gsub("|cffffbb00!|r", "|cff999999!|r")
                    if n > 0 then
                        ok = pcall(label.SetText, label, safe)
                    end
                else
                    ok = false
                end
                if not owns() then
                    return
                end
                if col == I.Moxie and w.row then
                    local colored = pcall(label.SetTextColor, label, moxieRGB(w.row, true))
                    if not owns() then
                        return
                    end
                    ok = ok and colored
                end
                local q = continuity
                local checked, kept = pcall(preserved, q, w, w.row)
                if not owns() then
                    return
                end
                if not checked then
                    if continuity == q then
                        continuity = nil
                        lastPaint = nil
                    end
                    kept = nil
                end
                if cell.estimate and not (kept and (kept.estimate or kept.cell)) then
                    local hidden = pcall(cell.estimate.Hide, cell.estimate)
                    if not owns() then
                        return
                    end
                    if hidden then
                        local innerChecked, shown = pcall(cell.estimate.IsShown, cell.estimate)
                        if not owns() then
                            return
                        end
                        hidden = innerChecked and shown == false
                    end
                    if not hidden then
                        pcall(w.Hide, w)
                        if not owns() then
                            return
                        end
                    end
                    -- Retained labels must not keep an approximate total, even
                    -- when the following Render fails before reaching this row.
                    local innerValue = (w.row and w.row.cells[I.Concentration] or "?"):gsub(
                        "|cffffbb00!|r",
                        "|cff999999!|r"
                    )
                    local reset = pcall(label.SetText, label, innerValue)
                    if not owns() then
                        return
                    end
                    ok = ok and reset
                end
                if cell.currentDot and not (kept and kept.dot) then
                    local hidden = pcall(cell.currentDot.Hide, cell.currentDot)
                    if not owns() then
                        return
                    end
                    if hidden then
                        local innerChecked2, shown = pcall(cell.currentDot.IsShown, cell.currentDot)
                        if not owns() then
                            return
                        end
                        hidden = innerChecked2 and shown == false
                    end
                    if not hidden then
                        pcall(w.Hide, w)
                        if not owns() then
                            return
                        end
                    end
                end
                if not ok then
                    continuity = nil
                    lastPaint = nil
                    local hidden = pcall(label.Hide, label)
                    if not owns() then
                        return
                    end
                    if hidden then
                        local innerChecked3, shown = pcall(label.IsShown, label)
                        if not owns() then
                            return
                        end
                        hidden = innerChecked3 and shown == false
                    end
                    if not hidden then
                        pcall(w.Hide, w)
                        if not owns() then
                            return
                        end
                    end
                end
            end
        end
    end
    function uiState:Retain(why)
        local ticket = consumeDispatch("Retain")
        local owner, permit = ticket and ticket.owner, ticket and ticket.permit
        if not preparationCurrent(owner) then
            return false
        end
        startupRecovery = nil
        if nativeInvalidate then
            nativeInvalidate()
        end
        readyScroll = nil
        setterLedger = nil
        if not permit or permit ~= continuity then
            continuity = nil
            lastPaint = nil
        end
        pendingScroll = nil
        renderVersion = renderVersion + 1
        estimateTick = { elapsed = 0 }
        if owner then
            owner.render = renderVersion
        end -- Exact intentional mutation, before any callback.
        local version, hover, render, completed, rows =
            buildVersion, hoverVersion, renderVersion, self.completed, self.rows
        local function owns()
            return preparationCurrent(owner)
                and version == buildVersion
                and render == renderVersion
                and completed == self.completed
                and rows == self.rows
        end
        if self.completed and not validSource(self.completed.context.db) then
            self:DropCompleted()
        end
        if not owns() then
            return
        end
        if self.selected then
            self.restoreKey = self.selected.key
        end
        self.retained = self.completed ~= nil
        self.presentation = why
        if self.retained then
            demoteVisible(owner)
        end
        if not owns() then
            return
        end
        if self.completed and not validSource(self.completed.context.db) then
            self:DropCompleted()
        end
        if not owns() then
            return
        end
        pcall(self.ClearScope, self)
        if not owns() then
            return
        end
        if hover == hoverVersion and env.GameTooltip then
            pcall(env.GameTooltip.Hide, env.GameTooltip)
        end
    end
    uiState.Retain = lifecycleEpoch(uiState.Retain)
    -- Failure cleanup must not call the public wrapper that just threw (nor a
    -- different throwing wrapper). Capture the production path privately.
    local productionRetain = uiState.Retain
    cleanupFailedPreparation = function(owner)
        if not preparationCurrent(owner) then
            -- Retire only this failed invocation's still-armed private record.
            -- A newer completed paint has a different cache; never demote it or
            -- alter the newer hover/scroll/job/status because the old call threw.
            local q = continuity
            if q and q.preparing == owner then
                if lastPaint == q.cache then
                    lastPaint = nil
                end
                continuity = nil
            end
            return
        end
        continuity = nil
        lastPaint = nil -- Revoke before any cleanup callback.
        if uiState.buildJob then
            -- A pre-entry StopBuild failure can leave its previous async job
            -- alive. Retire that owned work privately before historical demotion.
            local previous = dispatch.StopBuild
            local ticket = { owner = owner }
            dispatch.StopBuild = ticket
            pcall(productionStopBuild, uiState)
            if dispatch.StopBuild == ticket or dispatch.StopBuild == nil then
                dispatch.StopBuild = previous and not previous.consumed and previous or nil
            end
            if not preparationCurrent(owner) then
                return
            end
        end
        local previous = dispatch.Retain
        local ticket = { owner = owner }
        dispatch.Retain = ticket
        local ok = pcall(
            productionRetain,
            uiState,
            "refresh failed during preparation; showing last observed values. Refresh to retry"
        )
        if dispatch.Retain == ticket or dispatch.Retain == nil then
            dispatch.Retain = previous and not previous.consumed and previous or nil
        end
        return ok and preparationCurrent(owner)
    end
    function uiState:DisplayStatus()
        if native and (native.unsafe or native.pendingMigration or native.physicalDirty or native.migrating) then
            return historical .. "viewport unavailable; leave combat and Refresh to retry"
        end
        if self.retained then
            return historical
                .. (self.presentation or "updating")
                .. ". Requested filters, View and order may not yet match these rows."
        end
        return self.presentation or Dashboard.StatusText(collector.reason, collector.blockReason)
    end
    function uiState:ActionsReady()
        if nativeBusy then
            return false
        end
        if native and (native.unsafe or native.pendingMigration or native.physicalDirty or native.migrating) then
            return false
        end
        if self.completed and not validSource(self.completed.context.db) then
            self:Refresh()
            return false
        end
        if self.retained or self.publishing or collector.db == nil then
            return false
        end
        if self.completed and not matches(self.completed.context) then
            self:Refresh()
            return false
        end
        if S.IsHandle(collector.db) and not self.completed then
            return false
        end
        return true
    end
    local function beginHover(widget, rowWidget, bar)
        hoverVersion = hoverVersion + 1
        -- Capture BEFORE ActionsReady, Shift or any widget/native lookup can reenter.
        local origin = {
            invocation = hoverVersion,
            version = buildVersion,
            completed = uiState.completed,
            rows = uiState.rows,
            db = collector.db,
            widget = widget,
            host = rowWidget,
            row = rowWidget.row,
            bar = bar,
            tree = bar and bar.tree,
            binding = rowWidget.nativeSlot and rowWidget.nativeSlot.generation,
        }
        if native and not native.disabled then
            native.hover = origin
        end
        return origin
    end
    local function hoverCurrent(h)
        return nativeMember(h.host, h.binding)
            and h.invocation == hoverVersion
            and h.version == buildVersion
            and h.completed == uiState.completed
            and h.rows == uiState.rows
            and h.db == collector.db
            and h.host.row == h.row
            and (not h.bar or h.bar.tree == h.tree)
    end
    local function hoverReady(h)
        if not hoverCurrent(h) then
            return false
        end
        local ready = uiState:ActionsReady()
        return ready and hoverCurrent(h)
    end
    local function historicalTooltip(widget, invocation)
        local tip = env.GameTooltip
        if not tip then
            return
        end
        local version, completed, db = buildVersion, uiState.completed, collector.db
        local function good()
            return invocation == hoverVersion
                and version == buildVersion
                and completed == uiState.completed
                and db == collector.db
                and (uiState.retained or uiState.publishing)
                and (not completed or validSource(completed.context.db))
                and invocation == hoverVersion
                and version == buildVersion
        end
        for _, entry in ipairs({
            { "ClearLines" },
            { "SetOwner", widget, "ANCHOR_RIGHT" },
            { "AddLine", retainedHint, 1, 1, 1, true },
            { "Show" },
        }) do
            if not good() then
                return
            end
            tip[entry[1]](tip, unpack(entry, 2))
            if not good() then
                return
            end
        end
    end
    local function abortHover(widget, h)
        if h.invocation ~= hoverVersion then
            return
        end -- Never clean up a newer hover.
        if uiState.retained or uiState.publishing then
            historicalTooltip(widget, h.invocation)
        elseif env.GameTooltip then
            env.GameTooltip:Hide()
        end
    end
    local function retainedTooltip(widget, h)
        if not hoverCurrent(h) then
            abortHover(widget, h)
            return true
        end
        uiState:ActionsReady() -- Detect drift even before the next scheduler callback.
        if not hoverCurrent(h) then
            abortHover(widget, h)
            return true
        end
        if uiState.retained or uiState.publishing then
            historicalTooltip(widget, h.invocation)
            return true
        end
        return uiState.completed == nil and S.IsHandle(collector.db)
    end
    local function text(parent, size)
        local f = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        if size then
            f:SetWidth(size)
        end
        f:SetJustifyH("LEFT")
        f:SetWordWrap(false)
        return f
    end
    local function tooltip(widget, lines, link, origin)
        local tip = env.GameTooltip
        if not tip then
            return
        end
        if not origin then
            hoverVersion = hoverVersion + 1
        end
        local invocation = origin and origin.invocation or hoverVersion
        local function good()
            return invocation == hoverVersion and (not origin or hoverReady(origin))
        end
        local function call(method, ...)
            if not good() then
                return false
            end
            local ok = pcall(tip[method], tip, ...)
            -- A native/third-party tooltip failure is not permission to skip
            -- provenance cleanup, nor to hide a replacement or a newer hover.
            return ok and good()
        end
        local function show()
            if not call("ClearLines") or not call("SetOwner", widget, "ANCHOR_RIGHT") then
                return false
            end
            if link and not call("SetHyperlink", link) then
                return false
            end
            for _, line in ipairs(lines or {}) do
                if not call("AddLine", Dashboard.PlainTooltip(line), 1, 1, 1, true) then
                    return false
                end
            end
            return call("Show")
        end
        if not show() then
            if origin then
                abortHover(widget, origin)
            elseif invocation == hoverVersion then
                tip:Hide()
            end
        end
    end
    local function diagnostics()
        if type(env.IsShiftKeyDown) ~= "function" then
            return false
        end
        local ok, down = pcall(env.IsShiftKeyDown)
        return ok and down == true
    end
    local function focusedTooltip(widget, summary, detail, link, down, _unusedNoHint, origin)
        if origin and not hoverReady(origin) then
            abortHover(widget, origin)
            return
        end
        if down == nil then
            down = diagnostics()
        end
        if origin and not hoverReady(origin) then
            abortHover(widget, origin)
            return
        end
        if down then
            tooltip(widget, detail, link, origin)
            return
        end
        local lines = {}
        for _, line in ipairs(summary or {}) do
            lines[#lines + 1] = line
        end
        tooltip(widget, lines, link, origin)
    end
    local function button(parent, label, width, fn)
        local b = env.CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
        b:SetSize(width, 22)
        b:SetText(label)
        b:SetScript("OnClick", fn)
        return b
    end
    local function raise(frame)
        if frame and type(frame.Raise) == "function" then
            pcall(frame.Raise, frame)
        end
    end
    -- Only View/Attention share this plumbing; Profession's public behavior stays
    -- unchanged. Invalidate callbacks before exposing a noninteractive fallback.
    local function menu(parent, alias, title, key, choices, default, x, width, clearSelection)
        local state = { available = false }
        local placeholder = env.CreateFrame("Frame", nil, parent)
        placeholder:SetSize(width, 25)
        placeholder:SetPoint("TOPLEFT", x, -55)
        placeholder:EnableMouse(true)
        local label = text(placeholder, width - 4)
        label:SetPoint("LEFT", 2, 0)
        label:SetText(title .. ": " .. choices[1].label .. " (unavailable)")
        placeholder:SetScript("OnEnter", function(w)
            tooltip(w, { state.reason or (title .. " dropdown unavailable.") })
        end)
        placeholder:SetScript("OnLeave", function()
            if env.GameTooltip then
                env.GameTooltip:Hide()
            end
        end)
        local dropdown
        local function unavailable(reason)
            state.available = false
            state.reason = title .. " dropdown unavailable: " .. reason .. "; showing " .. choices[1].label .. "."
            uiState.options[key] = default
            uiState.offset = 0
            if clearSelection then
                uiState.selected = nil
            end
            if dropdown then
                dropdown:Hide()
            end
            uiState[alias] = placeholder
            placeholder:Show()
            if uiState.selectionArea then
                uiState:Refresh()
            end
        end
        uiState[alias .. "Menu"] = state
        local ok, result = pcall(env.CreateFrame, "DropdownButton", nil, parent, "WowStyle1DropdownTemplate")
        if ok then
            dropdown = result
        end
        if not dropdown then
            unavailable("native creation failed")
            return
        end
        state.dropdown = dropdown
        if type(dropdown.SetupMenu) ~= "function" or type(dropdown.SetDefaultText) ~= "function" then
            unavailable("SetupMenu/SetDefaultText missing")
            return
        end
        dropdown:SetSize(width, 25)
        dropdown:SetPoint("TOPLEFT", x, -55)
        state.available = true
        uiState[alias] = dropdown
        local function selected(value)
            return state.available
                and (uiState.options[key] == value or (uiState.options[key] == nil and value == default))
        end
        local function select(value)
            if not state.available then
                return
            end
            local choice
            for _, entry in ipairs(choices) do
                if entry.value == value then
                    choice = entry
                end
            end
            if not choice then
                return
            end
            local updated = pcall(dropdown.SetDefaultText, dropdown, title .. ": " .. choice.label)
            if not updated then
                unavailable("SetDefaultText failed")
                return
            end
            uiState.options[key] = value
            uiState.offset = 0
            if clearSelection then
                uiState.selected = nil
            end
            uiState:Refresh()
        end
        local setup = pcall(function()
            dropdown:SetDefaultText(title .. ": " .. choices[1].label)
            dropdown:SetupMenu(function(_, root)
                if not state.available then
                    return
                end
                if not root or type(root.CreateRadio) ~= "function" then
                    unavailable("root CreateRadio missing")
                    return
                end
                for _, choice in ipairs(choices) do
                    if not pcall(root.CreateRadio, root, choice.label, selected, select, choice.value) then
                        unavailable("CreateRadio failed")
                        return
                    end
                end
            end)
        end)
        if not setup then
            unavailable("SetupMenu/SetDefaultText failed")
            return
        end
        if state.available then
            placeholder:Hide()
        end
    end
    function uiState:ProfessionControl(parent, x, width)
        local placeholder = env.CreateFrame("Frame", nil, parent)
        placeholder:SetSize(width, 25)
        placeholder:SetPoint("TOPLEFT", x, -55)
        placeholder:EnableMouse(true)
        local label = text(placeholder, width - 4)
        label:SetPoint("LEFT", 2, 0)
        label:SetText("All professions (unavailable)")
        placeholder:SetScript("OnEnter", function(w)
            tooltip(
                w,
                { self.professionUnavailableReason or "Profession dropdown unavailable; showing All professions." }
            )
        end)
        placeholder:SetScript("OnLeave", function()
            if env.GameTooltip then
                env.GameTooltip:Hide()
            end
        end)
        self.professionFallback = placeholder
        local function unavailable(reason)
            self.professionAvailable = false
            self.professionUnavailableReason = "Profession dropdown unavailable: "
                .. reason
                .. "; showing All professions."
            self.options.professionFamily = nil
            self.options.profession = nil
            self.offset = 0
            if self.professionDropdown then
                self.professionDropdown:Hide()
            end
            self.professionControl = placeholder
            placeholder:Show()
            if self.selectionArea then
                self:Refresh()
            end
        end
        local ok, dropdown = pcall(env.CreateFrame, "DropdownButton", nil, parent, "WowStyle1DropdownTemplate")
        self.professionDropdown = ok and dropdown or nil
        if not ok or not dropdown then
            unavailable("native creation failed")
            return
        end
        if type(dropdown.SetupMenu) ~= "function" or type(dropdown.SetDefaultText) ~= "function" then
            unavailable("SetupMenu/SetDefaultText missing")
            return
        end
        dropdown:SetSize(width, 25)
        dropdown:SetPoint("TOPLEFT", x, -55)
        local choices = { { label = "All professions" } }
        local families = {}
        for id, labelText in pairs(D.families) do
            families[#families + 1] = { family = id, label = labelText }
        end
        table.sort(families, function(a, b)
            if a.label ~= b.label then
                return a.label < b.label
            end
            return a.family < b.family
        end)
        for _, choice in ipairs(families) do
            choices[#choices + 1] = choice
        end
        self.professionChoices = choices
        self.professionAvailable = true
        self.professionControl = dropdown
        local function selected(data)
            return self.options.professionFamily == data
        end
        local function select(data)
            if not self.professionAvailable or (data ~= nil and not D.families[data]) then
                return
            end
            self.options.professionFamily = data
            self.options.profession = nil
            self.offset = 0
            self:Refresh()
        end
        local setup, why = pcall(function()
            dropdown:SetDefaultText("All professions")
            dropdown:SetupMenu(function(_, root)
                if not self.professionAvailable then
                    return
                end
                if not root or type(root.CreateRadio) ~= "function" then
                    unavailable("root CreateRadio missing")
                    return
                end
                for _, choice in ipairs(choices) do
                    local made = pcall(root.CreateRadio, root, choice.label, selected, select, choice.family)
                    if not made then
                        unavailable("CreateRadio failed")
                        return
                    end
                end
            end)
        end)
        if not setup then
            unavailable("SetupMenu failed: " .. tostring(why))
            return
        end
        if self.professionAvailable then
            placeholder:Hide()
        end
    end
    function uiState:Layout(draw, nativeGuard)
        -- Native physical recovery crosses self-only public wrappers with a
        -- one-shot private adapter; it never swaps the public viewport early.
        local ticket = consumeDispatch("Layout")
        if ticket then
            if not preparationCurrent(ticket.owner) then
                return false
            end
            draw, nativeGuard = ticket.permit.draw, ticket.permit.guard
            nativeGuard()
        end
        draw = draw or function(w, method, ...)
            return w[method](w, ...)
        end
        local count = #(self.rows or {})
        self.visibleRows = math.min(G.pageRows, math.max(1, count))
        local viewportHeight = G.rowHeight * self.visibleRows
        local height = G.baseHeight + viewportHeight
        draw(self.frame, "SetSize", G.outerWidth, height)
        draw(self.viewport, "SetSize", G.contentWidth, viewportHeight)
        if self.scrollbar then
            draw(self.scrollbar, "SetSize", 12, viewportHeight)
        end
        draw(self.selectionArea, "ClearAllPoints")
        draw(self.selectionArea, "SetPoint", "TOPLEFT", G.margin, -(G.viewportTop + viewportHeight + 4))
        local scale = 1
        for _, dimension in ipairs({
            { method = "GetWidth", size = G.outerWidth },
            { method = "GetHeight", size = height },
        }) do
            local parent = env.UIParent
            if parent and type(parent[dimension.method]) == "function" then
                if nativeGuard then
                    nativeGuard()
                end
                local ok, size = pcall(parent[dimension.method], parent)
                if nativeGuard then
                    nativeGuard()
                end
                -- A missing/invalid dimension or nonpositive space after the
                -- requested margin supplies no usable fit constraint; keep a safe
                -- positive default (or the other valid dimension's constraint).
                if ok and C.Finite(size) and size > G.screenMargin then
                    scale = math.min(scale, (size - G.screenMargin) / dimension.size)
                end
            end
        end
        if not C.Finite(scale) or scale <= 0 then
            scale = 1
        end
        draw(self.frame, "SetScale", scale)
    end
    function uiState:Confirm(scope, action, label)
        if not self:ActionsReady() then
            return
        end
        local version = buildVersion
        if combat() then
            self.collector.reason = "Leave combat before changing snapshot lifecycle."
            return
        end
        if version ~= buildVersion or not self:ActionsReady() then
            return
        end
        self.confirmation = { scope = C.Copy(scope), action = action, label = label }
        self.confirmText:SetText(clean("Confirm " .. action .. ": " .. label .. "?"))
        if version ~= buildVersion or not self:ActionsReady() then
            return
        end
        self.confirmPanel:Show()
        if version == buildVersion and not self:ActionsReady() then
            self:ClearScope()
        end
    end
    function uiState:FinishConfirmation(confirmed)
        if not self:ActionsReady() then
            self:ClearScope()
            return false
        end
        local version = buildVersion
        local p = self.confirmation
        self.confirmation = nil
        self.confirmPanel:Hide()
        if not p or confirmed ~= true or combat() or not self.collector.db then
            return false
        end
        if version ~= buildVersion or not self:ActionsReady() then
            return false
        end
        if not S.Check(self.collector.db) then
            self:Refresh()
            return false
        end
        local ok = false
        if p.action == "retire" then
            local g = S.Active(self.collector.db, p.scope.guid, p.scope.id)
            if g and g.generation == p.scope.generation then
                local at = self.collector:Now()
                if version ~= buildVersion or not self:ActionsReady() then
                    return false
                end
                ok = S.Archive(self.collector.db, p.scope.guid, p.scope.id, at, "manual retirement")
            end
        else
            ok = S.Delete(self.collector.db, p.scope, true)
        end
        if ok then
            self:DropCompleted()
            self.collector:Invalidate("Snapshot lifecycle changed; fresh own-profession scan required.")
        end
        self.selected = nil
        self:Refresh()
        return ok
    end
    function uiState:Lifecycle(action, character)
        if not self:ActionsReady() then
            return
        end
        local r = self.selected
        if not r or not self.collector.db then
            return
        end
        local scope = { guid = r.guid, id = r.id, generation = r.generation, character = character == true }
        local label = r.name .. "-" .. r.realm
        if character then
            label = label .. " — ALL professions and archived generations"
        else
            label = label .. " / " .. r.profession .. " / generation " .. r.generation
        end
        if action == "retire" and r.archived then
            return
        end
        self:Confirm(scope, action, label)
    end
    local function scrollOwner()
        return {
            version = buildVersion,
            render = renderVersion,
            rows = uiState.rows,
            completed = uiState.completed,
            db = collector.db,
            fresh = collector.fresh,
            serial = collector.serial,
            revision = collector.revision,
            storeRevision = S.Revision(collector.db),
            options = assert(C.Copy(uiState.options)),
            optionsRef = uiState.options,
            retained = uiState.retained,
            job = uiState.buildJob,
            publishing = uiState.publishing,
            frame = uiState.frame,
        }
    end
    local function scrollCurrent(q)
        if
            q.version ~= buildVersion
            or q.render ~= renderVersion
            or q.rows ~= uiState.rows
            or q.completed ~= uiState.completed
            or q.db ~= collector.db
            or q.fresh ~= collector.fresh
            or q.serial ~= collector.serial
            or q.revision ~= collector.revision
            or q.storeRevision ~= S.Revision(collector.db)
            or q.retained ~= uiState.retained
            or q.job ~= uiState.buildJob
            or q.publishing ~= uiState.publishing
            or q.frame ~= uiState.frame
            or q.optionsRef ~= uiState.options
        then
            return false
        end
        for k, v in pairs(q.options) do
            if uiState.options[k] ~= v then
                return false
            end
        end
        for k, v in pairs(uiState.options) do
            if q.options[k] ~= v then
                return false
            end
        end
        return (
            not q.completed
            or (validSource(q.completed.context.db) and (uiState.retained or matches(q.completed.context)))
        )
            and q.version == buildVersion
            and q.render == renderVersion
            and q.rows == uiState.rows
            and q.completed == uiState.completed
    end
    local function scrollVisible(q)
        if not scrollCurrent(q) then
            return false
        end
        local shown = not q.frame or q.frame:IsShown()
        return scrollCurrent(q) and shown
    end
    local function boundedOffset(rows, value)
        return math.max(0, math.min(math.max(0, #(rows or {}) - G.pageRows), math.floor(value + 0.5)))
    end
    local function queueScroll(value, wheel)
        if nativeDispatch() then
            return nativeMove(value, wheel == true, wheel ~= true)
        end
        if scrollFeedback then
            return
        end
        scrollRequest = scrollRequest + 1
        local request = scrollRequest
        local finite = C.Finite(value)
        if request ~= scrollRequest or not finite or wheel and value == 0 then
            return
        end
        local previous = pendingScroll
        -- A valid wheel revokes a drag even if visibility qualification fails.
        if wheel and previous and not previous.wheel then
            pendingScroll = nil
            previous = nil
        end
        local q = scrollOwner()
        local ok, ready = pcall(scrollVisible, q)
        if request ~= scrollRequest or not ok or not ready then
            return
        end
        local base = uiState.offset
        if wheel and previous and pendingScroll == previous and previous.wheel and scrollCurrent(previous) then
            base = previous.target
        end
        local target = boundedOffset(q.rows, wheel and base - value * 3 or value)
        local current = scrollCurrent(q)
        if request ~= scrollRequest or not current then
            return
        end
        if #(q.rows or {}) <= G.pageRows then
            return
        end
        q.target = target
        q.wheel = wheel
        pendingScroll = (target ~= uiState.offset or enteredScroll) and q or nil
    end
    function uiState:QueueScroll(value)
        return queueScroll(value, false)
    end
    function uiState:ScrollTo(value)
        if nativeDispatch() then
            return nativeMove(value, false, false)
        end
        if scrollFeedback then
            return
        end
        scrollRequest = scrollRequest + 1
        local request = scrollRequest
        local finite = C.Finite(value)
        if request ~= scrollRequest or not finite then
            return
        end
        pendingScroll = nil -- Cancel drag even if the following native visibility query fails.
        local entering = {}
        enteredScroll = entering
        local q = scrollOwner()
        local ok, ready = pcall(scrollVisible, q)
        local target = ok and ready and boundedOffset(q.rows, value)
        local current = target and scrollCurrent(q)
        if enteredScroll == entering then
            enteredScroll = nil
        end
        if request ~= scrollRequest or not ok or not ready or not current then
            return
        end
        if target == self.offset then
            return
        end
        self.offset = target
        ownedCall("Render", {
            version = buildVersion,
            render = renderVersion,
            hover = hoverVersion,
            scroll = scrollRequest,
            queueIndependent = true,
        }, readyScrollPermit)
    end
    function uiState:Create()
        if self.frame then
            return true
        end
        if combat() then
            self.wantOpen = true
            return false
        end
        local frame = env.CreateFrame("Frame", nil, env.UIParent, "BackdropTemplate")
        self.frame = frame
        frame:SetSize(G.outerWidth, G.baseHeight + G.rowHeight)
        frame:SetPoint("CENTER")
        local creationVersion, creationRows, creationSource = buildVersion, self.rows, collector.db
        local function creating()
            assert(
                self.frame == frame
                    and buildVersion == creationVersion
                    and self.rows == creationRows
                    and collector.db == creationSource,
                "Retired UI creation"
            )
        end
        local function init(widget, method, ...)
            creating()
            local result = widget[method](widget, ...)
            creating()
            return result
        end
        local function initialText(parent, width)
            local label = init(parent, "CreateFontString", nil, "OVERLAY", "GameFontHighlightSmall")
            if width then
                init(label, "SetWidth", width)
            end
            init(label, "SetJustifyH", "LEFT")
            init(label, "SetWordWrap", false)
            return label
        end
        frame:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8X8",
            edgeFile = "Interface\\Buttons\\WHITE8X8",
            edgeSize = 1,
        })
        frame:SetBackdropColor(0.055, 0.065, 0.085, 0.98)
        frame:SetBackdropBorderColor(0.18, 0.21, 0.26, 1)
        frame:SetFrameStrata("HIGH")
        frame:SetToplevel(true)
        frame:SetMovable(true)
        frame:EnableMouse(true)
        frame:RegisterForDrag("LeftButton")
        frame:SetScript("OnShow", function(f)
            raise(f)
            if S.IsHandle(collector.db) then
                self:Refresh()
            end
        end)
        frame:SetScript("OnHide", function()
            local version = self:StopBuild()
            if version == buildVersion then
                self:Retain("refresh cancelled while hidden; reopen or Refresh to retry")
                self:Render()
            end
        end)
        init(frame, "SetScript", "OnUpdate", function(_, elapsed)
            if updateBusy then
                return
            end
            updateBusy = true
            if startupRecovery and startupRecoveryTick() then
                updateBusy = nil
                return
            end
            if nativeDispatch() then
                local _ = pcall(nativeTick, elapsed)
                updateBusy = nil
                return
            end
            validateContinuity()
            local tick, version, render, rows, completed =
                estimateTick, buildVersion, renderVersion, self.rows, self.completed
            local function current()
                return tick == estimateTick
                    and version == buildVersion
                    and render == renderVersion
                    and rows == self.rows
                    and completed == self.completed
                    and not self.retained
                    and not self.publishing
                    and not self.buildJob
                    and (not completed or matches(completed.context))
                    and tick == estimateTick
            end
            local q = pendingScroll
            pcall(function()
                local function queued()
                    return q and pendingScroll == q and scrollCurrent(q)
                end
                local shown = frame:IsShown()
                if pendingScroll ~= q then
                    return
                end
                if not shown then
                    if pendingScroll == q then
                        pendingScroll = nil
                    end
                    return
                end
                -- Scrolls are independent of estimate eligibility (notably retained
                -- views/pending builds); both paths share this callback's one paint.
                local scrolling = queued()
                if q and not scrolling and pendingScroll == q then
                    pendingScroll = nil
                    q = nil
                end
                local due = false
                if not tick.busy and C.Finite(elapsed) and elapsed >= 0 and current() then
                    local blocked = combat()
                    if pendingScroll ~= q then
                        return
                    end
                    if current() and not blocked then
                        tick.elapsed = math.min(30, tick.elapsed + math.min(30, elapsed))
                        due = tick.elapsed >= 30
                    end
                end
                if scrolling and queued() then
                    local request = scrollRequest
                    enteredScroll = q
                    local target = boundedOffset(q.rows, q.target)
                    local innerCurrent = scrollCurrent(q)
                    if enteredScroll == q then
                        enteredScroll = nil
                    end
                    if request ~= scrollRequest or pendingScroll ~= q then
                        return
                    end
                    pendingScroll = nil
                    if target ~= self.offset and innerCurrent then
                        if due then
                            tick.elapsed = 0
                        end
                        self.offset = target
                        ownedCall("Render", {
                            version = buildVersion,
                            render = renderVersion,
                            hover = hoverVersion,
                            scroll = scrollRequest,
                            queueIndependent = true,
                        }, readyScrollPermit)
                        return
                    end
                end
                if not due or not current() then
                    return
                end
                tick.elapsed = 0
                self:Render()
            end)
            if enteredScroll == q then
                enteredScroll = nil
            end
            if pendingScroll == q then
                pendingScroll = nil
            end -- Never clear a replacement queue.
            updateBusy = nil
        end)
        frame:SetScript("OnMouseDown", function(f)
            raise(f)
        end)
        frame:SetScript("OnDragStart", function(f)
            f:StartMoving()
        end)
        frame:SetScript("OnDragStop", function(f)
            f:StopMovingOrSizing()
        end)
        local icon
        local iconOK, loaded = pcall(function()
            icon = frame:CreateTexture(nil, "ARTWORK")
            icon:SetSize(22, 22)
            icon:SetPoint("TOPLEFT", G.margin, -5)
            return icon:SetTexture("Interface\\AddOns\\CraftArmy\\Media\\Icons\\CraftArmy.tga")
        end)
        if iconOK and loaded == true then
            self.titleIcon = icon
        elseif icon then
            pcall(function()
                icon:Hide()
            end)
        end
        local titleInset = self.titleIcon and 28 or 0
        self.title = text(frame, G.contentWidth - 30 - titleInset)
        self.title:SetPoint("TOPLEFT", G.margin + titleInset, -8)
        self.title:SetText("CraftArmy — observed profession snapshots")
        self.close = button(frame, "X", 22, function()
            frame:Hide()
        end)
        self.close:SetPoint("TOPRIGHT", -G.margin, -5)
        self.statusArea = env.CreateFrame("Frame", nil, frame)
        self.statusArea:SetSize(G.contentWidth, 16)
        self.statusArea:SetPoint("TOPLEFT", G.margin, -31)
        self.statusArea:EnableMouse(true)
        self.reason = text(self.statusArea, G.contentWidth)
        self.reason:SetAllPoints()
        self.statusArea:SetScript("OnEnter", function(w)
            self:ActionsReady()
            local lines = {
                self:DisplayStatus(),
                "Raw status: " .. (collector.reason == nil and "" or tostring(collector.reason)),
            }
            if collector.blockReason ~= nil then
                lines[#lines + 1] = "Blocked: " .. tostring(collector.blockReason)
            end
            if native and not native.disabled then
                lines[#lines + 1] = "Scroll path: native recycled viewport"
            end
            lines[#lines + 1] = "Loaded dashboard build: " .. loadedDashboardBuild
            focusedTooltip(w, { self:DisplayStatus() }, lines)
        end)
        self.statusArea:SetScript("OnLeave", function()
            if env.GameTooltip then
                env.GameTooltip:Hide()
            end
        end)
        local refresh = button(frame, "Refresh", 76, function()
            collector:Request("Manual refresh")
        end)
        refresh:SetPoint("TOPLEFT", G.margin, -G.toolbarTop)
        local categories = { "All", "Concentration", "Moxie", "Missing enchant", "Progression" }
        local choices = {}
        for _, category in ipairs(categories) do
            choices[#choices + 1] =
                { label = category == "Progression" and "Skill below max" or category, value = category }
        end
        menu(frame, "attention", "Attention", "attention", choices, "All", 115, 176, false)
        menu(
            frame,
            "archived",
            "View",
            "archived",
            { { label = "Active", value = false }, { label = "Archived", value = true } },
            false,
            315,
            126,
            true
        )
        self.toolbar = { refresh, self.attention, self.archived }
        self.filters = {}
        local toolbarWidth = 450
        local filterWidth = (G.contentWidth - toolbarWidth - 2 * 6) / 2
        local function filter(label, x, key)
            local l = text(frame, 76)
            l:SetPoint("TOPLEFT", x, -65)
            l:SetText(label)
            local e = env.CreateFrame("EditBox", nil, frame, "InputBoxTemplate")
            e:SetAutoFocus(false)
            e:SetSize(filterWidth - 76, 20)
            e:SetPoint("TOPLEFT", x + 76, -61)
            e:SetScript("OnEscapePressed", function(edit)
                edit:ClearFocus()
            end)
            e:SetScript("OnTextChanged", function(edit)
                self.options[key] = edit:GetText()
                self.offset = 0
                self:Refresh()
            end)
            self.filters[key] = e
        end
        filter("Character", G.margin + toolbarWidth + 6, "character")
        local professionX = G.margin + toolbarWidth + 12 + filterWidth
        local professionLabel = text(frame, 76)
        professionLabel:SetPoint("TOPLEFT", professionX, -65)
        professionLabel:SetText("Profession")
        self:ProfessionControl(frame, professionX + 76 + 8, filterWidth - 76 - 16)
        local x = G.margin
        self.headers = {}
        for i, label in ipairs(V.columns) do
            local hidden = i == I.Accessory2 or i == I.Tool or i == I.Stat or i == I.Enchant
            local static = hidden or i == I.Accessory1
            local header = env.CreateFrame(static and "Frame" or "Button", nil, frame)
            header.hiddenColumn = hidden
            local width = hidden and 0 or i == I.Accessory1 and 96 or widths[i]
            header:SetSize(width, G.headerHeight)
            header:SetPoint("TOPLEFT", x, -G.headerTop)
            local l = text(header, math.max(1, width - 4))
            l:SetPoint("LEFT", 2, 0)
            l:SetText(shortHeaders[i] or label)
            if roleColumns[i] then
                l:SetJustifyH("CENTER")
            end
            header.label = l
            self.headers[i] = header
            header.direction = text(header, 8)
            header.direction:SetPoint("RIGHT", -1, 0)
            if not static then
                header:SetScript("OnClick", function()
                    if self.options.sortColumn == i then
                        self.options.sortDescending = not self.options.sortDescending
                    else
                        self.options.sortColumn = i
                        self.options.sortDescending = V.SortDescending(i)
                    end
                    self.offset = 0
                    self:Refresh()
                end)
            end
            header:EnableMouse(not hidden)
            header:SetScript("OnEnter", function(w)
                tooltip(w, { shortHeaders[i] or label })
            end)
            header:SetScript("OnLeave", function()
                if env.GameTooltip then
                    env.GameTooltip:Hide()
                end
            end)
            if hidden then
                header:Hide()
                l:Hide()
                header.direction:Hide()
            end
            x = x + widths[i]
        end
        local viewport, canvas
        if S.IsHandle(collector.db) then
            local probe
            local ok = pcall(function()
                creating()
                probe = env.CreateFrame("ScrollFrame", nil, frame)
                creating()
                for _, method in ipairs({
                    "SetScrollChild",
                    "GetScrollChild",
                    "SetVerticalScroll",
                    "GetVerticalScroll",
                    "GetVerticalScrollRange",
                    "UpdateScrollChildRect",
                }) do
                    assert(type(probe[method]) == "function", "ScrollFrame capability unavailable")
                end
                init(probe, "SetSize", G.contentWidth, G.rowHeight)
                creating()
                canvas = env.CreateFrame("Frame", nil, probe)
                creating()
                init(canvas, "SetSize", G.contentWidth, G.rowHeight)
                init(probe, "SetScrollChild", canvas)
                assert(init(probe, "GetScrollChild") == canvas, "ScrollFrame attachment unavailable")
                assert(init(canvas, "GetParent") == probe, "ScrollFrame parent unavailable")
                init(probe, "UpdateScrollChildRect")
                init(probe, "SetVerticalScroll", 0)
                assert(init(probe, "GetVerticalScroll") == 0, "ScrollFrame offset unavailable")
                local range = init(probe, "GetVerticalScrollRange")
                assert(C.Finite(range) and range == 0, "ScrollFrame range unavailable")
                viewport = probe
            end)
            if not ok then
                creating()
                if probe then
                    pcall(probe.Hide, probe)
                    creating()
                end
                canvas = nil
            end
        end
        if viewport then
            native = {
                viewport = viewport,
                canvas = canvas,
                pool = {},
                base = 0,
                lru = 0,
                generation = 0,
                methods = {},
                geometry = 0,
            }
            for _, method in ipairs({
                "SetScrollChild",
                "GetScrollChild",
                "SetVerticalScroll",
                "GetVerticalScroll",
                "GetVerticalScrollRange",
                "UpdateScrollChildRect",
            }) do
                native.methods[method] = viewport[method]
            end
        end
        self.viewport = viewport or env.CreateFrame("Frame", nil, frame)
        self.viewport:SetSize(G.contentWidth, G.rowHeight)
        self.viewport:SetPoint("TOPLEFT", G.margin, -G.viewportTop)
        self.viewport:EnableMouseWheel(true)
        self.viewport:SetScript("OnMouseWheel", function(_, delta)
            queueScroll(delta, true)
        end)
        creating()
        local slider = env.CreateFrame("Slider", nil, frame)
        creating()
        self.scrollbar = slider
        init(slider, "SetSize", 12, G.rowHeight)
        init(slider, "SetPoint", "TOPLEFT", self.viewport, "TOPRIGHT", 4, 0)
        init(slider, "SetOrientation", "VERTICAL")
        init(slider, "SetValueStep", 1)
        init(slider, "SetObeyStepOnDrag", true)
        slider.track = init(slider, "CreateTexture", nil, "BACKGROUND")
        init(slider.track, "SetAllPoints")
        init(slider.track, "SetColorTexture", 0.10, 0.12, 0.16, 1)
        init(slider, "SetThumbTexture", "Interface\\Buttons\\WHITE8X8")
        self.scrollThumb = init(slider, "GetThumbTexture")
        init(self.scrollThumb, "SetColorTexture", 0.45, 0.50, 0.58, 1)
        init(slider, "SetScript", "OnValueChanged", function(_, value)
            self:QueueScroll(value)
        end)
        -- The same rich row factory serves the genuine legacy path and bounded
        -- recycled native pool. Child controls and handlers are shared verbatim.
        local function makeRow(parent, i)
            local w = env.CreateFrame("Button", nil, parent)
            w:SetSize(G.contentWidth, G.rowHeight)
            w:SetPoint("TOPLEFT", 0, -(i - 1) * G.rowHeight)
            w.bg = w:CreateTexture(nil, "BACKGROUND")
            w.bg:SetAllPoints()
            w.bg:SetColorTexture(1, 1, 1, i % 2 == 0 and 0.045 or 0.015)
            w:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
            w.cells = {}
            local left = 0
            for col = 1, #widths do
                local cell = env.CreateFrame("Frame", nil, w)
                cell.hiddenColumn = col == I.Stat or col == I.Enchant
                cell:SetSize(widths[col], G.rowHeight)
                cell:SetPoint("LEFT", left, 0)
                cell:EnableMouse(not cell.hiddenColumn)
                cell.fill = cell:CreateTexture(nil, "BACKGROUND")
                cell.fill:SetAllPoints()
                cell.fill:SetColorTexture(0, 0, 0, 0)
                if col == I.Skill or col == I.Concentration then
                    local barWidth = col == I.Skill and 60 or 92
                    local b = env.CreateFrame("StatusBar", nil, cell)
                    cell.bar = b
                    b:SetSize(barWidth, 14)
                    b:SetPoint("CENTER", 0, 0)
                    b:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
                    b:SetMinMaxValues(0, 1)
                    if native then
                        cell.nativeTexture = init(b, "GetStatusBarTexture")
                    end
                    b.background = b:CreateTexture(nil, "BACKGROUND")
                    b.background:SetAllPoints()
                    b.background:SetColorTexture(0.15, 0.15, 0.15, 1)
                    b:EnableMouse(false)
                    if col == I.Concentration then
                        cell.estimate = init(b, "CreateTexture", nil, "ARTWORK")
                        init(cell.estimate, "SetColorTexture", 0.10, 0.90, 1, 1)
                        init(cell.estimate, "Hide")
                    end
                    cell.label = text(b, barWidth)
                    cell.label:SetAllPoints()
                    cell.label:SetJustifyH("CENTER")
                else
                    cell.label = text(cell, math.max(1, widths[col] - 4))
                    cell.label:SetPoint("LEFT", 2, 0)
                end
                if roleColumns[col] then
                    cell.label:SetJustifyH("CENTER")
                elseif col == I.Moxie then
                    init(cell.label, "SetJustifyH", "CENTER")
                end
                if col == I.Name then
                    cell.currentDot = initialText(cell)
                    init(cell.currentDot, "SetSize", 8, 14)
                    init(cell.currentDot, "SetJustifyH", "CENTER")
                    init(cell.currentDot, "SetFont", env.STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", 10, "")
                    init(cell.currentDot, "SetTextColor", 0.20, 0.78, 0.30)
                    init(cell.currentDot, "Hide")
                end
                if cell.hiddenColumn then
                    cell:Hide()
                    cell.label:Hide()
                end
                if roleColumns[col] then
                    local border = env.CreateFrame("Frame", nil, cell, "BackdropTemplate")
                    cell.itemBorder = border
                    border:SetSize(26, 26)
                    border:SetPoint("CENTER", col == I.Accessory1 and 3 or col == I.Tool and -3 or 0, 0)
                    border:EnableMouse(false)
                    border:SetBackdrop({ edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
                    cell.itemIcon = border:CreateTexture(nil, "ARTWORK")
                    cell.itemIcon:SetSize(24, 24)
                    cell.itemIcon:SetPoint("CENTER", 0, 0)
                    local quality = env.CreateFrame("Frame", nil, border)
                    cell.qualityFrame = quality
                    quality:SetSize(10, 10)
                    quality:SetPoint("TOPLEFT", 1, -1)
                    quality:EnableMouse(false)
                    quality:SetFrameLevel(border:GetFrameLevel() + 1)
                    cell.qualityIcon = quality:CreateTexture(nil, "OVERLAY")
                    cell.qualityIcon:SetSize(10, 10)
                    cell.qualityIcon:SetPoint("TOPLEFT", 0, 0)
                    cell.qualityDigit = text(quality, 10)
                    cell.qualityDigit:SetSize(10, 10)
                    cell.qualityDigit:SetPoint("TOPLEFT", 0, 0)
                    cell.qualityDigit:SetFont(env.STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", 10, "OUTLINE")
                    cell.statBacking = border:CreateTexture(nil, "ARTWORK")
                    cell.statBacking:SetSize(16, 16)
                    cell.statBacking:SetPoint("CENTER", 0, -2)
                    cell.statBacking:SetColorTexture(0, 0, 0, 0.65)
                    cell.statLetter = text(border)
                    cell.statLetter:SetPoint("CENTER", 0, -2)
                    cell.statLetter:SetJustifyH("CENTER")
                    cell.statLetter:SetFont(env.STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", 14, "OUTLINE")
                    local badge = env.CreateFrame("Frame", nil, border)
                    cell.enchantBadge = badge
                    badge:SetSize(9, 11)
                    badge:SetPoint("TOPRIGHT", -1, -1)
                    badge:EnableMouse(false)
                    badge.backing = badge:CreateTexture(nil, "BACKGROUND")
                    badge.backing:SetAllPoints()
                    badge.backing:SetColorTexture(0, 0, 0, 0.8)
                    badge.label = text(badge, 9)
                    badge.label:SetAllPoints()
                    badge.label:SetJustifyH("CENTER")
                    badge.label:SetText("E")
                    badge.label:SetTextColor(0.2, 1, 0.3)
                    border:Hide()
                    cell.itemIcon:Hide()
                    quality:Hide()
                    cell.qualityIcon:Hide()
                    cell.qualityDigit:Hide()
                    cell.statBacking:Hide()
                    cell.statLetter:Hide()
                    badge:Hide()
                end
                local function enterCell(widget)
                    if not nativeMember(w, w.nativeSlot and w.nativeSlot.generation) then
                        return
                    end
                    local origin = beginHover(widget, w)
                    if native and not native.disabled then
                        cell.nativeHover = origin
                    end
                    if retainedTooltip(widget, origin) then
                        return
                    end
                    if not hoverReady(origin) then
                        abortHover(widget, origin)
                        return
                    end
                    local r = origin.row
                    if not r then
                        return
                    end
                    local down = diagnostics()
                    if not hoverReady(origin) then
                        abortHover(widget, origin)
                        return
                    end
                    if
                        not down
                        and not (r.notApplicableColumns and r.notApplicableColumns[col])
                        and (
                            col == I.Moxie
                            or col == I.Unspent
                            or col == I.LastUpdated
                            or col == I.Stat
                            or col == I.Enchant
                        )
                    then
                        if env.GameTooltip then
                            env.GameTooltip:ClearLines()
                            if hoverReady(origin) then
                                env.GameTooltip:Hide()
                            else
                                abortHover(widget, origin)
                            end
                        end
                        return
                    end
                    local role = roleColumns[col]
                    local gear = role and r.gear[role] or ((col == I.Stat or col == I.Enchant) and r.gear.tool)
                    local lines = gear and gear.tooltip
                        or { r.cells[I.Name] .. "-" .. r.cells[I.Realm], r.cells[I.Profession], unpack(r.tooltip) }
                    local summary = role and gear.summaryTooltip or r.cellTooltips[col]
                    if col == I.Concentration and down and not r.notApplicableColumns[col] then
                        -- Transient diagnostic presentation only. Shift does not
                        -- read the clock or estimate, nor append to cached rows.
                        local detail = {}
                        for _, line in ipairs(lines) do
                            detail[#detail + 1] = line
                        end
                        detail[#detail + 1] =
                            "Approximate; assumes no spending and unchanged recharge rate. Not a live read."
                        lines = detail
                    end
                    if col == I.Concentration and not down and not r.notApplicableColumns[col] then
                        local ok, now = pcall(function()
                            return collector:Now()
                        end)
                        if not hoverReady(origin) then
                            abortHover(widget, origin)
                            return
                        end
                        if not ok then
                            now = nil
                        end
                        local built, fresh = pcall(V.ConcentrationTooltip, origin.row, now)
                        if not hoverReady(origin) then
                            abortHover(widget, origin)
                            return
                        end
                        if built and type(fresh) == "table" then
                            summary = fresh
                        end
                    end
                    focusedTooltip(widget, summary, lines, role and gear.link, down, nil, origin)
                end
                cell:SetScript("OnEnter", enterCell)
                if native then
                    cell.nativeEnter = enterCell
                end
                cell:SetScript("OnLeave", function()
                    if native and not native.disabled then
                        return nativeLeave(cell)
                    end
                    if w.nativeSlot and not nativeMember(w, w.nativeSlot.generation) then
                        return
                    end
                    if
                        native
                        and not native.disabled
                        and (not cell.nativeHover or not hoverCurrent(cell.nativeHover))
                    then
                        return
                    end
                    if env.GameTooltip then
                        env.GameTooltip:Hide()
                    end
                end)
                -- Propagate selection without intercepting tooltip hover.
                cell:SetScript("OnMouseDown", function(_, mouse)
                    local binding = w.nativeSlot and w.nativeSlot.generation
                    if not nativeMember(w, binding) then
                        return
                    end
                    if not self:ActionsReady() then
                        return
                    end
                    if not nativeMember(w, binding) then
                        return
                    end
                    local version = buildVersion
                    self.selected = w.row
                    self:Render()
                    if not nativeMember(w, binding) then
                        return
                    end
                    if version ~= buildVersion or not self:ActionsReady() then
                        return
                    end
                    if col == I.Profession and mouse == "LeftButton" and w.row then
                        if combat() then
                            return
                        end
                        if version ~= buildVersion or not self:ActionsReady() then
                            return
                        end
                        if not self.details then
                            self.details = NS.Details.NewView(env, collector)
                        end
                        if version ~= buildVersion or not self:ActionsReady() then
                            return
                        end
                        local r = w.row
                        if
                            self.details:Open({
                                guid = r.guid,
                                id = r.id,
                                generation = r.generation,
                                archived = r.archived == true,
                            })
                        then
                            local detailsFrame = self.details.frame
                            if detailsFrame and type(detailsFrame.SetFrameStrata) == "function" then
                                pcall(detailsFrame.SetFrameStrata, detailsFrame, "DIALOG")
                                raise(detailsFrame)
                            end
                        end
                    end
                end)
                w.cells[col] = cell
                left = left + widths[col]
            end
            w.bars = {}
            for n = 1, 8 do
                local b = env.CreateFrame("StatusBar", nil, w.cells[I.Knowledge])
                b:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
                b:SetStatusBarColor(0.2, 0.65, 0.95)
                b:SetMinMaxValues(0, 1)
                b:SetSize(widths[I.Knowledge] - 6, 14)
                if native then
                    b.nativeTexture = init(b, "GetStatusBarTexture")
                end
                b.background = b:CreateTexture(nil, "BACKGROUND")
                b.background:SetAllPoints()
                b.background:SetColorTexture(0.15, 0.15, 0.15, 1)
                b.label = text(b, widths[I.Knowledge] - 6)
                b.label:SetAllPoints()
                b.label:SetJustifyH("CENTER")
                b:EnableMouse(true)
                local function enterTree(widget)
                    if not nativeMember(w, w.nativeSlot and w.nativeSlot.generation) then
                        return
                    end
                    local origin = beginHover(widget, w, b)
                    if native and not native.disabled then
                        b.nativeHover = origin
                    end
                    if retainedTooltip(widget, origin) then
                        return
                    end
                    if not hoverReady(origin) then
                        abortHover(widget, origin)
                        return
                    end
                    local tree = origin.tree
                    if tree then
                        focusedTooltip(widget, tree.summaryTooltip, tree.tooltip, nil, nil, true, origin)
                    end
                end
                b:SetScript("OnEnter", enterTree)
                if native then
                    b.nativeEnter = enterTree
                end
                b:SetScript("OnLeave", function()
                    if native and not native.disabled then
                        return nativeLeave(b)
                    end
                    if w.nativeSlot and not nativeMember(w, w.nativeSlot.generation) then
                        return
                    end
                    if native and not native.disabled and (not b.nativeHover or not hoverCurrent(b.nativeHover)) then
                        return
                    end
                    if env.GameTooltip then
                        env.GameTooltip:Hide()
                    end
                end)
                w.bars[n] = b
            end
            return w
        end
        for i = 1, native and 16 or G.pageRows do
            local w = makeRow(native and native.canvas or self.viewport, i)
            if native then
                local slot = { widget = w, index = i, generation = 0, used = 0 }
                w.nativeSlot = slot
                native.pool[i] = slot
                init(w, "Hide")
            else
                self.widgets[i] = w
            end
        end
        self.empty = text(self.viewport, G.contentWidth - 8)
        self.empty:SetPoint("TOPLEFT", 4, -4)
        self.empty:SetText(
            "No snapshot. Log into each alt and open its own supported Midnight profession; "
                .. "/ca scan to refresh. No snapshot does not mean no profession."
        )
        self.selectionArea = env.CreateFrame("Frame", nil, frame)
        self.selectionArea:SetSize(G.contentWidth, 14)
        self.selection = text(self.selectionArea, G.contentWidth)
        self.selection:SetAllPoints()
        self.selectionArea:EnableMouse(true)
        self.selectionArea:SetScript("OnEnter", function(w)
            tooltip(w, { self.selectionFull or "" })
        end)
        self.selectionArea:SetScript("OnLeave", function()
            if env.GameTooltip then
                env.GameTooltip:Hide()
            end
        end)
        local retire = button(frame, "Retire selected", 120, function()
            self:Lifecycle("retire")
        end)
        retire:SetPoint("BOTTOMLEFT", G.margin, 32)
        local del = button(frame, "Delete generation", 145, function()
            self:Lifecycle("delete")
        end)
        del:SetPoint("LEFT", retire, "RIGHT", 6, 0)
        local dc = button(frame, "Delete character", 145, function()
            self:Lifecycle("delete", true)
        end)
        dc:SetPoint("LEFT", del, "RIGHT", 6, 0)
        self.footer = { retire, del, dc }
        self.rowRange = initialText(frame, 280)
        init(self.rowRange, "SetPoint", "BOTTOMRIGHT", -(G.margin + 16), 32)
        init(self.rowRange, "SetJustifyH", "RIGHT")
        self.confirmPanel = env.CreateFrame("Frame", nil, frame, "BackdropTemplate")
        self.confirmPanel:SetSize(G.contentWidth, 22)
        self.confirmPanel:SetPoint("BOTTOM", 0, 6)
        self.confirmPanel:SetFrameLevel(frame:GetFrameLevel() + 20)
        self.confirmPanel:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8" })
        self.confirmPanel:SetBackdropColor(0.08, 0.08, 0.08, 1)
        self.confirmText = text(self.confirmPanel, G.contentWidth - 190)
        self.confirmText:SetPoint("LEFT", 5, 0)
        self.confirmPanel:EnableMouse(true)
        self.confirmPanel:SetScript("OnEnter", function(w)
            tooltip(w, { self.confirmation and self.confirmation.label or "" })
        end)
        self.confirmPanel:SetScript("OnLeave", function()
            if env.GameTooltip then
                env.GameTooltip:Hide()
            end
        end)
        local yes = button(self.confirmPanel, "Confirm", 80, function()
            self:FinishConfirmation(true)
        end)
        yes:SetPoint("RIGHT", -90, 0)
        local no = button(self.confirmPanel, "Cancel", 80, function()
            self:FinishConfirmation(false)
        end)
        no:SetPoint("LEFT", yes, "RIGHT", 5, 0)
        self.confirmButtons = { yes, no }
        self:Layout()
        self.confirmPanel:Hide()
        frame:Hide()
        return true
    end
    -- Native movement consumes only detached prepared rows. Full source audits
    -- remain on direct reconciliation, publication and the due timer.
    local function flatOptions(options)
        local ok, result = pcall(function()
            if type(options) ~= "table" or getmetatable(options) then
                return
            end
            local out, n = {}, 0
            for k, v in next, options do
                n = n + 1
                if
                    n > 16
                    or (type(k) ~= "string" and type(k) ~= "number")
                    or (type(k) == "number" and not C.Finite(k))
                    or (type(v) ~= "string" and type(v) ~= "number" and type(v) ~= "boolean")
                    or (type(v) == "number" and not C.Finite(v))
                then
                    return
                end
                out[k] = v
            end
            return out
        end)
        return ok and result or nil
    end
    local function flatEqual(options, values)
        local ok, result = pcall(function()
            if type(options) ~= "table" or getmetatable(options) then
                return false
            end
            local count = 0
            for k, v in next, options do
                count = count + 1
                if count > 16 or values[k] ~= v then
                    return false
                end
            end
            for k, v in next, values do
                if rawget(options, k) ~= v then
                    return false
                end
            end
            return true
        end)
        return ok and result
    end
    local function nativeOwner()
        local o = {
            native = native,
            version = buildVersion,
            render = renderVersion,
            rows = uiState.rows,
            completed = uiState.completed,
            context = uiState.completed and uiState.completed.context,
            db = collector.db,
            fresh = collector.fresh,
            serial = collector.serial,
            revision = collector.revision,
            storeRevision = S.Revision(collector.db),
            options = uiState.options,
            frame = uiState.frame,
            roster = uiState.widgets,
            retained = uiState.retained,
            publishing = uiState.publishing,
            job = uiState.buildJob,
            pool = native.pool,
            canvas = native.canvas,
            viewport = uiState.viewport,
            movement = native.movement,
            rosterGeneration = native.rosterGeneration,
            hover = hoverVersion,
        }
        o.values = flatOptions(o.options)
        if native.disabled then
            o.retiring = true
        end
        return o
    end
    local function sameNativeSource(a, b)
        return a
            and b
            and a.native == b.native
            and a.version == b.version
            and a.render == b.render
            and a.rows == b.rows
            and a.completed == b.completed
            and a.context == b.context
            and a.db == b.db
            and a.fresh == b.fresh
            and a.serial == b.serial
            and a.revision == b.revision
            and a.storeRevision == b.storeRevision
            and a.options == b.options
            and ((a.values and b.values and flatEqual(a.values, b.values)) or (a.values == nil and b.values == nil))
            and a.frame == b.frame
            and a.retained == b.retained
            and a.publishing == b.publishing
            and a.job == b.job
            and a.viewport == b.viewport
            and a.pool == b.pool
            and a.canvas == b.canvas
    end
    local function nativeOwned(o)
        return o
            and native == o.native
            and (not native.disabled or o.retiring)
            and buildVersion == o.version
            and renderVersion == o.render
            and uiState.rows == o.rows
            and uiState.completed == o.completed
            and uiState.frame == o.frame
            and uiState.widgets == o.roster
            and collector.db == o.db
            and collector.fresh == o.fresh
            and collector.serial == o.serial
            and collector.revision == o.revision
            and uiState.options == o.options
            and (not o.values or flatEqual(uiState.options, o.values))
            and uiState.retained == o.retained
            and uiState.publishing == o.publishing
            and uiState.buildJob == o.job
            and native.pool == o.pool
            and native.canvas == o.canvas
            and uiState.viewport == o.viewport
            and native.movement == o.movement
            and native.rosterGeneration == o.rosterGeneration
            and (o.ignoreHover or hoverVersion == o.hover)
            and (o.retiring or uiState.viewport == native.viewport)
            and (not o.operation or native.operation == o.operation and nativeBusy == o.operation)
    end
    local function nativeScope(o)
        return o
            and native == o.native
            and not native.disabled
            and buildVersion == o.version
            and renderVersion == o.render
            and uiState.rows == o.rows
            and uiState.completed == o.completed
            and uiState.frame == o.frame
            and uiState.widgets == o.roster
            and native.pool == o.pool
            and native.canvas == o.canvas
            and native.movement == o.movement
            and native.rosterGeneration == o.rosterGeneration
            and hoverVersion == o.hover
    end
    local function nativeGuard(o)
        if o and o.scrollPermit then
            -- Passive ready movement is certified at entry and publication, not
            -- around each font/colour write. This permit belongs to ONE captured
            -- operation; it is never inherited by a new owner or full paint.
            assert(
                o.scrollPermit == o.operation
                    and native == o.native
                    and not native.disabled
                    and native.operation == o.operation
                    and nativeBusy == o.operation
                    and buildVersion == o.version
                    and renderVersion == o.render
                    and collector.db == o.db
                    and uiState.frame == o.frame
                    and uiState.rows == o.rows
                    and uiState.completed == o.completed
                    and uiState.widgets == o.roster
                    and uiState.buildJob == o.job
                    and uiState.retained == o.retained
                    and uiState.publishing == o.publishing
                    and native.movement == o.movement
                    and native.rosterGeneration == o.rosterGeneration
                    and hoverVersion == o.hover,
                "Retired ready movement"
            )
            return
        end
        assert(nativeOwned(o), "Retired native owner")
        if o.retiring and not S.IsHandle(o.db) then
            assert(S.Check(o.db) == o.db, "Rejected legacy migration source")
        elseif not o.retained and o.completed then
            assert(matches(o.context), "Changed native context")
        else
            assert(validSource(o.db), "Rejected native source")
        end
        assert(nativeOwned(o), "Retired native validation")
        assert(S.Revision(o.db) == o.storeRevision, "Changed native revision")
        assert(nativeOwned(o), "Retired native revision")
    end
    local apiFailure = {}
    local function capability(ok)
        if not ok then
            error(apiFailure, 0)
        end
    end
    local function nativeEqual(o, value, expected, numeric)
        nativeGuard(o)
        local ok, equal = pcall(function()
            return (not numeric or C.Finite(value)) and value == expected
        end)
        nativeGuard(o)
        capability(ok and equal)
    end
    local nativeGroups = { SetValue = "value", SetSize = "size", SetWidth = "size", SetHeight = "size" }
    local function nativeCall(o, w, method, ...)
        nativeGuard(o)
        if o.paintSlot then
            assert(
                o.paintSlot.widget.row == o.paintRow and o.paintSlot.generation == o.paintGeneration,
                "Changed native binding"
            )
        end
        if w == o.native.viewport and o.native.methods[method] then
            capability(w[method] == o.native.methods[method])
        end
        local fn = w[method]
        capability(type(fn) == "function")
        local group = setterGroups[method] or nativeGroups[method]
        local entry = group and o.paintDisplay and setting(method, fn, ...)
        local values = o.paintDisplay and o.paintDisplay[w]
        if entry and o.reuseDisplay and values and sameSetting(values[group], entry) then
            return
        end
        local previous = o.native.boundary
        o.native.boundary = o
        local hover = hoverVersion
        local ok, result = pcall(fn, w, ...)
        if o.native.boundary == o then
            o.native.boundary = previous
        end
        if w == env.GameTooltip and method == "Hide" and not nativeOwned(o) then
            local newer = o.native.hover
            if
                newer
                and newer.invocation > hover
                and hoverCurrent(newer)
                and type(newer.widget.nativeEnter) == "function"
            then
                -- An older native Hide may resume AFTER a newer tooltip was
                -- published. Replay only that exact still-current owned hover
                -- through its existing fully guarded handler, never old content.
                pcall(newer.widget.nativeEnter, newer.widget)
            end
        end
        nativeGuard(o)
        if o.paintSlot then
            assert(
                o.paintSlot.widget.row == o.paintRow and o.paintSlot.generation == o.paintGeneration,
                "Changed native binding"
            )
        end
        capability(ok)
        if o.native.fault then
            error(apiFailure, 0)
        end
        if group and o.paintDisplay then
            if not values then
                values = {}
                o.paintDisplay[w] = values
            end
            values[group] = (result == nil or result == true) and entry or nil
        end
        return result
    end
    nativeLeave = function(widget)
        local h = widget.nativeHover
        if not h or not hoverCurrent(h) then
            return
        end
        local o = nativeOwner()
        if env.GameTooltip then
            pcall(nativeCall, o, env.GameTooltip, "Hide")
        end
    end
    nativeFallback = function(o, reason, preparing)
        if not preparationCurrent(preparing) then
            return false
        end
        if not nativeOwned(o) then
            return false
        end
        local n = o.native
        if n.migrating then
            return false
        end
        local lifecycleOwner = preparing
            or { version = buildVersion, render = renderVersion, hover = hoverVersion, scroll = scrollRequest }
        -- Capability retirement is not physical migration. Publish only private
        -- pending state before the FIRST callback, so a newer view cannot enter
        -- legacy-ready interaction while its rows still belong to the canvas.
        n.pendingMigration = true
        n.physicalDirty = true
        n.capabilityRetired = reason == nil
        n.declineReason = reason
        n.disabled = true
        o.retiring = true
        n.request = nil
        n.expected = nil
        n.fault = nil
        continuity = nil
        lastPaint = nil
        readyScroll = nil
        setterLedger = nil
        o.paintSlot = nil
        o.paintDisplay = nil
        o.reuseDisplay = nil
        local operation = {}
        n.operation = operation
        nativeBusy = operation
        o.operation = operation
        n.migrating = operation
        local returned, result = pcall(function()
            local ok = pcall(function()
                nativeGuard(o)
                local blocked = combat()
                nativeGuard(o)
                capability(not blocked)
                nativeCall(o, n.canvas, "Hide")
                nativeCall(o, n.viewport, "Hide")
                nativeGuard(o)
                local viewport = n.fallbackViewport or env.CreateFrame("Frame", nil, uiState.frame)
                nativeGuard(o)
                n.fallbackViewport = viewport
                nativeCall(o, viewport, "SetSize", G.contentWidth, math.min(12, math.max(1, #(o.rows or {}))) * 28)
                nativeCall(o, viewport, "SetPoint", "TOPLEFT", G.margin, -G.viewportTop)
                nativeCall(o, viewport, "EnableMouseWheel", true)
                nativeCall(o, viewport, "SetScript", "OnMouseWheel", function(_, delta)
                    queueScroll(delta, true)
                end)
                local roster = {}
                for i, slot in ipairs(n.pool) do
                    nativeCall(o, slot.widget, "Hide")
                    if i <= 12 then
                        nativeCall(o, slot.widget, "SetParent", viewport)
                        capability(nativeCall(o, slot.widget, "GetParent") == viewport)
                        nativeCall(o, slot.widget, "ClearAllPoints")
                        nativeCall(o, slot.widget, "SetPoint", "TOPLEFT", 0, -(i - 1) * 28)
                        roster[i] = slot.widget
                    end
                end
                nativeCall(o, uiState.scrollbar, "ClearAllPoints")
                nativeCall(o, uiState.scrollbar, "SetPoint", "TOPLEFT", viewport, "TOPRIGHT", 4, 0)
                nativeCall(o, uiState.empty, "SetParent", viewport)
                nativeCall(o, viewport, "Show")
                capability(nativeCall(o, viewport, "GetParent") == uiState.frame)
                capability(nativeCall(o, viewport, "IsShown") == true)
                nativeGuard(o)
                uiState.viewport = viewport
                uiState.widgets = roster
                n.unsafe = nil
                for i, slot in ipairs(n.pool) do
                    slot.legacy = i <= 12
                end
            end)
            writeEpoch = writeEpoch + 1
            if n.operation ~= operation then
                return false
            end
            if not ok then
                -- Keep the original pool AND roster until containment finishes. A
                -- failed ancestor Hide must not prevent independent safe attempts on
                -- the other ancestors or partially reparented physical rows.
                local function current()
                    return n.operation == operation
                        and nativeBusy == operation
                        and nativeOwned(o)
                        and preparationCurrent(preparing)
                end
                local function effect(widget, method, ...)
                    if not current() then
                        return
                    end
                    pcall(nativeCall, o, widget, method, ...)
                    -- nativeCall validates the exact owner/root before AND after
                    -- even a throwing effect. Never continue over a newer owner.
                    return current()
                end
                local function hidden(widget)
                    local seen = {}
                    for _ = 1, 8 do
                        if not current() or seen[widget] then
                            return false
                        end
                        seen[widget] = true
                        local success, shown = pcall(nativeCall, o, widget, "IsShown")
                        if not current() or not success or type(shown) ~= "boolean" then
                            return false
                        end
                        if not shown then
                            return true
                        end
                        local innerSuccess, parent = pcall(nativeCall, o, widget, "GetParent")
                        if not current() or not innerSuccess or parent == nil then
                            return false
                        end
                        widget = parent
                    end
                    return false
                end
                if current() then
                    n.unsafe = true
                    n.containing = operation
                    effect(n.canvas, "Hide")
                    effect(n.viewport, "Hide")
                    if n.fallbackViewport then
                        effect(n.fallbackViewport, "Hide")
                    end
                    for _, slot in ipairs(n.pool) do
                        if not current() then
                            break
                        end
                        local w = slot.widget
                        effect(w, "Hide")
                        effect(w.cells[I.Name].currentDot, "SetShown", false)
                        effect(w.cells[I.Concentration].estimate, "SetShown", false)
                        local label = slot.row and slot.row.cells[I.Concentration]
                        label = type(label) == "string" and label:gsub("|cffffbb00!|r", "|cff999999!|r") or "?"
                        effect(w.cells[I.Concentration].label, "SetText", label)
                    end
                    local contained = true
                    for _, slot in ipairs(n.pool) do
                        if not current() then
                            contained = false
                            break
                        end
                        if not hidden(slot.widget) then
                            contained = false
                        end
                    end
                    if not contained and current() then
                        effect(uiState.frame, "Hide")
                    end
                end
                local retained = current()
                if n.containing == operation then
                    n.containing = nil
                end
                if n.operation == operation then
                    n.operation = nil
                    o.operation = nil
                end
                if nativeBusy == operation then
                    nativeBusy = false
                end
                if retained and nativeOwned(o) then
                    local cleanupOwner = preparing
                        or {
                            version = buildVersion,
                            render = renderVersion,
                            hover = hoverVersion,
                            scroll = scrollRequest,
                        }
                    ownedCall("Retain", cleanupOwner, nil, "viewport unavailable; leave combat and Refresh to retry")
                end
                -- Never discard ownership just because containment APIs failed. The
                -- unsafe flag disables actions/painting and permits an explicit retry.
                return false
            end
            n.operation = nil
            o.operation = nil
            if nativeBusy == operation then
                nativeBusy = false
            end
            n.migrated = true
            n.pendingMigration = false
            n.physicalDirty = false
            if n.migrating == operation then
                n.migrating = nil
            end
            if not preparationCurrent(lifecycleOwner) then
                return false
            end
            ownedCall(
                "Retain",
                lifecycleOwner,
                nil,
                reason or "native viewport unavailable; showing last observed values"
            )
            if not preparationCurrent(lifecycleOwner) then
                return false
            end
            return ownedCall("Render", lifecycleOwner)
        end)
        writeEpoch = writeEpoch + 1
        -- An old continuation may resume native effects after a newer source
        -- publication. Invalidate PHYSICAL reuse only; never retire that view or
        -- erase its selection, status, context or newly qualified input.
        if
            not returned
            or result ~= true
            or not preparationCurrent(lifecycleOwner)
            or uiState.rows ~= o.rows
            or uiState.completed ~= o.completed
            or collector.db ~= o.db
            or collector.fresh ~= o.fresh
            or collector.serial ~= o.serial
            or collector.revision ~= o.revision
            or uiState.options ~= o.options
            or (o.values and not flatEqual(uiState.options, o.values))
        then
            n.pendingMigration = true
            n.physicalDirty = true
        end
        if n.migrating == operation then
            n.migrating = nil
        end
        if n.operation == operation then
            n.operation = nil
            o.operation = nil
        end
        if n.containing == operation then
            n.containing = nil
        end
        if nativeBusy == operation then
            nativeBusy = false
        end
        if not returned then
            error(result, 0)
        end
        return result
    end
    local function nativeEvidence(o, r, full)
        nativeGuard(o)
        local token = S.Token(o.db, r.guid, r.id)
        nativeGuard(o)
        local e = readyScroll and readyScroll.evidence[r]
        if full then
            local g, why = S.Active(o.db, r.guid, r.id)
            nativeGuard(o)
            assert(not (type(why) == "string" and why:find("Storage rejected:", 1, true)), "Invalid native active row")
            local cap = activeIdentity(g, r)
            local p = g and provenance(g)
            e = {
                guid = r.guid,
                id = r.id,
                generation = r.generation,
                family = r.professionFamily,
                token = token,
                eligible = cap and true or false,
                concentration = cap and cap.concentration,
                provenance = cap and p and rowProvenance(r, p) and p or nil,
            }
        end
        assert(
            e
                and e.guid == r.guid
                and e.id == r.id
                and e.generation == r.generation
                and e.family == r.professionFamily
                and e.token == token
                and token,
            "Changed native row evidence"
        )
        return e
    end
    local function nativeConcentration(r, now, retained, kept)
        local replacement = kept and kept.cell
        local value = replacement and replacement.value or r.concentrationValue
        local ratio, red, green, blue = Dashboard.ConcentrationProgress(value)
        local label = type(value) == "table"
                and C.Integer(value.quantity, 0)
                and (
                    tostring(value.quantity)
                    .. "/" -- Keep the capacity predicate after the observed quantity.
                    .. (C.Integer(value.maxQuantity, 1) and tostring(value.maxQuantity) or "?")
                )
            or "?"
        if r.notApplicableColumns[I.Concentration] then
            label = "—"
        end
        local gain
        if replacement and replacement.ready then
            ratio, red, green, blue = replacement.ratio, replacement.red, replacement.green, replacement.blue
            label = replacement.label
            gain = kept.estimate and replacement.gain or nil
        elseif replacement or not retained and not r.archived and not r.notApplicableColumns[I.Concentration] then
            local at = replacement and replacement.provenance.observedAt or r.concentrationState.observedAt
            local estimate = V.ConcentrationEstimate(value, at, now)
            if estimate and estimate.quantity > value.quantity and ratio then
                gain = math.min(1 - ratio, (estimate.quantity - value.quantity) / value.maxQuantity)
                if gain > 0 then
                    label = "~" .. estimate.quantity .. "/" .. estimate.maxQuantity
                else
                    gain = nil
                end
            end
        end
        if kept and kept.estimate then
            local at = replacement and replacement.provenance.observedAt
                or kept.paint.provenance and kept.paint.provenance.observedAt
            if not C.Integer(now, 0) or not C.Integer(at, 0) or now < at then
                kept.estimate = false
                kept.paint.estimate = false
                gain = nil
                label = tostring(value.quantity) .. "/" .. tostring(value.maxQuantity)
                if replacement then
                    replacement.painted = nil
                end
            end
        end
        if replacement then
            replacement.ratio, replacement.red, replacement.green, replacement.blue = ratio, red, green, blue
            replacement.label = label
            replacement.gain = gain
            replacement.ready = true
            kept.estimate = gain ~= nil
        end
        return { ratio = ratio, red = red, green = green, blue = blue, label = label, gain = gain }
    end
    local function nativeCell(o, slot, cell)
        local previous = slot.cell
        if
            o.reuseDisplay
            and previous
            and previous.ratio == cell.ratio
            and previous.red == cell.red
            and previous.green == cell.green
            and previous.blue == cell.blue
            and previous.label == cell.label
            and previous.gain == cell.gain
        then
            return
        end
        local w = slot.widget.cells[I.Concentration]
        nativeCall(o, w.label, "SetText", cell.label)
        nativeCall(o, w.label, "SetShown", true)
        nativeCall(o, w.bar, "SetStatusBarColor", cell.red, cell.green, cell.blue)
        nativeCall(o, w.bar, "SetValue", cell.ratio or 0)
        nativeCall(o, w.nativeTexture, "SetShown", cell.ratio ~= nil)
        if cell.gain then
            nativeCall(o, w.estimate, "ClearAllPoints")
            nativeCall(o, w.estimate, "SetPoint", "LEFT", w.bar, "LEFT", cell.ratio * 92, 0)
            nativeCall(o, w.estimate, "SetSize", cell.gain * 92, 14)
            nativeCall(o, w.estimate, "SetColorTexture", 0.10, 0.90, 1, 1)
        else
            nativeCall(o, w.estimate, "ClearAllPoints")
        end
        nativeCall(o, w.estimate, "SetShown", cell.gain ~= nil)
    end
    local function nativePaint(o, slot, r, e, now, kept, cellOnly)
        local w = slot.widget
        local cellState = nativeConcentration(r, now, o.retained or o.job ~= nil, kept)
        nativeGuard(o)
        local painted = {
            widget = w,
            row = r,
            guid = r.guid,
            id = r.id,
            generation = r.generation,
            family = r.professionFamily,
            provenance = e.provenance,
        }
        if cellOnly then
            nativeCell(o, slot, cellState)
            painted.dot = slot.paint and slot.paint.dot
            painted.dotLeft = slot.paint and slot.paint.dotLeft
            painted.nameWidth = slot.paint and slot.paint.nameWidth
            painted.dotWidth = 8
            painted.dotHeight = 14
        else
            for col, cell in ipairs(w.cells) do
                local value = r.cells[col] or ""
                if col == I.Skill then
                    local ratio, red, green, blue = Dashboard.SkillProgress(r.skill)
                    if ratio == nil then
                        value = (value:match("^(|c%x+!|r%s*)") or "") .. "?"
                    end
                    nativeCall(o, cell.bar, "SetStatusBarColor", red, green, blue)
                    nativeCall(o, cell.bar, "SetValue", ratio or 0)
                    nativeCall(o, cell.nativeTexture, "SetShown", ratio ~= nil)
                end
                if col == I.Name then
                    value = clean(value)
                end
                if o.retained then
                    value = value:gsub("|cffffbb00!|r", "|cff999999!|r")
                end
                if col ~= I.Concentration then
                    nativeCall(o, cell.label, "SetText", value)
                end
                nativeCall(o, cell.label, "SetShown", not cell.hiddenColumn)
                if col == I.Moxie then
                    nativeCall(o, cell.label, "SetTextColor", moxieRGB(r, o.retained))
                elseif col == I.Name then
                    nativeCall(
                        o,
                        cell.label,
                        "SetTextColor",
                        classRGB(env, r.classToken, function()
                            nativeGuard(o)
                        end)
                    )
                else
                    nativeCall(o, cell.label, "SetTextColor", 1, 1, 1)
                end
                nativeCall(o, cell.fill, "SetColorTexture", 0, 0, 0, 0)
                if col == I.Name then
                    if kept and kept.dot then
                        for _, key in ipairs({ "dot", "dotLeft", "nameWidth", "dotWidth", "dotHeight" }) do
                            painted[key] = kept.paint[key]
                        end
                    else
                        -- Ready-view identity matches the legacy renderer, including
                        -- archived rows belonging to the current GUID. This is NOT
                        -- freshness: only eligible active generations may LEND it.
                        local marked = not o.retained
                            and not o.job
                            and r.isCurrentCharacter == true
                            and r.guid == o.values.currentPlayerGUID
                        local width = 96
                        nativeCall(o, cell.label, "SetWidth", marked and 96 or 106)
                        if marked then
                            nativeGuard(o)
                            local ok, result = pcall(cell.label.GetStringWidth, cell.label)
                            nativeGuard(o)
                            if ok and C.Finite(result) then
                                width = math.max(0, math.min(96, result))
                            end
                        end
                        nativeCall(o, cell.currentDot, "SetText", marked and "•" or "")
                        nativeCall(o, cell.currentDot, "ClearAllPoints")
                        nativeCall(
                            o,
                            cell.currentDot,
                            "SetPoint",
                            "LEFT",
                            cell.label,
                            "LEFT",
                            marked and width + 2 or 2,
                            0
                        )
                        nativeCall(o, cell.currentDot, "SetShown", marked)
                        painted.dot = marked and e.eligible or false
                        painted.dotLeft = marked and width + 2 or 2
                        painted.nameWidth = marked and 96 or 106
                        painted.dotWidth = 8
                        painted.dotHeight = 14
                    end
                end
                local role = roleColumns[col]
                local gear = role and r.gear[role]
                if gear then
                    local exists = gear.exists == true
                    local icon = exists and C.Integer(gear.icon, 1)
                    nativeCall(
                        o,
                        cell.label,
                        "SetText",
                        gear.notApplicable and "—" or gear.empty and "" or icon and "" or "?"
                    )
                    nativeCall(o, cell.itemBorder, "SetShown", exists)
                    local color = gear.borderColor or gear.rarityColor or { 0.45, 0.50, 0.58 }
                    nativeCall(o, cell.itemBorder, "SetBackdropBorderColor", color[1], color[2], color[3], 1)
                    nativeCall(o, cell.itemIcon, "SetTexture", icon and gear.icon or "")
                    nativeCall(o, cell.itemIcon, "SetShown", icon == true)
                    local atlas = exists and gear.qualityAtlas
                    if atlas then
                        nativeCall(o, cell.qualityIcon, "SetAtlas", atlas)
                    else
                        nativeCall(o, cell.qualityIcon, "SetTexture", "")
                    end
                    nativeCall(o, cell.qualityIcon, "SetShown", atlas ~= nil and atlas ~= false)
                    local rank = exists and C.Integer(gear.rank, 1) and gear.rank <= 5
                    nativeCall(o, cell.qualityDigit, "SetText", rank and tostring(gear.rank) or "")
                    nativeCall(o, cell.qualityDigit, "SetShown", rank == true and not atlas)
                    nativeCall(
                        o,
                        cell.qualityFrame,
                        "SetShown",
                        exists and (rank == true or (atlas ~= nil and atlas ~= false))
                    )
                    local letter = role == "tool" and exists and gear.toolLetter or nil
                    nativeCall(
                        o,
                        cell.statLetter,
                        "SetFont",
                        env.STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF",
                        14,
                        "OUTLINE"
                    )
                    nativeCall(o, cell.statLetter, "SetText", letter or "")
                    nativeCall(o, cell.statLetter, "SetTextColor", 1, 1, 1)
                    nativeCall(o, cell.statLetter, "SetShown", letter ~= nil)
                    nativeCall(o, cell.statBacking, "SetShown", letter ~= nil)
                    nativeCall(o, cell.enchantBadge, "SetShown", exists and gear.enchanted == true)
                end
            end
            for n, b in ipairs(w.bars) do
                local t = r.trees[n]
                b.tree = t
                if t then
                    nativeCall(o, b, "SetStatusBarColor", D.TreeRGB(r.id, t.id))
                    local width = (widths[I.Knowledge] - 4) / math.max(1, #r.trees) - 2
                    if not o.reuseDisplay or slot.treeCount ~= #r.trees then
                        nativeCall(o, b, "ClearAllPoints")
                        nativeCall(o, b, "SetPoint", "LEFT", (n - 1) * (width + 2), 0)
                        nativeCall(o, b, "SetWidth", width)
                        nativeCall(o, b.label, "SetWidth", width)
                    end
                    nativeCall(o, b, "SetValue", t.ratio or 0)
                    nativeCall(o, b.nativeTexture, "SetShown", t.ratio ~= nil)
                    nativeCall(o, b.label, "SetText", t.purchased and (t.purchased .. "/" .. t.capacity) or "?")
                    nativeCall(o, b, "Show")
                else
                    nativeCall(o, b, "Hide")
                end
            end
            if kept and kept.estimate and not kept.cell then
                -- The accepted retained paint owns these physical decorations.
                cellState = slot.cell
            elseif not (kept and kept.cell and kept.cell.painted) then
                nativeCell(o, slot, cellState)
            end
            if kept and kept.cell then
                kept.cell.painted = true
            end
        end
        if cellState and cellState.gain then
            painted.estimate = true
            painted.label = cellState.label
            painted.estimateLeft = cellState.ratio * 92
            painted.estimateWidth = cellState.gain * 92
            painted.estimateHeight = 14
        end
        return painted, cellState
    end
    nativeRepair = function(target, owner)
        local n = native
        if not n or not n.disabled or n.migrating or nativeBusy or not preparationCurrent(owner) then
            return false
        end
        local o = nativeOwner()
        -- Recovery is not publication or lifecycle retirement. A current complete
        -- source must pass the same full audits; pending/hidden views stay gated.
        if not o.completed or o.retained or o.job then
            return false
        end
        local operation = {}
        n.migrating = operation
        n.operation = operation
        nativeBusy = operation
        o.operation = operation
        n.pendingMigration = true
        n.physicalDirty = true
        local ok = pcall(function()
            nativeGuard(o)
            local shown = nativeCall(o, uiState.frame, "IsShown")
            local blocked = combat()
            nativeGuard(o)
            assert(shown and not blocked, "Physical reconciliation deferred")
            local clockOK, clock = pcall(collector.Now, collector)
            nativeGuard(o)
            local numeric, valid = pcall(C.Integer, clock, 0)
            nativeGuard(o)
            assert(clockOK and numeric and valid, "Invalid recovery clock")
            hoverVersion = hoverVersion + 1
            o.hover = hoverVersion
            if owner then
                owner.hover = hoverVersion
            end
            if env.GameTooltip then
                nativeCall(o, env.GameTooltip, "Hide")
            end
            local function optionalHide(w)
                pcall(nativeCall, o, w, "Hide")
                nativeGuard(o) -- a broken retired ancestor is not a data certificate
            end
            optionalHide(n.canvas)
            optionalHide(n.viewport)
            local viewport = n.fallbackViewport
            if not viewport then
                viewport = env.CreateFrame("Frame", nil, uiState.frame)
                nativeGuard(o)
                n.fallbackViewport = viewport
            end
            nativeCall(o, viewport, "SetParent", uiState.frame)
            capability(nativeCall(o, viewport, "GetParent") == uiState.frame)
            nativeCall(o, viewport, "ClearAllPoints")
            nativeCall(o, viewport, "SetPoint", "TOPLEFT", G.margin, -G.viewportTop)
            local function guard()
                nativeGuard(o)
                assert(preparationCurrent(owner), "Retired recovery layout")
            end
            local function draw(w, method, ...)
                if w == o.viewport then
                    w = viewport
                end
                return nativeCall(o, w, method, ...)
            end
            local previous = dispatch.Layout
            local layoutOwner = {
                version = buildVersion,
                render = renderVersion,
                hover = hoverVersion,
                scroll = scrollRequest,
                queueIndependent = true,
            }
            local ticket = { owner = layoutOwner, permit = { draw = draw, guard = guard } }
            dispatch.Layout = ticket
            local laidOut, result = pcall(uiState.Layout, uiState, draw, guard)
            writeEpoch = writeEpoch + 1 -- An opaque wrapper may have resumed physical writes.
            if dispatch.Layout == ticket or dispatch.Layout == nil then
                dispatch.Layout = previous and not previous.consumed and previous or nil
            end
            guard()
            assert(laidOut and ticket.consumed and result ~= false, "Incomplete recovery layout")
            for column, header in ipairs(uiState.headers) do
                nativeCall(
                    o,
                    header.direction,
                    "SetText",
                    uiState.options.sortColumn == column and (uiState.options.sortDescending and "v" or "^") or ""
                )
            end
            nativeCall(o, viewport, "EnableMouseWheel", true)
            nativeCall(o, viewport, "SetScript", "OnMouseWheel", function(_, delta)
                queueScroll(delta, true)
            end)
            local roster = {}
            local targetOffset = boundedOffset(o.rows, target or uiState.offset)
            local binding = {}
            assert(o.values, "Unsupported recovery options")
            local candidate = { db = o.db, completed = o.completed, rows = o.rows, options = o.values, entries = {} }
            for i, slot in ipairs(n.pool) do
                local w = slot.widget
                nativeCall(o, w, "Hide")
                if i <= 12 then
                    nativeCall(o, w, "SetParent", viewport)
                    capability(nativeCall(o, w, "GetParent") == viewport)
                    nativeCall(o, w, "ClearAllPoints")
                    nativeCall(o, w, "SetPoint", "TOPLEFT", 0, -(i - 1) * 28)
                    roster[i] = w
                    local r = o.rows[targetOffset + i]
                    slot.generation = slot.generation + 1
                    slot.row = r
                    w.row = r
                    slot.display = nil
                    slot.epoch = nil
                    slot.paint = nil
                    slot.cell = nil
                    if r then
                        o.paintSlot = slot
                        o.paintRow = r
                        o.paintGeneration = slot.generation
                        local e = nativeEvidence(o, r, true)
                        local paint, cell = nativePaint(o, slot, r, e, clock)
                        o.paintSlot = nil
                        binding[i] = { slot = slot, row = r, generation = slot.generation, paint = paint, cell = cell }
                        nativeCall(
                            o,
                            w.bg,
                            "SetColorTexture",
                            1,
                            1,
                            1,
                            uiState.selected and uiState.selected.key == r.key and 0.16 or i % 2 == 0 and 0.045 or 0.015
                        )
                        nativeCall(o, w, "Show")
                        capability(nativeCall(o, w, "IsShown") == true)
                    end
                else
                    capability(nativeCall(o, w, "IsShown") == false)
                end
            end
            nativeCall(o, uiState.scrollbar, "ClearAllPoints")
            nativeCall(o, uiState.scrollbar, "SetPoint", "TOPLEFT", viewport, "TOPRIGHT", 4, 0)
            nativeCall(o, uiState.empty, "SetParent", viewport)
            nativeCall(o, uiState.empty, "SetShown", #o.rows == 0)
            scrollFeedback = operation
            nativeCall(o, uiState.scrollbar, "SetMinMaxValues", 0, math.max(0, #o.rows - 12))
            nativeCall(o, uiState.scrollbar, "SetValueStep", 1)
            nativeCall(o, uiState.scrollbar, "SetObeyStepOnDrag", true)
            nativeCall(o, uiState.scrollbar, "SetValue", targetOffset)
            local viewportHeight = G.rowHeight * uiState.visibleRows
            nativeCall(
                o,
                uiState.scrollThumb,
                "SetSize",
                12,
                math.max(18, math.min(viewportHeight, viewportHeight * G.pageRows / math.max(G.pageRows, #o.rows)))
            )
            nativeCall(o, uiState.scrollbar, "SetEnabled", #o.rows > 12)
            nativeCall(o, uiState.scrollbar, "SetShown", #o.rows > 12)
            if scrollFeedback == operation then
                scrollFeedback = nil
            end
            nativeCall(
                o,
                uiState.rowRange,
                "SetText",
                #o.rows == 0 and "No matching rows"
                    or (
                        "Rows "
                        .. (targetOffset + 1)
                        .. "–"
                        .. math.min(#o.rows, targetOffset + G.pageRows)
                        .. " of "
                        .. #o.rows
                    )
            )
            local selectionFull = uiState.selected
                    and (
                        "Selected: "
                        .. uiState.selected.name
                        .. " / " -- Preserve display concatenation order.
                        .. uiState.selected.profession
                        .. " / generation "
                        .. uiState.selected.generation
                    )
                or "Click a row to select a lifecycle scope; all actions require confirmation."
            nativeCall(o, uiState.selection, "SetText", clean(selectionFull))
            for i = 1, 3 do
                local b = uiState.footer[i]
                if type(b.SetEnabled) == "function" then
                    nativeCall(o, b, "SetEnabled", not o.retained and not o.publishing)
                end
            end
            nativeCall(o, viewport, "Show")
            capability(nativeCall(o, viewport, "IsShown") == true)
            capability(nativeCall(o, viewport, "GetParent") == uiState.frame)
            -- Recheck all physical parents after every callback-capable paint.
            for i, w in ipairs(roster) do
                capability(nativeCall(o, w, "GetParent") == viewport)
                capability(nativeCall(o, w, "IsShown") == (o.rows[targetOffset + i] ~= nil))
                local b = binding[i]
                if b then
                    local e = nativeEvidence(o, b.row, true)
                    local token = S.Token(o.db, b.row.guid, b.row.id)
                    nativeGuard(o)
                    assert(token and token == e.token, "Changed recovery paint token")
                    assert(
                        b.slot.generation == b.generation
                            and b.slot.row == b.row
                            and w.row == b.row
                            and o.rows[targetOffset + i] == b.row,
                        "Changed physical recovery binding"
                    )
                    local paint = b.paint
                    if not e.eligible then
                        paint.dot = false
                        paint.estimate = false
                    end
                    if
                        e.eligible
                        and e.concentration
                        and e.provenance
                        and rowProvenance(b.row, e.provenance)
                        and not b.row.notApplicableColumns[I.Concentration]
                        and C.Integer(e.provenance.observedAt, 0)
                        and clock >= e.provenance.observedAt
                    then
                        paint.provenance = e.provenance
                    else
                        paint.provenance = nil
                        paint.estimate = false
                    end
                    candidate.entries[#candidate.entries + 1] = paint
                end
            end
            shown = nativeCall(o, uiState.frame, "IsShown")
            blocked = combat()
            nativeGuard(o)
            assert(shown and not blocked and preparationCurrent(owner), "Retired physical reconciliation")
            nativeGuard(o) -- LASTcallback before request adoption and publication
            local queued = n.request
            local q = queued and queued.owner
            local adopt = queued
                and queued.input == n.input
                and sameNativeSource(q, o)
                and q.roster == o.roster
                and q.movement == o.movement
                and q.rosterGeneration == o.rosterGeneration
            uiState.viewport = viewport
            uiState.widgets = roster
            uiState.offset = targetOffset
            uiState.selectionFull = selectionFull
            n.movement = n.movement + 1
            n.rosterGeneration = n.rosterGeneration + 1
            for i, slot in ipairs(n.pool) do
                slot.legacy = i <= 12
                local b = binding[i]
                if b then
                    slot.paint = b.paint
                    slot.cell = b.cell
                end
            end
            lastPaint = candidate
            n.now = clock
            n.migrated = true
            n.unsafe = nil
            n.pendingMigration = false
            n.physicalDirty = false
            if adopt then
                q.viewport = viewport
                q.roster = roster
                q.movement = n.movement
                q.rosterGeneration = n.rosterGeneration
                q.operation = nil
                queued.parent = nil
            end
        end)
        writeEpoch = writeEpoch + 1
        if scrollFeedback == operation then
            scrollFeedback = nil
        end
        if not ok then
            n.pendingMigration = true
            n.physicalDirty = true
            o.paintSlot = nil
            o.paintDisplay = nil
            o.reuseDisplay = nil
            -- No lifecycle Retain belongs to recovery of a newer publication.
            -- Independently contain each existing physical ancestor/row while
            -- still owned. A throwing Hide cannot skip the remaining attempts,
            -- and a newer owner ends cleanup before its next effect.
            local function hide(w)
                if not nativeOwned(o) or not preparationCurrent(owner) then
                    return
                end
                pcall(nativeCall, o, w, "Hide")
            end
            hide(n.canvas)
            hide(n.viewport)
            if n.fallbackViewport then
                hide(n.fallbackViewport)
            end
            for _, slot in ipairs(n.pool) do
                hide(slot.widget)
            end
            -- Keep Dashboard visibility/source/status/selection untouched. The
            -- persistent pending state explicitly disables all interactions and
            -- retries under the current owner on the next actual callback.
        end
        if n.migrating == operation then
            n.migrating = nil
        end
        if n.operation == operation then
            n.operation = nil
        end
        if nativeBusy == operation then
            nativeBusy = false
        end
        return ok
    end
    nativeInvalidate = function(all)
        if not native or native.disabled then
            return
        end
        for _, slot in ipairs(native.pool) do
            local visible = false
            for _, w in ipairs(uiState.widgets) do
                if w == slot.widget then
                    visible = true
                    break
                end
            end
            if all or not visible then
                slot.row = nil
                slot.paint = nil
                slot.cell = nil
                slot.display = nil
                slot.epoch = nil
                slot.widget.row = nil
                slot.generation = slot.generation + 1
            end
        end
    end
    local function nativeFail(o, why)
        if not nativeOwned(o) then
            if not nativeScope(o) then
                return
            end
            o = nativeOwner()
            why = "source changed during native operation"
        end
        if why == apiFailure then
            return nativeFallback(o)
        end
        -- Data rejection is never evidence of a broken ScrollFrame capability.
        local owner = { version = buildVersion, render = renderVersion, hover = hoverVersion, scroll = scrollRequest }
        ownedCall("Retain", owner, nil, "native viewport rejected unsafe state; Refresh to retry")
        if not preparationCurrent(owner) or native ~= o.native then
            return
        end
        local rejected = nativeOwner()
        for _, slot in ipairs(native.pool) do
            -- Visibility-only fail-closed cleanup, including a malformed roster.
            -- Validate the root even when its rejection is WHY we must hide; no
            -- rejected source is used to paint values or certify a replacement.
            if not preparationCurrent(owner) or not nativeOwned(rejected) then
                return
            end
            pcall(validSource, rejected.db)
            if not preparationCurrent(owner) or not nativeOwned(rejected) then
                return
            end
            pcall(slot.widget.Hide, slot.widget)
            pcall(validSource, rejected.db)
            if not preparationCurrent(owner) or not nativeOwned(rejected) then
                return
            end
        end
    end
    local function nativeCallback(n, offset, xrange, yrange)
        if n.boundary and not nativeOwned(n.boundary) then
            return
        end
        local staging = n.boundary and n.boundary.reconciling
        local o = n.operation and n.owner or staging and n.boundary or nativeOwner()
        if native ~= n or n.disabled or not o or not nativeOwned(o) then
            return
        end
        local ok, why = pcall(function()
            nativeGuard(o)
            local expected = n.expected
            for method, fn in pairs(n.methods) do
                capability(n.viewport[method] == fn)
            end
            nativeGuard(o)
            if offset ~= nil then
                nativeEqual(o, offset, offset, true)
            else
                nativeEqual(o, xrange, xrange, true)
                nativeEqual(o, yrange, yrange, true)
            end
            if n.operation or staging then
                -- A synchronous layout acknowledgement can precede the final
                -- target geometry. Only its exact guarded boundary owns it;
                -- final mandatory readbacks still certify the transaction.
                capability(n.boundary == o and (not n.operation or o.operation == n.operation))
            else
                -- Payload is a hint. Delayed messages must not retire a healthy
                -- current viewport; neither can a plausible hint certify drift.
                capability(expected ~= nil)
                nativeEqual(o, nativeCall(o, n.viewport, "GetVerticalScroll"), expected.vertical, true)
                nativeEqual(o, nativeCall(o, n.viewport, "GetVerticalScrollRange"), expected.range, true)
            end
            nativeGuard(o)
        end)
        if not ok and nativeOwned(o) then
            if why ~= apiFailure then
                nativeFail(o, why)
            elseif n.operation then
                n.fault = true
            else
                nativeFallback(o)
            end
        end
    end
    local function nativeTransaction(target, full, due, owner)
        if not native or native.disabled or not preparationCurrent(owner) then
            return false
        end
        local o = nativeOwner()
        if not o then
            return false
        end
        if not o.values or not S.IsHandle(o.db) then
            return nativeFallback(o, "native options unavailable; showing saved values", owner)
        end
        local qualified, reason = pcall(function()
            nativeGuard(o)
            for method, fn in pairs(native.methods) do
                capability(native.viewport[method] == fn)
            end
            nativeGuard(o)
        end)
        if not qualified then
            nativeFail(o, reason)
            return false
        end
        if not nativeOwned(o) then
            return false
        end
        local previousMovement, previousRosterGeneration, previousRoster = o.movement, o.rosterGeneration, o.roster
        local operation = {}
        nativeBusy = operation
        local n = o.native
        local scalarTimer = due
            and not full
            and n.epoch == writeEpoch
            and not n.physicalDirty
            and not n.pendingMigration
            and not n.migrating
            and not n.unsafe
            and o.completed
            and not o.retained
            and not o.job
            and not o.publishing
            and readyScroll
            and readyScroll.completed == o.completed
            and readyScroll.rows == o.rows
            and readyScroll.context == o.context
            and readyScroll.db == o.db
            and readyScroll.optionsRef == uiState.options
            and readyScroll.version == o.version
        n.movement = (n.movement or 0) + 1
        o.movement = n.movement
        n.operation = operation
        o.operation = operation
        n.owner = o
        n.fault = nil
        if
            not full
            and not due
            and n.epoch == writeEpoch
            and not n.physicalDirty
            and o.completed
            and not o.retained
            and not o.job
            and not o.publishing
            and readyScroll
            and readyScroll.completed == o.completed
            and readyScroll.rows == o.rows
            and readyScroll.version == o.version
        then
            o.scrollPermit = operation
        end
        local function guard()
            nativeGuard(o)
            assert(n.operation == operation and nativeBusy == operation, "Retired native transaction")
        end
        local epoch = writeEpoch
        writeEpoch = writeEpoch + 1
        local committed = false
        local ok, why = pcall(function()
            guard()
            local shown = nativeCall(o, uiState.frame, "IsShown")
            local blocked = combat()
            guard()
            assert(shown and not blocked, "Native movement deferred")
            local rows = o.rows or {}
            target = boundedOffset(rows, target)
            local clock = n.now
            if full or due then
                guard()
                local clockOK, now = pcall(collector.Now, collector)
                guard()
                local numeric, valid = pcall(C.Integer, now, 0)
                guard()
                clock = clockOK and numeric and valid and now or nil
            end
            local clockEpoch = (n.clockEpoch or 0) + ((full or due) and 1 or 0)
            local base = n.base
            local length = math.min(16, #rows)
            if target < base or math.min(#rows, target + 12) > base + length then
                base = math.max(0, math.min(math.max(0, #rows - length), target - 2))
            end
            local slots, roster, used, entries = {}, {}, {}, {}
            local wanted, unbound, evict = {}, {}, {}
            for j = target + 1, math.min(#rows, target + 12) do
                local r = rows[j]
                local item = { row = r, j = j }
                slots[#slots + 1] = item
                wanted[r] = item
            end
            -- Exactly one physical-pool scan. LRU order is retained between
            -- transactions, so no account-sized map, sorting or nested search.
            if not n.order then
                n.order = {}
                for i, slot in ipairs(n.pool) do
                    n.order[i] = slot
                end
            end
            for _, slot in ipairs(n.order) do
                if not full and slot.visibleOrdinal then
                    assert(
                        o.roster[slot.visibleOrdinal] == slot.widget
                            and slot.widget.row == slot.row
                            and slot.generation == slot.committedGeneration,
                        "Changed native committed roster"
                    )
                    local paint = slot.paint
                    local row = slot.row
                    assert(
                        paint
                            and row
                            and paint.guid == row.guid
                            and paint.id == row.id
                            and paint.generation == row.generation
                            and paint.family == row.professionFamily,
                        "Changed native committed identity"
                    )
                end
                local item = slot.row and slot.completed == o.completed and wanted[slot.row]
                if item then
                    item.slot = slot
                    used[slot] = item
                elseif not slot.row then
                    unbound[#unbound + 1] = slot
                else
                    evict[#evict + 1] = slot
                end
            end
            local u, v = 1, 1
            for _, item in ipairs(slots) do
                if not item.slot then
                    local slot = unbound[u]
                    if slot then
                        u = u + 1
                    else
                        slot = evict[v]
                        v = v + 1
                    end
                    assert(slot, "Native pool exhausted")
                    item.slot = slot
                    used[slot] = item
                end
            end
            -- Revoke the old tooltip before changing any row/tree/binding.
            hoverVersion = hoverVersion + 1
            o.hover = hoverVersion
            if owner then
                owner.hover = hoverVersion
            end
            if env.GameTooltip then
                nativeCall(o, env.GameTooltip, "Hide")
            end
            for _, item in ipairs(slots) do
                local slot = item.slot
                local r = item.row
                local e
                if o.retained or o.job then
                    e = {
                        guid = r.guid,
                        id = r.id,
                        generation = r.generation,
                        family = r.professionFamily,
                        eligible = false,
                    }
                else
                    e = nativeEvidence(o, r, full or (due and not scalarTimer))
                end
                local physical = slot.epoch == epoch and slot.completed == o.completed
                local dirty = not physical or slot.row ~= r
                local epochDirty = slot.clockEpoch ~= clockEpoch
                local w = slot.widget
                if slot.row ~= r then
                    nativeCall(o, w, "Hide")
                    slot.generation = slot.generation + 1
                    w.row = r
                    slot.row = r
                    slot.completed = o.completed
                end
                local kept = continuity and target == uiState.offset and preserved(continuity, w, r)
                guard()
                local paint, cell = slot.paint, slot.cell
                if full or dirty or due or epochDirty then
                    o.paintSlot = slot
                    o.paintRow = r
                    o.paintGeneration = slot.generation
                    local reuse = not dirty or (o.scrollPermit == operation and physical)
                    o.paintDisplay = reuse and slot.display or {}
                    o.reuseDisplay = reuse
                    paint, cell = nativePaint(o, slot, r, e, clock, kept, not dirty and not full)
                    guard()
                    item.display = o.paintDisplay
                    o.paintSlot = nil
                    o.paintDisplay = nil
                    o.reuseDisplay = nil
                end
                item.evidence = e
                item.paint = paint
                item.cell = cell
                item.clockEpoch = clockEpoch
                item.generation = slot.generation
                roster[#roster + 1] = w
                entries[#entries + 1] = paint
            end
            local height = math.max(1, length) * 28
            local vertical = (target - base) * 28
            n.expected = {
                operation = operation,
                vertical = vertical,
                range = height - math.min(12, math.max(1, #rows)) * 28,
            }
            if full or n.base ~= base then
                nativeCall(o, n.canvas, "SetSize", G.contentWidth, height)
                for _, slot in ipairs(n.pool) do
                    local item = used[slot]
                    local index = item and item.j or slot.modelIndex
                    if index and index > base and index <= base + length then
                        nativeCall(o, slot.widget, "ClearAllPoints")
                        nativeCall(o, slot.widget, "SetPoint", "TOPLEFT", 0, -(index - base - 1) * 28)
                    end
                end
            else
                for _, item in ipairs(slots) do
                    if item.slot.modelIndex ~= item.j then
                        nativeCall(o, item.slot.widget, "ClearAllPoints")
                        nativeCall(o, item.slot.widget, "SetPoint", "TOPLEFT", 0, -(item.j - base - 1) * 28)
                    end
                end
            end
            for i = u, #unbound do
                nativeCall(o, unbound[i].widget, "Hide")
            end
            for i = v, #evict do
                nativeCall(o, evict[i].widget, "Hide")
            end
            for i, item in ipairs(slots) do
                nativeCall(
                    o,
                    item.slot.widget.bg,
                    "SetColorTexture",
                    1,
                    1,
                    1,
                    uiState.selected and uiState.selected.key == item.row.key and 0.16 or i % 2 == 0 and 0.045 or 0.015
                )
                nativeCall(o, item.slot.widget, "Show")
            end
            nativeCall(o, n.viewport, "UpdateScrollChildRect")
            nativeCall(o, n.viewport, "SetVerticalScroll", vertical)
            nativeEqual(o, nativeCall(o, n.viewport, "GetScrollChild"), n.canvas)
            nativeEqual(o, nativeCall(o, n.canvas, "GetParent"), n.viewport)
            nativeEqual(o, nativeCall(o, n.viewport, "GetVerticalScroll"), vertical, true)
            nativeEqual(o, nativeCall(o, n.viewport, "GetVerticalScrollRange"), n.expected.range, true)
            for _, item in ipairs(slots) do
                if not o.retained and not o.job then
                    guard()
                    local token = S.Token(o.db, item.row.guid, item.row.id)
                    guard()
                    assert(token and token == item.evidence.token, "Changed native destination token")
                end
                assert(
                    item.slot.widget.row == item.row
                        and item.slot.row == item.row
                        and item.slot.widget.nativeSlot == item.slot
                        and item.slot.generation == item.generation
                        and item.row == rows[item.j]
                        and item.evidence.guid == item.row.guid
                        and item.evidence.id == item.row.id
                        and item.evidence.generation == item.row.generation
                        and item.evidence.family == item.row.professionFamily,
                    "Changed native destination binding"
                )
                assert(
                    not item.evidence.provenance or rowProvenance(item.row, item.evidence.provenance),
                    "Changed native provenance"
                )
            end
            scrollFeedback = operation
            nativeCall(o, uiState.scrollbar, "SetValue", target)
            if scrollFeedback == operation then
                scrollFeedback = nil
            end
            nativeCall(
                o,
                uiState.rowRange,
                "SetText",
                #rows == 0 and "No matching rows"
                    or ("Rows " .. (target + 1) .. "–" .. math.min(#rows, target + 12) .. " of " .. #rows)
            )
            guard()
            local finalShown = nativeCall(o, uiState.frame, "IsShown")
            blocked = combat()
            guard()
            assert(finalShown and not blocked, "Native final visibility rejected")
            o.scrollPermit = nil
            guard() -- FULL LAST reentrant validation precedes the latest input snapshot.
            local queued = n.request
            local requestOwner = queued and queued.owner
            local adopt = requestOwner
                and queued.input == n.input
                and (
                    (queued.parent == operation and requestOwner.movement == n.movement) -- Current owner first.
                    or (queued.parent == nil and requestOwner.movement == previousMovement)
                )
                and requestOwner.roster == previousRoster
                and requestOwner.rosterGeneration == previousRosterGeneration
                and requestOwner.native == o.native
                and requestOwner.version == o.version
                and requestOwner.render == o.render
                and requestOwner.rows == o.rows
                and requestOwner.completed == o.completed
                and requestOwner.context == o.context
                and requestOwner.db == o.db
                and requestOwner.fresh == o.fresh
                and requestOwner.serial == o.serial
                and requestOwner.revision == o.revision
                and requestOwner.storeRevision == o.storeRevision
                and requestOwner.options == o.options
                and requestOwner.values
                and flatEqual(requestOwner.values, o.values)
                and requestOwner.frame == o.frame
                and requestOwner.retained == o.retained
                and requestOwner.publishing == o.publishing
                and requestOwner.job == o.job
                and requestOwner.viewport == o.viewport
                and requestOwner.pool == o.pool
                and requestOwner.canvas == o.canvas
            n.base = base
            n.now = clock
            n.offset = target
            n.clockEpoch = clockEpoch
            uiState.offset = target
            uiState.widgets = roster
            o.roster = roster
            n.rosterGeneration = (n.rosterGeneration or 0) + 1
            o.rosterGeneration = n.rosterGeneration
            if adopt and n.request == queued then
                queued.owner.roster = roster
                queued.owner.movement = n.movement
                queued.owner.rosterGeneration = n.rosterGeneration
                queued.parent = nil
            end
            local order = {}
            for i = u, #unbound do
                order[#order + 1] = unbound[i]
            end
            for i = v, #evict do
                order[#order + 1] = evict[i]
            end
            for ordinal, item in ipairs(slots) do
                local slot = item.slot
                n.lru = n.lru + 1
                slot.used = n.lru
                slot.modelIndex = item.j
                slot.evidence = item.evidence
                slot.paint = item.paint
                slot.cell = item.cell
                slot.display = item.display or slot.display
                slot.clockEpoch = item.clockEpoch
                slot.treeCount = #item.row.trees
                slot.visibleOrdinal = ordinal
                slot.committedGeneration = slot.generation
                slot.committedRow = slot.row
                order[#order + 1] = slot
            end
            -- Non-target cached slots have no action or continuity membership.
            for i = u, #unbound do
                unbound[i].visibleOrdinal = nil
            end
            for i = v, #evict do
                evict[i].visibleOrdinal = nil
            end
            n.order = order
            if not o.retained and not o.job then
                lastPaint = { db = o.db, completed = o.completed, rows = o.rows, options = o.values, entries = entries }
                continuity = nil
            end
            committed = true
        end)
        o.scrollPermit = nil -- Retire only this owner, including error/supersession exits.
        writeEpoch = writeEpoch + 1
        if scrollFeedback == operation then
            scrollFeedback = nil
        end
        if n.operation == operation then
            n.operation = nil
            o.operation = nil
            if nativeBusy == operation then
                nativeBusy = false
            end
            if committed then
                for _, slot in ipairs(n.pool) do
                    if slot.epoch == epoch then
                        slot.epoch = writeEpoch
                    end
                end
                for _, w in ipairs(uiState.widgets) do
                    w.nativeSlot.epoch = writeEpoch
                end
                n.epoch = writeEpoch
            elseif nativeScope(o) then
                nativeFail(o, why)
            end
        end
        return ok and committed
    end
    nativeMove = function(value, wheel, _unusedDrag)
        if scrollFeedback or not nativeDispatch() then
            return
        end
        local n = native
        n.input = (n.input or 0) + 1
        local input = n.input
        if not C.Finite(value) or native ~= n or n.input ~= input then
            return
        end
        local target = wheel and ((n.request and n.request.wheel and n.request.target or uiState.offset) - value * 3)
            or value
        target = boundedOffset(uiState.rows, target)
        -- An old committed offset is idle only outside a dequeued frame or an
        -- entered movement/repair. Inside that interval it is a NEW destination
        -- and must qualify/rebase like any other superseding request.
        if target == uiState.offset and not updateBusy and not nativeBusy and not n.operation and not n.migrating then
            n.request = nil
            return
        end
        local o = nativeOwner()
        if native ~= n or n.input ~= input then
            return
        end
        if not o.values or not S.IsHandle(o.db) then
            if n.disabled then
                return
            end
            return nativeFallback(o, "native options unavailable; showing saved values")
        end
        local ok, why = pcall(nativeGuard, o)
        if native ~= n or n.input ~= input then
            return
        end
        if not ok then
            if not n.disabled then
                nativeFail(o, why)
            end
            return
        end
        if not nativeOwned(o) then
            return
        end
        o.ignoreHover = true -- Hover changes do not cancel an already-qualified input request.
        n.request = { target = target, owner = o, wheel = wheel, parent = n.operation, input = input }
    end
    nativeReconcile = function(owner)
        if not preparationCurrent(owner) then
            return false
        end
        local n = native
        local o = nativeOwner()
        o.reconciling = true
        if not o.values or not S.IsHandle(o.db) then
            return nativeFallback(o, "native options unavailable; showing saved values", owner)
        end
        local ok, why = pcall(function()
            nativeGuard(o)
            if not n.callbacks then
                n.owner = o
                nativeCall(o, n.viewport, "SetScript", "OnVerticalScroll", function(_, offset)
                    nativeCallback(n, offset)
                end)
                nativeCall(o, n.viewport, "SetScript", "OnScrollRangeChanged", function(_, x, y)
                    nativeCallback(n, nil, x, y)
                end)
                n.callbacks = true
            end
            nativeGuard(o)
            uiState:Layout(function(w, method, ...)
                return nativeCall(o, w, method, ...)
            end, function()
                nativeGuard(o)
            end)
            nativeGuard(o)
            for column, header in ipairs(uiState.headers) do
                nativeCall(
                    o,
                    header.direction,
                    "SetText",
                    uiState.options.sortColumn == column and (uiState.options.sortDescending and "v" or "^") or ""
                )
            end
            local count = #(uiState.rows or {})
            scrollFeedback = o
            nativeCall(o, uiState.scrollbar, "SetMinMaxValues", 0, math.max(0, count - 12))
            nativeCall(
                o,
                uiState.scrollThumb,
                "SetSize",
                12,
                math.max(18, math.min(uiState.visibleRows * 28, uiState.visibleRows * 28 * 12 / math.max(12, count)))
            )
            nativeCall(o, uiState.scrollbar, "SetEnabled", count > 12)
            nativeCall(o, uiState.scrollbar, "SetShown", count > 12)
            if scrollFeedback == o then
                scrollFeedback = nil
            end
            nativeCall(o, uiState.empty, "SetShown", count == 0)
            uiState.selectionFull = uiState.retained and uiState:DisplayStatus()
                or (
                    uiState.selected
                        and (
                            "Selected: "
                            .. uiState.selected.name
                            .. " / " -- Preserve display concatenation order.
                            .. uiState.selected.profession
                            .. " / generation "
                            .. uiState.selected.generation
                        )
                    or "Click a row to select a lifecycle scope; all actions require confirmation."
                )
            nativeCall(o, uiState.selection, "SetText", clean(uiState.selectionFull))
            for _, b in ipairs(uiState.footer) do
                nativeCall(o, b, "SetEnabled", not uiState.retained and not uiState.publishing)
            end
        end)
        if scrollFeedback == o then
            scrollFeedback = nil
        end
        if not ok then
            nativeFail(o, why)
            return false
        end
        if not nativeOwned(o) then
            return false
        end
        return nativeTransaction(uiState.offset, true, false, owner)
    end
    nativeTick = function(elapsed)
        local n = native
        if not n then
            return
        end
        if n.disabled then
            if n.migrating or nativeBusy then
                return
            end
            local request = n.request
            local target = uiState.offset
            if request and nativeOwned(request.owner) then
                target = request.target
            end
            if nativeRepair(target) and n.request == request then
                n.request = nil
            end
            return
        end
        local request = n.request
        n.request = nil
        validateContinuity()
        if native ~= n or n.disabled then
            return
        end
        local due = false
        if
            not uiState.retained
            and not uiState.buildJob
            and not uiState.publishing
            and C.Finite(elapsed)
            and elapsed >= 0
        then
            local o = nativeOwner()
            local ok, allowed = pcall(function()
                nativeGuard(o)
                local shown = nativeCall(o, uiState.frame, "IsShown")
                local blocked = combat()
                nativeGuard(o)
                return shown and not blocked
            end)
            if not ok then
                nativeFail(o, allowed)
                return
            end
            if not allowed then
                return
            end
            estimateTick.elapsed = math.min(30, estimateTick.elapsed + math.min(30, elapsed))
            due = estimateTick.elapsed >= 30
        end
        local target = uiState.offset
        if request and nativeOwned(request.owner) then
            target = request.target
        end
        if due or target ~= uiState.offset then
            if due then
                estimateTick.elapsed = 0
            end
            if target ~= uiState.offset and (uiState.retained or uiState.buildJob) then
                uiState:Retain("scroll destination has no completed pending paint; showing last observed values")
            end
            nativeTransaction(target, false, due)
        end
    end
    function uiState:Render()
        local ticket = consumeDispatch("Render")
        local owner = ticket and ticket.owner
        if not self.frame then
            return
        end
        if not preparationCurrent(owner) then
            return false
        end
        if native and (native.pendingMigration or native.physicalDirty or native.migrating) then
            if native.migrating or nativeBusy then
                return false
            end
            return nativeRepair(self.offset, owner)
        end
        if native and native.unsafe then
            if native.containing then
                return false
            end
            local o = nativeOwner()
            o.retiring = true
            return nativeFallback(o)
        end
        if native and not native.disabled then
            local n = native
            writeEpoch = writeEpoch + 1
            local ok, result = pcall(nativeReconcile, owner)
            local previous = writeEpoch
            writeEpoch = writeEpoch + 1
            if ok and result == true and native == n and n.epoch == previous and n.owner and nativeOwned(n.owner) then
                for _, slot in ipairs(n.pool) do
                    if slot.epoch == previous then
                        slot.epoch = writeEpoch
                    end
                end
                n.epoch = writeEpoch
            end
            if not ok then
                return false
            end
            return result
        end
        local predecessor, predecessorEpoch = setterLedger, writeEpoch
        setterLedger = nil -- A nested paint must start cold, never inherit this candidate.
        writeEpoch = writeEpoch + 1
        if continuity and continuity.preparing and continuity.preparing ~= owner then
            continuity = nil
            lastPaint = nil
        end
        if not continuity and (self.retained or self.buildJob) then
            lastPaint = nil
        end
        if continuity and continuity.offset ~= self.offset then
            ownedCall(
                "Retain",
                owner,
                nil,
                "scroll destination has no completed pending paint; showing last observed values"
            )
        end
        if not preparationCurrent(owner) then
            return false
        end
        renderVersion = renderVersion + 1
        local render = renderVersion
        if owner then
            owner.render = renderVersion
        end -- Only this owned increment is adopted.
        local feedback = {}
        local version, rows = buildVersion, self.rows
        local q = continuity
        local candidate
        local fast = ticket and ticket.permit == readyScrollPermit and readyScroll or nil
        local function readyCurrent()
            local ctx = fast and fast.context
            return fast
                and readyScroll == fast
                and fast.version == buildVersion
                and fast.completed == self.completed
                and fast.rows == self.rows
                and fast.context == self.completed.context
                and fast.db == collector.db
                and fast.optionsRef == self.options
                and not self.retained
                and not self.buildJob
                and not self.publishing
                and ctx.fresh == collector.fresh
                and ctx.serial == collector.serial
                and ctx.revision == collector.revision
        end
        local function evidenceMatches(e, r)
            return e
                and e.guid == r.guid
                and e.id == r.id
                and e.generation == r.generation
                and e.family == r.professionFamily
        end
        if fast then
            if not readyCurrent() then
                fast = nil
            else
                local offset = boundedOffset(rows, self.offset)
                for n = offset + 1, math.min(#rows, offset + G.pageRows) do
                    local r = rows[n]
                    if not evidenceMatches(fast.evidence[r], r) then
                        fast = nil
                        break
                    end
                end
            end
        end
        local scope = readyScroll
        local frame, widgets, completed, optionsRef = self.frame, self.widgets, self.completed, self.options
        local publishing = self.publishing
        local viewport, contextRef = self.viewport, scope and scope.context
        local hover, epoch, nativeRef = hoverVersion, writeEpoch, native
        local admitted
        -- This invocation alone may exchange full boundary certification for
        -- reference/generation/physical-owner checks between passive effects.
        local function cheapCurrent()
            local ctx = contextRef
            return preparationCurrent(owner)
                and buildVersion == version
                and renderVersion == render
                and hoverVersion == hover
                and writeEpoch == epoch
                and self.frame == frame
                and self.viewport == viewport
                and self.widgets == widgets
                and self.rows == rows
                and self.completed == completed
                and scope
                and readyScroll == scope
                and scope.context == ctx
                and scope.rows == rows
                and scope.completed == completed
                and completed.context == ctx
                and scope.db == collector.db
                and self.options == optionsRef
                and ctx.fresh == collector.fresh
                and ctx.serial == collector.serial
                and ctx.revision == collector.revision
                and not self.retained
                and not self.buildJob
                and not self.publishing
                and not continuity
                and self.Render == productionRender
                and native == nativeRef
                and (
                    not native
                    or native.disabled
                        and not native.pendingMigration
                        and not native.physicalDirty
                        and not native.migrating
                        and not native.unsafe
                        and not native.repairing
                )
        end
        local function paintCurrent()
            if admitted then
                return cheapCurrent()
            end
            local ctx = scope and scope.context
            return preparationCurrent(owner)
                and buildVersion == version
                and renderVersion == render
                and self.frame == frame
                and self.widgets == widgets
                and self.rows == rows
                and self.completed == completed
                and scope
                and readyScroll == scope
                and scope.rows == rows
                and scope.completed == completed
                and completed.context == ctx
                and scope.db == collector.db
                and self.options == optionsRef
                and ctx.fresh == collector.fresh
                and ctx.serial == collector.serial
                and ctx.revision == collector.revision
                and sameOptions(ctx.options, self.options)
                and not self.retained
                and not self.buildJob
                and self.publishing == publishing
                and not continuity
                and self.Render == productionRender
        end
        local setters
        if scope and paintCurrent() then
            setters = {
                valid = true,
                settings = {},
                seen = {},
                entries = 0,
                widgets = 0,
                ready = scope,
                frame = frame,
                pool = widgets,
                completed = completed,
                rows = rows,
                context = scope.context,
                optionsRef = optionsRef,
                version = version,
            }
        end
        local reuse = fast
            and ticket.entryFunction == productionRender
            and setters
            and not publishing
            and predecessor
            and predecessor.valid
            and predecessor.epoch == predecessorEpoch
            and predecessor.ready == scope
            and predecessor.frame == frame
            and predecessor.pool == widgets
            and predecessor.completed == completed
            and predecessor.rows == rows
            and predecessor.context == scope.context
            and predecessor.optionsRef == optionsRef
            and predecessor.version == version
            and predecessor
        local function guard()
            if admitted then
                assert(cheapCurrent(), "Retired ready paint transaction")
                return
            end
            assert(preparationCurrent(owner), "Retired preparation paint")
            assert(renderVersion == render, "Retired paint")
            assert(buildVersion == version and self.rows == rows, "Retired render")
            if fast then
                assert(readyCurrent(), "Retired ready scroll")
                -- matches already includes validSource/S.Check. Preserve BOTH
                -- sides of every native boundary; consolidate only this duplicate.
                assert(matches(fast.context), "Superseded ready scroll")
                assert(readyCurrent(), "Retired ready scroll")
            else
                assert(not self.completed or validSource(self.completed.context.db), "Detached render")
                assert(self.retained or not self.completed or matches(self.completed.context), "Superseded render")
            end
            assert(buildVersion == version, "Retired render")
            if q then
                assert(continuityCurrent(q), "Invalid pending continuity")
            end
            -- Continuity validation itself crosses protected/native boundaries.
            -- Recheck the paint owner AFTER them, before touching a widget.
            assert(
                preparationCurrent(owner) and renderVersion == render and buildVersion == version and self.rows == rows,
                "Retired paint"
            )
        end
        local function draw(w, method, ...)
            if admitted then
                guard()
            end
            local group = setterGroups[method]
            if admitted and reuse and group and setters then
                local fn = w[method]
                local valid = matchingSetting(nil, method, fn, ...)
                if not valid then
                    setters.valid = false
                end
                if valid and setters.valid then
                    assert(paintCurrent(), "Retired setter paint")
                    local seen = setters.seen[w]
                    local previous = seen and seen[group] and setters.settings[w][group]
                        or not (seen and seen[group]) and predecessor.settings[w] and predecessor.settings[w][group]
                    local _, hit = matchingSetting(previous, method, fn, ...)
                    assert(paintCurrent(), "Retired setter lookup")
                    if hit then
                        recordSetting(setters, w, group, previous)
                        return
                    end
                end
            else
                local entry = group and setters and setting(method, w[method], ...)
                if group and setters and not entry then
                    setters.valid = false
                end
                if reuse and setters.valid and entry then
                    assert(paintCurrent(), "Retired setter paint")
                    local seen = setters.seen[w]
                    local previous = seen and seen[group] and setters.settings[w][group]
                        or not (seen and seen[group]) and predecessor.settings[w] and predecessor.settings[w][group]
                    local hit = sameSetting(previous, entry)
                    assert(paintCurrent(), "Retired setter lookup")
                    if hit then
                        recordSetting(setters, w, group, entry)
                        return
                    end
                end
            end
            guard()
            local fn = w[method]
            local result = fn(w, ...)
            guard()
            if group and setters then
                local actual = setting(method, fn, ...)
                if not actual then
                    setters.valid = false
                end
                recordSetting(setters, w, group, (result == nil or result == true) and actual or nil)
            end
            return result
        end
        local ok = pcall(function()
            guard()
            if
                fast
                and ticket.entryFunction == productionRender
                and self.Render == productionRender
                and setters
                and not publishing
                and not q
                and (not predecessor or predecessor.epoch == predecessorEpoch)
                and cheapCurrent()
            then
                local values = flatOptions(optionsRef)
                guard()
                if values and flatEqual(optionsRef, contextRef.options) then
                    guard()
                    assert(cheapCurrent(), "Retired ready paint entry")
                    admitted = values
                end
            end
            local readyEntries = admitted and {} or nil
            local clockOK, now = pcall(collector.Now, collector)
            guard()
            if q then
                assert(clockOK, "Pending paint clock unavailable")
                for _, entry in ipairs(q.entries) do
                    local at = entry.cell and entry.cell.provenance.observedAt
                        or entry.paint.provenance and entry.paint.provenance.observedAt
                    if entry.cell and not entry.cell.ready then
                        local cell = entry.cell
                        cell.ratio, cell.red, cell.green, cell.blue = Dashboard.ConcentrationProgress(cell.value)
                        local v = cell.value
                        cell.label = C.Integer(v.quantity, 0)
                                and (tostring(v.quantity) .. "/" .. (C.Integer(v.maxQuantity, 1) and tostring(
                                    v.maxQuantity
                                ) or "?"))
                            or "?"
                        local estimate = V.ConcentrationEstimate(v, at, now)
                        guard()
                        if estimate and estimate.quantity > v.quantity and cell.ratio then
                            cell.gain = math.min(1 - cell.ratio, (estimate.quantity - v.quantity) / v.maxQuantity)
                            if cell.gain > 0 then
                                cell.label = "~" .. estimate.quantity .. "/" .. estimate.maxQuantity
                            end
                        end
                        entry.estimate = cell.gain and cell.gain > 0 or false
                        cell.ready = true
                    end
                    if entry.estimate and (not C.Integer(now, 0) or not C.Integer(at, 0) or now < at) then
                        -- Reuse this Render's one clock, never recompute a retained
                        -- prediction. Reject only the estimate, not player identity.
                        -- Poison only its private paint flag until a normal paint wins.
                        entry.estimate = false
                        entry.paint.estimate = false
                        if entry.cell then
                            entry.cell.gain = nil
                            entry.cell.painted = nil
                            local v = entry.cell.value
                            entry.cell.label = tostring(v.quantity) .. "/" .. tostring(v.maxQuantity)
                        end
                    end
                end
                guard()
            end
            if not clockOK then
                now = nil
            end
            if not self.retained and not self.buildJob and self.completed and clockOK then
                local shown = draw(self.frame, "IsShown")
                local blocked = combat()
                guard()
                if shown and not blocked then
                    candidate = {
                        db = collector.db,
                        completed = self.completed,
                        rows = rows,
                        options = assert(C.Copy(self.options)),
                        entries = {},
                    }
                end
            end
            self:Layout(draw, admitted and guard or nil)
            guard()
            for column, header in ipairs(self.headers) do
                draw(
                    header.direction,
                    "SetText",
                    self.options.sortColumn == column and (self.options.sortDescending and "v" or "^") or ""
                )
            end
            self.offset = math.max(0, math.min(self.offset, math.max(0, #(self.rows or {}) - G.pageRows)))
            scrollFeedback = feedback
            local count = #(self.rows or {})
            draw(self.scrollbar, "SetMinMaxValues", 0, math.max(0, count - G.pageRows))
            draw(self.scrollbar, "SetValue", self.offset)
            local viewportHeight = G.rowHeight * self.visibleRows
            draw(
                self.scrollThumb,
                "SetSize",
                12,
                math.max(18, math.min(viewportHeight, viewportHeight * G.pageRows / math.max(G.pageRows, count)))
            )
            draw(self.scrollbar, "SetEnabled", count > G.pageRows)
            draw(self.scrollbar, "SetShown", count > G.pageRows)
            if scrollFeedback == feedback then
                scrollFeedback = nil
            end
            draw(
                self.rowRange,
                "SetText",
                count == 0 and "No matching rows"
                    or (
                        "Rows "
                        .. (self.offset + 1)
                        .. "–"
                        .. math.min(count, self.offset + G.pageRows)
                        .. " of "
                        .. count
                    )
            )
            for i, w in ipairs(self.widgets) do
                if admitted then
                    guard()
                end
                local r = self.rows and self.rows[self.offset + i]
                w.row = r
                if r then
                    local kept = preserved(q, w, r)
                    guard()
                    local painted = {
                        widget = w,
                        row = r,
                        guid = r.guid,
                        id = r.id,
                        generation = r.generation,
                        family = r.professionFamily,
                    }
                    draw(w, "Show")
                    for col, cell in ipairs(w.cells) do
                        local value = r.cells[col] or ""
                        local ratio, red, green, blue
                        if col == I.Skill then
                            ratio, red, green, blue = Dashboard.SkillProgress(r.skill)
                            if ratio == nil then
                                value = (value:match("^(|c%x+!|r%s*)") or "") .. "?"
                            end
                        elseif col == I.Concentration then
                            local replacement = kept and kept.cell
                            local observed = replacement and replacement.value or r.concentrationValue
                            ratio, red, green, blue = Dashboard.ConcentrationProgress(observed)
                            value = type(observed) == "table"
                                    and C.Integer(observed.quantity, 0)
                                    and (
                                        tostring(observed.quantity)
                                        .. "/" -- Quantity before capacity predicate.
                                        .. (
                                            C.Integer(observed.maxQuantity, 1) and tostring(observed.maxQuantity) or "?"
                                        )
                                    )
                                or "?"
                            if r.notApplicableColumns[col] then
                                value = "—"
                            end
                            if replacement then
                                ratio, red, green, blue =
                                    replacement.ratio, replacement.red, replacement.green, replacement.blue
                                value = replacement.label
                                if not replacement.painted then
                                    if kept.estimate then
                                        draw(cell.estimate, "ClearAllPoints")
                                        draw(cell.estimate, "SetPoint", "LEFT", cell.bar, "LEFT", ratio * 92, 0)
                                        draw(cell.estimate, "SetSize", replacement.gain * 92, 14)
                                        draw(cell.estimate, "SetColorTexture", 0.10, 0.90, 1, 1)
                                        draw(cell.estimate, "SetShown", true)
                                    else
                                        draw(cell.estimate, "SetShown", false)
                                    end
                                end
                            elseif kept and kept.estimate then
                                value = kept.paint.label
                            else
                                draw(cell.estimate, "SetShown", false)
                                draw(cell.estimate, "ClearAllPoints")
                                local estimate = not r.notApplicableColumns[col]
                                    and not self.retained
                                    and not self.buildJob
                                    and not r.archived
                                    and V.ConcentrationEstimate(observed, r.concentrationState.observedAt, now)
                                if estimate and estimate.quantity > observed.quantity and ratio then
                                    local gain = math.min(
                                        1 - ratio,
                                        (estimate.quantity - observed.quantity) / observed.maxQuantity
                                    )
                                    if gain > 0 then
                                        draw(cell.estimate, "SetPoint", "LEFT", cell.bar, "LEFT", ratio * 92, 0)
                                        draw(cell.estimate, "SetSize", gain * 92, 14)
                                        draw(cell.estimate, "SetColorTexture", 0.10, 0.90, 1, 1)
                                        draw(cell.estimate, "SetShown", true)
                                        value = "~" .. estimate.quantity .. "/" .. estimate.maxQuantity
                                        painted.estimate = true
                                        painted.label = value
                                        painted.estimateLeft = ratio * 92
                                        painted.estimateWidth = gain * 92
                                        painted.estimateHeight = 14
                                    end
                                end
                            end
                        end
                        if col == I.Name then
                            value = clean(value)
                        end
                        if self.retained then
                            value = value:gsub("|cffffbb00!|r", "|cff999999!|r")
                        end
                        if
                            not (
                                col == I.Concentration
                                and kept
                                and (kept.cell and kept.cell.painted or not kept.cell and kept.estimate)
                            )
                        then
                            draw(cell.label, "SetText", value)
                        end
                        draw(cell.label, "SetShown", not cell.hiddenColumn) -- Restore only visible labels.
                        if col == I.Moxie then
                            draw(cell.label, "SetTextColor", moxieRGB(r, self.retained))
                        else
                            draw(cell.label, "SetTextColor", 1, 1, 1)
                        end
                        if col == I.Name then
                            draw(cell.label, "SetTextColor", classRGB(env, r.classToken, admitted and guard or nil))
                        end
                        if col == I.Name and not (kept and kept.dot) then
                            local marked = not self.retained
                                and r.isCurrentCharacter == true
                                and r.guid == self.options.currentPlayerGUID
                            local marker = cell.currentDot
                            draw(marker, "SetShown", false)
                            draw(marker, "SetText", marked and "•" or "")
                            draw(marker, "ClearAllPoints")
                            draw(cell.label, "SetWidth", marked and 96 or 106)
                            local width = 96
                            if marked then
                                guard()
                                local measured, result = pcall(function()
                                    return cell.label:GetStringWidth()
                                end)
                                guard()
                                if measured and C.Finite(result) then
                                    width = math.max(0, math.min(96, result))
                                end
                                guard()
                            end
                            draw(marker, "SetPoint", "LEFT", cell.label, "LEFT", marked and width + 2 or 2, 0)
                            draw(marker, "SetShown", marked)
                            painted.dot = marked
                            painted.dotLeft = marked and width + 2 or 2
                            painted.nameWidth = marked and 96 or 106
                            painted.dotWidth = 8
                            painted.dotHeight = 14
                        end
                        draw(cell.fill, "SetColorTexture", 0, 0, 0, 0)
                        local role = roleColumns[col]
                        local gear = role and r.gear[role]
                        if gear then
                            local exists = gear.exists == true
                            local icon = exists and C.Integer(gear.icon, 1)
                            draw(
                                cell.label,
                                "SetText",
                                gear.notApplicable and "—" or gear.empty and "" or icon and "" or "?"
                            )
                            draw(cell.itemBorder, "SetShown", exists)
                            local color = gear.borderColor or gear.rarityColor or { 0.45, 0.50, 0.58 }
                            draw(cell.itemBorder, "SetBackdropBorderColor", color[1], color[2], color[3], 1)
                            draw(cell.itemIcon, "SetTexture", icon and gear.icon or "")
                            draw(cell.itemIcon, "SetShown", icon == true)
                            local atlas = exists and gear.qualityAtlas
                            if atlas then
                                draw(cell.qualityIcon, "SetAtlas", atlas)
                            else
                                draw(cell.qualityIcon, "SetTexture", "")
                            end
                            draw(cell.qualityIcon, "SetShown", atlas ~= nil and atlas ~= false)
                            local rank = exists and C.Integer(gear.rank, 1) and gear.rank <= 5
                            draw(cell.qualityDigit, "SetText", rank and tostring(gear.rank) or "")
                            draw(cell.qualityDigit, "SetShown", rank == true and not atlas)
                            draw(
                                cell.qualityFrame,
                                "SetShown",
                                exists and (rank == true or (atlas ~= nil and atlas ~= false))
                            )
                            local letter = role == "tool" and exists and gear.toolLetter or nil
                            draw(
                                cell.statLetter,
                                "SetFont",
                                env.STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF",
                                14,
                                "OUTLINE"
                            )
                            draw(cell.statLetter, "SetText", letter or "")
                            draw(cell.statLetter, "SetTextColor", 1, 1, 1)
                            draw(cell.statLetter, "SetShown", letter ~= nil)
                            draw(cell.statBacking, "SetShown", letter ~= nil)
                            draw(cell.enchantBadge, "SetShown", exists and gear.enchanted == true)
                        end
                        if col == I.Skill or col == I.Concentration then
                            if not (col == I.Concentration and kept and kept.cell and kept.cell.painted) then
                                draw(cell.bar, "SetStatusBarColor", red, green, blue)
                                draw(cell.bar, "SetValue", ratio or 0)
                                draw(draw(cell.bar, "GetStatusBarTexture"), "SetShown", ratio ~= nil)
                            end
                            if col == I.Concentration and kept and kept.cell then
                                kept.cell.painted = true
                            end
                        end
                    end
                    if candidate then
                        candidate.entries[#candidate.entries + 1] = painted
                    end
                    if readyEntries then
                        readyEntries[#readyEntries + 1] = painted
                    end
                    draw(
                        w.bg,
                        "SetColorTexture",
                        1,
                        1,
                        1,
                        self.selected and self.selected.key == r.key and 0.16 or (i % 2 == 0 and 0.045 or 0.015)
                    )
                    for n, b in ipairs(w.bars) do
                        if admitted then
                            guard()
                        end
                        local t = r.trees[n]
                        b.tree = t
                        if t then
                            draw(b, "SetStatusBarColor", D.TreeRGB(r.id, t.id))
                            local width = (widths[I.Knowledge] - 4) / math.max(1, #r.trees) - 2
                            draw(b, "ClearAllPoints")
                            draw(b, "SetPoint", "LEFT", (n - 1) * (width + 2), 0)
                            draw(b, "SetWidth", width)
                            draw(b.label, "SetWidth", width)
                            draw(b, "SetValue", t.ratio or 0)
                            draw(draw(b, "GetStatusBarTexture"), "SetShown", t.ratio ~= nil)
                            draw(b.label, "SetText", t.purchased and (t.purchased .. "/" .. t.capacity) or "?")
                            draw(b, "Show")
                        else
                            draw(b, "Hide")
                        end
                    end
                else
                    draw(w, "Hide")
                    local name = w.cells[I.Name]
                    draw(name.currentDot, "SetShown", false)
                    draw(name.currentDot, "SetText", "")
                    draw(name.currentDot, "ClearAllPoints")
                    draw(name.label, "SetWidth", 106)
                    draw(w.cells[I.Concentration].estimate, "SetShown", false)
                    draw(w.cells[I.Concentration].estimate, "ClearAllPoints")
                end
            end
            draw(self.empty, "SetShown", not self.rows or #self.rows == 0)
            self.selectionFull = self.retained and self:DisplayStatus()
                or (
                    self.selected
                        and (
                            "Selected: "
                            .. self.selected.name
                            .. " / " -- Preserve display concatenation order.
                            .. self.selected.profession
                            .. " / generation "
                            .. self.selected.generation
                        )
                    or "Click a row to select a lifecycle scope; all actions require confirmation."
                )
            draw(self.selection, "SetText", clean(self.selectionFull))
            for n = 1, 3 do
                local b = self.footer[n]
                if type(b.SetEnabled) == "function" then
                    draw(b, "SetEnabled", not self.retained and not self.publishing)
                end
            end
            local entries = candidate and candidate.entries or readyEntries
            if entries then
                -- Validate only visible projections; never traverse the account graph.
                local db = candidate and candidate.db or scope.db
                for _, entry in ipairs(entries) do
                    guard()
                    local token = S.Token(db, entry.row.guid, entry.row.id)
                    guard()
                    local g, e
                    if fast then
                        e = fast.evidence[entry.row]
                        assert(evidenceMatches(e, entry.row) and token == e.token, "Changed prepared row")
                    else
                        g = S.Active(db, entry.row.guid, entry.row.id)
                        guard()
                    end
                    local after = S.Token(db, entry.row.guid, entry.row.id)
                    guard()
                    assert(token and token == after, "Changed completed paint")
                    if fast then
                        assert(
                            fast.evidence[entry.row] == e and evidenceMatches(e, entry.row) and after == e.token,
                            "Retired prepared row"
                        )
                    end
                    local cap = fast and e.eligible or not fast and activeIdentity(g, entry.row)
                    if not cap then
                        entry.dot = false
                        entry.estimate = false
                    end
                    local p = fast and e.provenance or g and provenance(g)
                    local concentration = fast and e.concentration or not fast and cap and cap.concentration
                    if p and cap and concentration and rowProvenance(entry.row, p) then
                        entry.provenance = p
                    else
                        entry.estimate = false
                    end
                end
                guard()
            end
            if admitted then
                -- ALWAYS certify the full boundary, even with no clock/candidate.
                -- These calls may reenter: the cheap owner check must follow them.
                assert(validSource(contextRef.db) and matches(contextRef), "Changed ready paint source")
                assert(
                    flatEqual(optionsRef, admitted) and flatEqual(optionsRef, contextRef.options),
                    "Changed ready paint options"
                )
                guard()
            end
            if
                version == buildVersion
                and render == renderVersion
                and preparationCurrent(owner)
                and not self.retained
                and not self.buildJob
            then
                lastPaint = candidate
                continuity = nil
                if setters and setters.valid and paintCurrent() then
                    setters.seen = nil
                    setters.epoch = writeEpoch + 1
                    setterLedger = setters
                end
            end
        end)
        writeEpoch = writeEpoch + 1 -- Even a retired native call may have resumed physical writes.
        if scrollFeedback == feedback then
            scrollFeedback = nil
        end
        if not ok and version == buildVersion and render == renderVersion and preparationCurrent(owner) then
            local detached = self.completed and not validSource(self.completed.context.db)
            if version ~= buildVersion or render ~= renderVersion or not preparationCurrent(owner) then
                return false
            end
            if detached then
                self:DropCompleted()
            else
                ownedCall("Retain", owner, nil, "refresh failed during rendering; Refresh to retry")
            end
            if version == buildVersion then
                pcall(self.reason.SetText, self.reason, clean(self:DisplayStatus()))
            end
            return false
        end
        return ok
    end
    productionRender = uiState.Render
    function uiState:Refresh()
        startupRecovery = nil
        if not self.frame then
            return
        end
        normalizeSort()
        if S.IsHandle(self.collector.db) then
            return self:StartBuild()
        end
        if not capturePlayerGUID() then
            return
        end
        local version = self:StopBuild()
        if buildVersion ~= version then
            return
        end
        if self.completed then
            self:DropCompleted()
            if buildVersion ~= version then
                return
            end
        end
        self.retained = false
        self.presentation = nil
        self.restoreKey = nil
        self.publishing = false
        local why
        self.rows, why = V.Build(self.collector.db, self.collector.fresh, self.options, self.collector:Now())
        if why then
            self.collector.blockReason = why
            self.collector.reason = why
            self.collector.db = nil -- Disable writes, never reset or replace saved globals.
        end
        self.reason:SetText(clean(Dashboard.StatusText(self.collector.reason, self.collector.blockReason)))
        if self.collector.storagePending then
            self.empty:SetText("Saved storage unavailable/pending — saved snapshots are not empty or reset.")
        end
        if self.selected then
            local found
            for _, r in ipairs(self.rows) do
                if r.key == self.selected.key then
                    found = r
                end
            end
            self.selected = found
        end
        self:Render()
        if self.details then
            self.details:Refresh()
        end
    end
    productionRefresh = uiState.Refresh
    function uiState:StopBuild()
        local ticket = consumeDispatch("StopBuild")
        local owner, permit = ticket and ticket.owner, ticket and ticket.permit
        if not preparationCurrent(owner) then
            return buildVersion
        end
        startupRecovery = nil
        if nativeInvalidate then
            nativeInvalidate()
        end
        readyScroll = nil
        setterLedger = nil
        local previous = continuity
        continuity = nil
        if permit ~= keepPaint then
            lastPaint = nil
        end
        pendingScroll = nil
        estimateTick = { elapsed = 0 }
        buildVersion = buildVersion + 1
        local version = buildVersion
        if owner then
            owner.version = version
        end -- Exact owned retirement, before cancellation callbacks.
        local job, driver = self.buildJob, self.buildDriver
        self.buildJob = nil
        if previous and permit ~= keepPaint then
            -- Explicit cancellation/publication retirement cannot strand an armed
            -- frozen paint. Revoke before any Cancel/native callback can reenter.
            pcall(ownedCall, "Retain", owner, nil, "refresh cancelled; showing last observed values")
        end
        if job then
            pcall(job.Cancel, job)
        end
        if buildVersion == version and preparationCurrent(owner) and driver then
            pcall(driver.SetScript, driver, "OnUpdate", nil)
            if buildVersion == version and preparationCurrent(owner) then
                pcall(driver.Hide, driver)
            end
        end
        return version
    end
    uiState.StopBuild = lifecycleEpoch(uiState.StopBuild)
    productionStopBuild = uiState.StopBuild
    function uiState:StartBuild()
        local ticket = consumeDispatch("StartBuild")
        local requiredSignal = ticket and ticket.permit
        normalizeSort()
        if not capturePlayerGUID() then
            return
        end
        local entryVersion, entryRender, entryHover, entryScroll =
            buildVersion, renderVersion, hoverVersion, scrollRequest
        local checked, coalesced = pcall(function()
            return self.buildJob
                and self.buildJob.status == "running"
                and matches(self.buildContext)
                and self.frame:IsShown()
        end)
        if
            entryVersion ~= buildVersion
            or entryRender ~= renderVersion
            or entryHover ~= hoverVersion
            or entryScroll ~= scrollRequest
        then
            return
        end
        if checked and coalesced then
            validateContinuity()
            return
        end
        if not checked then
            lastPaint = nil
        end
        local previous = continuity
        local owner = { version = buildVersion, render = renderVersion, hover = hoverVersion, scroll = scrollRequest }
        local version = ownedCall("StopBuild", owner, keepPaint)
        if buildVersion ~= version or not preparationCurrent(owner) then
            return
        end
        self.publishing = false
        local ctx, job, batch
        local preparing = true
        local function owns()
            return buildVersion == version and (not preparing or preparationCurrent(owner))
        end
        local function sameContext()
            if not owns() then
                return false
            end
            local ok, valid = pcall(function()
                return ctx and matches(ctx) and self.frame:IsShown()
            end)
            return ok and valid and owns()
        end
        local function paint(why, permit)
            if not owns() then
                return
            end
            ownedCall("Retain", preparing and owner or nil, permit, why)
            if not owns() then
                return
            end
            self.rows = self.rows or {}
            pcall(self.empty.SetText, self.empty, why)
            if not owns() then
                return
            end
            pcall(self.reason.SetText, self.reason, clean(self:DisplayStatus()))
            if not owns() then
                return
            end
            ownedCall("Render", preparing and owner or nil)
        end
        local function fail(why)
            if not owns() then
                return
            end
            local retired = ownedCall("StopBuild", preparing and owner or nil)
            if buildVersion ~= retired or self.buildJob ~= nil then
                return
            end
            version = retired
            paint(why)
        end
        local prepared, q = pcall(function()
            ctx = context()
            if owns() and sameContext() then
                return prepareContinuity(ctx, version, owner, previous, requiredSignal)
            end
        end)
        if not owns() then
            if q and continuity == q then
                continuity = nil
            end
            return
        end
        if not prepared then
            q = nil
        end
        local shownOK, shown = pcall(self.frame.IsShown, self.frame)
        if not owns() then
            return
        end
        if not shownOK then
            fail("Dashboard visibility unavailable; showing last observed values. Refresh to retry.")
            return
        end
        paint(
            shown and "Building saved dashboard incrementally; updating; Refresh to retry if interrupted"
                or "refresh deferred while hidden; reopen or Refresh to retry",
            q
        )
        if not owns() then
            return
        end
        shownOK, shown = pcall(self.frame.IsShown, self.frame)
        if not owns() then
            return
        end
        if not shownOK then
            fail("Dashboard visibility unavailable; showing last observed values. Refresh to retry.")
            return
        end
        if not shown then
            ownedCall("Retain", owner, nil, "refresh deferred while hidden; reopen or Refresh to retry")
            return
        end
        if not validSource(self.collector.db) then
            fail("Dashboard source unavailable/invalid; Refresh to retry.")
            return
        end
        local setup = pcall(function()
            if not ctx then
                ctx = context()
            end
            if not owns() or not sameContext() then
                return
            end
            local locale
            if env.GetLocale ~= nil then
                assert(type(env.GetLocale) == "function", "Invalid locale query")
                locale = env.GetLocale()
                if not owns() or not sameContext() then
                    return
                end
                assert(type(locale) == "string" and #locale > 0 and #locale <= 4096, "Invalid presentation locale")
            end
            local now = self.collector:Now()
            if not owns() or not sameContext() then
                return
            end
            job = V.NewBuildJob(ctx.db, ctx.fresh, ctx.options, now, displayCache, locale)
            if not owns() or not sameContext() then
                return
            end
            assert(
                type(job) == "table" and type(job.Step) == "function" and type(job.Cancel) == "function",
                "Invalid build job"
            )
            batch = S.NewFrameBatch(env)
            if not owns() or not sameContext() then
                return
            end
            assert(type(batch) == "table" and type(batch.Step) == "function", "Invalid frame batch")
        end)
        if not owns() then
            if job and self.buildJob ~= job then
                pcall(job.Cancel, job)
            end
            return
        end
        if not setup then
            if job then
                pcall(job.Cancel, job)
            end
            fail("Dashboard build setup failed; saved data retained. Refresh to retry.")
            return
        end
        if not sameContext() then
            if job then
                pcall(job.Cancel, job)
            end
            fail("Dashboard build superseded; refresh to retry.")
            return
        end
        -- Do not expose the job before scheduler/native setup returns under the
        -- exact preparation owner. A same-build callback can win here too.
        local function setupCurrent()
            return owns() and self.buildJob == nil and sameContext() and owns() and self.buildJob == nil
        end
        local function current()
            return owns() and self.buildJob == job and sameContext() and owns() and self.buildJob == job
        end
        local ok = pcall(function()
            assert(job.status == "running", "Build setup rejected")
            if not self.buildDriver then
                local created = env.CreateFrame("Frame")
                if not setupCurrent() then
                    return
                end
                self.buildDriver = created
            end
            local driver = self.buildDriver
            assert(
                driver
                    and type(driver.SetScript) == "function"
                    and type(driver.Show) == "function"
                    and type(driver.Hide) == "function",
                "Scheduler unavailable"
            )
            driver:SetScript("OnUpdate", function()
                if not owns() or self.buildJob ~= job then
                    return
                end
                validateContinuity()
                if not owns() or self.buildJob ~= job then
                    return
                end
                local worked = pcall(function()
                    if not current() then
                        fail("Dashboard build superseded; refresh to retry.")
                        return
                    end
                    if combat() then
                        return
                    end
                    local success, reason = batch:Step(job, function()
                        return not combat() and current()
                    end)
                    if not owns() or self.buildJob ~= job then
                        return
                    end
                    if not success then
                        fail("Dashboard frame batch failed: " .. reason .. "; saved data retained. Refresh to retry.")
                        return
                    end
                    if not current() then
                        fail("Dashboard build superseded; refresh to retry.")
                        return
                    end
                    if combat() or not current() then
                        return
                    end
                    if job.status == "complete" and job.completed then
                        local rows = job.rows
                        local retired = self:StopBuild()
                        if buildVersion ~= retired or self.buildJob ~= nil or self.buildBatch ~= batch then
                            return
                        end
                        version = retired
                        if not sameContext() or combat() then
                            if owns() then
                                paint("refresh superseded or safety deferred; Refresh to retry")
                            end
                            return
                        end
                        if not owns() then
                            return
                        end
                        self.publishing = true
                        self.rows = rows
                        self.completed = { rows = rows, context = ctx }
                        self.retained = false
                        self.presentation = nil
                        readyScroll = job.scrollEvidence
                                and {
                                    evidence = job.scrollEvidence,
                                    completed = self.completed,
                                    rows = rows,
                                    context = ctx,
                                    db = ctx.db,
                                    optionsRef = self.options,
                                    version = version,
                                }
                            or nil
                        self.offset = math.max(0, math.min(self.offset, math.max(0, #rows - G.pageRows)))
                        self.selected = nil
                        for n = self.offset + 1, math.min(#rows, self.offset + G.pageRows) do
                            if rows[n].key == self.restoreKey then
                                self.selected = rows[n]
                            end
                        end
                        self.restoreKey = nil
                        self.empty:SetText(
                            "No snapshot matches the selected view and filters; saved data is unchanged."
                        )
                        if not owns() then
                            return
                        end
                        if not sameContext() then
                            self.publishing = false
                            paint("refresh superseded; Refresh to retry")
                            return
                        end
                        self.reason:SetText(
                            clean(Dashboard.StatusText(self.collector.reason, self.collector.blockReason))
                        )
                        if not owns() then
                            return
                        end
                        if not sameContext() then
                            self.publishing = false
                            paint("refresh superseded; Refresh to retry")
                            return
                        end
                        local startupNative = self.Render == productionRender
                            and native
                            and not native.disabled
                            and native
                        local startupCompleted = self.completed
                        local rendered = self:Render()
                        if not owns() then
                            return
                        end
                        self.publishing = false
                        if not sameContext() then
                            paint("refresh superseded; Refresh to retry")
                            return
                        end
                        if
                            startupNative
                            and native == startupNative
                            and rendered == false
                            and self.completed == startupCompleted
                            and self.rows == rows
                            and self.completed.context == ctx
                            and self.retained
                            and self.presentation == "native viewport unavailable; showing last observed values"
                            and native.disabled
                            and native.capabilityRetired
                            and native.migrated
                            and not native.pendingMigration
                            and not native.physicalDirty
                            and not native.migrating
                            and not native.unsafe
                            and not native.operation
                            and not nativeBusy
                        then
                            -- A failed physical native publication is not made ready here.
                            -- Only a subsequent, fully audited ordinary saved-view build may
                            -- replace the retained presentation. This transition occurs once:
                            -- replacement legacy publications cannot capture an enabled native.
                            local innerQ = {
                                version = buildVersion,
                                render = renderVersion,
                                epoch = writeEpoch,
                                scroll = scrollRequest,
                                offset = self.offset,
                                native = native,
                                frame = self.frame,
                                viewport = self.viewport,
                                roster = self.widgets,
                                completed = self.completed,
                                rows = rows,
                                context = ctx,
                                contextOptions = ctx.options,
                                options = self.options,
                                db = collector.db,
                                fresh = collector.fresh,
                                serial = collector.serial,
                                revision = collector.revision,
                                sourceRevision = ctx.storeRevision,
                                revisionReader = S.Revision,
                                refresh = productionRefresh,
                                start = productionStartBuild,
                            }
                            local function innerCurrent2()
                                return buildVersion == innerQ.version
                                    and renderVersion == innerQ.render
                                    and writeEpoch == innerQ.epoch
                                    and scrollRequest == innerQ.scroll
                                    and self.offset == innerQ.offset
                                    and native == innerQ.native
                                    and self.frame == innerQ.frame
                                    and self.viewport == innerQ.viewport
                                    and self.widgets == innerQ.roster
                                    and self.completed == innerQ.completed
                                    and self.rows == innerQ.rows
                                    and self.completed.context == innerQ.context
                                    and ctx.options == innerQ.contextOptions
                                    and self.options == innerQ.options
                                    and collector.db == innerQ.db
                                    and collector.fresh == innerQ.fresh
                                    and collector.serial == innerQ.serial
                                    and collector.revision == innerQ.revision
                                    and S.Revision == innerQ.revisionReader
                                    and self.Refresh == innerQ.refresh
                                    and self.StartBuild == innerQ.start
                                    and self.Render == productionRender
                                    and self.retained
                                    and not self.publishing
                                    and not self.buildJob
                                    and self.presentation == "native viewport unavailable; showing last observed values"
                                    and native.disabled
                                    and native.capabilityRetired
                                    and native.migrated
                                    and not native.pendingMigration
                                    and not native.physicalDirty
                                    and not native.migrating
                                    and not native.unsafe
                                    and not native.operation
                                    and not nativeBusy
                            end
                            pcall(function()
                                innerQ.values = flatOptions(innerQ.options)
                                if not innerCurrent2() or not innerQ.values then
                                    return
                                end
                                local valid = matches(innerQ.context)
                                if innerCurrent2() and valid then
                                    startupRecovery = innerQ
                                end
                            end)
                        end
                        if rendered ~= false and not self.retained then
                            for n = 1, 3 do
                                local b = self.footer[n]
                                if type(b.SetEnabled) == "function" then
                                    b:SetEnabled(true)
                                end
                                if not owns() then
                                    return
                                end
                                if not sameContext() then
                                    paint("refresh superseded; Refresh to retry")
                                    return
                                end
                            end
                        end
                        if rendered ~= false and not self.retained and self.details then
                            self.details:Refresh()
                        end
                    elseif job.status ~= "running" then
                        fail(job.reason or "Dashboard build failed; saved data retained.")
                    end
                end)
                if not worked then
                    fail("Dashboard scheduler/build failed; saved data retained. Refresh to retry.")
                end
                if owns() then
                    validateContinuity()
                end
            end)
            if not setupCurrent() then
                return
            end
            driver:Show()
            if owns() and not sameContext() then
                fail("Dashboard build superseded; refresh to retry.")
            end
        end)
        if not ok then
            if job then
                pcall(job.Cancel, job)
            end
            fail("Dashboard scheduler unavailable; saved data retained. No synchronous fallback.")
            return
        end
        if setupCurrent() then
            -- All synchronous native/setup callbacks returned under the exact
            -- expected owner. Only now hand the job to its asynchronous guard.
            self.buildJob = job
            self.buildBatch = batch
            self.buildContext = ctx
            if continuity == q and q then
                q.job = job
                q.preparing = nil
            end
            preparing = false
        elseif job and self.buildJob ~= job then
            pcall(job.Cancel, job)
        end
    end
    productionStartBuild = uiState.StartBuild
    startupRecoveryTick = function()
        local q = startupRecovery
        if not q then
            return false
        end
        startupRecovery = nil -- Consume BEFORE every callback, including rejection/throw.
        local hover = hoverVersion -- Ordinary earlier hovers do not cancel this ticket.
        local entered = false
        pcall(function()
            local function ownerCurrent()
                return startupRecovery == nil
                    and buildVersion == q.version
                    and renderVersion == q.render
                    and writeEpoch == q.epoch
                    and hoverVersion == hover
                    and scrollRequest == q.scroll
                    and uiState.offset == q.offset
                    and native == q.native
                    and uiState.frame == q.frame
                    and uiState.viewport == q.viewport
                    and uiState.widgets == q.roster
                    and uiState.completed == q.completed
                    and uiState.rows == q.rows
                    and uiState.completed.context == q.context
                    and q.context.options == q.contextOptions
                    and uiState.options == q.options
                    and collector.db == q.db
                    and collector.fresh == q.fresh
                    and collector.serial == q.serial
                    and collector.revision == q.revision
                    and q.context.db == q.db
                    and q.context.fresh == q.fresh
                    and q.context.serial == q.serial
                    and q.context.revision == q.revision
                    and q.context.storeRevision == q.sourceRevision
                    and S.Revision == q.revisionReader
                    and uiState.Refresh == q.refresh
                    and q.refresh == productionRefresh
                    and uiState.StartBuild == q.start
                    and q.start == productionStartBuild
                    and uiState.retained
                    and not uiState.publishing
                    and not uiState.buildJob
                    and uiState.presentation == "native viewport unavailable; showing last observed values"
                    and native.disabled
                    and native.capabilityRetired
                    and native.migrated
                    and not native.pendingMigration
                    and not native.physicalDirty
                    and not native.migrating
                    and not native.unsafe
                    and not native.operation
                    and not nativeBusy
            end
            local function current()
                if not ownerCurrent() then
                    return false
                end
                local revision = q.revisionReader(q.db) -- Captured pure private-handle accessor, never a replacement.
                if not ownerCurrent() or revision ~= q.sourceRevision then
                    return false
                end
                -- Finish with bounded primitive-only comparisons, not callback-capable
                -- options helpers. In-place late changes must not inherit old admission.
                if type(q.values) ~= "table" or getmetatable(q.values) ~= nil then
                    return false
                end
                for i = 1, 2 do
                    local options = i == 1 and q.options or q.contextOptions
                    if type(options) ~= "table" or getmetatable(options) ~= nil then
                        return false
                    end
                    local count = 0
                    for k, v in next, options do
                        count = count + 1
                        if
                            count > 16
                            or (type(k) ~= "string" and type(k) ~= "number")
                            or (type(v) ~= "string" and type(v) ~= "number" and type(v) ~= "boolean")
                            or rawget(q.values, k) ~= v
                        then
                            return false
                        end
                    end
                    count = 0
                    for k, v in next, q.values do
                        count = count + 1
                        if count > 16 or rawget(options, k) ~= v then
                            return false
                        end
                    end
                end
                return ownerCurrent()
            end
            if not current() then
                return
            end
            local valid = flatEqual(q.options, q.values)
            if not current() or not valid then
                return
            end
            valid = flatEqual(q.contextOptions, q.values)
            if not current() or not valid then
                return
            end
            local revision = q.revisionReader(q.db)
            if not current() or revision ~= q.sourceRevision then
                return
            end
            valid = matches(q.context)
            if not current() or not valid then
                return
            end
            local shown = q.frame:IsShown()
            if not current() or shown ~= true then
                return
            end
            local blocked = combat()
            if not current() or blocked then
                return
            end
            local clockOK, now = pcall(collector.Now, collector)
            if not current() or not clockOK then
                return
            end
            local checked, clockValid = pcall(C.Integer, now, 0)
            if not current() or not checked or not clockValid then
                return
            end
            entered = true
            uiState:Refresh() -- Exact original identities only; never bypass a wrapper.
        end)
        -- No cleanup/retry can demote a newer owner. Once the normal rebuild is
        -- entered, even a failure belongs to its existing guarded lifecycle.
        return entered
    end
    function uiState:Toggle()
        if combat() then
            self.wantOpen = true
            self.collector.reason = "Dashboard deferred until out of combat."
            return
        end
        if not self:Create() then
            return
        end
        if self.frame:IsShown() then
            self.frame:Hide()
            -- Native Hide runs OnHide; the strict fixture Show/Hide mocks may not.
            if not self.frame:IsShown() and self.buildJob then
                local version = self:StopBuild()
                if version == buildVersion then
                    self:Retain("refresh cancelled while hidden; reopen or Refresh to retry")
                    self:Render()
                end
            end
        else
            self.frame:Show()
            self:Refresh()
        end
    end
    return uiState
end
