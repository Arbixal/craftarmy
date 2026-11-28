# U17a — Transaction-level ready-scroll validation and physical-setting reuse

## Goal

**READY2026-11-21; first implementation stage of user-approved performance recommendations.**
Remove repeated storage/context/options proofs from individual ready-scroll widget effects.
Reuse unchanged physical settings across entering-row bindings while keeping the16row pool,
12whole visible rows, native movement and current visuals. No promise of a particular native FPS.

This first stage targets the measured scrolling hot path. Expanded/prepared record/view
caches, source-scalar timers and lazy diagnostics remain approved direction for a subsequent
settled task; do not silently implement them here. Full normal publication/refresh/timer/
handoff/repair and legacy validation remain unchanged in THISstage, not permanent requirements
for later read-mostly work.

## Why

User agrees with [profile recommendations](performance-profile-2026-11-21.md) and prioritizes
performance over perfect passive-display certification. Five uncached movements perform5856
native/root guards and17592ownership/options comparisons in local instrumentation. Isolated
guard-off +physical-setter reuse controls show large LOCALCPU opportunity, not safe deployed
code or native timings. Prior per-widget proof policy is explicitly superseded for ready scroll.

Saved-data integrity, import/collection validation, lifecycle write/confirmation scope and
observed/unknown/estimated semantics remain strict. No source/schema/mapping changes needed.
Fallback checkpoint06ee43e remains LOCALNOTpushed; all new work LOCALUNCOMMITTED. No Git approval.

## Run state

No runtime/test edits at preparation. PRIMARY owns `artifacts/u17a-comparison/` actual-tree
snapshot/preimages BEFOREone synchronous writer. Base is current accepted u16c.1 source plus
later approved planning/profiling docs, NOTjust HEAD. Packet agent-read-only. Scope below
is complete; author may not choose another cache/source architecture or edit old expectations
beyond explicit adaptation manifest. Independent full review then PRIMARY validation/acceptance.

## Design — serial pieces

### 1. Baseline and actual rejecting regressions

**Depends:** snapshot+TASKS READY. Inspect scripts/packet, verify current hashes/inventory,
run all15existing commands serially before source edits. New `tests/render_transactions.lua`
uses existing private helper/native geometry/actual producer fixtures READONLY, not a production
test switch. Regressions against unchanged u16c.1 must independently reject (a)root Check/
flat-option work scaling with widget calls, (b)repeated identical cold entering-row setters.
Use rich48/96fixtures; time measurements separate from counters; all request/coalescing cost
included. Keep failure chronology and data graph/token/row preservation evidence.

### 2. Scoped ready-scroll transaction permit

**Depends:**1. Implement privately in Dashboard only. Activate fast validation ONLYwithin
nativeTransaction after existing FULLentry qualification succeeds, with `full==false`,
`due==false`, completed schema2 ready view, no retained/build/publishing state and existing
prepared scroll evidence. It is an explicit token on the private captured owner, tied to
the exact movement operation; NOTambient global inheritance or a public parameter.

During that operation nativeGuard takes a small scalar fast branch: same native object,
same exact operation/nativeBusy token, buildVersion/renderVersion/source handle and frame/
rows/completed identities as captured. No Storage.Check/Revision, matches, nativeOwned,
flatEqual, option copies/loops or nested source/row tree inspection inside this branch.
Before/after native effects may retain this CHEAPoperation qualification, type/error checks
and existing callback/result handling, not repeated full source certification. Existing
per-binding identity assertions can remain cheap references; no new defensive graph walks.

All source/context/options/GUID/freshness/serial/storeRevision qualifications still occur at
transaction ENTRY and FINALpublication boundary. Immediately before the existing LASTguard,
retire the fast permit, then run the existing full nativeGuard/root/context validation. This
is the LASTcallback-capable validation BEFORE latest input/adoption snapshot and atomic
publication. Do not add callbacks between snapshot and commit; preserve newer request serials,
return-to-old-offset behavior, one commit/frame and source-incompatible/new-publication rejection.

