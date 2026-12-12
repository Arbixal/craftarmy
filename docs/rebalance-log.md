# Rebalance log

## Config

- planning_doc: PLAN.md
- task_doc: TASKS.md
- conductor: AGENTS.md
- agent_definition: .opencode/agents/implementer.md
- threshold_words: 5000
- threshold_bytes: 40960
- task_threshold_words: 5000
- task_threshold_bytes: 49152
- task_completed_percent: 60
- recency_keep_sessions: 3

## Rules

No automatic cooling rules promoted yet.

## Runs

### 2026-11-05 — scaffold

- Detected greenfield: empty workspace, no existing planning documents or code.
- User requested living-plan write-up and approved the file/directory manifest.
- Reused the existing conversation proposal; no additional grill rounds run.
- Recorded user requirements as D01–D03 and workflow approval as D04.
- Preserved recommendations in docs/design.md; opened Q01–Q06 and parked P01–P02.
- Created the conductor, task contract, and model-inheriting OpenCode implementer.
- No documents overwritten or relocated; no implementation queue promoted or run.
- No source implementation, Git initialization, commit, release, or deployment.
- Validation: read-only Python check passed for 14 Markdown files, 29 local
  links/anchors, required directories, template completion, and expected unpinned
  implementer frontmatter. No application or in-game tests run.

### 2026-11-05 — grill (in progress; Round 1 recorded)

- Resumed existing decision tree in the primary session; did not re-open D01–D04.
- Asked seven product-scope/priority questions; user accepted all recommendations.
- Two decision promotions: D05 (scope/audience/delivery) and D06 (knowledge/build policy).
- Appended dated Round 1 history to Q01, Q02, Q05, and Q06 without rewriting earlier entries.
- Q01 release coverage decided; exact client/build validation remains Q03.
- Q02/Q05/Q06 retain dependent detail. Q03/Q04 factual checks remain open; P01/P02 dormant.
- Session 2 records progress; Round 2 pending. No implementation or delegation started.

### 2026-11-05 — grill (in progress; Round 2 recorded)

- User answered six questions, refining gear/knowledge display and selecting Inscription.
- Two decision promotions: D07 (dashboard semantics) and D08 (route targets/architecture).
- Appended Q02/Q03/Q05/Q06 histories and opened Q07 for material/resource/workflow policies.
- Updated the design reference for three rarity/rank indicators, tool/enchant stats,
  knowledge bars/tooltips, passive warnings, and Inscription-first delivery.
- User accepted adaptive curated routes and three targets; no universal optimizer.
- Round 3 pending; no implementation, diagnostic addon, or agent run started.

### 2026-11-05 — grill (in progress; Round 3 recorded)

- Recorded seven answers; user refined Warband inclusion to opt-in and chose one
  reusable `CraftArmy` export list rather than per-character/profession/target lists.
- Two promotions: D09 (shopping/resource/manual execution) and D10 (bars/archiving).
- Appended Q02/Q05/Q06/Q07 histories; product policies Q02/Q05/Q07 now decided.
- Opened Q08–Q10 for remaining guide content/quality/compatibility boundaries.
- One read-only general agent researching Q03/Q04 public-source evidence under the
  living-plan fact-finding workflow; primary retains all document ownership.
- No implementation, installed dependencies, runtime tests, release, or Git operations.

### 2026-11-05 — grill factual-research handoff persisted

- General agent returned PARTIAL; primary recorded pinned Retail source evidence,
  secondary-source Auctionator API candidates, inaccessible upstream, and live gaps.
- Updated Q03/Q04, PLAN.md Session 2, and TASKS.md planning-research report/run state.
- No product promotions from source evidence; Q03/Q04 stay open. No user response
  to Round 4 inferred from the automatic research notification.
- Validation limited to public reads; no installed client/API, runtime, or release checks.

### 2026-11-05 — grill complete (Round 4; four rounds total)

- User accepted all three final recommendations; promoted D11 (knowledge-source scope)
  and D12 (reagent quality/cost and compatibility behavior).
- Appended Q08/Q09/Q10 dispositions; parked the full weekly tracker in P03.
- Four rounds, 23 numbered product questions; decisions D05–D12 added during grill.
- All product branches disposed. Q03/Q04 remain factual evidence gaps; Q06 remains
  primary-owned tooling/handoff preparation. P01/P02 stay parked.
- Updated PLAN.md, TASKS.md, and design reference; no task queue promoted or executed.
- Next proposed action: prepare an approval-gated API-feasibility task contract.
- No addon implementation, runtime tests, installation, Git operations, or publication.
- Final read-only Python documentation check: PASS for 19 Markdown files, 43 local
  links/anchors, D01–D12 uniqueness/order, required directories, template completion,
  expected implementer configuration, and absence of Lua/TOC implementation files.

### 2026-11-05 — task-contract preparation

- User authorized the next planning step; drafted T01 in the existing TASKS.md contract.
- Six unstarted pieces; explicit nine-file future manifest, test commands, evidence
  gates, ownership, and no-mutation boundaries. Execution remains approval-blocked.
- Recorded missing local Lua tooling and no-install test strategy in Q06/PLAN.md.
- No new source/test files, addon install, interpreter install, task execution, Git
  mutation, or publication. Q03/Q04 remain unresolved technical evidence questions.
- Contract check PASS: 19 Markdown files, 46 local links/anchors, required sections,
  six unstarted pieces, approval gate, and no Lua/TOC implementation. No code tests run.

### 2026-11-05 — T01 implementation and static review

- User explicitly approved T01. One synchronous implementer delivered the nine-file
  scoped harness/tests/docs; task remains PARTIAL for unrun fixture/client acceptance.
