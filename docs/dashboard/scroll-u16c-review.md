# U16c — Independent review

## First full-scope review2026-11-20

Reviewer `ses_e071b36fcffeUGWyc6TKfbmB0L`: **COMPLETE / CHANGES REQUIRED**. Read entire
contract/amendment, TASKS chronology, all1969lines of actual five-target diff, native corpus
and surrounding code. Base: actual pre-writer tree at local fallback06ee43e plus planning,
not HEAD-only. Frozen113487byte diff SHA256
`77fcc08fd3091cc22f28c2724d126fd9b87335a63b6e1a3d953bcbf9a0e8e254`;
five identities in `artifacts/u16c-comparison/review-target-hashes.json`.

Independent execution/reproduction/hash/preservation/post-review Git comparison NOT RUN;
prior denial respected, no retry/bypass/reattribution. Writer all15PASS stays writer-only.
PRIMARY reconfirmed five hashes/full diff/inventory/protected/preimages before review.
Platform review N/A (local Lua UI/tests/docs, no hosting/workflows/deployment).

## Blocking findings (first frozen line numbers)

### F1 — Medium: poisoned replacement remains physically painted

Dashboard1558–1567/1688–1692: after positive-gain successful handoff replacement, set clock
before its observation and native Render while pending. Private gain/estimate flags clear,
but replacement.painted=true skips physical cell update: cyan/~label remain. Legacy explicitly
clears painted2193–2197. Correct cell invalidation/update without removing dot; native
equivalent of collection_continuity585–590 must assert immediate physical suppression and
no revival until eligible observed successor. No model math or provenance weakening.

### F2 — Medium: reentrant input before transaction is lost

Dashboard1920–1924/2017–2041: queued3, enqueue9 at frame IsShown before transaction. New
request parent=nil/old movement generation; commit3 adopts only operation-parent requests;
next tick drops9 as stale. Nested input during nativeMove qualification can also be overwritten
at1974. Current test only enqueues inside SetVerticalScroll after entry. Preserve newest-request
ordering through qualification/pretransaction boundaries, next-frame commit/no recursive drain,
with exact same source/build/options/GUID ownership. Add separate rejecting sequences.

### F3 — Medium: retired delayed ACK disables healthy viewport

Dashboard1734–1754: delay callbacks, commit3 then6 before delivering first ACK. Rebase changes
local vertical84→56; old84message compared to newest expectation triggers lifetime fallback
even while actual readback matches current geometry. Distinguish stale message from changed
physical state; old callbacks cannot mutate/retire healthy current publication. Extend beyond
single still-current ACK. Keep real unexpected/fractional/nonfinite physical drift closed.

### F4 — Medium: failed fallback can leave decorated frames visible without roster

Dashboard1472–1473/1506–1512: canvas Hide throws BEFORE side effect; migration aborts before
viewport Hide. Cleanup repeats same failing canvas Hide, clears widgets then Retain; demotion
sees none, original decorated dot/cyan rows may remain visible. Existing assertions iterate
empty resulting widgets and are vacuous. Keep pool ownership during guarded alternative
ancestor/slot containment; don't discard roster first. Test before/after failures, ALLretained
frames + ancestor visibility, not only postfailure roster; preserve reentrant newer owner.

### F5 — Medium: no positive Tool-letter surface/recycle coverage

Native runner91–108/450–474: secondary fixture lacks toolStat; inherited crafting packs have
ambiguous multi-stat positives, so letters absent. Surface includes statLetter but never
positive state; collector cases also don't assert it. Add valid positive intrinsic Tool-letter
fixtures, explicit presence/full same-epoch native-vs-legacy comparison, then actual recycling
into unknown/empty/N/A states proves clearing. Old fixtures frozen/no production mappings.

## Primary disposition

All5findings block acceptance; PRIMARY read-only inspection accepts corrections, no primary
source/test edits. Return same writer scoped pieces7–9 under contract/TASKS. Fresh full
independent re-review and separately attributed primary validation follow corrected freeze.
Native clipping/latency/smoothness/estimate accuracy unverified. No Git/install/native asks.

## Second FULL-scope review2026-11-21

Same reviewer COMPLETE / **CHANGES REQUIRED** after entire2332line corrected diff, full native
corpus/context, nine-piece chronology/contract. Full135436byte diff SHA256
7099edf105b5326f246dde1e2d28fcd3e3eb00540082786cbc5846c680a93440; identities in
`artifacts/u16c-comparison/review-corrected-target-hashes.json`. Not delta-only/HEAD-only.
F1/F3/F5 addressed statically; F2/F4 incomplete below. Independent executable checks/repro/
hash/comparison/Git NOT RUN/no retry/bypass; all15/54groups remain writer-attributed.

