# U17b — Private expanded/prepared display cache and scalar timer

## Decision and authorization

**READY2026-11-21.** User: “Stage 1 functions just fine, but it still has obvious performance
hit to scroll. Lets move on to the next stage.” U17a functional native feedback accepted;
overall scrolling-performance objective NOT accepted. No repeat checks/marker/dump requests.

Implement cached expansions, prepared-row/selection reuse and a qualified native scalar timer
as one coherent second stage. Rich visuals remain. Performance-over-perfect-passive-freshness
policy applies; strict persistence/import/collection/lifecycle/action validation does not change.
Prediction remains display-only, never saved/sort/attention. No native FPS promise: cold entering
row painting, geometry and idle-frame guards remain costs, not removed by a data cache.

PRIMARY selects the read-only architect recommendation `ses_e024279c3ffe126smjtc65lfmZ`, with
details settled below. Architect inspected actual source/tests using dedicated reads only:
READY recommendation, no commands/edits/tests/Git. This document persists its findings before
delegation. Independent executable evidence remains NOT RUN after prior denial/no retry/bypass/
reattribution. Recommendation is not independent executable verification or writer authorization.

See [measured profile](performance-profile-2026-11-21.md), PLAN performance policy and TASKS U17b.
Actual accepted uncommitted U17a source is the comparison base, NOT HEAD-only. Dashboard base
SHA256 `74160456d5465908bddc49be8d2e2f2f3f155a2f96c9fd668d4cb125647963ab`.

## Run state / ownership

**First FULLindependent review2026-11-22 CHANGES REQUIRED/F1–F4.** Persisted
[review](performance-u17b-review.md), verifier ses_dfecb9b18ffe7sH3n2mR75sxOs. Samewriter
pieces7–9 READY; initial six complete not acceptance. No new file/oldtest adaptation authority.

### 7. Actual rejecting regressions for F1–F4

Depends: firstcandidatefreeze+persistedreview. NEWrunner only first, unchanged candidate source.
F1 retain Row input and returned skill/Concentration/gear payload aliases, mutate AFTER callback,
then changedclock prep and nexthot hit must equal strictobservations; no changed source/token/
sort/attention/provenance. F2 inject deterministic accounting at exact usable-limit and just
over, empty/populated cache, rowstillrenders/unitsbounded, no impossible remove from emptylist.
Use existing private instrumentation, not production switch. F3 target FINALselection.key cost
callback, let newer build COMPLETE then assert oldfailswithout mutating newerselection/units/
actualnext hot hit. F4 collector.Now callback starts newerRefresh leaves replacement PENDING;
old setup cannot construct another cacheowner, replacement must complete normally. All four
independently genuineRED on firstcandidate; preserve failing sequence then fix.

### 8. Scoped F1–F4 corrections

Depends:7. F1 ONLYon preparation misses (not hottemplate/selection hits) give rowFunction a
private detached expanded-input clone; retain original private expansion for cache/evidence.
Use existing displayProjection trustedgraph copier, not weakened strictvalidation or source
read. Also protect any callback-facing metadata aliases if retained by callbacks. This explicit
amendment permits expanded clone PERpreparation for ownership; prior nofullgenerationcopy text
still applies on hot hits/emission/movement/timer. No cachepublishedmutability/livecertpolicy.
F2 admission eligibility includes fixed cache reserve; robustly bypass if emptycapacity still
cannotfit, never fail/truncate renderedrow. Constants/budget128/16MiB unchanged.
F3 alive owner/db/revision check AFTERfinalaccounting BEFOREcache mutation, no callbacks between
finalcheck and assignment. Oldstopcleanup mayreleaseonlyits ownlocals, never newerstate.
F4 capture collector.Now separately; check owns()/sameContext() before calling cachedjob
constructor. No sourcewrite/scheduler changes, new guards or audits perwidget.

### 9. Full17 / reprofile / refreeze / full re-review

Depends:8 plus remaining fullcorpus. All17serial againstfinalbytes, complete nine-targetdiff/
hashes/original+amendmentpreimages/protectedbody andexacttestreversals/history proofs. Repeat
actualsource-vs-immutablebase profile including additional changedclock input-clone cost; do
not reuse superseded firstcandidate timings. Coldprimecosthonest, regularwheelresidual not
claimedfixed. FULLindependent re-review (not fourhunks-only) then PRIMARYexecution/acceptance.
Prior denied independent execution staysNOTRUN; no retry/bypass/reattribution. No Git/install.

