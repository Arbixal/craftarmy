# U18 — current-path fallback reproduction and scrolling investigation

## Status, scope and evidence attribution

**WRITER investigation complete, revision 1, 2026-11-23. Not independent verification,
primary acceptance, a production fix or native smoothness acceptance.** No addon, old
test, tool, configuration, PLAN, README or prior evidence was edited. The actual dirty/new
working tree—not HEAD—was the source under investigation. This report is a proposal input;
architecture and a subsequent executable source contract remain with the primary.

- Authoritative user/screenshot transcription: [native feedback](native-feedback-2026-11-23.md).
  The original screenshot is not a local file. No new client testing, installation, capture,
  game-data/private SavedVariables read, network operation or Git write was performed.
- PRIMARY prepared the 215-path nonsecret baseline and its preservation preflight.
  WRITER separately ran the preservation-only audit before and after this work.
- Baseline: `artifacts/performance-2026-11-23/manifest.json`, SHA256
  `fbae8fc0558b312a0c3352da65abe14fc8b7880ab3ffe76598a1b8fc837253f1`.
  It includes dirty/new paths, complete TASKS preimage, HEAD/index/staged-diff identity
  and normalized contract identity. HEAD alone does not identify the investigated source.
- Results and frozen-file hashes: `artifacts/performance-2026-11-23/writer/result-manifest.json`.
  The final preservation audit covers all 214 protected paths plus permitted TASKS execution
  edits, original path membership, primary scripts, HEAD, index and staged diff.
- Historical U17b independent executable verification remains **NOT RUN after denial**.
  These newly authorized writer research runs are not a retry or substitute.

## Findings in brief

1. Healthy immediate/delayed callbacks, including layout-triggered range notifications,
   **did not reproduce** the screenshot signature. Both an explicitly injected real method
   throw and an injected stale synchronous range readback at rich publication **did**.
   Those are demonstrations of reachable behavior, not discovery of the real client trigger.
2. The same shared retained state explains restricted tooltips, missing dot and missing cyan
   estimates while observed bars remain. Synthetic revision/refresh restores these surfaces
   account-wide, **without re-enabling native scrolling**. Merely missing a method at initial
   setup selects healthy genuine legacy instead; it does not reproduce this retained signature.
3. Ready fallback and genuine legacy have identical measured operation counts and full surface
   snapshots after the same movements. They call Render on every wheel event; native coalesces
   five wheel events into one transaction, and avoids full Render on movements. Retained native
   and retained legacy movements are expensive too; they are not ready-native hot-cache work.
4. Avoid another model-cache layer as the presumed scroll fix. First settle how to handle
   startup capability/readback qualification and fallback recovery; then explicitly choose
   whether the smallest next source task targets legacy event coalescing/paint work or native
   cold binding/idle bookkeeping. No choice or production implementation was made here.

## Source trace and separately identified candidate checks

All references are to the baseline source and remain stable under this source-preserving task.

### Open, publication and retained gating

- `Dashboard.lua:942–969, 3019–3029`: Create probes capability, installs OnShow Refresh and
  OnHide cancellation/retention. Opening also explicitly Refreshes. Saved hovers do not have
  a product requirement to wait for a profession scan.
- `Dashboard.lua:2840–3017`: capture current GUID/options/context, bounded incremental cached
  build, version/source checks, then completed rows at 2957–2968. Publication sets
  retained=false/presentation=nil and calls Render while publishing=true, then clears publishing.
  Successful model publication alone does not prove the subsequent native physical transaction.
- `Storage.lua:860–965`, `ViewModel.lua:891–976`: detached display descriptors, owned expansion/
  preparation and bounded emission/sort. These are build phases, not wheel hot paths.
- `Dashboard.lua:248–249, 594–655`: the exact historical footer prefix and tooltip literal
  are shared UI state. Retain clears action scope; hovers are gated by retained/publishing
  and physical migration safety, not independently refreshed alt records.
- `Dashboard.lua:446–525, 1660–1691, 1743–1765`: historical demotion clears unqualified
  estimated/current decorations while preserving observed values. Qualified pending-refresh
  continuity is distinct; this investigation did not change that accepted behavior.
- `Commands.lua:432–437`: collector notification calls dashboard Refresh. The harness models
  a current-character-like notification by advancing collector revision/serial and Refreshing
  the same synthetic saved root. It does not emulate live collection or claim refreshed alts.

### Initial setup decline (not the same as runtime retirement)

`Dashboard.lua:1105–1137` probes these checks separately:

