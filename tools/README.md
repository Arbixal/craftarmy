# Local validation tools

## Approval and scope

`run_validation.py` is standard-library-only **bookkeeping**, not a sandbox, approval
engine, independent verifier, acceptance decision, native test or release gate. Inspect
scripts/dependencies and obtain explicit approval covering **every child command and
read-only Git call** before execution. Inner subprocesses receive no separate tool prompts.
Never bypass a role restriction, prior denial or unapproved scope with this runner.

A05 delivery authorizes the plan, isolated runner regressions and two Python structural
checks only. The real full batch (including old Lua suites) needs **fresh approval**.
Prospective verifier permission rules do not grant that approval. No installation, Git
mutation, native testing, network operation or release is performed by the runner.

## CLI

From the project root (planning also works from another working directory):

```sh
python3 -B tools/run_validation.py
python3 -B tests/test_validation_runner.py
```

The default prints JSON `PLAN_ONLY` and all eighteen commands, without child processes,
Git calls, directories or report writes. `--help` prints ordinary help. Unknown flags,
abbreviations, actors, a missing execution actor, or an actor without execution exit 2
without artifacts. There are no command/root/output/filter/skip/retry/keep-going options.

**Only after separate full-batch approval**, invoke:

```sh
python3 -B tools/run_validation.py --execute --actor primary
```

Allowed actor labels: `user`, `primary`, `implementer`, `verifier`. They are **declared
only**, not authenticated identity or evidence that an execution was independent. Preserve
the actual execution owner's attribution separately; never borrow writer/PRIMARY results
to fill independent or user-native gaps.

Execution uses the script's repository root, confirms Git's root, preflights all tools,
and runs this fixed sequence with argv arrays, `shell=False`, and that root as cwd:

1. `python3 -B tests/test_validation_runner.py`
2. `lua5.1 tests/display_cache.lua`
3. `lua5.1 tests/render_transactions.lua`
4. `lua5.1 tests/native_viewport.lua`
5. `lua5.1 tests/render_diff.lua`
6. `lua5.1 tests/scroll_performance.lua`
7. `lua5.1 tests/cooking_enchant.lua`
8. `lua5.1 tests/fontstring_continuity.lua`
9. `lua5.1 tests/collection_continuity.lua`
10. `lua5.1 tests/refresh_continuity.lua`
11. `lua5.1 tests/profession_completion.lua`
12. `lua5.1 tests/gathering_activation.lua`
13. `lua5.1 tests/profession_expansion.lua`
14. `lua5.1 tests/dashboard.lua`
15. `lua5.1 tests/run.lua`
16. `python3 tools/check_dashboard.py`
17. `python3 tools/check_diagnostics.py`
18. `git diff --no-ext-diff --check`

All seventeen previous checks remain, plus runner regressions. Already-installed Python,
Lua 5.1 and Git are required; nothing is installed. Fixtures use isolated temporary data,
mock Git metadata and controlled real child probes, never Git initialization/commits or
the real batch. Private Python dependency injection is test plumbing, not a public CLI.

## Outputs and schema 1

Each invocation exclusively creates
`artifacts/validation-runs/<UTC timestamp>-<UUID>/` (mode 0700 where supported), after
checking lexical containment, existing ancestors and Git ignore coverage. Symlinks,
non-directory ancestors and reused run paths are rejected. Reports never overwrite another
run; no artifacts or changed user files are deleted to recover from failure.

`results.json` records:

- Schema version, run ID/root, actor and declared-only disclaimer, UTC start/end times.
- Fixed manifest/its SHA256, runner path/SHA256, snapshot paths/SHA256 and coverage limits.
- Overall status/reasons and **every** command, including the unstarted remainder.
- Per command: stable ID, requested argv, resolved executable/actual argv, cwd, status,
  UTC timestamps, local elapsed wall-clock seconds, exit code and relative stdout/stderr
  paths (`null` for unstarted entries).

