# U16a — Ready-list scrolling, preserving refresh validation

## Goal

Remove full snapshot expansion and duplicated root checks from ordinary **ready schema2
scroll repaints**, using compact prepared eligibility/provenance from the incremental build.
Preserve the accepted refresh/handoff audits, direct Render behavior, clocks, estimates,
snapshots, filter/sort, hovers and warnings. This is the first, intentionally bounded stage;
it is NOT a claim that all rendering is processing-free.

## Why

[Requirement and evidence](scroll-performance-investigation.md). User approves the staged
approach: “Yes, that's fine” to optimizing ordinary scrolling first while leaving refresh
validation unchanged, with remaining render preparation afterward. The earlier existing-work
checkpoint prerequisite is COMPLETE at `cfb72b54b0903f9cb43a4c9be9ccd1d088d03fc2`, verified
local/liveoriginmain/tracking SHA and clean tree before any U16 code. No more Git mutations.

## Run state

**READY2026-11-20 — PRIMARY settles the staged contract; one synchronous implementer.**
Prior architect BLOCKED report/denied planning edit is preserved in TASKS history; no retry,
bypass or architect execution attribution. Source-certification choice: keep the existing
full refresh/handoff eligibility reads EXACT, never grant pending continuity from prepared
evidence alone. Compatibility choice: preserve all old clock/estimate/native-call behavior;
NO old functional test adaptations, only two loaded-build expectations. No active writer
at contract preparation. Primary freezes actual checkpoint-plus-planning tree under ignored
`artifacts/u16a-comparison/`; agents read it only. No runtime/test edits before delegation.

## Design — serial pieces and exact decisions

### 1. Baseline and rejecting regressions

Inspect scripts and verify HEAD/index/inventory/packet/preimages, installed runtimes only.
Run existing12commands serially before runtime edits. Add `tests/scroll_performance.lua`
with native-compatible widgets and actual production wheel/slider callbacks. Reuse helper
prefix of refresh runner without executing its case list. Create rich48/96record schema2
fixtures from the retained K09 eight observation packs as in the inspected investigation;
private roots only, restore temporary observers on success/failure. Ordinary scroll tests
must fail on unchanged production for Active reads/record copies/check-count bounds before
fixing runtime; not merely source-string checks or a fabricated renderer.

### 2. Prepare compact source evidence in existing build units — depends on1

`V.NewBuildJob` gains an ephemeral `scrollEvidence` map **keyed by included row identity**.
During the existing one-item row unit, after V.Row/include, prepare at most one entry from
the already validated detached `item.g`. No S.Active/Read or second iteration/expansion.
Entry holds only original guid/id/generation/profession family, active token, active-eligible
boolean, concentration-capability boolean, and optional scalar Concentration provenance.
Use the same criteria as Dashboard's current `activeIdentity` and `provenance`: exact
Data.Capabilities tuple, not archived, generation/id/family agree; provenance only successful
observed last+attempt, including status/generation/observation/source/build, attempt status/
time/source, currency/quantity/cap/cycle/rate. No whole g/fields/catalogue/value/tooltip/row
copy in each entry; at most32scalar leaves (token table is opaque identity, not traversed).
No saved values or row fields changed. Ineligible/N/A/archive entries explicitly disable
decorations instead of guessing known applicability. Token obtained during the row unit;
existing revision/job guards still reject changed builds before publication.

Keep existing build/sort/freshness phases and step counts; add no synchronous account loop.
Publish map reference with complete rows in O(1); clear it on failed/cancelled jobs. It may
be exposed on the ephemeral build job like job.rows, never persisted to SavedVariables.
Dashboard stores it in a private ready-scroll record bound to completed object, rows,
context, source handle and the build result, not merely a GUID/id dictionary.

### 3. Owned ready-scroll use and consolidated guards — depends on2

Use a private sentinel in the existing one-shot `ownedCall`/consumeDispatch mechanism.
`ScrollTo` and the queued-scroll branch of frame OnUpdate may dispatch Render with this
permit. Public signatures stay unchanged, including transparent self-only wrappers. No
ambient fast-mode flag: nested unowned Render consumes no inherited permission. Direct
Render, initial/publication paint,30second timer-only paint, row selection, retained/pending
scroll and legacy schema1 retain their existing production path. These are real production
paths, not a test-only compatibility switch. Drag+timer shared paint may use ready-scroll
permit but retains its one shared clock/estimate behavior and timer reset.

