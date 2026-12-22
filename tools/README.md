# Local validation tools

## Approval and scope

`run_validation.py` is Python-stdlib-only **bookkeeping**, not a sandbox, approval engine,
independent verifier, acceptance decision, native test or release gate. Inspect scripts and
run relevant checks within the approved assignment and tool permissions; ordinary read-only
Git inspection needs no extra workflow ceremony. Never bypass role restrictions or denials.
Authority comes from the current user request/assignment, not historical delivery notes.
Honor requests to keep non-project maintenance out of PLAN/TASKS.
No installation, Git mutation, native action, runtime download or release is performed.

## CLI

From the project root (planning also works from another working directory):

```sh
python3 -B tools/run_validation.py
python3 -B tests/test_validation_runner.py
python3 -B tools/run_validation.py --profile affected
python3 -B tools/run_validation.py --profile unit
python3 -B tools/run_validation.py --profile integration
python3 -B tools/run_validation.py --profile full
python3 -B tools/run_validation.py --profile extended
python3 -B tools/run_validation.py --profile affected --changed tools/run_validation.py --changed docs/testing.md
```

Default is the `full` JSON plan. Plan-only never executes tests or creates outputs. Its
`status: PLAN_ONLY` is separate from `execution_status: READY|EMPTY|BLOCKED`, with reasons.
Exit0 means a plan was displayed, **not** that its checks ran or passed. Invalid/unmapped
inputs explicitly show BLOCKED. `affected` planning uses read-only Git subprocesses to discover
changes; other profiles use names/catalog only, without Git subprocesses. No planning imports
tests or builds whole-addon fixtures. `--help` prints ordinary help. Unknown flags,
abbreviations, actors, execution without actor/profile, or actor without execution exit2.

Within approved scope and tool permissions, execute an explicit named profile:

```sh
python3 -B tools/run_validation.py --profile affected --execute --actor implementer
```

Actors: `user`, `primary`, `implementer`, `verifier`; these are **declared-only**, not
authenticated identity or proof of independence. The CLI prints the exact selection/reasons
before execution preflight or any test child. Execution uses the script's repository root,
confirms Git's root, preflights every selected tool, resamples selection/input identity, and
runs sorted check IDs serially with argv arrays and `shell=False`. No public command/root/
output override, filter, skip, retry or keep-going option exists.

<a id="every-extended-batch-approval"></a>

### Every extended batch approval

Before EVERY real `extended` execution, including overlapping normal checks or unknown timing,
or any affected/other selection with extended-only host execution, PRIMARY must WARN, show
the exact scope/reasons and comparable attributed duration (or UNKNOWN) and deferral impact,
ASK USER and WAIT for a new affirmative decision. Known comparable evidence belongs in that
request; the runner never searches old artifacts or invents a duration. Decline/no answer =>
NOT RUN/acceptance pending, not PASS or waiver. Normal full PASS covers selected normal checks,
not outstanding extended obligations. General task approval never approves a real batch.

Plans expose `extended_approval.required`, `.token`, `.scope`, `.reasons`, `.warning` and
`.estimate` (UNKNOWN). Only AFTER a fresh answer for the displayed batch:

```sh
python3 -B tools/run_validation.py --profile extended --execute --actor primary --approve-extended TOKEN
```

Replace TOKEN with the exact current displayed SHA256 token, never an automatic yes/flag.
It hashes canonical profile, semantic catalog SHA256 and the ENTIRE selected ID/argv manifest
(including normal/static members), not itself or an extended subset. Scope/catalog/profile
changes invalidate it. Missing/malformed/wrong/stale or unneeded token use fails BLOCKED before
any child/output/log; no partial normal execution, omitted extended or implied PASS.
Lexical relative/absolute path aliases and unscoped private manifests cannot bypass the gate.
The exact maintained `luac5.1 -p PATH` is syntax validation, not extended host execution.

`--approve-extended` requires explicit profile/execute/actor and a batch requiring approval.
Reports record matching token/scope as **DECLARED**, never authenticated user identity or
review/acceptance evidence. The token is deterministic and might repeat: it does NOT permit
reuse without another user answer for EVERY real retry/repeat/corrected batch. Do not supply
it automatically from selection/task approval. This is an invocation guard, not a malicious-
code sandbox or human-approval engine. Controlled temporary fixture tests use SIMULATED
approvals only; they do not authorise real project extended execution. The dispatcher is an
internal host, not a separate approval workflow; agents use the maintained runner/task gates.

