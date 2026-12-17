-- Only an already-installed Lua 5.1 runtime is approved for this standalone runner.
local namespace = {}
for _, name in ipairs({
    "Core",
    "Storage",
    "Data",
    "Knowledge",
    "Collectors",
    "KnowledgeCheck",
    "Details",
    "ViewModel",
    "Dashboard",
    "SelfTests",
    "Commands",
}) do
    local chunk, why = loadfile("CraftArmy/" .. name .. ".lua")
    assert(chunk, why)
    chunk("CraftArmy", namespace)
end
local result = namespace.SelfTests.Run()
for _, line in ipairs(result.lines) do
    print(line)
end
print(result.passed .. " passed; " .. result.failed .. " failed (pure fixtures only)")
if result.failed > 0 then
    os.exit(1)
end