Before using fast eligibility evidence require: completed/rows/context/source identities
match private ready record, not retained/building/publishing, existing source/options/
freshness/serial/collector+storage-revision checks pass, and at most12destination rows have
matching evidence identity/generation/family. If unavailable, use existing ordinary Render
path; no synchronous priming/full-map traversal to enable optimization. Clear private ready
record on StopBuild, Retain, DropCompleted/hide/failure/supersession; publication installs
only its exact successor. No old map may revive after a newer paint/preparation wins.

Within permitted ready Render guard, consolidate the identical `validSource` then `matches`
sequence to ONE `matches` check (matches already calls validSource/S.Check). Do NOT remove
before/after-native checks: after protected/native calls, scalar owner/version/render/rows/
completed/private-record checks must still reject replacements before further widget access.
No global guard simplification outside this ready-scroll path. Keep root/directory rejection,
options/GUID/source drift, combat/visibility behavior, nested ownership and failure cleanup.

**PRIMARY scoped legacy correction2026-11-20:** the new scroll dispatch's owner must NOT
be retired merely because a native callback queues another target on the SAME view/paint.
Legacy U14 SAME_OWNER intentionally permits that queue on success, but a failed native
paint retains/demotes the partial view and clears its same-view queues. The initial U16a
owner tied preparationCurrent to scrollRequest, incorrectly suppressing this failure cleanup.
Permit ONLY a private `queueIndependent=true` field on the two new scroll-paint owner
records; preparationCurrent's final request test becomes `(owner.queueIndependent or
owner.scroll==scrollRequest)`. Existing preparation owners never carry this flag and retain
all old request checks. Build/render/hover/version/rows/completed/source/context checks remain
unchanged, so newer completed paints/builds are still protected. This restores the genuine
production pre-U16 same-view queue semantics, not a test bypass. Add rejecting NEW regressions
for queue-then-throw during actual ready native paint and queue-then-throw at clock (protected
clock failure keeps observed display and the latest queued target), alongside existing newer
build/paint/queue ownership coverage. No legacy test or other guard modification authorized.

In ready candidate-cache finalization, use its prepared eligibility/provenance, not S.Active.
Check visible row/token identity under the existing before/after guards. A mismatched token
or retired evidence fails closed; eligibility false disables dot/estimate cache flags; require
rowProvenance before carrying the scalar estimate provenance. Data displayed remains the
already built row, never newly read mutable source data. Do not trust an opaque token as
proof of arbitrary raw nested-source validity. **prepareContinuity still executes the full
S.Active audits for every visible candidate before granting any pending refresh/handoff
decoration**, exactly as before, including rejection of selected record/catalogue corruption.
Ready cached paint is NOT a new live source certificate. This is the settled safety boundary.

### 4. Safety/operation tests and scoped docs — depends on3

All existing SelfTests and additive functional cases/fixtures/assertions/workloads frozen.
Only tests/refresh_continuity.lua TWO expected build literals `p04.1`→`u16a.1`; Dashboard
private loaded build becomes `0.2.0-mvp+u16a.1`. No marker interview/native diagnostic ask.
Unexpected legacy failure stops for primary inspection, not a broader adaptation.

New runner covers:
- Actual rich48/96row wheel5 callbacks/5paints: S.Active=0, S.Read=0, no record/catalogue/
  expanded-generation C.Copy, no iterator/build/row/sort/collection/identity queries. Small
  options-only copies allowed (at most2perpaint plus existing one scroll request snapshot;
  require actual five-wheel total<=15). Checks<=2*instrumented mock-widget calls+256perpaint;
  five-wheel total<=24000 (old41522 rejects). These are deterministic operation ceilings,
  not host-ms limits. Count matches/source checks without changing their behavior.
- Same12widget reuse/counts at48/96 rows; work is independent of totalrows for same visible
  shape. Drag100events→onepaint; unchanged100offsets→zero paints/Active reads; existing wheel
  cancels drag and reentry/latest-target behavior. No new frame driver or per-scroll job.
- Single clock and at most12Concentration estimates perpaint unchanged; current math,
  labels, invalid/backward clocks, observed/full/N/A, native class/gear/Knowledge visuals,
  current-dot layout and normal/Shift tooltips agree with ordinary direct Render for same
  target/context/clock. Sorting/filter membership and saved root/fresh/rows/token identities
  remain unchanged by UI work. All metadata leaves bounded/no g/catalogue retention.
- Full continuity Active audits still run<=12/exact existing semantics on ordinary refresh
  after optimized scroll, no repeat reads on coalesced pending builds; dots/cyan frozen,
  new-observation whole-cell handoff coherent, native successful-nil font labels accepted.
- Selected compact record and catalogue nested corruption before refresh still fails closed
  in the unchanged full audits even when token is unchanged; no prepared-only eligibility.
  Intentional private corruption is isolated from read-only UI proof; never repair/reset.
- Root/directory detach, source/rows/completed/options/GUID/fresh/revision/token change,
  hide/combat/pending/failure and supersession cannot lend stale fast permission/evidence.
  Inject native/protected failure and reentry at source check/token/clock/widget boundaries,
  transparent Render wrappers and nested direct Render. No obsolete cleanup overwrites the
  newer owner/queue/status/rows. Direct Render still exercises the old full-read path.

Root README current stage/build/developer command; dashboard README prepend U16a section,
all P04-and-older history byte-exact. Explicitly disclose residuals: refresh/handoff/direct/
timer paints remain full-validation paths; cheap progress/estimate maths and native layout/
font dispatch remain during scroll in this FIRST stage. Full prepared display packets,
timer epochs and changed-property/layout/font work are follow-up, not silently delivered or
new old-test rewrites. No native speedup or zero-processing-render claim from host profiling.

### 5. Final suites/proofs/freeze — depends on4

Run all13commands serially to terminal completion on final targets. Record baseline/red/
green/failure chronology, exact old-refresh two-literal reversal, six target hashes,
five immutable preimages and protected source/test/docs/icon/TOC/inventory/HEAD/index proofs.
No code edits after freeze until primary-reviewed correction. Primary independently creates
full actual diff including new runner, obtains independent full static review, separately
runs final primary checks and profiles old/new with the existing ignored benchmark unchanged.
Never overwrite baseline logs. Independent execution denied means NOT RUN/no retry/bypass
or primary reattribution. Platform/.NET/React N/A; no deployment/workflow change.

## Files

SOLE writer owns CraftArmy/Dashboard.lua (only this staged integration/build; prepareContinuity,
validateContinuity, handoff/provenance/identity and R04 demoteVisible bodies byte-frozen;
Retain/StopBuild/DropCompleted permit only private ready-record cleanup additions, and
StartBuild only its O(1) publication adoption), CraftArmy/ViewModel.lua (only build-job evidence,
V.Row/Build/estimate math/sort rules byte-frozen), new tests/scroll_performance.lua,
tests/refresh_continuity.lua (ONLY TWO marker literals), README current/stage/build/dev,
docs/dashboard/README prefix beforeP04, TASKS U16a execution/status/report only.
Primary owns PLAN/AGENTS/contracts/investigation/evidence/artifacts/review. All other paths
frozen, including Storage/Core/Collectors/Data/Knowledge/Commands/Details/SelfTests/other
additive runners/tools/TOC/assets/older task histories. No children/parallel writers.

## Tests

Baseline existing commands exclude the new runner; final installed-runtime commands:

```sh
lua5.1 tests/scroll_performance.lua
lua5.1 tests/cooking_enchant.lua
lua5.1 tests/fontstring_continuity.lua
lua5.1 tests/collection_continuity.lua
lua5.1 tests/refresh_continuity.lua
lua5.1 tests/profession_completion.lua
lua5.1 tests/gathering_activation.lua
lua5.1 tests/profession_expansion.lua
lua5.1 tests/dashboard.lua
lua5.1 tests/run.lua
python3 tools/check_dashboard.py
python3 tools/check_diagnostics.py
git diff --check
```

No skipped/reduced workloads, runner limits or external runtime installation. Structural
checks are not Lua/native evidence. No full in-client suite timing chase.

## Out of scope

No refresh/handoff audit changes, storage schema/API/token policy, source certificate/graph
integrity redesign, model/estimate math, collection/event/timer schedule, filter/sort policy,
font/layout/differential-property redesign in this stage, guessed applicability/stats,
prediction saving/sort/attention, purchases/gear changes/dumps/repeated accepted checks,
installation/WoW copy, Git mutation, releases/deployment or guides. Fishing stays pending.
Full native87/149 INCOMPLETE/all-rank UNVERIFIED/estimate accuracy unverified unchanged.

## Report back

agent-handoff envelope; TASKS U16a piece/run state at every stop, completed/blocker/remaining/
exact resume, full command/result chronology, operation counts/unchanged safety/clock/native
boundaries, exact scope/hash/protected/reversal proofs and declared residual costs. Local
completion is not independent review, primary/native acceptance or publication. No artifact
writes by agents; primary persists independent findings before acceptance or a new writer.