- Independent verifier statically reviewed frozen files/APIs; no concrete blocking
  finding. Verifier shell checks were permission-denied, accurately recorded NOT RUN.
- Primary separately inspected/reran the Python structural checker (PASS, exit 0)
  and matched all eight recorded source/tool/README hashes. No hashed files changed.
- Persisted review attribution/results in TASKS.md, evidence.md, PLAN.md and Q03/Q04;
  updated conductor for real project state. No live claims; Q03/Q04 remain open.
- No installs, gameplay/list mutations, credentials, Git operations, publication, or
  deployment. Next: user-run WoW fixtures and labeled Inscription evidence.

### 2026-11-05 — first client evidence recorded

- User reports 18/18 fixtures PASS and an open-Inscription capture on 12.1.5/70783,
  Interface 120105, diagnostic 0.1.0, Auctionator 341.
- Recorded sanitized field observations and attribution in evidence.md, TASKS.md,
  PLAN.md and Q03/Q04. Did not persist raw identifiers or full item links.
- Live sample exposes 64-node-prefix and byte-budget knowledge coverage limitations;
  capture acceptance CHANGES REQUIRED, broader feasibility INCOMPLETE.
- Proposed a compact path-first repair plus regression tests; no repair source changed,
  task queue executed, gameplay/list mutation, installation, or release performed.

### 2026-11-05 — T01 R1 approved, implemented, and statically reviewed

- User approved the correction; primary specified R1 pieces 7–10 and one implementer
  delivered 0.1.1-diagnostic within the existing manifest. No stored samples erased.
- Path-first/all-tab capture, coverage reserve within original limits, explicit
  omissions/failures, and five new fixtures (23 definitions) delivered.
- Primary structural check PASS and new eight-file hashes match. Independent static
  review COMPLETE with no blocking finding; verifier shell checks permission-denied.
- Persisted review/check attribution, revised evidence identity and retest gate.
  Runtime acceptance remains INCOMPLETE; original 18/18 is not a revised test result.
- Next: user manual update and fresh 23-case fixture/open-Inscription capture.
  No dependency/game installation by agents, gameplay/list mutation, Git, or release.

### 2026-11-05 — R1 user validation recorded

- User reports revised 23/23 fixtures PASS and all 35 Inscription paths captured
  without truncation/failure/drops. Specific capture correction accepted PASS.
- Recorded sanitized mixed-rarity/stat/concentration evidence and original-history
  retention. Broader feasibility remains INCOMPLETE; Q03/Q04 remain open.
- Pinned Blizzard rank-display source confirms variable unlock-entry exclusion;
  conditional arithmetic reconciles raw 277 to shared spent 260, not a production rule.
- Updated evidence, task status, Q03 and PLAN. No source changes or raw character
  data persisted; no agent-run client actions, installs, mutations or release.

### 2026-11-05 — targeted currency/enchant evidence recorded

- User confirmed currency 3261 name/balance as Artisan Scribe's Moxie 240.
- User confirmed the quill was unenchanted during the prior scan, now enchanted;
  positive tooltip/stat observation remains pending. No universal absence inference.
- Updated TASKS.md, evidence.md, Q03 and PLAN; no code changes, raw character data,
  new implementation, agent client action, installation, or release.

### 2026-11-05 — positive enchant observation recorded

- User's typed permanent-enchantment filter returned Haranir Multicrafting on the
  quill. Recorded presence/localized stat-name evidence and absent rightText semantics.
- Icon/rank not copied and numeric enchant ID not observed; no inferred quality or
  universal localized parser. No source changes, raw character data, game actions,
  installation or release.

### 2026-11-05 — numeric enchant mapping recorded

- User reported equipped-instance enchant ID 8005 after the positive Haranir
  Multicrafting line, supporting this ID's Multicraft category on the tested client.
- Persisted scoped mapping/provenance in evidence.md, Q03, TASKS/PLAN. No rank,
  bonus amount, other enchant IDs/locales, or new code inferred. No source changes,
  game action by agents, installations, Git operations, or release.

### 2026-11-17 — task-history eviction (11557 → 109 lines)

- User requested TASKS cleanup before addressing the reported table redraw. Primary
  showed the11-archive manifest, destinations, live-item carve-outs, supporting docs,
  stale-state removal and projected100–150line hot file; user confirmed “Yes”.
- Detected full existing workflow. PLAN13149words was below the15000word threshold;
  no PLAN structural rebalance or unrelated history cleanup performed.
- TASKS before:11557lines/82540words,121checked and2historical blocked implementation
  boxes.11537lines (99.83% of the old file) were accumulated task-block material.
  T02's remaining live conditions were extracted before archiving its partial history;
  archiving does not imply those conditions or broader T01/T02 acceptance are complete.
- Created `docs/tasks/archive/{S01,U05,K09,K08,E05,E04,E03,E02,E01,T02,T01}.md`.
  Original line ranges/dates are indexed in `docs/tasks/README.md`. All11blocks copied
  mechanically, wording intact except17relative Markdown link-target rebases. Wrappers
  mark historical ACTIVE/BLOCKED/next-step labels non-executable. No archive overwritten.
- Original backup taken BEFORE changes:
  `/tmp/opencode/craftarmy-task-eviction-ogqkfnou/TASKS.md.bak`.
  Original TASKS SHA256:
  `691e93b6236e895016a89137eedd42c284697f71bc0ec0b7c26bc1bd8be6c797`.
  Same directory holds before-files.json and archive-manifest.json (source ranges,
  source/rebased hashes, link-token transformations and per-block retention results).
- All11inverse comparisons restore exact original block bytes. Reconstructed original
  header +11restored blocks +removed trailing8-line obsolete Done index equals the full
  backup byte-for-byte. Original two blocked boxes remain intact in archived T02.
