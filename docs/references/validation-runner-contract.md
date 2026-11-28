# A05 — Serial validation bookkeeping runner

## Goal and authorization

2026-11-22: user approved item 5's runner, regression tests, documentation, compact TASKS
queue, three exact verifier ask rules, one implementer, independent review and primary
acceptance. This is development tooling only; U17b source/native gates are not reopened.
No full addon batch, past-denial retry, native procedure, install or Git mutation is
authorized during delivery. The packet-completeness validator remains unimplemented.

## Ownership and serial pieces

One synchronous implementer owns NEW `tools/run_validation.py`, NEW
`tests/test_validation_runner.py`, NEW `tools/README.md`, an additive Development-section
note in root `README.md`, and ONLY A05 execution statuses/run state in TASKS. Primary owns
this contract, the backlog, permission config, comparison packet and review/acceptance.
All other existing source/tests/tools/assets/docs, global agents/skills and AGENTS/PLAN
are frozen. Preserve the complete existing README via reversal of the additive note.

1. Inspect inputs/permissions and current scripts. Run the two approved structural
   baseline commands only. Add isolated regressions; demonstrate the absent runner is RED.
2. Implement fixed CLI/manifest, serial execution, exclusive outputs and atomic reports.
3. Implement safe input snapshots, preflight, fail-fast/error/interruption/drift handling.
4. Complete the full regression matrix and usage/security/reporting documentation.
5. Run ONLY the delivery commands below, prove preservation, freeze four delivery hashes
   and report. Primary then commissions independent review and separate acceptance.

If a choice remains underspecified, stop with the exact question; do not expand scope.
No children, extra dependencies, arbitrary command flags or changes to existing tests.

## CLI and fixed batch

Python standard library only; use already-installed Python/Lua/Git. Public CLI:

- `python3 -B tools/run_validation.py`: print a JSON plan (`PLAN_ONLY`), exit 0. No child
  processes, Git calls, artifact directories or report writes in planning mode.
- `python3 -B tools/run_validation.py --execute --actor <user|primary|implementer|verifier>`:
  execute the complete fixed batch. Actor is mandatory for execution and is a DECLARED
  label, not authenticated identity or proof of independent verification. Reject unknown
  flags/actors; no public command/manifest/root/output/filter/skip/keep-going/retry options.
- `--help` is ordinary argparse help, not execution. An actor without --execute may be
  rejected as an input error; it never executes. CLI input errors exit 2 without artifacts.

Fixed batch, in this exact order (IDs can be readable stable slugs):

```text
python3 -B tests/test_validation_runner.py
lua5.1 tests/display_cache.lua
lua5.1 tests/render_transactions.lua
lua5.1 tests/native_viewport.lua
lua5.1 tests/render_diff.lua
lua5.1 tests/scroll_performance.lua
lua5.1 tests/cooking_enchant.lua
lua5.1 tests/fontstring_continuity.lua
lua5.1 tests/collection_continuity.lua
lua5.1 tests/refresh_continuity.lua
lua5.1 tests/profession_completion.lua
lua5.1 tests/gathering_activation.lua
lua5.1 tests/profession_expansion.lua
lua5.1 tests/dashboard.lua
lua5.1 tests/run.lua
python3 tools/check_dashboard.py
python3 tools/check_diagnostics.py
git diff --no-ext-diff --check
```

These preserve the existing seventeen checks, adding one runner selftest; no Lua coverage
is removed. --no-ext-diff hardens the existing whitespace check without changing its goal.
The public CLI uses only this manifest. Private test plumbing may inject isolated fixture
commands/dependencies, but must not become a public arbitrary-execution interface.

## Execution and reporting

- Resolve the repository root from this script's tools/ parent, not caller cwd. Confirm
  Git's root matches. All children use that cwd, argv arrays and `shell=False`, sequentially.
  Preflight all required executables; record requested argv and resolved executable/actual
  argv. No tool installation, environment dump, credential lookup or network operation.
- Git bookkeeping is read-only: root/HEAD, NUL-delimited visible-file inventory, porcelain
  status, index path/digest and artifact-ignore check. Use GIT_OPTIONAL_LOCKS=0 for Git
  calls and the whitespace command. Never stage/reset/restore/commit/fetch/push or clean.
- Output only beneath `artifacts/validation-runs/<unique UTC/UUID run ID>/`. Reject existing
  symlink/non-directory ancestors and paths escaping root. Verify that Git ignores the
  output location before execution. Create a new run directory exclusively, preferably
  mode 0700; never reuse/overwrite another run. No arbitrary public output path.
- Stream full stdout/stderr to separate exclusively-created per-command binary logs;
  do not buffer whole outputs in memory, truncate logs, or replay raw logs into the summary.
  Logs are local evidence, not automatic secret redaction: scripts/dependencies need review.
