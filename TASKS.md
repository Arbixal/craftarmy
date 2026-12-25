# TASKS — CraftArmy

> Current assignments only. Requirements and all unstarted/deferred work live in
> [PLAN](PLAN.md); reusable coverage lives in the [test map](docs/references/test-categorisation.md).
> Git holds completed contracts and execution history.

## Current state

**N01–N07 and N11 are COMPLETE and qualified. No implementation slice is assigned.**
All46 original registration templates remain normal in eight new LuaUnit hosts:
170 methods and26 intended assertion RED/restored GREEN probes. Existing N08–N10 remain
normal; all11 native hosts pass both final gates. Coverage and exact boundaries live in the
[native retirement map](docs/references/test-categorisation.md#native-viewport-owner-retirement).

Independent replacement/coverage and actual-deletion/consumer/routing reviews **PASS SOURCE
ONLY**. Primary owns actual Git comparison and final gates; no independent reviewer runtime
is claimed. The1,521-line native legacy owner and its sole-enabled source-mutation recipe
are removed. All11 replacement mappings, shared supports, genuine generic-private consumers
and Repair rejection guard remain. Production and validation-runner semantics are unchanged.

N01 observes all16 distinct installation-original widgets/slots, including offscreen
generations, and measures actual wheel handling. N11 uses fresh real collector/Commands
sessions and ordinary functions. The user-approved N03 exception reads only
`capabilityRetired` in the original nested-options case; no private mutation, generic
observer expansion or other private fields are authorized.

Remaining inventory:79 groups/575 templates;13 legacy owners,11 for migration.
Diagnostics/GuideProbe remain intentionally retained. Current plans:
full174/integration53/unit8/extended61,107 Lua inputs. Explicit integration/unit/extended
profiles were not newly executed; full/affected provide qualification. All earlier qualified
migrations, retained embedded seed and genuine Commands↔SelfTests edges remain.

### Latest qualification

Both reports declare actor PRIMARY and stable inputs (`input_stable: true`).

| Check | Latest result |
| --- | --- |
| Normal full | **174/174 PASS**,2,303.300844s (38m23s); child2,296.532673s, bookkeeping6.768171s |
| Freshly user-approved/notified affected | **129/129 PASS**,888.674706s (14m49s); child883.603277s, bookkeeping5.071430s |
| New N01/N02/N03/N04/N05/N06/N07/N11 hosts | **14/12/27/64/22/10/6/15 PASS** in both gates;170 methods/26 probes |
| Existing native publication/repair/input | **20/29/18 PASS** in both gates |
| Retained dashboard registry (full) | **401/401 PASS** |
| Mapped extended startup (affected only) | **233/233 PASS**,233.396s; Core extended hosts not selected |
| Runner / structural regressions | **169/169 /33/33 PASS** in both gates |
| Syntax / lint / style / current structure / whitespace | **PASS**;107 Lua syntax inputs |
| Display cache (both gates) | **76/76**,4,412,648 assertions, empty stderr; diagnostics retained |
| Eight unit hosts (full) | **PASS**,2.703579s total; affected selected no units |

Reports: `artifacts/validation/latest-full/results.json`
(`20261224T071345Z-f51a277702264c3eb01a11c19586a7c8`) and
`artifacts/validation/latest-affected/results.json`
(`20261224T080043Z-fde42320286e4bc5885fb8f234701791`).
The affected129-command approval followed displayed exact argv/reasons, mixed comparable
timings664.866s (128 fresh-full checks) plus235.090s (prior startup), and deferral warning.
Its token was `76fb9cc0d79fa448bd271466cef85f524b47a851b874290414bf6d1a55e90f33`.
Both gate approvals are consumed; every future extended batch needs fresh approval.

The five-minute full target is unmet by2,003.300844s. Migrated L/S/native runtime hosts total
467.534/179.733/458.430s; measured optimization and O01/O02 remain future work, not assignments.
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

Existing unrelated work stays in place. The N batch is complete; approvals are consumed.
No automatic retry, new full/affected/extended batch, package installation, ASan build,
whole-dashboard retirement or broad production selftest separation is assigned.
Older unit/extended-profile output directories retain schema1
results and need scoped disposition before reuse; qualification through full/affected is
not a fresh execution of those profiles.
Use OpenAI models for delegation; ask before future delegated context compaction.
Instruction/README changes, secrets, destructive actions and publication retain their
existing approval boundaries: no secret access, commit, push, deployment or release permission.
Use [AGENTS](AGENTS.md), `living-plan` and `agent-handoff`; historical READY labels and
operation approvals do not reactivate completed work. Reporting-only maintenance needs
no runtime rerun or separate review.

**Next:** user selects the next bounded slice from the remaining inventory; primary scopes
it before a writer or runtime batch starts. Until then, pause.
