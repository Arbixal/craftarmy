-- Lazy composition only; scenarios and their oracles belong to the host.
local Factory = {}

function Factory.Bind(options)
    local Runtime = assert(loadfile("tests/fixtures/viewport_runtime.lua"))()
    local Scroll = assert(loadfile("tests/fixtures/viewport_scroll.lua"))()
    local Widgets = assert(loadfile("tests/fixtures/viewport_widgets.lua"))()
    local check, eq = options.check, options.eq
    local function new(count, tap)
        local ns = Runtime.Modules()
        local refresh = Runtime.BindRefresh({ ns = ns, check = check, eq = eq })
        local packs
        local scroll = Scroll.Bind({
            refresh = refresh,
            check = check,
            eq = eq,
            getPacks = function()
                if not packs then
                    packs = Scroll.SeedPacks({ ns = ns, check = check, eq = eq })
                end
                return packs
            end,
            installWidgets = function(env)
                Widgets.Legacy(env, eq)
            end,
        })
        local ui, env, collector, state, root, settle, step
        if count then
            ui, env, collector, state, root, settle = scroll.rich(count, tap)
            step = function()
                ui.buildDriver.scripts.OnUpdate(ui.buildDriver, 0.016)
            end
        else
            ui, env, collector, state, root, settle, step = refresh.fixture()
        end
        return {
            ns = ns,
            refresh = refresh,
            scroll = scroll,
            ui = ui,
            env = env,
            collector = collector,
            state = state,
            root = root,
            settle = settle,
            step = step,
        }
    end
    local function pack(...)
        return { n = select("#", ...), ... }
    end
    local function atPaint(f, object, key, action, body)
        local restores, armed, reached = {}, false, false
        local function replace(t, k, value)
            local own = rawget(t, k)
            restores[#restores + 1] = function()
                t[k] = own
            end
            t[k] = value
        end
        local ok, why = xpcall(function()
            local delegate = object[key]
            check(type(delegate) == "function", "AtPaint delegate")
            replace(object, key, function(...)
                local result = pack(delegate(...))
                if armed and not reached then
                    reached = true
                    action(...)
                end
                return unpack(result, 1, result.n)
            end)
            local render = f.ui.Render
            replace(f.ui, "Render", function(...)
                local previous = armed
                armed = true
                local result = pack(pcall(render, ...))
                armed = previous
                if not result[1] then
                    error(result[2], 0)
                end
                return unpack(result, 2, result.n)
            end)
            body()
        end, debug.traceback)
        for i = #restores, 1, -1 do
            restores[i]()
        end
        assert(ok, why)
        return reached
    end
    return {
        NewRich = function(count, tap)
            return new(count, tap)
        end,
        NewPlain = function()
            return new()
        end,
        AtPaint = atPaint,
    }
end

return Factory
