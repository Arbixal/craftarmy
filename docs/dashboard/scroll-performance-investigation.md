# U16 — Scrolling performance investigation and proposed separation

## Status — 2026-11-20

**PRIMARY read-only investigation complete; design proposal, not an executable writer queue.**
User reports that scrolling CraftArmy visibly pauses patrolling NPCs and other world
animations, unlike a comparable WeeklyKnowledge list. User asks that rendering display
prepared values rather than perform processing/calculations. This is a new performance
report; earlier U14 focused native acceptance remains historical, not evidence against it.
The same message's “Confirmed” accepts P04's Cooking-only warning/filter. Fishing remains
pending; accepted R04 refresh continuity must not regress. No repeated accepted checks.

No production/test source edits, installation, WoW copy, Git mutation, guide work, new
native diagnostic request or performance fix delivered during this investigation.

## Reproducible local evidence

Ignored primary-owned packet: `artifacts/scroll-investigation/`:

- `before-files.json`: SHA256 of all168 project paths before investigation/docs updates.
- `git-before.json`: HEAD and index identity.
- `profile.lua`, `profile.log`, `profile-result.json`: reproducible production-callback
  profile, exact script/log hashes and terminal command result.
- `control.lua`, `control.log`, `control-result.json`: stable-fixture storage-read control.

Run from repository root with the already-installed Lua5.1:

```sh
lua5.1 artifacts/scroll-investigation/profile.lua
lua5.1 artifacts/scroll-investigation/control.lua
```

These are **synthetic host CPU/operation measurements, not native WoW timings**. Native
frame layout, font/texture work, GPU costs, event ordering and other addons are not modelled.
The existing widget mocks perform assertions and retain call records. Instrumented wrappers
add overhead; nested timings overlap and must not be summed or subtracted as a partition.
One run is not a statistically stable latency distribution or an acceptable CI time limit.

### Fixture and protections

Use only the helper prefix of `tests/refresh_continuity.lua`, not its cases. Temporarily
observe `C.Apply` while executing the retained K09 combined-eight knowledge-rich fixture
once; restore that observer on either success/failure. This yields eight full observation
packs without running or modifying the full suite. Populate private schema2 handles with
48/96 records, complete the actual Dashboard incremental build, and use its12 reused rows.
Private collector acquisition methods throw if called. No real SavedVariables are loaded.

Measure real production wheel, slider/frame and estimate/frame callbacks separately.
Profile `S.Active`, `S.Check`, `S.Token`, `C.Copy`, progress/estimate/palette helpers,
Layout/Render/clock and all methods of the private widget metatable. Restore wrappers.
Compare complete saved-root/freshness/row graphs (identity, edges, metatables) and every row's
active token after each operation. All fixtures/proofs pass. All168 project paths were
unchanged after each command; instrumentation is private and does not persist into runtime.

### Results

Uninstrumented callback CPU in the saved run (ms):

| Work | 48 records | 96 records |
| --- | ---: | ---: |
| Five changed wheel events / five paints | 258.066 | 254.051 |
| 100 slider events + one frame / one paint | 49.597 | 51.589 |
| One30-second estimate callback / one paint | 44.548 | 51.328 |
| 100 unchanged ScrollTo calls / zero paints | 5.038 | 6.019 |

The same visible workload has identical operation counts with48/96 total rows. This
does not establish performance at every account size or with every native data shape.
Drag already coalesces to one paint; unchanged offsets already avoid painting.

Instrumented48-record/five-wheel run:

| Operation | Calls | Inclusive CPU ms |
| --- | ---: | ---: |
| Render | 5 | 311.569 |
| S.Active | 60 | 166.991 |
| S.Check | 41522 | 92.444 |
| S.Token | 120 | 0.183 |
| C.Copy | 2672 | 102.115 |
| ConcentrationEstimate | 60 | 0.155 |
| SkillProgress | 60 | 0.113 |
| ConcentrationProgress | 60 | 0.109 |
| TreeRGB | 240 | 0.192 |
| Layout | 5 | 0.491 |
| Private mock-widget dispatch | 10223 | 8.920 |

The Copy time substantially overlaps Active; Render includes all of them. Geometry
queries/sets=1259; SetFont=180. Native geometry/font costs cannot be inferred from cheap
mock calls. Class-color API work is not measured: this fixture has no native class-color API.

