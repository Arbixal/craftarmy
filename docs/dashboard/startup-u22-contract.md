# U22 — one-shot startup fallback recovery

PRIMARY settled source revision2, 2026-11-27, under user's startup-fix request.
Amendment1 below settles recovery-only clock admission; original revision2 is preserved.
Amendment2 below resolves independent review F1; previous candidate/evidence remain frozen.
Research checkpoint2 is frozen separately; this contract authorizes no native API diagnosis.
TASKS U22 retains the seven-task queue, exact current checkpoint and acceptance gates.

## Chosen recovery

Use a **one-shot next-dashboard-frame saved-view rebuild through the existing production
Refresh/StartBuild path**. Do not clear retained to pretend the failed view is ready. Do not
modify nativeFallback, nativeRepair, native capability checks/readbacks or rendering safety.
The failed native instance stays permanently disabled. Rebuild from the same saved handle;
no Scan/Request/acquisition, saved write, collector revision bump or forced profession action.

Arm only at the existing incremental source-publication boundary, after its failed Render
returns and `publishing` has cleared under the still-current completed source. Capture the
native instance BEFORE Render only if it was enabled and Render was the production method.
Arm only if that exact native instance is now capability-retired/disabled and successfully
migrated, with no pendingMigration/physicalDirty/migrating/unsafe/operation/nativeBusy state;
Render returned false; same completed/rows/context/options/source still qualify; retained is
true with the capability fallback's default presentation. Genuine unsafe-source rejection,
unsupported-options decline, failed physical migration, ordinary retained/pending builds and
already-disabled legacy paint failures must never arm recovery. Native cannot be re-enabled,
so this transition is at most one attempt per UI instance; replacement legacy failures cannot
arm another attempt. Healthy native/genuine legacy/publication/timer controls stay unchanged.

## Ticket, consumption and cancellation

Add private forward locals `startupRecovery`, `startupRecoveryTick`, `productionRefresh`,
`productionStartBuild`. A ticket captures build/render/write epochs, scrollRequest/offset,
native/frame/viewport/roster, completed/rows/context, options reference plus its flat primitive
values, DB/freshness references, collector serial/revision and source revision, and production
Refresh/StartBuild identities. No source/UI object is modified by arming the ticket.

Process it at the start of the existing dashboard OnUpdate, after updateBusy is set, before
native/legacy dispatch. No ticket means just the branch, no allocation/query/extra work.
Consume the ticket **before any callback**, even on rejection/throw. Do not overwrite a newer
ticket on unwind. Under pcall validate all captured identities/generations, exact context
reference/options/value/source qualification (`matches`), disabled/migrated physical flags,
completed non-building/non-publishing retained state and presentation, shown frame and known
noncombat. Recheck cheap ticket ownership after each callback-capable validation and before
calling Refresh. A hover before consumption need not cancel the rebuild; snapshot hover at
consumption and reject reentrant hover/newer-owner changes during qualification. A changed
scroll request/offset or write epoch cancels the old ticket. Do not reuse an ambient owner.

**PRIMARY Amendment1 — recovery clock admission:** after shown/noncombat qualification,
before entering Refresh, call the existing `collector.Now` once under pcall. Recheck current
ticket ownership after that callback and after protected `C.Integer(now,0)` validation.
Only a successful integer epoch >=0 permits the automatic rebuild. Missing/throwing/
nonfinite/negative/fractional time consumes the ticket and leaves the retained view gated;
no automatic Refresh/job is entered or retried. No saved observation or normal Refresh/
StartBuild clock policy changes. A later loss of time INSIDE the ordinary rebuild still
uses its existing observed-only/no-cyan semantics; it is not a prediction or unsafe-source
certificate. Test that boundary separately, without imposing global clock gating.

