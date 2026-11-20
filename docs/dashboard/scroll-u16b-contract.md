# U16b — Avoid redundant ready-scroll widget updates

## Goal

Continue the requested scrolling performance work after native U16a feedback: “It is better,
but still noticeable.” U16a's improvement is confirmed, but smooth scrolling is NOT accepted.
Reduce unchanged native setter work in ordinary ready-scroll paints without altering full
refresh/handoff validation, prediction math, event/timer cadence or existing control behavior.

## Why

[Investigation](scroll-performance-investigation.md). PRIMARY read-only census on accepted
U16a: five wheel paints at BOTH48/96rows issue10223widget calls;7707repeat setter arguments.
Includes2837SetShown(2822repeated),1760SetText(1091),1080SetTextColor(1080),907SetColorTexture
(904),180SetFont(180). This is a private/mock opportunity estimate, NOT proof each call may
be skipped or native timing. No calls were suppressed; all172project paths unchanged.
Repro/log/hash manifest under ignored `artifacts/u16b-investigation/`. No new user dumps,
screenshots, version interviews or repeat accepted checks. This is the next bounded stage
of the existing approved performance task, not claimed user approval of new safety semantics.

## Run state

**READY2026-11-20 — PRIMARY scoped follow-up contract; one synchronous writer, no children.**
Actual baseline is accepted uncommitted U16a, NOT HEADcfb72b5. That checkpoint is already
pushed; no further Git mutation/install/release authority. Primary freezes actual172+this
contract paths/four preimages in ignored `artifacts/u16b-comparison/`; agents read-only there.
No source/test edits at preparation. No active writer/check job.

## Design — serial numbered pieces

1. **Baseline/new red.** Inspect scripts/packet, verify six accepted U16a targets/current
   primary-doc attribution and HEAD/index. Run all existing13commands serially. Add actual
   `tests/render_diff.lua` with native-compatible widgets, rich48/96row production callbacks,
   no ignored-artifact dependency. Reuse helper prefixes/fixture setup only, not old case lists.
   Before runtime edits, rejecting new operation tests must fail for excessive native calls.

2. **Private bounded property ledger — depends on1.** Dashboard only. Keep one committed
   ledger of addon-owned draw setters, scoped to this Dashboard/frame/widgets/readyScroll/
   completed/rows/context/options owner. Use a fresh per-paint candidate, NOT in-place updates
   to the committed map or chains of overlays across frames. Candidate records all cacheable
   successful draw settings (including reused entries), so lookup history is bounded by the
   fixed12widgets/14cells/8bars, independent of account rows/scroll mileage. <=4096entries and
   <=2048widget keys; no source/row/catalogue copies. Each entry has method name + exact
   function identity, explicit argument count and scalar args only, at most4args. Native
   object keys/functions are opaque identities. Nil/false differ; never stringify tuples.
   No new storage/model API, background job, account scan, epoch or SavedVariables fields.

   Whitelist ONLY SetText,SetTextColor,SetFont,SetBackdropBorderColor,SetStatusBarColor,
   SetEnabled,SetScale,SetColorTexture,SetTexture,SetAtlas,SetShown,Show,Hide. No geometry/
   anchoring or query caching. NO SetValue (especially slider callback), SetMinMaxValues,
   GetText/GetStringWidth/GetStatusBarTexture, scripts, hover/acquisition/selection methods.
   Group SetTexture/SetAtlas/SetColorTexture as one mutually invalidating texture property;
   group Show/Hide/SetShown as one visibility property. Even aliases require exact same
   method name/function/argument tuple to skip (conservative, no implicit state assumptions).
   Other whitelist methods independent. Cache only after actual setter returns nil/true
   AND full post-call guard passes. False/other return values are not cached, so failed
   texture/font writes can retry. Setters' returns are unused at these Render call sites;
   never memoize getters/side effects as setters. If a size/type/bound is exceeded, don't
   publish reusable ledger; keep ordinary rendering, never fail a valid UI for cache bounds.