1. ScrollFrame creation succeeds; all six required methods are functions:
   SetScrollChild, GetScrollChild, SetVerticalScroll, GetVerticalScroll,
   GetVerticalScrollRange, UpdateScrollChildRect.
2. Canvas attachment GetScrollChild equals the exact canvas; canvas GetParent equals probe.
3. UpdateScrollChildRect/SetVerticalScroll(0) succeed; GetVerticalScroll returns exactly zero.
4. GetVerticalScrollRange is finite and exactly zero for equal initial heights.

A failed probe hides it and creates genuine legacy, with no native object to disable.
The inspected runtime snapshots distinguish this from `disabled=true` migration.

### Runtime callback/readback qualification

`Dashboard.lua:1382–1489, 2019–2087, 2199–2232, 2338–2375`:

1. **Owner/source checks:** build/render/hover/movement/roster generations, exact rows/context/
   DB/freshness/options/pool/canvas/viewport, storage revision, valid source and ready evidence.
   These normally reject unsafe data via a different retained message, not apiFailure retirement.
2. **Method identity:** all six captured ScrollFrame functions must remain identical at
   transaction entry and callback processing; each nativeCall to those methods repeats identity
   qualification. Inherited methods are not inherently rejected by normal Lua lookup.
3. **Every dispatched widget method:** must be a function; throwing calls become apiFailure
   after owner validation. This includes ordinary layout/paint methods, not just scrolling APIs.
4. **Payload validity:** offset or both range values must be finite. Plausible callback payload
   alone never certifies the viewport.
5. **Synchronous acknowledgement ownership:** active transaction or staging reconciliation
   accepts a layout acknowledgement only at its exact guarded nativeCall boundary, with matching
   operation when one exists. Intermediate geometry need not equal the eventual target here.
6. **Asynchronous acknowledgement:** requires an existing expected state, exact current vertical
   readback and exact current range readback. Stale but finite payloads can be accepted when
   current readbacks are correct; missing expected state or physical drift can retire capability.
7. **Fault propagation:** a capability failure during an active operation sets n.fault; the
   guarded nativeCall then raises apiFailure. A callback outside an operation can fallback directly.
8. **Mandatory final readbacks:** attached child identity, canvas parent identity, vertical offset
   exactly `(target-base)*28`, and finite range exactly `canvasHeight-visibleHeight`, immediately
   after UpdateScrollChildRect/SetVerticalScroll. A deferred/clamped/different readback is a
   candidate unsupported assumption, **not an evidenced client behavior**.
9. **Independent final data/visibility checks:** destination token/provenance/binding, source
   ownership and frame shown/noncombat must still qualify. Invalid clocks suppress prediction
   or reject repair; GetStringWidth failure has a bounded fallback, not unconditional retirement.

### Retirement, migration and recovery

- `Dashboard.lua:1498–1639`: apiFailure retires native for this UI instance (`disabled=true`),
  revokes continuity/ready paint, migrates pool rows, Retains with the screenshot's default
  **native viewport unavailable** message, then renders historical values.
- Migration separately checks noncombat, row-parent readback, viewport parent/shown readbacks
  and method success. Failed containment/migration keeps pending/dirty/unsafe state and a
  different **viewport unavailable; leave combat and Refresh to retry** message.
- `Dashboard.lua:1822–2006`: nativeRepair requires a completed, non-retained, non-building
  source. It audits/paints the legacy pool, verifies parents and shown state, and clears
  pending/physicalDirty/unsafe. It **does not clear disabled**. A bare idle callback while
  retained cannot manufacture the qualifying replacement publication.
- `Dashboard.lua:132–134, 915–939, 2377–2413, 2415–2441`: once disabled and physically repaired,
  dispatch goes to legacy; wheel goes through ScrollTo and Render. Native callbacks alone
  neither refresh historical records nor restore the native path.

These candidate checks share messages. Neither the screenshot nor these mocks identifies
which actual client method/readback failed, how frequently, or whether it caused all the
reported scrolling cost. No guard-off or modified production-body comparison was used.

## Reproduction methods and results

`writer/investigate.lua` loads unchanged Core, Storage, Data, Knowledge, Collectors,
KnowledgeCheck, Details, ViewModel and Dashboard. Commands/SelfTests modules and existing
case lists are not executed. It compiles only these inspected helper slices:

- `tests/refresh_continuity.lua:31–79` — widget fixture.
- `tests/native_viewport.lua:8–78` — native widget fixture; `436–482` — full surface serializer
  and equivalence helper. The production-substitution branch in that test's newview is **not extracted**.