**PRIMARY Amendment2 — F1 captured-scope qualification:** the consumption current() predicate
must include LIVE same-handle source revision and exact captured primitive option values,
not merely identity/epoch/context revision fields. Capture the unchanged S.Revision function
identity in the ticket at arming; refuse a replaced reader. Keep reference/epoch/owner checks
as a cheap internal predicate. In current(), first check that predicate, query the captured
pure S.Revision accessor, then recheck owner/reader identity and revision equality. After the
query, compare BOTH live options and context-options to q.values using bounded raw iteration/
rawget (plain tables, no metatables, max16keys). No options-helper/metamethod/collector/native
callback follows those final primitive comparisons; finish with cheap owner checks. The
unchanged Storage.Revision accessor is a pure private-handle lookup, not a native callback;
do not wrap/modify it, add a storage API or introduce recursive/unbounded requalification.

Use that stronger current() at every existing consumption boundary, including after visibility,
combat, collector.Now and C.Integer, immediately before Refresh. Same-reference option value
changes and same-handle Storage.Apply must reject the old ticket even if collector identities/
epochs did not change. Preserve newer state; no automatic Refresh/job/cleanup/idle retry.
This stays recovery-local; no global source/Render/timer/Storage policy change.

Only call the exact original production Refresh when both public Refresh and StartBuild
still equal their private production references. Conservative refusal on wrappers is required;
do not bypass opaque callbacks to force recovery. Capture originals after their definitions.
Existing Refresh/StartBuild performs GUID capture, full source/context/build/scheduler audits,
physical legacy painting and normal publication. Its successful result, not the ticket,
restores estimates/dot/hover/action eligibility. After entering this rebuild, skip the rest
of that dashboard frame. Qualification or call failure must not Retain/clear/change a newer
owner; never retry the consumed ticket. Hidden/combat/invalid contexts stay fail-closed and
may still recover through existing explicit Refresh/reopen behavior.

Clear pending tickets in DropCompleted, Refresh entry, and accepted Retain/StopBuild entry
(after their existing owner check, before callbacks). Thus explicit source/lifecycle actions,
hide/cancel and newer Refresh win. No automatic job loop or changed old timer cadence.

## Exact file and source boundaries

`CraftArmy/Dashboard.lua` ONLY:

1. Loaded marker to `0.2.0-mvp+u22.1`.
2. One private forward-local declaration immediately before existing `local native,...`.
3. `startupRecovery=nil` at DropCompleted and Refresh entry, and after existing Retain and
   StopBuild owner qualification. No other lifecycle semantics change.
4. OnUpdate ticket branch between `updateBusy=true` and existing `if nativeDispatch()`.
5. `productionRefresh=self.Refresh` immediately before StopBuild definition.
6. Source publication window from the new `local startupNative=` immediately before existing
   `local rendered=self:Render()` through (excluding) existing footer-success `if rendered~=false
   and not self.retained then`: capture enabled native/production ownership, original Render/
   publishing/context guards, and conditional ticket arming. Preserve all existing statements.
7. `productionStartBuild=self.StartBuild` and private `startupRecoveryTick` definition immediately
   before Toggle definition. No other production function/helper/body changes.

`tests/refresh_continuity.lua`: exactly its two loaded-marker u21.1→u22.1 literals.
NEW `tests/startup_recovery.lua` and `docs/dashboard/startup-u22-delivery.md`; new numbered
U22 writer artifacts. Old tests/SelfTests, all other production, U21 tuple optimization,
guards/ledger/native code, PLAN/README/AGENTS/config/tool/media and frozen research protected.
An inverse audit must restore the actual dirty/new source preimage exactly. Stop if these
regions or marker-only adaptations are insufficient; never weaken old assertions ad hoc.

## Rejecting regression corpus

Use helper-only existing fixtures with new isolated startup setup. No old testcase executes
to seed data. Test optional sole `--baseline` loads only Dashboard from source-phase preimage,
never copies it over production. Production bodies stay unmodified; callback/widget faults
are fixture-only. Use identity-preserving debug hooks, not public Refresh/Render wrappers,
to count automatic jobs/Refresh attempts. Keep exact independent destination assertions.

