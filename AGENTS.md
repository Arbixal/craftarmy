# CraftArmy — agent instructions

## Project Context
- **Description:** World of Warcraft Retail Addon
- **Stack:** Lua 5.1, luaunit, luacheck, stylua

## Commands
- **Test Changed/Affected files:** `python3 -B tools/run_validation.py --profile affected --execute`
- **Full Test Suite:** `python3 -B tools/run_validation.py --profile full --execute`
- **Extended Test:** `python3 -B tools/run_validation.py --profile extended` (requires explicit approval as it is a long running process)
- **Lint:** `luacheck ./` (must pass before finishing any task)
- **Stylecheck:** `stylua --check ./` (must pass before finishing any task)

## Conventions & Gotchas
- Use `living-plan` for design
interviews and planning-document maintenance
- Use `.opencode/agents/architect.md` to design solutions
- Use `.opencode/agents/implementer.md` to implement existing designs (single syncronous agent)
- Use `agent-handoff` across every agent boundary
- Before delegation, specify ownership, scope, dependencies, validation and report.
- A blocked piece blocks its dependents; only independent pieces may proceed.

## Boundaries
- **Ask first:** Do not change this file (`AGENTS.md`) or `README.md` without explicit instruction/request and approved scope/wording.
- **Ask first:** Report missing tools
- **Never:** Read or expose secrets
- **Never:** Launch a writer for blocked, unapproved or non-executable queue

## Reference Docs (Read Only When Relevant)
- `PLAN.md` - Confirmed product requirements and decisions
- `TASKS.md` - Current implementation contract, recovery point, and queue (including exact next action)
- `docs/design.md` - Proposals (does not inherently authorize implementation)
- `docs/dashboard/README.md` - Dashboard module description, operational guidance, and supporting evidence
- `docs/diagnostics/README.md` - Diagnostics module description, operational guidance, and supporting evidence
- `docs/decisions/README.md` - Decision index
- `docs/sessions/README.md` - Session index
- `docs/tasks/README.md` - Task history
- `tools/README.md` - Documenation on how to structure new tests

## Planning-document maintenance

Use `living-plan`, not a competing cleanup process. Per-project word/byte warnings, completed-history proportion and session retention live in `docs/rebalance-log.md` Config. Warnings propose maintenance when the skill runs; they are not hard caps or automatic relocation. Keep necessary active-contract content intact.

- Keep confirmed current requirements hot in PLAN; preserve cooled detail behind links. Questions and parked-thread histories are append-only. Propose and confirm relocations and thread promotions before moving material; a proposal is not a settled decision.
- Completed tasks follow **check → collapse → evict**, with a confirmed manifest and no active writer. Keep current status, active queue/run state, open issues and deferred work in TASKS. Lift every live condition out before archiving partially accepted history.
