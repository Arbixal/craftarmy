# Prior status and housekeeping — archived task contract and reports

> Archived 2026-11-22 from pre-cleanup TASKS.md lines 1–70, 5506–5619.
> Historical ACTIVE/BLOCKED/next-step labels and Git approvals are not executable.
> Current acceptance, open conditions and next work remain in TASKS.md.
> Original block wording is preserved; only relative Markdown targets are rebased.

[Current task state](../../../TASKS.md) · [History index](../README.md)

<!-- BEGIN PRESERVED TASK BLOCK 1 -->
# TASKS — CraftArmy

> Current implementation handoff and recovery point. Read with [PLAN](../../../PLAN.md).
> Historical contracts are linked below, not active instructions.
> Use `living-plan` for maintenance and `agent-handoff` before delegation.

<a id="current-status--2026-11-18"></a>
## Current status — 2026-11-20

- **Existing eight-profession dashboard SIGNED OFF.** User acceptance includes the
  focused storage/refresh, redraw, Skill/filter, gear, Moxie, Concentration, scrollbar,
  current-character, window/Cancel and normal/Shift tooltip refinements. No routine
  repeat checks, metadata scans, destructive lifecycle checks or full native timing chase.
  [Acceptance and limits](../../dashboard/completion-checklist.md).
- **Next priority: full dashboard before guides.** Add Herbalism, Mining, Skinning,
  Cooking and Fishing tracking. P01 thirteen-family foundation is now implemented/local-tested;
  P02 gathering numbers and all four P03 refinements now have focused native acceptance.
  Broader unreported checks are not inferred; no repeat profession checks needed.
  Existing snapshots and accepted controls/layout must remain intact.
  **User confirms Nov19: professions first; Concentration flicker fix afterward.**
  **P03 four-feature native acceptance complete.** Next follow-up is combined Concentration/
    current-player-dot refresh fix: R02 native flicker persisted on user-confirmed V01 build.
    R03 native continuity failed; screenshot led to empty-FontString API mismatch.
    R04 build r04.1 now user-confirmed FIXED; focused native dot/estimate continuity accepted.
  [Contract](../../dashboard/refresh-r02-contract.md).
- **Run state: P01 locally ACCEPTED; independent STATIC PASS + PRIMARY execution/comparison/freeze PASS.**
  Gathering IDs2912/2916/2917 observed; user confirms this character knows Herbalism/Mining.
  Secondary learning/capabilities and Fishing rod-only UI confirmed. [Audit](../../dashboard/profession-expansion.md).
  Independent execution remains NOT RUN after shell denial; new native acceptance pending.
- **N/A policy confirmed Nov19:** use `—`, no field-specific attention/filter match;
  unknown stays unknown. User has multiple Skinning characters for the focused capture pass.
- **P01 native gathering reports RECEIVED:** all3complete/stable/untruncated on70961,
 36paths; Moxie3264/3260/3265 and Knowledge3784/3778/3889 recorded separately, Finesse/
 Perception keys evidenced. [Native evidence](../../dashboard/gathering-native-evidence.md).
 User confirms all reported values match native UI. Error-free/responsive capture and
  broader row/N/A acceptance not inferred. No repeated dumps. P02 activation now approved.
- **Latest native feedback Nov19:** gathering dashboard values match; grey Knowledge bars
  reported and traced to unregistered gathering palette IDs. User confirms Cooking/Fishing
  have no Moxie. Screenshot evidences ITEM_MOD_DEFTNESS_SHORT110 on an older Skinning Tool,
  no enchant/ID0; no newer tool/another gathering report needed. Proposed follow-up is
  secondary Moxie N/A, gathering colours and D recognition; P03 now locally accepted.
  User now definitely confirms gathering permanent Tool enchants; gathering warning
  eligibility resolved for next task. Cooking/Fishing support is only tentative; keep
  those warnings pending. No purchases/applications needed or authorized. Proposed batch
  adds gathering missing-enchant warnings to the three fixes above; P03 locally accepted.
  User now confirms all4behaviors: dash/colours/D/gathering-only warnings. Focused native
  P03 acceptance complete, not secondary-enchant ineligibility or broader unreported checks.
