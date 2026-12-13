# CraftArmy design overview

Current requirements and decisions live in [PLAN](../PLAN.md), active assignments in
[TASKS](../TASKS.md). This overview is not implementation authorization.

## Dashboard

Read own-character profession APIs only in a qualified context. Preserve coherent successful
observations through transient failures; unknown, confirmed absence, zero, stale and N/A are
different states. Offline/archived views use saved observations, not live alt reads.

`Data` defines exact identities/capabilities, `Knowledge` validates graphs/accounting,
`Collectors` captures, `Storage` owns schema/lifecycle, `ViewModel` prepares bounded read-mostly
views, and `Dashboard` paints reusable widgets. Commands coordinate explicit actions/jobs.
Schema2 shares immutable definitions without sharing personal allocations or imposing a
whole-account data cap. Source/action authority is separate from passive display reuse.

See [dashboard guide](dashboard/README.md), [schema](dashboard/schema.md) and
[runtime safeguards](references/validation-and-recovery.md).

## Guides — approved design, not yet implemented

Shared load-on-demand engine/UI plus one expansion content addon; Midnight Inscription first.
Dashboard-selected scope/current-player slash launch, Route and Shopping tabs, no duplicate
character picker or dedicated Knowledge tab. Four curated adaptive routes: Knowledge-ready,
practical Budget stop, Maximum skill and First-craft Knowledge.

Pure route/material math is separate from capture, UI, persistence and optional Auctionator.
Expand deterministic intermediate dependencies with ceiling batches, allocate usable stock
once, preserve exact quality/output units and separate expected quantities from contingency.
Random skill-ups/procs are not guaranteed savings. Prices choose validated alternatives,
not untested universal routes. Missing prices do not block a practical progression stop.

Manual Craft1/order/export features are independently feasibility-gated; no automatic buying,
crafting, claiming, fulfillment or Knowledge spending. Missing optional integration must leave
internal planning/copyable Shopping usable. Customer output cannot become an owned intermediate.

The detailed [approved interaction design](guides/inscription-proposal.md), research and
[remaining gaps](guides/g01-feasibility.md) supersede older proposal assumptions.

## Testing

One maintained dependency/risk runner, minimal deterministic units, representative integration,
mapped exhaustive extended checks and meaningful fault sensitivity. Production test-only
separation and runtime targets remain unfinished; see [testing handbook](testing.md).
