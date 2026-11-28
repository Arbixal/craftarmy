# Pre-rebalance D01–D12 requirements snapshot

> Preserved 2026-11-22 from pre-rebalance PLAN.md lines 701–1067.
> Historical approvals, pending statuses, blockers and next steps are not executable.
> Original wording is retained; only relative Markdown link targets are rebased.
> Current requirements remain in [PLAN](../../PLAN.md); live gates remain in [TASKS](../../TASKS.md).

<!-- BEGIN PRESERVED PLAN BLOCK 1 -->
## Decisions

`🔨` marks requirements with unfinished implementation or acceptance, not a claim that
the entire decision is unbuilt. Later confirmed refinements supersede older wording;
historical gates and thread-opening statuses are not current instructions.

### D01 — Retail crafting-alt management 🔨

- Target World of Warcraft **Retail**, not Classic.
- Track the user's crafting alts and expose their profession progress together.
- The exact supported expansion/build and profession coverage remain [Q01](../questions/Q01.md).
- Source: original user request, 2026-11-05.

Current expansion/profession scope is settled in D05; exact target-client API/build
evidence and unresolved semantics remain in Q03, not inferred from scope alone.

### D02 — Required summary information 🔨

For each character and profession, display:

- Character name and profession name.
- Profession skill level.
- Profession equipment rarity: uncommon, rare, or epic.
- Profession enchantment status: yes/no.
- Concentration.
- Moxie, highlighted when **greater than 600**; 600 itself must not trigger it.
- Knowledge point distribution.

Per-slot gear, enchant interpretation, Knowledge layout and offline snapshots were
subsequently confirmed/refined in D07/D10 and [Q05](../questions/Q05.md); they are not
still pending general UI approval. Unknown data must never look like an observed zero,
confirmed missing item or confirmed absent enchant. Remaining API semantics stay open.

### D03 — Separate knowledge-prioritized leveling guide 🔨

- Provide a separate module with a guide for leveling each supported profession.
- Prioritize unlocking maximum knowledge points; the precise optimization objective
  remains [Q02](../questions/Q02.md).
- Include an ordered list of required crafts and a material shopping list.
- Support sending the shopping list to Auctionator.
- Break leveling into a useful lower-cost stopping point and continuation to maximum
  skill. Determine milestones per profession rather than assuming one universal level.
- Source: original user request, 2026-11-05.

### D04 — Durable planning workflow

- Use `PLAN.md`, `TASKS.md`, and `AGENTS.md`, with a project-local OpenCode
  `implementer` definition inheriting the session model.
- Keep the detailed proposal in `docs/design.md`, open threads in `docs/questions/`,
  and maintenance history in `docs/rebalance-log.md`.
- Use the existing proposal as starting material; distinguish user requirements from
  unconfirmed recommendations. Do not begin implementation as part of this write-up.
- No external task mirror was named; these project documents are the source of truth.
- Source: user approved the proposed file layout, 2026-11-05.
- Task cleanup approved2026-11-17: user confirms the11-archive layout after a manifest.
  Preserve original contracts/reports with mechanical link rebasing, keep genuine open
  conditions and deferred work in lean TASKS, and remove obsolete hot-state claims.
  Archive index [docs/tasks/README.md](../tasks/README.md); maintenance ledger records
  backup/retention/link/source-freeze checks. No addon changes or new implementation.
- PLAN rebalance approved 2026-11-17: retain all decision IDs/current requirements,
  archive complete D05/D07 histories and Sessions 1–9 with indexes and legacy anchors.
  One-time all-nine-session exception; future three-session retention is unchanged.

### D05 — Initial scope, audience, and delivery order 🔨

- Dashboard targets Midnight's eight primary crafting professions: **Alchemy,
  Blacksmithing, Enchanting, Engineering, Inscription, Jewelcrafting, Leatherworking,
  Tailoring**, plus **Herbalism, Mining, Skinning, Cooking and Fishing** per the user's
  2026-11-18 full-overview priority. The eight crafting professions are implemented and
  signed off; the five additions need capability/API validation and implementation.
  Older expansions and Archaeology are not included. Verify client/build APIs under Q03.
