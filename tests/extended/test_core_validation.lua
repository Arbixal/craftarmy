-- Extended only: registration does not construct or execute the large workload.
local lu = ...
local F = assert(loadfile("tests/fixtures/core_validation.lua"))()
local T = {}

function T:testRepeatedAliasesExact50000And50001Visits()
    local C = F.Namespace().Core
    local db = F.AliasBoundary()
    local verify = F.Unchanged(lu, db)
    lu.assertEquals(F.Occurrences(db), 50000)
    local output = C.Copy(db)
    lu.assertNotNil(output)
    lu.assertNotIs(output.a, db.a)
    lu.assertNotIs(output.a, output.b)
    output.a[1] = 7
    lu.assertEquals(output.b[1], 0)
    lu.assertEquals(db.a[1], 0)
    lu.assertIs(C.Open(db), db)
    verify()
    db.padding[25995] = 0
    lu.assertEquals(F.Occurrences(db), 50001)
    verify = F.Unchanged(lu, db)
    local value, why = C.Copy(db)
    lu.assertNil(value)
    lu.assertStrContains(why, "data traversal limit")
    lu.assertNil(C.Open(db))
    verify()
end

return { TestCoreValidationExtended = T }
