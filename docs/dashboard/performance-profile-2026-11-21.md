# Dashboard performance — phase profiles and read-mostly proposal

## Outcome

**PRIMARY investigation COMPLETE2026-11-21; no production implementation.** User reports
regular CraftArmy scrolling70→20FPS versus barely evident WeeklyKnowledge loss, and now
explicitly prioritizes responsiveness over100%display validation/freshness. Repeated low-impact
checks may be simplified/removed; reusable expansions/preparation preferred. Saved-data/write
safety and honest observed/unknown/estimated semantics remain distinct from display perfection.

Measured local Lua has two dominant opportunities: **repeated expansion/auditing** on view
build/refresh/timer, and **nested validation around individual widget calls** during movement.
Caching only Storage.Check or further optimizing estimate maths will not address the whole cost.

## Method and limitations

- Actual unchanged CraftArmy modules and current u16c.1 renderer; private48/96character rich
  schema2 fixtures repeat the existing eight native-derived profession packs, shared catalogues.
- Reproducible ignored scripts/results: `artifacts/performance-2026-11-21/`:
  `profile.lua`, `paired.lua`, `results-run1.json` through `results-run4.json`, `summary.json`,
  `paired-results.json`, progress logs and `after-profile-proof.json`.
- Final broad pass:354samples, usually5trials/case,3build-phase trials, separate single-trial
  GC-stopped allocation cases; four targeted inclusive/exclusive attribution profiles. Final
  timer confirmation:28alternating baseline/cache measurements (7pairs at each size).
- Bare CPU medians below use os.clock and NOattribution wrappers. Control/cache installation
  and cache priming happen OUTSIDE measurement. Instrumented profiles are separate, overhead-
  inflated attribution/count evidence; never sum nested inclusive times or compare directly
  with bare medians. Build phases/individual units also sampled separately.
- UI fixtures retain required geometry/callback semantics but have test call-history/assertion
  instrumentation removed. UI methods still run as Lua models: **NOTWoW native widget/GPU/
  font/texture/render timings, not actual SavedVariables disk/parsing time, not an FPS prediction**.
  Absolute times vary between trials/process runs. Comparative controls use unchanged input.
- Guard-off/optimistic caches are ISOLATEDmemory controls, not safe production patches or claims
  of handling arbitrary corruption/reentry. Only reusable setter controls additionally compare
  strict captured same-clock complete row surfaces against baseline; not client API certification.
- All178project-path bytes remained exact throughout profiling; all5reviewed U16c delivery hashes,
  original preimages, HEAD06ee43e/index unchanged. Both saved-root graphs unchanged. Only ignored
  investigation scripts/results created; no full correctness-suite/native retest or Git mutation.

## Baseline phase costs

Final broad-pass medians; milliseconds of LOCALCPU, not elapsed opening time or per-frame caps.
Rows in this table overlap/nest and **must not be added together**.

| Operation |48rows ms|96rows ms| Meaning |
| --- | ---: | ---: | --- |
| Startup Storage.NewOpenJob |102.3|216.9| Validate/copy/index already-loaded schema2 storage |
| Full selected reads of12records |28.3|32.5| Includes catalogue audits and expanded generations |
| Iterate/expand all records |144.3|296.1| No ViewModel row/tooltip preparation |
| Prepare all rows from already-expanded data |15.6|29.3| Cells/gear/warnings/tooltips/sort values |
| Complete ViewModel build job |174.6|330.2| Expansion+row prep+filter+sort+freshness |
| Build job with ZEROmatching rows |153.0|324.3| Expansion/prep still precede filtering |
| Create first UI |4.7|7.3| Lua/mock construction only; native cost unknown |
| First open after creation |225.7|399.9| Start/build/publication/visible Lua paint |
| Direct ready Render |65.8|81.4| Full visible validation+layout+paint |
| Refresh synchronous entry only |69.8|84.4| BEFOREincremental driver is drained |
| Full Refresh, including build |319.2|524.7| Synchronous entry+incremental build+publication |
| Close/reopen unchanged view |285.7|473.6| Rebuilds unchanged data rather than reusing final view |
|300idle frame callbacks |12.3|17.4| Timer eligibility checks, timer not due |
| Five consecutive uncached3-row moves |45.2|47.4|15entering row paints; no source expansion |
| Ten cached reverse/forward moves |17.9|19.4| No entering-row paint |
| Five wheel notches coalesced into1movement |30.6|35.7| Up to12entering rows in one synchronous transaction |
|30second Concentration tick |38.0|39.1| Full12record reads to update small visible cells |