- `CraftArmy/SelfTests.lua:287–378, 3608–3692, 9841–10150` — fixtureAPI, k2Fixture and seven
  K09 data/spec/fixture helpers. Synthetic helper scans capture eight complete rich observation
  packs through unchanged Storage.Apply, without invoking a testcase body. In particular,
  scroll_performance.lua's apparently common prefix is **not executed**, because it invokes an
  existing combined-snapshots testcase.

Every path receives the same eight rotating crafting packs, copied into a new 48/96-row
schema2 synthetic root; four trees per row, full 14-cell/8-tree-slot/three-gear presentation,
synthetic positive quality/enchant/Tool-letter metadata, observed concentration and valid
recharge where supplied. GUID is native-1; clock is exactly 200; class is synthetic MAGE.
The displayed cyan count is not expected to equal row count: eligibility/cap/rate remain real
production decisions. Acquisition methods during dashboard actions throw. Graph edge proofs
assert saved root/freshness preservation through investigated UI actions.

| Variant (48 rows) | First completed publication / callbacks | After synthetic revision+Refresh and hide/reopen |
| --- | --- | --- |
| Healthy immediate | Native ready; normal hover; 1 dot, 2 estimates, 12 observed bars | Same native-ready state |
| Healthy queued/delayed payloads | Same, including queued older callbacks flushed after build | Same |
| Healthy synchronous layout range callbacks on SetSize/SetHeight | Same | Same |
| Healthy layout callbacks queued until after build | Same | Same |
| Missing GetScrollChild at initial probe | Genuine legacy ready; normal hover/decorations | Same genuine legacy |
| Injected UpdateScrollChildRect throw once rich canvas exceeds initial height | Disabled legacy, retained; exact tooltip/footer signature; 0 dots/estimates, 12 observed bars | Normal hover; 1 dot/2 estimates; **still disabled legacy** |
| Injected stale range=0 after rich canvas grows | Same screenshot signature | Same recovered **legacy**, not native |

The throw/stale-readback variants preserve pending=false/physicalDirty=false after successful
migration; their initial state persists through the next frame. Healthy unsolicited matching
range notifications also remain native. All variants preserve their saved graph. Initial
complete native/genuine-legacy surface equivalence passed without normalizing properties.
The range injection returns a stale number deliberately; it is **not** an implementation of
verified Retail layout scheduling. No client build/API contract is inferred from it.

### Preserved harness failure and correction

Attempt 1 failed, exit 1: my synthetic itemExpansion.source was `U18 synthetic`, whereas
unchanged Core.lua:282–299 requires `C_Item.GetItemInfo`. The validator correctly rejected
accessory2. No addon defect was inferred. Only that fixture label was corrected; the same
approved command then exited 0. Original `reproduction.json` remains the **FAILED attempt 1**;
it was not overwritten or relabeled. `investigate.log` preserves its traceback, correction
plan, subsequent per-variant snapshots and final `RESULT {…"status":"COMPLETE"…}` object.
That RESULT is the authoritative completed reproduction dataset. The script now appends
correction results rather than overwriting any existing result.

## Profiling methods

`writer/profile.lua` reuses the final helper-only harness in library mode. Six paths:
ready native; ready legacy after injected publication fallback plus refresh; genuine legacy
with only legacy fixture capabilities; and deliberately retained versions of each. The retained
variants are explicit historical UI experiments, not assertions that normal ready views retain.
All six support movement; no unavailable path was recorded as zero or N/A.

For **each 48/96-row × six-path × six-case combination**, five bare CPU trials were run:
**72 cases / 360 whole-case timing samples**, plus one separate count and one separate heap
trial per path/size sequence. Fresh UI/cache for every trial; the six cases then run serially
with the same offsets, clock and content. Model/cache cold fill, injection, recovery and manual
retention all occur outside movement intervals. The scripts do not change production functions.

1. **cold5:** five individual three-row wheel movements, frame after each, 0→3→6→9→12→15.
2. **warm10:** ten alternating three-row reverse/forward moves, 15↔12, ending at 15.
3. **burst5:** five wheel inputs before one frame, 15→30. Native coalesces to **one** movement;
   legacy actually performs **five** immediate paints. It is not forcibly modeled as coalesced.
4. **drag100:** 100 real slider callbacks alternating 19/18, then one frame, 30→18.
5. **unchanged:** ScrollTo(current offset 18), no movement.
6. **idle300:** 300 actual frame callbacks at .016 elapsed, offset 18; below 30-second timer due.

