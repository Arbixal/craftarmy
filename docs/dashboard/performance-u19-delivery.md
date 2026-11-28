# U19 writer delivery — implementation complete, not accepted

Revision-1 contract: [performance-u19-contract.md](performance-u19-contract.md).
Comparison: actual dirty/new baseline `artifacts/u19-comparison/manifest.json`, SHA256
`3fa31af9f180d09656d42b69ad3d735dd9374239252636fe72d766e7996cca2b`, not HEAD.

WRITER preflight: inspected contract, comparison helpers and fixture boundaries;
`python3 -B artifacts/u19-comparison/audit.py` PASS209 protected paths, six old tests
unchanged, HEAD/index/staged diff unchanged at preflight. Partial implementation now exists.
Initial shell inspection ended exit2 only because the NEW writer directory did not
exist (`ls`); audit and fingerprint succeeded. Not a validation failure or denial.

New runner uses production modules and textual helper-only boundaries. It does not
invoke old testcase bodies for seeding or depend on ignored U18 artifacts. Call-hook
counters preserve actual Render/setter identities. Local fixtures do not establish
target-client API behavior, fallback cause, native FPS or smoothness acceptance.

Review acceptance: None — not a review. Independent STATIC and PRIMARY gates pending.

## Recovery — 2026-11-26, WRITER

Usage-limit interruption left partial Dashboard queue/ready-paint changes and expanded
new corpus. PRIMARY checkpoint `artifacts/u19-comparison/recovery-2026-11-26.json`
preserves identities; original comparison is unchanged. No old-test adaptation or marker
advance yet. The same writer resumes under unchanged revision1, not a new scope.

- `lua5.1 tests/legacy_ready_scroll.lua` → initial exit1, eight genuine REDs and one
  healthy native control; `writer/red.log` retained. Old burst paints5/Check5893 versus
  required one paint; synchronous ready paint Check1189 versus ceiling24 (both48/96).
- Focused run-1 → exit0, nine groups only; partial source gives burst1/Check50 and
  direct-owned1/Check10. This is NOT final validation.
- Expanded run-2 → timeout at120000ms, truncated4096-byte log and failures, INCOMPLETE.
  Fixture issues observed: expected3 incorrectly ignores13-row end clamp; tooltip
  mock retains link across Hide/ClearLines and needs explicit fixture reset between
  independent hover probes. Remaining final-validation failure still needs diagnosis.

Exact resume: correct these NEW-runner issues, run complete expanded corpus to a NEW
run-3 log, finish in-scope source/corpus corrections, then exact adaptations/full18/freeze.
No failed/truncated evidence overwritten; no client behavior inferred.

## Implementation and focused corrections

