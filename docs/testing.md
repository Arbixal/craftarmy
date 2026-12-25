# Testing handbook

Policy: [PLAN D13](../PLAN.md#d13--meaningful-efficient-tests-through-one-maintained-runner-).
Remaining outcomes: [roadmap](../PLAN.md#testing-redesign--current-engineering-priority).
Active assignments: [TASKS](../TASKS.md). TR01–TR14 are complete; production test-only
separation, further family migration and five-minute normal full target remain unfinished.

## One maintained runner

The [public display-cache instrumentation](references/test-categorisation.md#public-display-cache-instrumentation)
slice replaces private-upvalue counters with a shared public-boundary observer and focused
LuaUnit helper coverage. The original cache cases remain in the legacy integration host;
the whole family has not been migrated. Focused unit/cache qualification passes, without
proof of a native SIGSEGV fix. The later G01 full/affected qualification includes the
rewrite and all three mapped extended hosts, without claiming a crash fix.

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
not cutoffs/permission to skip or relabel work. Latest final full took38m23s after native
owner retirement; the freshly approved affected129 batch executing only mapped extended
startup took14m49s. Both had stable inputs; latest eight full-profile unit hosts took2.704s,
while this affected batch selected no unit hosts.
These were different host-profile runs, not controlled speedups.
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
- The explicitly approved [L01–L04 observer exception](references/test-categorisation.md#l01l04-legacy-scroll-replacement)
  preserves exact existing private proofs only in its four normal hosts. It permits no
  recursive discovery, private binding replacement, `debug.setupvalue` or broader instrumentation.
- The user-approved [N03 classification witness](references/test-categorisation.md#n01n06n11-source-reviewed-native-replacements)
  reads only `capabilityRetired` through the directly named Render upvalue in the original
  nested-options case. It authorizes no private mutation, generic observer or other private fields.
- Consolidate only after explicit behavior/risk mapping, replacements and substantive independent
  coverage/fault review. Preserve normal negative/ownership representatives; exhaustive extended
  complements normal, never replaces every normal rejection invariant.
- Fault sensitivity reruns ordinary assertions with isolated facade/dependency faults, guaranteed
  restore and clean rerun. Only intended assertion RED is a kill; setup/loader/runtime errors/
  wrong markers/survivors are not. Expected RED is separate from real check failures.

## Current coverage and migration boundaries

Eight unit hosts: capabilities, item enchants, actual runtime-used
`Dashboard.AdmitStartupRecovery`, Core numeric/graph validation, oversized-data safety and
public display-count forwarding/restoration (the retained `test_model_counts_lifetime.lua`
path no longer runs private-upvalue lifetime experiments), public Storage frame batching,
and native Knowledge policy. Thirty-eight normal integration hosts cover Cooking/Fishing
full collection/storage/view/widget safety, startup, focused ready scrolling and shared
viewport fixture/runtime contracts, plus Core/Storage copy ownership, native-failure,
oversized-data safety, B32 registered-catalogue ownership, B33 startup/growth batching,
B29 migration, B34 reentry, B35 redraw, B36 interactions, L01–L04 legacy scrolling
and all N01–N11 native viewport domains.
Thirteen standalone Lua suites still run normally, including
shipped extensive production SelfTests. Current plans:
full174 / integration53 / unit8 / extended61, with107 maintained Lua syntax inputs
(counts are descriptive, not permanent acceptance predicates). READY is not executed PASS.
The [bounded remaining inventory](references/test-categorisation.md#remaining-migration-inventory)
accounts for all current owners, registration groups, fixture closure and slow migrated hosts.
Its priorities and proposed target layers are planning, not migration/deletion or run approval.

Retired Cooking, startup and legacy-scroll paths have reviewed owners/coverage anchors in the catalog.
Cooking: capabilities/enchants units + normal integration. Startup: unit/normal/mandatory
extended, with real lifecycle and rich/canonical cost/safety coverage. See
[Cooking map](references/testing-redesign.md#tr02-coverage-map) and
[startup map](references/test-categorisation.md#tr06-startup-retirement-mapping).
Legacy scrolling maps to all four normal [L01–L04 replacements](references/test-categorisation.md#l01l04-legacy-scroll-replacement);
its detached setter/fixture support remains.
Native viewport maps all eleven normal [replacement owners](references/test-categorisation.md#native-viewport-owner-retirement).
Its final eight slices retain46 original templates in170 methods/26 fault/restoration probes;
independent source/coverage/deletion reviews and final full174/174/approved-affected129/129
pass. Both gates retain all new methods/probes; affected also passes mapped extended
startup233/233. Shared supports and genuine generic-private consumers remain; only the
retired owner and unused source-mutation recipe are removed. No production change,
controlled speedup or native crash fix is claimed.
Do not restore/reexecute old sources or add runnable aliases merely for another baseline.

The [focused viewport map](references/test-categorisation.md#tr07-focused-viewport-and-scrolling)
records the nine replaced case blocks, preserved domains/bounds and explicit lazy host
fixtures. All are normal integration, not artificial policy units or extended-only moves.
Old viewport/scroll owners retain their other cases; G01 foreign-source extraction is now detached.
[G01 closure](references/test-categorisation.md#g01-implementation-closure) is complete:
explicit setter/widget/runtime/rich/native supports replace foreign viewport-owner source
acquisition, with owner-local case workers and actual dependency/risk routing. Independent
source/closure and separator-fix reviews PASS. Corrected affected99/99 (all three mapped
extended hosts) and normal full104/104 PASS, stable inputs. Runtime4/4, fixtures17/17,
runner125 and all affected legacy hosts pass; cache76/76 retains4,412,648 assertions,
all41 fine/50 phase pairs and empty stderr in both batches.

The initial affected helper-join failure was corrected with an explicit newline, not
relabelled as PASS or mistaken for SIGSEGV. G02 fixture/source decoupling and independent
static review are now complete; normal full106/106 PASS in30m09s with stable inputs,
runtime8/8, fixtures19/19, runner126/126 and repository lint/style PASS. Earlier failed/
interrupted attempts are not relabelled PASS. Freshly approved affected101/101 PASS in32m25s
includes all three mapped extended hosts; inputs stable, approvals consumed. Genuine Commands behavior and dashboard
SelfTests.Run stay intact. No host retirement, whole testing
redesign completion, measured speedup or native crash fix is implied.

The [B32 ownership replacement](references/test-categorisation.md#b32-storage-ownership-migration)
reuses existing Core/Storage and cooking fixture supports with tiny local authored inputs.
All five catalogue/Details corruption domains stay normal, with successful reuse, rejected-write
atomicity, touched-read refusal and15 fault probes. Independent source/actual-deletion reviews
and final normal full108/108 PASS (29m51s); freshly approved affected92/92 PASS (23m07s)
includes all three mapped extended hosts. Both inputs stable; the B32 host is6/6 in both.
B32 qualification is complete.

The [B33 batching replacement](references/test-categorisation.md#b33-batching-migration)
uses existing public `Storage.NewFrameBatch` units and genuine startup/publication integration,
with minimal authored failure inputs and explicit G02 packs only for46/100/200×two-profession
normal growth. Independent source/coverage and actual-deletion reviews PASS; focused5/5 unit,
12/12 integration and128/128 runner checks PASS with24 fault/restoration probes. Git scope and
executions are primary/implementer-attributed because reviewer shell access was denied.
Normal full112/112 PASS in34m28s, stable inputs, includes both B33 hosts and all24 probes.
Freshly approved affected96/96 PASS in20m14s, stable inputs, includes all three mapped
extended hosts and both B33 hosts with24 probes. B33 qualification is complete; approval
is consumed. B34 has since been replaced separately; shared consumers remain. No
whole-owner retirement or production separation follows.

B29/B34/N08/N09/N10 replacements and independent source/coverage/actual-deletion reviews
PASS. All behavior remains normal integration. Twelve embedded and nineteen native
registration templates are removed, with shared S01/B35 and N01–N07/N11 consumers retained.
Focused hosts pass38/37/20/29/18 methods with44 total intended RED/restored GREEN probes;
the remaining native owner passes51 groups. The earlier combined smoke timed out and
remains INTERRUPTED, not PASS; later corrected individual hosts passed separately.
Full normal qualification passes123/123 in1,847.914s (30m48s), stable inputs, including all
five hosts and44 probes, runner131/131, dashboard468/468, native51 groups and cache76/76.
Freshly approved affected qualification passes107/107 in1,660.011s (27m40s), stable inputs,
including all three existing extended hosts (4/1/233 methods), all five replacements and
all44 probes. The five migrations are complete; approval is consumed, not reusable.

The [B35 redraw replacement](references/test-categorisation.md#b35-dashboard-redraw-replacement)
has independent source/coverage and actual-deletion source reviews PASS. All fifteen
registration families and their bounded matrices remain normal integration; the replacement
passes16/16 with17 intended RED/restored GREEN probes. Only the fifteen reviewed registrations
are removed; shared redraw/seed/native helpers and B36–B39 consumers remain. Full normal
qualification passes126/126 in2,373.627s (39m34s), with stable inputs, B35 16/16 and17 probes,
dashboard453/453 and runner132/132. Freshly approved affected112/112 also passes in2,056.042s
(34m16s), stable inputs, including all three mapped extended hosts (4/1/233 methods),
B35 16/16 and17 probes. B35 is complete and qualified; approval is consumed.
Reviewers did not execute shell/runtime checks; Git scope and validation are primary/implementer-attributed.

The [L01–L04 replacement](references/test-categorisation.md#l01l04-legacy-scroll-replacement)
is complete: four separately source/coverage/exception-reviewed slices replace all16 original
templates/35 expanded groups, and actual-deletion review passes for the1,244-line owner.
Full141/141 PASS in2,395.282s and freshly approved/notified affected101/101 PASS in827.906s
have stable inputs; both pass185 methods/80 behavioral assertion RED/restored GREEN probes.
Only mapped extended startup executes in affected (233/233); other extended sources remain
syntax-checked, not newly executed. The scoped observer, normal domains/thresholds and
detached legacy_viewport support remain. Runtime target acceptance and measured optimization
are unfinished: the four L hosts cost541.444s in full. No controlled speedup, production
change or native crash fix is claimed. The batch approval is consumed.

The [Core validation map](references/test-categorisation.md#tr08-core-validation-and-copy-ownership)
records the bounded K5/K6 replacement. Independent static review, approved extended execution,
final legacy-case deletion review and the post-deletion normal gate passed.
The [remaining K5 merge/atomicity map](references/test-categorisation.md#tr09-remaining-k5-merge-and-atomicity)
records TR09's four replacements, all normal, with nested equipment ownership and exact
malformed/scope refusal protection. Independent static coverage/deletion review and primary
normal/approved-extended gates passed.

The [K7 oversized-data safety map](references/test-categorisation.md#tr10-k7-oversized-data-safety)
records dedicated normal unit/integration and required extended owners. Authored native
streams and exact raw-search limits replace the copied walker, with meaningful same-instance
fault restoration. Independent static coverage/deletion review, approved affected execution
and final normal full passed. Dashboard keeps its unchanged runner/owner, without the old
supplement/helper dependency. Earlier Core-related cases and production selftest packaging remain.

The [finite-number/integer map](references/test-categorisation.md#tr11-finite-number-and-integer-policy)
records TR11's two R4 registrations moved into existing normal Core units, including
actual-host nonfinite rejection, native strict dispatch and same-instance fault/restoration.
Independent coverage/deletion reviews, freshly approved affected90/90 and final full95/95
passed. Shared samples, other R4 cases and dashboard runner remain; suite counts are unchanged.

The [typed nonfinite map](references/test-categorisation.md#tr12-typed-nonfinite-payload-rejection)
records TR12's eight typed leaves across NaN/both infinities and active/archive/incoming
lifecycle: all72 combinations remain normal in existing Core integration, with real
ViewModel refusal/attention checks and23 fault/restoration probes. Independent coverage/
deletion reviews, freshly approved affected90/90 and final full95/95 passed. The77-line
registration and17 lines of exclusive helpers are removed; shared fixtures/adjacent cases
remain. Dependency-selection and user-approved deterministic UTC fixture regressions pass;
production runner/clock behavior is unchanged.

The [malformed typed payload map](references/test-categorisation.md#tr13-malformed-typed-payload-rejection)
records TR13's39 corruptions across active/archive/incoming and five invalid dynamic keys,
all normal in existing Core integration with26 fault/restoration probes. Independent static
coverage/deletion reviews and freshly approved affected90/90 pass. Only the two qualified
registrations and exclusive helper (244 lines) are removed. The explicitly requested later
post-retirement normal replay passed95/95, with Core integration41/41. Earlier display-cache
SIGSEGV failures remain real failures, not relabelled successes or proof of a fix.

The [identity-label/zero-false map](references/test-categorisation.md#tr14-identity-label-refusal-and-zerofalse-preservation)
records TR14's ten malformed-label domains, optional/required label semantics, four exact
typed leaves and real Commands failed/valid startup, all normal in existing Core integration
with22 fault/restoration probes. Static coverage/deletion reviews and freshly approved
affected90/90 pass; only the54-line registration is removed. Genuine Commands/Collectors/
Dashboard/Knowledge edges and selection regressions are retained. The latest approved
post-retirement memory-monitored normal run passed95/95 in1,771.959s, stable inputs;
Core integration41/41 passed in0.826s and display-cache76/76 passed with all41 fine pairs. The earlier
failure log is preserved at `/tmp/opencode/craftarmy-cache-prior-failure-578vgvon.log`; its
last flushed marker identifies the96-row comparison case, not the faulting operation.
The crash remains unresolved and no automatic retry is approved.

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