CPU uses os.clock milliseconds with normal automatic GC, no debug hook or transcript counter;
full collect only before each case and outside its interval. The only fixture text adjustments
remove its per-widget call transcript append and native invocation counter (one exact matched
line each); all widget assertions, hook dispatch, callback and readback semantics remain.
This avoids treating mock diagnostic logging allocations as addon work, not a guard-off baseline.

Separate operation counts use debug call hooks and function identities, **not replacement
wrappers**: wrapping Render would itself disable production setter reuse via identity guards.
Counts include widget methods, root checks, source reads/copies, clocks, estimates, painter
math and every Dashboard function by its definition line. They are invocations, not instruction
counts, exclusive time shares or API latency. Helpers' own calls have their ordinary Lua costs.

Separate heap samples collect before, stop GC only across the action, read Lua heap KiB growth,
then restart outside timing. Empty controls all measured 0 KiB; nothing was subtracted.
Samples include action/pcall/harness overhead and transient tables; **not** exact allocation counts,
retained live heap, native widget memory or a proposed manual-GC optimization. Count/heap trials
never enter the CPU sample distributions.

Final offsets, physical path, retained/disabled state and saved graph preservation are checked
outside intervals. Full surface snapshots for all count cases are in profile.json, including
hidden properties—not truncated to labels. Fallback=genuine legacy snapshots are exact for
all 12 size/case pairs. Native versus legacy differs only in hidden cyan-extension widths
after reuse (5 or 7 properties at 48 rows): shown flags, visible values and the remaining
captured properties agree. These differences are preserved, not normalized into an exact PASS.

## CPU results — milliseconds per whole case, median of five

Raw five values and min/median/max for **every** case are in profile.json and profile.log.
These are current-source local CPU samples, not FPS, wall-clock latency or native API evidence.

| Rows / path | cold5 | warm10 | burst5 | drag100 | unchanged | idle300 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 48 native | 8.393 | 2.896 | 3.535 | 3.786 | .009 | 7.526 |
| 48 fallback | 52.441 | 90.705 | 56.290 | 18.081 | .056 | 2.963 |
| 48 genuine legacy | 59.647 | 104.949 | 61.532 | 22.788 | .066 | 3.023 |
| 48 retained native | 146.275 | 278.830 | 64.209 | 32.980 | .012 | .073 |
| 48 retained fallback | 82.427 | 155.787 | 85.150 | 23.134 | .068 | 1.490 |
| 48 retained legacy | 75.265 | 137.201 | 67.979 | 15.021 | .063 | .693 |
| 96 native | 57.900 | 4.254 | 5.198 | 6.158 | .012 | 11.955 |
| 96 fallback | 77.404 | 118.478 | 84.130 | 30.924 | .100 | 3.561 |
| 96 genuine legacy | 58.652 | 119.893 | 73.118 | 31.083 | .089 | 3.896 |
| 96 retained native | 204.443 | 328.092 | 122.747 | 50.686 | .021 | .078 |
| 96 retained fallback | 80.847 | 150.198 | 108.958 | 21.784 | .103 | 1.615 |
| 96 retained legacy | 136.385 | 148.398 | 85.424 | 20.199 | .090 | 8.508 |

Important uncertainty: 96 native cold5 ranged **24.413–83.872ms**, versus 48 native
**6.137–13.478ms**, despite exactly matching counted operations. Retained-legacy idle300
also varied substantially (96: 5.738–10.708ms) despite identical count/heap behavior to its
48-row counterpart. Sequential sampling, host/runtime variation, automatic GC, growing
retained result graphs and rich fixture/mock work confound direct scalability/ratio claims.
No targeted code CPU attribution or systematic client latency claim follows from these totals.

Cold setup (median milliseconds, **total fixture/module/DB+UI setup / initial Toggle+build**):

| Path | 48 | 96 |
| --- | ---: | ---: |
| Native | 1291.48 / 274.42 | 2744.41 / 573.40 |
| Fallback+refresh | 1419.40 / 307.61 | 3043.84 / 642.11 |
| Genuine legacy | 1378.04 / 313.50 | 2747.26 / 501.82 |
| Retained native | 1377.93 / 297.50 | 2920.13 / 529.31 |
| Retained fallback | 1649.46 / 340.15 | 3084.79 / 692.79 |
| Retained legacy | 1413.47 / 332.04 | 3119.90 / 745.00 |

