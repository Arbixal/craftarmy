-- Host-only dispatcher. Python supplies reviewed, no-follow checked explicit paths.
-- Each file returns a fresh LuaUnit instance map; no global/addon discovery or downloads.
local function fail(message)
    io.stderr:write("BLOCKED: " .. message .. "\n")
    os.exit(2)
end

if #arg == 0 then
    fail("empty host selection; no migrated Lua tests executed")
end
local paths, seen = {}, {}
for _, path in ipairs(arg) do
    if
        type(path) ~= "string"
        or not (path:match("^tests/unit/test_[A-Za-z0-9_]+%.lua$") or path:match(
            "^tests/integration/test_[A-Za-z0-9_]+%.lua$"
        ) or path:match("^tests/extended/test_[A-Za-z0-9_]+%.lua$"))
        or seen[path]
    then
        fail("unsafe or duplicate host path")
    end
    seen[path] = true
    paths[#paths + 1] = path
end
table.sort(paths)

local luaunit = assert(loadfile("tests/vendor/luaunit/luaunit.lua"))()
local runner = luaunit.LuaUnit.new()
local instances = {}
for fileIndex, path in ipairs(paths) do
    local chunk, reason = loadfile(path)
    if not chunk then
        fail("host input unavailable: " .. tostring(reason))
    end
    -- Fresh assignment scope per test file; standard libraries remain ordinary host Lua.
    -- Not a security sandbox. Test setup/teardown owns mutation cleanup within a process.
    setfenv(chunk, setmetatable({}, { __index = _G }))
    -- Keep LuaUnit's early-exit guard active during registration as well as execution.
    runner:registerSuite()
    local ok, suite = pcall(chunk, luaunit)
    runner:unregisterSuite()
    if not ok or type(suite) ~= "table" or getmetatable(suite) ~= nil then
        fail("host file must return a plain LuaUnit instance map: " .. path)
    end
    local names, count = {}, 0
    for name, instance in pairs(suite) do
        if type(name) ~= "string" or not name:match("^[%a_][%w_]*$") then
            fail("invalid host instance name")
        end
        if name:match("^test") and type(instance) == "function" then
            count = count + 1
        elseif name:match("^Test") and type(instance) == "table" and getmetatable(instance) == nil then
            local methods = 0
            for key, value in pairs(instance) do
                if type(key) == "string" and key:match("^test") then
                    if type(value) ~= "function" then
                        fail("invalid test method")
                    end
                    methods = methods + 1
                end
            end
            if methods == 0 then
                fail("empty host test class")
            end
            count = count + methods
        else
            fail("invalid host test instance")
        end
        names[#names + 1] = name
    end
    if count == 0 then
        fail("empty host test file: " .. path)
    end
    table.sort(names)
    for _, name in ipairs(names) do
        -- File prefix avoids cross-file name collisions without global registration.
        instances[#instances + 1] = { "TestFile" .. fileIndex .. "_" .. name, suite[name] }
    end
end
runner:setOutputType("text") -- No environment-selected output files or argument filtering.
local failures = runner:runSuiteByInstancesNoCmdLineParsing(instances)
os.exit(failures == 0 and 0 or 1)
