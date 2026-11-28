# U22 — startup dot / Concentration investigation

## Checkpoint and attribution

**WRITER, research revision1, 2026-11-27. PARTIAL task; checkpoint2 complete.**
Completed **2/7 top-level tasks**: 1 planning/scope (PRIMARY), 2 planning/investigation
(WRITER). Normal checkpoint pause, not an implementation delivery or blocker to PRIMARY's
next planning step. Tasks3–7 remain; no source fix/architecture has been selected or built.
Review acceptance: **None — not a review**.

The [active U22 contract](../../TASKS.md#u22--startup-player-dot-and-concentration-recovery)
governs this work. [User evidence](native-feedback-2026-11-23.md) is separately attributed:
observed bars survive, while dot/estimates/normal interaction return after Refresh. These
fixtures reproduce a reachable source state, **not the actual Retail API trigger**.
[U18 methods](performance-investigation-2026-11-23.md#reproduction-methods-and-results)
were inspected, not rerun. No client test, capture, private data, dependency, install, Git
mutation, profile/timing work or full suite was performed. Historical independent executable
verification remains **NOT RUN after denial**; these writer runs are not independent review.

## Exact source and outputs

The comparison is PRIMARY's **actual dirty/new tree**, not HEAD:

- `artifacts/u22-comparison/manifest.json`, SHA256
  `40b0d40bdf880a658f66afabc43ecf4a98c2a9300057d7b66cd94b6c95235839`.
- Unchanged `CraftArmy/Dashboard.lua` (accepted u21.1), SHA256
  `9878c2485df6af1b044a7e752074d216fab290f5bd9f3877819e752cabac838d`.
- Final executable: `artifacts/u22-comparison/writer/run-5/reproduce.lua`, SHA256
  `c2a14664c8267c77180138a36879778f47477d2433322651959997a203b45dfc`.
- Complete final data: `writer/run-5/reproduction.json`, SHA256
  `b79be0ed2425057d6c528807527468515b662badee081ae014df3a940adb93b3`;
  its full 16 records equal the streamed `reproduce.log`. Paths abbreviated `writer/`
  here are under `artifacts/u22-comparison/`.
- `writer/run-6/aggregation.json` contains explicit state summaries, exact membership,
  source/physical/surface checks and every native/legacy surface difference. Final command,
  exit, log/hash and all-output freeze index: `writer/run-7/results.json`.

WRITER preflight preservation passed: **1094 protected paths, all4 accepted U21 targets,
HEAD/index/staged diff exact**. All source, old/new tests, tools, prior evidence, PLAN,
README, AGENTS and configuration remain unchanged. Only this new report, numbered new
research artifacts and permitted U22 execution fields changed.

## Source explanation

References are to the unchanged Dashboard file above:

1. **First open:** `Create`/`Toggle` (`970–1055`, `3111–3121`) probe the viewport and
   request a saved-view Refresh, not a profession scan. Initial probe decline chooses
   genuine legacy; it is different from retiring an already-created native viewport.
2. **Saved publication:** `StartBuild` (`2932–3106`) captures GUID/context/options, checks
   source and bounded build ownership, then installs completed rows and clears retained
   state (`3059–3063`). It calls Render with `publishing=true`, then clears publishing.
   Successful model building alone does not prove physical native publication succeeded.
3. **Native failure:** method/owner/context checks (`1435–1523`) distinguish capability
   failure from changed data. `nativeFail` (`2051–2072`) does not treat unsafe source as
   capability evidence. The injected source-loss case can subsequently decline/contain
   the viewport; its final `disabled` flag is not proof of a capability-only failure.
4. **Successful migration still Retains:** `nativeFallback` (`1531–1673`) disables native,
   migrates/reads back the first12 pool parents, verifies viewport visibility/parent,
   clears pending/dirty, then calls Retain with “native viewport unavailable; showing
   last observed values” and renders. It does not publish a newly qualified ready legacy
   view. Retain clears ready/continuity evidence and demotes dot/cyan (`459–569`);
   historical hovers are gated centrally (`633–655`). Observed bars remain.
5. **Why ordinary frames do not recover:** after successful migration, `nativeDispatch`
   (`132–134`) becomes false (disabled, no pending/dirty/request). Ordinary legacy
   OnUpdate (`998–1053`) does not refresh retained views. Even when physical flags do
   dispatch nativeTick, `nativeRepair` (`1855–1862`, `2409–2418`) requires a completed,
   **non-retained**, jobless source. Merely waiting another frame cannot qualify it.
6. **Explicit UI Refresh:** rebuilds the same saved root, no scan or revision bump needed.
   Successful replacement clears retained state and paints ready legacy. A physically
   pending case instead reaches full nativeRepair, which audits source, clock, geometry,
   per-row tokens/parents/bindings and final visibility (`1855–2038`). Failed repair stays
   hidden/pending. Neither route clears native.disabled; **normal hovers do not mean
   native scrolling has resumed**.

This narrows the reproducible source latch without diagnosing a client method, timing
assumption or readback tolerance. No native re-enable, guessed tolerance or relaxed guard.

## Reproduction method and evidence boundaries

Fresh modules per case: Core, Storage, Data, Knowledge, Collectors, KnowledgeCheck,
Details, ViewModel, Dashboard via unchanged loadfile. Commands/SelfTests registration and
all old testcase lists/runner bodies are not executed. Compiled inspected helper-only slices:

- `tests/refresh_continuity.lua:31–79` — strict widget methods/transcripts.
- `tests/native_viewport.lua:8–78,436–482` — native callback/readback fixture and full
  surface serializer. Its source-substitution newview branch is **not extracted**.
- `CraftArmy/SelfTests.lua:287–378,3608–3692,9841–10150` — synthetic fixture API, k2 and
  seven k09 rich-data helpers. Setup-only synthetic scans capture eight observation packs;
  no old testcase is used to seed data. Thereafter dashboard collector Scan/Request/Context
  throw/count; **all investigated stages have zero acquisition calls**.

All cases use the same rotating eight rich crafting packs, schema2 saved rows, four trees,
three gear slots, full14-cell/eight-tree-slot normal+Shift hovers. Synthetic positive gear
metadata is identical across paths. Saved observation time100, current clock200, GUID
`native-1`, synthetic MAGE. Recharge eligibility remains production-controlled; two visible
rows estimate at offset0, one at offset3. Observed quantities here are legitimate fixture
zeros, not inferred real-user values. Invalid-source results are **rejected/unknown**, never
usable zero observations or empty-account evidence.

Final run5 compiles only `run-1/reproduce.lua:3–224` helper definitions, correcting one
fixture numeric-ID use (`p[2].skillLineID`, not the identity table) in memory. It adds
fixture-only snapshot inspection; no production body/function is replaced. New 16-case
membership lives in the run5 script itself. Faults change only mock native calls/readbacks
or SetParent behavior; source-loss changes the fixture collector handle, **not saved data**.

Each case records completed/retained/publishing/job, native existence/disabled/capability,
pending/dirty/unsafe/migrated, path, exact source/context/GUID/token/binding evidence,
observed quantity/rate/timestamps versus displayed bars/cyan/labels/dot, full hovers and
surface, plus all16 physical pool slots and ancestor visibility/parent chains. Four core
stages: initial publication, ordinary frame1, ordinary frame2, explicit UI Refresh. All
core offsets independently assert0. Twelve safe cases also assert destination3 and return0
after ScrollTo+ordinary frame (**24 extra states**); unsafe/rejected cases do not move.

## Complete case membership and results — 16/16

Codes: **N** native ready; **L** genuine legacy ready (no native object); **R** disabled
native, successfully migrated legacy but retained; **F** disabled native, ready legacy;
**X** rejected source/unknown; **P** failed physical migration, hidden/pending/dirty/unsafe.

| Case ID | Initial | Frame1 | Frame2 | UI Refresh |
| --- | --- | --- | --- | --- |
| 48/healthy-native | N | N | N | N |
| 48/initial-decline | L | L | L | L |
| 48/one-shot-publication-throw | R | R | R | F |
| 48/persistent-method-failure | R | R | R | F |
| 48/stale-range | R | R | R | F |
| 48/one-frame-deferred-range | R | R | R | F |
| 48/invalid-source-during-fault | X | X | X | X |
| 48/migration-parent-readback-failure | P | P | P | P |
| 96/healthy-native | N | N | N | N |
| 96/initial-decline | L | L | L | L |
| 96/one-shot-publication-throw | R | R | R | F |
| 96/persistent-method-failure | R | R | R | F |
| 96/stale-range | R | R | R | F |
| 96/one-frame-deferred-range | R | R | R | F |
| 96/invalid-source-during-fault | X | X | X | X |
| 96/migration-parent-readback-failure | P | P | P | P |

- **N/L/F:** completed, valid current source/context, no job/pending/dirty/unsafe;12 observed
  bars,1 GUID-qualified dot,2 cyan extensions at offset0, normal native item links (36 across
  three gear cells×12 rows) and rich Shift details. F remains disabled. Returned offset0
  restores the dot; offset3 correctly has no visible current-GUID row and one cyan extension.
- **R:** same valid completed source and12 observed bars, but0 dot/0 cyan and all168 normal
  cell hovers use the retained hint with no item link. Exact screenshot footer signature.
  Pending/dirty/unsafe are false: this is a presentation/requalification latch, **not failed
  migration**. Ordinary frames do not clear it. UI Refresh restores F account-wide.
- **One-shot/persistent fault:** UpdateScrollChildRect throws at rich publishing (not probe).
  Persistent injection stays installed; it fires once because retired native is never called
  again. Legacy recovery does not prove the faulty native method became safe.
- **Stale/deferred range:** returns0 where fixture geometry requires112. In the deferred
  variant the override is removed before frame1; geometric range is then correct but R
  persists. This is controlled mock reachability, **not measured client layout scheduling**.
- **X:** collector source is replaced by an invalid fixture object while the method throws.
  Completed projection is dropped, usable rows/tokens absent, all pool rows effectively
  hidden, pending/dirty/unsafe remain. Refresh does not repair the source. The original saved
  root/tokens survive intact. `retained=false` here does not mean ready or observed zero.
- **P:** fixture SetParent no-ops so GetParent still reads old canvas; migration and explicit
  repair both reject it. All16 pool rows remain effectively hidden. UI Refresh can create
  valid completed rows/clear retained but cannot clear physical pending/dirty/unsafe. Thus
  completed/non-retained **alone is not a safety certificate**. No failing control is relabelled
  successful merely because Refresh was invoked.

## Source, offset and surface proofs

All **64 core +24 movement states** preserve every saved-root/freshness graph edge:
25369 edges at48rows,48985 at96rows; same token objects for every48/96 original profession
entry, not just visible rows. Valid visible rows also match completed-row identity and their
original source tokens; the first four populated tree bindings match exact destination trees.
No saved writes, scans, collector revision/serial bumps or source restoration recover the view.

Read-only aggregation asserts exact16case order/membership, final stream/data equality and
all state/source/containment expectations. Run4's64+24 core records equal run5 after removing
only newly added physical-inspection fields. All **36** same-stage full normal+Shift cell/tree
hover comparisons to genuine legacy agree. **30** complete legacy/fallback surface comparisons
(refresh/offset3/offset0 across both sizes and five legacy-family cases) are exact.
Healthy native versus legacy is **not** claimed byte-identical:14 hidden cyan-element width
differences across six comparisons remain verbatim in aggregation.json; shown flags and the
rest of those serialized surfaces agree. Nothing was normalized to manufacture equality.

## Preserved attempts and checks

All commands ran from project root, scripts/helper slices inspected first, Lua finite runs
with timeout0. Each Lua invocation has its own immutable `command.log` and, where created,
`reproduction.json`/`reproduce.log` in that numbered directory.

| Command | Exit/result |
| --- | --- |
| `lua5.1 artifacts/u22-comparison/writer/run-1/reproduce.lua` | 1;0cases, fixture passed identity table to numeric Token API; no addon defect |
| `lua5.1 artifacts/u22-comparison/writer/run-2/reproduce.lua` | 1;0cases, helper extraction omitted closing end; command log retained |
| `lua5.1 artifacts/u22-comparison/writer/run-3/reproduce.lua` | 1;first healthy case four core states retained, immediate native ScrollTo assertion wrongly expected synchronous movement |
| `lua5.1 artifacts/u22-comparison/writer/run-4/reproduce.lua` | 0;16cases/64core+24movement states, ordinary frame processes native queued ScrollTo |
| `lua5.1 artifacts/u22-comparison/writer/run-5/reproduce.lua` | 0;final16cases/64+24 states, complete retired-pool/ancestry evidence |
| `python3 -B artifacts/u22-comparison/writer/run-6/aggregate.py` | 0;complete JSON/log/source/surface aggregation, no Lua/suite execution |
| `python3 -B artifacts/u22-comparison/audit.py` | 0 preflight; final outcome/log indexed in run7/results.json |
| `git diff --check -- TASKS.md docs/dashboard/startup-u22-investigation.md` | final outcome/log indexed in run7/results.json |

One inline read-only summary inspection exited1 on slicing an empty fixture JSON object;
preserved explanation: `writer/run-6/inspection-failure.txt`. No original data changed.
The final results index records exact commands/exits/log SHA256s and final **3/3 required
research checks** (final reproduction, preservation, scoped diff), plus supplemental aggregation.
Git diff does not check an untracked new report; final read-only freeze also checks that report
directly for trailing whitespace. No full19, production regression, independent executable,
native procedure or new performance/timing check was run or implied by research completion.

## Smallest candidate recovery boundary — PRIMARY decision still required

The narrow candidate is **capability-only retirement after a current completed saved-model
publication, with independently proven successful legacy physical migration**, before leaving
the first usable publication permanently retained. Safe ready legacy already works with the
native method still permanently retired; native retry/re-enable or looser range tolerance is
not necessary to explain that possibility.

Any proposed recovery must requalify the current owner/context/options/GUID, valid source and
per-row token/provenance, shown/noncombat UI, usable clock/recharge evidence, complete jobless
publication and **actual** legacy parent/binding/visibility safety. Preserve newer-owner/reentry
and lifecycle cancellation semantics. Failures, invalid source, pending/dirty/unsafe state,
hidden/combat/building/replaced views cannot be turned ready by clearing a flag. Estimates stay
display-only/approximate; no saved observation, attention or sort derives from prediction.

This report does **not choose** whether the bounded requalification is an owned publication
handoff or a separately scheduled saved-view rebuild, nor authorize a Retain/repair guard
change. PRIMARY must settle exact semantics, allowed files/preimages, rejecting regression
tests and full validation inventory at task3. The writer stops here, before source/design or
full suites. Resume the **same writer session** only with that settled checkpoint contract.
