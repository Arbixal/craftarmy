# TASKS — CraftArmy

> Current assignments only. Requirements and all unstarted/deferred work live in
> [PLAN](PLAN.md); reusable coverage lives in the [test map](docs/references/test-categorisation.md).
> Git holds completed contracts and execution history.

## Current state

**No implementation slice is assigned. S01–S05 are COMPLETE and qualified.** All23
original templates remain normal in69 LuaUnit methods (20/12/14/17/6). The user-approved
retirement removes the entire1,010-line `tests/scroll_performance.lua` owner and maps its
exact catalog path to all five replacements at the
[maintained anchor](docs/references/test-categorisation.md#s01s05-scroll-performance-retirement).
Shared supports remain; production is unchanged. The special L observer was not used or expanded.

All five independent source/coverage reviews, complete-family/source-consumer review,
actual-deletion reviews and final tooling source/correctness review **PASS SOURCE ONLY**.
Reviewer shell access was denied; primary owns actual Git scope/final gate execution,
and implementers own focused executions. This is not independent runtime re-execution.

The user approved the bounded retirement-validator SCC exception and exact corresponding
`tools/README.md` sentence: retirement-reachable multi-component cycles are allowed only
when **every** complete SCC member is genuine, correctly classified addon Lua `code`.
Self-loops, all other cycles, historical blockers on every side branch and retirement chains remain
rejected. Genuine Commands ↔ SelfTests edges were retained, not deleted to pass validation.

### Latest qualification

Both reports declare actor PRIMARY and stable inputs (`input_stable: true`).

| Check | Latest result |
| --- | --- |
| Normal full | **150/150 PASS**,2,603.431904s (43m23s); child2,597.180371s, bookkeeping6.251533s |
| Freshly user-approved/notified affected | **115/115 PASS**,1,228.961129s (20m29s); child1,224.014999s, bookkeeping4.946131s |
| S01/S02/S03/S04/S05 | **20/12/14/17/6 PASS** in both gates, including behavioral fault/restoration checks; full220.939860s, affected198.039s total |
| Mapped extended startup (affected only) | **233/233 PASS**,257.674708s; Core extended parsed, not executed/newly qualified |
| Runner / structural regressions | **158/158 /33/33 PASS** in both gates |
| Syntax / lint / style / current structure / whitespace | **PASS**; full94 Lua syntax inputs |
| Display cache (both gates) | **76/76**,4,412,648 assertions; all41 fine checkpoint pairs, empty stderr |
| Seven unit hosts (full) | **PASS**,2.419633s total; affected selected none |

Reports: `artifacts/validation/latest-full/results.json`
(`20261221T223104Z-1e06f73dcbaf4166bdf0c16f4675ea08`) and
`artifacts/validation/latest-affected/results.json`
(`20261221T231555Z-9b74038340214d6cb9cef973613cb66c`).
The affected115-command manifest token was
`7006c0a255f2a193259ba7f4b40ff8c91259554180a8fd86438c50b69e6faa2f`;
user approval followed exact scope/argv/reasons, mixed observed estimate1,271.321s
(~21m11s; actual new batch UNKNOWN) and deferral-impact warning.
Both gate approvals are consumed. The explicit extended profile was not executed.

G01/G02/B29/B32–B36/L01–L04/N08–N10 remain complete and qualified.
Fourteen legacy owners remain, twelve for migration; Diagnostics/GuideProbe are retained.
The five-minute full target is unmet by2,303.431904s. Migrated L runtime hosts total536.064472s;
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

Existing unrelated work stays in place. No automatic retry, new full/affected/extended batch,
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

**Next:** user selects the next bounded P1 slice from the
[remaining inventory](docs/references/test-categorisation.md#remaining-migration-inventory);
primary scopes it before any writer or batch starts. Until then, pause.