**PRIMARY amendment2026-11-22 after PARTIAL pause:** first writer stopped on511/512 legacy,
all old bytes outside manifest still frozen. PRIMARY ran ONLYthe unchanged affected case with
xpcall: exact failing eq at SelfTests12929, after cached8row build finished during the one
unbounded-fake-clock frame. Memory-only onecase clock control PASS. Approve one ADDITIVE line
in SelfTests within the named R01 coalescing case, immediately after localui/env/c:

```lua
    local budgetClock=0; env.debugprofilestop=function() budgetClock=budgetClock+1; return budgetClock end
```

This makes the ACTUAL existing FrameBatch stop after one step under its unchanged2msbudget,
preserving every coalescing/supersession/storage/assertion/testbody. No production delay or new
scheduler cap. SelfTests becomes NINTHdelivery target, ONLYthis line allowed; whole-file exact
reversal required. Additional immutable preimage at artifacts/u17b-comparison/amendment/.
No old dispatcher/harness edits. New runner MUSTseparately prove unmodified flat0clock cached
8row build completes within one16step frame, so no artificial delay can satisfy compatibility.
Samewriter resumes5 (remaining full matrix mandatory) then6 all17/profile/ninehashfreeze;
independent FULLreview/PRIMARYacceptance afterward. Prior RED/failure chronology retained.

No new runtime/test edits at preparation. PRIMARY freezes actual project inventory/seven
existing delivery-target preimages plus TASKS under ignored `artifacts/u17b-comparison/` BEFORE one
synchronous implementer. Agents packet-read-only; separate NEW `/tmp/opencode/u17b-writer/`
logs allowed. No children, primary edits to assigned files while writer runs, or architecture
choice by writer. Unexpected old failure/design fork pauses for primary inspection.

No Git authority: local fallback06ee43e remains NOT pushed, prior approvals consumed. No install,
copy, third-party imports, assets/visual redesign, guides, purchases/gear/capture work.

## Design

### 1. Baseline and actual REDs

Depends: READY queue and immutable packet. Inspect entrypoints; all16 existing commands below
SERIALLY before runtime edits. NEW `tests/display_cache.lua` observes actual repeated expansion/
row preparation and qualified twelve-read timer baseline, not merely absence of API symbols.
Demonstrate rejecting tests against unchanged actual source for BOTH48/96 rich fixtures.
Saved roots/freshness/model/token preservation checks; counters separate from timed samples.

### 2. Additive bounded display iterator in Storage

Depends:1. Add ONLY `S.NewDisplayIterator(db,archived)` before existing frame-batch block.
All existing Storage bytes/functions untouched, including NewIterator, Read/Active/Token,
selected/generation/catalogue, writes/startup/ownership guards. Reuse existing private helpers
by calls, not their refactor or replacement. Public strict APIs never consult a display cache.

API: running job `Step`, `RequestRecord`, `Cancel`; `item` is detached scalar descriptor,
`record` is newly expanded detached item using existing `{guid,c,id,g,archived}` shape.
Descriptor contains guid/id/generation/archived, detached character name/realm/class and detached
profession identity scalars/name/expansionName, plus opaque S.Token identity. No raw directory/
generation/catalogue reference. Token is an opaque identity ONLY (intentional shared object,
contents never trusted/copied); all other descriptor content detached.

Directory traversal <=128 edges/Step, at most one descriptor/Step. Validate state/revision,
characterOwned/professionOwned, generation scalar counter/ownership and identity/header scalars
without audit/copy/walk of nested fields/catalogues. Cache-hit descriptors do not certify nested
raw data. Active/archive traversal must enumerate full membership; no row/account cap.

`RequestRecord()` selects PRIVATELY retained last descriptor/owner, not caller-editable `item`.
It schedules miss work only; no synchronous expansion. Reject missing/duplicate/retired requests;
clear public outputs at each Step. A subsequent Step invokes selected(...,prepareOnly=true),
collects dependencies; subsequent Steps validate/copy ONE catalogue dependency each using the
same immutable ownership/canonical/content checks as strict iterator; final Step calls generation
and returns detached `record`. At most one record OR one catalogue/Step, never a synchronous
S.Read fallback. Directory-only hits do not invoke those operations. Preserve revision/cancel/
reentry handling, all failure outputs cleared; descriptor mutation cannot redirect raw selection.
No negative caching. New iterator failures fail the build; never fabricate empty success.

### 3. Private bounded ViewModel display cache / opt-in cached build

