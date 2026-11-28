# Dashboard performance chronology

> Preserved 2026-11-22 from pre-rebalance PLAN.md lines 324–561.
> Historical approvals, pending statuses, blockers and next steps are not executable.
> Original wording is retained; only relative Markdown link targets are rebased.
> Current requirements remain in [PLAN](../../PLAN.md); live gates remain in [TASKS](../../TASKS.md).

This is an unnumbered delivery-chronology record, not a newly invented numbered
session. Sessions1–9 and the three-session retention policy are unchanged.

<!-- BEGIN PRESERVED PLAN BLOCK 1 -->
**2026-11-20 scrolling-performance requirement (U16 investigation):** user reports CraftArmy
scrolling pauses patrolling NPCs/world animations, unlike the comparable WeeklyKnowledge
list, and asks render to display known data rather than process/calculate it. Prepare
expensive data incrementally outside painting; merely moving the same stall into a
synchronous pre-render helper is not a solution. Preserve accepted data/filter/sort/tooltip/
dot/Concentration and Cooking/Fishing behavior. PRIMARY read-only48/96-row profile confirms
per-paint storage expansion plus extensive duplicate safety/native dispatch; timings are
synthetic host CPU, not WoW latency or sole native cause. [Evidence and proposed separation](../dashboard/scroll-performance-investigation.md).
Runtime unchanged; complete scoped design/contract before one writer/review/acceptance.
No install/copy/Git/release/guide authority or repeated native diagnostics/accepted checks.

**2026-11-20 U16 approval with Git prerequisite:** user approves the proposed scrolling
refactor **but requires existing work committed and pushed to origin first**. Scoped Git
authorization: checkpoint existing reviewed addon/tests/docs and current investigation/
planning on local `main`, then normal fast-forward push to `origin/main` at public
`Arbixal/craftarmy`. Exclude ignored artifacts/captures/runtime files/secrets. No force push,
tag, release, installation or future refactor commit/push authorization inferred. U16 source
work waits for verified matching local/remote checkpoint; then finish the implementation
contract before one synchronous writer/review/acceptance. Historical no-Git labels are
superseded only for this explicit checkpoint operation.

**2026-11-20 checkpoint delivered:** existing work committed/pushed as
`cfb72b54b0903f9cb43a4c9be9ccd1d088d03fc2`; PRIMARY verified localmain/liveoriginmain and
tracking ref match, all53candidate hashes and clean worktree afterpush. No U16 runtime
changes in thatcommit. Evidence TASKS U16 / ignored `artifacts/pre-u16-checkpoint/`.
Refactor may now proceed after complete contract; subsequent changes stay local/uncommitted.

**2026-11-20 U16 design gate:** read-only architecture inspection identifies source-
certification and old-test compatibility boundaries requiring settlement. Tokens/root checks
cannot certify arbitrary nested source mutations; changing full refresh/handoff validation
timing must not regress accepted continuity or silently weaken integrity guarantees.
Recommended first stage optimizes ready-list scrolling while preserving existing full
refresh/handoff audits as declared residual cost; it is not a claim of processing-free
rendering everywhere. Exact clock/estimate test adaptations or legitimate compatibility
boundaries must be specified, not skipped. [Blocked contract](../dashboard/scroll-u16-contract.md).
No source writer/performance implementation yet. Checkpoint delivery remains complete.

**2026-11-20 staged U16a approved:** user says “Yes, that's fine” to ordinary-scrolling
optimization first, refresh validation unchanged. PRIMARY settles the first stage in the
[U16a contract](../dashboard/scroll-u16-contract.md): prepare compact eligibility/provenance
in existing incremental row units; owned ready-scroll paints reuse it instead of expanding
snapshot records and consolidate duplicate root checks. Full refresh/handoff/direct/timer
validation remains; no new live source certificate or guard weakening. Preserve all old
clocks/estimate/native-call contracts and tests (only two build expectations advance).
Cheap projection maths/native layout/fonts remain as declared follow-up work; this is not
the complete prepared-display endpoint. Build `0.2.0-mvp+u16a.1`, one writer/tests/review/
primary acceptance; local/uncommitted, no further Git/install/native diagnostics authority.