3. **Elide only owned ready-scroll no-ops — depends on2.** Preserve U16a's private one-shot
   source-evidence permit, queueIndependent owner and ALL existing full guard/candidate/
   eligibility/provenance/token/refresh logic. Keep a private production Render function
   identity; setter elision requires unwrapped `self.Render`==that identity, a valid U16a
   fast ready-scroll permit, no retained/building/publishing/continuity state, matching
   committed owner, exact method-function and scalar tuple. Transparent public wrappers
   still get U16a's zero-expansion path but conservatively use all native setters: wrapper
   side effects are opaque. Direct/publication/timer/selection/retained/schema1 paints never
   elide; this is genuine production behavior, not a test-only switch.

   Every Render consumes/invalidate the global committed ledger BEFORE callbacks, retaining
   its old reference only locally if eligible. A nested/reentrant/newer paint starts cold;
   only the exact successful current invocation may publish its fresh candidate. A stale
   invocation must never clear/publish over a newer ledger. In particular, verify frame and
   preparationCurrent(owner) BEFORE capturing/clearing setterLedger or advancing entry epoch;
   forwarding an obsolete unconsumed dispatch after a newer success must be a no-op for
   that newer ledger object. Opaque/retired dispatch return still dirties its reuse epoch as
   specified below. Seed from successful full
   ordinary/publication Render's draw calls, without skipping any native calls there;
   unwrapped subsequent ready-scroll can reuse that seed. Wrapped paints do not supply
   reusable production-entry ledger. Failed/retired paints never publish partial knowledge.

   **Native-continuation write epoch:** a callback can run a newer successful Render and
   THEN finish an older native write after it returns. Preserve the newer owner/ledger
   object, but do not assume its physical widgets still match. Maintain a private scalar
   write epoch: advance at Render entry and unconditionally after its protected paint body
   returns (including errors/retirement); compare predecessor ledger epoch BEFORE entry's
   advance, and seal new ledger only with the final epoch after success. Thus older resumed
   writes invalidate reuse by epoch mismatch without erasing newer owned state. Additionally,
   ownedCall may add ONLY private Render-dispatch epoch bookkeeping after its pcall when
   the captured entry function was opaque/wrapped OR its owner retired, including a wrapper
   throwing before production entry. Do not change ownedCall dispatch/error/control semantics.
   Declare private production Render identity early as needed, assign after function creation.
   Test actual native/wrapper reentry where older code writes AFTER newer paint (then returns
   or throws); newer rows/job/status/queue survive and next cold paint restores full surface.

   **PRIMARY F2 lifecycle correction2026-11-20:** independent review + PRIMARY actual fixture
   reproduce older DropCompleted.Hide resuming after a newer complete publication, with row
   still hidden after next ready scroll. The same physical-write boundary exists in Retain/
   demotion, StopBuild callbacks and error cleanup after the protected Render body. Add ONLY
   a private lifecycle epoch wrapper around the existing production DropCompleted, Retain
   and StopBuild functions: invoke the original with exact self/args under pcall, advance
   writeEpoch unconditionally after it returns/throws, rethrow unchanged error at level0,
   preserve exact return arity/nil/false. Assign wrappers immediately after original method
   definitions; capture productionRetain/productionStopBuild AFTER wrapping. Original method
   and R04/demotion/guard bodies stay byte-exact (apart from already approved cache cleanup).
   Never clear/replace a newer ledger at wrapper return; only epoch mismatch makes reuse cold.

   Expand ONLY the existing ownedCall post-pcall epoch predicate to also advance on every
   non-Render owned call (`method~="Render" or entryFunction~=productionRender or
   not preparationCurrent(owner)`). These private non-Render dispatches are lifecycle/build
   paths, not ready-scroll hot setters. This covers an opaque lifecycle wrapper throwing or
   returning before forwarding the production method, including post-Render-body error
   cleanup. Dispatch tickets, cleanup/error/control semantics unchanged. F1 entry protection
   and all source guards remain intact. New rejecting tests must cover direct DropCompleted
   Hide, Retain/demotion, StopBuild, Render-error cleanup and opaque pre-entry lifecycle
   continuation, with newer successful ledger/rows/job/status/queue preserved and next actual
   ready scroll physically restoring hidden/stale properties (normal return AND throw).

   On a cache hit there is NO native setter call/effect; pure scalar paint/owner checks
   before/after the lookup reject retired build/render/hover/frame/widgets/rows/completed/
   private-ready owners. Do not perform deep or account validation to decide a hit. Full
   U16a guards still run before/after EVERY actual native method, and existing clock/geometry/
   query/token/final source checks remain. Pure cache hits do not publish evidence or grant
   freshness/continuity; the existing full final guards validate before ledger/cache adoption.
   Never delete/consolidate more source guards on actual boundaries. Changed method identity
   forces the real guarded call, including fault/reentry instrumentation.

   Clear the private ledger at owned Retain/StopBuild/DropCompleted/hide/failure/source or
   view supersession before any demotion writes; do not alter frozen demoteVisible/R04,
   prepareContinuity/validateContinuity/handoff/provenance/identity bodies. Add only ledger
   cleanup beside existing readyScroll cleanup, success-only adoption in Render and the
   precisely scoped epoch bookkeeping/lifecycle wrappers above (no other ownedCall changes). Normal
   direct paints always restore full properties after manual/failed/retained state; never
   use a global or cross-owner cached-value shortcut. No contract of caching external
   arbitrary writes to private widget properties; production-owned paths invalidate/seed.

