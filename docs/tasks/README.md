# Task history and recovery index

[Current TASKS](../../TASKS.md) is the hot recovery point; [PLAN](../../PLAN.md) records
decisions. Open either first. These archives preserve historical contracts and reports,
not permission to resume superseded instructions.

## 2026-12-11 extraction map

User approved the twenty-five-section eviction manifest before mutation. Pre-cleanup TASKS
contained 7,945 lines / 62,701 words / 641,615 bytes. Every evicted section had all pieces
checked and no open item referencing it; the active TR06 contract, the Inscription planning
queue, run state, open issues and deferred work stayed hot. Current TASKS is 1,388 lines /
10,655 words / 115,397 bytes; the remaining bulk is the active TR06 contract, so the
5,000-word warning threshold is still exceeded and is reported, not hidden.

All twenty-five destinations were new; no existing archive was overwritten. U17b was archived
as `U17b-2026-12-11.md`; the 2026-11-22 pre-cleanup snapshot `U17b.md` is untouched. Wording
is preserved byte-exactly except 41 repo-root-relative Markdown link targets mechanically
rebased with a `../../../` prefix; a round-trip un-rebased comparison against the backup
passed. Only two approved stale-wording fixes were applied to the hot layer (the Inscription
run-state/Resume/Blockers wording and Deferred item 1, both superseded by G01/GP01
acceptance); the live BLOCKED gate remains. Anchor-preserving stubs keep every externally
referenced heading/anchor resolving, including the TR06 frozen-evidence tail note.

| Archive | Original TASKS lines | Run dates | Scope / retained limits |
| --- | --- | --- | --- |
| [TR05](archive/TR05.md) | 955–1223 | Dec5 | Extended-only runner support and explicit batch approval; 5/5 PASS, 95 checks (73 normal + 22 approved extended) |
| [TR04](archive/TR04.md) | 1224–1467 | Dec4–5 | Recovery admission extraction and unit coverage; 5/5 PASS |
| [TR03](archive/TR03.md) | 1468–1705 | Dec4 | Test categorisation and current validation gates; 5/5 PASS, full-10 STATIC review |
| [TR02](archive/TR02.md) | 1706–1916 | Dec4 | Cooking/Fishing test migration pilot; 5/5 pilot PASS; replacement SLOWER, no speedup/native acceptance |
| [TR01](archive/TR01.md) | 1917–2137 | Dec3–4 | Testing foundation; 5/5 COMPLETE, local checkpoint acceptance, not final redesign acceptance |
| [L02](archive/L02.md) | 2138–2781 | Dec3 | Lua lint and formatting cleanup; COMPLETE 5/5, PRIMARY local acceptance |
| [Git checkpoint](archive/git-checkpoint-2026-12-03.md) | 2782–2885 | Nov22–Dec3 | Pre-tidy-up checkpoint commits; prior approvals consumed, not replayable |
| [Status snapshot](archive/status-2026-11-29.md) | 2886–2996 | Nov23–Dec3 | 2026-11-29 status/open/deferred snapshot; stale next steps are historical |
| [G01](archive/G01.md) | 3056–3227 | Nov29 | Guide feasibility evidence and next-probe specification; research/report acceptance only, not an executable source queue |
| [L01](archive/L01.md) | 3228–3336 | Dec3 | WoW Lua 5.1 lint/formatting configuration; LOCALLY ACCEPTED, 4/4 top-level tasks |
| [GP01](archive/GP01.md) | 3337–3889 | Nov29–30 | Development-only read-only Guide Probe; LOCALLY ACCEPTED under GP01-A1 5/5 |
| [GP01-A1](archive/GP01-A1.md) | 3890–4190 | Nov30 | Publication trust boundary and correction contract; 6/6 required local groups PASS |
| [GP01-I1](archive/GP01-I1.md) | 4191–4331 | Nov30 | Read-only order-budget investigation; 3/3 COMPLETE read-only, no implementation |
| [GP01-B1](archive/GP01-B1.md) | 4332–4888 | Nov30 | Bounded batching and failure-counter correction; LOCALLY ACCEPTED 5/5, B1-R1 closed |
| [G02](archive/G02.md) | 4889–4966 | Nov30 | Midnight Inscription route validation; 4/4 accepted at partial-evidence scope |
| [G03](archive/G03.md) | 4967–5028 | Nov30 | Catalogue/recipe evidence and clarified Budget-stop policy; 4/4 source-only scope |
| [GP01-C1](archive/GP01-C1.md) | 5029–5566 | Nov30–Dec2 | Candidate-page probe extension; LOCALLY ACCEPTED 5/5 2026-12-02 |
| [IF01](archive/IF01.md) | 5567–5937 | Dec2–3 | Retail 12.1.7 Interface update; LOCALLY ACCEPTED 5/5 2026-12-03 |
| [U22](archive/U22.md) | 5938–6807 | Nov23–28 | Startup player-dot and Concentration recovery; 7/7 with OPEN runtime-risk caveat (SIGSEGV issue stays hot) |
| [U21](archive/U21.md) | 6808–6958 | Nov27 | Allocation-free ready setter lookup; LOCALLY ACCEPTED 2026-11-27 |
| [U20](archive/U20.md) | 6959–7160 | Nov27 | Repeated-scroll repaint and allocation investigation; accepted with nonblocking LOW L1 caveat |
| [U19](archive/U19.md) | 7161–7373 | Nov23–27 | Coalesced legacy wheel and transaction-bounded ready painting; LOCALLY ACCEPTED 2026-11-27 |
| [U18](archive/U18.md) | 7374–7537 | Nov23 | Native fallback and remaining scrolling-cost investigation; accepted 2026-11-23 |
| [A05](archive/A05.md) | 7538–7622 | Nov22 | Serial validation bookkeeping runner; LOCALLY ACCEPTED, all seven pieces complete |
| [U17b](archive/U17b-2026-12-11.md) | 7623–7747 | Nov21–23 | Private expanded/prepared display cache and scalar timer; native-feedback gate consumed by the 2026-11-29 "sufficient for now" decision |