**2026-11-20 U16a locally accepted:** build `0.2.0-mvp+u16a.1`, scoped ready-list scroll
expansion removal/guard consolidation implemented. Existing same-view queued-paint failure
regression was caught by unchanged legacy tests, corrected with the narrowly authorized
private scroll-owner flag and two rejecting additions; no old test weakening. Independent
full STATIC PASS/no findings; independent execution/comparison NOT RUN after denial.
PRIMARY all13serial suites (new25groups/2025576 plus all prior correctness/stress/structural
checks) and frozen-source/protected proofs PASS. Same-host private fixture five-wheel CPU
48rows244.488→70.726ms,96rows247.472→72.593ms; no native latency/speedup claim. Zero ready-
scroll Active/Read calls; full refresh/handoff validation and accepted R04 behavior preserved.
[Review](../dashboard/scroll-u16a-review.md), detailed evidence/run state in TASKS U16a.
Cheap progress/estimate maths, native layout/fonts and direct/timer full reads remain declared
follow-up. Next ordinary scrolling smoothness feedback only, not accepted retests/dumps/
screenshots/marker interviews. New changes local/uncommitted; no more Git/install/guide work.

**2026-11-20 U16a native feedback / U16b follow-up:** user reports “It is better, but still
noticeable.” Accept improvement, NOT smooth-scrolling completion. Continue the existing
performance objective with the next bounded stage, refresh validation unchanged. PRIMARY
read-only48/96row census:10223widgetcalls per5wheel,7707repeat arguments; this is an opportunity
estimate, not proof of native no-op semantics. [U16b contract](../dashboard/scroll-u16b-contract.md)
settles private owner-scoped successful-setter reuse on unwrapped ready-scroll only; actual
native calls keep full guards, normal/wrapped/direct/refresh paints still write full state,
failures/aliases/supersession revoke caches. Old functional tests frozen except two build
expectations. No source changes at preparation, no new Git/install/native diagnostic authority.

**2026-11-20 U16b locally accepted:** build `0.2.0-mvp+u16b.1`, private owner-bound successful
setter reuse for unwrapped ready-scroll only. F1 stale-entry and independently found F2
lifecycle-continuation bugs corrected with rejecting tests; full static re-review PASS/no
remaining findings. Independent execution remains NOT RUN after denial, no reattribution.
PRIMARY all14serial suites/new29groups/3184956 and preserved512/all19/supplements/diagnostics/
structural checks PASS. Warmed48/96five-wheel native mock calls10223→2685, checks20721→5645,
source reads still0; normal/wrapped/direct/refresh paths and source/continuity/math unchanged.
Same-host unwrapped synthetic CPU48rows69.150→42.952ms,96rows74.650→43.158ms; no native
smoothness or latency claim. [Review](../dashboard/scroll-u16b-review.md); exact scopes/
hashes/corrections/evidence in TASKS. Native U16b feedback pending normal scrolling only;
full prepared packets/geometry/queries/wheel-coalescing remain follow-up. Local/uncommitted,
no more Git/install/dumps/marker interviews/accepted retests or guide work.

**2026-11-20 U16b native feedback / comparison:** user says “a lot better” but still
noticeable; accept focused improvement, NOT completed smooth-scrolling acceptance. Asks
whether WeeklyKnowledge's smoother scrolling is due to text rather than bars/icons.
PRIMARY read-only public-source comparison: WeeklyKnowledge78fc9d138a02bd72daf7a47b5a9ea2c173967bae
pins LiqUIv1.3.4; its wheel binding calls Blizzard ScrollIncrease/ScrollDecrease on existing
content, not its full table renderer. CraftArmy still dispatches Render for each changed
wheel offset despite reduced reads/setters. Richer visuals add work but no evidence that
removing bars/icons is required. Native viewport/prepared-content or efficient row-virtualized
scroll path is proposed next, not a READY task or authorized visual/dependency redesign.
[Comparison evidence](../dashboard/scroll-performance-investigation.md). No source/test
edits, new library, install/Git or diagnostic request; inspected upstream not assumed user's
installed version, no native timing/sole-cause inference.

