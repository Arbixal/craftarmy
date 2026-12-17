# TASKS — CraftArmy

> Active assignments only. Requirements, decisions and all unstarted/deferred work live
> in [PLAN](PLAN.md). Git holds completed contracts and execution history.

## Active implementation

None. G02 fixture/source decoupling is complete, independently source-reviewed and qualified.
Lazy profession/collection supports and shared-schema1 eight-profession seeds replace all
foreign profession/collector helper and embedded K09 acquisition. Nine-module viewport
namespaces omit incidental SelfTests/Commands loading; genuine Commands event/capture and
dashboard SelfTests.Run coverage remain. Both storage facades and all228 authored path
identities/relationships/ranks/costs remain protected. Coverage:
[G02 closure](docs/references/test-categorisation.md#g02-implementation-preparation).

Normal full106/106 PASS in1,809.261s (30m09s); freshly approved affected101/101 PASS in
1,944.873s (32m25s), including all three mapped extended hosts. Both inputs stable.
Runtime8/8, fixture/path19/19, runner126/126 and all selected legacy owners PASS.
Repository lint/style, syntax/structure/whitespace PASS. Cache76/76 retains4,412,648
assertions, all41 fine/50 phase pairs balanced and empty stderr in both batches.
Six full-profile units total2.216s; the five-minute full target remains unmet.
Latest results: `artifacts/validation/latest-full/` and `artifacts/validation/latest-affected/`.

Independent source/coverage and correction reviews PASS; Git scope is primary-attributed
because reviewer Git access was unavailable. Previously dirty/untracked files have no
independent immediate pre-G02 snapshot proof. Earlier failed/interrupted attempts remain
failures, not relabelled PASS. No host retirement, production separation, native crash
fix or controlled speedup is claimed. G01 closure remains in its coverage reference.

**Next:** select a remaining bounded semantic/G03/G04 slice from PLAN; no new writer,
gate, retry or retirement is assigned. All qualification approvals are consumed.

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

**Roadmap context:** remaining semantic/production migration work is in the
[source-backed remaining inventory](docs/references/test-categorisation.md#remaining-migration-inventory).
The group-level inventory and G01/G02 fixture adoption are complete. Other possible
planning scopes remain independent P1 embedded/viewport slices with actual fixture needs settled. Priorities,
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

No whole-dashboard retirement or further extended execution is approved. The five-minute
normal gate target remains unmet. Older unit/extended-profile outputs are preserved and
need scoped disposition before those output directories can be reused; migration hosts were
exercised by full/affected, including the replacement public-helper unit.

Use [AGENTS](AGENTS.md), `living-plan` and `agent-handoff` for the current workflow.
Old READY labels, checkpoint/review loops and historical operation approvals are not
standing instructions and must not reactivate completed work.
