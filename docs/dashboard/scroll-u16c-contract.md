# U16c — Native viewport movement with bounded recycled rows

## Goal

**READY2026-11-20 — primary-settled experiment, one synchronous writer.** Separate native
wheel/drag movement from Dashboard rendering. Move retained rich rows through a clipped
native viewport, painting only entering/changed/invalidated rows. Keep widget memory and
movement work independent of account row count. Preserve visual bars/icons, actions,
tooltips, observed values, display-only estimates and accepted refresh continuity.

This is not a processing-free dashboard claim. Cold entering rows retain explicitly bounded
projection/calculation work; full refresh/handoff and due-timer source audits remain residual.

## Why

[PLAN](../../PLAN.md), latest U16 feedback/checkpoint/experiment decisions;
[TASKS](../../TASKS.md#u16c--separate-scroll-movement-from-dashboard-rendering);
[investigation](scroll-performance-investigation.md). User reports U16b “a lot better” but
still noticeable and explicitly asks to commit the fallback THEN experiment with movement/
render separation. More full-Render setter caching is not the selected architecture.

Local fallback `06ee43ed23922f52373992c2bee7413f62fb7a4b` is complete, NOT pushed. PRIMARY
verified15candidate hashes/175tracked paths/clean worktree immediately after committing;
evidence `artifacts/pre-u16c-checkpoint/`. Origin remains cfb72b5. Git approval consumed.

### Selected architecture and API evidence

Template-free native **ScrollFrame + bounded canvas +16recycled rich row frames**. No all-row
frame allocation, ScrollBox provider, third-party library/template/helper module or TOC change.
The existing renderer remains a real capability fallback, not a fixture-selected switch.

Pinned [Blizzard-generated ScrollFrame API](https://github.com/Gethe/wow-ui-source/blob/ab5cb850a3f65e742959e379c4689353a2f4549f/Interface/AddOns/Blizzard_APIDocumentationGenerated/SimpleScrollFrameAPIDocumentation.lua)
documents `SetScrollChild`, `GetScrollChild`, `SetVerticalScroll`, `GetVerticalScroll`,
`GetVerticalScrollRange`, `UpdateScrollChildRect`. Commit ab5cb850a3f65e742959e379c4689353a2f4549f
metadata is `12.1.5 (70961)`; PRIMARY fetched API and metadata separately. Architect read-only
recommendation also points to SimpleSliderAPI at that pin for existing slider methods and
[ScrollFrame reference](https://warcraft.wiki.gg/wiki/UIOBJECT_ScrollFrame?oldid=6930045)
for `CreateFrame("ScrollFrame")`, `OnVerticalScroll(self,offset)` and
`OnScrollRangeChanged(self,xrange,yrange)`. Treat protected/secret aspects/readbacks as guarded
failure boundaries. Only own unprotected UI; creation/reparenting outside combat.

Static signatures are not client clipping/callback/performance evidence. No upstream code
import or assumption about installed WeeklyKnowledge. Architect returned full recommendation
read-only in session ses_e09ba8c00ffen0S66Abl2437gA; prior write denial respected. PRIMARY
accepts/persists the design here, with clarifications explicitly included below.

## Run state

**READY at preparation; PARTIAL writer paused then scoped resume authorized below.** PRIMARY owns comparison packet
`artifacts/u16c-comparison/`; agent read-only. Actual pre-writer tree (fallback commit plus
planning changes), not just Git HEAD, is the comparison base. Capture before dispatch.
One serial implementer, independent full-scope review, then separately attributed primary
validation/acceptance. Experiment stays LOCAL UNCOMMITTED. No install/Git/native asks.

## Design — serial numbered pieces

### 1. Baseline and genuine native rejecting regressions

**Depends:** complete packet; TASKS READY. Inspect runner entry points before execution.
Verify packet/inventory/accepted U16b hashes. Run all14existing commands serially before
source edits. Add only `tests/native_viewport.lua`; private fixture may reuse old helper
definitions read-only, never rewrite them or add production test switches.

Two separate REDs against unchanged U16b must exercise production callbacks: (a) wheel/drag
must not reach Dashboard Render, (b) after3-row movement all9overlapping rows retain their
physical frames. A missing-private-helper assertion alone is not a rejecting regression.

Mock actual ScrollFrame child attachment/parenting, offset/range, synchronous callbacks only
when changed, configurable before/after-side-effect reentry/errors/delayed callbacks,
clipping/hit eligibility from viewport/canvas geometry, native nil-for-empty FontString,
instance/inherited method replacement. Fresh isolated namespaces for native/fallback cases.
Mocks are not native execution evidence.

### 2. Capability gate, bounded native canvas and pool

**Depends:**1. During creation, protected unnamed unprotected ScrollFrame creation and exact
required function checks (six methods above), ordinary child attachment/readback, zero scroll
offset and usable finite range after layout. Check creation owner before/after boundaries.
Unsupported/throwing/invalid setup selects legacy once, not repeated setup on every scroll.
Auto-select native when supported; no setting, slash command, SavedVariable or fixture/debug/
function-source/name detection. Schema1 uses legacy. Capability probe can occur before rows;
reconcile dimensions/range again when real viewport geometry is known.

Extract the existing row construction body into a private parent-parameter factory, preserving
controls/handlers/content. Legacy creates12physical rows exactly as before. Native creates
16once under the canvas; never create rich widgets while moving. Cache StatusBar textures
at construction for native use. `self.widgets` is the dense COMMITTED visible roster in
visible order (<=12); private pool owns16, plus <=16bounded slot/display records/maps. No
account-sized frame map. Empty view: visible roster empty, all slots hidden, geometry one row.

Geometry (zero-based logical offsets; one-based model index j):

- H=28, N=#rows, L=min(16,N); canvas height=max(1,L)*H<=448.
- Viewport height=min(12,max(1,N))*H, existing width/placement/outer layout.
- Local model-window base b in [0,max(0,N-L)]. Bound j anchors at -(j-b-1)*H.
- Committed offset o in [0,max(0,N-12)], native vertical offset (o-b)*H.
- Keep b while [o+1,min(N,o+12)] fits; otherwise b=clamp(o-2,0,max(0,N-L)).
- Rebase retained slots with frame anchors only, no content repaint. Slots outside the local
  canvas window stay cached but hidden. A target binding is never exposed outside its slot.

Whole rows only: existing integer rounding/clamping/slider one-row step, wheel3rows/notch;
no native smooth interpolation/fractional external wheel handler. Read back scroll/range.
Fractional, clamped-inconsistent, unsolicited or nonfinite/secret/throwing readback causes
guarded runtime fallback, not an ignored13th partial row. Accept synchronous acknowledgements
and delayed callbacks only when matching the currently committed owner/offset/geometry;
callbacks from retired geometry cannot mutate current state. No unaudited partial row.

### 3. Per-row painter and bounded physical binding ownership

**Depends:**2. Allocation: retain every target-overlap physical binding; next reuse an exact
valid offscreen cached row; then unbound non-target slots; else LRU non-target slot, pool
index tie-break. Never evict overlap. <=12new bindings/jump, <=3for ordinary3-row movement.
Four spare slots are recently exited cache, not eager prefetch/all-account prep.

Each <=16slot record: row/index; completed/context/evidence identities; GUID/id/generation/
family/token; binding generation; bounded static display state; complete Concentration cell/
epoch/provenance; actual dot/name/estimate geometry; physical-write epoch and LRU counter.
Projection contains only14cells/3gearroles/8Knowledgebars: final text/ratio/colors/visibility/
texture/atlas/rank/enchant/letter and geometry. No tooltip trees, source generations,
catalogues/saved-root/list copies. Reuse unchanged ViewModel `job.scrollEvidence`; detached
prepared-view provenance is NOT new live nested-source certification.

Private native row painter cannot call Dashboard Render, Storage Active/Read, builders,
sort/collection. On new/invalid binding derive bounded display state from detached row, apply
and restore ALL hidden/overridden properties. Fixed geometry/fonts in construction; changed
Knowledge tree layout only when needed. At most1text-width measurement per bound/restored
marked row; existing safe width fallback on error/invalid result. Native direct reconciliation
uses same content projection with changed/dirty-property application; no silent skipped reset.

Warm unchanged slot/source/display/clock/physical epoch: no row painter, estimate/progress/
palette calls. Viewport-relative alternating/selected background update is separate <=12,
not content paint. On overlap retain its current source-scoped displayed decorations.

Every native row/cell/tree handler additionally checks slot binding generation, membership
in committed visible roster, exact row/tree and no intermediate transaction. Recycle revokes
old owned hover BEFORE replacing row/tree; never dismiss a newer reentrant tooltip. Existing
ActionsReady/Details/lifecycle guards stay. Hidden cached slots cannot acquire action/hover
scopes or lend continuity. Source invalidation retires cached bindings before reentry.

### 4. Transactions, shared clock, refresh continuity and real fallback

**Depends:**3. Native QueueScroll/ScrollTo/wheel only enqueue movement; no Render. At most1
commit per dashboard frame callback. Wheel accumulates from latest queued wheel target and
cancels older drag target; drag keeps latest target. No-op no paint. Reentrant request waits
next callback, never recursive drain. Legacy dispatch/queue remains functionally unchanged.

Native owner captures build/render/movement/roster generations; rows/completed/context/frame;
source/fresh identity/collector serial+revision/store revision; options identity and <=16flat
scalar entries/current GUID; retained/publishing/job state; canvas/pool identity. Bounded
options snapshot checks own plain table (no metatable/nested traversal), <=16entries/scalars.
**Primary clarification:** unsupported options are a safe legacy-mode decline, NOT proof of
broken UI; never use them to weaken source guards or scan nesting. Ordinary source/data
drift is retained/rejected under existing safety, not labelled native API failure. Native
capability failure retirement is lifetime; schema1/unsupported-options decline can remain
legacy until a later valid data/layout reconciliation, no per-wheel setup retry.

Transaction: qualify source/context/destination; revoke old hover; assign <=16slots/<=12target
rows; hide unsafe recycled slots and bind only missing/invalid rows; reanchor on window change;
prepare target roster/paint entries privately; guarded native scroll+readback; revalidate all
target identities/provenance/tokens and owner; publish offset/roster/range/slider/lastPaint
under exact owner. Never expose intermediate actionable rows. Native callbacks observe busy
state, never mismatched content/action routing. <=48tokens covers entry+completion checks.

Every actual callback-capable/native boundary keeps scalar owner and appropriate existing
root/context validation BEFORE/AFTER, with owner rechecked after validation itself. Store
revision catches committed writes between calls. Final visible/combat checks; Hide/OnHide
immediately retire transaction. Do not introduce mutable-storage witness or remove audits.
Cold12-row jump is one atomic bounded transaction, NOT2ms-guaranteed/preemptible. No account
work moved to prepaint; build batching stays16steps/observed2ms or1clockless step.

Preserve U16b writeEpoch/lifecycle-finally/opaque-dispatch protections. Native: reject stale
entry before changing/clearing any state; entered operation advances physical epoch after
return OR throw. Only exact current successful owner seals records. Older resumed native/
lifecycle/wrapper continuation cannot clear newer rows/cache/queue/status; returning dirties
physical reuse, NEXT actual movement/paint must restore dirty visible slots. Up to12repaints
allowed on explicit dirty recovery, not counted as warm movement. Preserve transparent
self-only public wrapper behavior; no public/ambient movement permits inherited by nesting.

Shared native Concentration epoch:

- One clock on successful publication/direct Render; one on existing30-second due boundary.
- Entering rows use shared epoch clock, never new clock per notch. Warm no-due movement:
  zero clock/estimate/progress/palette calls. This explicitly differs from legacy per-scroll
  recomputation; all legacy tests/contracts remain on real capability fallback.
- Invalid/backward clock suppresses prediction independently of dot. Poisoned frozen estimate
  cannot revive by leaving/reentering; new successful observation/normal epoch can establish
  new provenance. Preserve formulas/N/A/full/zero/unknown/archive rules, no model mutation.
- Due timer uses final destination if movement coincides, single epoch/no catch-up. Existing
  full selected-source audit remains: <=12Active reads, one shared clock, only visible changed
  Concentration properties; no Dashboard Render/static row painter/account scan. Cold entering
  binding may paint its cell once at that epoch, not twice.

Keep full `prepareContinuity`, provenance/selected-record/catalogue audits and R04 successful
nil FontString handling. `lastPaint.entries` must describe EVERY committed visible row (not
pool order/old viewport). Offscreen cache never lends. Refresh/lifecycle invalidates offscreen
records before reuse. Ordinary unchanged pending refresh freezes dot/cyan/approximate label,
no gratuitous reset. Signalled successful observation uses existing guarded coherent scalar
cell replacement once from new provenance/shared handoff clock: never old cyan over new blue.
Pending actions/hovers historical. Pending movement away revokes continuity, historical rows
observed-only/no dot/no prediction; don't invent fresh audits to bless pending scrolling.
Cancel/hide/drop/failure preserve cleanup/retry. Direct public native Render remains data/
layout reconciliation with full appropriate validation, not a movement dependency.

Runtime API/geometry failure: retire native for Dashboard lifetime, cancel owned requests,
revoke reuse/continuity and retain safely. Guarded migration reuses12of16existing pool frames
under regular legacy viewport (no second rich pool); remaining4hidden/inert. Reparent/anchor
outside combat; if unsafe/combat/failure prevents migration, hide unsafe content and give
retry status. No wrong-row actions or false success. No setup retry each wheel. Setup failure
chooses legacy immediately. Data/source rejection follows normal fail-closed lifecycle rather
than pretending UI capability broke. Failed older operation cannot retire newer publication.

**Fallback preservation boundary:** row-factory extraction and explicit native dispatch/
invalidation hooks may move shared code; legacy behavior/math/guards/epoch semantics must be
preserved and all old functional tests frozen. Full selected-source audit/provenance functions
and R04 normalization unchanged except necessary visible-roster interface use; no relaxing
eligibility or old failure expectations. Stop for primary on unexpected failure/design gap.

### 5. Native safety corpus, scoped build/docs

**Depends:**4. Build `0.2.0-mvp+u16c.1`; refresh runner ONLY2old build literals updated. Add
Shift-only native-mode status line `Scroll path: native recycled viewport`, BEFORE the existing
exact build line. **Primary amendment2026-11-20:** legacy fallback preserves the existing V01
diagnostic content/order/count byte-for-byte except the already authorized build literal; do
NOT add a fallback path/reason line. Native path detail only is sufficient transparency; no
capability-dependent legacy test adaptation. Normal title/layout unchanged, no marker interview.

New runner must substantively execute native mode, not merely test legacy fallback:

1. Empty/1/12/13/16/48/96/large views;16pool/12visible/448canvas bounds and clipped hit eligibility.
2. Ends/snap/rebase/rapid reversal/jumps; notch bursts/drag latest/wheel cancels drag/coalescing.
3. Cold/warm/cache hits; all overlap frame identities preserved, <=3entering on3-row movement.
4. Timer coincidence/shared clocks/due destination/no static painter on warm/timer/no catch-up.
5. Full14cell/8tree/3gear native-vs-legacy surface at SAME explicit epoch; normalize only
   viewport coordinates/frame identities, never absent content/clock policy differences.
6. All13professions, Cooking warning/filter, Fishing pending, N/A/unknown/stale/archive;
   class/current dot/selection, normal gear hover/Shift diagnostics and all hover ownership.
7. Nil GetText vs exceptions/invalid types, including reentry after nil.
8. ACTUAL Collectors requested/observed handoff, both event/frame orders; frozen pending,
   coherent renewal/zero gain, failed provenance, pending scroll observed-only.
9. Root/source/context/options/GUID/freshness/revision/token/row/binding/roster drift;
   corrupt compact/raw nested catalogue with unchanged tokens still rejected at full audits.
10. Setup/method/readback/range/reparent/reset/painter failures, nonfinite/fractional/external
    offset and delayed native callback; lifetime fallback/no per-wheel setup retry.
11. Same/new-build/hover/queue/source/Hide reentry before/after new boundaries; old physical
    native/lifecycle/opaque continuation AFTER newer publication, NEXT real move restores.
12. Saved-root/freshness/row/token graph unchanged and zero UI-movement acquisition.

Do not alter old tests/helpers/SelfTests to make new mode pass. Root README scoped current
experiment/build/residual/new command; dashboard README new prefix, old suffix byte-exact.

### 6. Full serial validation, preservation and frozen delivery

**Depends:**5. All15commands below to terminal completion; no reduced counts/cutoffs. Compare
actual pre-writer packet and fallback commit: exact allowed inventory; protected hashes;
refresh TWO-literal reversal; Dashboard README old suffix; icon/history preservation;
full actual diff and final hashes. Freeze delivery for independent full-scope static review,
then separately attributed primary executions/profile/acceptance. No reset/checkout rollback;
checkpoint reference is not permission to discard work. No commit/push.

## Files

Implementer owns only:

- `CraftArmy/Dashboard.lua`: private viewport/factory/pool/painter/transaction/epoch integration,
  necessary native lifecycle/hover dispatch, build and Shift-only path. No unrelated refactor.
- New `tests/native_viewport.lua`.
- `tests/refresh_continuity.lua`: exactly2build-literal replacements u16b.1→u16c.1.
- `README.md`: current experiment/build/residual/dev command only.
- `docs/dashboard/README.md`: prefix only; whole old content byte-exact suffix.
- `TASKS.md`: U16c execution statuses/run-state/results only, historical sections untouched.

PRIMARY owns PLAN/AGENTS/this contract/investigation/review and comparison artifact writes.
Freeze ViewModel/Storage/Collectors/Core/Data/Knowledge/Commands/Details/SelfTests/other
runners/tools/TOC/schema/assets. No helper module or manifest change. Snapshot all other
project files, don't reinterpret unrelated work. No active parallel writer/check jobs.

## Tests

Normal successful movement (failure/dirty recovery explicitly separately measured):

| Metric | Ceiling |
| --- | --- |
| Rich rows / visible whole rows / canvas height |16 /12 /448units|
| Committed movement / native frame callback |1|
| Pool / destination inspection |16 /12|
| New content bindings |12/jump;3/ordinary3-row move|
| Dashboard Render / Active / Read during movement |0 /0 /0|
| Row/build/iterator/sort/acquisition / heavy graph copies / new widgets |0 /0 /0|
| Width measurements |1/new or restored marked row|
| Warm unchanged binding painter/clock/estimate/progress/palette |0each|
| Rebase anchor changes |<=16 ClearAllPoints/SetPoint pairs|
| Timer |<=12cells /1clock /<=12existing full Active reads|
| Warm widget-method calls (including queries) |256|
| Other successful movement widget calls |256+1024*K, K=new/epoch-dirty rows<=12|
| Root Check |2*measuredWidgetCalls+256|
| Active-token checks |48/transaction|

Print actual cold/warm/burst/drag/timer counts including Check/widget/token/bindings; compare
48/96 rows at equal view state. Conservative ceilings are not expected timings/native proof.
Setup/account build outside measured scroll, no hidden warmup/source expansion per request.
Request coalescing work also bounded; do not hide work by measuring only final setter.

Fresh baseline14existing commands; final15serial commands:

```sh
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

Old fixtures naturally lack native capabilities, so remain genuine legacy coverage. They
do NOT replace new native-path safety corpus. Native output/smoothness/latency unverified.

## Out of scope

No library/ScrollBox adoption/all-row widgets, visual simplification, new model math/sort/
filter/capture policy, mutable-source certificate, Storage/schema changes/audit removal,
profession/enchant mapping/Fishing activation/guides, new dumps/screenshots/marker or accepted
refresh/Cooking/profession retests, purchases/gear, install/copy, Git mutation/release/deploy
or child agents. R04/P04 focused acceptance stays complete; full native87/149 INCOMPLETE,
all-rank costs and estimate accuracy unverified. No native smoothness completion inferred.

## Report back

Agent-handoff envelope plus durable TASKS update at EVERY stop: piece status, done/blockers/
exact resume point; exact baseline/RED/GREEN/failure chronology; native vs fallback paths;
actual cold/warm/burst/drag/timer/pool/canvas work counts; API assumptions/fallback outcomes;
full diff/final hashes/protected/reversal/history/icon proofs. Unexpected old failures stop
for PRIMARY before adaptation. No independent denied execution retry/bypass/reattribution.
Implementation/test success not independent review, native acceptance, install or publication.

### Primary scoped resume amendment2026-11-20

Writer ses_e07c1e3dbffexI1dlI4OeW8D90 completed baseline14 and two substantive REDs; partial
source passes2native smoke cases. Mandatory interim legacy refresh check59PASS/2FAIL: exact
V01 Shift tooltip expects existing four lines/build last, new unconditional path adds fifth.
Writer correctly stopped without adapting frozen tests. PRIMARY inspected exact tests929–991
and source; no runtime correction by primary. Resolution above narrows diagnostics only:
native-only path before exact build line, legacy unchanged. Old tests STILL frozen except
two build literals. No guard/test expectation weakening, no extra source files authorized.

Resume SAME sole writer at piece2, then3–6, not final validation prematurely. Remove temporary
debug.sethook/helper-string SETTLE tracing from NEWrunner. Remaining native guard/fallback/
epoch/reentry/coherent handoff/clock/bounded inspection/corpus gaps in TASKS are mandatory,
not accepted by smoke. Preserve original packet/preimages, capture amendment separately.

### Primary review-correction contract2026-11-20 — pieces7–9 READY

First frozen writer all15PASS is NOT acceptance. Independent full review F1–F5,
[report](scroll-u16c-review.md). Same writer/same five delivery targets/TASKS operational
fields; no old-test changes beyond two literals. PRIMARY read-only source inspection accepts
all5corrections. No other architecture/file/policy authority.

**7. Rejecting regressions, depends6/review.** New native cases against current frozen source:
F1 poisoned successful replacement physically hides cyan/~label, dot stays, no revival until
valid successor. F2 newer input from pretransaction IsShown AND qualification reentry commits
next frame without loss. F3 two committed geometries then retired delayed offset/range messages
don't retire healthy state. F4canvas/viewport/slot Hide before/after errors inspect ALLoriginal
pool/ancestor visibility incl reentry/newer-owner. F5positive letters/full surface then actual
recycled-frame clearing. Capture genuine RED chronology; F5 may initially pass positive runtime
but must reject omitted native Tool-letter painting in a NEWtest sensitivity probe (no production
switch/legacy oracle weakening); restore probe before freeze.

**8. Exact corrections, depends7.** F1 clear poisoned replacement painted state so the changed
entire Concentration cell applies immediately; poison sticky until eligible new successful
observation, dot independent (legacy policy unchanged). F2 private monotonic input-request
serial at qualification ENTRY; older resumed qualification cannot replace newest request.
Commit adopts deferred compatible pretransaction-owner request as well as exact operation-
parent request: same source/db/freshness/serial/revisions/options/scalars/GUID/build/render/
rows/completed/lifecycle/viewport/pool, only this transaction's expected movement/roster
increments may rebase. No adoption across failed/newer publication; next callback, no recursion.

F3callback messages are hints, NOT physical state certificates. At rest guarded ACTUALcurrent
offset AND range readbacks versus current committed expected geometry are authority; finite
retired mismatched payload with healthy exact readbacks ignored, not allowed to retire/mutate
current publication. During owned transaction validate numeric payload safety/exact boundary
owner; FINALmandatory readback validates committed geometry (intermediate layout ACK needn't
equal future target). Nonfinite/secret/throwing reads, REALphysical mismatch/fractional offset,
replaced methods/failed owner fail closed. No unbounded ACK history or reduced final guards.
Test delayed messages from >=2geometries and physical drift independent of payload.

F4retain original pool/roster ownership throughout failure containment. BEFOREemptying roster
attempt independently guarded alternative viewport Hide and ALLretained physical slot Hide/
decoration demotion; if necessary guarded Dashboard Hide as last ancestor containment. Exact
owner before/after EACH effect, never clear newer publication. One Hide error cannot prevent
other safe attempts; stop painting/actions and explicit unavailable status, never false migration
success. Verify effective ancestor visibility every original frame incl before-side-effect
throw/partially reparented slots; no vacuous empty-roster assertion. F5valid fixture-only
positive Tool stats use existing definitions/evidence, explicit recognized crafting+gathering
letters in same-epoch fullsurface, physical-slot clearing on unknown/empty/N/A. No production
stat/enchant mappings, old fixture/test changes or normal UI redesign.

**9. Final15/preservation/refreeze, depends8.** Updated native corpus +all14existing commands
SERIAL to terminal completion; work ceilings/request counts/protected bodies/full diff/hash
freeze. Preserve first freeze/report as history; revised five hashes/diff to PRIMARY for full
independent re-review BEFORE separately attributed primary validation/acceptance. No writer/
check job active at amendment; no Git/install/native asks.

### Second review correction2026-11-21 — pieces10–12 READY

Full second review clears F1/F3/F5 statically; R1(F2)/R2(F4) block acceptance. Same files,
frozen oldtests/guards; [review](scroll-u16c-review.md). No primary source/test edits.

**10. Genuine REDs, depends9/review.** R1queue9 from LASTpublication validation while movement3
commits: next frame9, onecommit/frame, incompatible/new-publication cannot inherit. R2initial
canvas Hide reenters actual Refresh/new publication; old Hide resumes effect AFTER publication,
normal return OR throw. Include alternative ancestor/partly reparented cases. Preserve newer
rows/completed/context/status/queue; gate false-ready interactions; REALnext movement repairs
effective ancestor visibility/owned hover/selection or remains explicitly unavailable. Inspect
ALLoriginal pool, not empty roster. Keep54cases; record REDs before runtime fixes.

**11. Exact fixes, depends10.** R1final callback-capable validation BEFORE reading latest
queued/adoption snapshot. Adoption/publication tail uses private bounded scalar/flat-options
identity comparisons only, no intervening source/native/callback-capable validation; KEEPfinal
source/owner validation. Exact prior compatible-owner predicate/current input serial retained.

R2persistent private pending-migration/physical-dirty flag BEFORE first retirement callback.
Disabled is capability choice, NOT completed migration. CURRENT Render/actions/hover/input
gate unsafe physical state, not legacy-ready until12frames parenting/anchors/membership and
fallback ancestor visibility validated. Bound recursion: busy older migration may defer newer
reconciliation explicitly unavailable, never bless readiness/strand repair. An entered OLD
migration returning/throwing after new publication may mark physical reuse dirty/pending ONLY;
do not erase newer data/completed/queue/status or apply old Retain. CURRENTowner bounded
physical reconciliation reuses same16pool/12legacy frames/regular fallback viewport, shows/
validates that ancestor as needed; NEVER reopen explicitly hidden Dashboard. Recovery of newer
view is NOT old lifecycleRetain: preserve source publication/selection/status/exact compatible
queued input. If impossible/combat, safe explicit unavailable/actions disabled, not false ready.
Initial still-current capability failure may follow original Retain policy. Every before/after
root/owner/finally protection and independent containment remains. No native setup retries/
second rich pool/audit cuts/collector or build restart. Failure recovery remains residual work.

**12. ALL15/proofs/refreeze, depends11.** Serial full native+14existing checks, counts/bounds/
preservation/full five-target diff/hash freeze. Prior two freezes/reviews immutable history;
independent FULLre-review BEFORE separate primary acceptance. Same buildu16c.1/scope/no Git/
install/native asks; no primary assigned-file edits during writer.

### Third review correction2026-11-21 — pieces13–15 READY

Third FULLreview R1/R2sequences cleared statically, R3missing paint-cache/R4missing layout
block readiness ([report](scroll-u16c-review.md)). SAMEwriter/files/frozen bodies/tests/build.

**13. Genuine native REDs, depends12/review.** Recover actual superseded migration; IMMEDIATELY
ordinary Refresh before click/selection/Render/timer: dot/cyan/~label remain physically frozen
through pending work. Verify eligible provenance/complete visible entries, ineligible/archive/
unknown/unsafe clocks never lend. Also grow filtered6→48, shrink48→6, empty/single/12boundary
and filter/sort changes in actual newer publication during retiring normal/throw Hide. After
current repair compare COMPLETEouter/frame/viewport/selection/footer/scale/thumb/slider/range/
sort/empty/action state +row surface with genuine legacy at SAMEepoch/view/offset/options.
Don't normalize missing controls/geometry away or add a masking extra Render. Preserve70cases.

**14. Exact fixes, depends13.** R3private cache candidate from ALLrepaired visible binding paint
records, exact final db/completed/rows/options provenance/identity/eligibility/token/fullselected
source audits. Seal lastPaint ONLYsame successful final current source owner, after final
reentrant validation/physical completion, before readiness clears. Keep current row count/order/
offset/paint geometry and active-only lending, no offscreen entries. Poisoned/N/A/archive/
unknown/failed-provenance values cannot gain certificate; failure/new owner never lend candidate.
Reuse existing bounded nativeRepair full audits (<=24selectedActive), no extra account job.
Don't alter prepareContinuity/R04/audit bodies or normal math/policies.

R4current physical recovery includes bounded complete layout/header/control reconciliation
for CURRENTview, not just viewport. Reuse exact existing Layout semantics via guarded adapter
that targets replacement fallback viewport privately until publication; no recursive Render or
temporary unowned replacement of public roster/viewport. Guard every actual method/screen query/
wrapper continuation. Reconcile outer dimensions/scale/visibleRows/selection placement, headers'
sort indicators, scrollbar dimensions/minmax/step/value/thumb/enable/visibility, canonical range
text, empty/selection/footer states. All fixed14headers/3footer/16pool/12rows only, no modelbuild/
source acquisition/account traversal. Preserve current newsource/selection/status/queue and
explicit Hide; physical finally protections over supersession remain. Finalvalidation precedes
latest request/adoption/cache/publication tail with NOcallback-capable code between snapshot
and commit. Recovery failure explicitly unsafe; no false ready or partial cache/UI publication.
This is full recovery reconciliation residual cost, NOT added to ordinary native movement.

**15. ALL15/proofs/refreeze, depends14.** All15serial terminal commands/counts/protected/reversal/
READMEhistory/full actualfivehashdiff; preserve previous3freezes/reviews as history. Independent
FULLreview then separate primary validation. No scope/oldtest/Git/install/nativeask expansion.

### Fourth review correction2026-11-21 — pieces16–18 READY

R3/R4statically cleared by fourth FULLreview; R5oldoffset no-op during in-flight target
still blocks ([report](scroll-u16c-review.md)). Samefiles/frozen oldtests/build/source guards.

**16. Genuine REDs, depends15/review.** Native0→3, LASTpublicationguard direct/drag input0,
commit3then0followingcallback, neverrecursive. Recovery0→9 LASTrepairguard input0 commits9
then0nextcallback. Also pretransaction/dequeued-before-entry and wheel return-to-oldoffset,
incompatible/newpublication rejection; retain trueidle zero-paint/clock/source work no-op
and normal queued-but-NOTdequeued cancellation. No maskingRender; actual production callbacks.

**17. Exact R5fix, depends16.** Idle target==committed may cancel ordinary not-yet-dequeued
queued movement. It is NOTidle while frame callback has dequeued an older request or any
native movement/physical repair is entered/preparing another target. Reuse existing private
`updateBusy`/`nativeBusy`/migration operation ownership to distinguish this interval (no
account work/newclock/public flags); retain newly qualified exact-owner target even when it
equals oldcommitted position. Existing monotonic serial/adoption handles publication changes;
latest request waits next frame, no recursive drain/inheriting retired source. If a separate
bounded in-flight token is necessary it must clear in exact-owner finally on normal/error/
supersession without clearing newer operation/request. No changes to full guards or legacy
idle contracts, no new callbacks between lastadoption snapshot and commit. No generic removal
of the no-op optimization; trueidle remains no paint/math/read.

**18. Final15/proofs/freeze, depends17.** All15serial terminal checks, bounds/protected/reversal/
full actualdiff/fivehashfreeze; all prior four freezes/reviews immutable. FULLreview before
separate primary acceptance. Scope/oldtests/u16c.1/Git/install/nativeasks unchanged.