Initial entries are `NOT_RUN`. Reports are atomically replaced using an exclusively-created
temporary file in this run, initially, before each launch, after completion and at finalization.
The active entry is `RUNNING` before launch; hard kills may leave it and the overall report
`RUNNING`, which is **not PASS**. Full binary stdout/stderr stream directly into separate
exclusive logs; summaries do not replay child output or buffer entire logs in memory.
Logs are local evidence, **not secret-redacted**. Review scripts and inherited environment
risks before approval; the runner neither dumps the environment nor looks up credentials.

`input-before.json` holds the initial identity. `input-after.json`, when available, holds
the last successfully sampled post-command/final identity, even for drift/failure. A missing
snapshot/reference is not evidence of stability. Snapshot files are exclusive and hashed;
they do not rewrite prior evidence. Report/write errors produce sanitized nonzero errors;
if persistence failed, the terminal explicitly avoids claiming a persisted final report.

| Overall status | Exit | Meaning |
| --- | --- | --- |
| `PASS` | 0 | All checks passed and final sampled identities match |
| `FAIL` | 1 | A child returned nonzero |
| `BLOCKED` | 2 | Missing tool, unsafe output/input or bookkeeping/read/write/spawn error |
| `DRIFT` | 3 | Sampled source or Git state changed |
| `INTERRUPTED` | 130 | Graceful KeyboardInterrupt; active child terminated/reaped |

Exceptional failures may supersede an earlier failure status; known child failure/drift
reasons remain recorded when reporting is possible. No exceptional result is PASS.
The runner stops at the first failure, error, drift or interrupt. Remaining entries retain
`NOT_RUN` with an explanation. No automatic retry, resume, skip or keep-going exists; a new
invocation is a new run needing fresh authority.

On POSIX, active children start in their own session. KeyboardInterrupt sends TERM to the
process group, waits a bounded grace (two seconds), then sends KILL and reaps the active
child; escaped sessions are not sandboxed. Non-POSIX cleanup targets the active child.
There is **no per-check execution timeout** or change to fixture/native timing cutoffs.
Hard kills cannot promise cleanup/final reporting. Durations are local bookkeeping,
not native latency/FPS or client/API evidence.

## Snapshot and preservation limits

Read-only Git bookkeeping uses `GIT_OPTIONAL_LOCKS=0`: root/HEAD, NUL-delimited
`ls-files -z --cached --others --exclude-standard` inventory, porcelain status, raw index
path/digest and output ignore check. The whitespace command also gets that environment.
Inventory is deduplicated/sorted; regular tracked **and untracked** inputs are chunk-hashed
with SHA256, deleted/missing entries remain explicit. Included symlinks/ancestors, escapes,
unsupported file kinds and other read errors block instead of following private data or
inventing hashes. POSIX content opens anchor directory components without following links.

Before content reads, exclude directory components `.git`, `.venv`, `venv`, `node_modules`,
`WTF`, `SavedVariables`, `captures`, `exports`, `artifacts`, `backups`, `tmp`, `dist`, plus
basenames `.env`, `.env.*`, `*.env`, `*.env.*`, `*.pem`, `*.key`, `credentials*.json`,
`secrets*.json` (conservative case-insensitive matching). Even `.env.example`/`.env.sample`
are excluded. Record relative names/reasons, never their contents. Ignored paths are not
inventoried. Index hashing is a separate metadata read, including linked-worktree index
locations; symlinked index paths are rejected.

Compare the initial identity with post-command and final snapshots: content, inventory,
exclusions, HEAD, porcelain status and raw index. Drift stops without reverting anything.
These are **sampled Git-visible identities**, not filesystem locks, proof that no transient
change occurred or a full-filesystem/security audit. Ignored private data is outside coverage.
No task-scope/reversal proof is implied: immutable actual-tree preimages, README reversal,
protected files and delivery freeze checks remain separate task responsibilities. A passing
runner does not grant primary acceptance, native acceptance or publication authority.
