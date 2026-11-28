# U21 — allocation-free ready setter lookup delivery

WRITER implementation evidence, 2026-11-27; revision1 of the
[settled contract](performance-u21-contract.md). Not independent review, PRIMARY
acceptance, client/API behavior or native performance evidence.

## Candidate and comparison

Actual dirty/new baseline: `artifacts/u21-comparison/manifest.json`, SHA256
`8bd7aa9e6e956ba0256a4d3d29d532577f4c931d9d8dfcf17f2e17460f9d4650`.
Baseline Dashboard SHA256
`cc4b11bb30bc96a5584101a2fc94df0c217e4aa5a9c4f0df0c01594661faf273`.
No HEAD-only comparison or rebaseline. PRIMARY preflight and WRITER's separate
initial audit both report953 protected paths, accepted U19 bytes/HEAD/index preserved.
Final candidate hashes/full diff and complete command/result index are frozen at
`artifacts/u21-comparison/writer/run-7/results.json` and its sibling files.
Dashboard SHA256 `9878c2485df6af1b044a7e752074d216fab290f5bd9f3877819e752cabac838d`;
new runner SHA256 `765d09014a6caae659c2690bca9ed7374ff2429c0feb2c61d12c71f04ab48259`.

Only three Dashboard regions change: loaded marker `0.2.0-mvp+u21.1`, one private
`matchingSetting` directly before unchanged `recordSetting`, and legacy Render-local
`draw`. The inverse audit reconstructs the exact baseline by reversing those regions.
`tests/refresh_continuity.lua` matches PRIMARY's exact two-marker-only expected bytes.
No other existing source/test change; all earlier U19 assertions/stress remain intact.

## Implementation semantics

The optimized branch requires `admitted and reuse and group and setters`. It reads
`w[method]` once at the old candidate boundary, validates without allocating, invalidates
the same ledger on unsupported arguments, and asserts `paintCurrent` before resolving
previous and after comparison. A miss retains the original guard, method re-read,
physical call, guard and unchanged post-call `setting`/`recordSetting` path.

The comparator returns validity and exact equality separately. It checks arity0–4,
function identity, method identity, nil/boolean/string/finite numbers, full argument
validation despite earlier mismatch, explicit trailing nil and Lua primitive equality.
The existing previous-expression can resolve **false** after a failed same-paint alias;
the comparator treats that sentinel as no prior tuple, just like unchanged `sameSetting`.
Exact hits record the same previous immutable primitive tuple, never mutate it, and
retain fresh per-paint ledgers/settings/seen/widget maps. No map recycling/history links,
guard relaxation, native/shared/non-ready optimization or changed publication/epochs.

## Fixture method and rejecting evidence

`tests/setter_allocation.lua` compiles only the inspected helper prefix of unchanged
`tests/legacy_ready_scroll.lua`, which compiles widget/native/surface/fixture helper-only
slices. No old case body/list runs for new-fixture setup. The sole optional `--baseline`
changes ONLY Dashboard's loader to the frozen U21 preimage, without copying/installing it.

Counts use debug call/return hooks on the **actual unchanged `setting` identity**.
Its one literal table constructor follows the function/arity gate; each rich call's
return hook independently sees that local `entry` table and its valid gate, and requires
literal count equal call count. No Render/callback wrapper alters ready admission for
these counts. Hook overhead is not CPU evidence. Exact tuple identity tests independently
reject baseline even when physical operations and complete surfaces already agree.

Final focused pair: `writer/run-5/results.json` under `artifacts/u21-comparison/`:

- `lua5.1 tests/setter_allocation.lua --baseline`: exit1,15groups pass/10fail,
  5,748,352assertions. Eight genuine constructor-budget failures and two exact-hit tuple
  identity failures, **not marker failures**; semantic/control assertions pass.
- `lua5.1 tests/setter_allocation.lua`: exit0,25groups/5,603,806assertions, no failures.
- `python3 -B artifacts/u21-comparison/audit.py`: exit0, three-region inverse,
  exact marker adaptation and953 protected paths/HEAD/index/staged diff preserved.

Full logs: `writer/run-5/baseline.log`, `green.log`, `audit.log`; frozen runner/source
alongside them. All paths in this report's writer references are relative to the U21 packet.

| Qualified ready path, both48/96rows | Baseline actual literals | Candidate actual literals | Required ceiling | Widget calls / Check |
| --- | ---: | ---: | ---: | ---: |
| legacy or repaired-disabled fallback, one3row move | 1814 | 169 | 200 | 568 / 19 |
| same paths, ten alternating3↔0moves | 18128 | 1668 | 2000 | 5673 / 190 |

The one-paint1814 reference is not an exact ten-move prediction: visibility/row content
changes yield18128, not18140. Candidate eliminates1645lookups on the single move and16460
across this ten-move sequence. Every remaining qualified constructor reaches the actual
literal; physical widget calls/guards are unchanged. These are operation counts only.