- Removed the obsolete hot Done paragraph saying the production dashboard was unbuilt;
  its T01-R1 result is duplicated in retained T01 history. New TASKS retains current
  status/run state, no active implementation queue, redraw/open acceptance gaps, deferred
  priorities, validation rules and a Done/history index. It is109lines/902words, a99.06%
  line reduction. No pending implementation/future work discarded or relabeled PASS.
- Retained all11legacy top-level task anchors; existing PLAN/Q03/Q06 T02 links still
  resolve. Added task/docs index and `docs/references/validation-and-recovery.md` for
  reusable lessons, scripts/artifact pointers and recovery/evidence policy. Current
  addon manifests remain in dashboard/diagnostic READMEs, not buried solely in archives.
- AGENTS now states check→collapse→evict and the what-never-leaves list. No automatic
  cooling rule promoted: further relocations still require a confirmed manifest.
- Recorded latest user evidence in PLAN/Q03/Q05/dashboard README/evidence/S01 review:
  multiple previously blocked scans succeed, older snapshots correct; frequent table
  disappearance/reappearance on profession open/close remains unresolved. No inferred
  timings/migration steps/full UI acceptance, diagnosis or redraw fix. No new test round.
- Validation performed: all original question/evidence bytes retained as prefixes;
  only9approved existing documentation files changed,13new documentation files added,
  no paths removed. All other65original file hashes unchanged, including addons,
  diagnostics, tests, tools and agent configuration. Historical fixture463/463+744K6/
  565K7/23 results retained, NOT rerun or presented as new Lua execution.
- `python3 tools/check_dashboard.py`:PASS17required/42Markdown/170links, all eight
  diagnostic hashes unchanged. `python3 tools/check_diagnostics.py`:PASS. These are
  structural/docs checks only. FullnativeINCOMPLETE87/149/allrankUNVERIFIED unchanged.
- No source edits, new writer/delegation, dependency/game installation, private saved
  data reads, native probe/selftest chase, Git mutations, publication or release.

### 2026-11-17 — PLAN rebalance (13266 → 3058 words)

- User requested PLAN rebalance below the default threshold, then confirmed “Yes” to
  the proposed D05/D07 histories, nine session archives, two indexes, current summaries,
  legacy anchors, conductor/ledger changes and approximately 2500–3500-word hot plan.
  This is an approved history split, not wholesale cooling of still-active requirements.
  All twelve decisions remain hot; no new product decision or implementation authorization.
- Explicit **one-time exception**: archive all nine November 5–7 session logs, rather
  than keeping the last three. Current status stays inline/in TASKS. Future policy and
  `recency_keep_sessions: 3` are unchanged; next session number is 10. No automatic
  cooling rule promoted and no recurring-reason promotion candidate established.

| Material | Destination | Original PLAN lines | Reason |
| --- | --- | --- | --- |
| D05 full history | [D05](decisions/D05-history.md) | 78–331 | Accumulated profession/evidence/delivery narrative; current scope retained |
| D07 full history | [D07](decisions/D07-history.md) | 343–675 | Superseded UI iterations and storage chronology; latest requirements retained |
| Session 1 | [01](sessions/session-01.md) | 773–786 | Older scaffold history; approved exception |
| Session 2 | [02](sessions/session-02.md) | 787–854 | Older design interview; approved exception |
| Session 3 | [03](sessions/session-03.md) | 855–873 | Older task preparation; approved exception |
| Session 4 | [04](sessions/session-04.md) | 874–911 | Older diagnostic delivery/evidence; approved exception |
| Session 5 | [05](sessions/session-05.md) | 912–977 | Older diagnostic correction/evidence; approved exception |
| Session 6 | [06](sessions/session-06.md) | 978–998 | Older dashboard preparation; approved exception |
| Session 7 | [07](sessions/session-07.md) | 999–1131 | Older dashboard delivery/evidence; approved exception |
| Session 8 | [08](sessions/session-08.md) | 1132–1181 | Older UI polish; approved exception |
| Session 9 | [09](sessions/session-09.md) | 1182–1618 | Older table/Knowledge/performance history; approved exception |

- Original backup captured before any edits:
  `/tmp/opencode/craftarmy-plan-rebalance-d_i4j_z1/PLAN.md.bak`.
  Original SHA256:
  `50980851c75dc9b7cd863037a1be9820eda5cc79b95c043cadb41bb6085a3c5a`.
  Same directory contains `before-files.json` (87 original files) and
  `archive-manifest.json` (exact offsets/ranges, source/rebased hashes and transformations).
- Eleven archives preserve **1433 original lines / 11829 words**. Wording is unchanged
  except six mechanical relative-link rebases (D05 two, D07 three, Session 6 one).
  All eleven inverse comparisons recover original source blocks exactly. Wrappers mark
  old approval/blocker/next instructions historical. Existing archives were checked after
  continuation, not recreated or overwritten blindly.
- Created [decision index](decisions/README.md) and [session index](sessions/README.md).
  PLAN is now **463 lines / 3058 words**, down from 1630 / 13266 (76.95% fewer words).
  Current scope, 46-character/future-growth requirement, shared/independently bounded
  storage safeguards, scheduling, successful refresh/retention evidence, redraw issue,
  guide priorities and deferred Details/recipe semantics remain visible.
- Nine other decision bodies survive as exact prefixes; D02 keeps its original field
  list and replaces superseded pending-UI wording with explicit D07/D10 pointers.
  D01/D04/D10 receive clarifications; D10 explicitly supersedes the historical
  Inscription-only numeric/raw gate with approved eight-profession K09 semantics,
  without widening Details or claiming all-rank proof. No requirements cancelled.