These setup values include synthetic storage seeding/module loads and explicit experiments;
initial publication includes cold display-cache fill, widgets and model work. They are **not**
isolated model-cache-fill times or native first-open latency. They never enter movement samples.

## Separately instrumented operation counts

Counts below are identical at 48/96 rows. W=widget method calls; C=Storage.Check;
R=Render; E=ConcentrationEstimate. Ready source Active/Read, model Row/Build/jobs/iterators,
Sort and new CreateFrame counts are zero throughout measured cases.

| Path / case | W | C | R | E |
| --- | ---: | ---: | ---: | ---: |
| Native cold5 | 1170 | 40 | 0 | 15 |
| Native warm10 | 700 | 80 | 0 | 0 |
| Native burst5 | 279 | 12 | 0 | 12 |
| Native drag100 | 208 | 107 | 0 | 8 |
| Native unchanged | 0 | 0 | 0 | 0 |
| Native idle300 | 300 | 1200 | 0 | 0 |
| Fallback or genuine legacy cold5 | 2813 | 5901 | 5 | 60 |
| Fallback or genuine legacy warm10 | 5585 | 11720 | 10 | 120 |
| Fallback or genuine legacy burst5 | 2797 | 5869 | 5 | 60 |
| Fallback or genuine legacy drag100 | 660 | 1775 | 1 | 12 |
| Fallback or genuine legacy unchanged | 1 | 6 | 0 | 0 |
| Fallback or genuine legacy idle300 | 300 | 600 | 0 | 0 |
| Retained native cold5 | 11022 | 23744 | 0 | 0 |
| Retained native warm10 | 22110 | 47600 | 0 | 0 |
| Retained native burst5 | 2214 | 4770 | 0 | 0 |
| Retained native drag100 | 2214 | 4865 | 0 | 0 |
| Retained native unchanged / idle300 | 0 | 0 | 0 | 0 |
| Retained fallback or legacy cold5 | 10195 | 20445 | 5 | 0 |
| Retained fallback or legacy warm10 | 20390 | 40890 | 10 | 0 |
| Retained fallback or legacy burst5 | 10191 | 20445 | 5 | 0 |
| Retained fallback or legacy drag100 | 2138 | 4388 | 1 | 0 |
| Retained fallback or legacy unchanged | 1 | 3 | 0 | 0 |
| Retained fallback or legacy idle300 | 300 | 0 | 0 | 0 |

Native ready cases use zero collector clocks/copies. Cold5 prepares 15 entering rows; warm10
does zero Skill/Concentration math and zero palette work. Legacy ready cold5 uses 5 clocks,
10 tiny Core.Copy calls and 60 Skill/Concentration evaluations; warm10 uses 10 clocks,
20 copies and 120 evaluations. Copy invocation counts are not a claim of copying full records.
Native warm movement is not zero work: owner/flat-options/geometry checks and 700 total widget
calls across ten moves remain. Native idle300 has no Render but 1200 Check invocations and
repeated flat-options/owner constructions; legacy ready idle300 has 600 Check invocations.

Definition-line counts support, not time-attribute, the remaining overhead: native cold5
calls nativeGuard (1419) 4118 times, nativeCall (1451) 2488 times and setting (162) 2079 times.
Fallback cold5 calls preparationCurrent (193) 28195 times, paintCurrent (2482) 16468 times,
draw (2521) 10208 times and flat sameOptions (267) 16468 times. Retained native warm10 calls
nativeOwned/flatEqual 120460 times each. These make passive certification/painting plausible
targets; they do not justify weakening saved-data/destructive-action safety or quantify CPU shares.

## Separate Lua heap growth — KiB, 48 / 96 rows

| Path | cold5 | warm10 | burst5 | drag100 | unchanged | idle300 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Native | 777.43 / 779.43 | 268.60 / 270.77 | 462.11 / 464.39 | 588.12 / 590.54 | .13 / .13 | 1489.26 / 1489.26 |
| Fallback | 6530.98 / 6530.98 | 13014.89 / 13014.89 | 6510.57 / 6510.57 | 1753.71 / 1753.71 | 5.48 / 5.48 | 474.42 / 474.42 |
| Genuine legacy | 6531.09 / 6531.43 | 13015.00 / 13015.34 | 6510.68 / 6511.03 | 1753.82 / 1754.16 | 5.48 / 5.48 | 474.42 / 474.42 |
| Retained native | 21528.71 / 21527.74 | 43122.13 / 43121.16 | 4329.33 / 4331.69 | 4597.95 / 4600.45 | .13 / .13 | .13 / .13 |
| Retained fallback | 8946.56 / 8945.71 | 17887.86 / 17887.01 | 8944.10 / 8943.25 | 2112.73 / 2115.19 | 4.23 / 4.23 | 199.35 / 199.35 |
| Retained legacy | 8946.49 / 8945.67 | 17887.78 / 17886.96 | 8944.02 / 8943.20 | 2112.73 / 2115.14 | 4.23 / 4.23 | 199.35 / 199.35 |