Historical checkpoint-specific invocation contracts are not standing instructions. Use the
current public profiles; keep meaningful regression protection and the fresh approval boundary
for real extended batches. Do not create private checkpoint runners or evidence packets.

<a id="profiles-and-transitional-blockers"></a>

## Profiles and current versus historical validation

| Profile | Selection |
| --- | --- |
| `affected` | Actual HEAD-relative staged/unstaged/deleted/untracked paths plus additive hints; reverse dependencies, statics and mandatory extended-only hosts from impacted risks |
| `unit` | Convention-discovered isolated host Lua units, including profession capabilities and item enchants |
| `integration` | All17 remaining legacy Lua wrappers, current-check and runner Python regressions, migrated host integration |
| `full` | Normal unit/integration plus current structure/Diagnostics checkers, lint/style/parse of ALL maintained Lua (including extended-only), integrity and whitespace; no extended-only execution |
| `extended` | All mapped risk suites, normal overlap plus extended-only workload; requires a NEW affirmative user answer and matching declared token for EVERY batch |

Repeated `--changed` hints are additive, never a way to hide actual changes. Paths must be
safe repository-relative names. Automatic selection unions **separate** staged HEAD->index
and unstaged index->working-tree inventories, each with `--no-renames`, plus untracked names.
Both rename endpoints remain visible; staged edits cannot cancel out merely because working
bytes were restored to HEAD. CI/release workflow inputs still need explicit classification.
AGENTS and `.opencode/` changes produce instruction notices rather than blocking addon tests;
simultaneous code changes retain their normal dependency-based selection.
Deleted/missing ordinary mapped inputs and unknown code still block. Nonruntime classification
does not authorize editing instructions or publishing releases. Maintained-document changes
select the current checker plus foundation/whitespace statics, not addon runtime. Shared policy
in `run_validation.py` covers PLAN, TASKS, root README, AGENTS, docs/testing, tools/README,
dashboard README/schema, Diagnostics README, GuideProbe validation and test-categorisation
Markdown. Instruction-only changes select no runtime tests. Unknown/new Markdown remains nonruntime but is
not automatically link-certified. A missing current mapped input remains a real blocker.

Exactly these unchanged sources are visible **historical_snapshot**, intrinsically
execution-prohibited entries, not normal commands:

- `tests/interface_metadata.py`: IF01 frozen Lua/TASKS assumptions predate L02.
- `tools/check_dashboard.py`: pre-L02 Diagnostics hashes and whole Markdown/artifact scan.
- `tools/check_guide_probe.py`: frozen GP01 HEAD/index/TASKS/source assumptions and read scope.

Their old context, current replacements and applicability limits remain in schema4 plans,
including explained affected historical impacts. They have no requested argv or execution
readiness; no historical runtime coverage or old proof PASS is claimed. Direct/injected known
paths (including lexical relative/absolute aliases), or historical entries inserted as commands,
still block before **any** child. No override/xfail/skip-as-success; no arbitrary path can opt
out by adopting this kind. Current failing/missing/unmapped inputs still fail/block.

Normal full/integration plans can be READY without executing old proofs. Full retains all17
legacy and4accepted hosts; integration retains17legacy and the integration host, while the3unit
hosts remain unit/full. This does not execute the slow batch or meet the5minute target.
`tools/check_current_structure.py` and its focused regressions implement the approved
[predicate map](../docs/references/test-categorisation.md); runtime quota/parser/catalogue
protections remain in the unchanged GuideProbe host suite. Unchanged
`tools/check_diagnostics.py` supplies its mapped current packaging/naming checks.

Current checks are fixed-root, opt-in, stdlib-only. Required-file/TOC metadata/order/path/DB,
development isolation, provenance, scoped hygiene and bounded inline Markdown links are not
Lua/client/API/native or archive evidence. Only the fixed11source allowlist is scanned for
inline links; code examples are not links. Safe visible nonallowlisted Markdown targets retain
existence/no-follow checks but their bodies/anchors are unverified, not recursively scanned.
External URLs are never fetched; excluded/private/ignored targets and non-Markdown fragments
are explicitly unverified without content reads. Actual missing nonignored targets/current
anchors are advisory warnings, not implementation gates. Packaging, production isolation,
unsafe source inputs and missing operational safety warnings remain blocking.

## Discovery and catalog schema2

