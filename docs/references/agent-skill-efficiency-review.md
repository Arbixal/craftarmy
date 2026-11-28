# Agent and skill efficiency improvements

Recorded 2026-11-22 at the user's request to keep the review list and work through it.
This is a proposal backlog, not an executable implementation queue. Each change needs
its own approval; the item 1 maintenance approval/result is recorded below. Unchecked
items do not authorize permission changes, relocations, checks or Git mutations.
The existing active implementation task and its acceptance gates remain unchanged.

## Improvement list

Numbering preserves the original review so conversation references remain stable.

- [x] **1. Tune hot-document maintenance and stabilize AGENTS.md.** Revised scope approved
  2026-11-22: configure existing living-plan word/byte/history warnings; preserve its
  propose-confirm workflow; add stable-only instructions and an AGENTS edit approval gate;
  perform its one-time approved historical split. PLAN/TASKS remain maintained through
  living-plan, not a parallel process. No PLAN/TASKS/README relocation in this pass.
- [x] **2. Align verifier permissions with CraftArmy.** Added project-specific approval
  requests for Lua files under tests/ (user-amended scope), two exact Python checks and
  two read-only Git commands, with plain-traversal denials. Configuration/reference
  validation PASS; no live checks or prior-denial retries. See item 2 below.
- [x] **3. Resolve overlapping agent definitions.** Restored implementer parent-model
  inheritance by removing its global pin (wider default effect explicitly approved).
  Added a thin read-only CraftArmy architect override with primary persistence. Live
  resolved-agent API comparison and scoped preservation checks PASS; see item 3 below.
- [x] **4. Make handoff packets smaller and structured.** Added the approved ten-field
  shared-skill template with exact contract/manifest/evidence pointers, preserved gates
  and explicit result scope/outcome metadata. Scoped structural checks PASS; no live
  delegation test or measured context saving. Completeness is manual; automation deferred.
- [x] **5. Automate validation bookkeeping.** A05 runner/tests/docs locally accepted
  2026-11-22 after full independent re-review and separate PRIMARY checks. Fixed serial
  batch, unique logs/JSON/hashes and honest declared attribution; planning is the default.
  36 isolated tests and plan independently pass. Real full batch remains unexecuted.
- [x] **6. Make skills progressive.** User-approved global skill/template maintenance
  complete: shorter discovery, conditional lifecycle loading, a smaller living-plan
  router, native V2 and separately retained Claude templates. PRIMARY structural and
  preservation checks PASS; live permissions/models and project contracts unchanged.
- [x] **7. Improve delegation routing, not agent count.** Added lazy-loaded role/resume
  guidance and explicit task-scoped opt-in for parallel agents, including frozen read-only
  reviews. PRIMARY static scenarios/preservation PASS; no live delegation or agent,
  model, permission, template or project-contract changes.

### Smaller follow-ups from the same review

- [x] Clarify in agent-handoff that new child sessions start fresh but resumed child
  sessions retain context. Completed within approved item 4; resume revalidates durable state.
- [ ] Align blizzard-api retry instructions and helper behavior; consider batching
  requests with an in-memory token rather than repeating authentication.
- [ ] Consider prompt-only /handoff-check and /review-ready commands, without automatic
  shell blocks that execute outside agent tool approval flow.

Suggested priority: 1; then 2/3; then 4/5; then 6/7 and smaller follow-ups. Evaluate
model-cost tuning afterward, with evidence rather than automatic downgrades.

## Item 1 — original proposal (superseded by the approved scope below)

The initial discussion described the following shape without approving a relocation.
The user subsequently chose tuning the existing living-plan workflow and making
AGENTS.md stable; the exact narrower maintenance manifest was separately confirmed.

| File | Keep hot | Move behind links |
| --- | --- | --- |
| AGENTS.md | Enduring safety/workflow rules, source-of-truth map, short pointer to current TASKS state | Chronological delivery narrative, old hashes/counts, superseded next-action text |
| PLAN.md | Product overview, current confirmed requirements/decisions with stable IDs, open/deferred pointers, latest three sessions | Cooled delivery chronology and superseded design/acceptance narrative; retain decision provenance |
| TASKS.md | Actual current status, complete active U17b queue/run state, open gates, preservation requirements, deferred work and archive index | Completed prior queue bodies and their reports, after extracting every still-live condition |
| docs/dashboard/README.md | Current usage, build/install guidance, validation entrypoints, recovery/navigation | Historical delivery reports, if included in the separately approved manifest |