- Schema version 1 results.json: run ID, root, actor/declared-only attribution, UTC times,
  manifest/runner identities, input snapshot references, metadata/coverage/exclusions,
  overall status/reason and ALL eighteen command entries. Entries contain ID, requested
  and actual argv, cwd, status, timestamps/duration, exit code and relative stdout/stderr
  paths (None when not started). Persist initial NOT_RUN entries, before each start,
  after each completion and at finalization. Durations are local wall-clock measurements,
  not native performance evidence.
- Write JSON atomically via a new temporary file in the owned run directory then replace
  only this run's own report. Record input-before.json/input-after.json and their hashes;
  no rewriting prior evidence. Hard-killed runs can retain RUNNING, never a false PASS.
- Execute until first nonzero return, launch/log/snapshot/report error, detected drift or
  interrupt. No automatic retries, resume or skipping required checks. Remaining commands
  stay NOT_RUN with an explanation. A new invocation is a new run needing fresh authority.
- Overall statuses/exit codes: PASS/0 only when all eighteen checks passed and final
  snapshots/metadata match; FAIL/1 for a child failure; BLOCKED/2 for missing tools or
  bookkeeping/output failures; DRIFT/3 for changed inputs/Git state; INTERRUPTED/130 for
  a graceful interrupt. Status precedence for an exceptional failure is implementation
  detail but NEVER PASS; record every known child failure/drift reason, not a silent skip.
- On KeyboardInterrupt, terminate/reap the active child (and its process group on POSIX),
  with a bounded grace then kill if necessary; mark interrupted/remaining work honestly.
  No new per-check execution timeout or altered fixture/native timing cutoff. If a report
  cannot safely be created/written, emit a sanitized nonzero error; don't claim evidence
  was persisted. No destructive cleanup of artifacts or changed user files.

## Snapshot boundaries and safety

- Inventory `git ls-files -z --cached --others --exclude-standard`, deduplicate/sort relative
  paths. Hash regular Git-visible tracked AND untracked files in chunks with SHA256; keep
  absent/deleted paths explicit. Never silently certify a HEAD-only or clean-only tree.
- Before reading contents, exclude every path with .git, .venv, venv, node_modules, WTF,
  SavedVariables, captures, exports, artifacts, backups, tmp or dist components; exclude
  basenames .env, .env.*, *.env, *.env.*, *.pem, *.key, credentials*.json, secrets*.json.
  Exclude conservatively even .env.example/sample rather than reading them. Record excluded
  relative names/reasons and the declared coverage; do not claim a full-filesystem audit.
- Reject included symlink files/ancestors, paths outside root, or unsupported file kinds
  rather than following them into private/external data. Missing files have an explicit
  missing state. Other read errors block; no fabricated digest or truncated inventory.
- Capture HEAD, porcelain status and raw index digest alongside the inventory. Compare
  initial and after-each-command snapshots/metadata; detected changes stop as DRIFT without
  reverting them. Final PASS requires a last successful matching snapshot. These are
  sampled identities, not filesystem locks or proof no transient change occurred.
- The runner is bookkeeping, not a sandbox, approval engine, task-scope/reversal proof,
  independent verifier, acceptance decision, native test or release gate. Git-visible
  coverage excludes ignored private artifacts and other declared paths; task-specific
  immutable preimages/protected-body proofs remain separate when required.
- Full-batch tool approval covers every child and read-only Git metadata call: inner
  subprocesses do NOT receive separate OpenCode prompts. Never use the runner to bypass
  a role restriction, previously denied operation or unapproved execution scope.

## Regression matrix

Use stdlib unittest, isolated temporary repositories/fixtures WITHOUT Git initialization,
commits, package installs or real project batch execution. Private dependency injection or
mock Git metadata is allowed; controlled real child probes must exercise log streaming,
ordering, failure codes and termination/reaping. Never execute production Lua/Python checks
or the real full --execute batch from the regression corpus. Test temporary data may use
/tmp/opencode (preferred) or a platform temporary directory, not project source paths.

Cover default/help/no-side-effect planning, manifest/order/full coverage, invalid CLI and
missing actor, declared-role honesty, successful serial fixtures/full logs/argv, nonzero
fail-fast and NOT_RUN remainder, missing tools/spawn/log/report/snapshot errors, interruption
and child cleanup, no false PASS, unique runs/no overwrite, output ancestor symlinks and
ignore failures, regular/untracked/deleted input hashing, exclusions without secret reads,
input symlink escapes, source/status/index/HEAD drift, atomic initial/per-step/final report
behavior and preserved manifest/runner identity. Include adversarial boundaries, not just
mocked happy-path returns. Do not weaken production guards to simplify fixtures.