Backup, extraction script and round-trip proof: ignored
`artifacts/tasks-eviction-2026-12-11/` (backup sha256
`b045064914835e4dc8c7b9f58ac8037af82445191ee1b0cecb5cb6ba660f4075`); see the
[maintenance ledger](../rebalance-log.md). No addon/Lua/native retest, Git mutation or
installation is part of this cleanup. Local completion never implies native acceptance;
TR02's slower replacement and U22's open runtime-risk caveat remain recorded.

## 2026-11-22 extraction map

User approved the fifteen-file manifest before mutation. Pre-cleanup TASKS contained
5619lines/42119words/440743bytes. After lifting live conditions,5346lines(95.1%) were cooled
execution/report narrative; U17b's handoff, pending native feedback and all genuine open gates
remain hot. Current TASKS is297lines/2675words/27729bytes, including compatibility navigation.

All destinations below were new; no existing archive was overwritten. U17b is a full original
snapshot, not retirement of its pending native-performance gate. Its current handoff remains
in TASKS. Local completion never implies native acceptance; R02/R03 failures remain recorded.

| Archive | Original TASKS lines | Dates | Scope / retained limits |
| --- | --- | --- | --- |
| [U17b](archive/U17b.md) | 71–650 | Nov21–22 | Cache/scalar timer, REDs, corrections/review/acceptance; native feedback remains hot |
| [U17a](archive/U17a.md) | 651–919 | Nov21 | Coarse ready-scroll guards/setter reuse; functional feedback, no smoothness sign-off |
| [U16 investigation/checkpoint](archive/U16.md) | 920–1033 | Nov20–21 | Profiling/source boundaries and consumed pushed checkpoint |
| [U16c](archive/U16c.md) | 1034–2116 | Nov20–21 | Native recycled viewport/correction rounds; native performance not accepted |
| [U16b](archive/U16b.md) | 2117–2582 | Nov20–21 | Redundant setter suppression; native improvement, not smoothness acceptance |
| [U16a](archive/U16a.md) | 2583–2912 | Nov20–21 | Ready-scroll optimization; focused improvement, not smoothness acceptance |
| [P04](archive/P04.md) | 2913–3221 | Nov20 | Cooking-only enchant warning/filter; focused native accepted, Fishing pending |
| [R04](archive/R04.md) | 3222–3490 | Nov20 | Empty FontString normalization; focused native continuity accepted |
| [R03](archive/R03.md) | 3491–3737 | Nov20 | Collector handoff; local acceptance followed by native failure before R04 |
| [V01](archive/V01.md) | 3738–3918 | Nov20 | Loaded Dashboard identifier; not whole-install verification |
| [R02](archive/R02.md) | 3919–4624 | Nov19–20 | Safe pending-refresh continuity; original native symptom persisted |
| [P03](archive/P03.md) | 4625–4848 | Nov19 | Secondary N/A, gathering colours/Deftness/enchant warnings; focused native accepted |
| [P02](archive/P02.md) | 4849–5115 | Nov19 | Verified gathering activation; numeric agreement, broader evidence limits |
| [P01](archive/P01.md) | 5116–5505 | Nov19 | Thirteen-family foundation/read-only capture and later evidence gates |
| [Prior status/housekeeping](archive/dashboard-status-2026-11-22.md) | 1–70 and5506–5619 | Nov22 snapshot | Old status/open/deferred/index text, including superseded instructions |