Errors/retirement never publish fast-derived caches; clean the private permit on all exits.
Direct/native full Render, due timer/coincident movement, retained/building, setup/callbacks
outside this exact operation, fallback/migration/repair and hover/actions keep their previous
path. Preserve physical write-epoch finally invalidation; old operation cannot clear newer
source/queue/records/status. Actual source changes may be detected at final boundary rather
than immediately before the next font/colour write: temporary passive pixels are not writes
or action authority. Do NOTadd replacement expensive per-property checks to preserve that
superseded timing guarantee. S.Active/Read/Storage/model/collector/write code unchanged.

### 3. Physical-setting reuse across cold bindings

**Depends:**2. Reuse existing per-slot private display dictionary/setting tuples, not a second
global ledger or row/account-sized cache. For ordinary ready movement, a slot's previous
successful settings may be reused across a DIFFERENTmodel-row binding when its physical
write epoch matches the entry epoch and it belongs to the same completed view. Changing row
reference alone no longer invalidates physical font/colour/texture/value knowledge.

In nativeTransaction distinguish physical validity from content dirty/binding identity.
For new row bindings with valid physical state, pass prior display settings and allow existing
exact method/function/scalar-arity equality/visibility-texture alias rules to suppress redundant
native calls. Native paint still derives the NEWrow's content; all changed label/icon/quality/
stat-letter/enchant/visibility/bar values apply. No borrowed old row/source freshness metadata.
Clear old positive/known state on recycled unknown/empty/N/A rows. Tree layout may reuse its
physical tree-count-specific geometry when count is unchanged; changed counts restore widths/
anchors. Font/default style reuse should arise from existing successful setting comparison,
not a visual/font redesign. Geometry/getters/slider/script setters stay actually dispatched
except existing explicitly tree-count-qualified layout reuse; no new query/anchor elision.

Direct/full/publication/timer/pending/repair paints remain cold/full for this stage. Failed,
opaque/resumed native/lifecycle writes or epoch mismatch prevent physical reuse and force
restoration as before. Candidate settings are sealed only by successful current operation;
an older resumed mutation cannot poison a newer slot's settings. Never grow historical settings:
only current group per owned widget in16fixed slots, <=4096total tuples and <=2048widget keys
structurally/test-verified. No graph copies/new widgets during movement. Warm cache hits already
skip nativePaint: do not add an additional per-cell cache walk to warm movement.

### 4. Coverage, exact test adaptation, scoped docs/build

**Depends:**3. Build `0.2.0-mvp+u17a.1`. Normal header/TOC/layout unchanged, keep existing
Shift-only native path detail. Root README scoped currentstage/build/new command. Dashboard
README new prefix; entire older content byte-exact suffix.

New runner must cover: cold48/96numeric budgets and actual identical-setter RED; warm/no-op/
bursts/drag/request cancellation/newer input including oldoffset; source revision/options/
GUID/handle change rejected at full entry/final boundaries, raw nested corruption still
rejected by unchanged full refresh/direct audit; no source/model/freshness/token writes;
full same-epoch native-vs-legacy surface; positive crafting+gathering letters/icons/quality/
enchants/bars/trees and same physical slot unknown/empty/N/A clearing; exact scalar method/
function/arity/alias distinctions and failed setter retry; physical-epoch invalidation and
next-real-move restoration; full normal/timer/pending/repair work not accidentally fast;
actual collector frozen/coherent Concentration handoff and saved-data/write/action protections.

**Old-test adaptation manifest — ONLY these changes:**

1. `tests/refresh_continuity.lua`: TWOexisting u16c.1 build literals →u17a.1, no other bytes.
2. `tests/native_viewport.lua`, R1case `LAST publication validation adopts newest compatible
   input without recursive drain`: BOTH `checks==6` occurrences→`checks==1`. Same callbacks,
   destination/onecommit/nextcallback expectations, no case removal.
3. Same file R1case `LAST publication validation rejects incompatible input and cannot inherit
   across a new publication`: BOTH `checks==6`→`checks==1`, all source/GUID/new-publication
   assertions unchanged.
4. Same file helper `atLastR5`: add local expectedCheck=`repair and 3 or 1`; change its TWO
   `checks==3` predicates to `checks==expectedCheck`. Same production-boundary trigger and
   all test bodies/assertions. Repair remains3because it is deliberately NOToptimized here.
   No edits to the separate R2physical-repair case's3Check assumptions.

