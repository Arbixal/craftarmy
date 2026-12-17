local lu = ...
local O = assert(loadfile("tests/fixtures/core_oversized.lua"))()
local T = {}

function T:testOriginalSparseRootAndDepthFourPair()
    local root = O.Holey(lu)
    O.Case(lu, {
        input = root,
        recipe = O.Leaves(root, 18000),
        native = 54000,
        hinted = 18257,
        raw = 18257,
    })
    local children = { O.Holey(lu), O.Holey(lu) }
    O.Case(lu, {
        input = O.Chain(children, 3),
        recipe = O.Wrap(
            O.Siblings(children, {
                O.Leaves(children[1], 18000),
                O.Leaves(children[2], 18000),
            }),
            3
        ),
        native = 108010,
        hinted = 36002,
        raw = 36011,
    })
end

local function tripleRecipe(children)
    -- Authored occurrence budget: 4 containers above the sparse arrays, then
    -- three array containers and 49,993 numeric leaves. The next edge rejects.
    local recipes, ordinal = {}, 0
    for k, child in pairs(children) do
        ordinal = ordinal + 1
        recipes[k] = O.Leaves(child, ordinal < 3 and 18000 or 13993, ordinal == 3)
    end
    return O.Wrap(O.Siblings(children, recipes), 3)
end

function T:testOriginalTripleCandidateCapFallsBack()
    local children = { O.Holey(lu), O.Holey(lu), O.Holey(lu) }
    O.Case(lu, {
        input = O.Chain(children, 3),
        error = "data traversal limit",
        recipe = tripleRecipe(children),
        native = 149993,
        hinted = 50001,
        raw = 50007,
    })
end

function T:testOriginalSparseAliasSearchDedupStillRejectsOccurrences()
    local shared = O.Holey(lu)
    local children = { shared, shared, shared }
    O.Case(lu, {
        input = O.Chain(children, 3),
        error = "data traversal limit",
        recipe = tripleRecipe(children),
        native = 149993,
        hinted = 18001,
        raw = 18011,
    })
end

function T:testOriginalTwoShared25000ArraysReject()
    local shared = O.Array(25000)
    local input, recipes, ordinal = { shared, shared }, {}, 0
    for k in pairs(input) do
        ordinal = ordinal + 1
        recipes[k] = O.Leaves(shared, ordinal == 1 and 25000 or 24997, ordinal == 2)
    end
    O.Case(lu, {
        input = input,
        error = "data traversal limit",
        recipe = O.Siblings(input, recipes),
        native = 149997,
        hinted = 0,
        raw = 256,
    })
end

return T