## Delivery validation and freeze

Writer and PRIMARY may run ONLY:

```text
python3 -B tests/test_validation_runner.py
python3 -B tools/run_validation.py
python3 tools/check_dashboard.py
python3 tools/check_diagnostics.py
git diff --no-ext-diff --check
```

The real plan command must create no artifacts/children and must list all eighteen checks.
No real --execute invocation or old Lua test is authorized during delivery. Run structure
checks serially, after inspecting scripts. Read-only Git identity/status/hash preservation
checks and isolated fixture probes in the new regression corpus are also authorized.
Reviewer may independently run ONLY the newly authorized regression command and plan
command, subject to actual tool approval; no prior-denial retry of older checks. A denial
stops that operation with NOT RUN, never another command form. Missing independent execution
is reported separately from static review and PRIMARY checks, not borrowed/relabelled.

README keeps its entire existing text, adding only concise Development guidance pointing
to tools/README.md; explicit batch authorization and no automatic acceptance/native claims.
Wrap the single insertion immediately after the Development heading in HTML comments
`<!-- A05 validation runner -->` and `<!-- /A05 validation runner -->`, so removing that
whole inserted block restores the prewriter README byte-for-byte.
Tools guide explains CLI, schema/statuses/logs, exclusions/attribution/interrupt limits and
future full-run authorization. The three new verifier ask rules are primary-owned and exact:
`python3 -B tools/run_validation.py`,
`python3 -B tools/run_validation.py --execute --actor verifier`,
`python3 -B tests/test_validation_runner.py`. The execute rule is prospective only.

Packet: ignored artifacts/validation-runner-comparison/ created BEFORE dispatch; all packet
files are read-only to agents. Writer logs go to a separate new ignored directory, never
inside the immutable packet. Final delivery freeze: four file hashes/full diff versus actual
prewriter README and the three new files; all other baseline files protected except A05
TASKS status updates. Primary persists findings before correction/review/acceptance.
Platform review N/A: no CI/CD, cloud, hosting or deployment configuration changes; local
tool/process/evidence security is within independent verifier scope. No publication authority.

## Amendment 1 — external documentation drift reconciliation

PRIMARY read-only inspection after the writer's preservation stop found exactly two
unassigned baseline-document changes: docs/decisions/README.md and docs/rebalance-log.md.
Their current text finalizes the separately approved PLAN rebalance; source/old tests,
PLAN/AGENTS, all other protected paths, HEAD and index match the A05 packet. Preserve
these external changes; no author or exact external delta is inferred. This is not an
A05 delivery edit, permission expansion, source exception or silent baseline replacement.

Original packet remains immutable. New observation hashes/preimages are at
`artifacts/validation-runner-comparison/amendment1/amendment.json`. Same writer resumes
piece 5 preservation/report ONLY against those two exact observed hashes plus this
PRIMARY-appended contract amendment/A05 status changes; all four partial-delivery hashes
must remain unchanged. No delivery edits or repetition of already-passed writer checks
are needed. If any other drift appears, stop again; do not broaden this exception.

Record the original freeze as INCOMPLETE/failed and the amended comparison separately.
Existing writer results remain dated/attributed to their execution, not reissued as new
checks. PRIMARY will run approved new regressions/plan and both structure checks on the
reviewed final candidate after independent review. No real full batch/Lua/denied old
checks are authorized by reconciliation. Independent review still precedes acceptance.

## Amendment 2 — close nonblocking fixture cleanup finding

First FULL independent review PASS/no blocking defects; independently executed 34 new
tests and plan mode PASS. Full report at review1/report.txt inside the comparison packet.
One LOW finding: a streaming assertion before release can leave its fixture probe alive.
PRIMARY requires closing this within the already-approved regression/cleanup scope.

Same writer pieces 6–7: first add an actual rejecting regression that deliberately
fails after a real fixture child starts and before streaming release; prove registered
cleanup terminates/reaps the active child/group BEFORE temporary-directory removal.
The rejecting test must still reap its controlled probes in a final fallback so the
deliberate RED run itself never leaves a live child behind.
Then add unconditional FixtureTests cleanup registration/helper. Handle already-exited
children without targeting reused PIDs/groups; retain all existing assertions/cases.
No production runner, root README, tools guide or permission edits. No broader exception
catching/guard changes to production code. Capture genuine RED then GREEN.

Run the same approved delivery checks, preserve original first-candidate hashes/diff,
and refreeze four targets (only test hash may change). Complete protection against the
original packet plus exact Amendment1 observations and explicit PRIMARY contract/status
updates. Full independent re-review of the final candidate, then separate PRIMARY checks/
acceptance; earlier review/execution remains its own candidate/time, never reattributed.