**2026-11-20 fallback checkpoint then scroll-separation experiment approved:** user asks
to commit current work as a fallback, THEN experiment with separating scroll movement from
dashboard rendering. Authorize one LOCAL commit on currentmain of accepted U16a/U16b source,
tests/docs/reviews and current planning/comparison, excluding ignored runtime/evidence/secrets.
No push/tag/release/reset/install authority. Verify checkpoint and committed target hashes
before any experiment code. Next U16c design must specify native movement/prepared/recycled
row ownership, bounded memory/work and fallback, preserving accepted visual/data/refresh
safety; no third-party library import or text-only redesign inferred. One synchronous writer
only after complete task contract; independent review/primary acceptance remain distinct.

**2026-11-20 LOCAL fallback delivered:** commit
`06ee43ed23922f52373992c2bee7413f62fb7a4b` preserves accepted U16a/U16b and current planning.
PRIMARY verifies all15manifest hashes/175tracked files, clean index/worktree immediately
aftercommit. Localmain is one ahead of origin/maincfb72b5; NOT pushed. Ignored evidence/runtime
excluded. Evidence ignored `artifacts/pre-u16c-checkpoint/`. Checkpoint authorization consumed;
U16c experiment may proceed only after settled contract, stays local/uncommitted.

**2026-11-20 U16c design settled:** [complete contract](../dashboard/scroll-u16c-contract.md),
TASKS six-piece serial queue. Template-free native ScrollFrame/16recycled frames/<=12whole
visible rows/bounded448unit canvas; move existing content, paint only entering/dirty rows,
zero Dashboard Render/Active/Read/build during ordinary movement. Frame-coalesced wheel/drag,
overlap frame retention and shared publication/30second Concentration epoch. Cold row math,
atomic jumps and full refresh/handoff/timer audits remain declared residuals. All visibility/
source/provenance/hover/reentry/physical-epoch guards preserved; genuine API failure fallback,
no source-certification weakening. Frozen old tests except2refresh build literals; new native
corpus must actually exercise native path. Buildu16c.1, no dependency/TOC/ViewModel changes.
Primary accepts read-only architect recommendation and persists contract before writer/packet.
No more commit/push/install/dumps/accepted retests; native smoothness still unverified.

**2026-11-21 U16c locally accepted:** build `0.2.0-mvp+u16c.1`, native movement/render
separation with16recycled frames/12whole visible rows/448unit canvas, one movement/frame,
entering-only content paints/shared display clock. Full fifth independent STATICPASS/no
remaining findings after F1–F5/R1–R5 corrections; executable independent verification remains
NOT RUN after prior denial, no retry/bypass/reattribution. [Review](../dashboard/scroll-u16c-review.md).
PRIMARY separately ran all15serial commands: native106groups/3547104assertions plus all old
fixtures512/all19/K6K7/23/Python/whitespace PASS. Exact178path before/after, five reviewed
hashes/full184931byte diff, protected functions/reversals/old README+task history proofs PASS;
evidence `artifacts/u16c-comparison/primary-final/`, details TASKS. Warm cached3-row movement:
40widget calls/163root checks/24tokens, zero Render/read/copy/clock/math; cold3 binds3rows,
523widget calls. Synthetic counts only, not native timing. Full refresh/handoff/timer audits,
cold projection/jumps and exceptional physical recovery remain residual costs. Native ordinary
smoothness still PENDING; next ONLYnormal wheel/drag feedback, no diagnostic/marker interview
or accepted profession/refresh/Cooking retests. No active writer/job. Fallback06ee43e local,
NOTpushed; experiment LOCALUNCOMMITTED. No further Git/installcopy/guide authority.

