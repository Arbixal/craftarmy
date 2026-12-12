-- Shared lazy normal cases; rich execution and observer remain separately gated.
local lu = ...
local fixture = assert(loadfile("tests/fixtures/startup_dashboard.lua"))()
return fixture.Suite(lu, 17)