- Build personal-first, structured for later publication. Defer distribution-platform
  integration and broad localization, not correctness or data safety.
- Validate APIs, **extend dashboard coverage to all thirteen named professions, then one
  complete Inscription guide** before
  expanding guide coverage. Guide work remains committed, not cancelled.
- Eight verified crafting identities/Moxie mappings are implemented. K08 focused native
  capture/value/normal-use evidence and K09 numeric Knowledge implementation/review/
  focused dashboard validation are complete at their reported scope. Do not repeat
  Knowledge captures, identifier discovery or routine full selftests.
- Supplied enchant categories retain provenance; inclusion is not blanket native proof
  of every ID/rank/amount. Blank means confirmed absence; `?` unknown/unmapped. Never
  infer amounts, API keys or gathering support from names or similar IDs.
- Source: full-dashboard priority2026-11-18 supersedes original dashboard exclusion;
  Round 1 accepted recommendations, 2026-11-05; subsequent confirmed E01–E05,
  K08/K09 refinements, November 10–16. Full history/evidence →
  [D05 history](D05-history.md), [Q01](../questions/Q01.md),
  [Q03](../questions/Q03.md), [Q06](../questions/Q06.md).

### D06 — Knowledge access first, without sacrificing the intended build 🔨

- Prioritize unlocking knowledge activities, then affordable first-craft points.
- Present expensive opportunities separately; do not default to maximum knowledge
  at any price. The definition of affordable remains in Q02.
- Preserve the player's intended specialization build. Default routes avoid required
  specialization investment; optional branches explain investment and tradeoffs and
  require explicit selection.
- Source: user accepted Round 1 recommendations 3 and 4, 2026-11-05.
- Refines D03; remaining route-policy detail lives in [Q02](../questions/Q02.md).

### D07 — Attention-first dashboard, three-slot gear, and knowledge bars 🔨

#### Current dashboard requirements

- **Latest U13 refinement2026-11-18:** confirmed Moxie text/estimated Concentration/
  scrollbar/current-player ordering rules above supersede contradictory older presentation
  wording below. Observed numeric sorting remains within current-player/other groups;
  filter membership and saved values are unchanged. Delivered/locally accepted; new native
  presentation/interaction confirmation pending in the updated completion checklist.
- Attention-first compact **one line per character/profession**, all requested fields
  available. Separate Name/Realm; U10 merges gear heading/removes visible Stat/Enchant
  columns in favor of icons and full tooltip detail. Equipment order is
  **Accessory #1 → Accessory #2 → Tool**. This does not establish numeric API slot roles.
- Three separate gear indicators: rarity by border (supersedes translucent background), crafted quality
  ranks 1–5 by icons, no redundant R# label. Rarity, quality and item level are distinct.
  Center gear columns. Confirmed empty is blank; unloaded/unknown is `?`.
- Gear polish requested2026-11-17: accessory/tool item icons close to full row height,
  rarity color as a border, crafted-quality icon overlaid at the top left of each item
  icon. Merge the three accessory/tool headings into one **Gear** header, preserving
  separate slots in Accessory #1 → Accessory #2 → Tool order. This refines the earlier
  rarity-background presentation. Plan the older-expansion warning in the same gear
  redesign, with red border replacing red background proposed by the user below.
  U10 used32px rows/28px icons. User follow-up requests24px icons/28px rows and horizontal
  gaps matching vertical gaps; U11 adopts28px gear cells/26px borders/84px Gear heading.
  No Gear sorting/red-border/narrower-dashboard choices change. Native metadata issue open.