- All **106** original PLAN heading anchors retained (including 87 historical navigation
  aliases), all twelve decision IDs preserved. Existing D05/D07 task-archive backlinks
  still resolve. All thirteen new archives/indexes are reachable from PLAN/TASKS.
  Link scan flagged the older storage proposal as unreferenced; PLAN now links it as
  historical rationale, explicitly not the implemented contract. No document relocated
  beyond the approved manifest. AGENTS explains hot/history navigation and the exception.
- Validation: `python3 tools/check_dashboard.py` PASS (17 required files, 55 Markdown
  documents, 263 local links/anchors, eight diagnostic hashes unchanged);
  `python3 tools/check_diagnostics.py` PASS. Structural/documentation evidence only,
  not new Lua execution, native APIs or performance validation.
- Final scope: only PLAN, AGENTS and this append-only ledger changed among 87 original
  files; thirteen new documentation files, no deletions. Other 84 original files,
  including TASKS, question/evidence histories, addon/diagnostics/tests/tools and agent
  configuration, remain hash-identical. All sixteen reviewed source/check hashes retained.
- Historical full native **INCOMPLETE 87/149**, all-rank **UNVERIFIED**, independent
  execution/comparison limitations and missing external bundle remain unchanged.
  No writer, redraw/source/test change, repeated capture/IDs/full-selftest chase,
  dependency/game installation, private data reads, Git operation, publication or release.

### 2026-11-18 — TASKS completed-queue eviction (4521 → 156 lines)

- User requested “Cleanup TASKS.md”, then explicitly confirmed “Yes” to the proposed
  twelve-queue archive manifest, prior status/housekeeping snapshot, current-state rewrite,
  history index, reusable lessons and this ledger. No active implementation writer.
- Full planning workflow present; PLAN696lines/5345words is below15000word threshold.
  No PLAN rebalance, agent/source edits or unrelated history relocation performed.
- Before: TASKS4521lines/34884words,50checked and3unchecked boxes. Completed queue bodies
  occupied4312lines/95.4%. No unchecked implementation pieces inside the twelve queues.
- Created `docs/tasks/archive/{U15,U14,U13,U12,U11,U10,U09,U08,M01,U07,U06,R01}.md` and
  `docs/tasks/archive/dashboard-status-2026-11-18.md`; no existing archive overwritten.
  Source ranges and run dates are indexed in `docs/tasks/README.md`. Queue wording is
  preserved, with33relative Markdown targets rebased mechanically. Snapshot retains the
  other209lines, including stale status/open/deferred/index/maintenance wording.
- Backup taken BEFORE changes at
  `/tmp/opencode/craftarmy-task-cleanup-20261118-6g8r1e45/TASKS.md.bak`.
  Original SHA256:
  `23075cbc91c5c36eba57f216bb860ecadf95201d17eafcf8f414445a069563ff`.
  Same directory holds `before-files.json` (136original files), `archive-manifest.json`
  (ranges, hashes and exact link-token transformations) and `original-anchors.json`.
- Current TASKS156lines/1567words retains accepted crafting-dashboard sign-off, the
  five-profession expansion priority/API-capture gate, no executable queue/writer, open
  semantics/attribution/estimate/evidence limits, deferred guides/Details/parked work,
  validation rules and all23queue-history links. No fixed cap/reset/forced-recovery scan.
- Removed stale pending dashboard sign-off/C1–C6 instructions from the LIVE view and
  updated resolved redraw/old milestone summaries. Exact old wording survives in the
  historical snapshot. No unresolved field or native evidence condition marked PASS.
- All137pre-cleanup TASKS heading/explicit anchors retained. Old generic section anchors
  now sit beside their matching queue index rows, leading readers to the archive.
- Reusable hyperlink/instance-metadata, normal-vs-Shift tooltip, observed-vs-estimated,
  filtering/grouping and redraw/coalescing lessons added to the existing operational
  reference. Existing addon/script/asset inventories remain in their READMEs/manifest;
  the task index links current capability research and the icon manifest.
- AGENTS already states check→collapse→evict, confirmed manifests, no active writer and
  the what-never-leaves rule; no conductor edit needed. No automatic cooling rule promoted.
- Final retention verification PASS: all14source segments in13archives, with33link rebases
  reversed, reconstruct the entire original4521-line file byte-for-byte. No gaps or lost
  lines. All137original heading/explicit anchors retained; no duplicate explicit aliases.
- Final scope verification PASS: exactly4approved existing docs changed (TASKS, task
  index, operational reference and this log),13new docs, no original paths removed.
  Other132original files hash-identical, including addon/diagnostics/tests/tools/media/
  agent configuration and all pre-existing uncommitted planning/question/audit work.
  Results recorded in `verification.json` alongside the backup/manifest.
- `python3 tools/check_dashboard.py`:PASS17required/85Markdown/468local links and anchors,
  eight diagnostic hashes unchanged. `python3 tools/check_diagnostics.py`:PASS9required/
  exact packaging/order/metadata. `git diff --check`:PASS. Structural/documentation and
  retention evidence only, not Lua/native validation. TASKS line reduction96.55%; word
  reduction95.51%. All current-state limits and deferred work remain visible.
- No Lua/native suite execution claimed; existing512/all19/744K6/565K7/23 results are
  retained history only. Full native **INCOMPLETE87/149**, all-rank **UNVERIFIED**, quantified
  offline estimate accuracy and independent-execution limits remain unchanged.
- No addon/tests/tools/media edits, new writer/delegation, dependency/game installation,
  private SavedVariables access, gameplay/reset actions, commit/push/publication or release.