Depends:2. Add `V.NewDisplayCache()` opaque handle (private weak-key registry); optional fifth
`displayCache`, sixth `presentationLocale` arguments to NewBuildJob. Existing FOURargument
job path stays byte-exact except signature and initial opt-in dispatch. V.Row/Build/helpers,
model maths/filter/sort semantics unchanged. Cached build uses private new helper; do not wrap
or temporarily replace global functions. Invalid explicit cache handle fails, not silent reset.

Dashboard owns exactly one opaque handle in its New closure, not self/collector/SavedVariables.
Handle binds to ONE storage db at a time; rebinding discards prior entries/selection and changes
owner epoch. A new cache build establishes a new owner epoch; old cancelled/resumed work cannot
admit entries/selection or clear newer state. Before admission after callback-capable operations,
recheck job status/cache owner/db identity/source revision/current token. Existing good detached
entries can survive source-independent paint failure. No cached output used as write authority.

Entry key: GUID/profession/generation/archive flag and opaque profession token. One entry per
identity, no historical token versions. On token change replace old entry. Store private detached
expanded result, one prepared template + its key, compact scalar evidence, accounting/LRU links.
Token change invalidates all entries for that profession, including archived selections, by key
comparison; unrelated tokens remain reusable. Missing membership never resurrected from cache.

Preparation key: descriptor name/realm/class/profession identity labels/scalars, detached session
CONTENTS (not pointer only), exact `now`, presentation locale, exact current V.Row function identity.
No currentGUID in template: set isCurrentCharacter on view-owned emission. Filters/sort/options
affect selection/order, not observed template values. Scalar character/profession/family filters
run BEFORE miss expansion/preparation; attention filters use prepared observed summaries.
Use existing character-match including name-realm/GUID and profession matching/fallback names.

Exact `now` deliberately preserves age/tooltip semantics: different/backward/invalid time
reprepares row from cached expansion. It does NOT expand source again. Same-clock refresh/filter
bursts reuse preparation; later-second reopen still prepares text. Do not claim timeless prepared
rows. Deferred time-independent/lazy age formatting is separate work, not writer-selected scope.

All emitted rows and evidence independently owned per build. Implement private memoized plain
projection copier, sharing strings/scalars only; NEVER return template/expanded mutable tables.
Copy ONLY prepared projection, not full expanded generation/catalogues. Identity tokens/functions
in keys are private/opaque, not traversed. Evidence token must retain exact S.Token identity;
other evidence nested tables copied. No mutation of output rows/evidence/descriptor/strict reads
can poison cache/source/subsequent views. Reject unexpected projection types/metatables/cycles
safely, don't build a permissive alternative stored-data validator. Per-row prep/projection is
one incremental unit, not a whole-account synchronous loop.

Keep incremental selection/merge-sort <=128operations/Step and final copied freshness verification;
no publication until complete. Cache stores a SINGLE completed selection (<=128entry references)
keyed by db/revision/copied sessions/options including currentGUID/exact clock/locale/V.Row identity.
Exact hit materializes independent rows/evidence incrementally (<=one emitted row/Step), not a
synchronous Dashboard reopen shortcut. Store selection only if every included reference retained
and still matches; no >128 references/uncached pins. Entry eviction drops dependent selection.

Cache bounds:128entries active+archived TOTAL;16*1024*1024 deterministic accounted units TOTAL,
including expansions/templates/signatures/selection references.64/table+32/key-value edge+string
bytes per occurrence, sharing table nodes within a graph counted once; conservative separate
expanded/template costs acceptable. Opaque token/function identities fixed scalar-reference cost,
not token graph traversal. Track expanded cost once, replace preparation cost on new variant;
no recost of expanded graph per hit. LRU evict to admit; oversize bypass caching and still render
normally. No truncation of rows/archives/snapshots, no count-limit config/API. No unbounded signature/
ordering/list metadata or clock/options variants. Admission/accounting only on build, never scroll.
Published views/in-flight incremental build remain account-sized as before, NOT a global heap cap.

PRIMARY read-only accounting control on actual rich fixtures:48records≈3.352MiB/96≈6.704MiB,
largest expanded+template≈78232units, using specified formula. Fits16MiB; not actual Lua heap.
If implemented cache cannot fit both baseline fixtures or bounds conflict, STOP primary, no
silent budget increase. Performance counters/new job.work can expose scalar hit/miss/accounting
totals, not cache internals/private handles or mutable cached records.

### 4. Dashboard integration / qualified scalar timer