Build-phase rows accounted for171.7/327.6ms median; merge sort only0.109/0.210ms. Optimizing
sorting first is not justified. Individual build units reached approximately4–10ms in these
runs despite the2ms BETWEEN-unit budget; merely scheduling the same units incrementally
cannot guarantee low frame latency. Full visible publication and refresh entry also sit outside
that incremental budget.

## Controlled opportunities

### 1. Stop validating every widget property as a data transaction — highest scroll priority

For five uncached3-row moves, the targeted count profile observed:

-15row paints,2713private nativeCall invocations.
-5856nativeGuard/root Check/context validations.
-17592nativeOwned checks AND17592flat options comparisons.
-Only15Concentration estimates; estimate maths is not the comparable workload.

| Uncached5moves |48rows ms|96rows ms|
| --- | ---: | ---: |
| Current |45.2|47.4|
| Cache only root Check |34.6|35.4|
| Bypass repeated nativeGuard (unsafe upper-bound control) |11.2|13.8|
| Retain identical successful physical setter tuples across new row bindings |27.8|32.5|
| Setter reuse + guard-off upper bound |9.1|12.1|
| Disable Concentration estimates only |42.9|45.7|

Guard-off alone saves roughly71–75%of this LOCALCPU; combined control roughly74–80%.
These are opportunity bounds, NOTpromised implementation/native gains. Root Check cache alone
saves around23–25%and leaves most other repeated ownership/options/context work.

**Recommendation:** a display transaction captures one prepared-view identity/options revision
and validates source/version at meaningful entry/publication boundaries. Read-only individual
font/colour/text/visibility setters should not recursively revalidate storage and options.
Stop trying to prove every arbitrary callback/raw nested mutation cannot affect passive display.
Keep current-view ownership for actual user interaction and cheap generation checks; validate
destructive operations against current storage at action/confirmation time, not every paint.
This intentionally changes the old U16 safety/per-widget fault contract under the new preference.

### 2. Cache expanded observations/catalogue definitions instead of reconstructing unchanged data

| Same-input full ViewModel build |48rows ms|96rows ms|
| --- | ---: | ---: |
| Current |174.6|330.2|
| Reuse pre-expanded iterator records |15.8|28.2|
| Also reuse prepared row objects |1.46|4.60|

The first cache removes roughly91%of local build CPU; prepared-row reuse removes most remaining
preparation. Priming/memory/invalidation costs are deliberately excluded from these hot-cache
controls; cost shifts to first load or real observation change, rather than disappearing.

A48row Refresh profile expands72generations (48account build +12continuity reads +12publication
reads), expands288trees, runs360record/catalogue audits,3440Copy calls and31052recursive canonical
calls. The unchanged shared catalogue definitions are repeatedly traversed/copied/canonicalized.
Instrumentation changes timings, not this basic duplication.

**Recommendation:** immutable/read-only runtime caches keyed by source session, character/
profession generation/token and catalogue identity. Validate new/imported/catalogue data when
it arrives, cache expansion, invalidate affected profession entries on actual collection/
lifecycle changes. Presentation should not discover arbitrary external SavedVariables edits
on every draw. Refresh/view filtering should consume prepared data, not recreate all of it.

### 3. Reuse complete views on reopening; separate source refresh from presentation changes

Unchanged close/reopen spends286/474ms local CPU. Full Refresh319/525ms; optimistic expanded+
prepared+selected caches lower the latter to69/79ms, STILL leaving synchronous UI/guard work.
These gains overlap the preceding controls and must not be added as separate percentages.

**Recommendation:** showing an unchanged dashboard reuses the completed view and widget state.
Filter/sort create a lightweight selection/order over cached row references. Qualify simple
character/profession filters before expensive first-time preparation where possible; observed-
value attention predicates use cached summaries. Coalesce actual observation changes and update
only affected rows. Do not use whole-account StartBuild as the default for every UI action.

### 4. Update Concentration from cached scalars, not full Knowledge/gear expansion

The alternating paired timer confirmation (with copy/read counters) found:

| Timer median |48rows ms|96rows ms| Copies | Full reads |
| --- | ---: | ---: | ---: | ---: |
| Current |34.75|48.92|531|12|
| Cache selected expanded records |6.35|6.99|0|0|

Uncached ranges28–45/36–58ms; cached3–10/6–12ms. Paired medians confirm a strong gain despite
absolute timing variability in broad sequential runs (some cached timer trials slower).

