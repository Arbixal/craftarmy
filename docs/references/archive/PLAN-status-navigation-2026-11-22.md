# Prior PLAN header and navigation

> Preserved 2026-11-22 from pre-rebalance PLAN.md lines 1–13, 1068–1215.
> Historical approvals, pending statuses, blockers and next steps are not executable.
> Original wording is retained; only relative Markdown link targets are rebased.
> Current requirements remain in [PLAN](../../../PLAN.md); live gates remain in [TASKS](../../../TASKS.md).

<!-- BEGIN PRESERVED PLAN BLOCK 1 -->
# CraftArmy — living plan

> Authoritative record of confirmed decisions, not assumed approvals. Read with
> [TASKS](../../../TASKS.md) at the start of work. Current requirements stay here; preserved
> histories live behind links. Proposals in [docs/design.md](../../design.md) do not
> authorize implementation. Use `living-plan` for interviews and document maintenance.

## Overview

CraftArmy is a World of Warcraft Retail addon for managing crafting alts from one
summary screen, with a separate profession-leveling guide module that prioritizes
knowledge progression and generates shopping lists exportable to Auctionator.

<!-- END PRESERVED PLAN BLOCK 1 -->

<!-- BEGIN PRESERVED PLAN BLOCK 2 -->
## Open questions

- **Q03 — Target-client API feasibility** → [thread](../../questions/Q03.md)
- **Q04 — Auctionator capabilities and export safeguards** → [thread](../../questions/Q04.md)
- **Q06 — Implementation tooling and handoff preparation (product architecture settled)** → [thread](../../questions/Q06.md)

## Parking lot

- **P01 — Cross-account or cross-computer synchronization** → [thread](../../parking-lot/P01.md)
- **P02 — General-purpose optimal-route solver** → [thread](../../parking-lot/P02.md)
- **P03 — Full weekly knowledge checklist/reset tracker** → [thread](../../parking-lot/P03.md)

## Session log

Sessions **1–9 archived** → [session index](../../sessions/README.md). All nine older
logs moved under the approved one-time exception; future policy still retains the latest
three inline. Current status is above/in TASKS; next session number is 10.

<!-- LEGACY PLAN NAVIGATION -->

Legacy section anchors below lead to preserved histories, not active instructions.

<a id="u05--dashboard-colors-controls-and-flat-window-2026-11-16"></a>
<a id="u01--concise-tooltips-with-opt-in-diagnostics-approved-2026-11-07"></a>
<a id="u02--named-branch-only-tree-hovers-fewer-default-tooltips-2026-11-08"></a>
<a id="knowledge-benefits-and-recipe-unlocks--product-direction-accepted-2026-11-09"></a>
<a id="u04--wider-flat-knowledge-bars-and-hierarchical-hovers-2026-11-09"></a>
[D07 historical sections](../../decisions/D07-history.md).

<a id="session-1--2026-11-05"></a>
[Session 1 historical sections](../../sessions/session-01.md).

<a id="session-2--2026-11-05--design-grill-complete-four-rounds"></a>
<a id="round-2-recorded"></a>
<a id="round-3-recorded"></a>
<a id="read-only-research-returned"></a>
<a id="round-4-recorded--product-design-pass-complete"></a>
[Session 2 historical sections](../../sessions/session-02.md).

<a id="session-3--2026-11-05--api-feasibility-task-preparation"></a>
[Session 3 historical sections](../../sessions/session-03.md).

<a id="session-4--2026-11-05--t01-implementation-authorized"></a>
<a id="t01-delivery-and-review"></a>
<a id="first-user-run-client-evidence"></a>
[Session 4 historical sections](../../sessions/session-04.md).

<a id="session-5--2026-11-05--t01-capture-correction-approved"></a>
<a id="r1-delivery-and-review"></a>
<a id="r1-user-validation-received"></a>
<a id="targeted-moxieenchant-clarification"></a>
<a id="positive-enchant-observation"></a>
<a id="numeric-enchant-mapping-confirmed"></a>
[Session 5 historical sections](../../sessions/session-05.md).

<a id="session-6--2026-11-05--dashboard-mvp-contract-preparation"></a>
[Session 6 historical sections](../../sessions/session-06.md).

<a id="session-7--2026-11-05--t02-implementation-authorized"></a>
<a id="t02-initial-delivery-and-correctness-review"></a>
<a id="t02-corrections-reviewed-controlled-client-testing-next"></a>
<a id="single-letter-stat-refinement-delivered"></a>
<a id="first-user-run-t02-fixture-result"></a>
<a id="numeric-rejection-cause-reproduced-in-client"></a>
<a id="native-aware-numeric-correction-delivered"></a>
<a id="r4-user-fixtures-pass-live-dashboard-comparison-next"></a>
<a id="first-live-inscription-row-observed"></a>
<a id="inscription-native-ui-comparison-confirmed--2026-11-06"></a>
<a id="tool-item-text-corroborated--2026-11-06"></a>
<a id="craftarmy-tool-tooltip-confirmed--2026-11-06"></a>
<a id="reload-snapshot-retention-confirmed--2026-11-06"></a>
<a id="two-character-rows-retained--2026-11-06"></a>
[Session 7 historical sections](../../sessions/session-07.md).