### R1 — Medium: final publication guard still loses deferred input (F2)

Dashboard1983–2002 snapshots request/adoption BEFORE guard1996, whose source validation can
reenter. Move3; enqueue9 from final Storage.Check/revision guard. New request has old roster/
operation parent; publication adopts earlier snapshot, next tick rejects9. Tests miss FINAL
boundary. Adopt latest compatible request AFTER final reentrant validation; no guard weakening/
source supersession/recursive drain. Rejecting test commits3 then9 next callback, one per frame.

### R2 — Medium: superseded fallback remains half-switched (F4)

Dashboard1464–1473/1499–1509/1554–1564, nativeMember134–137: disabled=true before canvas Hide.
Hide reenters Refresh and completes newer publication via legacy Render BEFORE migration.
Old fallback loses owner/skips cleanup: disabled, no unsafe retry state, original native-
parented frames lack slot.legacy. Ready-looking rows reject hover/selection. Old Hide effect
AFTER new publication also hides its ancestor; later legacy movement never restores it.
Test936–950 throws BEFOREeffect, checks identities/queue only. Preserve pending migration/
physical invalidation over supersession; CURRENTowner must migrate/reconcile or explicitly
unavailable before readiness. Test resumed effect normal/throw then real next movement, ALLpool
ancestor-effective visibility, usable owned hover/selection, newer publication/queue/status,
no false-ready view. Both findings block acceptance. PRIMARY inspected exact source/tests;
same writer corrections10–12, no primary source/test edit. Full re-review then primary checks.
Platform N/A, no native acceptance/install/Git/diagnostic authority.

## Third FULL-scope review2026-11-21

Same reviewer COMPLETE / **CHANGES REQUIRED**, full2749line161341byte diff +full corpus/
twelve-piece chronology/context/contract. SHA256
7a6837bad1d3bb3907746fe3326edf78adc77c1c64f1409d7a7ae7614f9f50e0; identities in
`artifacts/u16c-comparison/review-second-corrected-target-hashes.json`. Requested R1/R2
sequences addressed statically, but successful recovery readiness is incomplete below.
Independent execution/repro/hash/comparison/Git NOT RUN/no retry/bypass; all15/70groups
writer-attributed. Platform N/A, no native acceptance or new authority.

### R3 — Medium: recovery fails to restore refresh-continuity eligibility

Dashboard1799–1914/1903–1910, prepareContinuity345–349: fallback clears lastPaint; newer
publication rendered during busy migration bypasses normal cache publication. Repair paints
dot/estimate and declares readiness without complete visible lastPaint. Immediately ordinary
Refresh BEFOREselection/extra Render/timer finds no cache and drops dot/cyan/~label until
publication. Existing recovery test click triggers legacy Render and masks it. Seal repaired
visible complete source-owned paint metadata under final owner, all audits/eligibility intact.
New RED must Refresh immediately after recovery and verify frozen physical decorations pending.

### R4 — Medium: recovery readiness skips newer dashboard layout

Dashboard1799–1914, Render2331–2333, Layout811–838: busy publication skipped whole Layout/
headers/controls; recovery resizes viewport only, not outer frame/visibleRows/selection-area/
scale/thumb/sort indicators. Start filtered6rows; retiring Hide clears filter/publishes48;
recovery shows12rows under6-row outer geometry, overlapping footer/outside frame. Shrink also
stale, sort indicators stale. Current tests use same-view publication/no presentation oracle.
Require bounded current-owner COMPLETElayout/header/control reconciliation before readiness,
no recursive Render/account rebuild/guard weakening. Grow/shrink/filter/sort recovery compare
dashboard geometry/control surface with genuine legacy at same view/epoch.

PRIMARY source/fixture inspection agrees; no source/test edits. Same writer scoped13–15 in
contract/TASKS, then full re-review and separate primary validation before acceptance.

## Fourth FULL-scope review2026-11-21

