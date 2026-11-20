# U16a — Independent review and acceptance evidence

## Scope and revision

Staged ready-list scrolling, preserving full refresh/handoff validation. User explicitly
approves the staged boundary; [contract](scroll-u16-contract.md), [run state](../../TASKS.md#u16a--ready-list-scrolling-refresh-validation-unchanged).
Checkpoint HEAD `cfb72b54b0903f9cb43a4c9be9ccd1d088d03fc2` was committed/pushed before
implementation. This delivery remains local/uncommitted; checkpoint Git authority is consumed.

Comparison base is the five immutable actual-tree preimages under ignored
`artifacts/u16a-comparison/`, not the initial commit or the earlier partial-failure hashes.
Full six-file delivery diff: **52081bytes**, SHA256
`9f77265537ae6aa91395bba15e490ce0790474bfb99c3593ca62a0f27226269b`.
Final six target hashes are recorded in TASKS and `delivery-hashes.json` in that packet.
One exact PRIMARY contract amendment is recorded in `primary-amendments.json`.

## Independent static review —2026-11-20

Verifier `ses_e0d090be5ffebV7zMDwmGouoeY` returned
**STATIC PASS — no confirmed findings**; overall review acceptance **INCOMPLETE** solely
because independent execution/comparison remains unavailable.

Reviewed all eight contract sections/amendment and full chronology; complete894-line actual
diff, all582 new runner lines and surrounding model/build/render/storage/continuity behavior:

- Compact row-reference-keyed scalar evidence is prepared within existing row units, with
  no second read/extra preparation phase/account copy; publication adopts it in O(1).
- Ready-scroll permission is private, one-shot, bounded and owner/source/token checked.
  Full refresh/handoff selected-record/catalogue audits remain unchanged; prepared evidence
  is not treated as a live-source certificate.
- Queue-independent ownership applies only to the two new scroll owners. It restores
  same-view queue/failure behavior without changing original preparation owners.
- Operation ceilings, genuine fallback paths, metadata bounds, corruption rejection,
  failures/reentry, current dot/cyan continuity and unchanged legacy behavior have meaningful
  new regression coverage. No legacy coverage weakening appears in the actual diff.
- Dashboard/ViewModel plus scoped README changes, two old-refresh build literals and sole
  new scroll runner are the complete delivery scope. Platform/.NET/React/deployment N/A.

Independent commands, hash recomputation, reversal/protected/inventory/Git comparisons and
ending freeze are **NOT RUN** after the prior shell denial. No retry/bypass or attribution
of writer/primary execution to the verifier. Supplied identities were not independently
recomputed. No native latency, speedup or global processing-free-render acceptance inferred.

## Failure and correction chronology

First implementation passed new operation tests but unchanged legacy suite reported511/512.
PRIMARY targeted traceback isolated SelfTests.lua:13534: native paint queued a same-view
target then threw, and the new request-bound owner skipped required retention/queue cleanup.
The unchanged test was preserved. PRIMARY authorized only a private queue-independent flag
on the two new scroll owners and its scoped request predicate; all other owner invariants
remain. Two new rejecting tests failed before that correction, then passed. The exact old
case and all13writer final commands passed afterward. Earlier failed/partial evidence is
retained in TASKS, never relabelled successful.

## Separately attributed validation

- Writer: all13final commands PASS; new25groups/2025576assertions, Cooking12/81992,
  fontstring9/1338363, collection31/860393, refresh61/1333822, P03=15/31294,
  P02=12/13223, P01=16/221046, legacy512/all19/K6=744/K7=565, diagnostics23,
  Python structural/whitespace PASS. Not independently executed by the reviewer.
- PRIMARY before review: six final hashes, five immutable preimages,163protected originals
  plus exact contract override, whole ViewModel/two-literal refresh reversals, frozen refresh/
  handoff/R04 bodies, lifecycle-only cleanup/publication-only adoption, README/task history,
  171inventory and HEAD/index/full52081byte diff PASS. Separate from reviewer evidence.
- PRIMARY final execution: all13serial commands PASS on the six reviewed hashes, including
  new25/2025576 and unchanged512/all19/K6K7/diagnostics23. Python100Markdown/560links and
  whitespace PASS. Full stdout/results are retained in the ignored U16a comparison packet.
- PRIMARY same-host serial benchmark, original saved script unchanged:48record five-wheel
  CPU244.488→70.726ms;96record247.472→72.593ms. Baseline uses ONLY the two approved module
  preimages in an isolated subprocess, without changing disk source. Saved-root/fresh/rows/
  token identities and wrappers remain unchanged. Five-wheel record reads60→0; source checks
  41522→20721, copies2672→10smalloptions copies; native mock/clock/estimate counts unchanged.
  These are one-run synthetic host/mocks measurements, not native performance or a stable
  latency distribution. Full timing/protocol/log hashes in `primary-profile-results.json`.
- Scoped local acceptance recorded2026-11-20; ending source/protected/history/Git freeze
  recorded in TASKS after primary acceptance docs. Independent executable verification
  remains NOT RUN/INCOMPLETE; no attribution of these commands or timings to the reviewer.

## Limits and next native gate

This first stage removes ready-scroll record expansion and duplicate checks. Full refresh/
handoff/direct/timer-only validation, cheap progress/estimate maths and native layout/font
dispatch remain declared residual work. Full prepared display packets/epochs/differential
updates are not delivered here. After local acceptance, only focused ordinary scrolling
feedback is appropriate; no accepted refresh/profession checks, screenshots/dumps/marker
interview, spending/gear changes or full-client timing chase. No installation/copy/Git/
release/guide authority. Full native87/149 INCOMPLETE, all-rank/estimate accuracy unverified.