- **Combined refresh investigation:** user adds current-player dot flickers too. PRIMARY
  read-only probe reproduces both dot/estimate hidden during retained build and restored on
  publish, for unchanged and invalidated context;30second repaint alone keeps both visible
  at callback return. Actual native trigger/frequency unknown; saved graph/token unchanged.
  Profession-first deferral satisfied; user now explicitly approves combined R02 fix.
  No source change at approval; one synchronous writer next. [Findings](../../dashboard/concentration-refresh-investigation.md).
- **Latest secondary Tool evidence Nov20:** user found existing Multicraft-enchanted Cooking
  Tool; Cooking permanent-enchant applicability confirmed, Cooking-only warning now locally accepted.
  Cooking fixed multi-stat mix, crafted Fishing Perception amounts vary by rarity/quality.
  Enchant stat must not be mistaken for base stat. Fishing enchant applicability still
  unknown/not tried. No buys/applications/dumps; stat presentation and Fishing remain unchanged.
- **Latest P01 writer validation:**16additive groups/219173assertions,512/512 legacy cases,
  all19 U07 workloads5/10/2/2,744K6,565K7,diagnostics23/23,both Python/whitespace PASS.
  These are writer-attributed local results, not independent or native acceptance. Final
  hashes/preservation proofs and earlier failure chronology are in the P01 report below.
