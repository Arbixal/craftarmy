# CraftArmy — living plan

> Authoritative record of confirmed decisions, not assumed approvals. Read with
> [TASKS](TASKS.md) at the start of work. Current requirements stay here; preserved
> histories live behind links. Proposals in [docs/design.md](docs/design.md) do not
> authorize implementation. Use `living-plan` for interviews and document maintenance.

## Overview

CraftArmy is a World of Warcraft Retail addon for managing crafting alts from one
summary screen, with a separate profession-leveling guide module that prioritizes
knowledge progression and generates shopping lists exportable to Auctionator.

- Diagnostics and the thirteen-family dashboard are implemented; guides are not built.
  The eight-crafting-profession dashboard milestone was signed off on2026-11-18. Later
  focused profession/visual/tooltip acceptances stand without implying universal API coverage.
- P01/P02/P03 expansion work is complete; gathering numbers and all four P03 refinements
  have focused user acceptance. Cooking-only missing-enchant warning/filter is accepted;
  Fishing permanent-enchant applicability remains unverified, not N/A. R04 dot/estimate
   continuity is user-confirmed fixed; earlier R02/R03 native failures remain history.
- U22 startup dot/Concentration-estimate auto-recovery is user-confirmed2026-11-28:
  both are initially absent on regular startup, then appear without manual Refresh.
  This accepts automatic recovery, not immediate first-paint display or measured latency.
- **Current priority is the first complete Inscription guide — planning before implementation.**
  User confirms2026-11-29 dashboard performance has improved sufficiently for now; revisit
  only if it becomes a problem again. This is a practical priority/acceptance decision, not
  measured FPS/latency or universal native-path certification. The standalone Lua-process
  crash investigation remains deferred. [Revised guide design](docs/guides/inscription-proposal.md)
  is user-approved2026-11-29 (“Yes, that looks better.”). G01 research/report is complete;
  user now approves GP01 development-only probe implementation/local tests. Installation,
  native use and any gameplay action remain separately gated in TASKS.
- **Performance over perfect passive freshness:** user prefers precomputed/read-mostly,
  source-invalidated display and permits simplifying low-impact repeated display checks.
  Saved-data/write safety and unknown/observed/estimated honesty stay strict. D07 records
  this tradeoff; historical per-widget constraints are not immutable future requirements.
- Quantified offline estimate accuracy, broader native procedures and all-rank costs remain
  unverified. Full native suite **INCOMPLETE87/149** is not PASS or a blanket prerequisite to
  unrelated work. Independent executable verification remains NOT RUN after earlier denial;
  writer/static-review/PRIMARY/user-native results must not be reattributed.
- Next work, current source identity, complete validation and recovery/stop state live in
  [TASKS](TASKS.md), not delivery chronology. No active implementation queue or new native
  dump/marker/accepted-check request is created by this document.
