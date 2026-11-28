# U21 — ready legacy tuple-allocation contract

PRIMARY settled revision1, 2026-11-27. User approved the allocation-only source follow-up
with **“Yes”** after U20. This is not startup recovery, native re-enable or a new frame pool.
The implementation authority and serial execution state are in TASKS U21.

## Exact source boundary

`CraftArmy/Dashboard.lua` may change only its loaded marker to `0.2.0-mvp+u21.1`, add one
allocation-free private argument validator/comparator beside `sameSetting`, and adapt the
legacy Render-local `draw` function. Everything else in that file stays byte-identical.
In particular `setting`, `sameSetting`, `recordSetting`, native rendering, `guard`,
`paintCurrent`, `cheapCurrent`, admission/reuse predicates, ledger creation/publication,
final certification, epochs and owner handling are unchanged.

The optimized branch is selected only by `admitted and reuse and group and setters`.
All other calls follow the existing candidate construction/comparison path. A qualified
branch avoids the lookup candidate on both hits and misses; a physical setter still
constructs its post-call tuple through unchanged `setting` as before. Do not optimize
failure allocations, native/shared `setting`, non-ready paints, mutable maps or closures.

## Validator/comparator and ordering

Use one private local helper taking `(previous, method, fn, ...)` and returning two booleans:
argument validity and exact match. No tables/closures/pack/unpack/string construction or
mutable cache in this helper. It must accept exactly the existing domain: function `fn`,
arity 0–4 from `select('#', ...)`, nil/boolean/string/finite number arguments. NaN, ±infinity,
tables/functions/threads/userdata and >4 arguments invalidate the paint ledger even if an
earlier argument/method/arity mismatches. Never coerce; Lua primitive equality distinguishes
false/nil and strings/numbers, treats ±0 equally, and counts explicit trailing nils.
Method, function identity and arity must all match before a hit can be true. Validate the
entire domain without early match/mismatch return that conceals invalid later arguments.

Preserve the original sequence: admitted entry guard; group lookup; single `w[method]`
lookup where old candidate was built; validity decision/invalidation; then (only if valid,
reuse and valid ledger) `paintCurrent` assertion before previous lookup and another after
the comparison; on miss the original guard/re-read `w[method]`/physical call/guard and
post-call recording. Resolving previous must remain after the first assertion. If useful,
validate with `previous=nil` before that assertion and compare again after resolving
previous; duplicated primitive comparison is permitted, allocating a candidate is not.
Do not read widget methods additional times or move native/indexing/metatable boundaries.
Calls after ledger invalidation still observe the same physical effects and failure path.

## Immutable sharing and ledger semantics

On exact hit pass the **same private previous entry** to unchanged `recordSetting`.
Entries contain only method/function/arity and valid primitives, are never mutated in
production, and carry no map/owner/row/predecessor links. Sharing those entries is permitted;
sharing/recycling mutable ledgers, settings maps or seen maps is not. Each paint retains its
fresh maps, 2048-widget/4096-entry bounds and original success/publication/epoch rules.

Within-paint precedence is unchanged: a group already seen uses this paint's value, including
nil after a failed alias; otherwise read predecessor's group. Texture and visibility aliases
share groups but require exact method identity. A successful nil/true return records the
post-call tuple; false/number/string results record nil; thrown setters/reentry/stale owners
retain original pcall/guard/retirement behavior. No outer invocation may mutate a prior
entry/map, publish over a newer owner, or resume physical writes on a stale hit.

## Required rejecting and semantic coverage

New `tests/setter_allocation.lua` uses helper-only fixture slices, unchanged modules and real
production callbacks. No old case body/list is executed for fixture setup. Optional sole
argument `--baseline` loads ONLY Dashboard from the frozen U21 preimage; every other module
and helper remains unchanged. It must produce nonzero genuine REDs against accepted U19,
not a build-marker assertion. Baseline is never installed/copied over production.

- Count calls of the actual unchanged tuple constructor with identity-preserving debug hooks,
  not a Render wrapper or a renamed counter. Explain why each qualified valid call executes
  its literal table constructor; independently test exact-hit tuple identity reuse. Hook
  overhead is not CPU evidence. On rich ready legacy/fallback48/96 one3 and warm10, reject
  baseline lookup candidates: <=200 constructors/one3, <=2000/warm10, versus U20's
  1814/paint baseline. Keep real destination, operation/body, surface/tree/normal+Shift hover,
  saved-root/row freshness and flat-bounded ledger proofs. No weakening old budgets.
- Explicit nil/false/zero/±0/string/number, arities0–4/trailing nils, each whitelist method,
  method-function replacement, changed arguments, same-paint hits/misses, texture/visibility
  alias succession and failed alias nil-shadow. Invalid primitives/nonfinite/>4 invalidate
  even after earlier mismatch; physically call or fail just as baseline. Include nonfunction
  method behavior. Successful nil/true, false/other returns and throwing setters retain semantics.
- Snapshot prior ledger/maps/entries, show hits share only immutable tuples while current
  maps are fresh; no retained history links. Cover hit and real-call reentry/newer-owner
  refusal, root/options/epoch revocation/final boundary failure and full rebuild recovery.
- Healthy native and direct/non-ready/wrapped/timer/publication controls do not enter the
  helper or reduce old constructor semantics. Full existing U19 full18 is mandatory, in
  addition to the new runner (full19). Retain all stress cases and full correctness assertions.

Record exact expected versus observed constructor counts and all RED/GREEN failures. No FPS,
bytes saved, latency, GC/leak cause, client smoothness or native API claim follows from local
count tests. No user-native request is currently justified. Unresolved startup issue and U20
L1 remain separate and unchanged. Independent executable verification remains NOT RUN after
the earlier denial; independent review is full STATIC, followed by separately attributed
PRIMARY full19 execution/local acceptance.