These are recoverable exact function/case blocks. The new full-final-source check replaces
the prior six/three repeated check sites, not coverage deletion. Snapshot/reversal proof
reconstructs all original bytes after these manifest operations. EVERYother old runner/helper/
SelfTests byte-frozen. An unexpected old-test failure stops for primary inspection before
any additional adaptation; do not secretly preserve obsolete per-property costs to make tests
pass. Private control tests must observe actual final source validation and cheap hot calls,
not just assertions about a new helper's existence.

### 5. Full validation, same-host profile and freeze

**Depends:**4. All16commands below serially to terminal completion. Full actual diff/allowed
inventory/protected bodies, native-runner adaptation reversal, refresh literal reversal,
README older suffix/root scoped reversal and final hashes. No reduced counts/timing cutoffs.
Same-host median bare LOCALCPU comparison on actual new source vs immutable preimage using
the profiling fixture with 5uncached/warm movements and burst; wrappers outside timed region,
setting controls NOTenabled. Primary owns versioned profile artifacts. Print actual operation/
tuple/guard/Copy/heap counts; counter thresholds are correctness/performance acceptance, native
FPS is separate. Freeze full scope for independent static review, then PRIMARY execution and
acceptance. Do not assume installed client or request old retests/new version/dump interviews.

## Files

Writer owns only6delivery targets plus TASKS U17a operational fields:

- `CraftArmy/Dashboard.lua`: scoped private permit/physical reuse/build; no unrelated refactor.
- NEW `tests/render_transactions.lua`.
- `tests/native_viewport.lua`: EXACTthree case/helper adaptation blocks above only.
- `tests/refresh_continuity.lua`: EXACTTWOversion literals only.
- `README.md`: currentstage/build/devcommand only.
- `docs/dashboard/README.md`: prefix only.
- `TASKS.md`: U17a run-state/piece/results only, history/settled scope unchanged.

PRIMARY owns PLAN/AGENTS/contract/profile/report/review/comparison artifacts. Agents artifacts-
read-only; new logs may go to separately assigned ignored output directory only. Freeze
Storage/ViewModel/Collectors/Core/Data/Knowledge/Commands/Details/SelfTests/otheroldtests/tools/
TOC/assets/schema and all saved roots. No runtime cache module/account-expansion work this stage.

## Tests

Numerical successful ordinary native path48/96 (ALLrequest+commit work, not failures/recovery):

- <=24Storage.Check per3-row cold ORwarm movement; <=128flatEqual calls, independent of setter count.
- Five uncached3-row moves <=100total root Check and <=2000actual widget calls (reject old~2700).
- Warm3-row move <=96widget calls, 0nativePaint/progress/estimate/palette/clock, no new cache walk.
- Source Active/Read/account builds/sort/acquisition/heavy copies/widget creation remain0.
- <=16pool slots/12destinations/3newbindings ordinary3-row movement/12jump; <=48Token/transaction.
- Physical tuples <=4096/widgets<=2048 across fixed16slots, no growth over long recycle sequence.
- Idle/no-op0paint/clock/source work; normal frame eligibility and source snapshots not declared0.
- Due/direct/pending/failure paths measured separately; full audits/formulas unchanged in this stage.

Fresh baseline15existing; final16:

```sh
lua5.1 tests/render_transactions.lua
lua5.1 tests/native_viewport.lua
lua5.1 tests/render_diff.lua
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

## Out of scope

No expanded/prepared row/account/view cache, scalar timer/new estimates, lazy-tooltip redesign
yet; no arbitrary weakening of stored data/write/confirmation scope, mappings/Fishing/guide/
capture policy, visual simplification/library/dependencies, installcopy/Git/releases/deploy,
new native dump/marker or accepted profession/refresh/Cooking retests. Broad native87/149
INCOMPLETE/all-rank/estimate accuracy unverified unchanged. No timing→FPS claims.

## Report back

Agent-handoff; update run-state and numbered statuses EVERYstop. Exact baseline/RED/GREEN/
unexpectedfailure chronology, byte scope/adaptation reversal/protected bodies/history/hash
freeze and operation/profile evidence. Explain entry/final display guarantee explicitly, not
old per-property certificate. No denied independent execution retry/bypass/reattribution;
platform review N/A (pure local Lua UI/tests/docs). Tests not native acceptance/install/Git.