- Gear redesign refinement2026-11-17: slightly taller rows acceptable. A single, larger,
  semi-centered stat-letter overlay belongs **only on the Tool**, never accessories;
  it occupies more of the item icon than the quality/enchant corner badges. Remove Stat
  and Enchant columns in the redesigned view, retaining full names/details in hover.
  Show an enchanted badge only for confirmed enchanted items; absence intentionally
  covers unenchanted or unknown, with distinction retained in tooltips/data. No separate
  negative/unknown enchant badge required. Quality top left; enchant top right proposed.
  The letter specifically represents the stat provided by the Tool itself, excluding
  its enchant. An enchant with a different stat does not change/add to the letter;
  tooltip supplies that distinction. This display intent is settled; identifying the
  tool-only stat reliably is technical verification, not a request to choose among
  combined totals. Never choose arbitrarily or subtract guessed enchant amounts.
  User approves32px rows/28px icons and no Gear sorting. Tool stat uses a protected
  enchant-neutralized link query preserving bonus/crafted modifiers, requiring one clear
  supported stat; missing/ambiguous metadata leaves letter absent, never a guessed `?`.
  Optional item expansion comes from documented GetItemInfo return15. No live offline
  reads or forced rescans; old snapshots remain intact, new metadata fills on ordinary
  own-character scans. Unknown expansion is not red. Native behavior still to verify.
- Dashboard rounding-out requested 2026-11-17, **after the redraw issue**: Skill column
  becomes a progress bar with color moving towards green as skill approaches maximum;
  Concentration becomes a progress bar that turns green when full. Numeric values and
  unknown/stale distinctions remain meaningful; exact palettes/implementation are unsettled.
- **Concentration bar approach approved2026-11-17:** flat bar in existing column,
  matching Skill bar height, centered current/max; blue below capacity, green when full.
  Unknown/unusable cap stays neutral/unfilled, never fabricated zero. Remove the visible
  Concentration `!` (fresh and historical), retaining90% attention filtering/default
  attention semantics, other indicators, tooltips, freshness and existing layout.
  User approves starting with tooltip-only estimates; changing the bar to predictions is
  deferred. Show estimated now/time-to-full only from valid saved positive recharge
  metadata and successful field observation time, capped at saved capacity, with explicit
  approximate/no-spending/unchanged-rate caveat. No estimate for archived snapshots or
  missing/invalid data/time. Retain observed data and90% attention/sorting semantics.
  Calculate on normal hover, no polling/automatic scans. Native recharge phase/rounding/
  offline accuracy remains unverified pending a focused check; no universal refill rate.
- **Skill-only approach approved 2026-11-17:** flat bar in the existing column, centered
  current/max text, continuous red→amber→green with green at maximum. Use saved skill
  level/cap only, no equipment/skillModifier bonus added. Unknown skill/unusable cap:
  neutral unfilled bar with `?`. Preserve existing warnings, tooltips, numeric sorting,
  freshness and R01 retention safety. U06 implements only this; Concentration/gear-red
  design remains separate. Technical RGB/geometry/boundary contract is in TASKS.
- U06 follow-up 2026-11-17: user accepts the bar appearance and requests removing the
  Skill `!` as redundant. This supersedes preserving that marker in U06, not other
  attention indicators or freshness/unknown distinctions. User suggests reworking
  Progression filter to non-max Skill; exact refinement is proposed in Q05, not yet coded.
- U07 approved 2026-11-17: apply both refinements above. Skill has no `!`; **Skill below
  max** replaces the visible Progression option and uses only known saved skill/cap.
  Unknown/unusable caps excluded; stale known values stay honestly last-observed. Existing
  archived-attention exclusion, other warning categories/indicators and default attention
  ordering remain unchanged. Knowledge no longer affects membership in this filter.
- U07 delivered/locally accepted2026-11-17 after scoped-static review and primary full
  validation/exact-target preservation confirmation. Skill `!` removed; visible menu
  **Skill below max** uses stable internal selector with Skill-only membership. Focused
  native feedback pending; no writer/remaining implementation piece. Concentration/
  gear-red remain separate. [Review](../dashboard/skill-u07-review.md).
- **Previous-expansion accessories and tools use a red border instead of rarity border**,
  confirmed2026-11-17, superseding the earlier red-background proposal. Implement with
  the combined gear redesign, not separate passes. Compare observed item expansion with
  the row's supported profession expansion; no red classification for unknown metadata.
  Preserve quality indicators, rarity detail and unknown/empty distinctions. Reliable
  expansion API signature is source-checked, not yet client-verified; no rarity/item-level inference.