- **Repository bootstrap delivered:** public [Arbixal/craftarmy](https://github.com/Arbixal/craftarmy),
  `main`, initial commit `5f98f5e`. That approval covers the initial snapshot only;
  no future commits, pushes, tags, releases or deployments are authorized by it.
- **Guides are not built.** Inscription remains the first complete guide after the
  dashboard expansion. Details is still Inscription-only; no broader guide scope inferred.

## Active implementation queue

<!-- END PRESERVED TASK BLOCK 1 -->

<!-- BEGIN PRESERVED TASK BLOCK 2 -->
## Open issues and acceptance gaps

- [x] **P02/P03 focused native acceptance:** gathering numbers and all four P03 features
  user-confirmed: secondary Moxie dash, gathering colours, Deftness D, gathering-only
  missing-enchant behavior. No repeat checks or broader unreported acceptance inferred.
- [ ] **Secondary enchant applicability:** Cooking/Fishing permanent support remains
  tentative/pending, warnings disabled rather than N/A. No purchases or gear changes needed.
  Fishing rod-only confirmed despite API28/29/30; accessories N/A, fishing hats use regular Head.
  Dormant gathering Moxie catalogue IDs alone do not authorize activation.
- [ ] **Remaining field semantics:** authoritative roster absence/automatic unlearning
  remains unsupported. Missing or transient nil data must not retire known snapshots.
  [Q03](../../questions/Q03.md) retains API/readiness evidence and unresolved semantics.
- [ ] **Broader native attribution/edge coverage:** Tool intrinsic stat is implemented,
  locally reviewed and fixture-tested; focused native R/M visibility is accepted, but
  contrasting enchant-stat attribution and every API/input/hover edge are not universally
  verified. Unreported procedures are not inferred; no repeat accepted checks requested.
- [ ] **Concentration estimate accuracy:** quantified offline accuracy remains unverified.
  Observed values and approximate display predictions must remain separate.
- [ ] **Review/evidence limitations:** independent executable/comparison proofs and measured
  client timing are not supplied by static review or synthetic clocks. Full native suite
  stays **INCOMPLETE87/149**; all-rank costs **UNVERIFIED**. Missing external derivative
  evidence remains missing; no retry/bypass of denied operations. None is relabelled PASS
  or treated as a blanket prerequisite to unrelated native work.

## Accepted behavior to preserve

- No fixed character/profession storage cap, resets, silent eviction or forced rescans to
  recover known values.46/100/200-character workloads are fixtures, not ceilings. Retain
  coherent observations on failed reads; estimates never affect sorting, attention or saves.
- Filter first, then current-character rows first with green name dot; apply sorting within
  current/other groups. Keep the scrollbar, wheel/range footer and reused visible rows.
- Gear24px icons/28px rows, accepted internal gaps/6px outer gutters, red older-gear borders,
  quality/enchant badges and natural-size Tool letters. Native/third-party equipped-item
  tooltip only on normal hover; CraftArmy details/provenance on Shift.
- Centered Moxie/no `!`, uniform green strictly above600; observed blue plus cyan estimated
  Concentration and approximate total. Skill-only non-max filter/marker refinements remain.
- Concise normal tooltips retain meaningful unknown/stale/archived/pending safety cues;
  full Shift diagnostics and assumptions remain. Do not reopen accepted visual checks.
- Preserve original `media/` assets and packaged icons/manifest; title icon is accepted.

## Deferred work and priorities

1. Extend dashboard coverage to all thirteen named professions before guides; existing
   crafting sign-off is not awaiting another checklist round.
2. Follow up with the [Concentration flicker fix](../../dashboard/concentration-refresh-investigation.md)
   after profession coverage, as explicitly ordered by user Nov19. No fix writer now.
3. **Inscription is the first complete guide.** Guide routes, shopping/inventory/material
   calculations and Auctionator integration are unbuilt; confirmed policies remain in PLAN.
4. Details redesign stays parked; preserve existing Inscription functionality. Complete
   Knowledge-gated recipe catalogue/actual learned-status mapping, computed bonuses and
   other-profession Details remain deferred/unverified, not delivered.
5. Older expansions and Archaeology were not added by the full-dashboard decision.
   Cross-account sync, general route optimization and weekly tracking remain parked;
   follow PLAN's individual [parking-lot](../../parking-lot/P01.md) thread pointers.
6. New defects need new scoped tasks; completed U06–U15/M01/R01 contracts are history only.

## Validation and handoff rules

- Retain full local correctness/stress suites. Inspect scripts before execution; use
  installed Lua5.1 only: `lua5.1 tests/dashboard.lua`, `lua5.1 tests/run.lua`,
  `python3 tools/check_dashboard.py`, `python3 tools/check_diagnostics.py`.
- Documentation/structural success is not Lua execution, live API behavior or timing.
  Never raise safety limits, reduce coverage or relabel INCOMPLETE as PASS.
- Use focused new-profession user-run native checks, not repeated accepted crafting checks.
- One synchronous writer after a settled authorized serial contract; specify files,
  dependencies/tests and required report. Persist run state at every stop, then review.
- Implementation, independent review, acceptance and release are distinct gates. No reset,
  game/dependency installation, private-data access or new Git/release authorization.
- References: [validation/recovery](../../references/validation-and-recovery.md),
  [current schema](../../dashboard/schema.md), [dashboard guide](../../dashboard/README.md).

## Done / historical queue index

Historical results are not universal native acceptance. Read the current status and newest
PLAN/thread evidence first. Compatibility anchors below retain old task/section navigation.
Dates are2026; run dates do not imply that all acceptance evidence was available that day.

| Queue | Completed work | Run date | Preserved contract/report |
| --- | --- | --- | --- |
| <a id="u15--native-only-gear-hovers-and-concise-normal-tooltips"></a><a id="goal"></a><a id="why-pointer"></a><a id="-u15-run-state"></a><a id="design--serial-numbered-pieces"></a><a id="files"></a><a id="tests--exact-old-byte-preservation"></a><a id="out-of-scope"></a><a id="report-back--u15"></a>U15 | Native normal gear hovers / concise normal tooltips / Shift diagnostics | Nov18 | [U15](U15.md) |
| <a id="completed-u14-record--non-executable-history"></a><a id="u14--uniform-moxie-brightness-and-efficient-endpoint-clear-scrolling"></a><a id="goal-1"></a><a id="why-pointer-1"></a><a id="-u14-run-state"></a><a id="design--serial-numbered-pieces-1"></a><a id="files-1"></a><a id="tests--old-byte-preservation"></a><a id="out-of-scope-1"></a><a id="report-back--u14"></a>U14 | Moxie brightness / coalesced scrolling / thumb bounds | Nov18 | [U14](U14.md) |
| <a id="completed-u13-record--non-executable-history"></a><a id="u13--dashboard-attention-estimates-scrollbar-and-current-character"></a><a id="goal-2"></a><a id="why-pointer-2"></a><a id="-u13-run-state"></a><a id="design--serial-numbered-pieces-2"></a><a id="files-2"></a><a id="tests--permitted-old-assertion-adaptations"></a><a id="out-of-scope-2"></a><a id="report-back--u13"></a>U13 | Moxie / estimated Concentration / scrollbar / current-character grouping | Nov18 | [U13](U13.md) |
| <a id="completed-u12-record--non-executable-history"></a><a id="u12--unclipped-tool-letter-and-outer-gear-padding"></a><a id="goal-3"></a><a id="why-pointer-3"></a><a id="-u12-run-state"></a><a id="design--serial-numbered-pieces-3"></a><a id="files-3"></a><a id="tests--preservation"></a><a id="out-of-scope-3"></a><a id="report-back--u12"></a>U12 | Unclipped Tool letter / outer Gear gutters | Nov18 | [U12](U12.md) |
| <a id="completed-u11-record--non-executable-history"></a><a id="u11--decorated-item-link-metadata-fix-and-compact-gear-spacing"></a><a id="goal-4"></a><a id="why-pointer-4"></a><a id="-u11-run-state"></a><a id="design--numbered-pieces"></a><a id="files-4"></a><a id="tests--exact-old-byte-preservation-1"></a><a id="out-of-scope-4"></a><a id="report-back--u11"></a>U11 | Decorated-link metadata parser / compact gear spacing | Nov17 | [U11](U11.md) |
| <a id="completed-u10-record--non-executable-history"></a><a id="u10--combined-gear-icon-redesign"></a><a id="goal-5"></a><a id="why-pointer-5"></a><a id="-u10-run-state"></a><a id="design--numbered-pieces-1"></a><a id="files-5"></a><a id="tests--authorized-expectation-adaptations"></a><a id="out-of-scope-5"></a><a id="report-back--u10"></a>U10 | Combined gear icons / rarity-quality-enchant / intrinsic Tool metadata | Nov17 | [U10](U10.md) |
| <a id="completed-u09-record--non-executable-history"></a><a id="u09--concentration-bar-and-tooltip-only-estimates"></a><a id="goal-6"></a><a id="why-pointer-6"></a><a id="-u09-run-state"></a><a id="design--numbered-pieces-2"></a><a id="files-6"></a><a id="tests"></a><a id="out-of-scope-6"></a><a id="report-back--u09"></a>U09 | Concentration bar / initial tooltip-only estimates, superseded by U13 | Nov17 | [U09](U09.md) |
| <a id="completed-u08-record--non-executable-history"></a><a id="u08--dashboard-title-bar-icon"></a><a id="goal-7"></a><a id="why-pointer-7"></a><a id="-u08-run-state"></a><a id="design--serial-numbered-pieces-4"></a><a id="files--tests"></a><a id="out-of-scope-7"></a><a id="report-back--u08"></a>U08 | Title icon | Nov17 | [U08](U08.md) |
| <a id="completed-m01-record--non-executable-history"></a><a id="m01--import-user-supplied-icon-pack"></a><a id="goal-8"></a><a id="why-pointer-8"></a><a id="-m01-run-state"></a><a id="design--serial-numbered-pieces-5"></a><a id="files--exact-source-manifest"></a><a id="tests--acceptance"></a><a id="out-of-scope-8"></a><a id="report-back--m01"></a>M01 | Preserved original / packaged icon assets and manifest | Nov17 | [M01](M01.md) |
| <a id="completed-u07-record--non-executable-history"></a><a id="u07--skill-only-attentionfilter-refinement"></a><a id="goal-9"></a><a id="why-pointer-9"></a><a id="-u07-run-state"></a><a id="design--serial-numbered-pieces-6"></a><a id="files--compatibility-scope"></a><a id="tests-1"></a><a id="out-of-scope-9"></a><a id="report-back--u07"></a>U07 | Skill-only attention/filter / marker refinement | Nov17 | [U07](U07.md) |
| <a id="completed-u06-record--non-executable-history"></a><a id="u06--skill-column-progress-bar"></a><a id="goal-10"></a><a id="why-pointer-10"></a><a id="-u06-run-state"></a><a id="design--serial-numbered-pieces-7"></a><a id="files--ownership"></a><a id="tests-2"></a><a id="out-of-scope-10"></a><a id="report-back--u06"></a>U06 | Skill progress bar | Nov17 | [U06](U06.md) |
| <a id="completed-r01-record--non-executable-history"></a><a id="r01--retain-completed-dashboard-during-incremental-redraw"></a><a id="goal-11"></a><a id="why-pointer-11"></a><a id="-run-state"></a><a id="design--serial-numbered-pieces-8"></a><a id="files--ownership-1"></a><a id="tests--acceptance-1"></a><a id="out-of-scope-11"></a><a id="report-back-implementer-updates-primary-persists-review-before-acceptance"></a>R01 | Completed dashboard retained during redraw / focused visibility accepted | Nov17 | [R01](R01.md) |
| <a id="next-active-task--s01-shared-definitions-and-independently-bounded-saved-records"></a>S01 | Storage / focused refresh and older-snapshot retention accepted; redraw resolved by R01 | Nov16–17 | [S01](S01.md) |
| <a id="next-active-task--u05-dashboard-colors-dropdowns-header-sorting-and-flat-window"></a>U05 | Dashboard UI / subsequent refinements and milestone accepted | Nov16 | [U05](U05.md) |
| <a id="next-active-task--k09-numeric-knowledge-for-the-other-seven-crafting-professions"></a>K09 | Eight-profession numeric Knowledge / focused native values accepted | Nov16 | [K09](K09.md) |
| <a id="next-active-task--k08-frame-stepped-read-only-crafting-knowledge-evidence"></a>K08 | Read-only Knowledge capture / focused profession reports | Nov15–16 | [K08](K08.md) |
| <a id="next-active-task--e05-explicit-empty-enchant-field-means-observed-absence"></a>E05 | Explicit-empty enchant correction | Nov10–15 | [E05](E05.md) |
| <a id="next-active-task--e04-supplied-enchant-categories--engineering-resourcefulness"></a>E04 | Supplied enchant categories / Engineering Resourcefulness | Nov10 | [E04](E04.md) |
| <a id="next-active-task--e03-remaining-six-crafting-identities-and-moxie-activation"></a>E03 | Remaining six crafting identities / Moxie | Nov10 | [E03](E03.md) |
| <a id="next-active-task--e02-enchanting-moxie-and-supplied-currency-catalogue"></a>E02 | Moxie catalogue / Enchanting mapping | Nov10 | [E02](E02.md) |
| <a id="next-active-task--e01-enchanting-identity-and-guarded-dashboard-scans"></a>E01 | Enchanting dashboard slice | Nov10 | [E01](E01.md) |
| <a id="next-active-task--t02-snapshot-dashboard-mvp"></a>T02 | Dashboard MVP/corrections; later milestone signed off, evidence limits retained | Nov5–10 | [T02 with R/K/U/V passes](T02.md) |
| <a id="previous-task--t01-read-only-retail-api-diagnostic"></a>T01 | Diagnostic harness/R1; broader feasibility partial | Nov5 | [T01](T01.md) |

## Maintenance recovery

- User approved the 2026-11-18 cleanup manifest. All twelve queue bodies survive verbatim
  except mechanical relative-link rebasing. Historical failures, denials and partial native
  evidence remain history, not renewed execution or test instructions.
- [Pre-cleanup status/housekeeping snapshot](dashboard-status-2026-11-18.md)
  retains old status text, including superseded pending sign-off/checklist instructions.
- [Archive extraction maps](../README.md) and [maintenance log](../../rebalance-log.md)
  record ranges, backup/checksum, content retention and unchanged-source validation.
- Keep **check → collapse → evict**, confirmed manifests and no active writer. Current
  status/run state, executable queue, open issues and deferred work always stay here.
<!-- END PRESERVED TASK BLOCK 2 -->

