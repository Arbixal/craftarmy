-- Run from the repository root: lua5.1 tests/guide_probe.lua.
-- Pure injected fixtures, never native API/permission/performance evidence.
local namespace = {}
local forbidden = function()
    error("load-time native call", 0)
end
local keys = {
    "CreateFrame",
    "UnitGUID",
    "GetBuildInfo",
    "GetLocale",
    "GetServerTime",
    "InCombatLockdown",
    "debugprofilestop",
    "GetTimePreciseSec",
    "GetProfessions",
    "GetProfessionInfo",
    "print",
    "issecretvalue",
}
local saved = {}
for _, key in ipairs(keys) do
    saved[key] = _G[key]
    _G[key] = forbidden
end
local tables = {
    "C_TradeSkillUI",
    "C_ProfSpecs",
    "C_Traits",
    "C_Item",
    "C_Bank",
    "C_CraftingOrders",
    "C_AddOns",
    "Auctionator",
    "ProfessionsFrame",
    "CraftArmyDB",
    "CraftArmyDiagnosticsDB",
}
for _, key in ipairs(tables) do
    saved[key] = _G[key]
    _G[key] = setmetatable({}, { __index = forbidden, __newindex = forbidden })
end
local oldSlash, oldAlias = _G.SlashCmdList, _G.SLASH_CRAFTARMYGUIDEPROBE1
_G.SlashCmdList = {}
for _, file in ipairs({ "Core.lua", "Capture.lua", "SelfTests.lua", "Commands.lua" }) do
    local chunk, reason = loadfile("CraftArmy_GuideProbe/" .. file)
    assert(chunk, reason)
    chunk("CraftArmy_GuideProbe", namespace)
end
assert(_G.SLASH_CRAFTARMYGUIDEPROBE1 == "/cagprobe")
assert(type(_G.SlashCmdList.CRAFTARMYGUIDEPROBE) == "function")
_G.SlashCmdList, _G.SLASH_CRAFTARMYGUIDEPROBE1 = oldSlash, oldAlias
for _, key in ipairs(keys) do
    _G[key] = saved[key]
end
for _, key in ipairs(tables) do
    _G[key] = saved[key]
end
local runner = namespace.NewSelfTests()
while runner.Step() do
end
local result = runner.Status()
for _, failure in ipairs(result.failures) do
    io.stderr:write(failure, "\n")
end
print(
    string.format(
        "%d/%d pure Guide Probe full fixtures passed; native behavior UNVERIFIED",
        result.passed,
        result.total
    )
)
if result.passed ~= result.total or not result.finished then
    os.exit(1)
end
