# Agent and skill efficiency — separate tooling notes

Personal/tooling maintenance is intentionally outside the addon PLAN/TASKS roadmap.
This record preserves unresolved proposals, not an active implementation queue or permission
to change global skills, agents, models or approvals.

## Completed directions

Original review numbering remains recognizable:

1. Lightweight current-state planning/stable agent instructions.
2. CraftArmy-specific verifier permissions with no denial bypass.
3. Clear primary/architect/implementer ownership and inherited implementer model.
4. Concise structured handoffs; new children start fresh, resumed sessions retain context.
5. One dependency-aware validation runner with latest profile results/timings.
6. Progressive skill loading, separate host templates.
7. Task-scoped delegation routing, one writer by default; no automatic extra agents.

Current instructions/installed skills govern future work, not old exact templates, hash
freezes, snapshot manifests or preservation ledgers. Routine reporting needs no review loop.
An automated handoff-packet completeness validator was considered and remains deferred;
do not revive packet bureaucracy as a requirement.

## Unresolved follow-ups

- Align Blizzard API retry instructions/helper behavior; consider batching requests using an
  in-memory token instead of repeated authentication. Credential/secret boundaries unchanged.
- Consider prompt-only `/handoff-check` and `/review-ready`, without automatic shell blocks
  executing outside tool approvals.
- Model-cost tuning is only a possible later evaluation using evidence, not permission for
  automatic model downgrades.

Each actual tooling change still needs its appropriate scope/approval. These proposals do
not authorize agent configuration, installation, network access, live checks or Git mutation.