Same reviewer COMPLETE / **CHANGES REQUIRED** after full3016line178627byte diff, entire
native corpus/fifteen-piece chronology/context/contract. SHA256
2a9fcfa1816a1f4e82e292671712de282d04dafe5dc7c74a5d2f2f6534ffa69a; five identities in
`artifacts/u16c-comparison/review-third-corrected-target-hashes.json`. R3/R4 addressed
statically; remaining R5 below. Independent execution/repro/hash/comparison/Git NOT RUN,
prior denial no retry/bypass/reattribution. All15/97groups3103726 writer-attributed only.

### R5 — Medium: in-flight return-to-old-offset input discarded

Dashboard2280–2287, publication2223–2238/1948–1953: nativeMove target==self.offset clears
request as no-op even when entered move is heading elsewhere. Start0/queue3; LASTpublication
guard QueueScroll0 sees old committed0, drops new request; oldmove publishes3 permanently.
Recovery targeting9 also drops reentrant0/publishes9. Prior reentry tests only9/12, idle
no-op doesn't cover it. Distinguish idle no-op from superseding DEQUEUED/in-flight destination;
exact ownership/serial/nextcallback onecommit preserved. Add LASTnative+LASTrepair old-offset
REDs, trueidle zero-work and incompatible-owner controls. PRIMARY inspected source, accepts
bounded fix in contract16–18; no primary source/test edits. Full review/primary checks pending.
Platform N/A, no native acceptance/Git/install/newdiagnostic authority.

## Fifth FULL-scope review2026-11-21 — STATIC PASS

Reviewer ses_e071b36fcffeUGWyc6TKfbmB0L COMPLETE / **PASS: full static review, no remaining
findings**. Read complete3127line184931byte actual diff, entire native corpus/eighteen-piece
chronology/contract/addenda/persisted reviews/context. Not delta-only, HEAD-only or excluding
new files. Original176path actual-tree base plus five targets/TASKS/explicit PRIMARYplanning
scope. Frozen SHA256380a00bb34b9036921294626f5394d3d70964eebf971c886c68d57a1818e1d4b;
review-fourth-corrected-target-hashes.json identifies exactfive. R5 addressed: dequeued/entered
oldoffset input retains serial/owner/adoption ordering; idle cancellation remains cheap.
Prior corrections statically satisfactory; no correctness/safety/scope/test-adequacy findings.

Independent execution/reproduction/hash/preservation/comparison/Git **NOT RUN**; prior denial
respected/no retry/bypass/reattribution. All15/106groups3547104 still writer-reported at this
gate, not independent evidence. Reviewer made no edits/commands. Platform N/A. Native API/
clipping/latency/smoothness/estimate accuracy remain unverified; no install/Git/publication
authority. PRIMARY persists report before separate final serial execution/freeze acceptance.

## PRIMARY validation and local acceptance2026-11-21

**LOCALLY ACCEPTED**, not native acceptance. PRIMARY inspected runner entrypoints/IO patterns/
private in-memory sensitivity probe/both Python scripts, independently executed all15contract
commands SERIAL to terminal exit0 on exact fifth-reviewed source/test/README bytes. Native
106groups/3547104assertions, legacy29/25/12/9/31/61/15/12/16groups,512/all19/744K6/565K7,
23diagnostic cases, bothPython/whitespace PASS. Exact commands/full outputs/hashes in ignored
`artifacts/u16c-comparison/primary-final/{results.json,*.log}`. These are PRIMARY runs, NOT
independent reviewer execution; independent executable verification remains NOT RUN.

PRIMARY preserved exact178project-path hashes before/after checks/fifth-reviewed five hashes/
all5immutable preimages/all5review diffs, original runtime/test/tool/asset protections; exact
legacy Render/preparation/dispatch/provenance/prepareContinuity/validateContinuity/R04/StartBuild
and batching bodies; lifecycle/scroll hook and Layout adapter/optional guard reversals; root
README scoped reversal, dashboard whole old suffix, TWOrefresh build literals, task history.
Proof `primary-final/preservation.json`; HEAD06ee43e/index empty. No source fixes by PRIMARY.

Native48/96same work: cold3=523widget/1135Check/24Token/3bindings; warm reverse/forward3=
40widget/163Check/24Token/0bindings/0clock-estimate-progress-palette, ordinary movement
0Render/Active/Read/Copy/build/sort/newwidgets. Timerfullselected audits/recovery/coldjumps remain
residual; counters/mocks not client clipping/callback/latency/smoothness evidence. Focused
ordinary wheel/drag feedback next only. All new work local/uncommitted, fallback local/not
pushed, no install/Git/native diagnostic/old accepted checks/guides performed or inferred.