- Main-table stat/enchant categories use full names without numeric amounts. Preserve
  observed amounts on diagnostic hovers, never derive them from quality. Enchant is a
  full known category, blank for confirmed absence or lone `?` for unknown/unmapped.
  Earlier grouped Tool/single-letter layouts are superseded; identifiers stay separate
  from localized labels. C/I/M/R and future D/F/P abbreviations remain naming history,
  not new API mappings or gathering scope.
  U10 supersedes separate visible Stat/Enchant columns with the Tool-only letter and
  positive enchanted badge; full names/observed values/enchant distinctions stay in hover.
- Concentration attention at **90% of a verified cap**, later configurable; Moxie **>600**.
  Dashboard-only indicators initially, no sounds/popups. Distinguish fresh amber `!`
  from muted historical `!` where markers remain. Skill and Concentration visible `!`
  removals above supersede earlier marker-preservation rules, not freshness semantics.
  Concentration estimates must be labeled; otherwise show last observed values.
- Timestamped per-alt login/profession scans and offline snapshots are accepted, not
  live inspection of offline alts. Last Updated shows relative observation age without
  snapshot/read prefixes; diagnostics retain exact independent field/attempt times.
- Profession dropdown; native View (Active/Archived) and Attention dropdowns. Column
  headings select/toggle sorting with direction indicator, unknowns last; default
  attention-first until selected. Sort/filter/read actions do not collect or write data.
- Flat dark fill/subtle solid border, HIGH window strata; preserve close/drag/deletion
  confirmation. Details can appear above it. Class-colored names use optional saved
  own-player `classToken` from guarded scans, native colors/neutral fallback; failed reads
  preserve known tokens. Never infer class from names or perform live offline lookup.

#### Knowledge presentation and Details

- Inline top-level tree bars retain native tree order, purchased/capacity numbers and
  separate Unspent KP (D10). Wider flat/solid bars use their allocated space, supporting
  1–8 current trees; numeric-only labels X/Y or `?`, full names on hover. Accepted U04
  allocation: Stat 140, Enchant 110, Knowledge 292; retain total width/other geometry.
- Four fixed blue/green/orange/purple colors keyed by profession plus native tree ID,
  not row/tab position; unknown IDs neutral. Keep labels, normal and Shift hovers.
- Normal tree hover lists **every captured branch** as `Name: X/Y`, its individual path
  purchased/capacity, indented two spaces per child depth with root unindented. Optional
  saved labels come from guarded active definition overrideName, else spell name;
  missing labels say `Unknown branch`, never invented/ordinal names. Names do not gate
  numeric eligibility. No live hover/offline collection.
- No normal value hovers on Moxie, Unspent KP, Last Updated, Stat or Enchant; keep header
  hovers, native gear hyperlinks/third-party tooltip contents and Shift diagnostics.
  Routine tree accounting prose/six-line cap are superseded. Brief real unknown/stale/
  archived cues remain; raw IDs, reconciliation, generations, caveats and times stay
  on Shift-hover. Displaying a snapshot never refreshes it.
- Existing **Inscription-only Details**: click Profession, explicit Refresh details,
  bounded frame-stepped capture, independent timestamps, preserve coherent prior data
  on failure/cancellation. Cached/offline/archived views do not collect. Branch investment
  and client descriptions/earned milestone states are supported; focused correctness,
  responsiveness and closed/reload retention were confirmed, not universal API coverage.
- Details usability redesign remains **parked**: discoverability, immovability, verbosity
  and desired concise summary are unresolved. Preserve existing functionality. Product
  direction remains earned conditional branch bonuses and **all Knowledge-gated recipes**
  with learned/not learned/unknown states and rank context. Requirement satisfaction or
  recipe-like perk text is not actual recipe learned/usable evidence. Complete catalogue,
  learned-status mapping, computed totals, profitability and other professions are deferred.

#### Storage and account growth — S01

