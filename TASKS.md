# TASKS — CraftArmy

> Current assignments only. Requirements and all unstarted/deferred work live in
> [PLAN](PLAN.md); reusable coverage lives in the [test map](docs/references/test-categorisation.md).
> Git holds completed contracts and execution history.

## Current state

**B27 is COMPLETE and qualified. No implementation slice is assigned.**
Independent replacement, retained-producer/consumer and actual-deletion reviews
**PASS SOURCE ONLY**. Primary owns actual Git scope/comparison and final gate execution;
reviewer shell access was denied. No independent runtime re-execution is claimed.

All14 K09 templates/50 expanded cases remain normal in the three replacement hosts,
with34 behavioral fault/restoration probes and three exception-cleanup regressions.
Detailed coverage is maintained in the
[B27 map](docs/references/test-categorisation.md#b27-native-knowledge-replacements).
The user-requested deferred normal full and freshly approved affected gates both passed.
Their approvals are consumed; every future extended batch needs fresh exact-batch approval.
No whole-dashboard retirement, new gameplay behavior/public API, G03 separation or unrelated
migration is assigned.

### Completion boundary

Implemented inert/fresh `knowledge_native`, U/L/S hosts, exact catalog edges/risks,
runner regressions and the [14-template map](docs/references/test-categorisation.md#b27-native-knowledge-replacements).
All50 expanded original domains remain normal, including175 history sequences,35 real
acquisition drift sequences, ownership21/14/42/7, rich228-path eight-pack budget and both
payload/assembled-DB budgets. There are34 named ordinary assertion RED/restored GREEN
fault checks; exact native capture-limit controls also pass. Existing supports unchanged.
The retained embedded S01 seed needs the rich producer even though G02 detached host
consumers. It now uses local unregistered `scanNativeSeed()`, not a deleted-case lookup.
Its496 lines retain the original193 path inputs/fixture construction without evaluator-only
expectations; existing K2 supplies Inscription35. All228 paths, eight genuine scans into
one schema1 account, currencies/gear/times/build, observer restoration and lazy cache remain.
Normal `integration.embedded_native_seed` checks the real retained lifecycle consumer,
independent rich shape/totals/budget, supplementary Accounts parity, cache reuse and
third-scan refusal followed by restored bindings and a complete fresh retry.
Primary verified input equality to HEAD minus21 evaluator-only fields and exact outside-scope
equality after the reviewed K09 removal, producer/call replacement and approved blank cleanup.
Net addon source reduction:909 lines. No K09 registrations were restored.
There remain87 migration groups/621 templates;14 legacy owners,12 for migration.

Current plans: full159/integration46/unit8/extended54,99 Lua inputs. The explicit integration,
unit and extended profiles were not newly executed; full/affected provide qualification.
S01–S05 owner retirement and the bounded addon-code SCC exception remain qualified;
genuine Commands↔SelfTests edges remain. No observer exception was expanded.

### Latest qualification

Both reports declare actor PRIMARY and stable inputs (`input_stable: true`).

| Check | Latest result |
| --- | --- |
| Normal full | **159/159 PASS**,2,026.188032s (33m46s); child2,020.341663s, bookkeeping5.846368s |
| Freshly user-approved/notified affected | **130/130 PASS**,1,265.507855s (21m06s); child1,260.567437s, bookkeeping4.940418s |
| B27 U/L/S/embedded seed | **6/11/9/2 PASS** in both gates;34 probes and three exception-cleanup regressions retained |
| Retained dashboard registry | **401/401 PASS** in both gates |
| Mapped extended oversized / validation / startup (affected only) | **4/1/233 PASS**,0.558914/0.203906/235.090371s |
| Runner / structural regressions | **160/160 /33/33 PASS** in both gates |
| Syntax / lint / style / current structure / whitespace | **PASS**;99 Lua syntax inputs |
| Display cache (both gates) | **76/76**,4,412,648 assertions; all41 fine checkpoint pairs, empty stderr |
| Eight unit hosts (full) | **PASS**,2.569678s total; affected selected B27 unit only,0.453587s |

Reports: `artifacts/validation/latest-full/results.json`
(`20261222T134734Z-b5406e27d5b44191a523da604496ac0d`) and
`artifacts/validation/latest-affected/results.json`
(`20261222T215015Z-22063b41ee594fb88be9a92eb5f5d87f`).
The affected130-command manifest token was
`225c611c167e80674bcd128086d1806c27993b0b85c9d82ea92a35e079c2d424`;
user approval followed exact scope/argv/reasons, mixed comparable child timings1,203.354s
for128 checks (two Core extended durations/new batch total UNKNOWN) and deferral-impact warning.
Both gate approvals are consumed. The explicit extended profile was not executed.

G01/G02/B27/B29/B32–B36/L01–L04/S01–S05/N08–N10 remain complete and qualified.
Fourteen legacy owners remain, twelve for migration; Diagnostics/GuideProbe are retained.
The five-minute full target is unmet by1,726.188032s. Migrated L/S runtime hosts total420.852346/154.496725s;
measured S/L optimization and O01/O02 remain future work, not new assignments.
No controlled speedup, crash fix or G03 production separation is claimed.
Priority evidence: [latest bottlenecks](docs/references/testing-redesign.md#latest-full-run-bottlenecks).

### Known crash risk

User explicitly directed independent migration work to continue despite the intermittent
display-cache SIGSEGV. This does not convert failed/unrun checks to PASS or waive safety
coverage/review. Retain `tests/display_cache.lua`'s reviewed, flushed outer phase/case CPU/heap
instrumentation and41 fine96-row checkpoints, preserving assertions, counts, call order and
error handling. Passing gates do not explain or fix the earlier SIGSEGV.
Heap samples/deltas are not cumulative allocation or true peak. On recurrence, preserve the
last markers and report the actual failure; do not silently skip or automatically retry.

Latest memory diagnostic:1,767 once-per-second samples in
`/tmp/opencode/craftarmy-memory-glklo78z/`. Validator RSS after startup stayed22.78–23.24MiB;
display-cache reported226.34MiB RSS high-water, then settled at143.43MiB. System available
memory stayed≥27.79GiB; no swap use, PSI stalls, allocation stalls or OOM kills. No evidence
of accumulating validator memory or system exhaustion in that execution; no proof that
leaks/native allocator defects are absent. Sampling may miss short-lived processes/spikes;
high-water marks are OS-reported, not Lua live-object measurements.
[Memory observation](docs/references/testing-redesign.md#latest-memory-observation).

Last native-crash execution:
`/tmp/opencode/craftarmy-cache-prior-failure-578vgvon.log`. Its last durable marker identifies
the96-row cached/strict comparison at `tests/display_cache.lua:145`, not an operation within
it: ordinary body prints were buffered. Fine checkpoints were added afterward; no failing
fine checkpoint has been captured. Two user-supplied valid WSL Lua ELF cores remain Git-ignored
at `artifacts/wsl-crash-*-_usr_bin_lua5.1-11.dmp` (PIDs885397/1366465).
Their executable build IDs match installed Lua5.1.5-9build2. Both show the same native
dispatch site and reconstructed Lua caller `Storage.lua:1743` (`catalogue(owned)`).
The catalogue upvalue points to a malformed test-only `modelCounts` counter wrapper from
pre-rewrite `tests/display_cache.lua:98`, with surviving upvalues `s`, `label`, `original`.
Native dispatch reads the invalid header as a C closure and calls its prototype address
in non-executable writable heap memory. This is an immediate mechanism, not proof of the
invalidating write/free. GC/closed-upvalue lifetime/barrier interaction around `debug.setupvalue`
is a hypothesis, not a confirmed fix or production Storage defect.
[Core observation](docs/references/testing-redesign.md#native-core-observation).
Incomplete Memcheck evidence remains at `/tmp/opencode/craftarmy-cache-memcheck.log`;
zero reported errors is not complete coverage. ASan remains explicitly cancelled.
The pre-rewrite focused diagnostic is **NOT REPRODUCED**, not proof of a defect or fix.
No new lifetime-GC schedule or speculative production change is assigned.

## Boundaries and next action

Existing unrelated work stays in place. Both B27 final batch approvals are consumed.
No automatic retry, new full/affected/extended batch,
package installation, ASan build, whole-dashboard retirement or broad production selftest
separation is assigned. Older unit/extended-profile output directories retain schema1
results and need scoped disposition before reuse; qualification through full/affected is
not a fresh execution of those profiles.
Use OpenAI models for delegation; ask before future delegated context compaction.
Instruction/README changes, secrets, destructive actions and publication retain their
existing approval boundaries: no secret access, commit, push, deployment or release permission.
Use [AGENTS](AGENTS.md), `living-plan` and `agent-handoff`; historical READY labels and
operation approvals do not reactivate completed work. Reporting-only maintenance needs
no runtime rerun or separate review.

**Next:** user selects the next bounded slice from the remaining inventory; primary scopes it
before a writer or runtime batch starts. Until then, pause.