### 2026-11-22 — approved agent-instruction maintenance (item 1)

- User approved lower per-project PLAN/TASKS warnings, stable-only AGENTS.md and an
  approval gate, then explicitly confirmed the exact five-part maintenance manifest.
- PLAN warning: >5000 words OR >40960 bytes; TASKS: >5000 words OR >49152 bytes OR
  >60% completed-history lines. Retain 3 concise sessions. Warnings propose maintenance
  through living-plan; they are not hard caps, background monitoring or relocation approval.
- Global living-plan instructions now recognize these optional byte/task keys while
  preserving prior defaults for other projects. Routine conductor updates are prohibited;
  only explicitly approved instruction-maintenance edits may change AGENTS.md/CLAUDE.md.
- Preserved the entire 487-line pre-cleanup AGENTS.md in
  [historical snapshot](references/archive/AGENTS-2026-11-22.md), with only an outer
  historical wrapper. Root AGENTS.md is now 121 lines of enduring rules/navigation,
  including stable-only policy, evidence/write safety and pointers to current TASKS state.
- Added project .opencode/opencode.jsonc approval-gated edits for AGENTS.md; existing
  agent-specific child denials remain. No global agent or MCP configuration changes.
  Existing /.opencode/* ignore policy makes this configuration local-only; no ignore
  rules or Git tracking were changed. Global skill edits also live outside the repo.
- Baseline backup/186-project-path inventory and five global skill preimages:
  `/tmp/opencode/craftarmy-agent-maintenance-w8gbf__h/manifest.json`.
  Original AGENTS SHA256: `9eb79a1001055ef0c106361ab62f680571ef4472667af4773ca9f8b2aa79938a`.
- PRIMARY scoped validation PASS: fenced archive body exactly reconstructs the original
  41406 bytes; historical ledger retained apart from approved Config changes and this
  appended entry; JSONC parses; documented warning boundaries and ordered permission
  rules simulated, including all five existing child denials; 17 relative Markdown
  links/anchors resolve. No inbound AGENTS.md# links found. This is structural/reference
  validation, NOT a live OpenCode approval-prompt or executable skill-engine test.
- All 183 nonassigned baseline project paths unchanged, including PLAN/TASKS/addon/tests;
  global agents/MCP unchanged; HEAD/index unchanged. Exactly 3 existing project files,
  2 new project files (one ignored local config), and 5 global skill files in scope.
  Evidence: `verification.json` and `verify.py` alongside the baseline manifest. Initial
  scope-check expectation omitted the ignored config; corrected the validator inventory,
  not the ignore policy or product files, then scoped validation PASS.
- No addon suite, native check, staging, commit, push or installation performed by this
  maintenance. No live prompt was triggered merely to test the new approval gate. Use
  Allow once for future deliberate maintenance; saved broad approvals can bypass an ask
  prompt, and shell is not sandboxed, so stable-only/no-bypass instructions remain essential.
- PLAN.md/TASKS.md and dashboard README are deliberately not rebalanced in this pass;
  their next living-plan invocation uses the new warnings and still needs its own manifest.

### 2026-11-22 — approved TASKS history eviction (5619 → 297 lines)

- User requested `cleanup TASKS.md`, then explicitly answered Yes to the fifteen-file
  archive manifest before mutation. No active implementation writer/reviewer/check job;
  U17b was locally accepted with native-performance feedback pending. That gate stays hot.
- Config inspected first: TASKS42119words/440743bytes exceeded5000words/49152bytes; after
  lifting live conditions,5346/5619lines(95.1%) were eligible cooled narrative. PLAN9793words/
  90859bytes also exceeds its warning settings but was outside this approved cleanup and
  remains byte-exact. No warning threshold or automatic cooling rule was changed.
- Fifteen NEW archives and exact source ranges are in the
  [2026-11-22 extraction map](tasks/README.md#2026-11-22-extraction-map). U17b's complete original
  block is a snapshot, not retirement of its current handoff. Other archives preserve
  U17a/U16 investigation/U16a/b/c/P04/R04/R03/V01/R02/P03/P02/P01 and prior status/housekeeping.
  No existing archive was overwritten. Historical ACTIVE/BLOCKED/next/approval text is
  expressly non-executable; all5619original lines survive exactly once across the payloads.
- Current TASKS:297lines/2675words/27729bytes. Reductions:94.71%lines/93.65%words/93.71%bytes.
  Compatibility navigation is included; all181original heading/explicit anchors remain.
  Nine completed U17b pieces, pending native feedback, open issues, accepted behavior,
  deferred work, full17command inventory, actual-tree recovery and consumed Git approvals stay hot.
- Removed obsolete current-layer summaries, not evidence: Cooking warning/filter is accepted
  while Fishing remains pending; profession expansion is implemented; R04 continuity is fixed.
  Do not reactivate historical capture/version/flicker/accepted-check instructions. Fullnative
  INCOMPLETE87/149/all-rankUNVERIFIED, accuracy uncertainty and independent-executionNOTRUN
  remain explicit. No native smoothness, broader acceptance or source-work authority inferred.
- Lifted callback-input ownership, final-boundary reentry, budget/metadata, nativeFontString,
  realistic fixture-clock and performance-attribution lessons into existing
  [validation/recovery](references/validation-and-recovery.md#callback-cache-and-native-widget-lessons-p01u17b).
  Current module/root READMEs and TASKS retain script inventory; no scripts/assets moved.
- Snapshot/proofs: ignored `artifacts/tasks-cleanup-2026-11-22/manifest.json`, four immutable
  document preimages, `prepare.py`, `assemble.py`, `verify.py`, `anchor-map.json`,
  `verification.json` and `validation-results.json`. Original TASKS SHA256
  `4b477799dcd460bccfe35132c602a975dfd979b0e09b3925b480cc0aab5f4eeb`.
  Mechanical creation uses exclusive new-file writes; TASKS replacement was installed by patch
  moves with a second complete original preimage. No shell edit of existing project docs or
  edit-restriction bypass. Only relative Markdown targets were rebased in archived payloads.
- PRIMARY inverse retention PASS: fifteen archives restore all5619lines/440743bytes exactly
  after reversing65target substitutions; resolved path/query/fragment meaning preserved.
  All181old anchors, live-gate assertions, four preimages and nine accepted U17b target hashes
  PASS.188baselineproject paths→203: exactly4existing docs changed+15new archives;
  all184nonassigned paths unchanged, including PLAN/AGENTS/addon/tests/tools/assets and all
  earlier archives/unrelated user work. HEAD and raw index/cached diff unchanged.
- Structural validation PASS: `python3 -B tools/check_dashboard.py`17required/126Markdown/
  713local links/anchors/eight diagnostic hashes (711before this ledger entry);
  `python3 -B tools/check_diagnostics.py`
  9required/exactpackaging/oneSavedVariables; `git diff --check` exit0. Initial doc check caught
  a newly typed nonexistent R04 review link; corrected only that new lesson link to the actual
  preserved R04 evidence, then full link check PASS. No source/runtime defect or waived check.
- Documentation/retention evidence ONLY: no Lua/native suite, addon implementation, new
  delegate, captures, private SavedVariables access, gameplay/gear/reset operation, dependency/
  game installation, agent/global configuration, conductor update or Git mutation performed.
  Earlier test/performance results remain their original attributed history, not rerun evidence.

### 2026-11-22 — approved PLAN rebalance (1215 → 419 lines)

- User requested `Rebalance PLAN.md`, then confirmed the exact five-file relocation manifest
  before mutation. Current TASKS showed U17b locally accepted/pending native feedback and no
  active source writer/reviewer/check job. This maintenance does not advance that native gate.
- Config/heuristics inspected first: PLAN9793words/90859bytes exceeded5000words/40960bytes;
  TASKS297lines/2675words/27729bytes remained below its size warnings. No thresholds, automatic
  cooling rules, unbuilt markers or three-numbered-session retention settings were changed.
- New history files, each created exclusively without overwriting any existing record:

  | Original PLAN lines | Destination | Reason |
  | --- | --- | --- |
  | 14–33 and562–700 | [Dashboard polish/sign-off](sessions/dashboard-polish-2026-11-17-18.md) | Cooled Nov17–18 delivery/approval chronology, not live execution state |
  | 34–323 | [Profession expansion/refresh](sessions/profession-refresh-2026-11-18-20.md) | Cooled Nov18–20 evidence/activation/failure/fix chronology; live field gates lifted |
  | 324–561 | [Dashboard performance](sessions/dashboard-performance-2026-11-20-22.md) | Detailed checkpoint/profile/U16–U17 chronology; current priority/tradeoff/limits stay hot |
  | 701–1067 | [Original D01–D12 text](decisions/requirements-2026-11-22.md) | Complete provenance snapshot, not cooling away foundational/current requirements |
  | 1–13 and1068–1215 | [Prior header/navigation](references/archive/PLAN-status-navigation-2026-11-22.md) | Preserve old framing/pointers/aliases/footer, including superseded15000-word default |

- All twelve decision IDs and their current requirements remain in PLAN. D01/D02/D03/D06/
  D08/D09/D11/D12 bodies are byte-exact; D04/D05/D07/D10 consolidate previously confirmed
  workflow, thirteen-profession scope, accepted presentation/performance and accounting
  refinements. No new product decision/thread promotion or future runtime permission inferred.
  Original text remains fully available for comparison, including superseded presentation/
  pending-acceptance wording. Existing D05/D07 histories and all earlier archives are unchanged.
- Current overview/D07 retain U17b pending native feedback, performance-over-passive-freshness
  policy, stricter saved-data/action safety, R04/P04 focused acceptance, Fishing uncertainty,
  guide requirements, prediction restrictions and evidence attribution. No capture/version/
  accepted-check request is reactivated. Current execution/recovery authority stays in TASKS.
- Current PLAN419lines/3555words/35020bytes: reductions65.51%lines/63.70%words/61.46%bytes;
  below both enabled warning sizes. All109old heading/explicit anchors remain. Legacy session
  aliases were mechanically regrouped into ten pointer rows; question/parking pointers are
  byte-exact and no thread was edited. No numbered session was added/evicted/renumbered;
  next remains10 and future policy keeps the latest three inline. New chronology is unnumbered.
- Snapshot/proofs: ignored `artifacts/plan-rebalance-2026-11-22/manifest.json`, four document
  preimages, `prepare.py`, `assemble.py`, `verify.py`, `assembly.json`, `verification.json`,
  `validation-results.json` and `final-document-freeze.json`. Original PLAN SHA256
  `d90b56c5f83661da7b6ff9cf1c0a3ce7b5c92a5aaf15a19e67fd9344955b4e08`.
  All1215original lines reconstruct exactly after reversing104relative Markdown target
  substitutions, preserving resolved paths/query/fragments. Replacement installed via patch
  moves with a second full source preimage; no shell edit of existing project docs or edit
  restriction bypass. New histories cover each original line once, not a lossy summary.
- Initial PRIMARY scope proof:203baselineproject paths→208, exactly4existing docs changed
  (PLAN, decision/session indexes, this ledger) plus5new histories. All199nonassigned paths
  were exact at that checkpoint; `verification-before-concurrent.json` preserves that proof.
  Final census then stopped on a new unrelated A05 validation-runner contract. Read-only
  inspection found concurrent tooling-only READY queue/backlog updates in TASKS and the
  efficiency backlog, not rebalance edits; no A05 writer was launched at that inspection.
  Preserved all three external documents untouched and recorded their identities in
  `concurrent-inputs.json`; original snapshots/failure logs were not rewritten. No authority
  to execute A05, change its gates/config or retry denied operations is inferred here.
- Investigated concurrent census:203baseline→209visible paths =4rebalance document edits+5new histories,
  plus2separately attributed existing A05 planning-document updates+1new external contract.
  At that read-only inspection197other baseline paths were exact, including AGENTS/source/
  tests/tools/media/earlier histories; all9accepted U17b identities unchanged. TASKS was NOT
  edited by this rebalance, not falsely claimed globally byte-identical after concurrent work.
  A second final-census attempt stopped on further TASKS drift. No retries of global checks,
  source reversion or repeated hash rebasing to chase the active A05 task. Final whole-tree
  freeze remains INCOMPLETE; earlier checkpoints retain their actual scope/time, not a new PASS.
- Final validation is deliberately OWNED-SCOPE: PLAN, its five histories, the two indexes and
  this ledger; inverse1215line reconstruction/109anchors/twelve decisions/eight unchanged
  decision bodies/question-parking pointers/size limits/old index text and ledger prefix/link
  targets. Other-task file contents are not read for final checks; any active-target fragment
  checks are explicitly deferred. Original snapshots and both census stops remain recorded.
  `owned-scope-verification.json` and `final-document-freeze.json` state these limitations.
- Earlier read-only retention/requirements/anchor/scope proof, `python3 -B tools/check_dashboard.py`
  (17required/131Markdown/local links+anchors/eightdiagnostic hashes),
  `python3 -B tools/check_diagnostics.py` (9required/packaging/oneSavedVariables) and
  `git diff --check` PASS before concurrent drift. After that, global check attempts stopped
  rather than checking files being actively changed. Failures and final owned-scope result
  stay separately attributed in validation-results/logs; this is not a final full-tree PASS.
  Documentation/structural success is not Lua/native/API or renewed performance acceptance.
- No Lua/native suite, source/test implementation, delegate, forced capture/scan/gear/reset,
  private SavedVariables access, dependency/game install, AGENTS/agent/config change, Git
  staging/commit/push/tag/release or deployment. U17b native smoothness/estimate accuracy,
  fullnativeINCOMPLETE87/149/all-rankUNVERIFIED and independent-executionNOTRUN remain open
  at their original scopes; passing maintenance checks does not change those gates.

### 2026-11-22 — approved root README cleanup and edit-approval safeguards

- User explicitly requested a human-readable root README, not project memory, and
  approved the five-part manifest and exact stable instruction wording before edits:
  README cleanup, NEW archive, AGENTS rule, local permission gates and this ledger entry.
  A05 was locally accepted with all seven pieces complete and no active writer/review/check
  job at the fresh ownership check. Its tooling, tests, module guide and acceptance record
  are outside this maintenance and remain untouched.
- [Original README](references/archive/README-2026-11-22.md) preserves all 184 original
  lines, including A05's Development addition, in a historical wrapper. Only relative
  Markdown targets are mechanically rebased; inverse comparison must recover the complete
  preimage byte-for-byte. Existing archive files are not overwritten. The new root README
  retains purpose, features, thirteen-profession coverage, installation/commands, honest
  limitations and contributor/module/validation-runner links. Task IDs, delivery history,
  per-task build markers, test results, acceptance records and agent recovery instructions
  are removed from the human-facing root, not deleted from historical evidence.
- AGENTS contains only the exact approved enduring README rule, not this maintenance's
  progress or results. All prior instruction text is retained. It requires an explicit
  README/documentation-maintenance request and approved scope/wording; ordinary implementation,
  review, acceptance, release bookkeeping and planning maintenance do not grant README edits.
- Project-local `.opencode/opencode.jsonc` adds root-only `edit`/`ask` rules for `README.md`,
  `./README.md` and this checkout's canonical absolute root path. An implementer-specific
  override follows its broad global edit allow; no reviewer exception is added. Existing
  AGENTS gates, verifier command asks, implementer child denial, prompts/models and global
  definitions are unchanged. Module READMEs are not newly approval-gated by these rules.
  Local configuration remains under the existing ignore policy, not a distributable sandbox.
- Use **Allow once** for deliberate approved maintenance. Saved broad Allow always approvals,
  later agent-specific overrides, another checkout's absolute paths or shell access can
  change/bypass practical prompting; stable instructions prohibit bypassing restrictions.
  These safeguards are not OS-level protection or a guarantee against every future writer.
- Evidence: ignored `artifacts/readme-maintenance-2026-11-22/` contains a fresh nonsecret
  actual-tree manifest, four exclusive preimages, `prepare.py`, `verify.py`, `verification.json`
  and validation logs/results. Scope proof checks exactly four existing target changes and
  one new archive, retention/link meanings, exact AGENTS insertion, JSONC preservation,
  documented ordered permission results and unchanged protected paths/HEAD/index/staged diff.
  Permission simulation is PRIMARY reference evidence, not live effective-agent/prompt proof.
  A read-only live-schema attempt encountered CLI truncation and public HTTP403; no retry,
  configuration/secret endpoint or real edit probe was used to manufacture approval evidence.
- No addon/test/tool/module-README/PLAN/TASKS/global-config changes, delegate, runtime/native
  check, install or Git mutation. Existing A05/U17b acceptance and pending native performance
  gates are not advanced. This explicitly approved README replacement changes its old A05
  delivery identity; prior immutable comparison packets remain historical and unmodified.
- PRIMARY validation PASS: 65 maintenance assertions; all 184 original lines reconstruct
  byte-exact after reversing 12 link-target changes; root README is now 75 lines. All 209
  other baseline paths are exact, including PLAN/TASKS, addon/tests/tools/module READMEs and
  local agent definitions; HEAD/raw index/staged diff unchanged. Simulated root edits ask
  for shared primary/implementer rules; architect/verifier/platform-reviewer/release-manager
  remain denied, and implementer child delegation remains denied. No live prompt was tested.
- Inspected read-only structural commands PASS: `python3 -B tools/check_dashboard.py`
  (17 required files, 134 Markdown documents, 826 local links/anchors, eight diagnostic hashes),
  `python3 -B tools/check_diagnostics.py` (9 required files/packaging) and `git diff --check`.
  These are documentation/structure checks only, not Lua execution, target-client API evidence
  or native performance acceptance. Exact output and scope limits remain in the local packet.

### 2026-12-11 — approved TASKS history eviction (7945 → 1388 lines)

- User requested TASKS.md cleanup and, after the living-plan interview, explicitly approved
  the 25-section eviction manifest as proposed, including exactly two approved stale-wording
  fixes (Inscription run-state/Resume/Blockers paragraphs and Deferred item 1 G01/GP01
  wording). No active implementation writer; TR06 piece 4 remains BLOCKED and the prepared
  bounded4S proposal awaits implementation approval (the user's Yes covered scoping only).
- Config inspected first: TASKS stood at 7,945 lines / 62,701 words / 641,615 bytes, above
  the 5,000-word warning. Only fully checked, unreferenced completed queues were eligible;
  the active TR06 contract, run state, open issues, deferred work, live gates and recovery
  pointers stay hot. No warning threshold or cooling rule was changed.
- 25 NEW archives and their exact source ranges are in the
  [2026-12-11 extraction map](tasks/README.md#2026-12-11-extraction-map). U17b was archived as
  `U17b-2026-12-11.md`; the existing `U17b.md` is the untouched 2026-11-22 pre-cleanup
  snapshot. Its native-feedback gate was consumed by the 2026-11-29 "sufficient for now"
  decision, and the Done-index row that claimed it "remains hot above" was corrected to point
  at the new archive. No existing archive was overwritten. The misleading
  `## Active implementation queue` wrapper was evicted with L01; the L01 stub keeps only its
  `###` heading.
- All 7,945 original lines survive byte-exactly across archives and stubs; only relative link
  targets were rebased (41 substitutions of `](docs/`, `](artifacts/`, `](PLAN.md` with a
  `../../../` prefix). Round-trip byte comparison PASS. Current TASKS: 1,388 lines / 10,655
  words / 115,397 bytes (−82.5% lines / −83.0% words / −82.0% bytes). The 5,000-word warning
  threshold is still exceeded because the active TR06 contract remains hot; reported honestly,
  not hidden. All 25 stubs keep original heading lines byte-identical, with explicit anchors
  copied into stubs and preserved byte-exactly in archives; `g01-feasibility-contract` stays
  hot and untouched. All 12 externally referenced anchors verified resolving (U22 startup
  docs → stub heading, PLAN → TR01 stub, guides → G01 anchor). TASKS also keeps a Done-index
  subsection for the 24 evicted queues and a maintenance recovery bullet naming the evidence
  directory and backup hash.
- Hot state retained: TR06 run state (PARTIAL — revision2; bounded4E2 invocation completed
  FAIL; 3/8 pieces done; piece 4 BLOCKED by 8 post-AUTO constructor-budget assertion
  failures; static accounting records 313 constructors — 212 row/cell + 101 tree-slot —
  which cannot carry the <=200 legacy bound unchanged; bounded4S prepared, not
  implementation/execution approved; no active writer/test/probe), the unchecked U22
  standalone-Lua SIGSEGV
  open issue (never marked resolved), the live BLOCKED gate, deferred work, command inventory
  and recovery pointers. Only the two approved wording fixes were applied; the Inscription
  status line (~1001) was deliberately left untouched as an observation. Pre-existing
  missing-space typos were not broadly reformatted.
- Evidence: ignored `artifacts/tasks-eviction-2026-12-11/` holds the pre-cleanup TASKS backup
  (SHA256 `b045064914835e4dc8c7b9f58ac8037af82445191ee1b0cecb5cb6ba660f4075`) and
  `extract.py`. The archive directory holds 64 files, exactly 25 with mtime 2026-12-11.
- Validation: `python3 -B tools/check_diagnostics.py` PASS (9 required files, exact packaging).
  `python3 -B tools/check_dashboard.py` FAILs with 845 findings, none caused by document
  content changes here: 5 diagnostic-baseline drifts entered with HEAD commit 57ded1c, which
  reformatted the diagnostic Lua without updating `docs/diagnostics/evidence.md` (last touched
  at the initial commit); 9 `self,` false positives sit in three untracked reference documents
  dated Dec 3–8; 729 broken links come from artifacts/ snapshots dated Dec 3–7 that the
  checker scans without exclusion. This maintenance adds 100 depth-induced failures inside
  today's ignored backup copy and 2 inherited `self,` false positives in the byte-preserved
  L02 archive (same Lua prose as backup TASKS lines 2380/2440). The current TASKS.md,
  docs/tasks/README.md and the other 24 new archives have zero findings. Observation for a
  future separately scoped pass: the checker's rglob does not exclude the ignored artifacts/
  tree.
- No Lua/native/source/test changes, no writer delegation, no staging/commit/push/tag. All
  changes remain uncommitted in the working tree alongside the existing TR06 work.