An earlier unsaved one-off probe reported309.476ms total /184.802ms Active, with the same
60Active/41522Check/120Token/2672Copy/60Estimate counts. It is historical conversation
evidence only; do not present it as a saved command log or a separate native measurement.

### Controlled storage-read experiment

Preload each private fixture record before measuring. In the experimental run only,
substitute a lookup for S.Active with source identity assertions; restore it afterward.
There are deliberately no source changes or reentrant callbacks in this control.

| Instrumented five-wheel run | CPU ms | Check calls | Copy calls |
| --- | ---: | ---: | ---: |
| Actual storage reads | 312.898 | 41522 | 2672 |
| Private cached records | 136.342 | 41522 | 10 |

This isolates a large avoidable cost **in this fixture** and shows that eliminating the
storage expansion alone leaves substantial duplicate guard/dispatch work. It is **not**
a safe production cache implementation, a source-drift test, a native speedup claim or
permission to substitute cached records for required validation.

## Concrete paths

- `Dashboard:ScrollTo` calls Render synchronously for changed offsets; wheel uses it.
- Render's candidate-cache loop (`Dashboard.lua:1406–1419` at P04) invokes S.Active
  once per visible row **after** widget painting, even when source/model data is unchanged.
- `Storage.selected` audits/copies the selected record and relevant catalogues, validates
  catalogue content and reconstructs/copies an expanded generation. S.Active is not a
  scalar active-generation lookup; knowledge-rich data makes this significant.
- Render `draw()` calls `guard()` before/after every native method. The guard independently
  calls validSource and matches; matches calls validSource again. This repeatedly executes
  S.Check. In ready schema2, S.Check validates root/header/directory ownership, not the full
  account graph, but tens of thousands of duplicate calls still have measurable cost.
- Layout, font setup, labels, progress values/colours, knowledge geometry/palette and
  Concentration estimates are recalculated/reapplied on otherwise data-unchanged paints.
- `V.NewBuildJob` already gets a validated expanded `item.g` and detached row during
  frame-stepped preparation. Re-reading it in every paint is unnecessary duplication in
  principle; exact safe metadata handoff must be specified before changing the runtime.

This identifies actual synchronous cost, **not proof of the sole native stall cause**.

## Proposed U16 design for approval

1. **Prepare once, paint many.** Extend frame-stepped preparation to produce detached
   display packets: final labels, ratios, colours, icon/quality/enchant states, Knowledge
   geometry and compact active-generation/Concentration provenance. Carry provenance from
   the already-validated iterator result rather than expanding storage during painting.
   Do not keep whole generation/catalogue copies merely for display, save packets, or
   modify the existing row/sort/attention/observation data with predictions.
2. **Incremental dynamic preparation.** Concentration packets use the same mathematical
   model and a shared validated clock. Prepare on a new view/observation and at the existing
   30-second cadence in bounded, cancellable frame work; reuse prepared values on scrolling.
   No full-account loop, synchronous job drain or catch-up burst in the wheel callback,
   Render, the function immediately preceding it, or publication. A changed epoch may be
   published only coherently under its source/options/ownership context; unchanged ordinary
   pending refresh keeps the accepted frozen decorations. A new observation must never
   acquire old cyan gain. Invalid clock/rates still suppress predictions independently of dot.
3. **Keep safety, remove duplicated work.** Use an explicit private paint owner/ticket,
   consolidate identical context checks, and retain lightweight boundary checks around
   callback-capable/native calls. Reentry, source detach/swap, collector/freshness/revision/
   token changes, options/GUID changes, failures, combat/hide and supersession must revoke
   the appropriate cache/paint. No blanket guard removal, trusting a handle alone, or
   moving full validation to a synchronous pre-Render loop. Bound continuity work by the
   visible12, never the full account. Full storage/model validation stays in preparation.
4. **Avoid redundant native work.** Fixed fonts/anchors belong in initialization. Layout
   changes on actual geometry/row-count changes, not each offset. Apply changed display
   properties only where safe; never use a global cross-owner “same value” shortcut that
   can suppress restoration after failed/retained/reentrant paint. Native text-width
   measurement needed for the current-player dot remains bounded and ownership-checked;
   use native-compatible blank FontStrings (R04 successful nil means blank).
