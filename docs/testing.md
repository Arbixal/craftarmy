# Testing handbook

## Confirmed direction

[PLAN D13](../PLAN.md#d13--meaningful-efficient-tests-through-one-maintained-runner-) records the
agreed policy; [TASKS](../TASKS.md) records current scope and gates.
The runner/LuaUnit foundation is implemented, but production test migration/separation is
unfinished. A foundation checkpoint is not final redesigned-suite acceptance or a speedup claim.

Use one maintained runner, `tools/run_validation.py`, for discovery, dependency-aware
selection, progress, timing, logs and results. Do not create task-specific execution scripts.
The implementer checks affected components and dependents; primary verifies the final
candidate with full normal and required mapped extended checks, again after corrections.
Until migration/review, legacy protection is retained and slow workloads remain explicit.

## Each test must justify its cost

- Name the behavior or risk and the incorrect implementation it detects.
- Use the smallest sufficient fixture and focused assertions; whole-graph equality needs a
  whole-graph integrity requirement. Share immutable definitions, not mutable test state.
- Keep discovery/registration cheap. Do not build whole-addon fixtures while importing tests.
- Prefer deterministic clocks/events, no sleeps/network/game dependencies for host units.
- Restore globals/hooks/state even when assertions fail; demonstrate isolation where needed.
- Include meaningful negative/bug-regression cases or scoped fault-sensitivity evidence.
- Avoid substring-based source extraction, private-name coupling and ordinary debug hooks.
- Consolidate only with a behavior/risk map, replacement evidence and review. Counts alone
  neither prove preserved coverage nor justify retaining redundant checks.

## Layers and targets

| Profile | Intended responsibility |
| --- | --- |
| `affected` | Changed components/dependents plus mandatory extended-only suites from triggered risks, with reasons |
| `unit` | Small isolated host-side correctness tests |
| `integration` | Module interactions and representative failure/safety boundaries |
| `full` | Normal unit/integration plus statics, including syntax/lint of extended-only files but no extended-only execution |
| `extended` | Every mapped high-risk suite, including normal overlap and extended-only workload; fresh user approval for every batch |

Targets: affected unit tests <=10s; all unit tests <=60s; complete normal primary gate <=5min.
These are optimization targets, not stop limits or permission to skip/reclassify coverage.
Report per-check duration, failed/incomplete/unrun checks and remaining legacy costs honestly.
Unmapped code requires primary clarification; empty selections must not silently pass.

The `unit` profile includes profession-capability, item-enchant and startup-recovery admission
policy suites. The last exercises the actual runtime-used `Dashboard.AdmitStartupRecovery`
with fresh minimal callback records, not Dashboard.New or an account/widget graph. The Cooking/
Fishing integration exercises actual collection, storage, view and Dashboard facades with
explicit synthetic APIs/widgets; it does not register production SelfTests or Commands.
The16remaining inherited standalone Lua suites remain normal integration, not extended-only.
Legacy Cooking was mechanically retired after static coverage PASS and explicit PRIMARY
authorization; its retired-path mapping selects all three replacement suites. See the
[behavior/risk map](references/testing-redesign.md#tr02-coverage-map)
for both schemas, observation/history, applicability, UI and read-only protection. Its static
mapping and local fault sensitivity do not prove target-client APIs or authorize deletion.
The live catalog retains `extended.startup`, selected intrinsically by the extended profile
or mandatory affected risks/shared-helper/retired-startup changes. Its233methods, including
the rich cases, canonical budgets and E-only observer safety, passed in PRIMARY's final
[post-retirement extended23 receipt](../artifacts/validation-runs/20261212T124747Z-dc017c9b175b48ab90652b8420f49e34/results.json).
PRIMARY's final [normal full75 receipt](../artifacts/validation-runs/20261212T121622Z-060ae5f800844fff889774b6d719a80f/results.json)
also passed. The original startup source/owner is retired to the three reviewed unit/normal/
mandatory-E owners; independent final stage7 review PASS and both runtime gates are complete.
Actual affected execution remains BLOCKED/NOT_RUN on preserved AGENTS instruction changes:
the user-approved ordering amendment used complete full/extended profiles instead, not a
false affected PASS. For current TR06 acceptance/status and review dispositions, see
[TASKS](../TASKS.md) and the [testing redesign report](references/testing-redesign.md);
these runtime receipts do not by themselves grant acceptance.
Earlier [pre-retirement4E3 results](../artifacts/validation-runs/20261212T052601Z-38ce78e85a6c4620b749a9f7ce506b9c/results.json)
remain historical old-candidate evidence, not relabelled final results.
Full parses/lints E source without executing it; unit/integration exclude E execution.
Normal profiles use current structural checks and focused
regressions, not old whole-task byte/hash proofs. The three preserved metadata/dashboard/
GuideProbe validators are visible, execution-prohibited `historical_snapshot` records, never
normal commands or PASS/skip claims. See the approved
[current/historical coverage map](references/test-categorisation.md). No old source/baseline
is rewritten. READY integration/full plans retain all16remaining legacy suites; full also
includes all three unit hosts and two normal integration hosts. Current post-retirement
plans are full75/integration20/unit3/extended23 with46Lua syntax inputs. READY alone is not
executed PASS; the linked final full75/extended23 receipts supply actual PRIMARY execution.
Full gate26.54min exceeds the5min target: optimization remains OPEN/deferred outsideTR06,
not whole-redesign speed/native performance acceptance or permission to drop coverage.

Implementers inspect `affected` changes/reasons and required extended risks before executing
within task authority. `--changed PATH` only adds hints to real staged/unstaged/deleted/untracked
changes. Changes only to the fixed maintained document allowlist select bounded current
structure/inline-link checks and routine tooling statics, not addon runtime. Unknown Markdown
is not automatically link-certified; instruction/workflow changes still block. Excluded,
ignored, immutable/unscoped targets, external URLs and non-Markdown fragments remain explicitly
unverified where applicable, never universal link PASS. The complete normal primary
gate and mapped extended checks remain required on the final migration candidate; current
foundation validation is deliberately narrower. Affected tooling-only checks must not drag
unchanged addon suites into scope; stop for primary classification if mapping says otherwise.

### Every extended batch needs a fresh user decision

Automatic selection is coverage, **not execution permission**. Before EVERY real `extended`
batch—even normal overlap with unknown duration—or any affected/other batch selecting an
extended-only host, PRIMARY must show exact commands/reasons, comparable historical duration
with attribution (or explicitly UNKNOWN), and what remains unverified if deferred. Ask and
WAIT for a new affirmative answer for that batch. Decline/no answer leaves extended NOT RUN
and acceptance pending, never PASS/implicit waiver. Implementation approval is not batch
approval. Repeats and corrected batches require another user decision even if the token is
unchanged. PRIMARY must provide known comparable evidence; runner estimates remain UNKNOWN
and do not automatically inspect past artifacts or invent timings.

Schema4 plans expose `extended_approval`: required, exact scope/token, reasons/warning and
unknown estimate. Only after that new answer, use the displayed token with explicit profile,
execute and actor (`--approve-extended TOKEN`). It binds profile, semantic catalog hash and
the ENTIRE selected ID/argv manifest, not just extended hosts. Missing/wrong/stale/unneeded
tokens block before children or execution outputs; actual plan/input drift still blocks.
The deterministic token/actor are DECLARED metadata, not authenticated human approval,
reusable permission, review or acceptance. Never automatically supply/reuse a token to get
past the stop. Exact mechanics/examples: [tooling interface](../tools/README.md#every-extended-batch-approval).

Complete-gate targets use measured wall time including selection/preflight, snapshots and
completion bookkeeping; child/unit sums are reported separately. The runner records its exact
measurement boundary (excluding publication of final timing fields/terminal summary). Report
overruns and partial/unrun coverage; never raise limits or silently discard expensive tests.

## Production and development boundaries

LuaUnit3.5 is pinned under `tests/vendor/`, development-only, with licence/provenance and no
runtime downloads/updates. Third-party source is not reformatted or treated as maintained
project lint output; its integrity and Lua5.1 loading still need direct protection.

The eventual production separation keeps genuine runtime/data safety but removes code whose
sole purpose is testing. Pure tests run on the host; justified client-only checks may live in
optional, explicitly invoked `CraftArmy_Tests`. No test forwarding stub/test-only public API
remains in production. Existing Diagnostics/GuideProbe addons and selftests remain intact.

Installation/native/gameplay/Git publication are separately gated. A declared runner actor
is attribution metadata, not authenticated independence or primary acceptance.

## Runner interface and evidence

Exact supported commands, discovery/map schema, selection/extended triggers, output schema
and transitional limits are documented in
[tools/README.md](../tools/README.md). Detailed migration inventory and attributed results
belong in [the redesign report](references/testing-redesign.md), not root README/AGENTS.

New host tests use `tests/unit/test_*.lua`, `tests/integration/test_*.lua` or risk-mapped
`tests/extended/test_*.lua` (exact ASCII alphanumeric/underscore basename), a reviewed fixture
owner with `validation.host` plus actual code/helper dependencies in the one catalog, and a
returned LuaUnit function/class map. Add no second manual command list or import-time fixture
work. Dispatcher only loads explicit selected files, not the addon. Fresh mutable instances,
deterministic clocks/events, reliable teardown and meaningful negative/fault-sensitivity cases
remain necessary; a test framework is not a sandbox or a substitute for justified coverage.
An extended-only owner cannot mix normal/static paths and must belong to a valid risk whose
suite owners are runnable. Full validates all inputs and parses/lints extended files while
excluding their execution. Affected includes mandatory extended hosts when a risk trigger,
extended owner, shared helper or retired replacement is impacted; it cannot silently defer
those checks. Risk records/inventories separate normal overlap, extended-only and historical
entries. Normal full PASS never certifies separately outstanding extended obligations.

Explicit support under `tests/fixtures/` returns factories, not runnable test registrations.
Each test/fault gets fresh mutable APIs, clock/storage and necessary modules; create widgets
only for actual UI protection. The support owner and actual code inputs select dependent
suites, and support Lua is still linted/parsed. Unit expectations must be independent policy/
payload constants, not values derived from the implementation being asserted.
Lazy reuse of immutable compiled module chunks is compatible with fresh fixtures only when
module top levels execute again into new namespaces and private module/API/storage state
is not shared; explicitly protect that isolation rather than caching populated fixtures.

Fault sensitivity reruns the same ordinary assertion body with isolated public-facade
substitution, restores original bindings even on failure and verifies a clean rerun. Only
the intended behavior assertion is evidence of a killed fault; loader/setup/runtime errors
are not kills. Record expected RED separately from ordinary check failures. Do not add debug
hooks, private-binding extraction or production-only test APIs to obtain sensitivity.

Catalog schema2 retirement metadata records exact absent legacy paths, all reviewed runnable
replacement owners and maintained coverage evidence anchors. It does not grant review or
retirement authority; activating an entry requires the task's independent gate and explicit
PRIMARY authorization. Cooking and the reviewed TR06 startup source now have exact authorized
entries; no other retirement is implied. Startup maps to `unit.startup`, `integration.startup`
and mandatory `extended.startup`; see the
[retirement map](references/test-categorisation.md#tr06-startup-retirement-mapping).
Missing ordinary inputs still block. Retired affected paths select every replacement plus
dependents, and failed/empty replacements never become success because metadata exists.
Mixed normal/extended replacements are supported only with at least one normal unit or
integration replacement, risk-mapped extended hosts and all existing guards. Extended-only
replacement of an entire normal legacy suite is forbidden. No additional retirement is approved.
For scoped pilot checks, only with current TASKS approval use
`python3 -B tools/run_validation.py --profile affected --changed tests/cooking_enchant.lua --execute --actor implementer`.
Inspect the plan first: the retired old-path hint must select all three replacement host suites,
show coverage evidence, and produce no legacy Cooking command or missing-input blocker.
Only approved tooling/statics may join those suites; stop if another legacy runtime or
historical checker is selected. Compare recorded canonical pre-retirement old child cost
against the combined two units plus integration (including sensitivity), reporting whole-gate
bookkeeping separately. Do not restore/reexecute the deleted suite just to collect another
baseline. A framework conversion alone does not guarantee faster tests or migration acceptance.

## Recovery admission extraction — TR04

The runtime helper mechanically centralizes the startup tick's captured-reader/raw-options
checks and ordered admission callbacks. Ticket arming/consumption, full widget/source/hover
ownership and actual Refresh/build remain in Dashboard's original protected lifecycle.
New lazy `tests/fixtures/startup_recovery.lua` loads only actual Core/Storage/Data/ViewModel/
Dashboard chunks into fresh namespaces; `tests/unit/test_startup_recovery.lua` covers policy
through deterministic plain callbacks. It registers no production SelfTests/Commands, builds
no UI or saved-account graph, and uses no source extraction/debug hooks.

The [implemented-policy map](references/test-categorisation.md#tr04-admission-policy) separates
clock/raw-map/reentry units from still-required production binding and integration evidence.
No legacy case is retired/moved/sampled. All17legacy suites and the original3host suites
remain normal; unit now has3host files, full4hosts and44Lua parse paths including new support.
Startup policy is additive in the existing display-ownership/collection-continuity risk lists.
Fast units do not certify real tick consumption/arming/widget ownership, native APIs or a
normal-gate speedup. Long affected/full/extended execution still requires its current TASKS
checkpoint; the TR04 implementation checkpoint executes unit only, not legacy runtime.

## Startup fixture staging — TR06

Current status: stage7 full-twelve retirement review PASS and PRIMARY final full75/extended23
runtime gates PASS are complete on unchanged executables. Extended E233 passed, with all
eight canonical return counts167<=200 and all eight rich313counts informational, not budget
certification. Raw callback/ledger/hook values were not dumped; completed frozen-source
assertion reach is the evidence, not invented typed observations. Fresh E permission is
consumed. Current review and acceptance dispositions are maintained in TASKS and the linked
testing redesign report; no writer acceptance claim. The5min full target overrun stays
OPEN/deferred beyondTR06.

### Historical6A checkpoint status

The following paragraph records6A's earlier state, not pending runtime requirements today.
Current6A status: ONLY the reviewed original startup source/owner is mechanically retired.
The replacements and their case bodies are unchanged from the stage5-reviewed candidate;
pre-retirement normal/static/E evidence remains attributed to that candidate. Cheap6A
checks PASS56/56 (110runner/30current methods,25unit methods,46Lua parses and required root
statics); exact receipts and pending6B/7/8 gates live in TASKS. Post-retirement E/full/affected/integration
execution is not claimed here and needs the applicable fresh approval; no final acceptance.

### Historical pre-retirement staging notes

The additive `tests/fixtures/startup_dashboard.lua` and normal integration host are a staged
qualification draft, **not a validated replacement** for the original startup suite. The
first bounded qualification failed; exact results/resume gates live in TASKS and the testing
report. All original legacy protection and startup units remain current. Shared lazy
`fixture.Suite(lu,size)` now supplies the unchanged194 normal method identities and186 domains;
the normalhost selects17. The approved4S candidate separates two explicit E workloads:
214rich domains across212matrix methods, eight rich post-AUTO cases, eight canonical
legacy-budget cases and five observer-safety methods (233expected methods, ALL NOT RUN on
the new candidate). The earlier225-method4E2 run remains217PASS/8FAIL; its eight varied-payload
return windows recorded313constructors against200, and the other23batch commands were unrun.
The separation does not relabel those failures or raise a threshold.
The fixture is synthetic actual-runtime integration, not target-client/API evidence; controlled
admission callback delegation is labelled dependency-injected safety coverage. Normal tests
use no private inspection/debug hooks. The user-approved read-only budget exception applies
only to dedicated E checks. It permits authoring bounded whitelist-only observation, not
running any E batch or observer smoke. No hook/observer enters the normal fixture or host.

`fixture.New`/`Suite` retain the original rich payload. Explicit lazy
`fixture.NewLegacyBudget(lu,mode,size)` supplies48/96independent saved rows with the reviewed
legacy rendering/setter-demand projection: original eight-pattern order, real four-tab
aggregates/palette, constant skill/concentration/Moxie, slot-based gear metadata and
Inscription-only recharge. It does not execute old fixture sources or recreate their full
native topology/acquisition history/every tooltip sentence. Independent E assertions qualify
the saved projection, authored first15GUID order, visible cells/gear/trees/colours and markers.

Canonical budget history is initial0qualification/full same-workload manual+decline parity,
measured3then measured0, with only destination/flat/data/no-retry checks between. Both oracles
follow3→0 AFTER the measured pair; complete0surface/all14cell/eight-tree normal+Shift tooltip
parity and idle300follow. The inherited constructor<=200 predicate remains here unchanged.
The eight rich post-AUTO cases retain3→parity3→0→parity0, first-window bounds, both flat checks,
data/tooltip/idle safety and typed valid constructor counts; those counts are informational,
not a rich<=200 performance claim or a replacement313limit. Both workloads retain the same
short restored Q2observer; no new private targets or normal profiling.

Checkpoint4S1 authoring/static checks return before PRIMARY review and4S2 normal/static
validation. No new normal or E runtime results are implied. All real E execution requires a
fresh exact-batch warning and affirmative user answer; earlier permissions are consumed.
Ordinary integration, independent coverage review, retirement and acceptance remain separate.
Current4S1 stop: authoring is frozen, but the writer's maintained execution wrapper refused
the four-static-command manifest because lint/style argv name the Ehost. No child ran:
0/4checksPASS,4NOT_RUN. No alternate invocation/token/retry was used. PRIMARY must resolve
the static invocation gate and review the checkpoint before4S2; this is not a new E approval.
Subsequent PRIMARY4S1R disposition permits only two exact `luac5.1 -p` checks;both now PASS
as a separate parse-only run,not retroactive PASS for the old four commands. Lint/style remains
pending root4S2. At4S1R zero-purchase node selection was corrected, but raw activeEntry
assertions were blocked because Storage compaction drops node/activeEntry.
PRIMARY adopted4S1Q's required E-owned pre-compaction assertion callback. The budget factory
now passes exact authored inputs through that callback before unchanged ordinary Storage.Apply;
fresh auto/manual/decline callbacks check raw tree/node/entry inputs against separate E-owned
constants and require row/tree/zero/positive coverage counts. Saved complete/childrenComplete
checks remain, labelled as Storage-reconstructed, with raw booleans checked separately.
These assertions are authored NOT RUN;two fresh syntax parses PASS2/2,not runtime/schema
acceptance. PRIMARY checkpoint review still gates4S2 root lint/style and normal/static groups.

For the approved4S2B correction, runner regressions test discovery/selection/fail-closed code
behavior rather than fixed tool-configuration contents. Three setup-freeze predicates are
explicitly retired; vendor integrity and execution safety remain. See the
[predicate/behavior map](references/test-categorisation.md#tr06-bounded4s2b--code-behavior-versus-retired-configuration-policy).
Static plan selection does not prove actual linter/formatter ignore coverage; ordinary root
lint/style remains required. Current actual results and old failures are recorded in TASKS.
Latest4S2B normal/static return:root `luacheck ./` and `stylua --check ./` PASS with unchanged
configs,all47Lua/vendor syntax/offline checks PASS;109runner/25unit/13Cooking/194startup methods
PASS. Startup's186domains/seven intended probes reconcile;E233and canonical callbacks NOT_RUN.
The six-group gate is still partial:protected AGENTS.md:14whitespace caused the group6failure;
64/66commandsPASS,oneFAIL,oneNOT_RUN. PRIMARY must disposition that outside-writer finding.
Original refused four-command argv remainNOT_RUN,not retrospectively executed by root checks.

After scoped corrections, the17row normal fixture qualification passed: independent rich
input facts, native overflow/queued movement, one-shot automatic legacy recovery, matched
manual/decline0/3/0surfaces and all cell/tree tooltip bindings. Earlier failed receipts remain
history. This qualification is not the complete replacement matrix, independent acceptance
or retirement authority; PRIMARY's3A review precedes3B. The original startup suite stays normal.