- Support the user's **current 46 characters and future additions without a fixed cap**.
  46/100/200 characters × two professions and >50,000 aggregate-value fixtures are growth
  tests, not ceilings or unlimited-resource guarantees.
- Implemented plain schema2: compatible **immutable shared tree/Details definitions**,
  independently bounded personal generation records, compact allocations/state/raw
  summaries. Retain meaningful equipment/currencies/progress, archives, ownership,
  independent timestamps and unknown/stale distinctions; do not permanently duplicate
  unnecessary rich diagnostic graphs per alt.
- Keep full live acquisition/accounting/primitive safety checks and temporary rich scan
  context for Details safety. Validate catalogue compatibility/ownership/references,
  including reuse for new characters; conflicts/patch/locale changes cannot rewrite
  older snapshots. Preserve retained fields beyond current eight-tree discovery bounds.
- Atomic affected-record writes and all-or-nothing migration preserve known/original
  data on failure/cancellation. No reset, silent eviction, arbitrary limit increase or
  forced rescan to recover known values. Back up before migration; older-addon rollback
  requires its matching pre-upgrade data backup.
- Incremental startup/directory validation, row generation and sorting avoid expanded
  whole-account walks. Startup/dashboard drivers batch **at most 16 Steps** while observed
  elapsed time remains **below 2ms between units**; clockless fallback is one Step.
  Indivisible units may overshoot; no measured native latency claim. Preserve invocation/
  runtime ownership so stale cleanup/callbacks cannot overwrite replacement work.
- Local acceptance and scoped-static review are complete, including catalogue-reuse and
  startup-cleanup corrections. User confirms successful formerly blocked scans and older
  snapshots; exact migration/reload procedures, timings/roster counts and all failure paths
  were not reported. **Redraw/normal-use acceptance remains partial**, not storage loss.
- Exact implemented contract → [S01](../dashboard/storage-s01-contract.md),
  [schema](../dashboard/schema.md), [review](../dashboard/s01-review.md).
  Earlier [storage-scaling proposal](../dashboard/storage-scaling-proposal.md) is
  historical rationale, not the executable contract or a new approval.

Sources: confirmed mockup/table/hover/Details/U04/U05 and storage refinements,
November 5–17. Complete chronological record → [D07 history](D07-history.md),
[Q05](../questions/Q05.md); current update/recovery → [dashboard guide](../dashboard/README.md).

### D08 — Adaptive curated routes, modular architecture, and Inscription first 🔨

- Offer knowledge-ready, budget-stop, and maximum-skill targets. Use researched,
  profession-specific stopping points with an explanation. Show available price
  estimates; missing prices must not imply a cheap route. A hard gold budget is deferred.
- Use curated, tested routes adapting to actual skill, completed first crafts, known
  recipes, and user-selected branches. Prices may select approved alternatives, not
  invent untested routes. A universal optimizer remains parked in P02.
- Use Lua/native UI, saved snapshots, and a separately loadable guide module.
- **Inscription is the first complete guide**, chosen for the user's available test
  alts. This replaces the assistant's unaccepted Tailoring-first recommendation.
- Source: Round 2 recommendations 4/5 accepted and explicit answer 6, 2026-11-05.
- Refines D03/D05/D06; remaining resource policies: [Q02](../questions/Q02.md).
  Implementation-level architecture/testing preparation: [Q06](../questions/Q06.md).

### D09 — Shopping inventory, single export list, and manual guide execution 🔨

- Default shopping calculations use bags and personal bank. Offer an **opt-in
  Warband-bank inclusion** option; exclude it by default. Do not automatically deduct
  materials held by other alts. Deduct only reliably observed, usable stock and
  distinguish stale/unknown inventory from verified absence.
- Generate remaining materials for the selected route target, optionally just the
  next crafting block. Separate expected quantities from a contingency allowance for
  uncertain skill-ups, and update after observed progress.
- Maintain exactly **one CraftArmy-owned Auctionator list named `CraftArmy`**.
  An explicit new export replaces that same list even when character, profession,
  or target changes; do not create one list per character/profession/target.
