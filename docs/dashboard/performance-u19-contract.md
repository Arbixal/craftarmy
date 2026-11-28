# U19 — Coalesced legacy wheel input and transaction-bounded ready painting

## Authorization and settled design

User approved this implementation scope on **2026-11-23** after U18's investigation:
combine legacy/fallback wheel events and reduce repeated per-widget validation during
ready scrolling, preserving visuals and strict saved-data/action checks. PRIMARY adopts
the technical design below from architect `ses_dfa7a1d97ffeBziPJUwT7Xwz9v`'s read-only
proposal. This document is the revision-1 implementation contract, not a new product fork.
Current execution/recovery lives in [TASKS](../../TASKS.md).

References: [U18 investigation](performance-investigation-2026-11-23.md),
[native screenshot/feedback](native-feedback-2026-11-23.md), and D07 in
[PLAN](../../PLAN.md#d07--attention-first-dashboard-three-slot-gear-and-knowledge-bars-).
U18's injected failure is not the discovered client trigger. Native smoothness is unaccepted.

## Goal and comparison

Eliminate demonstrated repeated legacy wheel paints and per-property ready-paint source/
options certification. Keep synchronous direct scrolling, rich surfaces, input ownership,
private bounded setter reuse and strict write/lifecycle guards. No new model/source cache.

Use the actual dirty/new tree in `artifacts/u19-comparison/manifest.json`, not HEAD-only.
The primary exclusively creates source/task preimages, exact test-adaptation expectations,
the command manifest and preservation checker before dispatch. Preserve all existing work.

## Serial implementation pieces

### 1. Baseline and rejecting regression corpus

Read this entire contract and inspect every executable/helper before use. Add NEW
`tests/legacy_ready_scroll.lua`; first demonstrate baseline REDs for multi-paint wheel
bursts and ready unwrapped legacy certification scaling with widget calls. Qualify rich
48/96-row genuine legacy, repaired-disabled fallback and healthy native controls. Preserve
initial failures/logs. Count identities without wrapping `ui.Render`, which changes eligibility.

Use production modules and stable-boundary helper slices, never ignored U18 artifacts as
a permanent test dependency. U18's helper-only seeding approach is suitable: widget and
native-widget helpers, complete surface/equivalence helpers and native-derived SelfTests
fixture helpers; no invocation of old testcase bodies merely to obtain fixture data.
Scheduling insertions shift SelfTests lines: use explicit textual boundaries/assertions,
not stale line offsets. Existing full suites still execute all their original cases.

### 2. One private coalesced legacy wheel queue

Depends on 1. Reuse `pendingScroll`, `scrollRequest`, `scrollOwner`, `scrollCurrent`,
`boundedOffset` and the existing frame driver. No second driver, per-event list or account walk.

- One private queue helper supports absolute drag targets and wheel deltas. Preserve public
  `QueueScroll` absolute behavior. Both genuine-legacy and fallback wheel installations use
  the same dispatcher; native/migration input still forwards to `nativeMove(delta,true,false)`
  whenever `nativeDispatch()` requires it. No change to native movement implementation.
- First wheel starts at committed offset. Consecutive still-qualified wheel requests
  accumulate from the pending wheel target. Wheel after drag discards the drag target and
  starts at committed offset; drag after wheel replaces it with the absolute target.
- Clamp/round each accepted event with existing `boundedOffset`, not one unbounded aggregate.
  An idle reversal to committed offset cancels movement. During a dequeued/entered move,
  an old-offset request is superseding input, not an idle no-op to discard.
- Capture input serial before reentrant numeric/source/visibility qualification; older work
  cannot clear/replace newer input. Valid wheel revokes older drag before fallible visibility
  qualification. Recheck request identity and serial after fallible precommit calls.
- After offset commitment, preserve `queueIndependent=true`: input arriving during paint
  belongs to the next callback. Never recursively drain its replacement. Cleanup removes
  only its owned request. Hide/Retain/StopBuild/Drop/source replacement/publication retirement
  cannot revive stale input.
- Public `ScrollTo` remains synchronous, and cancels queued input even for unchanged offset.
  Timer-due plus movement shares one paint/clock; invalid elapsed does not block movement.
  Timer-only and retained/pending paints remain strict. Retained wheel input also coalesces.

### 3. Transaction-scoped READY legacy paint permission

Depends on 2. Keep the current renderer and setter ledger. Full entry/final validation is
separate from cheap ownership checks between effects, for this invocation only.

**Admission requires all:** exact consumed private ready-scroll permit; dispatch entry
function and current `self.Render` are `productionRender`; completed source/ready evidence;
no retained/build/publication/continuity loan/migration/dirty/unsafe/repair state; captured
frame, viewport, roster, rows, completed/context and options reference; supported plain,
bounded flat options; full source/revision/options validation before effects; existing
destination evidence for at most twelve rows. Unsupported states use existing strict behavior.

Record the actual dispatch entry function in the private `ownedCall` ticket. Checking only
`self.Render` inside Render is insufficient: a wrapper can restore it before forwarding.
Transparent/opaque wrapped dispatch is strict even then. No inherited ambient permission.

**Cheap in-transaction guard:** direct equality of build/render/hover/preparation generations,
ready scope/rows/completed/context/frame/viewport/roster, DB/freshness/options references,
collector serial/revision, ready/build/retained/publication/continuity state, production method
identity and physical write epoch. No source expansion, root validation or option enumeration
inside the admitted widget loop. Same-view next-frame input alone does not retire safe painting.

Use the cheap guard before/after actual widget effects/protected callbacks, around setter
reuse lookup, after reentrant callbacks before binding/state writes, and for Layout's guard
parameter and class-colour callback lookup. Do not globally weaken `matches`, continuity,
native guards or strict `paintCurrent`; select the cheaper behavior only for an admitted call.

**Publication inside the protected operation:** retain every visible destination's existing
two token reads, evidence/provenance qualification and identity checks; then full source,
storage revision and flat-options validation; then owner check after reentrant validation;
only then seal `lastPaint`/setter ledger. Final full validation also runs if clock failure
prevents a continuity candidate. No new full selected-record reads on qualified scrolling.

Keep entry/final epoch invalidation; adopt only this call's intentional epoch change when
sealing. A resumed older effect dirties physical reuse without erasing newer logical
view/ledger/queue/selection/status/job ownership. Throwing effects invalidate incomplete
reuse and use existing owned failure cleanup. Clock failure paints observed-only and
preserves newer same-view input. Failed full-boundary validation cannot publish reusable state.

Direct/unowned Render, wrapped dispatch, timer-only, selection, refresh/handoff/publication,
retained/pending, migration/repair and action/confirmation paths remain strict. Public
`ScrollTo` retains its existing owned-ready eligibility while remaining synchronous.
Nested direct Render cannot borrow the outer permission. Passive transient pixels within
a transaction are not certified fresh observations; persistence/actions remain separate.

Setter limits/semantics unchanged: <=2048 widgets, <=4096 entries, <=4 scalar arguments,
exact function/method/arity, texture/visibility aliases, successful writes only, no mileage
history. No new saved-source cache or automatic acquisition.

### 4. Exact old-test adaptations, full validation and freeze

Depends on 3. Advance only loaded Dashboard identifier to **`0.2.0-mvp+u19.1`**. No TOC,
title, layout or README change. Apply only the exact adaptation map below. Preserve all
assertions/cases/numerical ceilings and original history. Unexpected conflicting assertions
or necessary adaptations beyond the map require a PRIMARY amendment before any such edit.

Run all 18 commands below serially and freeze the complete current-source diff/new files,
validation logs, exact adaptation reversal and protected-file identities. Stop for independent
static verification, separate PRIMARY checks/acceptance and later focused ordinary-use feedback.

## Writer ownership

Existing writable files (seven):

- `CraftArmy/Dashboard.lua` — private dispatch/input/qualified legacy renderer and build literal.
- `tests/scroll_performance.lua`, `tests/render_diff.lua`, `tests/refresh_continuity.lua`,
  `tests/profession_expansion.lua`, `tests/profession_completion.lua`, `CraftArmy/SelfTests.lua`
  — exact scheduling/build adaptations below only.

NEW writable files: `tests/legacy_ready_scroll.lua`,
`docs/dashboard/performance-u19-delivery.md`. Writer owns only U19 execution checkboxes,
Run state and Report back in TASKS. Investigation/other task content and this contract are frozen.

Writer may create scripts/logs/result manifests only under NEW `artifacts/u19-comparison/writer/`:
`results.json`, `full-diff.patch`, `target-hashes.json`, `profile.lua`, `profile.json`,
`profile.log`, `validation-01.log` through `validation-18.log`, `red.log`, `red.json`.
No overwrites of a prior result: if a correction requires another run, create a new numbered
`run-N/` containing the same enumerated names and identify it in results.json. No other
project file or comparison preimage is writer-owned. Children cannot spawn children.

PRIMARY owns task/contract choices, `artifacts/u19-comparison/prepare.py`, `audit.py`,
`manifest.json`, `commands.json`, immutable preimages/expected adaptation files, reviews and
acceptance. Every other path is protected: Storage/ViewModel/Collectors/Commands, native
implementation bodies (except the named fallback wheel installation), tools/configs/global
agents/skills, PLAN, all READMEs/AGENTS/TOC/assets and all earlier evidence.

## Exact old-test adaptation map

Baseline line numbers identify unique sites, not mutable substring matches. Insert the
literal `; ui.frame.scripts.OnUpdate(ui.frame,0)` (or `view` in place of both `ui`) immediately
after the existing wheel call on each listed line. Keep it on that original line, preserving
every other byte. Inside loops, this drains after each event, retaining separately measured
paints. Shared `wheel(ui)` helper at scroll_performance line89 is unchanged: other runners
extract it for undrained bursts.

| File | Baseline lines |
| --- | --- |
| `tests/scroll_performance.lua` | 107, 123, 128, 321, 328 |
| `tests/render_diff.lua` | 61, 77, 232, 243 |
| `tests/refresh_continuity.lua` | 298 |
| `tests/profession_expansion.lua` | 589 |
| `tests/profession_completion.lua` | 409 |
| `CraftArmy/SelfTests.lua` | 1860, 2661, 2663, 13332, 13497 |

Change only two loaded-build literals in refresh_continuity baseline lines929/991 from
`u17b.1` to `u19.1`. Historical commented originals are unchanged. Already-drained wheel
cases need no edits. **No retired per-property audit adaptation is pre-authorized.** Existing
fault/drift/reentry matrices must pass intact or stop for exact review/amendment; do not
wrap/skip/weaken them ad hoc. Primary expected-adaptation files and hashes certify reversal.

## Required correctness, stress and cost criteria

New runner must reject old burst/ready-guard behavior, then cover both genuine legacy and
repaired-disabled fallback with rich48/96 fixtures, plus unchanged healthy native controls:

- Pre-frame zero paint/offset change, accumulated target/one paint after five notches;
  per-frame moves/warm reversals/end clamps, each-event rounding, zero/nonfinite inputs,
  large jumps/accounts; drag↔wheel; unchanged direct cancellation and idle reversals.
- Reentry during numeric/visibility/combat/precommit validation, clock, setters and final
  validation; old-offset requests during an entered move, one drain/frame, replacement queue
  preservation, no recursive drain; lifecycle/source replacement cancellation.
- Coincident due timer/movement, invalid elapsed, protected clock failures, strict timer-only.
- Complete same-clock strict-render surface and normal/Shift-hover equivalence, including
  hidden properties and all14cells/8tree slots/3gear, class/quality/enchant/letters/trees/dot/
  observed/cyan, zero/full/unknown/empty/N/A/stale/archive, invalid/backward clocks.
- Entry/final source/options/token/evidence/provenance rejection, final validation without
  candidate, dispatch-wrapper-restores-production case, no nested/direct permit inheritance.
- Strict direct/wrapped/selection/refresh/handoff/retained/repair exclusions; newer paint/job/
  queue/lifecycle continuation return/throw retains logical owner and invalidates physical
  reuse. Setter bounds/aliases/failure retries/function changes/long scroll mileage.
- No saved-root/freshness/prepared-row mutation or collection. Native remains disabled after
  fallback; no startup fix/re-enable/idle-policy change. Preserve all existing full coverage.

Identity-preserving counters with U18-compatible rich actions; identical 48/96 bounded work:

| Qualified ready legacy action | Actual renders | Storage.Check ceiling |
| --- | ---: | ---: |
| One3row wheel+frame | 1 | 24 |
| Five separate cold moves | 5 | 120 |
| Ten warm reversals | 10 | 240 |
| Five-wheel burst+frame | 1 | 64 |
| Hundred drag requests+frame | 1 | 640 |

Widget envelopes <=700 per single/burst paint, <=3500 cold5, <=7000 warm10; these do not
promise fewer per-move native calls. One clock/<=12estimates per actual legacy paint. Zero
Active/Read/full-record copies/builds/sorts/newframes/acquisition on qualified movement.
No full root/options scans in the admitted loop; operation counts stay bounded as widget
effects grow. Existing native ceilings and strict-path assertions unchanged. Retained bursts
coalesce, but receive no cheaper audit guarantee. Bounds are local regression targets, not FPS.

## Exact permitted/required delivery commands

Writer and PRIMARY may run these after script/helper inspection, using installed Lua5.1,
from project root. Serial, complete logs, failures retained, no skipped old stress workloads.
RED runs of the new runner and focused correction runs of these same commands are permitted;
they do not replace the final full pass. Stop on denied/unavailable checks; do not bypass.

```sh
lua5.1 tests/legacy_ready_scroll.lua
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

Also permitted: `python3 -B artifacts/u19-comparison/audit.py` for preservation/reversal;
`lua5.1 artifacts/u19-comparison/writer/profile.lua` for scoped isolated local comparative
counts/CPU on unchanged fixture inputs. Use >=5 alternating control/candidate trials if
reporting comparative CPU, setup outside intervals, counts separate, variance/GC disclosed.
Do not change production bodies in memory; baseline source may load from frozen preimages.
The A05 runner's fixed batch omits the new runner: do not edit it or treat it as full U19.

Independent verifier is authorized for **static review only**, no old denied executable
verification retry. Original U17b missing independent execution stays missing. New writer/
PRIMARY checks retain their own attribution. Platform review N/A: local Lua UI/tests/docs,
no CI/IaC/security/hosting/release change. Native ordinary-use feedback is a later focused
gate, not a new screenshot/dump/full-suite or repeated profession/refresh request now.

## Non-goals and stop conditions

No guessed startup/API fix, native re-enable/retirement-policy/native idle/cold-binding work,
retained-audit relaxation, new caches/dependencies/schema/API changes, feature reduction,
guides, README/AGENTS/config/TOC edits, install/copy, private saved data, Git/publication or
deployment. No manual addon garbage collection. Preserve observation/estimate/N/A safety,
observed-only sorting/attention, strict writes and destructive scope.

Unexpected drift outside ownership, extra adaptation/design fork, denied tool/path, changed
native/strict behavior or unachievable target: stop, retain logs/state, report exact blocker.
Never raise targets, remove coverage, silently reset baselines or retry denied paths.

## Completion and report

Persist piece state/blockers/resume every stop. Return exact changed/new files, baseline/
candidate hashes/full diff, RED/GREEN and complete18 results/logs, adaptation reversal,
source/data/row protection, cost counts, surfaces/strict-path/reentry evidence and limits.
Writer completion is not independent review, PRIMARY/local/native acceptance or release.
Freeze first, then one serial independent static review; primary persists its findings,
runs separately attributed checks and accepts only the reviewed unchanged candidate.