`tests/validation_catalog.json` is the single reviewed ownership/dependency/risk map.
Top-level keys: `schema_version: 2`, `components`, `extended_risks`, `retirements`. Each component has exactly:

- `paths`: nonempty exact safe paths, no globs/duplicates/excluded/private paths.
- `dependencies`: unique component IDs, consumer -> dependency; genuine cycles are supported
  by visited-set closure. Include actual source-extracted helper inputs, not just behavior tags.
- `kind`: `code`, `fixture`, `support`, `runner`, `host`, `vendor`, `static`, `structure`, `python_test`,
   `packaging` or the exact-known-path-only `historical_snapshot`. Paths/kinds must match
   maintained command rules, never catalog-supplied argv.

Each risk has unique nonempty component-ID lists `triggers`/`suites` and a nonempty `reason`.
Suite owners must be runnable (not code/support/historical). Extended-only owners require
at least one risk membership and cannot mix extended with normal/static paths. Full/extended
plans disclose ALL risks, distinguishing `normal_suites` and `extended_only_suites`; affected
discloses triggered risks. An impacted trigger OR extended owner/helper/replacement activates
its risk and mandatory extended-only suite selection. Direct edits cannot lose their own
risk obligation. Normal overlap retains existing dependency selection; unrelated normal
runtime suites are not forced via tooling-only edges. Extended selects the risk suite union. No fake
production->tooling dependency is introduced to achieve coverage or runtime targets.

Discovery enumerates safe names without loading tests. Private/output classes below are
pruned before reads; additionally `.cache`, `__pycache__`, `.opencode` are pruned. Affected
CI/release changes still need classification; instruction changes produce notices. Discovery is **not** a
general Git-ignore interpreter: unexpected nonexcluded files require classification even if
some unrelated Git ignore rule hides them. Every executable input/suite needs an owner.
Command rules infer tests from mapped paths:

- `tests/*.lua` fixture owners: `lua5.1 <path>`; the17other legacy wrappers remain untouched.
- `tests/unit/test_*.lua`, `tests/integration/test_*.lua`, `tests/extended/test_*.lua`: ASCII alphanumeric/underscore
  basename, `fixture` owner with explicit `validation.host` dependency and actual code inputs;
  command `lua5.1 tests/run_profile.lua <path>`.
  Extended-only hosts execute only in extended or relevant mandatory affected selections,
  never unit/integration/full, but remain in full/affected syntax/lint/integrity protection.
  Missing/unowned/malformed/private/symlink inputs block every profile, even if not executed.
- Exact `tests/fixtures/[A-Za-z0-9_]+.lua` support owners: no runnable command. Support returns
  factories; dependents declare its owner alongside validation.host and actual code inputs.
  Changed support selects all dependent suites and remains subject to Lua lint/style/parse.
  No other test/helper path may be hidden by relabeling it `support`.
- `tests/*.py` current Python-test owners: `python3 -B <path>`; the historical metadata source
  is not a current Python-test owner.
- `tools/check_*.py` current structure owners: `python3 -B <path>`; the historical two are not
  current structure commands. Historical source presence remains required.

Add owner/input edges for a new test, not a second command list. Unknown, duplicate, unsafe
or symlink inputs block. Vendor tests are not discovered. Dispatcher is not a legacy suite.
`tests/run_profile.lua` accepts only explicit selected convention paths. Each file receives
LuaUnit as `...` and returns a plain map of `testName = function` or
`TestClass = {testMethod = function, setUp = function, tearDown = function}`. Empty files/classes
fail. Assignment environments and mutable instances are fresh; shared libraries still need
cleanup. This is not a malicious-code sandbox or direct-CLI symlink validator; Python supplies
no-follow checked paths. Fixed text/no-argument-parsing execution prevents environment-selected
JUnit files or filters. Missing Lua5.1 fails controlled compatibility tests, never a new PASS.
See [vendor provenance](../tests/vendor/luaunit/README.md).

`retirements` is an object, initially empty. Only after an independent behavior/risk coverage
gate and explicit scoped authorization may a legacy suite be deleted, its current owner
removed, and an exact entry activated. Each key is a safe standalone `tests/[A-Za-z0-9_]+.lua`
path (not dispatcher, host, vendor, Python or instructions); its source must actually be
absent and have no current owner. Each entry has exactly:

- `replacements`: unique nonempty existing runnable host-suite owner IDs (not plain support,
  static, legacy, dispatcher or dangling owners). Every host path must exist and explicitly
  depend on validation.host. Reachable dependency cycles are permitted only in multi-component strongly connected groups consisting entirely of correctly classified addon Lua `code` owners; self-dependencies, all other dependency cycles, retirement chains and historical blockers remain rejected.
  Mixed normal/extended replacements require AT LEAST ONE normal unit/integration host;
  an extended-only replacement of an entire normal legacy suite is rejected. All extended
  replacements require risk membership. Metadata is capability, not new retirement authority.
- `evidence`: an existing safe maintained `docs/*.md#anchor` coverage reference. Explicit
  `<a id="anchor"></a>` or a matching simple Markdown heading anchor is required; unsafe,
  excluded, missing or symlink paths/anchors block. This is declared review metadata, **not**
  an automated approval/acceptance certificate.

A changed/deleted or additively hinted retired path seeds **all** replacements and reverse
dependents for affected selection. Plans expose retirement path/replacements/evidence and
per-command reasons. Ordinary missing mapped files still block; metadata cannot bless a
failed or empty replacement suite. Cooking's exact retirement entry is now active after
static coverage PASS and explicit PRIMARY authorization: `tests/cooking_enchant.lua` maps
to `unit.capabilities`, `unit.enchants`, `integration.cooking`, with evidence
`docs/references/testing-redesign.md#tr02-coverage-map`. Its source/current owner are absent.
The profession-risk selector names all three replacements instead of the old owner, without
dropping normal unit/integration protection. A retired-path hint must expose this evidence
and select all three suites with no legacy Cooking command or missing-input block. No other
retirement or final pilot acceptance is authorized by this documentation.

Generated static commands use installed Luacheck/StyLua on maintained roots, `luac5.1 -p`
per maintained/vendor Lua path (no luac.out), the runner's fixed offline `validate_foundation`
via `python3 -B -c`, and `git diff --no-ext-diff --check`. Own lint/style exclude ONLY
`tests/vendor/**`; vendor syntax and pinned source/licence integrity remain checked. Regression
fixtures use temporary data, mock Git and controlled real processes/Lua, never the real legacy
batch, Git initialization/commits or runtime downloads. Private injection is test plumbing,
not a public CLI. Whitespace diagnostics are advisory; lint/style and meaningful source checks
retain their normal failure behavior. No task-specific baseline packets are required.

<a id="outputs--execution-schema1-plan-schema2"></a>

## Outputs — execution schema2, plan schema4

Each executable READY run uses `artifacts/validation/latest-<profile>/` (0700 where supported),
after containment, no-follow and Git-ignore checks. A per-profile `.running.lock` prevents
concurrent overwrite. Each attempt replaces the previous summary and generated logs for
that profile, including when the new attempt fails or is interrupted. Unknown files are
preserved; historical `artifacts/validation-runs/` directories are never pruned automatically.
A hard kill can leave a lock: confirm no process remains before removing that specific lock.
Blocked plans exit2 without execution. Empty CLI selections report NO CHECKS and exit0;
this is not a runtime PASS and creates no output.

`results.json` records:

- Run/root/declared actor, UTC start/end, command manifest/SHA256 and runner path/SHA256.
- `selection`: displayed schema4 profile/readiness, changes/hints/nonruntime classification,
   semantic catalog SHA256, per-check reasons, constraints and required risks separated into
   normal overlap/extended-only suites and obligation reasons.
   `historical_snapshots` separately records the3preserved paths, PROHIBITED/nonexecuted status,
   old-context reason, current replacements, coverage-map pointer and affected-impact reasons.
   `normal_inventory`, `extended_only_inventory` and `historical_snapshots` are separate;
   `normal_discovered`, `extended_only_discovered`, `historical_discovered` count each and
   `discovered` is their total. Generated static commands are not extra discovered suites.
- `extended_approval`: required/token/scope/warning/reasons/unknown estimate plus supplied
   matching token and DECLARED_ONLY attribution. It is not an authenticated user answer.
- Every command, including NOT_RUN remainder: stable ID, requested/resolved argv/executable,
  cwd, status/reason, UTC timestamps, duration, exit code and relative stdout/stderr paths.
- `scope`: Git HEAD and selected changed paths; `input_stable`: the memory-only drift result.
  No source copies, saved diffs or before/after input inventories are written.
- `slow_checks` and `timing`: summed child spawn/wait seconds, unit seconds, gate wall-clock
  seconds, bookkeeping difference, target basis/overruns and measurement boundary.

