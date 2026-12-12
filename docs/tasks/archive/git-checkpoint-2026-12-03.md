# Pre-tidy-up Git checkpoint — archived task contract and reports

> Archived 2026-12-11 from TASKS.md lines 2782–2885.
> Historical ACTIVE/BLOCKED/next-step labels and Git approvals are not executable.
> Current acceptance, open conditions and next work remain in TASKS.md.
> Wording is preserved; only relative Markdown link targets are mechanically rebased.
> The block's final line `<a id="current-status--2026-11-22"></a>` is preserved byte-exactly
> here; an equivalent anchor copy precedes the 2026-11-29 status stub in TASKS.md.

[Current task state](../../../TASKS.md) · [History index](../README.md)

<!-- BEGIN PRESERVED TASK BLOCK 1 -->
## Pre-tidy-up Git checkpoint — 2026-12-03

**CURRENT HANDOFF: pause addon/guide work; tidy-up scope awaits user direction.** This gate
supersedes older ACTIVE/next/approval labels below. User requests committing/pushing current
changes while remembering verification state, then tidying before continuing. No implementation,
native testing, autoformat, history relocation or instruction/README edit is authorized here.

**One-time Git authority:** stage the24explicit current source/docs/tooling paths below,
create one checkpoint commit on local `main`, push normally/fast-forward to `origin/main`
at `github.com/Arbixal/craftarmy`. Prior local HEAD/live remote both
387d2d1d062fca55685c8269d5527143dde271d1. No active hooks or workflow files found; no force,
tag, release, package, install, deploy, secret/runtime/capture/artifact publication or extra
source cleanup. Preserve the already-approved L01 AGENTS addition as-is; do not edit it.

Exact24-path publication manifest (all existing pending changes, no ignored outputs):
```
.luacheckrc
.luarc.json
.stylua.toml
AGENTS.md
CraftArmy/CraftArmy.toc
CraftArmy_Diagnostics/CraftArmy_Diagnostics.toc
CraftArmy_GuideProbe/Capture.lua
CraftArmy_GuideProbe/Commands.lua
CraftArmy_GuideProbe/Core.lua
CraftArmy_GuideProbe/CraftArmy_GuideProbe.toc
CraftArmy_GuideProbe/SelfTests.lua
PLAN.md
TASKS.md
docs/compatibility/interface-120107.md
docs/guides/g01-feasibility.md
docs/guides/g02-route-validation.md
docs/guides/g03-catalogue-evidence.md
docs/guides/guide-probe-validation.md
docs/guides/inscription-proposal.md
docs/references/lua-tooling.md
tests/guide_probe.lua
tests/interface_metadata.py
tools/check_dashboard.py
tools/check_guide_probe.py
```

### Verification recovery point — preserve these distinctions

- **GP01-C1/probe0.1.2-dev:** locally accepted after independent STATIC re-review closed the
  controller timing finding. Last exact-scope PRIMARY6/6 includes793/793pure fixtures. It adds
  manual29candidate/eight-page catalogue capture; not an exhaustive first-craft catalogue.
- **IF01:** all3TOCs120107 for user-reported12.1.7.71240; local acceptance5/5/PRIMARY6/6,
  independent STATIC PASS,98metadata cases/793probe/23diagnostic fixtures and19Lua parses.
  Those are earlier exact-scope results, NOT a fresh claim that the enlarged current tree or
  future Git baseline passes every frozen check. No runtime Lua was changed by IF01/L01.
- **L01:** configuration/instruction scope locally accepted, independent STATIC PASS and
  separate PRIMARY config/smoke/protection checks PASS. This is NOT clean-source acceptance.
  LuaLS remains absent/live diagnostics NOT RUN. New lint/format commands remain required.
- **Native scope:** prior focused probe evidence was on12.1.5.70961; cached orders succeeded
  with0.1.1-dev. No supplied native0.1.2-dev catalogue result or12.1.7compatibility acceptance.
  Manual update/installation and focused native scope remain separately gated; do not repeat
  accepted context/recipe/inventory/control tests by default. Bank/Warband/ordering/rewards/
  full catalogue/action/Auctionator feasibility limits remain open in the linked reports.
- Practical Budget stop follows useful trainer unlocks/available recipe bands, not mandatory
  price optimization. User confirms treatises reach cap; do not re-prove through crafting.
  Production guide remains unbuilt. Dashboard performance sufficient for now; standalone
  Lua-process SIGSEGV investigation remains DEFERRED/rootUNKNOWN. Old timing-stopped native
  suite stays INCOMPLETE, not a prerequisite to unrelated work. Independent executable checks
  remain NOT RUN following prior denials; no retry or reattribution through another role.

### Fresh checkpoint checks — PRIMARY, not a clean release

Inspected configs/scripts before execution. Five concrete command checks executed:
**1PASS/4FAIL,0incomplete/unrun** (existing findings/verification infrastructure, not waived).

- `luacheck --config .luacheckrc CraftArmy CraftArmy_Diagnostics CraftArmy_GuideProbe tests`
  —exit1,2351warnings/0errors/37files; matches recorded L01 inherited-warning totals.
- `stylua --check --config-path .stylua.toml CraftArmy CraftArmy_Diagnostics CraftArmy_GuideProbe tests`
  —exit1,37/37nonconforming maintained paths; matches L01 style baseline. Check-only, no rewrite.
- `python3 -B tools/check_diagnostics.py` —exit0, structural PASS, not live-client evidence.
- `python3 -B tools/check_dashboard.py` —exit1,164broken-link findings ALL in ignored L01
  writer-b/writer-c snapshot copies, no live-document finding reported. Future tidy-up may
  scope proper publication-document discovery; do not alter/delete immutable snapshots.
- `python3 -B tools/check_guide_probe.py` —exit1,4findings: C1-only TASKS boundary, original
  TASKS contract, untracked scope and protected-file identity no longer match after separately
  approved L01. The impending commit additionally changes HEAD/index/tracked/untracked state.
  **Do not silently overwrite historical baselines/hashes to obtain PASS.** Before future
  source work, prepare an explicitly approved baseline/checker transition preserving old
  contracts/native packets/evidence and distinguishing historical from current identities.

Supplemental read-only fingerprint PASS: all19runtime Lua aggregate remains
b85670ef2842f138bfc762397e4fa71f7cc7d8053e6af03a4bcaac2a38c7e068, identical to IF01 accepted
runtime. Both check-only tools left all24publication candidates unchanged. No addon Lua suite,
new native test or deferred runtime investigation repeated for this publication checkpoint.

Local ignored receipts: `artifacts/git-checkpoint-2026-12-03-zhvjfp0c/` — preflight24path hashes,
exact lint/style output/hash/exit, structural outputs and runtime hash. These logs are NOT
included in Git; published summary above is the durable verification handoff. Publication
result/commit/remote/status receipt will be written there after actual operations. This
document records checkpoint intent, not an invented successful push. On interrupted recovery,
inspect actual HEAD/remote and receipt before any retry; never replay consumed Git authority.

**Exact next action:** stage/check the explicit24paths, commit once with verification caveats
in its message, normal push and verify remote/tree. After successful push: STOP and await
user-selected tidy-up scope before further guide/native/source work. No cleanup is started
merely because lint/style or frozen-baseline checks fail.

<a id="current-status--2026-11-22"></a>
<!-- END PRESERVED TASK BLOCK 1 -->