- Retain the export preview/confirmation safeguard and never replace unrelated user
  lists. Keep exact quantities/qualities in CraftArmy if the external format cannot
  preserve them. Auctionator is optional; offer a copyable fallback.
- Default routes do not spend concentration. Show Moxie-priced recipe unlocks
  explicitly; require opting into their branches before including the costs. Explain
  when avoiding a resource prevents reaching a target.
- Selecting a guide step opens the recipe; crafting uses WoW's normal interface.
  Observe results and update progress. No automatic crafting, buying, or knowledge
  spending.
- Source: Round 3 answers 2–6, 2026-11-05. Replaces the earlier proposed per-route
  export-list naming scheme. Details/history: [Q07](../questions/Q07.md).

### D10 — Knowledge-bar accounting and archived snapshots 🔨

- Each top-level knowledge bar includes purchased points across that tree and all
  its sub-branches, against its total spendable knowledge capacity. Show unspent
  knowledge separately and break down branches/nodes in tooltips. Automatic/free
  unlock ranks must not inflate purchased-point totals.
- Retain unlearned-profession or retired-alt snapshots as archived. Exclude archived
  records from active totals and attention indicators; allow manual deletion.
- Relearning requires a fresh scan instead of assuming old progression is valid.
- Source: Round 3 recommendations 1/7 accepted, 2026-11-05. Refines D07.
- Display/retention history: [Q05](../questions/Q05.md). API accounting evidence
  remains [Q03](../questions/Q03.md).
- **2026-11-06 scoped refinement approved:** Midnight Inscription may display observed
  native-rank totals only after complete unstaged same-scan metadata and profession-wide
  shared-spent reconciliation. Use a distinct native-rank-reconciled policy, not a
  claim of universal all-rank cost proof. Locked-path unlock costs are separate from
  spend currency; missing/ambiguous/mismatching data retains coherent stale totals
  or unknown. User explicitly approves K2 correction; other professions remain gated.
- **Current refinement, K09 approved/delivered November 16:** the former Inscription-only
  numeric/raw gate is superseded by an exact eight-crafting-identity/trait-currency resolver,
  observed currency pinning (Inscription 3902, not a universal currency), coordinated raw/
  generation attribution and failed-attempt preservation. Complete unstaged same-scan
  reconciliation/safety remain required; zero rank alone does not prove locked state,
  positive auxiliary balances are not Unspent KP. Details remains separately Inscription-only.
  Focused values/behavior accepted at reported scope; all-rank costs remain UNVERIFIED.
  Authoritative roster absence/automatic unlearning and base-versus-enchant stat attribution
  remain unverified; do not infer them or erase known snapshots.

### D11 — Bounded knowledge-source coverage 🔨

- Include actionable one-time knowledge sources alongside crafting steps and explain
  how recurring sources are unlocked.
- Track completion where reliably observable. Unknown completion is not incomplete.
- Distinguish knowledge earned now from future knowledge access unlocked.
- Defer a full weekly checklist/reset tracker; see [P03](../parking-lot/P03.md).
- Source: user accepted Round 4 recommendation 1, 2026-11-05.
- Refines D03/D06/D08; history: [Q08](../questions/Q08.md).

### D12 — Cost-conscious reagent selection and safe guide degradation 🔨

- Select the lowest-cost approved reagent combination meeting the step's requirements,
  without concentration. Do not pay for improved output quality unless the player
  explicitly selects that alternative.
- Without prices, use the curated recommendation and mark cost unknown; do not call
  it the cheapest. This selects within tested alternatives, not a universal optimizer.
- Warn and show the validation date for unverified guide data. A newer build alone
  is not proof of incompatibility.
- Block demonstrably incompatible steps and their dependent shopping calculations;
  explain the issue and offer a validated alternative where available. Keep the
  dashboard and unaffected guide sections usable.
- Source: user accepted Round 4 recommendations 2/3, 2026-11-05.
- Refines D08/D09; histories: [Q09](../questions/Q09.md), [Q10](../questions/Q10.md).

<!-- END PRESERVED PLAN BLOCK 1 -->