5. **Reject regressions, then test ordinary scrolling.** Add operation-count tests covering
   actual wheel/drag callbacks, prepared publication, timer coincidence and pending views.
   Reject storage expansion/audits, deep copies, model builds/estimation or account scans
   in paint; bound preparation per frame and native calls/source checks independently of
   account size. Compare prepared visuals/labels and safety against current behavior,
   including Cooking/Fishing, normal/Shift hovers, selection/filter/sort, continuity,
   invalid data and native API nil/error semantics. Retain all existing suites/workloads;
   old harness assumptions about clock/helper call locations need explicit, recoverable
   review, not wholesale replacements. Synthetic timings are supporting evidence, not
   flaky pass/fail limits. Independent static review and separately attributed primary
   execution precede only focused ordinary-scroll native feedback.

### Contract details still to settle before a writer

- Exact ownership/location of prepared packets and provenance handoff; avoid runtime
  metadata leaking into SavedVariables or prediction changes to model rows.
- Source/active-token certificate validation, including rejection of malformed/unregistered
  storage and direct source drift. A raw mutable saved-root record is **not** certified
  merely because its token is unchanged. Document the supported invariants and retain
  explicit corruption/reentry rejection tests rather than silently weakening a guard.
- Numerical per-frame preparation and per-paint guard/native-call bounds, packet invalidation,
  and shared clock epoch/publishing rules. Scroll reuse means it no longer recomputes an
  estimate on every wheel notch; this display-cadence consequence must be explicit.
- Exact permitted old-test adaptations, file ownership, fresh snapshot, full serial queue,
  build marker and validation commands. No writer is READY until this is complete.

The requested product direction is clear. The proposed refactor is broader than a one-line
cache patch; obtain focused approval, complete these mechanics and then use one synchronous
implementer, independent review and primary acceptance. No installation/Git/release authority.

## 2026-11-20 — Refactor approved, existing-work checkpoint required first

User approves this refactor and explicitly requires existing work committed and pushed
to origin first. The checkpoint covers existing reviewed source/tests/docs and this
investigation/approval, not performance implementation. TASKS U16 records the scoped normal
main→origin/main authorization and prerequisite verification. No source writer until that
checkpoint is remotely verified and remaining implementation mechanics are fully specified.
No force push, release, install or subsequent refactor publication authorization inferred.

## 2026-11-20 — Approved staged U16a delivery

User explicitly accepts optimizing ordinary scrolling first with refresh validation unchanged.
[U16a contract](scroll-u16-contract.md), [independent review](scroll-u16a-review.md) and TASKS
record the staged implementation/local acceptance and exact correction/validation chronology.
No complete processing-free-render claim: cheap progress/estimate maths/native layout/fonts
and direct/timer full reads remain. Full refresh/handoff audits and accepted R04 behavior
are preserved. All old functional tests remain; only two expected loaded-build literals move.

PRIMARY reran the original saved benchmark byte-unchanged on same-host baseline/current
private subprocesses. Baseline loads Dashboard/ViewModel from approved immutable preimages,
without on-disk source swaps. Uninstrumented five-wheel48record CPU244.488→70.726ms,
96record247.472→72.593ms; drag100+frame48record47.793→18.767ms,96record50.331→21.332ms.
One-run synthetic CPU/mocks only, not native latency or a stable statistical distribution.
Timer-only remains the old path and varies across runs; no changed timer mechanism inferred.
Full saved-root/fresh/row/token proofs pass. Detailed logs/protocol/hashes live under ignored
`artifacts/u16a-comparison/primary-profile-*`; original investigation logs remain unchanged.

Ready wheel5 now has0Active/0Read/20721Checks/10smalloptions copies/0heavycopies, versus
60Active/60Read/41522Checks/2672copies. Widget/clock/estimate work remains identical by design.
All13PRIMARY serial commands PASS plus independent full STATIC PASS/no findings (independent
execution/comparison remains NOT RUN after denial). Next only focused ordinary wheel/drag
smoothness feedback, no new diagnostics or accepted refresh/profession retests. New delivery
local/uncommitted above already-pushedcfb72b5; no installation/copy/Git/release/guide authority.

## 2026-11-20 — U16a helps natively; repeated widget dispatch remains