All5619original lines reconstruct exactly from the fifteen archives after reversing ONLY65
relative Markdown target substitutions. All181original heading/explicit anchors remain in
current TASKS; old task links lead to the corresponding archive pointer, while U17b leads to
the current handoff. Existing earlier index rows/anchors remain. No question history was rewritten.

Stale active summaries were removed from the hot layer, not erased from history: Cooking is
accepted (only Fishing remains pending), profession expansion is implemented, and R04 continuity
is fixed. Old capture/version/flicker instructions are not reactivated. Native87/149INCOMPLETE,
all-rank/accuracy uncertainty, independent-execution denial and consumed Git approvals stay hot.
New reusable lessons are in [validation/recovery](../references/validation-and-recovery.md#callback-cache-and-native-widget-lessons-p01u17b).
Current script inventory is in TASKS and module/root READMEs; no source/test/script was moved.
Backup, inverse comparisons and unchanged-source evidence: ignored
`artifacts/tasks-cleanup-2026-11-22/`; see the [maintenance ledger](../rebalance-log.md).

## 2026-11-18 extraction map

User approved the twelve-queue archive manifest plus a prior status/housekeeping snapshot.
Pre-cleanup TASKS.md had4521lines/34884words;4312lines (95.4%) were completed queue bodies.
All twelve queues have no unchecked implementation pieces. Genuine open conditions and
the new five-profession dashboard priority remain in current TASKS, now156lines/1567words.

| Archive | Pre-cleanup TASKS lines | Run date | Scope |
| --- | --- | --- | --- |
| [U15](archive/U15.md) | 125–427 | Nov18 | Native normal gear hovers, concise tooltips, Shift diagnostics |
| [U14](archive/U14.md) | 428–748 | Nov18 | Moxie brightness, coalesced scrolling and thumb bounds |
| [U13](archive/U13.md) | 749–1307 | Nov18 | Moxie, observed/estimated Concentration, scrollbar, current-character grouping |
| [U12](archive/U12.md) | 1308–1542 | Nov18 | Natural-size Tool letter and outer Gear gutters |
| [U11](archive/U11.md) | 1543–1855 | Nov17 | Decorated-link metadata fix and compact gear spacing |
| [U10](archive/U10.md) | 1856–2622 | Nov17 | Combined gear icons and intrinsic Tool metadata |
| [U09](archive/U09.md) | 2623–2955 | Nov17 | Concentration bar and initial tooltip-only estimates, later superseded by U13 |
| [U08](archive/U08.md) | 2956–3181 | Nov17 | Dashboard title icon |
| [M01](archive/M01.md) | 3182–3412 | Nov17 | Original/packaged icon assets and manifest |
| [U07](archive/U07.md) | 3413–3837 | Nov17 | Skill-only attention/filter and marker refinement |
| [U06](archive/U06.md) | 3838–4106 | Nov17 | Skill progress bar |
| [R01](archive/R01.md) | 4107–4436 | Nov17 | Retain completed table during incremental redraw |
| [Prior status/housekeeping](archive/dashboard-status-2026-11-18.md) | 1–124 and4437–4521 | Nov18 snapshot |209lines including superseded pending sign-off/checklist text |

Dates are2026 run dates, not a claim that all later focused acceptance occurred that day.
All4521original lines are preserved across these thirteen files. Only33relative Markdown
targets were mechanically rebased; inverse comparisons restore the exact original bytes.
The historical snapshot retains stale pending-sign-off/C1–C6 text, but current TASKS does
not ask for those completed milestones again. Native/API/estimate evidence limitations
remain explicit, not marked complete by the move. No existing archive was overwritten.
All137pre-cleanup TASKS heading/explicit anchors remain in current TASKS for compatibility.

## 2026-11-17 extraction map

User approved the archive layout before mutation. Original TASKS.md had11557lines/
82540words,121checked implementation boxes and2historical blocked boxes.11537lines
were copied mechanically into11archives. Relative Markdown targets alone were rebased;
all11inverse content comparisons restore the original blocks exactly. The two blocked
T02 boxes remain historical, with genuine open conditions lifted into current TASKS.

| Archive | Original TASKS lines | Dates in block | Scope |
| --- | --- | --- | --- |
| [S01](archive/S01.md) | 13–643 | Nov16–17 | Shared definitions/record storage, review corrections |
| [U05](archive/U05.md) | 644–1087 | Nov16 | Dashboard colors, controls and window |
| [K09](archive/K09.md) | 1088–1572 | Nov16 | Eight-profession numeric Knowledge |
| [K08](archive/K08.md) | 1573–2186 | Nov15–16 | Frame-stepped read-only evidence |
| [E05](archive/E05.md) | 2187–2648 | Nov10–15 | Explicit-empty enchant syntax |
| [E04](archive/E04.md) | 2649–2962 | Nov10 | Supplied enchant categories |
| [E03](archive/E03.md) | 2963–3276 | Nov10 | Six additional crafting identities/Moxie |
| [E02](archive/E02.md) | 3277–3573 | Nov10 | Moxie catalogue and Enchanting mapping |
| [E01](archive/E01.md) | 3574–3975 | Nov10 | Initial Enchanting dashboard slice |
| [T02](archive/T02.md) | 3976–11005 | Nov5–10 | Dashboard and embedded R/K/U/V correction/review passes |
| [T01](archive/T01.md) | 11006–11549 | Nov5 | Diagnostic harness and R1 correction |

Dates are2026. Archive headers label all old ACTIVE/BLOCKED/next directives historical.
No native INCOMPLETE gate, unresolved field semantic, rejected test or permission denial
has been turned into PASS by the move. The obsolete trailing Done index at11550–11557
was removed; its false dashboard-not-implemented claim is not a current instruction.
Its T01-R1 result remains in the complete T01 history and diagnostic evidence.

## Operational references and artifact inventory

- [Validation and recovery lessons](../references/validation-and-recovery.md) — reusable
  safety, evidence attribution and planning recovery, not per-delivery hashes.
- [Dashboard guide](../dashboard/README.md) — current whole-addon manifest/update/recovery.
- [Storage contract](../dashboard/storage-s01-contract.md) and
  [schema](../dashboard/schema.md) — persisted meaning, adapters, migration safeguards.
- [S01 review](../dashboard/s01-review.md) — exact reviewed source/check hashes and limits.
- [Dashboard evidence](../dashboard/evidence.md) — actual outcomes, failures and provenance.
- [Profession expansion audit](../dashboard/profession-expansion.md) — current five-profession
  capability evidence, accepted expansion boundaries and remaining unverified fields.
- [Icon asset manifest](../../CraftArmy/Media/Icons/README.md) — packaged assets, original
  preservation and exact hashes; no new artifact inventory is hidden only in the archives.
- [Diagnostic guide](../diagnostics/README.md) and
  [evidence](../diagnostics/evidence.md) — harness/artifact inventory and unchanged baseline.
- Local entry points: `tests/dashboard.lua`, `tests/run.lua`,
  `tools/check_dashboard.py`, `tools/check_diagnostics.py`; descriptions/limits in the
  linked operational reference. No scripts or addon files moved during this cleanup.
- [Maintenance ledger](../rebalance-log.md) — confirmation, original backup/checksum,
  source-freeze and link/content verification. Temporary snapshots may not survive;
  don't invent comparison evidence if a recorded path is unavailable.

## Navigation compatibility

Legacy top-level task anchors, especially T02 links from PLAN/Q03/Q06, remain in the
current TASKS Done index and lead to these archives. Existing question histories were
not rewritten. Only new dated feedback was appended where current acceptance changed.
The2026-11-18cleanup also preserves every then-existing heading/explicit anchor, including
generic section aliases that now sit beside the matching archived queue's index row.