**Recommendation:** keep observed quantity/cap/rate/timestamp and generation in the prepared
projection. One shared clock updates visible estimates at the chosen cadence. New observations
invalidate only their scalar projection. No full tree/catalogue audit just to calculate a bar.
Preserve observed-only sorting/warnings and distinguish predictions; accept bounded display
staleness instead of re-reading the full record as proof each tick.

### 5. Prepare display constants once; skip unchanged physical properties across bindings

The scoped retained-setter control skipped1452of2209eligible content setter attempts (65.7%)
over15new row bindings while preserving strict captured row surface. It does not optimize
anchors/getters and does not account for native API cost. Fonts/default colours, bar style,
icon-container dimensions and tree-count-specific layouts need not reset for every profession.
Prepare labels/ratios/colours/icon states on source change; entering rows should mostly assign
changed values/row references, not derive styles and rebuild every property state.

**Caution:** cached warm moves already do no content painting. A blanket wrapper/cache still
adds lookup/function overhead there; warm retained-setter variants offered no consistent gain
and sometimes regressed. Keep warm movement fast; add reuse only where actual content changes.
Retaining every account row frame, as inspected WeeklyKnowledge does, remains a separate
memory/native-widget tradeoff—not necessary to claim first-stage gains above or automatically
selected here. Native widget memory/performance is unmeasured.

### 6. Defer diagnostic tooltip preparation

With already-expanded data, replacing only treeDetail/treeSummary preparation with lazy empty
placeholders lowered48row preparation15.6→7.9ms and96row29.3→13.6ms. This is about half of ROW
preparation, not half of the original full build. Other gear/summary tooltip work remains.
Prepare normal concise visible text eagerly; detailed Knowledge/Shift diagnostics on first
hover, cached for that observation/generation. No eager detailed strings for filtered-out rows.

### 7. Reduce allocation churn rather than forcing garbage collection

GC-stopped controls (Lua/mock heap growth, NOTnative allocation totals):

- Five uncached moves allocate about5.63MiB, retaining only~219KiBafter full collection.
- Repeated-guard bypass lowers growth to~0.98MiB; setters+guard control to~0.88MiB.
- Ten cached moves still allocate~1.47MiB despite no row maths/painting.
- Full48/96row Refresh creates~36.8/57.2MiB transient Lua heap, retaining~1.5/2.9MiB.

Repeated closure/table construction in guards, option snapshots, setter tuples and deep
copies is a better target than GC tuning. Reuse bounded scratch structures/flat revision
state and cached projections; do not add manual collectgarbage calls to scrolling. Actual
client GC contribution remains unmeasured; UI mocks themselves also allocate some structures.

## Recommended next architecture / priority

**Read-mostly dashboard, source-driven invalidation:**

```text
startup / successful collection / lifecycle change
  → validate affected source once
  → cache expanded record and stable catalogue
  → prepare/cached visible values + display constants
  → invalidate only affected row/view projections

open / filter / sort
  → use cached rows (cheap reference selection/order)

scroll
  → cheap view-generation qualification
  → move existing content / apply changed entering-row properties
  → no catalogue expansion, repeated storage/options proofs or full row reconstruction

estimate tick
  → one clock + cached scalar maths for visible rows
```

Implementation order: (1)coarse display validation +cold setter/static state reduction for
the immediate FPS issue; (2)expansion/prepared-row/view reuse and scalar timer to remove
reopen/refresh/timer hitches; (3)lazy tooltips/remaining allocation work. Keep persistence/import/
new observation validation and destructive scope confirmation strict. Unknown is not zero,
old observations are not fresh, predictions never change stored values/sort/attention.

This proposal deliberately retires the previous insistence on per-property source validation,
exhaustive arbitrary paint-time corruption detection and every hypothetical native-wrapper
continuation being a normal performance requirement. Exact cache ownership/invalidation,
memory bounds and OLDtest-adaptation manifest still need an executable contract before a
writer. Do not let implementation choose those semantics implicitly or weaken write safety.
No new runtime implementation, install, native diagnostic request or Git authority inferred.

## Investigation chronology

The first runner assembly stopped on a missing newline between extracted fixture definitions;
artifact-only correction. An initial unlogged Lua5.1 process terminated with SIGSEGV (cause/
stage unknown); not reproduced as an addon/client failure or used as evidence. Subsequent
completed runs recorded278/308/354/354samples with progress and preservation checks.
Run1included control-install overhead; later runs exclude installation/priming. Run3warm setter
control inadvertently measured an epoch-dirty exited row after priming Render; run4rewarmed
outside measurement. Final conclusions use revised bare medians/counts plus alternating timer
confirmation, not those superseded measurements. All script revisions stayed in ignored
artifacts. No production/test source fix, guard removal or cache deployment performed.
