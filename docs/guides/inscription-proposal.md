# Midnight Inscription guide — approach and UI proposal

**Status: REVISED DESIGN APPROVED / feasibility and execution gates pending.** 2026-11-29.
User: **“Yes, that looks better.”** Approval covers the revised interaction/route/packaging
direction and preparing the first bounded feasibility contract, not implementing it.
No guide source, installation, live craft/order/export action or publication is authorized.

Revision context: user rejects the duplicate character selector and dedicated Knowledge
tab, requests feasibility checks for direct manual crafting and useful crafting orders,
and asks for future previous/upcoming-expansion guide integration. The initial three-tab
proposal is superseded here; revised defaults, first-craft route and expansion-pack direction
are now approved as design. Candidate API/schema details and feasibility-dependent actions
remain unverified. Scope for recording approval/preparing G01 stays the same three planning files.

## Purpose and confirmed boundaries

Help an existing or newly leveled scribe answer **“What should I do next, why, and what
do I need?”** Deliver one complete Midnight Inscription guide before other professions.
The dashboard is sufficiently responsive for now; revisit performance only if it becomes
a problem again. The separate standalone Lua-process crash investigation remains deferred.

[PLAN D03/D05/D06/D08/D09/D11/D12](../../PLAN.md#decisions) governs the guide:

- Three targets: Knowledge-ready, profession-specific Budget stop, Maximum skill.
- Curated, validated routes adapt to observed skill, recipes, remaining first crafts and
  explicitly selected branches. Prices choose tested alternatives, never generate routes.
- Unlock Knowledge activities first, then affordable first crafts. Preserve the intended
  specialization build; no required investment in the default route. Expensive options are
  separate, not silently included in “affordable.”
- No default Concentration spending. Moxie-priced recipe branches require explicit opt-in.
  All purchases, crafts, training and Knowledge spending remain manual.
- Include actionable one-time Knowledge sources and recurring-source unlock guidance;
  keep relevant guidance within routes, not a dedicated Knowledge tab. First-craft Knowledge
  belongs in route options. Weekly Knowledge columns are a possible future dashboard feature,
  not current guide work; other addons may handle broader acquisition tracking.
- Dashboard selection determines the guide's character/profession; no guide character picker.
  `/ca guide` is current-character-only, with profession disambiguation when necessary.
- Investigate explicit manual Craft buttons and order opportunities before promising support;
  no automatic crafting, order claiming/fulfillment, buying or Knowledge spending.
- Bags and personal bank are the default stock scope; Warband bank is opt-in. Deduct only
  reliably observed usable stock, never other alts' bags/banks automatically.
- One optional Auctionator list named `CraftArmy`, preview/confirmation, collision safety
  and copyable fallback. Internal quantities and qualities remain authoritative.
- Unknown is not zero, unavailable, completed, incomplete or N/A. Preserve good observations
  through failures; distinguish saved evidence, projections and user choices.

## Approved route approach

### Targets and default

Start with **Knowledge-ready** on first use, then remember the selected route per character,
expansion-profession and generation. The Route selector offers the three leveling goals
below, plus the separate **First-craft Knowledge** route. Internally distinguish
skill/access goals from first-craft completion rather than treating them as one skill bar.
Selecting another route previews consequences before any optional branch changes. These
share an adaptive engine, not unrelated static shopping lists.

| Target | Route intention | Completion meaning |
| --- | --- | --- |
| Knowledge-ready | Reach validated thresholds/access for Knowledge activities; identify accessible first crafts and sources. | Required access gates observed satisfied; not all Knowledge collected. |
| Budget stop | Continue through the curated efficient leveling segment before a researched cost/access jump. | Validated profession-specific breakpoint reached, with rationale. |
| Maximum skill | Continue toward the observed current cap using validated available branches. | Base profession skill reaches its verified cap; not a completed specialization tree. |
| First-craft Knowledge | Work through remaining first-craft Knowledge opportunities, including at maximum skill. | All verified applicable first-craft rewards completed; unknown/locked opportunities remain explicit, not silently omitted. |

Interleave useful affordable first crafts in leveling routes. Recommend the separate
First-craft Knowledge route for a deliberate completion pass, rather than forcing every
costly first craft into Budget stop. A full-completion claim requires a validated recipe/
reward catalogue and deduplication of recipes/variants sharing one reward; merely knowing
some recipes is not complete coverage. Unknown/unlearned/locked recipes are separate states.
Resource/build-dependent first crafts remain optional explicit branches with consequences;
the route cannot promise full completion while excluding required branches. Ordinary
leveling remains usable if this additional catalogue/route is not yet validated.

Targets can coincide. No numeric breakpoint, recipe ID, reward, reagent count, price or
skill-up probability is established by this proposal. Research must settle the budget
breakpoint and defensible affordable/expensive classification before the route is approved.
Without prices, the curated recommendation remains available with **Cost unknown**, not
“cheapest.” A priced subtotal with missing items is not a total-cost estimate.

### Route composition and adaptation

Represent the route as ordered blocks with explicit prerequisite dependencies:

1. Establish current profession/recipe observations and explain missing prerequisites.
2. Train/acquire required recipes and produce required intermediates.
3. Reach Knowledge-access thresholds, interleaving eligible first crafts where validated.
4. Include relevant access/source instructions inline; first-craft work is a route step.
5. Continue to Budget stop or Maximum skill when selected and feasible.

Each step records stable identity, purpose, prerequisites, applicability, recipe/source,
craft count or estimated range, base-skill band, first-craft evidence, resource/quality
requirements, deterministic outputs, approved alternatives and validation provenance.
Unavailable orders, cooldowns or specializations must not be treated as available inputs.

Re-evaluate the remaining route after coherent observed skill, learning, first-craft,
inventory or committed-specialization changes. Invalidate/coalesce work rather than poll
or rebuild every frame. A transient read failure retains last-known evidence as historical;
it cannot make a previous craft appear uncrafted. Never mark a craft complete on recipe
selection or a craft-request event alone. Variable skill-ups remain estimates, and actual
progress reduces/replaces estimates without rewriting observed facts.

Prices may suggest a cheaper validated alternative. **Proposed stability rule:** keep the
current block/reagent choice stable until the player chooses the suggested alternative;
disclose changed materials/costs and invalidate any old export preview. No silent shopping
list changes or external exports from passive price updates.

When default resource/build constraints prevent a target, show **Blocked by …**, identify
the prerequisite and offer only validated alternatives. Never silently enable Concentration,
Moxie spending or specialization investment. Optional premium-output alternatives are explicit.

## Approved UI direction

### Entry and window

- The dashboard is the character/profession selector. Enable **Open guide** for the selected
  supported profession row; pass its GUID, profession generation and expansion scope.
  A disabled button explains no row/no supported guide; do not guess from the last row.
  Offline/archived selections open saved planning for that exact scope.
- No guide character selector. The header displays a fixed character/profession label.
  **Back to dashboard** lets the player choose another row; it does not trigger a scan.
- `/ca guide inscription` opens Inscription for the logged-in character only; never use
  the dashboard's selected alt or an old remembered character. Recommend also supporting
  bare `/ca guide`: open the sole supported learned profession, otherwise offer a small
  current-character-only profession chooser. No supported learned guide gives an explanatory
  empty state; unknown profession presence is not confirmed absence. Validate command aliases.
- Preserve Profession-click → existing Inscription Details. No Details redesign or
  dashboard column/tooltip/scrolling change is included.
- Open a separate draggable, resizable native window, initially about **960 × 620 UI
  units**, fitted to the screen. Reuse flat dark styling, subdued borders and packaged icon.
  Exact minimum dimensions/scaling need client validation, not a pixel-perfect promise.
- Header: fixed character/realm/profession, expansion, selected route, base skill/cap and
  observation age. Two tabs: **Route | Shopping**. Remember tab/step/route, not stale live
  status. Future expansion selection changes guide content only, never the character.

### Route tab — primary view

```text
+----------------------------------------------------------------------------------+
| CraftArmy — Inscription Guide                                                [X] |
| Name — Realm · Inscription · Midnight                        Skill: saved / cap    |
| Route [Knowledge-ready v]    [Route] [Shopping]                [Refresh guide]      |
+-----------------------------+----------------------------------------------------+
| ROUTE                       | SELECTED STEP                                      |
| Access milestones           | Recipe or action name                              |
|   Complete / Ready / ?       | Why: unlock access / first craft / skill gain      |
| Crafting blocks             | Prerequisites and observed eligibility             |
| > Next recommended block    | Craft count / estimated range; required quality    |
| Later work                  | Materials: Required / Verified owned / Shortfall   |
|   Locked — reason           | Expected skill and Knowledge, separately labelled  |
| Optional branches           | Cost estimate, price coverage and source age       |
|   Moxie / build investment  | [Craft 1*] [Open recipe] [View materials]             |
|                            | Matching orders: supplied reagents / your cost     |
|                            | [Review order*] [Alternatives]                     |
+-----------------------------+----------------------------------------------------+
| Progress: observed complete / required; unknown gates separate. [Back to dashboard]|
+----------------------------------------------------------------------------------+
```

Wireframe values are placeholders, not actual route data or an implemented screenshot.
Use a roughly one-third route list and two-thirds detail pane; wrap/localize long names.
Reuse/recycle visible rows, wheel/scrollbar navigation and preserve selection/scroll after
updates. Collapsible blocks keep future work discoverable without a wall of instructions.
Select a step to inspect it; **Open recipe** navigates without crafting. Each craftable
route step may expose **Craft 1** (the selected step's detail pane is the main action area).
Starred actions are feasibility-gated proposals, not working UI. Nonrecipe steps instead
show trainer/vendor/location/unlock instructions.
Recipe navigation must be validated alongside an open Blizzard profession window; position
and resizing should permit both windows to remain usable. Do not reposition Blizzard UI.

Step states use text/icons as well as color: **Complete, Ready, Missing prerequisites,
Unknown, Optional, Skipped by you**. Historical evidence adds a saved/stale label, not a
fresh Ready claim. Selecting a blocked step explains it rather than hiding it.

Show craft counts and skill progress separately from Knowledge earned/access unlocked.
No universal completion percentage that counts unknown gates as incomplete or promises
estimated future Knowledge. Optional sources do not prevent an access target from being met.
Hiding/skipping an optional action is a user preference, never observed completion or a
way to satisfy a required prerequisite. Required blocked/unknown work remains visible.

**Refresh guide** is scoped to the current player's own ready selected expansion-profession,
out of combat, with a bounded cancellable capture and progress text. If the profession UI
is closed, ask the player to open it. Browsing another character, an archive or a saved
view never triggers collection. Normal eligible own-profession events may refresh guide
observations after the initial coherent capture; no forced background scans.

| Context/state | Visible behavior and available actions |
| --- | --- |
| No guide observation yet | Explain opening own Midnight Inscription; show reference route, not invented progress. |
| Current scribe, profession closed/not ready | Saved planning visible; Craft disabled. Open recipe may request native navigation where supported; capture/craft waits for verified matching context. |
| Capture running/interrupted | Show bounded progress/cancel; retain coherent previous results, never partial fresh completion. |
| Offline or archived scribe | Saved planning/projected shopping/copy only; live Refresh, Craft, Open recipe, order queries/actions and Auctionator export disabled. |
| Required gate unknown/blocked | Explain missing evidence/prerequisite and next safe action; no assumed failure/completion. |
| Guide addon missing/disabled/load failure | Explain unavailability; dashboard and existing Details continue normally. |
| Unverified content / proven incompatibility | Validation-date warning / block affected steps and dependent demand, respectively. |

### Knowledge belongs in routes, not a third tab

Give relevant steps a **First craft: reward available / earned / unknown** line and keep
observed earned Knowledge separate from possible future rewards and access unlocked.
Knowledge-ready contains necessary access instructions; the First-craft Knowledge
route handles the completion-oriented pass. Neither creates a full general acquisition
tracker. Relevant one-time source instructions may appear inline, with verified rewards/
completion only; unobservable completion remains unknown or explicitly **Noted by you**.

Weekly Knowledge tracking is outside this guide. A possible future dashboard column/set
of columns remains deferred and needs separate design/approval; no integration with another
addon is assumed. Removing the tab does not remove Knowledge-first leveling or invent source
completion. The existing general Details redesign remains parked; first-craft catalogue
work is approved narrowly for route coverage rather than all specialization benefits.

### Manual Craft button — approved guardrails, runtime feasibility pending

**Static-source result: plausible, not target-client validated.** The pinned API and native
UI expose an explicit craft call with recipe/count/reagents/level/order/Concentration inputs.
Native ordinary crafting invokes this from a click handler through a transaction. This
supports investigating a real guide Craft button, not only a recipe-opening shortcut.
It does not establish addon-call/hardware-event/taint restrictions or runtime readiness.

Recommended initial behavior: **one deliberate click → one craft**, not Craft all or an
automatically advancing execution queue. Before the click and immediately at dispatch:

- Require logged-in GUID and active generation to match, own ready profession/expansion,
  out of combat, correct recipe/variant, learned/usable state and any station/cooldown gates.
- Freeze and show the exact reagent allocation/qualities and resource consequences;
  verify currently usable stock, not merely a saved shopping deduction. No silent premium
  material substitution, finishing reagent addition or automatic allocation from another UI.
- Explicitly disable Concentration under the default policy, including when a native form
  previously had it selected. Do not inherit a stale native transaction or bypass warnings.
- Disable while a craft is pending; wait for coherent result/skill/first-craft observations.
  A request/begin event alone is not success. Never retry a failed craft automatically.
- Recrafts, salvage/enchant targets, dependent reagents and orders may require distinct APIs/
  confirmations. Enable only validated types; use native Open recipe/Review order otherwise.

The feasibility contract must prove correct allocation, no unwanted spending, hardware/
taint behavior, cancelled/interrupted crafts, source drift and result attribution before
enabling a production button. No live craft is authorized by this research. Proposed order
support initially hands claim/craft/fulfill to native UI; a local Craft button must never
silently turn into an order claim or fulfillment action.

### Crafting orders — opportunities beside the matching step

**Static-source result: matching and supplied-reagent accounting have API support; exact
runtime availability, navigation, reward eligibility and completeness remain unverified.**
Show a compact **Matching orders** section in the step pane, not a separate order manager.
Consider observed public, guild, personal and NPC/Patron orders where supported. Offer a
user-initiated **Check orders** only in a verified own-character order context; otherwise
say **Orders not checked — visit/open crafting orders**, not “no orders.” Honor throttles,
pagination, query filters, result freshness and server failures; no whole-account polling.
Cached offline information is historical and never current availability.

An order is a candidate only when its canonical recipe/variant and validated effects meet
the step's actual goal, not merely a similar item name:

- Skill-up or first-craft steps may be served by an eligible order, but credit/rank/recraft
  semantics must be checked. No guaranteed skill gain for uncertain skill-up bands.
- **Orders deliver output to the customer.** They cannot replace production of an intermediate
  or a required retained item used by later route steps. Keep that demand intact.
- Check learned recipe, order state/expiration/claim limits, required output quality and
  whether the current character meets it without Concentration or unapproved investment.
- Compute customer-supplied quantities/qualities separately from the player's reagents and
  missing stock. A summary “all/some reagents” flag is not sufficient detailed accounting.
- Show **Your reagents / supplied reagents / estimated material cost / commission separately**.
  Unknown price or reagent/quality data means unknown savings, not “free” or “best.”
  Do not turn a commission/reward into a deduction from material quantities.
- Recommend an opportunity; let the player **Review order** in native UI (exact navigation
  feasibility-gated). No automatic claim, release, craft, fulfill or communication.

Keep baseline shopping unchanged merely because a public/Patron listing exists. After
explicit selection and a verified claimed/usable order, preview the order-backed variant's
player-supplied demand for only the steps it can replace. Label it conditional, invalidate
stale exports, and restore fallback demand if the order expires/releases/becomes unavailable.
Only observed progress actually completes route steps. Never count one order/reward twice or
add customer-supplied stock to the player's inventory. Route completion and native order
fulfillment are separate states; do not encourage abandoning a claimed customer order.

### Shopping tab

```text
| Scope [Remaining target v]  (alternative: Next block)                             |
| Stock: Bags + personal bank   [ ] Include Warband bank                            |
| [ ] Include separately shown skill-up contingency                                |
| Item / required quality | Expected | Buffer | Verified owned | Shortfall | Cost    |
| Auction House materials …                                                       |
| Vendor materials / currencies / other acquisition gates …                        |
| Known-price subtotal; unpriced items; stock/price observation times               |
| [Preview Auctionator export] [Copy shopping text]                                 |
```

Net the selected remaining dependency graph, not a level-one list. Expand craft-made
intermediates in dependency order, round up deterministic batch outputs and deduct usable
owned intermediates before expanding raw inputs. A buy-intermediate alternative replaces
its raw-input demand; never charge both. Allocate each physical stock pool once across
the plan's competing consumers; keep quality and binding/usability constraints explicit.
Do not assume random Multicraft/Resourcefulness savings or guaranteed uncertain skill-ups.
Expected quantities and an optional contingency remain separate, including in export.
An explicitly selected order-backed variant shows customer-supplied quantities separately;
only the player's remaining contribution enters its conditional shopping/export preview.
The baseline self-craft plan remains available and must not share-count those supplied items.

For unknown bank stock, show verified bags and **Bank unknown — check stock** rather than
a fake zero or exact “buy” quantity. Offer a clearly labelled conservative shortfall based
only on verified usable stock; exporting that estimate requires explicit acknowledgement
that unknown holdings may cause overbuying. Historical offline lists are projections with
their observation basis; they cannot assert current purchase needs. Known-incompatible
dependent demand is excluded/blocked, not exported as a complete target list. Any partial
unaffected-block export must be explicitly selected and labelled with its narrower scope.

One selected shopping plan at a time: no combined multi-alt procurement or automatic
cross-plan reservation claims. Warband stock is not repeatedly summed with overlapping
count APIs. It must have verified scope/freshness and be allocated once within the selected
plan. Switching plans rebuilds a preview; it does not reserve physical stock or mutate
the external list. Cross-plan shared-stock reservations would require a separate design.

Export preview includes character/target/scope, expected and selected buffer quantities,
stock limitations, missing costs, exact quality requirements and any lost external fidelity.
It says **“Create/replace the CraftArmy list; other lists unchanged.”**

- Confirmation is required for every export, including replacement across characters.
- A pre-existing list named `CraftArmy` is not automatically owned. An unknown/colliding
  list, unverifiable ownership or unsafe replacement blocks export; offer copyable text.
  Do not silently take over or write Auctionator's internal SavedVariables.
- Verify supported public API, ownership/readback and failure semantics before enabling
  replacement. Prepare/validate the entire payload before mutation, detect partial failure,
  and do not report success without verified outcome. Do not promise unsupported atomicity.
- Changes to route/stock/options invalidate a stale preview before confirmation.
- Auctionator missing/unsupported: keep internal planning and copyable fallback usable.
  No auto-search, temporary second list, automatic buying or automatic re-export.

## Architecture direction and candidate implementation details

Recommend a load-on-demand **`CraftArmy_Guides`** shared engine/UI depending on CraftArmy,
plus a load-on-demand **`CraftArmy_Guides_Midnight`** content pack depending on that engine.
Future packs follow the same expansion boundary; do not duplicate the engine per pack.
No guide content bundle loads at dashboard login. No backend or API credentials.

| Component | Responsibility |
| --- | --- |
| Small base-addon bridge | Launch guide; provide selected GUID/profession generation, safe snapshot reads and invalidation tokens/notifications. No raw mutable DB access. |
| Guide observations/adapters | Own-character recipe/first-craft/inventory and contextual order observations; readiness, freshness, scopes and event coalescing. |
| Expansion content packs | Versioned profession blocks, prerequisites, capabilities, alternatives, source/build/date evidence and compatibility status; Midnight Inscription first. |
| Pure route/material model | Deterministic eligibility/dependencies, remaining steps, quality-aware stock allocation, intermediate math and estimates. No client calls or writes. |
| Guide UI/controller | Dashboard-bound scope, prepared views, bounded lists, route/expansion choices, capture progress, validated manual actions and frozen previews. |
| Auctionator adapter | Capability-gated prices/export/readback using validated public interfaces; optional dependency. |
| Separate guide persistence | Proposed `CraftArmyGuidesDB`: observations/choices keyed by GUID, expansion identity/skill-line, generation, stable route/step IDs and content version. Preserve base snapshots untouched. |

### Expansion packaging tradeoff and integration

| Option | Benefit | Cost / recommendation |
| --- | --- | --- |
| All expansion Lua content inside the guide addon | Simplest initial folder/TOC/installation. | Loading that addon executes all listed expansion files; internal tables/folders alone are not engine-level lazy loading. Fine for one small pack, less attractive as history/future content grows. |
| Shared engine + one load-on-demand addon per expansion | Load only requested installed content; optional old packs and independent validation/versioning; future data does not bloat the base dashboard. | Extra addon folders, registration and engine/content compatibility checks. Recommended boundary given requested future scope. |
| One addon per profession per expansion | Very fine-grained loading. | Unnecessary initial folder/manifest/version overhead. Not recommended without measured need. |

Ship/implement only the Midnight pack first. All professions within an expansion can share
its pack; adding older/upcoming expansions is future work, not current coverage or guessed
IDs. Separate addon folders need not mean separate downloads; eventual release packaging
is a later decision. Lua addon loading is normally session-resident: lazy loading delays
allocation, it is not a promise to unload a visited expansion when switching away.

Use a small installed-pack catalogue/metadata manifest for discovery without loading every
pack. Engine loads first, then the requested pack registers validated data against a
versioned engine contract. Missing/disabled/failed/incompatible packs produce an explanation,
not a fallback to the wrong expansion. No circular dependencies or base-addon dependency
on every optional pack. Exact TOC metadata/interface and loader contract need approved testing.

With more than one supported installed expansion pack, show an **Expansion** selector for
the fixed dashboard-selected character/profession; with Midnight only, show its label, not
a redundant dropdown. Default to the row's explicit expansion. Command launch defaults to current
expansion unless explicitly selected; propose a future expansion argument only when more
packs exist, keeping `/ca guide inscription` unambiguous today. No cross-character picker.
An older expansion without observations can expose reference planning, not invented progress;
supporting its live collection is separate adapter work. Do not expand the dashboard's
current-expansion row scope just to host guide packs.

Pack capabilities describe applicable mechanics (Knowledge, first crafts, orders, quality,
Concentration, profession caps), rather than assuming every expansion has Midnight systems.
Only verified nonapplicability becomes N/A; missing evidence stays unknown. Keep locale,
recipe identity, progression and caches isolated by expansion/profession/content version.
Upcoming/pre-release packs are opt-in and visibly provisional, with actions disabled where
capability/client compatibility is not established. They cannot overwrite live observations
or become the default merely by having a larger expansion ID. Newer client build alone
still does not prove an existing route incompatible.

Reuse validated identity and guarded-context concepts from `Data.lua`/`Collectors.lua`,
safe snapshot access from `Storage.lua`, and prepared display patterns from `ViewModel.lua`.
The core namespace is addon-local today; a narrow explicit bridge is new work, not an
existing public interface. Existing Details captures perk descriptions/states and explicitly
does **not** check recipe learning (`Details.lua`); do not infer usable recipes from it.
The current collector event list does not implement guide inventory/first-craft tracking.

Keep guide observations independently timestamped, with attempted-read status and preserved
last success. Store compact active-guide facts, not full recipe dumps per alt or event logs.
Handle archived/relearned professions without reusing obsolete live progress. Data upgrades
map stable step/branch IDs; never silently reset choices, observations or underlying saves.
Incompatible guide persistence fails safely without blocking the base addon. Exact bridge,
schema/migration and source/test manifests belong in an approved implementation contract.

Inactive guides add no route/inventory work to dashboard scrolling or startup. Build/capture
work is cancellable, guarded against changed character/profession/source and frame-bounded;
close/combat/load failure preserves prior coherent data. Do not promise native latency from
local mocks. A content build mismatch warns with validation date; demonstrated incompatibility
blocks affected steps/dependent shopping only, leaving dashboard/unaffected content usable.

## Feasibility and content gates

These are research/target-client checks, not product questions for the user to solve:

1. Current client/build and recipe navigation/readiness, known/unlearned/unknown recipes,
   first-craft eligibility/completion, schematic identities/quality/output amounts and actual
   skill changes. Validate event behavior and interrupted/burst observations.
2. Bags/personal/reagent/Warband-bank count scopes, overlap, usability, invalidation and
   off-bank cache reliability. Missing data must not imply zero.
3. Inscription route facts: attainable milestones, affordable/expensive rationale, training,
   currencies/reputation/build/order/cooldown gates, deterministic intermediates, uncertain
   skill-up estimates and sources/rewards/completion detection.
4. Direct click-to-craft restrictions and exact allocations/Concentration control; order
   query/navigation/readiness/coverage, supplied-reagent mapping and goal equivalence.
   Native UI helper methods are implementation details, not stable public integration APIs.
5. Engine/expansion-pack load order/compatibility, missing-pack fallback, explicit scope and
   old-expansion capabilities without forcing current dashboard collectors to assume support.
6. Installed Auctionator public signatures, version, price market/coverage/age, list ownership,
   safe replacement/readback, quantities/quality fidelity and failures. Historical method
   presence alone is insufficient; mutating export tests need explicit list/operation approval.

Use current shipped client/addon source where available and corroborated references, with
original instructions rather than copied guide text. Do not silently reuse historical API
signatures or import third-party code/data. This revision performed public static-source
research only, not live API calls/client tests; [Q03](../questions/Q03.md) and
[Q04](../questions/Q04.md) retain their target-client limits.
No forced profession/build/gear changes, purchases or crafts are requested as planning evidence.

### Static feasibility evidence — reviewed 2026-11-29

Public Blizzard UI **mirror**, not direct proof of the installed client's behavior:
[Gethe revision ab5cb850](https://github.com/Gethe/wow-ui-source/commit/ab5cb850a3f65e742959e379c4689353a2f4549f),
commit 2026-11-18 labelled **12.1.5 (70961)**. Live-branch discovery was pinned before using
the sources below; this does not assert that the user's installed build is unchanged.

| Evidence | What it establishes / does not establish |
| --- | --- |
| [TradeSkillUI API](https://github.com/Gethe/wow-ui-source/blob/ab5cb850a3f65e742959e379c4689353a2f4549f/Interface/AddOns/Blizzard_APIDocumentationGenerated/TradeSkillUIDocumentation.lua) | `CraftRecipe` exposes recipe, count, reagent, level, order and Concentration inputs; `GetCraftingOperationInfoForOrder` exists. Declaration/untainted-argument metadata is not a hardware-event or addon-call permission guarantee. |
| [Native crafting page](https://github.com/Gethe/wow-ui-source/blob/ab5cb850a3f65e742959e379c4689353a2f4549f/Interface/AddOns/Blizzard_Professions/Blizzard_ProfessionsCrafting.lua#L967-L1049) and [transaction](https://github.com/Gethe/wow-ui-source/blob/ab5cb850a3f65e742959e379c4689353a2f4549f/Interface/AddOns/Blizzard_ProfessionsTemplates/Blizzard_ProfessionsTransaction.lua#L352-L365) | Native click path constructs explicit transactions; craft modes differ. Copying private UI behavior or programmatically clicking native buttons is not an approved shortcut. |
| [Recipe/result structures](https://github.com/Gethe/wow-ui-source/blob/ab5cb850a3f65e742959e379c4689353a2f4549f/Interface/AddOns/Blizzard_APIDocumentationGenerated/TradeSkillUITypesDocumentation.lua) | Recipe fields include learned/firstCraft/canSkillUp/numSkillUps/skill-line ability; result data includes firstCraftReward and Concentration spent. Flags still require context/reward semantics validation; no guaranteed actual skill gain. |
| [Order API](https://github.com/Gethe/wow-ui-source/blob/ab5cb850a3f65e742959e379c4689353a2f4549f/Interface/AddOns/Blizzard_APIDocumentationGenerated/CraftingOrderUIDocumentation.lua) and [structures](https://github.com/Gethe/wow-ui-source/blob/ab5cb850a3f65e742959e379c4689353a2f4549f/Interface/AddOns/Blizzard_APIDocumentationGenerated/CraftingOrderUISharedDocumentation.lua#L110-L177) | Recipe/ability identity, quality, order state/expiration, supplied reagent source/quantity and paged request callbacks are represented. Presence does not prove complete/current results, claimability or first-craft credit. |
| [Native order page](https://github.com/Gethe/wow-ui-source/blob/ab5cb850a3f65e742959e379c4689353a2f4549f/Interface/AddOns/Blizzard_Professions/Blizzard_ProfessionsCrafterOrderPage.lua#L634-L784) and [order view](https://github.com/Gethe/wow-ui-source/blob/ab5cb850a3f65e742959e379c4689353a2f4549f/Interface/AddOns/Blizzard_Professions/Blizzard_ProfessionsCrafterOrderView.lua) | Native UI requests pages, separates customer-provided allocations, checks projected minimum quality, and separately claims/crafts/fulfills orders; own-reagent spending has confirmation. No standalone global order availability or safe navigation API is established. |
| [Addon API](https://github.com/Gethe/wow-ui-source/blob/ab5cb850a3f65e742959e379c4689353a2f4549f/Interface/AddOns/Blizzard_APIDocumentationGenerated/AddOnsDocumentation.lua) | Metadata/loadability/loaded state and `C_AddOns.LoadAddOn` support the proposed discovery/loading boundary. Exact engine/pack packaging has not been run in-client. |

Source discovery initially tried `CraftingOrdersDocumentation.lua` and received 404;
repository-tree discovery found the actual `CraftingOrderUIDocumentation.lua` path.
No missing source was treated as missing client capability. No installed addons, private
data, credentials, crafting/order mutations, external dependency installs or source tests
were accessed/executed for this research.

## Delivery sequence — approved direction, separately gated contracts

| Phase | Bounded checkpoint | Exit gate |
| --- | --- | --- |
| G01 — Feasibility/content specification | Extend pinned research into an exact collector/action/test contract covering manual craft, contextual orders, pack loading and route catalogue; separately authorized focused observations/actions only. | Static findings distinguished from native proof; unresolved recipe/reward/action/pack forks returned to primary/user before dependents. |
| G02 — Route vertical slice | Shared engine + Midnight pack, dashboard-scoped launch/current-character command, safe persistence and Route UI for Knowledge-ready. | Partially leveled characters adapt; safe recipe navigation and unknown/blocked/offline cases work; Craft enabled only if its gate passes; independent review/local checks. |
| G03 — Complete Inscription routes | Budget stop, Maximum skill, validated alternatives and First-craft Knowledge route; inline access guidance, no Knowledge tab. | Catalogue/completion coverage reviewed separately from three leveling targets; excluded/unknown opportunities explicit. |
| G04 — Materials, order opportunities and export | Inventory/intermediate math, Shopping, contextual goal-equivalent orders and conditional reagent savings, optional Auctionator/fallback. | Stock/quality math and order equivalence/freshness proven; native order handoff only; unsafe/unverified features disabled rather than falsely accepted. |
| G05 — Acceptance | Full affected local correctness/stress coverage, independent verification, primary acceptance and focused user-native normal-use/API/persistence checks. | Source/review/primary/user results attributed separately; remaining unrun/unknown gates explicit. No claim of a complete guide while required route/API/integration gates remain open. |

Design is approved; the **[G01 contract](../../TASKS.md#g01-feasibility-contract) is drafted
for separate execution approval**. Its first pass is read-only public/repository research
and an evidence/probe-specification report, not a native harness or action implementation.
It may finish with explicitly unverified runtime gates; that is not full feature feasibility.
Design approval alone does not start implementation. Approved source work uses one synchronous project
implementer in bounded serial checkpoints with main-thread progress; independent review,
primary acceptance, native testing and release remain distinct. Never revive the deferred
Lua-crash investigation or require the old incomplete dashboard native suite as a prerequisite.

Future tests must cover partial observations/retained success, source/generation changes,
known/unknown recipe and first-craft state, target/branch prerequisites, route idempotence,
uncertain skill-ups, intermediates/output rounding, quality constraints, stock allocation,
bank overlap, missing prices, preview drift, list collisions/partial failures, module-disabled
startup, offline/reload/migration and unaffected dashboard behavior. Exact commands/full
coverage are specified per approved task using already-installed tools; no suite weakening.
Add dashboard-vs-command GUID scope isolation, ambiguous profession selection, expansion
pack load/missing/version/data isolation, first-craft variant deduplication/coverage, manual
click/reagent/Concentration safety, order paging/expiry/claim-state/quality, no customer
output credited as owned intermediate, and rollback of conditional shopping after order loss.

## Design approval and next gate

User approved the revised recommendations2026-11-29:

1. Dashboard-selected character/profession, **Route / Shopping** only, fixed character
   header, current-character `/ca guide [profession]` with profession disambiguation.
2. Three leveling goals, **Knowledge-ready** initially, and a separate
   **First-craft Knowledge** route; explicit alternatives, inline relevant Knowledge guidance.
3. Feasibility-gated **Craft 1** and contextual order opportunities/native handoff, with
   conditional rather than speculative stock savings and no automatic route execution.
4. Shared engine plus load-on-demand expansion packs, Midnight only initially; old/future
   guide readiness is distinct from dashboard scope and from tested current route coverage.
5. G01-first staged delivery and existing unknown/offline/export safeguards; prepare a
   bounded feasibility contract after approval, without starting implementation.

The approval settles this design direction, including conditional manual-action safeguards,
not exact recipe facts, runtime permissions or a concrete bridge/schema/source manifest.
Next gate: approve execution of the bounded G01 research/report contract in TASKS. Any
follow-on probe implementation, installation, native action or guide implementation needs
its own explicit contract/operation approval; do not repeat the settled product interview.