**2026-11-21 U16c native feedback:** user reports sustained regular scrolling drops roughly
70FPS→20FPS, while WeeklyKnowledge comparison is barely evident. Smoothness objective NOT
met; retain local correctness/static acceptance, not native performance acceptance. User asks
for opening/loading/expansion/render/scroll process and repeated/expensive work explanation.
PRIMARY read-only source trace recorded in
[investigation](../dashboard/scroll-performance-investigation.md): startup storage opening,
per-open incremental full-view row expansion/eager tooltip preparation/filter/sort, synchronous
visible publication; native movement still binds entering rows and repeatedly validates every
actual widget boundary. Cached warm40calls is NOT representative of sustained one-direction
scrolling (cold3=523calls/1135Check/3bindings in synthetic fixtures). Exact native time shares/
active fallback/event triggers unknown. No runtime/test changes, writer/new fix authority,
extra native asks, Git/install or old accepted retests.

**2026-11-21 performance policy / profiling approved:** user requests profiling loading,
expansion, preparation, rendering and scrolling to identify performance gains. Explicitly
prioritizes a usable responsive dashboard over100%display correctness/freshness; infrequently
changing/low-impact display validation may be simplified or removed, and reusable precomputed
expansions/projections preferred. This supersedes treating every existing display guard or
repeated audit as an immutable product requirement for future performance design. Preserve
saved snapshots/write safety and honest unknown/observed-vs-estimated semantics; do not infer
blanket permission for data loss, unsafe lifecycle writes or invented observations. PRIMARY
will profile actual local Lua phases and isolated caching/guard controls before proposing the
next implementation contract. Local mocks cannot measure WoW widget/GPU/client timing. No
new source implementation/Git/install/native dump or old accepted retest at this profiling step.

**2026-11-21 phase profiling COMPLETE:** [report](../dashboard/performance-profile-2026-11-21.md),
ignored artifacts/performance-2026-11-21/. Actual unchanged Lua/private48/96rich fixtures,
final354samples +4targeted profiles/28paired timer measurements. Main measured opportunities:
coarse display guards (uncached5moves45/47→11/14ms upper-bound control), cached expansion
(fullbuild175/330→16/28ms), also prepared rows(~1.5/4.6ms hot), cached scalar timer(~35/49→6/7ms
paired). Cold setter control skips1452/2209eligible attempts; detailed tree tooltip deferral
halves isolated row preparation; sorting negligible. Memory controls show substantial churn.
LOCALCPU/mock timing, not client/FPS promises; cache priming/invalidation and native UI costs
excluded/unknown. Source/tests178paths/five accepted hashes/saved-root graphs preserved.
Recommended read-mostly/source-invalidated display, strict persistence/write scope validation,
not perpetual per-property display certification. Next settle exact implementation/cache/
legacy-test adaptation contract; no runtime writer/deployment/Git yet.

**2026-11-21 recommendations APPROVED:** user agrees with measured read-mostly direction.
Implement in stages: [U17a contract](../dashboard/performance-u17a-contract.md) first targets
ready-scroll per-property validation and cold physical-setting redundancy. Exact private
operation permit/cheap scalar retirement checks, full entry+final source validation; retain
valid per-slot settings across new row bindings. Full refresh/handoff/timer/repair and legacy
paths unchanged THISstage; expansion/prepared/view caches/scalar timer/lazy diagnostics follow
under separately settled queues, not rejected requirements. Six delivery targets/newrunner/
three exact native-test blocks/two refresh build literals; u17a.1. Primary actual-tree snapshot
before one synchronous writer, independent review/PRIMARY validation. Saved-data/write scope
guards strict; pixel-perfect per-property source certification intentionally retired on fast
path. No further Git/install/native diagnostics/accepted retests authorized.

