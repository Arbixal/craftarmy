# Testing handbook

Policy: [PLAN D13](../PLAN.md#d13--meaningful-efficient-tests-through-one-maintained-runner-).
Remaining outcomes: [roadmap](../PLAN.md#testing-redesign--current-engineering-priority).
Active assignments: [TASKS](../TASKS.md). TR01–TR06 are complete; production test-only
separation, further family migration and five-minute normal full target remain unfinished.

## One maintained runner

Use `tools/run_validation.py` for discovery, dependency/risk selection, progress, timing,
logs/results. Exact CLI/schema/output/security: [tools guide](../tools/README.md).
Do not create task-specific wrappers/manual execution lists or auto-retry failures.
Implementers inspect affected scope; primary verifies meaningful final code with full
normal and required mapped extended checks. Reporting-only edits need no runtime rerun/
independent review. Missing/unmapped code needs classification, not silent omission.

| Profile | Coverage |
| --- | --- |
| affected | Actual changes plus additive hints, dependents and mandatory impacted extended risks. |
| unit | Minimal isolated host policy. |
| integration | Cross-module/lifecycle/failure/safety boundaries. |
| full | Complete normal gate/statics; parses/lints extended-only sources without executing them. |
| extended | All mapped high-risk suites including normal overlap; fresh approval per batch. |

Targets: affected units ≤10s, all units ≤60s, complete normal gate ≤5min. Optimization targets,
not cutoffs/permission to skip or relabel work. Last post-TR06 complete full/extended observations
approximately 26.54/30.49 minutes were different host-profile runs, not controlled speedups.
Measure wall time including planning/preflight/memory-only drift/completion bookkeeping;
child sums separate. Report failures/incomplete/unrun/overruns honestly, never raise limits
or silently discard expensive checks. Local mocks/counters are not native API/FPS proof.

## Meaningful tests

- Name protected behavior/risk and incorrect implementation detected, not an assertion quota.
- Minimal fresh mutable state, independent authored expected constants, deterministic clocks/
  events. Whole-graph equality only for whole-graph integrity. No sleeps/network/game for units.
- Cheap registration/import: no populated whole-addon fixture or production SelfTests/Commands
  registration when testing isolated policy.
- Reliable cleanup/restoration even on failure/reentry, including controlled subprocesses.
- Prefer public/runtime-used seams, not substring source extraction, recursive private-upvalue
  discovery, ordinary debug hooks or production test-only APIs.
- Consolidate only after explicit behavior/risk mapping, replacements and substantive independent
  coverage/fault review. Preserve normal negative/ownership representatives; exhaustive extended
  complements normal, never replaces every normal rejection invariant.
- Fault sensitivity reruns ordinary assertions with isolated facade/dependency faults, guaranteed
  restore and clean rerun. Only intended assertion RED is a kill; setup/loader/runtime errors/
  wrong markers/survivors are not. Expected RED is separate from real check failures.

## Current coverage and migration boundaries

Three unit hosts: capabilities, item enchants and actual runtime-used
`Dashboard.AdmitStartupRecovery`. Two migrated normal integration hosts: Cooking/Fishing
full collection/storage/view/widget safety and startup. Sixteen standalone Lua suites still
normal, including shipped extensive production SelfTests. Current plans:
full 75 / integration 20 / unit 3 / extended 23, with 46 maintained Lua syntax inputs
(counts are descriptive, not permanent acceptance predicates). READY is not executed PASS.

Retired Cooking and startup paths have reviewed owners/coverage anchors in the catalog.
Cooking: capabilities/enchants units + normal integration. Startup: unit/normal/mandatory
extended, with real lifecycle and rich/canonical cost/safety coverage. See
[Cooking map](references/testing-redesign.md#tr02-coverage-map) and
[startup map](references/test-categorisation.md#tr06-startup-retirement-mapping).
Do not restore/reexecute old sources or add runnable aliases merely for another baseline.

Admission units cover callbacks/raw-map/clock policy, not actual UI arming/consumption/
native retirement/ordinary later-clock-loss build. Normal startup uses 17 rich rows and genuine
controlled delegated boundaries, no private hooks. Only dedicated extended budget checks have
the narrow restored read-only ledger/call-count exception. Canonical constructor ≤200 retained;
rich constructor counts informational, not a raised ceiling. Projection is rendering/setter
demand equivalence, not full native topology/acquisition history/every old tooltip sentence.

Exactly `tools/check_dashboard.py`, `tools/check_guide_probe.py`, `tests/interface_metadata.py`
are visible execution-prohibited historical snapshots, not current validation commands.
Current structure/Diagnostics checks retain real metadata/order/isolation/input safety.
Fixed task layouts/hash-prefix/source snapshots are not current regressions. Exact coverage:
[current/historical map](references/test-categorisation.md).

## Every extended batch needs fresh user approval

Selection is coverage, **not permission**. Before EVERY real extended batch (even normal
overlap/unknown duration), or any other batch executing an extended-only host, primary gives:
exact selected IDs/argv/reasons, comparable duration with attribution or explicit UNKNOWN,
and what remains unverified if deferred. Ask and wait for a **new affirmative answer**.
Implementation approval/old token/previous same manifest is not reusable permission.
Repeats/corrections require another answer; decline/no answer keeps NOT_RUN and acceptance
pending, never PASS/waiver. No automatic token supply to pass the gate.

Schema 4 plans expose extended_approval/token. Only after approval use displayed
`--approve-extended TOKEN` with explicit profile/execute/actor. Token binds entire selected
ID/argv manifest/profile/semantic catalog; wrong/stale/missing/unneeded token blocks before
children/output. Deterministic token and actor are declared metadata, not authenticated user
approval/independence/acceptance. Drift guards still apply. Runner estimates do not inspect
historical artifacts automatically or invent timings.

## Inputs, outputs and documentation

Actual staged/unstaged/deleted/untracked changes plus `--changed PATH` additive hints drive
affected selection. Helpers need real dependency edges so all consumers are selected.
Retired hints select every replacement/dependent including required extended, not old commands.
Failed/empty/missing replacements never become success. An extended-only owner cannot mix
normal/static paths or be risk-orphaned; mixed retirements require normal protection.

Maintained documentation-only changes select bounded structure/link checks and tooling statics,
not addon runtime. Shared allowlist is explicit, not recursive; new/unknown Markdown is not
automatically link-certified. External URLs/ignored/private/historical targets and non-Markdown
fragments retain unverified reasons. AGENTS/`.opencode` edits produce notices, not unrelated
addon blockers; CI/release still requires classification. Cosmetic doc/link/whitespace findings
advisory; real packaging/isolation/operational-safety/input failures substantive.

Latest results/logs: `artifacts/validation/latest-<profile>/results.json`. Failed/partial attempt
is not completed-gate PASS. No saved input inventories, source copies, before-images, persisted
diffs, completed-run evidence packets or append-only reports. Existing historical generated
artifacts untouched; deletion separate. Keep latest timings and unresolved-failure logs only.
Memory drift sampling is not filesystem locking or transient-edit proof; never revert user work.

## Adding host tests and separating production

Development-only pinned LuaUnit 3.5 under `tests/vendor` retains license/provenance/integrity,
no runtime download, vendor formatting or independent mutable copies.
Use `tests/unit`, `tests/integration` or risk-mapped `tests/extended/test_*.lua` with exact ASCII
alphanumeric/underscore basename, returned LuaUnit function/class map and reviewed owner/
actual code/helper dependencies in the single catalog. Dispatcher loads explicit selected
hosts, not addon startup. Support under tests/fixtures returns lazy factories, not registrations.
Immutable compiled chunks may reuse only when module top levels run into fresh namespaces/
private state every time; test isolation directly.

Remove solely testing/measurement/runner code from production without losing genuine
acquisition, Knowledge capture, batching, numeric/graph validation or safe writes.
Optional `CraftArmy_Tests` is only for justified explicitly invoked client-only checks, never
autorun/forwarding test stubs. Diagnostics/GuideProbe functionality/selftests remain intact.
Installation/native/gameplay/Git publication need separate approval; review attribution is
not borrowed from primary results, and denied operations must not be bypassed.