Heap growth is transient action growth under an artificial no-collection bracket, not
ordinary retained memory or allocations per native frame. The .13 KiB empty-ish action
cost and external empty controls are retained honestly. No manual addon GC is proposed.

## Validation, source proof and exact resume point

Executed by WRITER from repository root after script/helper inspection:

| Command | Result |
| --- | --- |
| `lua5.1 artifacts/performance-2026-11-23/writer/investigate.lua` | Attempt 1 exit 1, fixture validator failure preserved; corrected attempt exit 0, COMPLETE |
| `lua5.1 artifacts/performance-2026-11-23/writer/profile.lua` | Exit 0, COMPLETE, 72 cases × 5 CPU trials; separate counts/heap; full logs/results retained |
| `python3 -B artifacts/performance-2026-11-23/audit.py` | Initial and final exit 0, PASS preservation only; 214 protected paths unchanged, TASKS execution-only, HEAD/index/staged diff unchanged |
| `git diff --check -- TASKS.md docs/dashboard/performance-investigation-2026-11-23.md` | Exit 0; Git does not include the new untracked report in its diff, so this is not a whitespace check of that report |

Read-only SHA/status/absence inspection initially exited 2 solely because fresh writer
directory/report did not exist, as expected. Read-only artifact summaries were inspected
with Python -B, not suites or production mutation. Full suites, old denied checks, independent
execution and native tests were **NOT RUN**. No operation/path was denied during this task.

Protected source SHA256 identities verified against the baseline:

| File | SHA256 |
| --- | --- |
| Dashboard.lua | `c9a3fe33276d7b73d4d8fdd1cb9812c5381b6b43db6383b515f1a17756cc02e1` |
| Commands.lua | `4c5656421251b15553885e2e2a5a4ec78a5774e239fc7c95a01acc44d223488e` |
| Storage.lua | `d4e328e38e72f1c6823d1dd8bf26cf2dc5d7e62a9c7f41fbc48d5ea6e6bf6f7e` |
| ViewModel.lua | `a3311b0a1a9e4cb862ed94546c182ad84f3a21e462bd0a1c709e7bd4dc610bcc` |

The result manifest enumerates every writer output, exact command outcomes and final hashes.
Original failed reproduction JSON stays frozen. All current scripts/results/report stop here
for the primary to freeze and commission **one independent read-only static review, no Lua
or full-suite execution**, then persist findings before interpretation or a source proposal.

## Recommended next scope and unresolved decisions (primary-owned)

**Recommended next proposal:** address first-publication qualification/recovery and legacy
wheel coalescing/ready painting as one explicitly bounded performance follow-up, preserving
all rich surfaces, source invalidation and strict saved-data/action checks. Rationale: the
observed screenshot identifies a fallback state; this source demonstrably keeps legacy after
recovery, and legacy wheel burst work is repeated full rendering. Another model cache would
not eliminate that path. This recommendation is not an authorization or architecture selection.

Primary must settle before any source writer:

1. Given the actual client trigger remains unknown, choose between bounded asynchronous startup
   qualification/recheck, retaining strict current qualification while optimizing legacy, or a
   separately evidenced capability diagnostic approach. Do not assert the injected stale range
   is the client defect. No new native capture/test ask is made by this report.
2. Decide whether native may be re-enabled after a fully qualified recovery (currently permanently
   disabled), and what retained interaction semantics should apply while qualification is pending.
   Do not just remove fallback or accept invalid/fractional/nonfinite state.
3. Set explicit legacy input-coalescing/ready-paint and retained-movement budgets; decide how
   passive setter/idle checks can simplify under D07 without changing write/action safety.
4. Keep native cold widget/style/layout/idle allocation work as a measured secondary candidate;
   current warm scrolling already avoids model/painter rebuilds. Lazy tooltip construction is
   a build/hover opportunity, not shown here to be the dominant scrolling cost.

No native trigger, real active-path frequency, native API compatibility, latency/FPS,
smoothness, quantified estimate accuracy or broader acceptance is established. There is no
execution blocker to static review; the listed design forks block only a later addon task.