Controls retain exact baseline constructor counts with **zero helper calls**: healthy
native441; direct3294; retained/non-ready0; wrapped0; timer3294; publication3294.
No ready-native optimization or inferred real-client path.

## Semantic and preservation coverage

- Every whitelist method, nil/false/true/zero/±0/string versus number, arities0–4 and
  trailing nil; changed arguments/function identity, same-paint/across-paint hits/misses.
- Texture/visibility aliases, successful nil/true, false/number/string return rejection,
  failed alias nil-shadow; table/function/thread/userdata/NaN/±infinity/too-many arguments,
  invalid tails despite earlier method/function/arity/argument mismatch, nonfunction methods,
  throwing setters and full rebuild recovery. Baseline executes the same physical oracles.
- Fresh ledger/settings/seen/widget maps, snapshots of owned prior maps/entries, shared
  immutable hit identity and flat bounded100move mileage. Snapshot traversal deliberately
  excludes mutable widget **keys** and referenced UI/source graphs from immutable-node proof.
- Real-call and comparison-hit newer-paint return/throw reentry, no stale outer physical
  continuation/publication; root/options/epoch revocation and final-boundary failure/recovery.
- Independent exact destination on every measured move; old operation/body budgets,
  saved-root/fresh/row snapshots, exact row/tree binding, complete14cell/eight-tree surfaces,
  all physical rows' normal/Shift cell/tree hovers compared with same-clock strict Render.
  Rich growth and secondary hidden/recycled-tree transitions remain covered.

## Preserved failures and execution limits

- run-1 baseline exit1 includes eight real count REDs plus fixture errors: recursively
  snapshotting widget keys wrongly required physical widgets to be immutable; recovery
  programs incorrectly continued injecting during non-ready rebuild; excluded controls
  wrongly expected construction. run-2 fixes snapshot/rebuild/non-ready assumptions but
  still incorrectly expects wrapped constructors. Scripts/full logs retained.
- run-3 baseline exit1 is clean10 genuine REDs/13passing semantic-control groups.
- run-4 first candidate exit1:21groups pass/two fail. The return-value oracle caught the
  false previous sentinel after a failed setter. That candidate/source/log is immutable;
  corrected helper handles false without indexing it. No assertion or budget was weakened.
- run-5 adds domain parity/fresh seen-map/same-paint identity checks and exact baseline
  controls; final focused RED/GREEN above.
- One attempt to read the tool's automatically retained large shell-output file was denied
  `external_directory`; no retry or alternative access to that external path. Relevant
  repository entrypoints/helper slices and workload/dependency/termination inspection were
  already readable. This is not the historical independent executable denial, which remains
  NOT RUN and was never retried.

## Full regression and next gate

`python3 -B artifacts/u21-comparison/run.py writer` completed exit0 with shell timeout0:
**all19 exit0**, full exclusive logs/exact argv/exits/SHA256 at
`artifacts/u21-comparison/writer/run-6/results.json`. The command index is exactly the
new runner followed by all18 accepted U19 commands, in order; no reduced stresses,
truncation or concurrent jobs. New runner25groups/5,603,806assertions; U19 runner37groups/
21,656,897assertions; all512dashboard cases, all19U07 scenarios, K6/K7 supplements and
23diagnostic cases pass. Both structural commands and whitespace exit0.

The remaining complete suite totals (groups/assertions) are display cache76/4,325,624;
transactions38/2,284,059; native viewport106/3,530,233; render diff29/3,194,563;
scroll25/2,029,825; Cooking12/81,968; font continuity9/1,331,614;
collection31/859,923; refresh61/1,339,768; profession completion15/31,278;
gathering12/13,223; expansion16/221,046. Full outputs, not these summary counts, are
authoritative. Structural success is not Lua/client evidence.

WRITER separately checked every full19 log hash/exit/order, the exact U19 full18 suffix,
Dashboard/new-runner equality to run-5's pre-full19 snapshots and refresh equality to
PRIMARY's expected bytes. Final preservation/source inverse, post-report structural/
whitespace results, five-target hashes, baseline-relative diff and full evidence index
are in run-7. Seven other accepted U19 targets remain exact; Dashboard/refresh differ
only within U21 authority. All953protected paths and HEAD/rawindex/staged diff stay exact.

**WRITER COMPLETE** for pieces1–3 only. Review acceptance: None—not a review. No active
writer/check process remains; PRIMARY should freeze/dispatch FULL STATIC review of this
exact candidate before its separate full19 execution and local acceptance.

No measured bytes, time, FPS, latency, GC/leak cause, native API behavior or client
smoothness conclusion. Startup fallback and U20 L1 are untouched. No native request,
installation, dependency, Git mutation or release. Required next gates: frozen complete
candidate → independent FULL STATIC review → separately attributed PRIMARY full19/local
acceptance. Implementation COMPLETE is not independently verified or released.