4. **Safety/operation coverage + docs/build — depends on3.** Dashboard build becomes
   `0.2.0-mvp+u16b.1`. ALL old functional tests frozen, including U16a25cases/SelfTests512;
   ONLY TWO old refresh build literals u16a.1→u16b.1. Changed method identity must keep old
   widget fault/reentry injection meaningful without test retargeting. Unexpected old failure
   stops for primary review, never broader adaptation/skip/limit changes.

   New runner measures actual unwrapped Render by observing clock/range/native methods,
   NOT wrapping ui.Render in the performance case (wrapped Render deliberately falls back).
   Native instrumentation may be installed before one FULL priming Render outside the
   measurement window so stable wrapped native method identities are known. Cold first
   paints still must be correct; no synchronous priming is added to production scrolling.
   Five warmed wheel events at BOTH48/96 rows: <=5500actual widget calls and <=13000S.Check,
   with existing zeroActive/Read, no heavy copies/build/sort/acquisition/GUID, one clock and
   <=12estimates perpaint. Actual per-boundary guard count remains <=2nativecalls+256/paint;
   work/ledger bounds independent of total account rows/mileage. These bounds reject U16a,
   not flaky host time limits. Warm identical settings should avoid most whitelisted setters;
   changed text/icons/colours/visibility still update. Drag coalescing/unchanged offsets and
   slider callbacks unchanged. Protected roots/fresh/rows/tokens immutable.

   Cover every whitelist + all excluded methods; texture/atlas/color and visibility aliases;
   scalar tuple arity/nil/false; actual false-return retries; native blank FontString writes;
   varying rows/professions/N/A/gear/bar/clock/class/selection and full-surface/normal+Shift
   tooltip equivalence to forced direct Render. Verify cold/normal/primed/wrapped fallback,
   dynamic method replacement, direct restore, Retain/hide/drop/stop/rebuild/cancel, source/
   rows/completed/options/GUID/fresh/revision/token drift, partial setter faults and reentry
   into newer fast/direct paint/build/queue/source, and queue-then-throw retention semantics.
   No obsolete owner can poison/erase newer ledger. All refresh/handoff/full-corruption/
   frozen dot-cyan/R04 tests remain. Inspect bounded cache shape using test-only debug
   introspection if needed; no production diagnostics/public cache API added.

   Root README current stage/build/dev command and dashboard README PREFIX before U16a,
   all earlier history verbatim. Disclose full prepared display packets/epoch/geometry and
   wheel coalescing remain follow-up; cheap maths/timer/direct full reads unchanged. Native
   smoothness not inferred from synthetic counts/timing; no new version/evidence interview.

5. **Final14serial checks/proofs/freeze — depends on4.** Exact scoped diff/four preimages/
   five delivery hashes; old refresh exactly two-literal reversal; older docs/task histories/
   frozen Dashboard bodies/whole ViewModel and all protected paths/icons/TOC/HEAD/index.
   Final fourteen commands on frozen bytes, then independent full static review and separately
   attributed PRIMARY execution/profile/acceptance. Agents don't write artifacts; primary
   creates actual review packet and serial same-host comparison without baseline overwrites.
   Never retry independent shell denial or reattribute primary tests to independent review.

## Files

Writer ONLY CraftArmy/Dashboard.lua (private ledger/guarded draw integration/build/cleanup;
all U16a full guard/source eligibility/queue-owner/refresh/R04 math and rendering loops retain
their logic), new tests/render_diff.lua, tests/refresh_continuity.lua (TWO build literals),
README current stage/build/dev, docs/dashboard/README prefix before U16a, TASKS U16b execution/
status/report. Five delivery targets + task bookkeeping. Primary owns PLAN/AGENTS/contracts/
investigation/review/evidence/artifacts. All other paths frozen, including ViewModel/Core/
Storage/Collectors/Data/Knowledge/Commands/Details/SelfTests/all other runners/tools/TOC/assets.
No children/parallel writer; no edits to assigned contract/files by primary while active.

## Tests

Baseline all existing13commands (exclude new runner); final serial installed-runtime checks:

```sh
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

No schema/API/token/live-source-certificate changes; no weakening source/ownership guards,
refresh/handoff math/validation, collection/timer schedules, sort/filter/attention/saved data,
widget pool/geometry/anchor/native query changes, predictions in model saves, no guessed stats/
applicability/Fishing enchant changes. No spending/gear/dumps/accepted refresh/profession
retests, install/copy/Git/release/deployment/guides or full native timing chase. Full native
87/149 INCOMPLETE/all-rank and estimate accuracy unverified remain. No native speedup claim.

## Report back

agent-handoff envelope; durable statuses at every stop, exact baseline/red/green/failure/
command/operation-count chronology, completed/blocked/remaining/resume; property lifetime/
ownership/invalidation/alias/failed-write proofs and final hashes/scope. Implementation,
independent review, primary/native acceptance and publication remain distinct. Report residual
costs honestly; no source edits after freeze absent scoped primary-reviewed correction.