User: “It is better, but still noticeable.” This is focused improvement, not completed
native smoothness acceptance. No marker/installation blame or repeated accepted checks.
PRIMARY private read-only census at48AND96rows found the same10223widget calls/fivewheel:

| Method | Calls | Same argument tuple since prior setter |
| --- | ---: | ---: |
| SetShown |2837 |2822 |
| SetText |1760 |1091 |
| SetTextColor |1080 |1080 |
| SetColorTexture |907 |904 |
| Show / Hide |300 /240 |300 /240 |
| SetFont |180 |180 |
| SetTexture / SetAtlas |180 /180 |180 /180 |
| SetBackdropBorderColor |180 |180 |

Total7707repeat-argument opportunities including smaller setter groups. Probe only observes;
it suppresses NO calls. Private/native mock methods and repeat argument equality do not
establish native API no-op safety or a timing distribution. All172project hashes and saved
root/fresh/row/token identities unchanged; wrappers restored. Repro/log/hash manifest at
ignored `artifacts/u16b-investigation/widget-profile*`. CPU includes added census wrappers,
not a baseline/current optimization comparison.

Next scoped follow-up: [U16b contract](scroll-u16b-contract.md). Owner-scoped successful
native setter reuse on ready scroll, with aliases/failures/lifecycle and opaque wrappers
handled conservatively; actual native boundaries and all refresh validation remain guarded.
No new code at this investigation stop; no native speedup result or further Git authority.

## 2026-11-20 — U16b redundant setter stage locally accepted

[Contract](scroll-u16b-contract.md), [full review/F1/F2 chronology](scroll-u16b-review.md) and
TASKS record the bounded owner-scoped ledger, conservative normal/wrapped fallbacks and
physical-continuation epoch protections. Full refresh/handoff validation and model math
unchanged. F1/F2 were corrected with rejecting regressions; full independent static re-review
PASS/no findings, independent commands/reproduction/comparison still NOT RUN after denial.
PRIMARY all14serial suites PASS, no old functional weakening.

Warm48/96actual unwrapped five-wheel calls10223→2685, checks20721→5645;0ActiveRead,10small
options copies/0heavy,5clocks/60estimates,12widgets. Normal/wrapped/direct/timer/refresh paths
retain full native behavior. Original same-host unwrapped fixture CPU48rows69.150→42.952ms,
96rows74.650→43.158ms; drag48rows17.051→11.668ms,96rows18.537→17.754ms. Single-run host/mocks,
not native latency or measured world-animation smoothness. Original TRACE wraps Render and
therefore bypasses elision; use the new runner's native-only instrumentation for optimized
operation counts. Protocol/logs/hashes saved in ignored U16b comparison packet.

U16b native outcome pending ordinary scrolling. U16a improvement was real user feedback,
but still noticeable pauses; do not call the overall goal complete. Cheap maths, geometry/
queries, timer/direct full reads and full prepared-display/wheel-coalescing work remain.
No more Git/install/dumps/screenshots/marker interviews/accepted retests or guide authority.

## 2026-11-20 — Public WeeklyKnowledge scrolling comparison

U16b user feedback: “a lot better, but I can still notice it.” Focused native improvement,
NOT completed smooth-scrolling acceptance. User asks whether progress bars/icons versus
text explain the difference. No repeat version check, installation blame or native dump.

PRIMARY read-only public-source inspection (upstream code NOT executed/imported):