**2026-11-21 U17a locally accepted:** build `0.2.0-mvp+u17a.1`, qualified ready-scroll
entry/final validation with cheap private operation retirement, successful per-slot physical
settings reused across new bindings. Full refresh/handoff/timer/repair and legacy/write guards
unchanged this stage. Independent full STATICPASS/no findings; independent execution NOTRUN
after prior denial/no retry/bypass/reattribution. PRIMARY separate all16serial checks new38/
2279881/native106/alllegacy512/all19/K6K7/23/Python/whitespace and182path/174protected/6preimage/
whole-source+native-test adaptation reversals/38800byte reviewed freeze PASS. [Review](../dashboard/performance-u17a-review.md),
details TASKS/ignored artifacts/u17a-comparison/primary-final/. Cold3root1135→8, options3411→30;
fivecoldmoves widget2713→1170, root5856→40. PRIMARY108bare paired local timings confirm lower
CPU/heap, wide host variance; no native FPS/active-path inference. Source/profiling distinctions
retained. No writer/job. Next ordinary scroll feedback and complete subsequent cached-data/view/
scalar-timer contract under approved direction, not a new preference interview. Native smoothness
stillunverified; no Git/install/new diagnostics/accepted retests/guides; local06ee43enotpushed.

**2026-11-21 Stage1 feedback / next stage APPROVED:** user says Stage1 functions fine but
scrolling still has obvious performance hit; proceed with next stage. U17a focused functional
feedback accepted, NOT smoothness acceptance. [U17b contract](../dashboard/performance-u17b-contract.md)
settles private model-owned expanded/prepared cache plus incremental selection reuse and narrow
native scalar timer. Additive descriptor/miss iterator preserves onecatalogue/Step; strict
Storage APIs/writes unchanged. Cache128entries/16MiBaccounting, detached view-owned outputs,
source token+metadata/session/locale/clock keys, no cached write authority. Exact-time templates
preserve age semantics: later-second reopen reuses expansion but reprepares text. Full refresh/
handoff/direct/repair audits retained; qualified due timer consumes existing scalar evidence.
This reduces build/timer hitches, not entering-row native widget or idle-frame costs; no FPS
promise. Read-only architect READY recommendation persisted in contract; no commands/edits.
Eightdeliverytargets/newrunner/THREEexact timer predicates/TWOmarker literals; u17b.1.
Primary actual-tree snapshot before one serial writer/review/acceptance; no runtime changes yet.
All local uncommitted, no Git/install/native asks/old accepted checks/guides authority.

**2026-11-22 U17b locally accepted:** build `0.2.0-mvp+u17b.1`, private128entry/16MiBaccounted
expanded/prepared cache, ownedincremental views/selection and qualifiedscalar timer delivered.
Fullindependent STATICPASS afterF1–F4exactcorrections, no remaining findings; independentexec
NOTRUNafterpriordenial/no retrybypassreattribution. PRIMARY17serial new76/4325624+allold512/
all19/K6K7/23/Python/whitespace/185paths/ninepreimages/ninehash88231diff/wholeStorageViewModel/
Dashboard+exactoldtestreversals/history PASS. [Review](../dashboard/performance-u17b-review.md),
TASKS and ignored artifacts/u17b-comparison/primary-final/. SelfTestsONLYonecase clockline
amended afteractual511timingassumptiondiagnosis; fastflatclock8rowcompletion stilltested.
Hotbuild0expansion/Row, qualifiedtimer0ActiveRead, no modelcache onwheel. PRIMARY180barepaired
timings+10allocation+2eviction: lowerhot/reopen/Refresh/timer CPU, firstcachefill MOREexpensive,
nativewidgetwheelcountsunchanged/hostrangesoverlap/no systematicordinaryscrollgainclaim.
Exacttimeageprep and fullrefresh/handoff/direct/repair audits/coldnativebindings/idlechecks
remain residual. No writer/job; nextONLYordinaryuse/performancefeedback before separatelysettled
nextwork, no diagnostic/marker/acceptedchecks/installcopy/Git/guides. NativeFPS/smoothness still
unverified, U17afunctionalfeedback accepted; fullnative87/149INCOMPLETE/accuracy/allrank unknown.

<!-- END PRESERVED PLAN BLOCK 1 -->