Possible targets for discussion, not guarantees: AGENTS.md roughly 100–150 lines;
PLAN.md roughly 250–400 lines; TASKS.md roughly 200–400 lines, expanding if the actual
active contract requires it. Correctness of the handoff takes precedence over a limit.

Safety requirements for a future approved cleanup:

1. No active writer/reviewer/check job and no interference with U17b acceptance evidence.
2. Propose exact source sections, destinations, retained live conditions, links/anchors,
   and estimated resulting sizes; obtain confirmation before relocation.
3. Snapshot current documents and mechanically preserve archived bodies; only approved
   link rebasing/wrappers may differ. Do not overwrite existing archives.
4. Leave live decisions and pending gates explicit; neither archive placement nor checked
   implementation pieces implies primary/native acceptance.
5. Verify retention, links/anchors, and unchanged source/tests/assets. No addon suite,
   native retest, staging, commit, push, install, or agent-configuration change implied.

## Item 1 — approved maintenance scope and result (2026-11-22)

The user confirmed the exact five-part manifest before edits. The primary performed
instruction/configuration maintenance directly; no runtime implementation writer or
other backlog item was started. Global agent definitions and other-project threshold
defaults are unchanged.

- CraftArmy Config at [maintenance ledger](../rebalance-log.md#config): PLAN >5000 words
  OR >40960 bytes (40 KiB); TASKS >5000 words OR >49152 bytes (48 KiB) OR >60% historical
  lines; retain 3 concise sessions. These are warnings when the skill runs, not hard caps,
  background monitoring or automatic relocation.
- Updated five global living-plan files: SKILL.md, references/ledger.md,
  workflows/rebalance.md, workflows/evict-tasks.md and templates/CLAUDE-blurb.template.md.
  New optional settings are recognized; absent keys preserve existing project behavior.
- Root AGENTS.md now contains 121 lines/7674 bytes of enduring rules/navigation versus
  487 lines/41406 bytes. No task-progress/status updates belong there.
- The [historical snapshot](archive/AGENTS-2026-11-22.md) contains the complete original
  AGENTS.md verbatim inside a clearly non-authoritative fence; nothing was discarded.
- New .opencode/opencode.jsonc sets edit approval requests for AGENTS.md paths. Existing
  child-agent denials remain. Use Allow once for deliberate instruction maintenance;
  a persistent broad approval can defeat an ask prompt, and shell is not sandboxed.
  The stable-only/no-bypass instruction remains required regardless of tool approval.
  This file is local-only under the existing /.opencode/* ignore rule; no ignore policy
  or tracking changes were authorized. The updated global skill is also outside this repo.
- PLAN.md, TASKS.md, dashboard README, addon files, tests and global agent definitions
  remain unchanged by this maintenance. Any future document relocation needs its own
  living-plan manifest. No Git mutations, addon suites, native retests or installation.
- PRIMARY retention/configuration/protected-file validation PASS: exact original archive
  body and prior ledger history retained; JSONC parses; reference warning-boundary and
  ordered-rule simulations PASS; 17 relative links/anchors resolve; 183 other baseline
  project paths, global agents/MCP and Git HEAD/index unchanged. Evidence lives beside
  the baseline manifest at `/tmp/opencode/craftarmy-agent-maintenance-w8gbf__h/`.
  No live approval prompt or executable skill engine was exercised; no independent-agent
  or native verification claimed. At that checkpoint, all other items remained unstarted.

## Item 2 — approved verifier permission scope and result (2026-11-22)

User authorized the narrow project-local verifier permission change and amended the
Lua scope to any file under tests/, including future/nested test files. This is prospective
configuration approval only, not approval to execute checks or retry past denials.

- Updated only .opencode/opencode.jsonc and this backlog. Added
  agents.verifier.permissions, preserving the global verifier prompt/model and existing
  rules. Top-level AGENTS.md edit approval rules are unchanged; no global agent edits.
- Approval requests: `lua5.1 tests/*`, exact `python3 tools/check_dashboard.py`, exact
  `python3 tools/check_diagnostics.py`, exact `git rev-parse HEAD`, and exact
  `git ls-files --cached --others --exclude-standard`.
- Later deny rules reject the plain traversal forms `lua5.1 tests/../*` and
  `lua5.1 tests/*/../*`. No blanket Lua/Python execution, inline code, arbitrary comparison
  helpers, external directories, edits or Git mutations are authorized by this change.
- Run prospective approved reviews from the project root. Inspect the actual script and
  dependencies; confirm its canonical location is inside tests/ rather than an escaping
  symlink. Command wildcards are raw text matching, NOT a filesystem sandbox or a complete
  shell/path security boundary. Saved broad approvals can bypass ask prompts; prefer
  Allow once, and never use another tool/command form to circumvent restrictions.
- Current Python checks were read and Lua runner entrypoints/IO patterns inspected;
  this is not a blanket certification of every current/future script or its dependencies.
  The two Python commands remain exact, with no wildcard arguments or new helper scripts.
- Existing .NET/Node and diff rules are untouched. Unlisted comparison/hash scripts need
  a separately reviewed, scoped permission change; do not route them through a test runner.
- The config remains local-only under the existing /.opencode/* ignore policy. Model,
  role-definition consolidation and other backlog items are not part of this change.
- Baseline snapshot and 188-project-path inventory:
  `/tmp/opencode/craftarmy-verifier-permissions-_honpa3n/manifest.json`.
- PRIMARY scoped validation PASS: 104 structural/reference assertions, including JSONC
  parsing, documented merged-rule simulations for all 14 current Lua runners and future/
  nested files, exact Python/Git asks, plain-traversal/inline/outside-command denials,
  preserved edit/secret/external-directory/subagent restrictions and unchanged existing
  diff/.NET/Node rules. All 186 other baseline project paths, global agents/config and
  Git HEAD/index unchanged. `git diff --no-ext-diff --check` PASS.
- Evidence: `verify.py` and `verification.json` beside the baseline manifest. These are
  primary reference simulations, NOT live OpenCode policy/scanner/prompt verification or
  independent-agent execution. No live verifier or approval prompt, addon suite, native
  check, previous-denial retry, install or Git mutation was launched. At that checkpoint,
  items 3–7 and the smaller follow-ups remained unstarted; completion authorized no next item.

## Item 3 — approved agent ownership/model scope and result (2026-11-22)

Read-only API inspection at the explicit CraftArmy Location confirmed the real conflict:
the merged implementer had the global high-reasoning model pin while its project prompt
said to inherit. The architect inherited planning-write permissions for selected paths
but not docs/dashboard contracts. Initial unscoped CLI requests selected the home Location,
so those were not used as project evidence; subsequent requests explicitly select the
CraftArmy directory using the API's documented location query.

The user chose:

- **Restore parent-model inheritance**, explicitly approving the wider effect on other
  projects using the global implementer default. Removed exactly its one model line in
  ~/.config/opencode/agents/implementer.md. Other projects may still override the model.
  The project implementer prompt/permissions are unchanged and PLAN's original D04
  inheritance decision remains accurate; no planning-decision revision is needed.
- **Read-only CraftArmy architect.** Added .opencode/agents/architect.md as a thin project
  override: its description/body clearly require proposals only, primary persistence,
  no commands or writes, and an explicit final edit denial for every path. It inherits
  existing read/discovery/skill permissions, model/steps and non-edit restrictions.
  Global architect behavior in other projects remains unchanged.

### Ownership after this change

| Agent | Global definition owns | CraftArmy override owns |
| --- | --- | --- |
| implementer | Common capability/safety rules and default parent-model inheritance | Approved-task execution prompt and child-delegation denial; no model override |
| architect | Common discovery/safety rules and existing model/step defaults | Read-only design prompt/description and final edit denial; primary persists proposals |
| verifier | Independent review prompt/model and baseline restrictions | Item 2 approval-gated project commands only, unchanged here |

Project overrides intentionally refine global definitions; they are not standalone
duplicates. Markdown bodies replace the agent system prompt, omitted scalar values
remain inherited, and permission rules append in order. Do not infer effective model
selection from prose or assume an omitted project model clears an existing global pin.

No AGENTS.md, PLAN.md, TASKS.md, source/test, item 1/2 configuration or skill edits were
authorized or made. The project architect override is local-only under the existing
/.opencode/* ignore policy; the global implementer change is outside the repo.

Baseline hashes/backups and before-state API responses for CraftArmy and the global-default
home Location: `/tmp/opencode/craftarmy-agent-ownership-ticdfriy/manifest.json` and
`before-*-agents.json`.

### Validation and limits

- PRIMARY 78 scoped assertions PASS: live read-only resolved-agent API responses at both
  explicit Locations confirm no implementer model override, the project architect's new
  prompt/final edit denial, preserved architect model/steps/discovery, and unchanged
  global architect/unrelated agents. Item 2's verifier definition/rules remain identical.
- Evaluated the loaded ordered rules for write/command/secret/delegation boundaries;
  this is reference evaluation of real API configuration, not actual denied tool attempts
  or interactive approval-prompt testing. No agents or model requests were launched.
- All 187 other baseline project paths unchanged, including item 1/2 config, project
  implementer, AGENTS/PLAN/TASKS, addon/tests and existing evidence. Global implementer
  reconstructs its preimage by restoring exactly one model line; other global agents/
  config and Git HEAD/index unchanged. `git diff --no-ext-diff --check` PASS.
- Evidence: `verify.py`, `verification.json`, and `after-*-agents.json` beside the baseline.
  No independent-agent execution, addon/native validation, previous-denial retry, install
  or Git mutation claimed. API inspection verifies configured inheritance, not an
  end-to-end inference run. Existing sessions' selected models were not changed; parent
  inheritance applies to new child launches without a separate assignment/model override.
- At that checkpoint, items 4–7 and smaller follow-ups remained unstarted; completion
  granted no new work.

## Item 4 — approved compact handoff scope and result (2026-11-22)

The user confirmed the global shared-skill/template scope before edits. No agent boundary
was crossed: primary instruction maintenance only, no implementation/review child launch.

- Updated ~/.config/opencode/skills/agent-handoff/SKILL.md and added
  templates/delegation.md. Dispatch normally targets 150–300 words, not a hard limit;
  it summarizes the existing living-plan contract, not another task format or registry.
- Ten fields: Task, Context, Contract, Scope, Compare, Checks, Evidence, Authority,
  Persist and Resume. Exact readable pointers replace repeated contract text, full
  logs/hash tables and command lists. Required detail must remain in the linked complete
  manifests/contract; missing/unreadable/stale pointers block rather than being guessed.
- Writer packets identify the actual baseline and owned working-tree output; review
  packets identify the frozen full candidate/diff including dirty/new-file scope.
  Preserve attribution, known failures/denials, ownership, amendments and all gates.
- Existing result headings remain, with explicit Scope/Review acceptance metadata;
  non-review roles say None — not a review. Results summarize with exact commands/results
  or a complete identified manifest; full logs are linked and unrun checks stay explicit.
- New children start fresh; resumed children retain potentially stale context and must
  reconcile durable state. Generic architect persistence is conditional on actual
  assignment/permissions; a read-only architect returns proposals for primary persistence.
- Manual preflight only. An automated packet validator was considered and deferred to
  the item 5 discussion; no deployed tooling, permission/model, agent-definition or
  living-plan task-format changes.
- Baseline/204-project-path inventory and global skill preimage:
  `/tmp/opencode/craftarmy-compact-handoff-0buw__5q/manifest.json`.
- PRIMARY scoped validation PASS: 41 structural/reference assertions; original Sources
  of truth, Status vocabulary and Quality gates sections byte-identical; living-plan
  contract section list and existing result headings preserved; ten packet fields and
  three local links/anchors checked. Five existing global role external-directory rules
  cover the new supporting template without permission changes. The illustrative
  placeholder packet is 124 whitespace-separated words; real packets target roughly
  150–300, not a length gate. No context/token/latency saving has been measured.
- 202 baseline project paths and 20 other global files are hash-identical; AGENTS/PLAN/
  TASKS, addon/tests, agent/config definitions, HEAD and index are unchanged from this
  task baseline. Existing edits by this task: shared SKILL.md and this backlog; new file:
  shared templates/delegation.md. `git diff --no-ext-diff --check` PASS.
- **Outside-scope drift, not hidden by the scoped PASS:** docs/rebalance-log.md changed
  after this task's baseline. Read-only inspection found its separate approved TASKS
  cleanup entry; it was left untouched. Original/observed hashes are in verification.json.
  The whole-project baseline-freeze assertion is explicitly NOT PASS, not reattributed
  as this task's edits or silently rebased. Subsequent scoped checks held that observed
  hash fixed; no author or exact external delta was inferred.
- Validation-helper corrections only: its initial section parser treated the fenced
  Handoff example as a real section boundary, and its initial size assertion incorrectly
  treated the soft target as a hard minimum. Corrected the temporary checker, not product
  tests or safety requirements. This helper checks these edits; it is not a deployed
  packet-completeness validator. Evidence: verify.py/verification.json beside the baseline.
- No live/end-to-end delegation, independent-agent execution, project checks, prior
  denial retries, native procedures, installs or Git mutations were launched by item 4.
  At that checkpoint, items 5–7 and Blizzard/command follow-ups remained unstarted.

## Item 5 — A05 validation runner delivery (2026-11-22)

User approved the complete tooling scope before implementation. One serial implementer,
two full independent review passes and separate PRIMARY checks/acceptance completed.
No addon implementation, AGENTS/PLAN, old test/tool, global agent/skill, native or Git
change was authorized or performed by this tooling task.

- New tools/run_validation.py, tests/test_validation_runner.py and tools/README.md;
  root README has a single marked additive Development note. TASKS A05 holds current
  gates/state; full contract at docs/references/validation-runner-contract.md.
- `python3 -B tools/run_validation.py` prints PLAN_ONLY without executing children or
  creating reports. Full execution requires --execute, a declared actor, and explicit
  approval covering every subprocess/read-only Git call. Prospective exact verifier
  asks also cover this plan, its verifier-role execute invocation, and the new tests.
- Fixed serial eighteen-command manifest preserves all seventeen earlier checks and adds
  runner regressions. No arbitrary command/manifest/output/filter/skip/retry options.
  Full batch invocation has NOT been run against the actual repo during delivery.
- Exclusive ignored artifacts/validation-runs/<run-id>/ outputs: full streamed logs,
  atomic schema-1 results, exact argv/exit/status/timing, before/after Git-visible nonsecret
  hashes and explicit exclusion/attribution limits. Failure, missing tools, drift and
  interruption are not PASS; remaining commands stay NOT_RUN, never automatically retried.
- Actor is caller-declared, not authenticated independence. The runner is not a sandbox,
  task/reversal proof, full-filesystem audit, native test, approval or acceptance engine.
  Existing scope-specific proofs/permissions still apply. Packet validator stays optional
  and unimplemented; no generic validation framework or new dependency was added.
- First writer preservation stopped on external decisions-index/ledger finalization from
  separate PLAN maintenance. Original failure retained; Amendment1 records exact observed
  hashes, without reverting or attributing external changes to A05. First review PASS
  identified one LOW fixture-only assertion cleanup leak; minimal test cleanup and two
  rejecting cases closed it under Amendment2, leaving every original assertion intact.
- Final FULL independent review PASS/no findings; verifier independently ran 36 tests and
  exact eighteen-command PLAN_ONLY successfully. PRIMARY separately ran those commands,
  both structural checks (133 Markdown/813 links) and whitespace, all PASS; 492 explicit
  preservation assertions confirm reviewed hashes/README reversal/task boundaries/source/
  global config/HEAD/index safety under recorded amendments. No historical execution
  gaps were filled by borrowing those results. No real Lua/full batch/native run occurred.
- Evidence: artifacts/validation-runner-comparison/review2/ and primary-final/;
  artifact writer directories preserve all earlier REDs/checks/freezes. PRIMARY's own
  log-summary helper interruption after check 3 was corrected by resuming only checks
  4–5; no completed check was rerun or product code changed for that helper issue.
- At item 5 completion, items 6–7 and Blizzard/command follow-ups remained unstarted.
  No future full execution, install, commit/push/release, native procedure or previous-denial
  retry was authorized.

## Item 6 — Progressive skill loading and host templates (2026-11-22)

User approved the exact thirteen-existing-file/three-new-file manifest before edits.
This was primary-thread skill/config maintenance, not addon implementation or an
independent-agent review. No child sessions or executable addon queue were started.

Approved changes (all other inputs protected):

- Under `/home/arbixal/.agents/skills/living-plan/`: revised SKILL.md; workflows
  scaffold.md, adopt.md, rebalance.md; references/cooled-heuristic.md; templates
  TASKS.template.md, CLAUDE-blurb.template.md and agents/implementer.template.md.
  Added references/detection.md, references/external-task-mirrors.md and
  templates/agents/implementer.claude.template.md.
- Under `/home/arbixal/.config/opencode/`: only the startup-loading spans in
  agents/architect.md and agents/implementer.md, and only descriptions in
  skills/agent-handoff/SKILL.md and skills/blizzard-api/SKILL.md.
- This backlog is the only project file edited. Actual AGENTS/README/PLAN/TASKS,
  project agent overrides/config, addon/tests/tools and prior evidence stay unchanged.

Results:

- Discovery-description characters: living-plan **1222 → 199**, agent-handoff
  **213 → 122**, blizzard-api **209 → 126**. Skill IDs/names remain stable; handoff
  and Blizzard bodies are byte-identical. Blizzard helper/retry work stays deferred.
- Loaded living-plan body: **1599 → 557 words**, **10459 → 4268 bytes**. Detection,
  effective-agent/host guidance and optional mirror rules are linked references.
  Ordinary handoff consumers need not run maintenance detection or load workflows.
  Existing gates, all five routes, warning semantics, thread history and live recovery
  conditions remain explicit. This measures source size, not actual token/cost savings.
- Global architect/implementer frontmatter is byte-identical, preserving all live model
  and permission settings; remaining body text outside exact startup spans is unchanged.
  Loading maintenance is conditional, not a change to their writing/read-only authority.
- Native OpenCode V2 template uses only description, mode=subagent and the approved
  deny-child-delegation rule. No name/tools legacy fields or model pin. Other permissions
  inherit; absent model does not clear an effective global pin. Scaffold/adopt must preview
  effective policy, not claim Claude tool-list equivalence or invent missing local agents.
- Original Claude template is retained byte-for-byte under its explicit host filename,
  never installed as an OpenCode definition. Host/model selection is explicit, not a
  Sonnet default. Template variants are alternatives for one role, not extra agents.
- Generated conductor/task guidance retains stable-instruction/README edit gates,
  serial dependencies and distinct evidence/acceptance. Task history stays in linked
  reports/archives instead of full PLAN session logs. Rebalance/cooled references no
  longer instruct implicit staging or commits; Git operations need separate scope.

Validation and evidence:

- PRIMARY checker: `python3 -B /tmp/opencode/craftarmy-item6-vjvc8h3m/validate.py` PASS.
  Checks cover 40 skill-relative references, ten rendered agent/task/conductor fixtures
  (OpenCode/Claude, alternate names, YAML punctuation/quotes, mirror/no-mirror), exact
  native frontmatter, original Claude retention, skill-body/startup edit boundaries,
  protected input hashes, HEAD/index, added whitespace and exact approved file additions.
- All 223 protected baseline files are unchanged; no protected drift was silently rebased.
  Preimages/manifest, full delivery diff, rendered text fixtures and final validation.json
  are in `/tmp/opencode/craftarmy-item6-vjvc8h3m/`. No generated agent was installed.
- Read-only `skill(living-plan)` selected the new router; the harness advertised all
  three shorter descriptions. This is discovery/loading evidence, not a live delegation
  or resolved-agent API test. V2 sources: opencode.ai/v2/docs/skills, /agents and /migrate-v1.
- Initial temporary checker flagged pre-existing trailing whitespace in the preserved
  Blizzard body. Corrected that checker to inspect changed lines; did not alter the body
  or weaken a product test. Source/code tests were not run or changed for this maintenance.
- No live delegation, resolved-agent API query, addon/native/full-batch execution,
  agent installation, dependency installation, secrets, permission/model edits or Git
  mutation. At item 6 completion, item 7 and smaller Blizzard/command follow-ups remained
  unstarted; approvals for them, full runner execution, release or installation were not
  inferred.

## Item 7 — Bounded delegation routing (2026-11-22)

User approved the three-file scope before edits. Primary performed skill maintenance;
this was not an executable addon task, independent-agent review or live routing trial.

Approved changes only:

- New `/home/arbixal/.config/opencode/skills/agent-handoff/references/routing.md`.
- Shared agent-handoff/SKILL.md: conditional routing-reference pointer and explicit
  parallel opt-in wording within Ownership and scheduling. Its frontmatter and every
  other contract section remain exact. Supporting detail loads only when needed.
- This backlog: completion and attributed results. Actual project instructions,
  README/PLAN/TASKS, agent overrides, permission configuration and addon files unchanged.

Routing guidance:

- Keep trivial reads and human decisions/interviews in primary. Use existing explore,
  architect, implementer, verifier, platform-reviewer and release-manager roles only for
  their bounded applicable work; no mandatory tour, new agent, model change or review
  waiver. Read-only project overrides remain authoritative. Primary persists proposals,
  findings and gate state; children do not launch one another.
- Prefer the same writer for bounded corrections and the same independent verifier for
  re-review. Revalidate current durable contract/amendments, assignment/ownership,
  candidate/comparison including dirty/new files, checks and known denials. A new session
  for incompatible/unavailable context does not erase restrictions; never recycle the
  implementation writer as an independent verifier or switch agents to bypass denial.
- Freeze the corrected candidate before re-review; assess the full assigned scope, not
  just newest fix hunks. Changed bytes invalidate affected checks; previous results keep
  their original scope, producer and time. Expanded scope/design returns to primary for
  settlement/approval before writing. The existing ten-field packet stays byte-identical.
- One writer, serial pieces and serialized review/check work remain the default.
  Parallel agents require explicit task-scoped opt-in, including read-only reviewers;
  a frozen target alone grants none. Approved concurrency still needs independent
  questions, exact scope/identity, ownership and nonconflicting validation resources.
  No implicit release/Git/install authority follows from routing or passing review.

Validation and limits:

- PRIMARY: `python3 -B /tmp/opencode/craftarmy-item7-xfp02ap0/validate.py` PASS.
  Static walkthroughs cover 22 cases: role applicability/tiny reads, required review,
  same-role correction/re-review, incompatible sessions, stale identity, denied checks,
  writer/reviewer independence, platform N/A, release drafts, missing parallel opt-in,
  frozen/moving targets, resource conflicts, nested agents and blocked dependencies.
  Source excerpts/expected outcomes are recorded in validation.json; there is no executed
  routing engine, automated dispatcher or live behavior claim.
- All 237 protected baseline files remain exact, including the ten-field template,
  agent definitions, living-plan/Blizzard skills, models/permissions, project contracts,
  source/tests/tools and HEAD/index. No extra project-visible or global agent/config
  files were created. Snapshots/manifest, full delivery.diff, checker and report are at
  `/tmp/opencode/craftarmy-item7-xfp02ap0/`; no protected drift was rebased away.
- No live delegation, service/API query, addon/native/full-batch execution, dependency
  or agent installation, secret access, permission/model edits or Git mutation.
  All seven main improvement items are now complete at their recorded scope; smaller
  Blizzard retry/batching and optional prompt-command follow-ups remain unstarted.
  A05 real batch execution and all existing addon/native gates still need their own scope;
  this documentation change grants no further implementation, checks or release authority.