- [WeeklyKnowledge .pkgmeta](https://github.com/DennisRas/WeeklyKnowledge/blob/78fc9d138a02bd72daf7a47b5a9ea2c173967bae/.pkgmeta)
  pins LiqUIv1.3.4. [Main/Module.lua](https://github.com/DennisRas/WeeklyKnowledge/blob/78fc9d138a02bd72daf7a47b5a9ea2c173967bae/Modules/Main/Module.lua)
  builds rows/sets columns/data as a separate Render operation.
- [LiqUI Table.lua](https://github.com/DennisRas/LiqUI/blob/7a0dd4a722cd3974fe12bba8fc75c692c0f7506b/Elements/Table.lua)
  creates/retains per-data-row frames under scrollArea.content during table Render. It does
  NOT use CraftArmy's fixed12-widget rebind-on-every-wheel design; do NOT call this inspected
  implementation a virtualized list. It trades more retained widgets for cheap movement.
- [LiqUI Utils.lua](https://github.com/DennisRas/LiqUI/blob/7a0dd4a722cd3974fe12bba8fc75c692c0f7506b/Utils.lua)
  CreateScrollArea uses Blizzard WowScrollBox/CreateScrollBoxLinearView/ScrollUtil. Its
  BindScrollBoxMouseWheel calls ScrollIncrease(1)/ScrollDecrease(1), not table Render.
  Table layout/render hooks are data/sort/column/size paths, not that wheel binding.
- CraftArmy's current viewport OnMouseWheel calls ScrollTo; changed offsets still synchronously
  dispatch the full Dashboard Render loop over12visible rows, layout/geometry and display
  calculations, albeit with U16a no expanded reads and U16b fewer actual setters. Setter
  caching reduces actual native work but still walks/reformats/compares desired cell state.
  Drag is frame-coalesced; wheel remains immediate and can dispatch multiple paints per frame.

Bars/icons add native/widget complexity and amplify a repaint's work; no bars-disabled
native A/B or GPU profiling has established their precise share. They are not inherently
incompatible with smooth scrolling. The verified difference is **movement of retained content
versus doing a dashboard paint for movement**. WoW addon Lua/UI work shares the client main
thread, so synchronous excess can delay world animation even if the table looks simple.

Recommended next direction: native viewport scrolling over prepared content, or properly
recycled/virtualized rows that only bind/update entering or changed data, rather than more
micro-optimizing the whole Render per wheel. Preserve the visual bars/icons, source safety
and accepted continuity; do not blindly copy all-row allocation into an uncapped account
dashboard. Exact native API behavior, memory/row-pool ownership, stale/failure/hover/scroll
semantics and task/test scope still need a settled contract before implementation.

This is a static architectural comparison, NOT a native trace or proof of the sole remaining
stall cause. Upstream pin is not assumed to be the user's installed WeeklyKnowledge build.
No runtime/test changes, third-party library/vendor import, Git mutation/install/guide work
or new native diagnostic request performed/authorized by this comparison.

## 2026-11-21 — U16c FPS feedback and read-only process trace

User reports constant regular CraftArmy scrolling roughly70FPS→20FPS, whereas equivalent
WeeklyKnowledge scrolling barely drops FPS. U16c local correctness/static acceptance remains;
native smoothness objective NOTmet. FPS feedback is user-observed, not a measured Lua timing
breakdown or proof of current runtime path/event ordering. User requests explanation, not
another implementation. No source/test edits, writer or additional native asks.

PRIMARY read-only current source trace:

1. WoW loads SavedVariables before ordinary dashboard opening. Commands Login/StartStorage
   creates collector/dashboard controllers and starts Storage.NewOpenJob; schema2 storage
   validation/copy/catalogue indexing/ownership setup is incremental across frames. This is
   distinct from opening the visible dashboard and from fresh profession collection.
2. First Dashboard.Create constructs UI synchronously, including16rich native row widgets
   (legacy12), cell labels/bars/textures/handlers and menus. Later opens reuse these widgets.
3. Show/Refresh→StartBuild normally starts a NEWpresentation build even with existing rows.
   Matching already-running requests coalesce. Prior visible paint can remain while pending;
   prepareContinuity performs full selected-record/catalogue audits for eligible visible rows.
   This synchronous pre-build safety work is NOT included in the incremental unit budget.
4. ViewModel.NewBuildJob copies/verifies freshness, Storage.NewIterator traverses selected
   active OR archive generations account-wide, validates/copies record/catalogue dependencies
   and expands compact saved values. V.Row produces cells, gear states, warnings, tree ratios,
   sort keys AND eager detailed/summary tooltip strings; it is called BEFORE include filters.
   Filtered-out rows therefore can still incur expansion/row-preparation work. Only included
   rows and compact scalar scroll evidence are retained for the completed view. Incremental
   merge sort then final freshness verification precede publication.
5. Storage.NewFrameBatch bounds work BETWEEN units (<=16units, observes2ms with a clock, or
   one clockless unit). It cannot interrupt a slow unit and does not budget Create, continuity
   preparation or final synchronous paint. All Lua still executes on the client UI thread.
6. Complete build atomically replaces prepared rows/context, clamps offset, reconciles selection,
   then Render→nativeReconcile performs layout/header/control work and nativeTransaction(full).
   Up to12visible records are fully audited/expanded again for paint eligibility; visible row
   contents are applied synchronously. Remaining model rows are prepared data, NOT prepainted
   widgets; the4extra native slots cache recently exited rows, not eagerly prepared future rows.
7. Wheel event→nativeMove computes3rows/notch, qualifies owner/source/options and queues latest
   input. Bursts accumulate and drag keeps latest; main OnUpdate/nativeTick commits at most one
   movement per callback, independent of the build's2ms budget. There are still idle-frame source/
   owner/visibility/combat checks for timer eligibility, even without a due timer/movement.
8. Ready nativeTransaction scans16pool slots/<=12destinations, validates tokens/identity, preserves
   overlaps and valid cached content, recycles entering rows, hides old hover, paints only new/
   dirty rows, reanchors bounded canvas as necessary, updates12backgrounds/visibility, invokes
   UpdateScrollChildRect/SetVerticalScroll, reads back child/parent/offset/range, rechecks tokens,
   updates slider/range and seals roster/lastPaint. It does NOT call full Dashboard.Render,
   Storage.Active/Read, builders/account iterator/sort/acquisition or disk reads in ordinary
   ready native movement. A runtime capability fallback has heavier legacy behavior; no evidence
   here establishes that fallback is or is not active in the user's reported client sequence.
9. nativePaint still derives display state from detached rows for each newly bound row and
   sets many14cell/3gear/8tree properties, including fonts/icons/bar geometry/text/colours and
   estimate maths using a shared clock. nativeCall surrounds actual effects/queries with
   nativeGuard before+after; nativeOwned/flatEqual/matches/revision checks repeat inside those
   guards. Storage.Check on a ready schema2 handle checks root header/reference ownership,
   NOTthe whole account or selected-tree expansion. Cheap individual checks nevertheless repeat
   heavily. Fresh private tables/display tuples/candidates are also allocated per transaction/
   new binding; garbage-collection contribution is possible, not profiled natively.
10. Existing30second estimate due updates visible concentration cells using one sampled clock
    and full selected-source reads/audits (12Active/12internalRead/531copies in fixture). It can
    coincide with scrolling; collector-driven refresh can also rebuild independently. Neither
    is a whole-account rebuild caused by every wheel event, nor established as the sustained
    FPS cause. Failure migration/full physical repair is exceptional work, not the ordinary path.

Existing PRIMARY synthetic counts, SAME48/96accounts, including request/coalescing work:

| Three-row movement | Widget calls | Root Check | Token | New bindings | Full record reads |
| --- | ---: | ---: | ---: | ---: | ---: |
| Entering3uncached rows |523|1135|24|3|0|
| Cached reverse/forward |40|163|24|0|0|

Warm cached turnaround is not representative of scrolling continuously into new rows. Native
clipping/movement now exists, but movement is still interleaved with synchronous entering-row
binding, extensive UI calls, repeated guards and small allocations. The pinned WeeklyKnowledge/
LiqUI comparison builds/retains rows separately; its ordinary wheel path moves existing content
rather than doing this rich entering-row rebind. That trades retained widget memory for cheaper
scroll work, not proof bars/icons must go or that all-frame allocation is CraftArmy's next design.

Confirmed repeated work is code/count evidence; exact native cost ranking (Lua checks vs native
setters/layout vs allocation/GC vs another active path/event) remains UNMEASURED. No quantitative
FPS→addon milliseconds attribution, native installation blame, fullsuite rerun or speculative
patch authorized by this explanation. Current source markers below are explanatory references,
not another user marker/version interview.

- Commands.Login/StartStorage: CraftArmy/Commands.lua.
- Startup/selected reads/iterator/batching: CraftArmy/Storage.lua NewOpenJob, selected/Read,
  NewIterator, NewFrameBatch.
- Expansion→row/tooltip/filter/sort: CraftArmy/ViewModel.lua Row/NewBuildJob.
- Dashboard.Create/StartBuild/nativeReconcile/nativeTransaction/nativePaint/nativeCall/
  nativeGuard/nativeTick: CraftArmy/Dashboard.lua.
