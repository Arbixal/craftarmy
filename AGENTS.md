# CraftArmy — agent instructions

## Scope and sources of truth

CraftArmy is a World of Warcraft Retail addon. Read `PLAN.md` and `TASKS.md` first;
load detailed design, evidence and history only as needed.

- `PLAN.md` records confirmed product requirements and decisions.
- `TASKS.md` is the current implementation contract and recovery point: active queue,
  run state, blockers, approvals, acceptance limits and exact next action.
- `docs/design.md` contains proposals; writing one does not authorize implementation.
- `docs/dashboard/README.md` and `docs/diagnostics/README.md` describe their modules,
  validation entrypoints, operational guidance and supporting evidence.
- Decision/session indexes: `docs/decisions/README.md`, `docs/sessions/README.md`.
- Task history: `docs/tasks/README.md`. Historical ACTIVE/BLOCKED/next labels never
  authorize execution or supersede current gates.
- Agent/skill improvement backlog: `docs/references/agent-skill-efficiency-review.md`.

## This file is stable instructions, not project memory

Do not append task progress, build identifiers, validation results/counts, approvals,
hashes, checkpoint state or session history here. Record execution state in `TASKS.md`,
confirmed requirements in `PLAN.md`, and detailed evidence in linked reports.

Changes to this file require an explicit instruction-maintenance request and approved
scope/wording. Ordinary task execution, review, acceptance or document rebalance does
not grant that permission. Resolve symlinks before an approved edit. Never use shell
writes or alternative tools to bypass edit restrictions. The project's OpenCode
configuration approval-gates AGENTS.md edits; child-agent restrictions still apply.

The [pre-cleanup snapshot](docs/references/archive/AGENTS-2026-11-22.md) preserves old
instructions/history as evidence only. It is not the source of current run state.

## Root README is human-facing documentation

Root README.md is human-facing project documentation, not project memory. Changes
require an explicit README/documentation-maintenance request and approved scope/wording.
Ordinary implementation, review, acceptance, release bookkeeping or planning maintenance
does not authorize README edits. Task status, per-task build markers, test results,
approvals, hashes and session history belong in TASKS/PLAN/linked reports. Never bypass
edit restrictions through shell commands or another tool.

## Development workflow — planning vs implementation

The primary thread owns user interaction, design choices, task preparation, review,
acceptance and coordination of focused native testing. Use `living-plan` for design
interviews and planning-document maintenance. Interviews run in the primary thread,
never a subagent.

Once design is settled and implementation is authorized, prepare a complete active
task and use the project `implementer` agent. Do not launch a writer for a BLOCKED,
unapproved or non-executable queue. Use `agent-handoff` across every agent boundary.

- Default to one synchronous implementation writer executing serial numbered pieces.
  Parallel agents require separate explicit opt-in; children must not launch children.
- Before delegation, specify ownership, scope, dependencies, validation and report.
  Do not rewrite assigned files or the active contract while the writer works.
- A blocked piece blocks its dependents; only independent pieces may proceed.
  Never make an implementer resolve an unapproved design fork.
- Update task-piece statuses and run state at every stop: done, blockers, remaining
  work, exact resume point and attributed validation results.
- The primary persists read-only review findings and gate status before advancing.
  Implementation, independent verification, primary acceptance and release are distinct.
- Passing tests or review never grants staging, commit, push, tag, merge, publication,
  deployment or installation approval. Require explicit operation/target scope.

### User-visible execution progress

- Before starting work, the primary publishes a numbered task list and total, with
  each item labelled planning, implementation, documentation, testing, review or
  acceptance. Keep the durable queue and user-visible progress consistent.
- Delegate bounded, meaningful checkpoints rather than the entire implementation
  in one uninterrupted call. At each checkpoint the implementer persists run state
  and returns; the primary reports progress in the main conversation before resuming
  the same implementer. Child-only TODOs or messages do not replace this update.
  Routine checkpoint resumes need no new user approval within the approved scope;
  existing design, dependency, review and operation gates still apply.
- Report completed/total tasks, current category/activity, blockers and next step.
  During testing also report checks passed/total, with failed, incomplete and unrun
  checks explicit. Announce any scope or denominator change; never silently rebase
  totals or count implementation completion as review or acceptance.
- Announce long, indivisible checks before starting them. Where the active contract
  permits, batch independent checks into checkpoint-sized groups without reducing
  coverage or changing required test semantics. Do not invent progress, percentages
  or successful results while a command or child is still running.