Pieces1–3 now implemented. Private queue retains event-by-event clamping, wheel/drag
precedence, precommit serial checks and postcommit next-frame independence. The original
viewport and both disabled-fallback wheel installations (including recovery's installation)
dispatch through the same helper; native movement/reconciliation/idle bodies are unchanged.
Direct ScrollTo remains synchronous. The existing driver drains once; no new driver/list/cache.

Render tickets capture actual dispatch entry identity. Only owned, unwrapped, completed,
plain-flat-options, clean legacy calls admit cheap reference/generation/epoch checks.
Wrapped/direct/timer/retained/publication/dirty-recovery calls keep strict checks. Protected
Layout/class callbacks receive the invocation guard. Every admitted visible destination
keeps two token reads and evidence/provenance checks. Full final source/revision/options
checks precede protected publication even when a failed clock prevents continuity data.
Entry/final epochs preserve newer logical owners while dirtying physical reuse after old
continuations. Setter bounds and aliases remain unchanged.

Correction runs (WRITER, all same exact new-runner command):
- run-3 exit1:26 groups passed/3 failed.13-row/hover fixture corrections passed; final
  source directory mutation after first Check needed a second full final source boundary.
  Added validSource+matches before sealing (within original budgets). Small fallback
  fixtures also required publication-state rather than height-specific fault injection.
- run-4 and run-5 exit1:17 groups passed/16 failed each. Explicit Create/Refresh fixture
  attempts injected too early or built while hidden; production bodies were not rewritten
  to force a path. Both failures remain intact.
- run-6 exit0:33 groups/16,592,004 assertions. Fixture now injects ONLY while actual
  ui.publishing, repairs via actual Refresh, asserts native remains disabled. Includes
  rich48/96 budgets, all14cells/8tree/3gear full hidden surfaces and normal/Shift hovers,
  secondaryN/A/stale/archive/unknown/zero/full/invalid clocks, entry/final/clockless rejection,
  wrappers/nested strict paints,60 return/throw reentry combinations across both paths,
  numeric/visibility/combat/clamp reentry, lifecycle retirement and120-move setter mileage.

At start of piece4, all six old-test files match primary `.expected` bytes exactly:
17 scheduling drains/two loaded-build test literals ONLY; source loaded marker u19.1.
WRITER audit PASS209 protected paths/contract/HEAD/index, exact approved adaptations.
Full18 final pass/freeze still pending; focused passes do not substitute for it.

## Final complete local validation — WRITER

All18 exact contract commands ran serially in run-7 and exited0. Complete argv, exit,
duration, immutable log path and log SHA256 are in
`artifacts/u19-comparison/writer/run-7/results.json`; logs `validation-01.log` through
`validation-18.log` in that directory. This is WRITER-attributed local correctness/stress,
not independent execution, target-client API evidence or acceptance.

| Command | Final result |
| --- | --- |
| `lua5.1 tests/legacy_ready_scroll.lua` | 33 groups,16,592,004 assertions |
| `lua5.1 tests/display_cache.lua` | 76 groups,4,325,624 assertions |
| `lua5.1 tests/render_transactions.lua` | 38 groups,2,284,059 assertions |
| `lua5.1 tests/native_viewport.lua` | 106 groups,3,530,233 assertions |
| `lua5.1 tests/render_diff.lua` | 29 groups,3,194,563 assertions |
| `lua5.1 tests/scroll_performance.lua` | 25 groups,2,029,825 assertions |
| `lua5.1 tests/cooking_enchant.lua` | 12 groups,81,968 assertions |
| `lua5.1 tests/fontstring_continuity.lua` | 9 groups,1,331,614 assertions |
| `lua5.1 tests/collection_continuity.lua` | 31 groups,859,923 assertions |
| `lua5.1 tests/refresh_continuity.lua` | 61 groups,1,339,768 assertions |
| `lua5.1 tests/profession_completion.lua` | 15 groups,31,278 assertions |
| `lua5.1 tests/gathering_activation.lua` | 12 groups,13,223 assertions |
| `lua5.1 tests/profession_expansion.lua` | 16 groups,221,046 assertions |
| `lua5.1 tests/dashboard.lua` | 512cases/all19 workloads; K6=744/K7=565 supplement checks |
| `lua5.1 tests/run.lua` | 23/23 diagnostic cases |
| `python3 tools/check_dashboard.py` | PASS structure/docs/eight diagnostic baseline hashes |
| `python3 tools/check_diagnostics.py` | PASS structure only |
| `git diff --check` | PASS |

No old testcase/assertion/numerical ceiling/stress workload removed. No extra adaptation
needed. All six old-test files equal primary expected bytes exactly, establishing full
reversal to original baseline except precisely17 drains and two build literals. New runner
does not execute old testcase bodies for seeding. Existing runners still execute their full
original cases and intentionally retain their original helper behavior.

## Operation counts and preserved surfaces

Identity-preserving call hooks, not Render wrappers, qualify the new READY measurements.
Counts below are identical at48/96 rows in genuine legacy and repaired-disabled fallback.
Setup/fixture scans are outside measured bodies. Every qualified actual paint has one clock,
<=12 estimates and zero Active/Read/heavyCopy/build/iterator/sort/newframes/acquisition.

| Action | Renders | Storage.Check | Widget calls | Check ceiling |
| --- | ---: | ---: | ---: | ---: |
| Three-row wheel+frame | 1 | 19 | 568 | 24 |
| Five separate cold moves | 5 | 95 | 2802 | 120 |
| Ten warm reversals | 10 | 190 | 5585 | 240 |
| Five-wheel burst+frame | 1 | 51 | 576 | 64 |
| Hundred absolute drags+frame | 1 | 613 | 660 | 640 |

Synchronous owned direct move:1render/11Checks/567widget calls. Initial baseline was
1render/1189Checks/567widget calls. Baseline five-wheel burst:5renders/5893Checks/
2809widget calls; new burst:1/51/576. These actions use the same rich helper-derived data,
clock and movement inputs; no time/FPS claim follows. Extra100 effect calls leave ready
Check count unchanged. Admitted-loop tests reject Check/sameOptions/flatEqual calls between
clock and all24final token reads; final full source/options validation still runs without
a continuity candidate. Retained bursts coalesce but remain strict, without cheap budgets.
Healthy native burst remains Render0/Check12 in these fixtures; original native ceilings
and strict transaction/repair/migration/failure matrices all pass unchanged.

Full surface comparison retains hidden geometry/colours/fonts/atlases/textures/points,
all14cells/eight tree slots/three gear slots, dot/cyan/observed bars, quality/enchant/letters,
secondary N/A, stale/archive/empty/unknown/zero/full states and backward/invalid clocks.
The initial comparison covered each fast pixel surface and normal/Shift CELL hover against
the same physical view rendered strictly at the same explicit clock; review M1 correctly
identified that this omitted tree-bar binding/hover identity (corrected below). Tooltip mock state resets only between independent
probes; no production tooltip behavior is changed. Saved roots, freshness graphs and prepared
rows are identity/edge-snapshotted and unchanged. Strict collection/write/destructive-action
and full refresh/handoff audits remain covered by all original suites.

## Initial freeze and handoff — superseded by M1 correction below

Seven existing targets changed: Dashboard plus the six exact-adaptation old-test files.
New targets: this report and `tests/legacy_ready_scroll.lua`. TASKS changed only U19 execution
fields. No README/AGENTS/PLAN/config/tool/TOC/other source/test/history edits. Native body
changes are ONLY the two disabled-fallback wheel installations, not movement/reconciliation/
idle/capability/publication/repair policy. Build identifier advances only source/two authorized
test literals. No source exclusions or increased ceilings.

Final preservation/adaptation audit and affected docs/whitespace rechecks are recorded in
`artifacts/u19-comparison/writer/run-9/results.json`. Frozen complete actual-baseline diff
(including new files/TASKS): `writer/run-9/full-diff.patch`; exact ten target identities:
`writer/run-9/target-hashes.json`; evidence/freeze/attribution index: `writer/run-9/results.json`, all under
`artifacts/u19-comparison/`. Original failed/truncated/corrected logs and PRIMARY packets are
not overwritten. No baseline reset, Git mutation, installation or native ask.

The first freeze (root writer manifests/run-8 affected checks) is retained, superseded ONLY
for a report arithmetic correction:3boundaries×5modes×2outcomes×2paths=60, not120 reentry
combinations. Run-9 rechecks documentation/preservation/whitespace and freezes that corrected
report/U19 execution state; all source/test bytes remain those validated by complete18 run-7.

Optional CPU profile NOT RUN. Command wall durations are bookkeeping, not comparative CPU
or native latency. Real-client first-load fallback trigger, FPS, estimate accuracy and native
smoothness remain unknown/unaccepted. Original denied independent executable verification
remains NOT RUN; this writer has not retried or reattributed it. Next: PRIMARY dispatches the
unchanged frozen full candidate to an independent STATIC reviewer, persists findings, then
separately validates/accepts. Review acceptance None — not a review; no release authority.

## M1 test-only correction — WRITER, 2026-11-26

Independent reviewer `ses_de822f112ffemagrMJIdv57V9T` returned FULL STATIC review COMPLETE /
CHANGES REQUIRED, M1 MEDIUM only: cells-only hovers and the pixel serializer did not prove
tree-bar binding/hover correctness after READY movement. No concrete production defect was
established. Full finding: `artifacts/u19-comparison/review1/findings.md`. PRIMARY persisted
the finding and constrained correction to the NEW runner/report/U19 execution state and
fresh allowed artifacts. Dashboard and six old-test files remain frozen to run-9 hashes.

Additive `treeHovers` assertions now inspect every visible row and all eight physical tree
slots after admitted scrolling, including hidden slots. They require exact destination row
identity, `bar.tree == row.trees[n]`, correct visibility, and real OnEnter/OnLeave handlers.
Normal and Shift probes compare EVERY emitted line to the destination tree's complete
summary/diagnostic arrays (using the real PlainTooltip conversion), including branch data
and all diagnostic provenance rather than a name/substring/count proxy. Each probe also
checks owner identity, no inherited hyperlink, hidden-slot noninteraction and owned Leave
dismissal. The full result is compared again after strict Render at the same explicit clock.

The existing nine-mode/five-clock/three-offset surface/cell-hover matrix retains every prior
assertion and now adds the all-row/tree-slot oracle. Additional rich48/96 and secondary-N/A
matrices on BOTH genuine legacy and repaired-disabled fallback measure unwrapped owned READY
movement under existing bounds before probing trees. Exact pointer/hover comparison follows
cold movement, large jumps and return-to-origin reuse; populated→hidden and hidden→populated
transitions are explicitly required on the same physical bars.

Eight deliberately rejecting sensitivities use only private fixture objects/effects: each
path injects a stale visible binding, a stale hidden binding, wrong normal tooltip content
and wrong Shift content/provenance. The binding probes first demonstrate that the prior
pixel serializer is unchanged, then require the new oracle to reject the stale pointer.
Tooltip probes require rejection of complete-line corruption. Injections are restored and
the genuine oracle passes afterward; no production function body/source/prepared row is
modified. These are fixture-only sensitivities, not observed addon/client defects.

Validation: `writer/run-10/results.json` records five exact authorized commands, all exit0:
corrected `lua5.1 tests/legacy_ready_scroll.lua` (37 groups/21,656,897 assertions), both Python
structure checks, whitespace and preservation audit. Logs are exclusive new run-10 files;
original run-7 full18 results and prior failures/freezes remain intact. The other17 original
suite outcomes remain WRITER-attributed/source-pinned run-7 evidence, not a claimed rerun.
PRIMARY will separately execute full18 after corrected independent STATIC re-review.

Final affected report/state checks and full corrected candidate freeze are
`artifacts/u19-comparison/writer/run-11/results.json`, `run-11/full-diff.patch` and
`run-11/target-hashes.json` under the same writer directory. They supersede run-9 as the
current candidate, while preserving it as reviewed history. All seven frozen source/old-test
hashes stay exact; protected paths/contract/HEAD/index and six exact adaptations pass audit.
No previous new-runner assertion/ceiling is removed. Correction requires no source fix,
extra old-test adaptation, dependency, native ask, Git operation or broader scope.

WRITER correction COMPLETE, review acceptance None — not a review. M1 closure remains for
the SAME independent verifier's FULL STATIC re-review, followed by PRIMARY full18 checks and
acceptance on unchanged reviewed bytes. No independent executable/native API/FPS/smoothness
evidence is added or inferred.
