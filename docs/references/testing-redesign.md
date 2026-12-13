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

Native API behavior, estimate accuracy and the deferred standalone Lua SIGSEGV are separate
questions. A process crash is a failed/incomplete check, not a reason to retry into green.
Ace remains deferred. Reporting-only edits need no runtime reruns or independent review.
