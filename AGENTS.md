# CraftArmy — agent instructions

## Project Context
- **Description:** World of Warcraft Retail Addon
- **Stack:** Lua 5.1, luaunit, luacheck, stylua

## Commands
- **Test Changed/Affected files:** `python3 -B tools/run_validation.py --profile affected --execute --actor implementer`
- **Full Test Suite:** `python3 -B tools/run_validation.py --profile full --execute --actor primary`
- **Extended Test:** `python3 -B tools/run_validation.py --profile extended` (requires explicit approval as it is a long running process)
- **Lint:** `luacheck ./` (must pass before finishing any task)
- **Stylecheck:** `stylua --check ./` (must pass before finishing any task)

## Conventions & Gotchas
- Use `living-plan` for requested design interviews and current-state planning maintenance.
- Use `.opencode/agents/architect.md` to design solutions
- Use `.opencode/agents/implementer.md` for settled implementation (one writer by default).
- Use `agent-handoff` across every agent boundary
- Before delegation, specify ownership, scope, dependencies, validation and report.
- A blocked piece blocks its dependents; only independent pieces may proceed.

## Boundaries
- **Ask first:** Do not change this file (`AGENTS.md`) or `README.md` without explicit instruction/request and approved scope/wording.
- **Ask first:** Report missing tools
- **Never:** Read or expose secrets
- **Never:** Launch a writer for blocked, unapproved or non-executable queue

## Reference Docs (Read Only When Relevant)
- `PLAN.md` - Current requirements, complete roadmap (including unstarted/deferred work), decisions and open product questions
- `TASKS.md` - Active assignments, dependencies, blockers, acceptance criteria and next action
- `docs/design.md` - Proposals (does not inherently authorize implementation)
- `docs/dashboard/README.md` - Dashboard module description, operational guidance, and supporting evidence
- `docs/diagnostics/README.md` - Diagnostics module description, operational guidance, and supporting evidence
- `docs/decisions/README.md` - Decision index
- `docs/sessions/README.md` - Session index
- `docs/tasks/README.md` - Task history
- `tools/README.md` - Documenation on how to structure new tests

## Lightweight planning and handoff policy

- Update current state in place at meaningful handoffs, blockers and completion. Preserve decisions and unresolved work, not session transcripts or checkpoint narratives. Completed file/work history belongs in Git; no mandatory archives or maintenance ledgers.
- Use `agent-handoff`'s concise dispatch/return format. Persist only consequential decisions, actionable findings and next steps, not copies of every agent report.
- Do not create source copies, before-images, candidate trees, persisted diffs, whole-tree snapshot inventories or evidence packets. Preserve unfamiliar work in place; ask if a Git checkpoint is necessary. Do not automatically commit or stash.
- Retain only latest validation results/timings and logs needed for unresolved failures. Do not accumulate completed-run evidence.
- Routine planning, status, handoff and validation-summary edits need no separate documentation task, approval cycle or independent review. Cosmetic documentation/bookkeeping issues do not block implementation.
- Keep substantive implementation/security reviews and meaningful tests. Reporting-only edits do not invalidate code review or require runtime reruns; materially incorrect requirements or unsafe operational instructions remain substantive.
- Current instructions govern future work; archived task-specific checkpoint/evidence procedures are history, not standing workflow requirements.
- Honor explicit exclusions from project PLAN/TASKS for personal/tooling maintenance. Existing instruction, secret, destructive-action and publication approval boundaries remain in force.