- Public [Arbixal/craftarmy](https://github.com/Arbixal/craftarmy) exists; historical bootstrap/
  checkpoint permissions are not continuing authority. Current scoped Git operations and
  recovery receipts live in TASKS; no future commit/push/release/install/copy/deployment
   authority follows from a completed checkpoint or local/native acceptance.

Current engineering priority: the user authorized the testing redesign after L02 was
completed/pushed, then approved the first foundation file manifest. This scoped work precedes
further guide implementation; it does not reopen accepted dashboard checks or authorize Git
publication, installation or native actions. See D13 and the active TR01 contract in TASKS.

Delivery provenance: [polish/sign-off](docs/sessions/dashboard-polish-2026-11-17-18.md),
[profession expansion/refresh](docs/sessions/profession-refresh-2026-11-18-20.md),
[performance](docs/sessions/dashboard-performance-2026-11-20-22.md). These are historical
records, not executable queues. Requirements and evidence limits remain below/in TASKS.

## Decisions

`🔨` marks requirements with unfinished implementation or acceptance, not a claim that
the entire decision is unbuilt. All thirteen decision IDs and current requirements remain
hot. Later confirmed refinements supersede older wording; original text survives in the
[pre-rebalance decision snapshot](docs/decisions/requirements-2026-11-22.md).

### D01 — Retail crafting-alt management 🔨

- Target World of Warcraft **Retail**, not Classic.
- Track the user's crafting alts and expose their profession progress together.
- The exact supported expansion/build and profession coverage remain [Q01](docs/questions/Q01.md).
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
subsequently confirmed/refined in D07/D10 and [Q05](docs/questions/Q05.md); they are not
still pending general UI approval. Unknown data must never look like an observed zero,
confirmed missing item or confirmed absent enchant. Remaining API semantics stay open.

### D03 — Separate knowledge-prioritized leveling guide 🔨

- Provide a separate module with a guide for leveling each supported profession.
- Prioritize unlocking maximum knowledge points; the precise optimization objective
  remains [Q02](docs/questions/Q02.md).
- Include an ordered list of required crafts and a material shopping list.
- Support sending the shopping list to Auctionator.
- Break leveling into a useful lower-cost stopping point and continuation to maximum
  skill. Determine milestones per profession rather than assuming one universal level.
- Source: original user request, 2026-11-05.

### D04 — Durable planning workflow

- PLAN holds confirmed requirements; TASKS holds the current executable contract/recovery
  point; AGENTS holds stable instructions/navigation, not delivery memory. Proposals stay
  distinct from approvals. No external task mirror was named.
- Use the project-local OpenCode implementer for settled, authorized implementation,
  normally one synchronous writer and a serial numbered queue. Primary owns design,
  user interaction, task preparation, review persistence and acceptance. Do not make a
  writer resolve an unapproved design fork; use `agent-handoff` across agent boundaries.
  The recorded workflow calls for a project-local definition inheriting the session model;
  this cleanup does not change or establish effective agent/model configuration.
- Use `living-plan` and a confirmed manifest for maintenance. Preserve original histories,
  relative-link/anchor meaning, live conditions and evidence attribution. Do not relocate
  an active writer's recovery point or grant Git operations through documentation cleanup.
- [Design](docs/design.md), [questions](docs/questions/), [task history](docs/tasks/README.md)
  and [maintenance ledger](docs/rebalance-log.md) retain their distinct roles. The approved
  one-time Sessions1–9 archive does not change future three-session retention.
- Sources: layout/workflow approval2026-11-05; confirmed maintenance2026-11-17/18/22.
  This rebalance creates no new implementation, agent-permission or product decision.

### D05 — Initial scope, audience, and delivery order 🔨

- Target Midnight's eight primary crafting professions: **Alchemy, Blacksmithing,
  Enchanting, Engineering, Inscription, Jewelcrafting, Leatherworking, Tailoring**, plus
  **Herbalism, Mining, Skinning, Cooking and Fishing** under the full-overview priority.
  All thirteen have dashboard implementation; focused acceptance does not establish every
  capability/API edge. Older expansions/Archaeology are outside current delivery scope;
  user2026-11-29 requests architecture that can later add previous/upcoming-expansion
  profession guides, not immediate coverage or expanded dashboard rows. Verify APIs under Q03.
- Build personal-first, structured for later publication. Distribution-platform integration
  and broad localization remain deferred, not correctness or saved-data safety.
- Dashboard coverage is implemented and performance is sufficient for now (user2026-11-29).
  Next is **one complete Inscription guide**, then wider guide coverage. Plan its approach
  and UI for approval before implementation; guides remain unbuilt, not cancelled.
- Verified crafting and gathering identity/currency/stat mappings retain exact provenance;
  no repeated accepted Knowledge capture, identifier interview or routine native suite is
  requested. Inclusion of a supplied enchant ID/category is not universal rank/amount proof.
- Unknown/unmapped is `?`, confirmed gear/enchant absence is blank where applicable, and
  genuinely nonapplicable fields use `—` without field-specific warning/filter membership.
  Missing evidence is not N/A. Cooking/Fishing have no Moxie; both remain in Skill-below-max
  filtering when their saved skill/cap qualifies. Fishing is rod-only; hats use regular Head.
- Gathering permanent Tool enchants and Cooking applicability are confirmed; their enabled
  warnings retain observation/freshness safeguards. Fishing enchant support is still pending,
  not ineligible. No purchases/applications/gear changes are needed or authorized for evidence.
- Sources: Round1/2026-11-05, E01–E05/K08–K09, full-dashboard priority2026-11-18 and
  P01–P04 focused evidence2026-11-19/20. [D05 history](docs/decisions/D05-history.md),
  [Q01](docs/questions/Q01.md), [field evidence](docs/dashboard/gathering-native-evidence.md),
  [Q03](docs/questions/Q03.md), [Q06](docs/questions/Q06.md).

### D06 — Knowledge access first, without sacrificing the intended build 🔨

- Prioritize unlocking knowledge activities, then affordable first-craft points.
- Present expensive opportunities separately; do not default to maximum knowledge
  at any price. The definition of affordable remains in Q02.
- Preserve the player's intended specialization build. Default routes avoid required
  specialization investment; optional branches explain investment and tradeoffs and
  require explicit selection.
- Source: user accepted Round 1 recommendations 3 and 4, 2026-11-05.
- Refines D03; remaining route-policy detail lives in [Q02](docs/questions/Q02.md).

### D07 — Attention-first dashboard, three-slot gear, and knowledge bars 🔨

#### Current dashboard requirements

- Attention-first compact **one line per character/profession**, separate Name/Realm,
  all required fields available. Apply filters first, then matching current-GUID rows
  first with a name dot; selected sorting applies within current/other groups. Unknowns
  sort last. This is ordering, not sticky rows; identity is not guessed from name/class.
- Keep Profession, Active/Archived and Attention selectors, heading sort/direction,
  wheel/draggable scrollbar/range footer, unchanged-offset suppression and frame-coalesced
  input. No fixed account/character cap. Read/filter/sort actions do not collect or write.
- Flat dark fill/subtle solid border, HIGH strata, accepted close/drag/deletion confirmations;
  Details may appear above it. Names use optional observed classToken/native colour/neutral
  fallback. Failed reads retain known tokens; never infer class or inspect offline alts live.
- One unsorted **Gear** header; order Accessory #1 → Accessory #2 → Tool where applicable.
  Do not infer numeric API slot roles from display order. Fishing accessories are N/A.
  Keep24px icons/28px rows, accepted internal gaps and6px outer Gear gutters; no stretching
  other columns. Title uses packaged64px TGA at22px; originals/manifest remain preserved.
- Distinguish rarity border, crafted quality1–5 badge top-left and confirmed-enchanted badge
  top-right; no redundant R# label. Rarity, rank and item level are different. Confirmed
  older-expansion gear uses red instead of rarity border; unknown expansion is not red.
- Natural-size stat letter belongs only on the Tool, not accessories, representing its
  own verified enchant-neutral stat. Keep quality/enchant badges and full diagnostic names/
  observed amounts. Ambiguous/missing metadata leaves the letter absent; never guess or
  subtract an assumed enchant amount. Cooking has a fixed multi-stat mix, not an inferred
  selectable single base stat; Cooking/Fishing amounts vary with rarity/quality.
- Optional expansion/tool-only metadata fills on ordinary own-character scans using guarded
  APIs; retain old snapshots through failure. No forced scan/live offline inspection. Normal
  gear hover is native/third-party equipped-item content only; CraftArmy diagnostics on Shift.
  Empty/no-link/unknown states must clear stale links while retaining meaningful safety cues.
- Skill uses saved skill/cap only, no equipment or skillModifier bonus added: flat centered
  current/max, continuous red→amber→green at cap; unknown/unusable cap neutral/unfilled `?`.
  No Skill `!`. **Skill below max** selects only known skill below a known positive cap,
  independent of Knowledge; stale known values remain honestly last-observed.
- Moxie is centered, has no `!`, and is uniformly green for known values **strictly >600**,
  including historical values.600 does not trigger it. Genuine N/A is `—`, not unknown/zero.
- Concentration has centered text, observed blue plus distinguishable cyan estimated gain
  and approximate total; only observed-full is green. No visible Concentration `!`.
  Attention remains **90% of a verified cap**, Moxie **>600**; later configurability remains
  intended. Other retained warning markers distinguish fresh amber/historical muted state.
  Indicators remain dashboard-only, without sounds/popups.
- Estimates require successful observation timestamps and valid saved recharge metadata/time,
  are capped at observed capacity and remain approximate. No invented zero/refill rate or
  prediction for ineligible/archived/missing-invalid data; never save/sort/drive attention
  from estimates. No-spending/unchanged-rate assumptions/provenance stay available on Shift.
  Routine long caveats are not required on normal hovers. Accuracy remains unverified.
- R04's ordinary pending-refresh dot/estimate continuity is accepted. Guarded handoff may
  replace display scalars coherently from a new successful observation; never paint old cyan
  over new observed data. Legitimate zero additional gain can be blue-only. Historical
  R02/R03 native failures do not authorize another speculative fix or repeat marker checks.
- Snapshot/last-observed versus current guarded values remain distinguishable. Last Updated
  shows relative observation age without snapshot/read prefixes; diagnostics retain independent
  field/attempt times. Normal value hovers are absent on Moxie/Unspent/Last Updated and removed
  Stat/Enchant columns; headers/native gear/Shift diagnostics and real stale/unknown cues stay.

#### Knowledge presentation and Details

- Inline top-level tree bars preserve native order, purchased/capacity labels and separate
  Unspent KP (D10). Support1–8 current discovered trees without treating discovery as a
  historical data cap; use allocated flat/solid bar space and numeric X/Y or `?` labels.
- Palette is stable by profession/native tree ID, not position: accepted blue/green/orange/
  purple mapping and gathering additions; unknown IDs neutral. Preserve full names/hovers.
- Normal tree hover retains every captured branch as `Name: X/Y`, two-space indentation per
  child depth/root unindented. Guarded overrideName else spell name; absent labels say
  `Unknown branch`, not invented ordinal labels. Labels do not gate numeric eligibility.
  No live hover/offline collection. Routine accounting/IDs/times belong on Shift; meaningful
  unknown/stale/archive cues remain, not arbitrary old six-line clipping.
- Existing **Inscription-only Details** opens from Profession, with explicit Refresh details,
  bounded frame-stepped capture and independent timestamps. Preserve prior coherent data on
  failure/cancellation; cached/offline/archived views do not collect. Focused correctness,
  responsiveness and closed/reload retention are confirmed, not universal API coverage.
- Details redesign remains parked: discoverability/immovability/verbosity/concise summary
  are unresolved. Intended earned conditional branch bonuses and **all Knowledge-gated recipes**
  need learned/not learned/unknown and rank context. Requirements/perk text do not prove a
  learned/usable recipe. Complete catalogue/learned-status mapping/computed totals/profitability
  and other-profession Details remain deferred, not delivered.

#### Storage and account growth — S01

- Support the user's46characters and future additions without a fixed storage cap.
  46/100/200×two-profession and >50000-value fixtures are growth tests, not ceilings or
  unlimited-resource guarantees. A bounded display cache must not truncate stored/result rows.
- Plain schema2 shares compatible immutable tree/Details definitions with independently
  bounded personal generations/allocations/state/raw summaries. Preserve gear/currency/
  progress/archives/ownership/timestamps/unknown-stale distinctions without permanent rich
  diagnostic-graph duplication per alt. Catalogue patch/locale conflicts cannot rewrite history.
- Full acquisition/accounting/primitive safety and affected-write validation remain strict;
  preserve temporary rich context for Details. Validate catalogue ownership/compatibility/
  references, including reuse for a new character. Retain fields beyond current tree discovery.
- Atomic affected-record writes/all-or-nothing migration retain known/original data on failure
  or cancellation. No reset/silent snapshot eviction/arbitrary limit increase/forced rescan to
  recover values. Back up before migration; older-addon rollback needs its matching data backup.
- Incremental startup/directory/row/sort jobs avoid synchronous expanded whole-account walks.
  Frame batches allow at most16Steps while observed elapsed is below2ms **between units**;
  clockless fallback oneStep. Indivisible units may overshoot; no native-latency guarantee.
  Old/reentrant cleanup must never overwrite replacement work or newer cache ownership.
- User confirms formerly blocked scans and older snapshots; R01 redraw/R04 continuity focused
  outcomes are accepted. Unreported migration/reload/latency/failure procedures remain unverified.
  [Storage contract](docs/dashboard/storage-s01-contract.md), [schema](docs/dashboard/schema.md),
  [review](docs/dashboard/s01-review.md). The scaling proposal remains historical rationale.

#### Performance and passive display

- Nov21 user policy explicitly favours responsiveness/precomputation over100%passive freshness.
  Simplify repeated low-impact display checks under settled tasks; do not carry historical
  per-property certification forward as a permanent product rule. Strict saved-data/import/
  collection/destructive-action scope remains separate; honest unknown/observed/estimated data
  and accepted rich visuals stay. No automatic acquisition merely to keep a passive view fresh.
- U17a ready-scroll transaction checks and physical-setting reuse are functionally accepted;
  native smoothness is not. U17b private expanded/prepared/selection caching and scalar timers
  are locally accepted. Supported tokens, metadata, session contents, clock/locale qualify
  reuse; public output mutation must not poison private observations or newer owners.
- U17b retains up to128display entries/16MiB deterministic accounted units, one prepared
  time variant and one selection; oversize/evicted entries still render fully. This is not
  a saved-data cap, exact heap bound or immutable future design. Exact-time age text reprepares
  at changed time; owned callback-input cloning occurs on preparation, not hot hits/scroll.
- Qualified timers use existing scalar evidence/shared clock, not full selected-record reads.
  Full refresh/handoff/direct/repair audits, cold widget binding/geometry/idle checks remain
  residual. First cache fill costs more. Local timings/mock counts do not prove native FPS,
  active fallback frequency or latency; cheaper rebuilding does not establish smooth scrolling.
- User2026-11-29 considers dashboard performance sufficient for now; no further performance
  feedback/test/optimization round is queued. Revisit only if it becomes a problem again,
  under a complete approved task. [U17b review](docs/dashboard/performance-u17b-review.md),
  [profile](docs/dashboard/performance-profile-2026-11-21.md), [current TASKS](TASKS.md).

Sources: confirmed mockup/table/hover/Details/U04/U05/storage and later U06–U17b/P01–P04/R01–R04
decisions. [D07 history](docs/decisions/D07-history.md), [Q05](docs/questions/Q05.md),
[pre-rebalance text](docs/decisions/requirements-2026-11-22.md), [dashboard guide](docs/dashboard/README.md).

### D08 — Adaptive curated routes, modular architecture, and Inscription first 🔨

- Offer knowledge-ready, budget-stop, and maximum-skill targets. Use researched,
  profession-specific stopping points with an explanation. Show available price
  estimates; missing prices must not imply a cheap route. A hard gold budget is deferred.
- Use curated, tested routes adapting to actual skill, completed first crafts, known
  recipes, and user-selected branches. Prices may select approved alternatives, not
  invent untested routes. A universal optimizer remains parked in P02.
- Use Lua/native UI, saved snapshots, and a separately loadable guide module.
- User2026-11-29: the dashboard selects the character/profession; its guide action opens
  that exact scope. No guide character selector. `/ca guide` is current-character-only,
  with profession selection or an explicit argument such as `/ca guide inscription`.
- Revised design approved2026-11-29: **Route / Shopping** only; Knowledge-ready initially,
  Budget stop and Maximum skill plus a separate **First-craft Knowledge** route. Full first-
  craft completion requires validated catalogue/reward coverage and explicit unknown/locked
  opportunities, not just observed learned recipes. Relevant access guidance remains inline.
- Bare `/ca guide` opens the current character's sole supported learned profession, otherwise
  offers a current-character-only profession chooser; an explicit profession argument never
  inherits dashboard-alt scope. Preserve existing Profession-click → Details.
- Approved packaging direction: shared load-on-demand guide engine/UI plus one load-on-demand
  content addon per expansion, Midnight Inscription first. Future old/upcoming packs do not
  expand current dashboard rows or establish their API/content support. Concrete bridge/
  schema/TOC and runtime compatibility remain separately gated implementation details.
- User2026-11-29: investigative code unlikely to belong in production must live in
  `CraftArmy_Diagnostics` or a similar **development-only addon**, excluded from every
  production release package. GP01 uses a session-only `CraftArmy_GuideProbe` sibling to
  preserve existing diagnostics/schema/evidence; it is not a production guide dependency.
  Future release tooling must explicitly allowlist production addon folders and exclude
  development addons. No release archive/tooling or installation is authorized by this choice.
- **Inscription is the first complete guide**, chosen for the user's available test
  alts. This replaces the assistant's unaccepted Tailoring-first recommendation.
- Source: Round 2 recommendations 4/5 accepted and explicit answer 6, 2026-11-05.
- Refines D03/D05/D06; remaining resource policies: [Q02](docs/questions/Q02.md).
  Implementation-level architecture/testing preparation: [Q06](docs/questions/Q06.md).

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
- Recipe navigation and observed-result progression remain required. User2026-11-29 asks
  for a per-step manual Craft button if feasible, refining the earlier native-UI-only
  execution choice. Static API/native-source evidence is promising, not client permission/
  safety validation; no production action implementation or live craft is authorized.
- Revised design approved2026-11-29: feasibility-gated **Craft 1**, explicit reagent/resource
  allocation, default Concentration off, no queue/automatic retry. Initially hand order
  review/claim/craft/fulfill to native UI. A listing alone never reduces shopping demand;
  only explicit selection of a verified usable/claimed order permits a conditional variant,
  with fallback restored on order loss and actual progress observed separately.
- User2026-11-29 requests identifying observed crafting orders that meet a route step's
  purpose and may reduce player-supplied reagents. Availability/quality/reward eligibility,
  order navigation and correct material accounting remain feasibility-gated. Customer-bound
  output cannot replace an owned intermediate. No automatic crafting, order claiming/
  fulfillment, buying or Knowledge spending is authorized.
- Source: Round 3 answers 2–6, 2026-11-05. Replaces the earlier proposed per-route
  export-list naming scheme. Details/history: [Q07](docs/questions/Q07.md).

### D10 — Knowledge-bar accounting and archived snapshots 🔨

- Show each top-level tree and sub-branches against total spendable capacity, with Unspent
  KP separate and branch/node breakdown available. Free/automatic unlock ranks must not be
  misrepresented as currency spent; unlock costs and spend currency are different evidence.
- Retain retired-alt/unlearned-profession observations as archives, exclude them from active
  totals/attention and allow confirmed manual deletion. Relearning needs a fresh scan, not
  assumed old progression. Authoritative roster absence/automatic unlearning remains unsupported;
  nil/transient missing data does not retire or erase a snapshot.
- Evidence-gated native-rank-reconciled policy permits observed native totals after complete,
  unstaged same-scan metadata and profession-wide shared-spend reconciliation. This is not
  universal all-rank cost proof. Missing/ambiguous/mismatching inputs retain coherent stale
  totals or unknown; zero rank alone does not establish locked state.
- The original Inscription-only gate was superseded by exact crafting identity/currency
  resolution and later verified gathering activation, preserving coordinated raw/generation
  attribution and failed-attempt history. Inscription3902 is not a universal currency;
  positive auxiliary balances are not Unspent KP. Details remains separately Inscription-only.
- Focused value/behavior agreement does not resolve all-rank costs, broad API coverage or
  base-versus-enchant stat attribution. Keep observed labels/IDs/amounts separate and never guess.
- Sources: Round3/2026-11-05, K2/2026-11-06, K09/2026-11-16, P01–P03/2026-11-19.
  [Q05](docs/questions/Q05.md), [Q03](docs/questions/Q03.md),
  [gathering evidence](docs/dashboard/gathering-native-evidence.md),
  [original decision text](docs/decisions/requirements-2026-11-22.md).

### D11 — Bounded knowledge-source coverage 🔨

- Include actionable one-time knowledge sources alongside crafting steps and explain
  how recurring sources are unlocked.
- Track completion where reliably observable. Unknown completion is not incomplete.
- Distinguish knowledge earned now from future knowledge access unlocked.
- User2026-11-29: keep relevant guidance/first-craft acquisition within route options,
  not a dedicated Knowledge tab or general acquisition manager. Other addons may cover
  broader acquisition. Possible weekly-source dashboard column(s) are future separate
  design work, not a current dashboard/weekly-tracker implementation request.
- Defer a full weekly checklist/reset tracker; see [P03](docs/parking-lot/P03.md).
- Source: user accepted Round 4 recommendation 1, 2026-11-05.
- Refines D03/D06/D08; history: [Q08](docs/questions/Q08.md).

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
- Refines D08/D09; histories: [Q09](docs/questions/Q09.md), [Q10](docs/questions/Q10.md).

### D13 — Meaningful, efficient tests through one maintained runner 🔨

- Use pinned, development-only **LuaUnit 3.5**, vendored with licence/provenance under
  `tests/vendor/`; evolve `tools/run_validation.py`, not task-specific execution wrappers.
  Automatic discovery plus one reviewed component/dependency map selects affected tests,
  including dependents. Explain selections; unmapped code blocks for primary clarification.
- Profiles: `affected`, `unit`, `integration`, `full` (unit/integration plus routine static
  checks), and `extended`. Implementer runs relevant tests; primary runs the complete normal
  gate on the finished candidate and again after corrections, with mapped high-risk extended
  checks. Interim foundation verification is not final redesign acceptance.
- Targets, not measured claims or cutoffs: affected units <=10s, all units <=60s, normal
  primary full gate <=5min. Report/optimize overruns without silently dropping protection.
  Consolidation/replacement needs a behavior/risk map and review evidence; assertion-count
  parity is not required. Small behavior-preserving production extractions need scoped tasks.
- Prefer minimal fixtures, fresh mutable state, deterministic clocks/events, focused
  assertions, reliable cleanup and meaningful negative/fault-sensitivity cases. Avoid expensive
  discovery, repeated whole-addon setup, substring extraction/private-binding coupling and
  routine debug-hook instrumentation. Keep extended stress protection for mapped risks.
- Prefer tests of maintained code behavior over project-setup snapshots. Tool configuration
  may evolve: do not require fixed ignore patterns, configuration text/layout or formatting
  options merely to keep regressions green. Test relevant discovery/selection/failure behavior;
  ordinary lint/style remain validation tools. Retain separately justified dependency integrity
  and execution-safety checks; this is not blanket retirement authority for setup protections.
- Production `CraftArmy` must contain no code solely for testing/validation; retain genuine
  runtime safety and saved-data checks. Move pure selftests to host profiles; justified real-
  client checks belong in optional development-only `CraftArmy_Tests` (proposed `/catest`),
  explicitly enabled/invoked, never autorun. No production forwarding stub/test-only API or
  framework dependency. Leave Diagnostics and GuideProbe functionality/selftests intact.
- No new agent/skill is needed. Use existing implementer/verifier roles. Existing instruction
  edits require separately approved exact wording; the first foundation scope excludes them.
- Source: three-round testing interview and user start/resume authorization; first-checkpoint
  manifest explicitly approved2026-12-04. [Strategy/evidence](docs/references/testing-redesign.md),
  [testing handbook](docs/testing.md), [current execution contract](TASKS.md#tr01--testing-foundation).

## Open questions

- **Q03 — Target-client API feasibility** → [thread](docs/questions/Q03.md)
- **Q04 — Auctionator capabilities and export safeguards** → [thread](docs/questions/Q04.md)
- **Q06 — Implementation tooling and handoff preparation (product architecture settled)** → [thread](docs/questions/Q06.md)

## Parking lot

- **P01 — Cross-account or cross-computer synchronization** → [thread](docs/parking-lot/P01.md)
- **P02 — General-purpose optimal-route solver** → [thread](docs/parking-lot/P02.md)
- **P03 — Full weekly knowledge checklist/reset tracker** → [thread](docs/parking-lot/P03.md)

## Session log

Sessions **1–9 archived** → [session index](docs/sessions/README.md), under the previously
approved one-time exception. No numbered session is being evicted, added or renumbered here;
the next number remains10 and future policy retains the latest **three** numbered sessions
inline. The three new delivery-chronology records are unnumbered history, not invented sessions.

### Legacy section navigation

Existing PLAN anchors remain as compact aliases to their preserved source records:

| Preserved sections | Historical record |
| --- | --- |
| <a id="u05--dashboard-colors-controls-and-flat-window-2026-11-16"></a><a id="u01--concise-tooltips-with-opt-in-diagnostics-approved-2026-11-07"></a><a id="u02--named-branch-only-tree-hovers-fewer-default-tooltips-2026-11-08"></a><a id="knowledge-benefits-and-recipe-unlocks--product-direction-accepted-2026-11-09"></a><a id="u04--wider-flat-knowledge-bars-and-hierarchical-hovers-2026-11-09"></a>D07 historical sections | [History](docs/decisions/D07-history.md) |
| <a id="session-1--2026-11-05"></a>Session 1 historical sections | [History](docs/sessions/session-01.md) |
| <a id="session-2--2026-11-05--design-grill-complete-four-rounds"></a><a id="round-2-recorded"></a><a id="round-3-recorded"></a><a id="read-only-research-returned"></a><a id="round-4-recorded--product-design-pass-complete"></a>Session 2 historical sections | [History](docs/sessions/session-02.md) |
| <a id="session-3--2026-11-05--api-feasibility-task-preparation"></a>Session 3 historical sections | [History](docs/sessions/session-03.md) |
| <a id="session-4--2026-11-05--t01-implementation-authorized"></a><a id="t01-delivery-and-review"></a><a id="first-user-run-client-evidence"></a>Session 4 historical sections | [History](docs/sessions/session-04.md) |
| <a id="session-5--2026-11-05--t01-capture-correction-approved"></a><a id="r1-delivery-and-review"></a><a id="r1-user-validation-received"></a><a id="targeted-moxieenchant-clarification"></a><a id="positive-enchant-observation"></a><a id="numeric-enchant-mapping-confirmed"></a>Session 5 historical sections | [History](docs/sessions/session-05.md) |
| <a id="session-6--2026-11-05--dashboard-mvp-contract-preparation"></a>Session 6 historical sections | [History](docs/sessions/session-06.md) |
| <a id="session-7--2026-11-05--t02-implementation-authorized"></a><a id="t02-initial-delivery-and-correctness-review"></a><a id="t02-corrections-reviewed-controlled-client-testing-next"></a><a id="single-letter-stat-refinement-delivered"></a><a id="first-user-run-t02-fixture-result"></a><a id="numeric-rejection-cause-reproduced-in-client"></a><a id="native-aware-numeric-correction-delivered"></a><a id="r4-user-fixtures-pass-live-dashboard-comparison-next"></a><a id="first-live-inscription-row-observed"></a><a id="inscription-native-ui-comparison-confirmed--2026-11-06"></a><a id="tool-item-text-corroborated--2026-11-06"></a><a id="craftarmy-tool-tooltip-confirmed--2026-11-06"></a><a id="reload-snapshot-retention-confirmed--2026-11-06"></a><a id="two-character-rows-retained--2026-11-06"></a>Session 7 historical sections | [History](docs/sessions/session-07.md) |
| <a id="session-8--2026-11-06--compact-ui-polish-approved"></a><a id="r5-compact-polish-delivered-and-statically-reviewed"></a><a id="r5-user-fixtures-pass"></a><a id="r5-native-screenshots-validate-two-row-presentation"></a><a id="r5-native-filter-sizing-confirmed"></a>Session 8 historical sections | [History](docs/sessions/session-08.md) |
| <a id="session-9--2026-11-06--further-table-iteration-requested"></a><a id="table-iteration-display-choices-settled"></a><a id="r6-table-revision-delivered-and-reviewed"></a><a id="r6-user-fixture-failure-test-identity-setup"></a><a id="r6a-fixture-correction-reviewed"></a><a id="r6a-user-fixture-gate-clears"></a><a id="revised-native-table-and-dropdown-observed"></a><a id="table-pass-accepted-inscription-knowledge-investigation-resumed"></a><a id="inscription-first-root-evidence-unlock-and-spend-entries-distinguished"></a><a id="blueprints-native030-confirmed"></a><a id="inscription-costcurrency-sample-received"></a><a id="read-only-full-tree-knowledgecheck-approved"></a><a id="k1-evidence-command-delivered-and-static-reviewed"></a><a id="k1-user-fixtures-pass"></a><a id="full-inscription-evidence-capture-received"></a><a id="k2-guarded-inscription-bars-authorized"></a><a id="k2-correction-delivered-and-static-reviewed"></a><a id="k2-assertions-pass-client-selftest-responsiveness-correction"></a><a id="k3-responsive-test-runner-deliveredstatic-pass"></a><a id="k3-native-diagnostic-stop-isolates-case42"></a><a id="k3a-r5-checkpoints-static-reviewed"></a><a id="k3a-reaches62-cases-maximum-report-unit-needs-deeper-slicing"></a><a id="resumable-read-only-report-refactor-approved"></a><a id="k3b-resumable-report-jobs-deliveredstatic-reviewed"></a><a id="k3b-client-progresses66123-grouped-command-fixture-refinement"></a><a id="k3c-command-fixture-checkpoint-refinement-static-reviewed"></a><a id="k3c-client-reaches79123-case80-setup-checkpoint-correction"></a><a id="k3d-case80-setup-correction-static-reviewed"></a><a id="latest-client-stop64123-protected-command-fixture-refinement"></a><a id="k3e-protected-command-scopes-static-reviewed"></a><a id="client-reaches81123-scanreload-fixture-grouping-correction"></a><a id="k3f-scanreload-fixtures-static-reviewed"></a><a id="k3f-isolates-final-synchronous-scan-broader-scope-decision-pending"></a><a id="broader-scan-performance-investigationfix-approved-measure-first"></a><a id="k4-stage-measurement-deliveredstatic-reviewed"></a><a id="local-lua51-now-available-complete-fixture-execution-pass"></a><a id="native-measurement-run-stopsbeforescan-atcase51"></a><a id="k4a-guarded-report-groups-reviewed-and-locally-executed"></a><a id="native-stages-measured-core-allocationowned-merge-correction-settled"></a><a id="k5-core-correction-deliveredreviewed-native-performance-pending"></a><a id="k5-native-improves30-residualprotected-call-optimization-settled"></a><a id="k6-protected-numeric-walks-deliveredreviewed"></a><a id="k6-native-advances86149-conservative-overbudget-rejection-next"></a><a id="k7-conservative-rejection-deliveredreviewed"></a><a id="approved-validation-policy-local-stress-suites--focused-wow-checks--2026-11-07"></a><a id="v01-first-focused-observation--2026-11-07"></a>Session 9 historical sections | [History](docs/sessions/session-09.md) |

## Relocated / detailed material

- [Polish/sign-off chronology](docs/sessions/dashboard-polish-2026-11-17-18.md),
  [profession/refresh chronology](docs/sessions/profession-refresh-2026-11-18-20.md),
  [performance chronology](docs/sessions/dashboard-performance-2026-11-20-22.md).
- All original D01–D12 text → [requirements snapshot](docs/decisions/requirements-2026-11-22.md);
  previous header/navigation/footer → [snapshot](docs/references/archive/PLAN-status-navigation-2026-11-22.md).
- [Design/roadmap](docs/design.md), [decision histories](docs/decisions/README.md),
  [questions](docs/questions/), [parking lot](docs/parking-lot/),
  [sessions](docs/sessions/README.md), [task history](docs/tasks/README.md),
  [validation/recovery](docs/references/validation-and-recovery.md).
- [Maintenance Config/ledger](docs/rebalance-log.md) supplies current PLAN warnings:
  **5000words OR40960bytes**; TASKS has its own settings. Warnings propose maintenance,
  never automatic moves/hard caps. Three-session retention is unchanged; no new cooling rule.

Retain full local correctness/stress coverage with focused user-run normal-use/API/snapshot
checks. Never raise limits, reduce coverage or relabel incomplete/native/denied evidence.
Implementation, independent review, PRIMARY acceptance and release are distinct gates.
No new implementation, install/private-data access, Git/publication, agent configuration or
AGENTS/TASKS edits follow from this docs-only rebalance. Original text and link meanings are
preserved behind the approved pointers; current execution/recovery state stays in TASKS.