Depends:3. New closure-private cache at Dashboard.New; pass to existing asynchronous NewBuildJob
call. Guardedly capture optional env.GetLocale once during build setup; missing is stable nil
sentinel, invalid/throw fails safe via existing setup failure (no guessed localized label).
No automatic scans, cache startup warmup/full-account sync or separate public view publication.
Existing context/coalescing/continuity/handoff/stop/publish/failure/selection/action paths unchanged.

In nativeTransaction only, due && !full qualifies cached evidence if completed ready schema2,
no retained/build/publishing state, readyScroll matches rows/completed/context/version, valid
physical epoch and no dirty/migration/repair/unsafe state. Use existing readyScroll evidence,
not another scalar cache. Qualified timer uses `nativeEvidence(...,false)` instead of full
selected expansion. Source/visible token/identity/provenance validations and FULLnative guards
remain; this is NOT U17a scroll permit on timer. A missing/mismatched evidence rejects safely,
never blesses new observations or falls back to silent stale prediction. Unqualified paths
retain existing full timer behavior. One clock/<=12estimates shared by timer+movement; preserve
clock epochs, latest input/publication and last-good paint sealing. Direct full Render, refresh/
handoff/publication/repair/legacy full selected audits remain unchanged. No timer frequency change.

Raw unsignalled nested drift is not passive-live invalidation. Supported token/revision/session
changes are observed; strict direct/refresh paths still independently reject selected corruption.
Do not weaken them or repurpose cache provenance as lifecycle/action authority.

### 5. Corpus / exact old-test adaptations / build and docs

Depends:4. Build `0.2.0-mvp+u17b.1`, normal header/TOC/layout unchanged. Scoped rootREADME current
stage/build/new test command; dashboardREADME prefix, entire older suffix byte-exact.

ONLY old-test edits (plus PRIMARY onecase fake-clock amendment above):

1. `tests/refresh_continuity.lua`: TWO u17a.1 build literals ->u17b.1. Every other byte frozen.
2. `tests/native_viewport.lua`, case **U16c due timer shared epoch only paints changed
   Concentration cells and final queued destination**: `eq(timer.Active,12)` ->0,
   `eq(timer.Read,12)` ->0, `eq(coincide.Active,12)` ->0. Exactly THREE predicates, no other
   changes to body/fixtures/assertions. Whole-file reversal required.

All other tests/helpers/SelfTests bytes frozen outside that ONEline, including U17a transaction tests and unchanged-token
raw-corruption direct/refresh tests. Do not weaken batched onecatalogue/Step, cancellation, freshness,
reentry, row-failure or continuity tests. Unexpected old failure STOP for primary, no writer-selected
adaptation or hidden preservation of obsolete costs just to satisfy a fixture.

NEW corpus must cover both rich48/96, prime/hot/changed-time builds, filter/sort/currentGUID,
all positive Tool letters/icons/qualities/enchants/tree/unknown/empty/N/A/stale surfaces and normal/
Shift tooltips. Same-clock full surface compares strict uncached job/legacy path as applicable.
Source token/revision/freshness/root/model data preserved absent supported explicit mutation.

Required rejecting matrices: descriptor edits cannot redirect request; mutated emitted nested
rows/evidence/strict Read output cannot contaminate later hit; options/session pointer same with
changed contents; name/realm/class changed via other-profession Apply updates ALLcharacter rows
without unrelated source misses; supported scan success/failure/closed/timeout/item retry;
archive/delete/relearn/character recreate/new handle; pending continuity and new-observation cyan
coherence; missing/empty/unknown don't become zero/estimates; estimates not sort/attention/save;
locale/clock nil/backward/changed V.Row; selected generation/tokens/ownership on miss;
catalogue exactly one per Step,128edges/sortoperations/one emission per Step; cancellation/reentry/
superseded old jobs during Row/copy/iterator callbacks cannot publish/admit/erase newer state;
failed admission and overbudget record still render safely, no negative cache; >128records and
archives/options churn/120source changes bounded with all expected rows; real strict action and
confirmation checks reject stale/wrong selected source independent of private cached view.

Qualified timer tests: zero S.Active/Read/record-copy/build/newwidgets, oneclock/<=12estimates,
shared due+wheel, explicit unavailable evidence and token drift, backward/invalid clock, dirty/
pending/full/repair paths retain strict behavior; no new view-cache lookup/traversal on movement.
Retain U17a ordinary scroll numerical ceilings, warm0painter/math/clock, onecommit/frame/reentry/
oldoffset behavior. Disclose baseline actual-producer ready-movement fixture decline without
new native diagnosis or unrelated fix; actual collector handoff coverage remains mandatory.