Reports are atomically replaced using exclusive temporary files plus fsync, initially,
before/after checks and at finalization. Active entry is RUNNING before launch. Final
memory-only drift checks/completion bookkeeping publish as **FINALIZING**, then wall time is sampled and
final status/timing published. RUNNING/FINALIZING after a hard kill/report error is **not PASS**.
Gate time starts at CLI entry (including planning/display), or private execute entry, through
final drift checks and completion bookkeeping including FINALIZING publication. Only publication
of its own final timing fields and terminal summary is outside that measured boundary.
The300s full target uses **gate time**, never the child sum. Unit/affected-unit targets use
unit time. Targets are reports, not stop limits or coverage reductions. Partial-attempt timing
is not completed-gate acceptance; empty units establish no product-unit runtime improvement.

Per-check progress and slow summaries are visible; full binary stdout/stderr stream directly
to exclusive logs, not memory buffers or terminal replay. Logs are **not secret-redacted**.
Inspect script/environment risks before approval; the runner does not dump environment or
look up credentials. Results describe only the latest attempt; failed/interrupted statuses
and incomplete timing must not be mistaken for an earlier success. Persistence errors return nonzero with sanitized descriptions, no retry or false
persisted-success claim.

| Overall final status | Exit | Meaning |
| --- | --- | --- |
| PASS |0| Required checks succeeded and sampled identities match; advisory WARN results stay visible |
| FAIL |1| A child returned nonzero (including signal) |
| BLOCKED |2| Blocked plan, missing tool, unsafe input/output or bookkeeping failure |
| DRIFT |3| Sampled source/Git state changed |
| INTERRUPTED |130| KeyboardInterrupt; active child terminated/reaped |

First required failure/error/drift/interrupt stops; advisory checks warn and continue.
Known child failure/drift reasons remain recorded,
remainder is NOT_RUN. No automatic retry/resume/skip/keep-going. POSIX children start new
sessions; interrupt sends TERM to process group, waits2s grace, sends KILL and reaps leader,
including TERM-resistant descendants. Non-POSIX cleanup targets leader. No check timeout or
native cutoff is changed. Hard kills cannot promise cleanup/final reporting; escaped sessions
are not sandboxed. Durations are local evidence, not native FPS/latency or API validity.

## Memory-only drift checks and preservation limits

Git bookkeeping uses `GIT_OPTIONAL_LOCKS=0`: root/HEAD, NUL-delimited
`ls-files -z --cached --others --exclude-standard`, porcelain status, raw index path/digest,
output ignore check; affected also uses HEAD-relative name-only diff/untracked queries.
Those queries are `git diff --no-ext-diff --no-renames --name-only -z --cached HEAD --`,
`git diff --no-ext-diff --no-renames --name-only -z --`, and
`git ls-files --others --exclude-standard -z`; their NUL-delimited names are unioned, not
subtracted or reduced to the net HEAD->working-tree difference.
Regular tracked/untracked inputs are sorted/deduplicated and chunk-SHA256 hashed; missing/
deleted entries are explicit. Symlinks/ancestors, escapes, unsupported kinds/read errors block.
POSIX content reads anchor directory components without following links.

Before stat/content reads, exclude directory components `.git`, `.venv`, `venv`, `node_modules`,
`WTF`, `SavedVariables`, `captures`, `exports`, `artifacts`, `backups`, `tmp`, `dist`, plus basenames
`.env`, `.env.*`, `*.env`, `*.env.*`, `*.pem`, `*.key`, `credentials*.json`, `secrets*.json`
(case-insensitive). Even `.env.example` is excluded before reads.
Ignored paths are outside the ephemeral drift guard. Index hashing is a separate metadata
read, including linked-worktree index locations; symlinked indexes are rejected.

Initial/post-command/final identities compare content, inventory, exclusions, HEAD/status/index.
Drift never reverts user work. These are **sampled Git-visible identities**, not locks, proof of
no transient changes, full-filesystem audit or task-scope/semantic/reversal proof. The guard
exists only in memory and never creates checkpoint inventories or source copies.
Use Git for history; preserve unfamiliar edits and ask if a committed checkpoint is needed.
Retain latest results/timings and unresolved debugging logs, not completed-run collections.
Routine reporting changes need no independent documentation review or runtime reruns.
Passing runner checks do not grant native acceptance or publication.