## Data, user-work and evidence safety

- Preserve unfamiliar changes, existing snapshots and user-supplied files. Do not
  reset, discard, overwrite or delete them without clear scoped authorization.
- Preserve known observations on transient API failures. Unknown is not zero,
  confirmed absence or N/A; N/A needs field-specific applicability evidence.
- Keep observed, historical/stale, unknown and estimated values distinguishable.
  Predictions never drive saved observations, sorting or attention/filter semantics.
- Optional metadata fills on ordinary own-character scans; missing metadata does not
  authorize forced scans, resets, profession/training changes, purchases or gear changes.
- Verify APIs against the target Retail client. Keep identifiers separate from
  localized labels; do not infer IDs, amounts or capabilities from similar names.
- Do not promise live offline-alt inspection or automatic purchasing/crafting.
- Do not read or expose secrets. Preserve comparison snapshots; do not edit immutable
  evidence packets or retry a denied external path through another tool or writer.
- Attribute writer, reviewer, primary and user-native results separately. Static checks
  and mocked/local timing are not client/API evidence or native performance acceptance.
- Never infer unreported procedures, broad acceptance, latency or estimate accuracy
  from focused feedback. Follow current gates; do not repeat already accepted checks
  or ask for extra dumps/screenshots/gear changes without a current justified scope.

## Validation

Inspect scripts before running approved commands. Use the current task/README commands
and acceptance requirements rather than historical delivery instructions.

### Lua lint and formatting

At each Lua-changing implementation checkpoint, check changed Lua files for lint and
formatting issues. Before final delivery, run from the project root:

```sh
luacheck --config .luacheckrc CraftArmy CraftArmy_Diagnostics CraftArmy_GuideProbe tests
stylua --check --config-path .stylua.toml CraftArmy CraftArmy_Diagnostics CraftArmy_GuideProbe tests
```

Inspect configurations first and use approved, installed tools. Report missing tools
and failed/unrun checks honestly. Distinguish existing findings from new issues; do
not suppress diagnostics or broadly reformat unrelated code to obtain PASS. These
checks supplement—not replace—the task’s required tests.

- Diagnostic structural check: `python3 tools/check_diagnostics.py`.
- Pure Lua fixture entrypoint: `lua5.1 tests/run.lua`, only if already available;
  the in-client alternative is `/cad selftest` when a focused native check is authorized.
- Structural success is not Lua execution or client evidence. Report denied,
  unavailable, failed or unrun checks honestly; never invent a successful result.
- Retain required full local correctness/stress coverage. Prefer focused user-run
  native normal-use/API/snapshot checks under current PLAN/TASKS/README gates.
- A timing-stopped native suite remains INCOMPLETE. Do not raise limits, reduce
  coverage, relabel it PASS or require cutoff completion as a blanket prerequisite.

## Planning-document maintenance

Use `living-plan`, not a competing cleanup process. Per-project word/byte warnings,
completed-history proportion and session retention live in `docs/rebalance-log.md`
Config. Warnings propose maintenance when the skill runs; they are not hard caps or
automatic relocation. Keep necessary active-contract content intact.

- Keep confirmed current requirements hot in PLAN; preserve cooled detail behind links.
  Questions and parked-thread histories are append-only. Propose and confirm relocations
  and thread promotions before moving material; a proposal is not a settled decision.
- Completed tasks follow **check → collapse → evict**, with a confirmed manifest and
  no active writer. Keep current status, active queue/run state, open issues and deferred
  work in TASKS. Lift every live condition out before archiving partially accepted history.
- Preserve history, link/anchor meaning and evidence attribution; verify retention.
  Operational lessons: `docs/references/validation-and-recovery.md`.
- Routine maintenance does not update this file. Only separately explicit, approved
  instruction/navigation maintenance may do so; keep progress and size values elsewhere.

## Assets and design guardrails

Follow confirmed product decisions in PLAN; unresolved technical choices belong in
question threads, not ad hoc implementation defaults. Preserve accepted behavior within
the active task's scope, without interpreting historical implementation constraints as
permanent limits on a newly approved design.

The packaged icon pack lives in `CraftArmy/Media/Icons/` with a manifest README. Preserve
the user-supplied originals under root `media/`. The dashboard title uses the main 64px
TGA at 22px; no TOC branding changes without a separate approved scope.
