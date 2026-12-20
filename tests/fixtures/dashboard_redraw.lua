-- R01 synthetic host. Importing this module does not load the addon or acquire an account.
local Accounts = assert(loadfile("tests/fixtures/viewport_accounts.lua"))()
local Runtime = assert(loadfile("tests/fixtures/viewport_runtime.lua"))()
local Widgets = assert(loadfile("tests/fixtures/viewport_widgets.lua"))()
local F = {}

function F.modules()
    local ns = Runtime.Modules()
    assert(loadfile("CraftArmy/Commands.lua"))("CraftArmy", ns)
    return ns
end

local function character()
    return { guid = "Player-Fixture-A", name = "Fixture", realm = "Synthetic" }
end

function F.dbWith(ns, fields)
    local C, obs = ns.Core, {}
    local db = assert(C.Open(nil))
    for k, v in pairs(fields) do
        obs[k] = C.Observation("observed", v, 10, "fixture")
    end
    assert(C.Apply(db, character(), {
        skillLineID = 2913,
        parentID = 773,
        profession = 13,
        expansionID = 11,
        name = "Inscription",
        expansionName = "Midnight",
    }, obs, 10, "fixture-build"))
    return db
end

local function seed(ns, eq)
    local packs = Accounts.K09Packs(ns, eq)
    eq(#packs, 8, "eight genuine producer packs")
    local db = assert(ns.Core.Open(nil))
    for _, p in ipairs(packs) do
        assert(ns.Core.Apply(db, unpack(p)))
    end
    return db, packs
end

function F.applyPack(ns, db, p, guid, at)
    local who = assert(ns.Core.Copy(p[1]))
    who.guid = guid or who.guid
    assert(ns.Storage.Apply(db, who, p[2], p[3], at or p[4], p[5]))
end

local function environment(ns, eq, plain)
    local env, state = Accounts.fixtureAPI(character(), eq)
    Widgets.Legacy(env, eq)
    -- Legacy allocates a distinct method table per environment. Keep inherited slots.
    local m = getmetatable(env.UIParent).__index
    local range, value = m.SetMinMaxValues, m.SetValue
    function m:SetMinMaxValues(low, high)
        if self.kind ~= "Slider" then
            return range(self, low, high)
        end
        assert(ns.Core.Finite(low) and ns.Core.Finite(high) and low <= high)
        self.minimum, self.maximum = low, high
        self.style.SetMinMaxValues = { low, high }
        self:SetValue(self.value or low)
    end
    function m:SetValue(n)
        if self.kind == "Slider" then
            assert(ns.Core.Finite(n))
            n = math.max(self.minimum or 0, math.min(self.maximum or 0, n))
        end
        value(self, n)
    end
    function m:ClearLines()
        self.lines, self.nativeLink = {}, nil
    end
    function m:SetOwner(owner, anchor)
        self.owner, self.ownerAnchor = owner, anchor
    end
    function m:SetHyperlink(link)
        self.nativeLink = link
        self.lines[#self.lines + 1] = "Native item: " .. link
        self.lines[#self.lines + 1] = "Third-party BIS |A:Native-BIS:12:12|a"
    end
    function m:AddLine(line)
        assert(type(line) == "string")
        self.lines[#self.lines + 1] = line
    end
    if not plain then
        local show, hide = m.Show, m.Hide
        function m:Show()
            local was = self.shown
            show(self)
            if not was and self.scripts.OnShow then
                self.scripts.OnShow(self)
            end
        end
        function m:Hide()
            local was = self.shown
            hide(self)
            if was and self.scripts.OnHide then
                self.scripts.OnHide(self)
            end
        end
    end
    env.debugprofilestop = function()
        return 0
    end
    return env, state
end

function F.direct(ns, eq, db, plain)
    local env = environment(ns, eq, plain)
    local c = ns.Collectors.New(env, db)
    return ns.Dashboard.New(env, c), env, c
end

local function drive(pending, tick, checkpoint, label)
    local ticks = 0
    while pending() do
        ticks = ticks + 1
        assert(ticks < 10000, label .. " did not finish")
        tick()
        if checkpoint then
            checkpoint(label)
        end
    end
end

function F.redrawPump(ui, checkpoint)
    drive(function()
        return ui.buildJob
    end, function()
        ui.buildDriver.scripts.OnUpdate()
    end, checkpoint, "R01 actual dashboard frame")
end

function F.redrawFixture(ns, eq, checkpoint)
    local env, state = environment(ns, eq)
    local db, packs = seed(ns, eq)
    env.CraftArmyDB = db
    env.DEFAULT_CHAT_FRAME = { AddMessage = function() end }
    local cmd = ns.Commands.New(env)
    cmd:Login()
    drive(function()
        return not ns.Storage.IsHandle(cmd.collector.db)
    end, function()
        cmd.storageFrame.scripts.OnUpdate()
    end, checkpoint, "R01 startup")
    local ui = cmd.dashboard
    ui:Toggle()
    F.redrawPump(ui, checkpoint)
    return ui, env, state, cmd, packs
end

-- Compare raw edges, including cycles, not values supplied by __index or __eq.
function F.frozen(lu, root)
    local records = {}
    local function visit(t)
        if type(t) ~= "table" or records[t] then
            return
        end
        local record = { meta = getmetatable(t), edges = {} }
        records[t] = record
        for k, v in next, t do
            record.edges[k] = v
            visit(v)
        end
    end
    visit(root)
    return function()
        for t, record in pairs(records) do
            lu.assertTrue(rawequal(getmetatable(t), record.meta), "graph metatable")
            for k, v in next, record.edges do
                local actual = rawget(t, k)
                if not rawequal(actual, v) then
                    lu.assertTrue(type(actual) == "number" and actual ~= actual and v ~= v, "raw graph edge")
                end
            end
            for k in next, t do
                lu.assertTrue(record.edges[k] ~= nil, "added graph edge")
            end
        end
    end
end

return F