### 6. Full serial validation / actual-source profiling / freeze

Depends:5. All17 below serially to terminal completion; no cutoff/reduced work or relabelled
native suite. Primary actual-source vs immutable preimage measurements separate from counters;
profile cold prime/hot same-clock/changed-clock/filter/reopen/refresh/timer/cold-warm scrolling,
cache admission/eviction/allocations separately. No memory-control guardoff/monkeypatch shortcut
as deployed-performance evidence. Profile same process/fixtures/clock with alternating order,
report ranges, priming costs and residual full refresh/physical painting/idle guards honestly.

Freeze actual nine-target full diff/hashes against preimages and all protected bytes. Whole
Storage reconstructs by removing ONLY additive iterator; wholeViewModel by removing new cache/
cached-job block+restoring signature/opt-in dispatch. Dashboard only closure/cache setup/locale/
jobargs/timer qualification/evidence selection/build. Other native paint/guards/R04/continuity/
refresh/handoff/action/physical ownership bodies protected. Exact old adaptations reversals,
README history/scoped reversal/task history and final inventory/source/saved-root preservation.
One independent full static review of frozen delivery then separately attributed PRIMARY checks/
acceptance. Platform review N/A purelocalLuaUI/tests/docs. No independent denied-exec retry.

## Files

Writer ONLY nine delivery targets plus TASKS U17b run-state/status/results:

- `CraftArmy/Storage.lua`: additive NewDisplayIterator only.
- `CraftArmy/ViewModel.lua`: additive private cache/cached-job and explicit opt-in signature/dispatch.
- `CraftArmy/Dashboard.lua`: scoped integration/qualifiedtimer/build only.
- NEW `tests/display_cache.lua`.
- `tests/native_viewport.lua`: EXACT THREE timer predicates within ONE named case.
- `tests/refresh_continuity.lua`: EXACT TWO build literals.
- `CraftArmy/SelfTests.lua`: EXACT ONEcase fake-clock line, PRIMARY amendment above only.
- `README.md`: currentstage/build/command only.
- `docs/dashboard/README.md`: prefix only.

PRIMARY owns PLAN/AGENTS/contract/review/profiles/comparison artifacts. All other source/tests/
tools/TOC/assets/schema/mappings/SavedVariables frozen. Collectors/Commands/Core/Data/Details/
Knowledge and strict Storage existing functions remain byte-exact. SelfTests outside EXACT
onecase amendment byte-exact. No broad refactor.

## Tests / numeric acceptance

Both48/96rich fixture admissions fit bounds. Prime measured (not promised cheaper). Hot cached
same-clock build:0generation/catalogue expansion/0V.Row/<=one emitted row per Step. Changed time:
0source expansion,<=one V.Row per scalar-included row. Oneprof token change:<=onerecord miss,
unaffected expanded entries reused. Zero scalar matches:0expansion/0preparation. Complete selection
hit:0directory iteration/sort, still incremental owned emission+freshness verification.

Qualified due normal native timer and coincide:0Active/Read/fullrecord copies/build/newwidgets,
1clock/<=12estimates. Ordinary scroll unchanged U17a ceilings<=24Check/128flatEqual per3move,
fivecold<=100Check/2000widget,warm<=96widget/0painter-math-clock;0cache lookup/admission/account
walk on movement. Fixed16pool12destinations/<=3ordinarynewbindings/<=48tokens unchanged. Cache
<=128entry/16MiBaccounting/onevariant/selection<=128references, no unbounded history.

Baseline16(existing commands excluding new display_cache); final17:

```sh
lua5.1 tests/display_cache.lua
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

No timeless/lazy tooltip redesign yet, no new native painter/idle guard/physical geometry policy,
global cache immutable proof, cache on strict source/action APIs, saved-data safety weakening,
Fishing/guide/stat/palette/enchant policy changes, new observation APIs, libraries/imports,
installcopy/Git/releases/deploy/native dumps/accepted refresh/profession/Cooking retests.
Broad native87/149 INCOMPLETE/allrank/accuracy unverified unchanged; no FPS acceptance inferred.

## Report back

At every stop persist numbered statuses/run-state/resume and exact baseline/RED/GREEN/failure
chronology. Complete full actualdiff/reversals/protected inventory/cache accounting+operation
counts/realprofile distinctions/final nine hashes. No secret/debug switches or artifact edits.
Static/independent executable/PRIMARY/native/release gates separate. Architect report above is
persisted recommendation only; writer tests aren't independent review or native acceptance.
