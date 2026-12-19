# TASKS — CraftArmy

> Active assignments only. Requirements, decisions and all unstarted/deferred work live
> in [PLAN](PLAN.md). Git holds completed contracts and execution history.

## Active implementation

None. **B29, B34, N08, N09 and N10 are complete and qualified.** Independent
source/coverage and actual-deletion source reviews PASS; reviewers did not execute tools.
Git scope and validation are primary/implementer-attributed. All five replacements remain
normal integration;31 replaced templates and exclusive helpers are removed. Shared S01
seed/oldCase, B35 redraw support, N01–N07 and N11 actual-collector cases remain.
Coverage maps: [B29](docs/references/test-categorisation.md#b29-storage-migration-replacement),
[B34](docs/references/test-categorisation.md#b34-storage-reentry-replacement),
[native](docs/references/test-categorisation.md#n08n09n10-native-replacements).

Normal full **123/123 PASS** in1,847.914s (30m48s); freshly approved affected
**107/107 PASS** in1,660.011s (27m40s), including all three extended hosts (4/1/233 methods).
Both inputs stable. B29/B34/N08/N09/N10 pass38/37/20/29/18 methods and all44 intended
RED/restored GREEN probes in both gates. Dashboard468/468, native51 groups, cache76/76
with4,412,648 assertions and runner131/131 PASS. Repository lint/style, all78 syntax inputs,
current structure and whitespace PASS. Seven full units total2.207s; affected unit0.008s.
Latest outputs: `artifacts/validation/latest-full/` and `artifacts/validation/latest-affected/`.

The earlier combined smoke remains INTERRUPTED120s/SIGTERM143, not PASS or SIGSEGV;
corrected individual checks and final gates are separate executions. Review findings and
unused-alias lint failure were corrected, not waived. Denied cleanup was subsequently
explicitly approved. No controlled speedup, five-minute target acceptance, native crash
fix, whole-owner retirement or G03 production separation is claimed.

**Next:** select another bounded remaining roadmap slice. G01/G02/B32/B33 also remain
complete and qualified. The107-command batch approval is consumed; no further writer,
gate, automatic retry, commit or push is assigned.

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
The group-level inventory, G01/G02 fixture adoption and B29/B34/N08–N10 replacements
are complete; other P1 embedded/viewport slices remain unassigned. Priorities,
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
need scoped disposition before those output directories can be reused; prior migrations were
exercised by full/affected, not qualification of the five current replacements.

Use [AGENTS](AGENTS.md), `living-plan` and `agent-handoff` for the current workflow.
Old READY labels, checkpoint/review loops and historical operation approvals are not
standing instructions and must not reactivate completed work.