<a id="session-8--2026-11-06--compact-ui-polish-approved"></a>
<a id="r5-compact-polish-delivered-and-statically-reviewed"></a>
<a id="r5-user-fixtures-pass"></a>
<a id="r5-native-screenshots-validate-two-row-presentation"></a>
<a id="r5-native-filter-sizing-confirmed"></a>
[Session 8 historical sections](../../sessions/session-08.md).

<a id="session-9--2026-11-06--further-table-iteration-requested"></a>
<a id="table-iteration-display-choices-settled"></a>
<a id="r6-table-revision-delivered-and-reviewed"></a>
<a id="r6-user-fixture-failure-test-identity-setup"></a>
<a id="r6a-fixture-correction-reviewed"></a>
<a id="r6a-user-fixture-gate-clears"></a>
<a id="revised-native-table-and-dropdown-observed"></a>
<a id="table-pass-accepted-inscription-knowledge-investigation-resumed"></a>
<a id="inscription-first-root-evidence-unlock-and-spend-entries-distinguished"></a>
<a id="blueprints-native030-confirmed"></a>
<a id="inscription-costcurrency-sample-received"></a>
<a id="read-only-full-tree-knowledgecheck-approved"></a>
<a id="k1-evidence-command-delivered-and-static-reviewed"></a>
<a id="k1-user-fixtures-pass"></a>
<a id="full-inscription-evidence-capture-received"></a>
<a id="k2-guarded-inscription-bars-authorized"></a>
<a id="k2-correction-delivered-and-static-reviewed"></a>
<a id="k2-assertions-pass-client-selftest-responsiveness-correction"></a>
<a id="k3-responsive-test-runner-deliveredstatic-pass"></a>
<a id="k3-native-diagnostic-stop-isolates-case42"></a>
<a id="k3a-r5-checkpoints-static-reviewed"></a>
<a id="k3a-reaches62-cases-maximum-report-unit-needs-deeper-slicing"></a>
<a id="resumable-read-only-report-refactor-approved"></a>
<a id="k3b-resumable-report-jobs-deliveredstatic-reviewed"></a>
<a id="k3b-client-progresses66123-grouped-command-fixture-refinement"></a>
<a id="k3c-command-fixture-checkpoint-refinement-static-reviewed"></a>
<a id="k3c-client-reaches79123-case80-setup-checkpoint-correction"></a>
<a id="k3d-case80-setup-correction-static-reviewed"></a>
<a id="latest-client-stop64123-protected-command-fixture-refinement"></a>
<a id="k3e-protected-command-scopes-static-reviewed"></a>
<a id="client-reaches81123-scanreload-fixture-grouping-correction"></a>
<a id="k3f-scanreload-fixtures-static-reviewed"></a>
<a id="k3f-isolates-final-synchronous-scan-broader-scope-decision-pending"></a>
<a id="broader-scan-performance-investigationfix-approved-measure-first"></a>
<a id="k4-stage-measurement-deliveredstatic-reviewed"></a>
<a id="local-lua51-now-available-complete-fixture-execution-pass"></a>
<a id="native-measurement-run-stopsbeforescan-atcase51"></a>
<a id="k4a-guarded-report-groups-reviewed-and-locally-executed"></a>
<a id="native-stages-measured-core-allocationowned-merge-correction-settled"></a>
<a id="k5-core-correction-deliveredreviewed-native-performance-pending"></a>
<a id="k5-native-improves30-residualprotected-call-optimization-settled"></a>
<a id="k6-protected-numeric-walks-deliveredreviewed"></a>
<a id="k6-native-advances86149-conservative-overbudget-rejection-next"></a>
<a id="k7-conservative-rejection-deliveredreviewed"></a>
<a id="approved-validation-policy-local-stress-suites--focused-wow-checks--2026-11-07"></a>
<a id="v01-first-focused-observation--2026-11-07"></a>
[Session 9 historical sections](../../sessions/session-09.md).

## Relocated / detailed material

- Detailed design and roadmap → [docs/design.md](../../design.md)
- Decision histories → [docs/decisions/README.md](../../decisions/README.md)
- Questions → [docs/questions/](../../questions)
- Parking lot → [docs/parking-lot/](../../parking-lot)
- Session histories → [docs/sessions/README.md](../../sessions/README.md)
- Task histories → [docs/tasks/README.md](../../tasks/README.md)
- Validation/recovery lessons → [reference](../validation-and-recovery.md)
- Maintenance configuration, backups and integrity evidence → [ledger](../../rebalance-log.md)

Retain full local correctness/stress suites and focused user-run normal-use/API/snapshot
checks. An INCOMPLETE full-client run is not PASS or a blanket prerequisite to further
native work; no raised limits, reduced coverage or repeated timing chase. Implementation,
review, acceptance and release are distinct. No installation/private data/Git/publication
authorization follows from these documents or passing checks.

Default maintenance threshold: **15,000 words**; keep the latest **three sessions** inline.
No automatic cooling rule or new product decision was introduced by this rebalance.
<!-- END PRESERVED PLAN BLOCK 2 -->