- Genuine baseline RED: four successfully migrated capability variants (one-shot/persistent
  publication throw, stale/deferred range), both48/96, first initial retained state then
  ordinary frame and bounded build-driver settlement restores ready LEGACY without calling
  Refresh/Scan/Request in the fixture body. One automatic attempt, two source builds total;
  persistent native fault remains installed and uncalled after retirement. Observe one
  GUID-qualified dot/two eligible cyan extensions at offset0, correct observed values,
  normal+Shift full cell/eight-tree hovers and exact legacy surfaces. Movement3/back0 and
  idle300 preserve source graphs/tokens and U19/U21 physical/budget/flat-ledger guarantees.
- Healthy native, initial probe-decline/genuine legacy, already-retained/pending source and
  failed migration/unsafe source: no inappropriate automatic attempt. Do not normalize raw
  native/legacy hidden-width differences. Compare auto recovery to independent same-clock
  ready legacy and explicit-refresh oracles; predictions never save/sort/drive attention.
- Ticket cancellation: Refresh/Retain/StopBuild/DropCompleted/hide, source/fresh/serial/revision/
  source token, options reference/value/GUID, rows/completed/context, viewport/roster/frame,
  scroll/offset/epoch and wrapped Refresh/StartBuild. Deliberate fixture mutation is separately
  attributed; no unexpected saved write or stale restore. Invalid clock/scheduler/legacy paint
  errors stay fail-closed, consumed once, no retry in idle300; explicit safe recovery still works.
- Amendment1: the existing nil-clock gated-state assertion stays intact; its automatic-attempt
  count changes from1to0 because clock rejection now precedes Refresh. Add preflight domain
  and clock-callback/reentrant validation controls (including throw/newer job/hover/source),
  and a separate later-clock-loss observed-only control. No unrelated assertions are relaxed.
- Amendment2: genuine pre-F1 REDs use optional sole `--pre-f1`, loading ONLY Dashboard from
  immutable `artifacts/u22-comparison/writer/run-24/CraftArmy__Dashboard.lua.snapshot`. Normal
  execution stays independent of ignored artifacts. New negatives mutate (a) live option
  primitive values in place and (b) saved observations through same-handle Storage.Apply during
  visibility/combat/clock/integer-validation callbacks, both sizes and return/throw paths.
  Include an actual fixture Now callback as well as hook-driven boundaries; assert mutation
  fired without reference/epoch changes being the rejection reason. Require zero old automatic
  Refresh/jobs, preserved updated options/token/graph and no300idle retry. Separately reject a
  replaced Revision reader. Keep all old assertions/control cases; no normalization or weakening.
- Consumption reentry/throw at visibility, combat, Check/Revision/options/context boundaries:
  newer source/job/paint/selection/hover/input survive, no old cleanup/publication/second job.
  Test native first failure during incomplete/retained state and genuine unsafe-source
  rejection separately from capability-only successful migration. No flag-clear shortcuts.

## Checkpoints and full validation

Checkpoint4: new corpus baseline RED, narrow source change, focused GREEN and preservation;
return PARTIAL,4/7 complete only when all in-scope requirements pass. No full-suite batch yet.
Checkpoint5: **full20** = new startup runner + all19 U21 commands, in exact order. Four independent
batches of five commands, return after EACH batch for main-conversation passed/20 update.
No source/test edits during batches; failure stops, preserves logs and returns for primary
scope/correction. No reduced stress/coverage. Mark task5 complete only at20/20.
Checkpoint6: delivery/evidence/freeze, then stop before review. Task7: independent FULL STATIC
review, persist gate, then separate PRIMARY full20 (same four batches) and local acceptance.
After F1 correction rerun ALL writer full20 in the same four checkpoint batches, update delivery/
freeze, then SAME verifier FULL re-review (not F1-only) before PRIMARY full20. Prior PASS stays
old-candidate evidence, never validation of changed bytes.
Independent executable denial remains NOT RUN. No platform change: local Lua/tests only;
platform review N/A. No native check/capture, installation, dependency or Git/release authority.
