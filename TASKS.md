# TASKS — CraftArmy

> Active assignments only. Requirements, decisions and all unstarted/deferred work live
> in [PLAN](PLAN.md). Git holds completed contracts and execution history.

## Active implementation

None. **L01–L04 are complete and qualified.** Each slice passed independent source/
coverage/exception review; complete-family and actual-deletion reviews PASS. Primary
confirmed the whole 1,244-line legacy owner removal and unchanged production/pre-existing
supports. The detached `legacy_viewport.lua` helper and its setter/fixture consumers remain.
Coverage and the narrowly approved observer exception:
[L01–L04 mapping](docs/references/test-categorisation.md#l01l04-legacy-scroll-replacement).
Reviewer shell access was denied; independent review is source-based, while focused
executions are implementer-attributed and both final gates are primary-attributed.

Latest primary qualification: normal full **141/141 PASS** in **2,395.282s (39m55s)**;
freshly approved/notified affected **101/101 PASS** in **827.906s (13m48s)**. Both inputs
stable. L01/L02/L03/L04 pass 27/28/38/92 methods and all 80 behavioral intended assertion
RED/restored GREEN probes in both gates; inspector negatives are separately identified.
Affected ran only mapped extended startup, **233/233 PASS** in 271.346s.
Runner 141/141, all 89 syntax inputs, lint/style, current structure and whitespace PASS.
Full cache passes 76/76 with 4,412,648 assertions; affected does not execute cache.
Seven full unit hosts total 2.392s; affected selected no unit hosts. Latest reports:
`artifacts/validation/latest-full/` and `artifacts/validation/latest-affected/`.

G01/G02/B29/B32–B36/N08–N10 remain complete and qualified. The five-minute full target
remains unmet; migrated L hosts total 541.444s in full. No controlled speedup, native crash
fix or G03 production separation is claimed. Both batch approvals are consumed.

**Next:** user selects another bounded remaining roadmap slice; no writer, gate, automatic
retry, commit or push is assigned. Use OpenAI models for delegation. Fresh implementation/
review sessions were approved for this completed batch, never concurrent writers; stop
to ask before any future delegated context compaction.

### Known crash risk

User explicitly directed independent migration work to continue despite the intermittent
display-cache SIGSEGV. This does not convert failed/unrun checks to PASS or waive safety
coverage/review. Retain `tests/display_cache.lua`'s reviewed, flushed outer phase/case CPU/heap
instrumentation and41 fine96-row checkpoints, preserving assertions, counts, call order and
error handling. The passing replay does not explain or fix the earlier SIGSEGV.
Heap samples/deltas are not cumulative allocation or true peak. On recurrence, preserve the
last markers and report the actual failure; do not silently skip or automatically retry.

Latest memory diagnostic:1,767 once-per-second samples in
`/tmp/opencode/craftarmy-memory-glklo78z/`. Validator RSS after startup stayed22.78–23.24MiB;
display-cache reported226.34MiB RSS high-water, then settled at143.43MiB. System available
memory stayed≥27.79GiB; no swap use, PSI stalls, allocation stalls or OOM kills. No evidence
of accumulating validator memory or system exhaustion in this execution; no proof that
leaks/native allocator defects are absent. Sampling may miss short-lived processes/spikes;
high-water marks are OS-reported, not Lua live-object measurements. Details:
[memory observation](docs/references/testing-redesign.md#latest-memory-observation).

Last native-crash execution is preserved at
`/tmp/opencode/craftarmy-cache-prior-failure-578vgvon.log`. Its last durable marker identifies
the96-row cached/strict comparison at `tests/display_cache.lua:145`, not an operation within
it: ordinary body prints were buffered. Fine checkpoints were added afterward; no failing
fine checkpoint has been captured. The user supplied two valid WSL Lua ELF cores under
`artifacts/wsl-crash-*-_usr_bin_lua5.1-11.dmp` (PIDs885397/1366465), both Git-ignored.
Their embedded executable build IDs match installed Lua5.1.5-9build2. Both show the same
native dispatch site and reconstructed Lua caller `Storage.lua:1743` (`catalogue(owned)`).
The catalogue upvalue points to a malformed test-only `modelCounts` counter wrapper from
pre-rewrite `tests/display_cache.lua:98`; its surviving prototype has upvalues `s`, `label`, `original`.
Native dispatch reads the invalid header as a C closure and calls its prototype address
in non-executable writable heap memory. This is an immediate failure mechanism, not proof
of which write/free caused it. A GC/closed-upvalue lifetime/barrier interaction around
`debug.setupvalue` is a hypothesis, not a confirmed fix or production Storage defect.
Details: [core observation](docs/references/testing-redesign.md#native-core-observation).
Incomplete Memcheck evidence remains
at `/tmp/opencode/craftarmy-cache-memcheck.log`; zero reported errors is not complete coverage.
ASan remains explicitly cancelled.

**Roadmap context:** semantic/production migration work and selected-slice boundaries are in the
[source-backed remaining inventory](docs/references/test-categorisation.md#remaining-migration-inventory).
The group-level inventory, G01/G02 fixture adoption and B29/B34/B35/B36/L01–L04/N08–N10
replacements are complete; remaining P1 slices are unassigned. Priorities,
exact registration-group membership, retained coverage and closure dependencies live there,
not in a duplicated active queue. Retain the pre-rewrite focused result as NOT REPRODUCED, not proof
of a runtime defect or fix. No new lifetime-GC schedule or speculative production change is assigned.
Independent migration may still continue under the existing known-risk disposition from the
[roadmap](PLAN.md#testing-redesign--current-engineering-priority), retaining these diagnostics.
Prior run approvals, including the G01 affected/full qualification, are consumed;
no automatic retry, extended batch, package installation or ASan build is authorized.
G02 full/approved-affected validation completed after full implementation and source review.
Whole-dashboard retirement and broad production selftest separation are not assigned.
Existing unrelated work stays in place. Latest priorities:
[testing strategy](docs/references/testing-redesign.md#latest-full-run-bottlenecks).

No whole-dashboard retirement or unrelated extended execution is approved. The five-minute
normal gate target remains unmet. Older unit/extended-profile outputs are preserved and
need scoped disposition before those output directories can be reused; prior migrations were
exercised by full/affected rather than new executions of those profile output directories.

Use [AGENTS](AGENTS.md), `living-plan` and `agent-handoff` for the current workflow.
Old READY labels, checkpoint/review loops and historical operation approvals are not
standing instructions and must not reactivate completed work.
