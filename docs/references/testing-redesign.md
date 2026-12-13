# Testing redesign — current strategy

Direction: [PLAN D13](../../PLAN.md#d13--meaningful-efficient-tests-through-one-maintained-runner-).
Remaining work is in the [roadmap](../../PLAN.md#testing-redesign--current-engineering-priority),
not an executable checkpoint queue in this reference.

## Implemented foundation

- Pinned development-only LuaUnit3.5; one maintained runner and dependency/risk catalogue.
- Affected/unit/integration/full/extended profiles, explicit selection reasons, current
  structure/Diagnostics checks, meaningful execution safety and fresh extended approval.
- Cooking/Fishing capabilities/parser units plus representative full-pipeline integration.
- Runtime-used `Dashboard.AdmitStartupRecovery` policy units and actual startup integration.
- Mandatory rich/canonical extended startup matrices; original Cooking/startup entrypoints
  retired with explicit replacement mappings in `tests/validation_catalog.json`.
- Latest results/logs per profile, memory-only drift guard and no saved input inventories.
  Instruction changes produce notices; cosmetic documentation checks are advisory.

These completed TR01–TR06 steps do not mean the whole suite is fast or production test-only
code is separated. The sixteen other standalone Lua suites remain normal integration.

## Migration principles

1. Identify a behavior, its failure mode and actual code/fixture dependencies.
2. Isolate deterministic pure policy in units with minimal fresh state.
3. Retain representative module/lifecycle/failure/ownership integration in normal execution.
4. Keep exhaustive account-size, adversarial and reentrant matrices mapped to required
   extended risks; extended supplements normal protection.
5. Replace a legacy owner only after meaningful coverage/fault review and working replacements.
   Missing/empty/failing replacements never become successful retirement.
6. Measure actual fixture/loading/execution costs; framework adoption is not a speedup.
   Avoid repeated whole-addon setup, production SelfTests registration, substring extraction,
   recursive private-upvalue discovery and routine debug-hook instrumentation.
7. Move production test-only runners/measurement code to host tests or justified optional
   client-only development checks; preserve real Knowledge capture and runtime safety.

Shared fixture edges include case-local source reads, not just top-level imports. Keep
these dependencies in the catalogue so helper changes select every affected consumer.
Do not add false production→tooling edges merely to force tests.

<a id="tr02-coverage-map"></a>
## Cooking/Fishing replacement coverage

Current owners: `unit.capabilities`, `unit.enchants`, `integration.cooking`.
Both supported storage facades remain covered.

| Retained family | Required protection |
| --- | --- |
| Exact capabilities | All13 family tuples, single-field mismatches, detached returned capability/role/slot tables; Cooking enabled, Fishing pending. |
| Enchant parsing | Zero and explicit-empty mean observed absence; known/uncatalogued positives remain positive; malformed/missing/unready/typed-conflicting input is unknown, never absence. |
| Neutral Tool query | Clear only permanent-enchant payload; preserve suffix/bonus/quality/instance fields. No guessed Cooking intrinsic letter from synthetic multi-stat data. |
| Unknown/failure distinctions | Existence/loading/link/ID/cache/API/stat/conflict/slot/empty-Tool failures retain their distinct behavior. No false warning/badge or advanced success time. |
| Same-instance history | Prior absent/known-positive/unmapped-positive observations survive qualified transient failures with old observation time, not fresh status. |
| Replacement isolation | Changed/unidentifiable/removed Tools cannot inherit prior absence, enchant badge or metadata. |
| Lifecycle | Fresh→cached/reopened history→archive→relearn/loading→new success preserves generation, freshness and warning suppression. |
| Successful transitions | Repeated zero/positive/unmapped/empty/successful observations coherently replace values and timestamps. |
| Slot independence | Tool/accessory absence is independent; Cooking26/27, Fishing28 only, no Fishing29/30/Head reads. |
| Secondary applicability | Moxie/Concentration/Knowledge/Unspent N/A, no currency reads/attention; below-cap Skill still filters. Invalid cap rejects without writes. |
| Full UI pipeline | Native normal hover/third-party content and Shift diagnostics, exact warnings/filters/badges, archive/history handling and reused widgets. Read/filter/sort/hover leaves saved/session/row graphs, tokens and acquisition counters unchanged. |

Fault sensitivity must fail the intended ordinary assertion, not a loader/setup error.
Use isolated public facades and guaranteed restoration; do not rewrite source on disk.

## Remaining decomposition

See [coverage map](test-categorisation.md) for retained families and proposed unit/normal/
extended boundaries. The proposals are not authorization to move or delete work.

The large `CraftArmy/SelfTests.lua` registers extensive fixtures inside the shipped addon.
`Commands.lua` embeds selftest runner/measurement/startup mutual-exclusion behavior.
Separate those test-only surfaces without removing ordinary scan, scheduling, cancellation,
Knowledge capture, numeric/graph validation or data-preserving writes. Diagnostics and
GuideProbe are optional development modules whose selftests remain.

## Runtime and evidence policy

Targets: affected units≤10s, all units≤60s, normal full≤5min. Last complete post-TR06 full/
extended host timings were approximately26.54/30.49minutes; they are not controlled
before/after measurements or native latency. Optimize overruns without losing protection.
Use latest profile output for subsequent timings; no ongoing historical receipt collection.

### Latest full-run bottlenecks

Latest complete normal full observation: **2026-12-12**, run
`20261212T121622Z-060ae5f800844fff889774b6d719a80f`, **PASS, 75/75 commands**.
Gate wall time was **1,592.18s (26m 32s)**; summed child time **1,589.03s**,
bookkeeping **3.15s**, and all three unit hosts together **0.053s**.
The five-minute gate target was missed by **1,292.18s**. This is a host-level observation,
not per-case profiling, a controlled speedup comparison or native performance evidence.

| Normal host | Seconds | Share of gate |
| --- | ---: | ---: |
| `tests/dashboard.lua` | 369.28 | 23.2% |
| `tests/legacy_ready_scroll.lua` | 349.41 | 21.9% |
| `tests/native_viewport.lua` | 288.35 | 18.1% |
| `tests/display_cache.lua` | 86.54 | 5.4% |
| `tests/render_diff.lua` | 84.73 | 5.3% |
| `tests/setter_allocation.lua` | 83.07 | 5.2% |
| `tests/render_transactions.lua` | 80.20 | 5.0% |
| `tests/integration/test_startup_recovery.lua` | 77.15 | 4.8% |
| `tests/collection_continuity.lua` | 48.39 | 3.0% |
| `tests/scroll_performance.lua` | 41.62 | 2.6% |
| `tests/refresh_continuity.lua` | 37.53 | 2.4% |

These eleven hosts account for **97.1%** of gate time. The top three account for
**63.2% (16m 47s)**; even eliminating their entire cost would leave **9m 45s**,
so splitting only those three cannot meet the target.

Recommended next bounded migration choices, not active assignments:

1. **Dashboard/embedded selftests:** `tests/dashboard.lua` runs the shipped
   `SelfTests.Run()` as well as additional host checks. Separate minimal policy units,
   representative lifecycle integration and mapped exhaustive matrices; coordinate with
   production test-only code removal. The run does not isolate the cost of each component.
2. **Shared viewport/scrolling family:** `legacy_ready_scroll.lua` extracts fixtures and
   surfaces from `native_viewport.lua`, `refresh_continuity.lua` and production SelfTests,
   uses private-upvalue lookup and debug hooks, and repeats rich account-size matrices.
   `native_viewport.lua` also extracts shared fixture text and loads the shipped selftests.
   Untangle reusable host fixtures before retiring either owner; retain normal fallback,
   coalescing, publication/reentry, binding/hover and same-clock parity safety. Map exhaustive
   growth/burst/instrumented workloads to required extended risks.
3. **Cache/render family:** the four cache/render/allocation hosts above cost **334.54s**
   combined. Preserve normal ownership/invalidation, throwing/reentrant refusal and physical
   clearing/parity while separating pure policy and rich stress. The unresolved display-cache
   SIGSEGV remains a distinct deferred risk, not explained by this timing.

The already migrated startup integration remains a **77.15s** follow-up optimization
candidate, not permission to discard its normal safety cases. Use the existing
[family coverage proposals](test-categorisation.md#remaining-family-migrations--proposals-not-active-assignments)
when settling each assignment; timing alone does not decide U/N/E ownership.

Latest complete extended observation: run
`20261212T124747Z-dc017c9b175b48ab90652b8420f49e34`, **PASS, 23/23 commands**,
**1,829.64s (30m 30s)** gate time; the extended-only startup host took **216.02s**.
Extended overlaps normal hosts and this was a separate observation: do not infer the
extended-only cost by subtracting the two gates.

Raw latest full/extended/unit results and command logs are retained under ignored
`artifacts/validation/latest-<profile>/`; the latest affected output remains there too.
Old source snapshots, candidate diffs, checkpoints and completed-run collections are removed.
The unresolved crash's original result/log records remain in
`artifacts/u22-comparison/writer/run-29/` and
`artifacts/u22-comparison/source/primary-triage-{1,2,3}/`, without the old baseline source copy.
These historical crash records are not executable validation dependencies or fresh PASS.

Native API behavior, estimate accuracy and the deferred standalone Lua SIGSEGV are separate
questions. A process crash is a failed/incomplete check, not a reason to retry into green.
Ace remains deferred. Reporting-only edits need no runtime reruns or independent review.
