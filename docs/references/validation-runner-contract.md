# Validation runner — design constraints

The original A05 fixed-batch contract is completed and superseded by the maintained
[runner interface](../../tools/README.md), [testing handbook](../testing.md) and
[PLAN D13](../../PLAN.md#d13--meaningful-efficient-tests-through-one-maintained-runner-).

Reusable constraints:

- Standard-library tooling, explicit argv, serial children and mandatory declared actor;
  no public arbitrary command/root/output/skip/retry interface. Actor is not authenticated
  independence or execution approval.
- Fail closed on unmapped/missing/unsafe input, process/bookkeeping failure, interruption
  or detected drift. Preserve NOT_RUN remainder; no retry-until-green.
- Git-visible input coverage excludes secrets/runtime/private/ignored paths and rejects
  file/ancestor symlinks. Memory-only identities detect sampled drift, not transient edits
  or filesystem locking. Never revert source or mutate Git to recover a clean baseline.
- Stream command logs; atomically publish latest results under owned Git-ignored output.
  Retain only latest results/timings and unresolved failure logs. No input-before/after
  inventories, source copies, persisted diffs or completed-run evidence accumulation.
- Output cleanup may remove only runner-recognized owned files. Preserve unfamiliar files;
  reject unsafe output/lock ancestors. Terminate/reap controlled children on every failure.
- Planning has no test execution/output creation. Fresh extended approval binds the entire
  selected batch; catalog selection alone is not permission.
- Meaningful isolated regression fixtures protect actual discovery, dependency selection,
  failures, cleanup, privacy, output ownership and approval behavior rather than exact
  configuration prose. Tooling tests never launch the real addon/full/extended workload.

Historical packets, byte freezes and README reversal proofs are not standing requirements.
Existing generated artifacts remain untouched until a separately approved deletion.
