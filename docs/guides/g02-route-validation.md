# G02 — Midnight Inscription route validation

**Status: research complete; conditional route proposal, NOT a validated full guide.**
Prepared by PRIMARY, 2026-11-30. User authorized a bounded read-only research/documentation
pass. This report proposes future work; it authorizes no implementation, installation,
game action, Auctionator call or Git publication.

Authority: [current task](../../TASKS.md#g02--approved-read-only-midnight-inscription-route-validation),
[approved interaction design](inscription-proposal.md), [requirements](../../PLAN.md#decisions).
The accepted [G01 report](g01-feasibility.md), probe source and native packets are unchanged.

## Outcome

- Early trainer recipes and first crafts provide a **candidate build-neutral beginning**.
  Published skill bands/counts are not validated on client 12.1.5 build 70961.
- Knowledge-ready must be an **access checklist**, not an unconditional “reach 25” badge.
- Neither a build-neutral route to 100 nor an economic **Budget stop** is established.
  Treatise skill-to-cap claims conflict; the common routes also require Calm Hands.
- Material dependencies can be specified safely, but one sampled schematic cannot supply
  an exact whole-route shopping list. Milling yields and skill-ups must not be guaranteed.
- First-craft opportunities can be listed conditionally; catalogue completeness and reward
  equivalence remain unknown. Cached orders cannot resolve these gaps.
- Recommended next checkpoint: bounded development-only catalogue/recipe evidence, followed
  by the shared-engine/Midnight-pack pilot proposed below. Both need explicit approval.
  A pilot is not delivery or acceptance of the requested first complete guide.

## Evidence rules and source register

All public sources below were retrieved 2026-11-30. Dates refer to displayed publication or
update dates, not proof of compatibility with the user's build. No price feed, authenticated
Blizzard API, installed addon inspection or new in-game observation was used.

| Class | Meaning here |
| --- | --- |
| N — supplied native | Exact user-supplied observations in TASKS; build/version/context and limitations retained. |
| P — primary publication | Blizzard statements about the specified subject; not recipe/API proof outside that subject. |
| S — secondary | Retrieved guide claims, useful candidates rather than target-client validation. |
| D — derived/proposed | Arithmetic, model constraints or future contracts; not observed gameplay. |
| U — unresolved | Missing, conflicting or insufficient evidence; never silently false, zero or N/A. |

| ID | Retrieved source and date/context | Relevant evidence and limit |
| --- | --- | --- |
| S1 | [WoW-Professions leveling](https://www.wow-professions.com/guides/wow-inscription-leveling-guide), no explicit update date found in retrieved page | Milling → inks → trainer first crafts → treatises; prescribes Calm Hands; claims treatises continue to 100. No contemporary prices or native threshold proof. |
| S2 | [Method Inscription](https://www.method.gg/guides/midnight-inscription-profession-guide), displayed March 5, 2026; many beta database links | Prescribes Calm Hands plus 10 points; says treatises yellow 80, green 90, grey 95; recommends stopping them at 90 and using gear/weapon alternatives. Early-expansion assumptions remain visible. |
| S3 | [Icy Veins Inscription](https://www.icy-veins.com/wow/professions-inscription), header/metadata August 6, 2026; changelog August 11 | Treatises to 100; vendor/decor/consumable/gear alternatives depend on access and market. Explicitly says ease of access does not mean always cheapest. Season 2 additions make launch-only catalogues suspect. |
| S4 | [WoW-Professions overview](https://www.wow-professions.com/midnight/inscription-guide), no explicit update date established | Trainer candidates: Sienna Ink 10, Munsell Ink 15, Soul Cipher 20, Codified Azeroot 25, Vantus Rune: Radiant 50. Weekly section contradicts its own reward amount. |
| S5 | [Method Knowledge sources](https://www.method.gg/guides/all-profession-knowledge-point-sources-in-midnight), displayed August 13, 2026 | Weekly quest requires profession 25 and Captain Flaresworn introduction; separate first-craft, treatise, renown and treasure sources; mentions additional 12.1 books. |
| S6 | [Method treasures](https://www.method.gg/guides/location-of-all-midnight-profession-knowledge-treasures), update date not established here | Says learned Midnight profession permits collecting/using treasures at skill 1, allocation at 25. Some zone/map entries conflict; coordinates not adopted. |
| S7 | [Method Knowledge reset](https://www.method.gg/guides/how-to-reset-profession-knowledge-points-in-wow-midnight), displayed August 10, 2026 | Claims one reset per profession in 12.1, losing specialization-learned recipes; conflicts with older no-refund wording elsewhere. No reset recommendation or permission follows. |
| P1 | [Blizzard: Welcome to Silvermoon City](https://worldofwarcraft.blizzard.com/en-us/news/24243213), February 13, 2026 | Locates Inscription trainer and supplies in the Bazaar. Does not establish skill thresholds, reward amounts or route economics. |
| P2 | [Blizzard: 12.1.5 notes](https://worldofwarcraft.blizzard.com/en-us/news/24304162/1215-content-update-notes), October 13, 2026 | Crafted decor cost reduction explicitly concerns pre-Midnight professions. It does not validate a cheaper Midnight decor route. |
| P3 | [Blizzard hotfix archive](https://worldofwarcraft.blizzard.com/en-us/news/24266320/hotfixes-march-1-2026), returned title April 17, 2026 | Early-access double Knowledge concerns March 3–10; not a current multiplier. Retrieved text has no matched Thalassian Treatise statement resolving 95 versus 100. URL slug is not the displayed title/date. |

### Retrieval limits

Direct Wowhead spell `1230032` retrieval returned no usable content. The attempted WowDB
Midnight Inscription catalogue returned HTTP 403; no alternate-tool retry or denial bypass
was used. Search snippets were discovery leads only, not authoritative catalogue evidence.
No retrieved official source resolves the late treatise skill band. Agreement between S1
and S3 is not independent native confirmation, and S2's disagreement cannot be discarded
just because it is older. Missing evidence need not stall this explicitly partial report.

### Native evidence reused, not repeated

TASKS preserves the exact packets and separately attributed assessments:

- Own ready profession tuple parent/child/profession/expansion `773/2913/13/11`, client
  `12.1.5.70961`, interface `120105`; not proof of every recipe's membership or availability.
- Recipe `1230017`: learned true, first-craft flags false, output `245801`, min=max 2;
  four required slots with quantities 3/20/10/5 and a separate optional fifth slot.
  `craftable=true`, requirement ordinal 1 `met=false`, `canSkillUp=false`, `numSkillUps=1`
  and `maxTrivialLevel=30` are distinct raw fields. They do not prove permission to craft,
  a future skill-up, or a complete leveling interval. No operation preview was collected.
- Item `245807`: closed-bank bags and personal-inclusive counts both 0 in that observation;
  bank can-view/can-use false, stock freshness/usability unknown, Warband not collected.
  This is not proof that personal-bank deduction is generally usable or currently zero.
- Probe `0.1.1-dev` cached orders: 11 entries, 19 reagent rows, 19 reward rows, complete
  at 121 scheduled units. Coverage, current availability and cache age remain unknown.
  All raw fulfillable flags false; claimed absence and reward credit are not established.
  Unknown reward identities stay unknown; three currency `3261`/count 30 rows are not
  named rewards or earned Knowledge. No order was requested, claimed or fulfilled.

The original `0.1.0-dev` 512-unit incomplete attempt remains historical INCOMPLETE.
Successful collection, structural counters and static review are not crafting or timing
acceptance. No old native result is relabelled as broad new-version certification.

## Knowledge-ready access audit

**Proposed representation:** separate each gate's prerequisite, evidence, observed state
and next safe instruction. Skill alone cannot complete this checklist. Its final required
membership still needs confirmation before a production “Knowledge-ready complete” claim;
optional acquisitions do not become required simply because they award Knowledge.

| Activity/gate | Evidence | Safe route treatment / unresolved limit |
| --- | --- | --- |
| Learn Midnight Inscription | P1 establishes district; N establishes this user's learned context | Instruction for a new scribe, not an automatic trainer action or every character's observed state. Character-level/training requirements for new alts remain U. |
| Reach base skill enabling specialization allocation | S1/S2/S6 point to 25 | Candidate access milestone; distinguish base skill from equipment/racial bonuses. Reaching it does not require choosing a tree or spending points. Native universal threshold unverified. |
| One-time profession treasures | S6 says collect/use at skill 1 after learning Midnight profession | Do not delay all treasures until 25 or require all treasures to finish a leveling target. Acquisition, use and allocation are separate; exact coordinates/rewards/completion not validated. |
| Trainer weekly / introduction | S4/S5: introduction; S5: skill 25 | Keep introduction and skill as separate gates. Character-level/quest-chain/account dependencies and current per-character availability remain U; no quest completion inferred from profession level. |
| Cached patron/order opportunities | N proves one cached collection only | Not a universal skill-25 unlock or a prerequisite to route completion. Each order needs recipe/access/quality/material evidence; native UI owns review/claim/craft/fulfillment initially. |
| Use an Inscription treatise | S4/S5 describe weekly consumption; S4 links potential bonus to Calm Hands | Consuming and self-crafting are different capabilities. Do not require Calm Hands merely to describe access to a treatise; exact use requirements/reward/cooldown state remain U. No automatic consumption. |
| Craft treatises personally | S1/S3 tie recipe to Calm Hands; S2 also prescribes 10 points | Selection, investment and recipe acquisition are three distinct facts. Gate on an actually learned eligible recipe, never prescribe the build as a default. |
| Affordable trainer first crafts | S1/S2 candidates, N only one already-first-crafted recipe | Can begin before all access gates are complete when safe; first-craft availability, materials and costs checked individually. No catalogue-wide reward total. |
| Renown/vendor/12.1 Knowledge books | S5 separates faction and purchase requirements | Optional acquisition branches, not a new weekly tracker or a reason to spend Moxie/renown currency automatically. Exact identity/prices/use prerequisites U. |

S4's heading says “Weekly Quest (4 KP)” while its body describes a journal worth 2 points.
Neither amount is adopted. S4/S5 also differ in how much detail they give on treatise
bonuses. No fixed weekly total is calculated, and no additional gameplay test is requested.

## Conditional route blocks

These are **reference candidates**, not executable instructions with certified counts.
Bands below are source labels; recipe IDs, access, first-craft eligibility and actual skill
must govern any later recommendation. Unknown required gates block dependent demand.

| Block | Candidate / dependency | Proposed default and boundary |
| --- | --- | --- |
| R0 — preparation/access | Learn profession, inspect existing base skill/known recipes, list access gates | Preserve existing build and all prior progress; no resetting, retraining, gear changes or forced scan. |
| R1 — early processing | S1/S2 milling to roughly 20; S4 inks trainable at 10/15, Soul Cipher at 20 | Prefer needed intermediates and available first crafts. Do not mill an entire web shopping list or promise a fixed pigment yield or guaranteed skill 20. |
| R2 — trainer first crafts | S1: Faunatender's Baton, Floratender's Crutch, Rootwarden's Lamp, Soul Cipher, Codified Azeroot, Faunatender's Trust, hobbyist tools, six missives | Curate recipe-by-recipe after identity/access validation. S1/S2 order and skill bands differ; yellow/green failures require re-reading observed skill, not crediting planned gains. Soul Cipher/inks/Azeroot outputs must remain available to later blocks. |
| R3 — Knowledge-ready checkpoint | Allocation access plus separately qualified introduction/weekly/use gates above | No silent tree selection or point spending. Missing non-skill access remains visible, not a reason to repeat irrelevant crafts. Completion definition not yet certified. |
| R4 — remaining affordable first crafts | Learned eligible trainer recipes, including candidate Vantus Rune: Radiant at 50 (S4/S2) | First-craft Knowledge route can revisit these independently of leveling. No default vendor/Moxie purchase; cost/eligibility unknown is not “cheap.” |
| R5 — optional treatise continuation | Only an already learned eligible treatise recipe; S1/S3 say to 100, S2 grey 95 | Conditional branch, never the universal route. Explicitly warn that late skill bands are disputed; do not book material demand for an assumed path to cap. |
| R6 — optional alternatives | Existing learned weapon/tool/contract/decor recipes; separately opted-in vendor branches | Exact recipe/skill/material/cooldown/quality checks required. Orders cannot replace retained intermediate outputs; Spark and other bound requirements remain visible. No promised demand, sales or profit. |
| R7 — maximum skill | Observed target cap and validated connected craft path | BLOCKED as a complete route. A web title “1–100” and an observed cap do not prove that this character can reach it without changing build. |

S1's equipment-equip instruction and S2's 10-point investment are **not** adopted. S3's
alternative early plan (240 herbs and seven batons toward 30) illustrates different source
assumptions, not a validated cheaper replacement. Discovery of other treatise recipes is
random/conditional, not a deterministic dependency or guaranteed first-craft catalogue.

### Budget stop — unresolved, with a usable decision rule proposal

No numeric stop is defensible from the retrieved evidence. Skill 25 is an access candidate,
50 a trainer/second-specialization candidate, 90 S2's treatise-use recommendation, and 95
its claimed grey threshold. None alone establishes a profession-specific economic knee.

**Proposed rule, requiring design approval:** after required access work, continue through
validated low-cost eligible first crafts and useful retained intermediates; recommend a
pause before the next validated block whose marginal cost/access requirements are not
acceptable to the user. Show the proposed stopping skill, included opportunities, excluded
branches and evidence/cost coverage. Unknown prices give “cost unknown,” not an economic
Budget-stop completion badge. Do not invent a gold threshold or sellback revenue.

To settle a numeric curated stop needs: a connected build-neutral recipe path, verified
gain bands/output units, complete block BOMs, and dated market/vendor costs for alternatives.
For stochastic skill-ups, show estimated quantities/ranges separately; without a validated
probability model, do not invent expected gold-per-skill. Opportunity cost of owned materials
is distinct from additional shopping cost; neither assumes successful resale.

## Material dependencies and arithmetic

### Verified sampled schematic, not a whole-route BOM

| Recipe `1230017` | Per craft observation | For `n` crafts (D) |
| --- | --- | --- |
| Required slot 1 | item `245882`, quantity 3 | `3n` |
| Required slot 2 | quantity 20; alternatives `245807` quality 1 / `245808` quality 2 | `20n` total across chosen eligible alternatives, not each |
| Required slot 3 | quantity 10; alternatives `245865` quality 1 / `245864` quality 2 | `10n` total |
| Required slot 4 | quantity 5; alternatives `245867` quality 1 / `245866` quality 2 | `5n` total |
| Optional slot 5 | optional, separate | Not silently required or priced in the default BOM |
| Output | item `245801`, min=max 2 | `2n`, before unmodelled optional/proc effects |

Illustration only: demand for seven units of this output requires `ceil(7/2)=4` deterministic
crafts, producing eight units; required inputs 12/80/40/20 in the four slots. This is not
four skill-ups, permission to craft, or an instruction to buy. Localized labels are not
inferred from IDs or used as identity keys. Raw rank alternatives are not item rarity.

### Secondary candidate dependency graph

S1/S2 describe herbs → pigments → inks; S1 describes both inks → Soul Cipher → Codified
Azeroot, with additional Azeroot/motes, and inks/motes/vellum → treatises or missives.
S1's Soul Cipher example also needs Duskshrouded Stone and two mote types. These are candidate
edges, not verified per-recipe schematics. Vendor Songwater/vellum remain separate purchase
lines after identity/cost validation; their omission from a summary herb list is not free stock.

S1 lists 11 Munsell and 12 Sienna ink crafts with ingredient totals, but the native sample
produces two output units. Keep **craft count versus output count** explicit; do not equate
those web counts to owned ink units or assume both ink recipes share the sampled output.
As a simple S1 consistency check, its selected early Azeroot uses total
`3*8 + 8 + 8 + 10 + 10 + 5 = 65`; this does not validate skill progression or milling totals.
S1's later treatise summary omits vellum although its earlier three-craft example includes
nine vellum. Only full validated schematics may generate final demand.

Proposed engine arithmetic:

1. Resolve one eligible branch and deterministic output unit definition before expansion.
   Preserve demand for required intermediate outputs, even when an alternative order exists.
2. Expand a dependency DAG without cycles or duplicate consumption; use integer ceiling
   batches, share retained surplus deliberately, and expose missing recipe/output evidence.
3. Subtract stock once at the scope where it is actually verified. Personal-inclusive
   already includes bags; Warband-inclusive overlaps both. Never add inclusive counts.
4. Default to qualified bags/personal-bank only; Warband opt-in, no automatic other-alt
   deduction. Keep stale/unusable/unknown stock separate from confirmed usable quantities.
5. Do not subtract order reagents or credit rewards from the current cached packet. A
   missing reagent row is not proof the customer supplies everything; enum meaning is U.
6. Concentration, multicraft, resourcefulness, random milling yields and predicted skill
   gains do not drive saved completion or guaranteed shortfall. Round/quality choices stay
   explicit; missing identities block exact Shopping/Auctionator lines.

## First-craft Knowledge coverage

The candidate families are trainer reagents, basic weapons/tools, six named missives,
Vantus Rune, known/discovered treatises, then optional unlocked/vendor/renown/seasonal
recipes. This is not an exhaustive list. The sample recipe's two false first-craft flags
establish no account-wide or catalogue-wide coverage.

A future catalogue must retain recipe spell ID, ability ID, expansion membership, learned
state, first-craft flags, acquisition requirements, output and observation provenance.
Do not deduplicate rewards by localized name, shared output, quality rank, adjacent IDs or
“same family.” Separate recipes are not automatically independent Knowledge rewards either.
Until an equivalence is verified, show unknown eligibility/reward instead of a summed total.
Known/discovered coverage must not masquerade as all possible recipes. Patch 12.1 content
means a launch-era list cannot certify present completeness.

## PRIMARY evidence review and remaining gates

**PRIMARY review complete, not independent verification.** Each proposed block is either
conditional or blocked; no unsupported full-route, economic or reward claim was promoted.

| Gate | Outcome / exact missing evidence |
| --- | --- |
| Knowledge-ready completion | OPEN: required access checklist membership and per-gate character applicability, not just skill 25. |
| Build-neutral route to cap | BLOCKED: connected recipe path and target-build skill behavior, especially treatises 95–100. |
| Economic Budget stop | BLOCKED: complete validated costs/alternatives and a confirmed stopping policy. |
| Whole-route exact Shopping | BLOCKED: validated recipe identities/schematics/yields/branch counts and qualified stock. Sample arithmetic alone passes. |
| First-craft catalogue/reward totals | OPEN: enumeration scope, seasonal additions, eligibility and reward equivalence. |
| Direct Craft 1 / recipe navigation | Existing feasibility gates remain OPEN; no action permission validated by G02. |
| Orders as economic alternative | OPEN: freshness/coverage/enums/supply/quality/reward/permission; no default credits or intermediate replacement. |
| Bank/Warband deductions | OPEN: qualified current usability/freshness per scope. No additional native comparison requested here. |
| Auctionator safe single-list replacement | OPEN as in G01: installed authoritative behavior, ownership/collision/readback/partial-failure handling. No invocation. |

## Proposed next contract — shared engine and Midnight pack

**PROPOSAL ONLY / NOT EXECUTABLE.** This section does not alter PLAN, authorize a writer or
silently narrow the requested complete-guide delivery. Preserve the accepted Route/Shopping
UI, dashboard-selected character, current-player slash behavior, four routes, build neutrality,
manual gameplay and one owned `CraftArmy` Auctionator list with fallback.

### Evidence prerequisite checkpoint

Recommend a separately authorized **G03 development-only catalogue/recipe pass** before
production recipe content: bound own-profession enumeration, distinguish learned/unknown/
filtered coverage, inspect selected deterministic schematics and first-craft semantics, and
retain target-build raw skill fields without claiming observed gains. PRIMARY supplies IDs
and investigates public/client declarations first; do not ask the user to research them.

If investigative code is necessary, extend only the development-only probe under a new exact
manifest, budgets, regression contract and immutable baseline. No production bridge, broad
dump, actions, learning, reset or live test is preauthorized. Reuse accepted context/control/
sample tests. A narrow native read, only if justified after local review, needs separate
permission and user-performed update. Read-only fields alone may still not resolve skill-up
probabilities; retain that limit rather than demand experimental crafting.

### Engine/pack pilot contract proposal

| Area | Proposed bounded contract |
| --- | --- |
| Goal | A read-only planning pilot that presents conditional content honestly, not a certified complete route. The full guide remains the delivery objective. |
| Ownership | PRIMARY settles remaining design, exact paths/schema/limits and task; one synchronous implementer with bounded checkpoints; independent verifier; PRIMARY local acceptance. No child agents. |
| Engine | Separate expansion/profession content registry, pure step eligibility/dependency/BOM model and typed observed/stale/unknown state; no route content hard-coded into dashboard collectors. |
| Pack | Midnight Inscription access checklist and only validated recipe blocks, with evidence IDs/dates/builds; unknown blocks visible, dependent demand blocked. All four targets discoverable, incomplete targets labelled unavailable/incomplete rather than complete. |
| UI | Existing approved separate window and Route/Shopping tabs. Dashboard row supplies scope, slash uses current player only; no duplicate character picker, Details regression or dashboard redesign. Saved alt planning never performs live reads. |
| Shopping | Exact validated lines plus explicit unresolved demand; copyable fallback. No invented complete-route total, stale stock deduction, default Warband or other-alt credits. |
| Deferred capabilities | Craft 1, unverified recipe navigation, order query/claim/fulfillment/credits, Auctionator invocation and price fetching disabled pending their distinct evidence/action contracts. No pretend successful export. |
| Observation boundary | Production read adapter/schema/budgets require explicit contract before code; never import the probe or assume its session-only observations are a persistence API. Browsing must remain read-mostly; unsafe/reentrant/retired jobs cannot publish. |
| Persistence | Preference and observation storage/migration ownership still to settle; no new SavedVariables or edits to accepted snapshots by default. User-noted/skipped does not become observed completion. |
| Candidate file families | New shared guide model/view modules and a Midnight Inscription content pack; narrow TOC/command/dashboard entry changes, dedicated fixtures/checker and guide validation document. Exact names/load order/mutation scope must be approved before implementation; these are not authorized paths. |

### Serial pieces and acceptance boundaries

1. **Planning:** settle G03 evidence outcome, completion/Budget policy, engine input/storage
   contract, packaging/load order and exact implementation file manifest. Unsettled forks
   block the affected writer pieces; a proposal is not permission to choose defaults.
2. **Implementation/testing:** pure registry/model/conditional pack and full fixture coverage;
   return with immutable baseline comparison before any UI/integration checkpoint.
3. **Implementation/testing:** approved UI/entry adapter, Shopping fallback and typed saved
   scope behavior; return again. No gated action is opportunistically enabled.
4. **Review:** independent read-only source/fixture/contract review, PRIMARY persists findings;
   same writer corrects within approved scope and affected review/checks repeat.
5. **Acceptance:** PRIMARY exact-revision local checks. User-only install/focused normal-use
   native checks, complete-route content acceptance and release remain distinct approvals.

Required local cases: cross-expansion identity and missing packs; current/slash/dashboard/alt
scope isolation; all step states/unknown prerequisites/skips; cycles/output units/shared
intermediates/ceilings; quality alternatives and stock overlap/staleness/opt-in; partial
catalogue and reward-equivalence unknowns; failed/reentrant/retired capture retention; no
forbidden actions/network/list mutations; UI empty/loading/error/long-label states and existing
dashboard regressions. Keep full correctness/stress coverage; mocks prove no native API gains.
Exact inspected commands/bounds must be recorded in the new approved task, not borrowed from
historical delivery commands. No repeats of already accepted native procedures by default.

## G02 validation receipt

PRIMARY checks **6/6 PASS**, 0 failed/incomplete/unrun within this documentation series:

1. Inspected `python3 -B tools/check_guide_probe.py`: original immutable contracts, 227
   protected identities, normalized TASKS, HEAD/index and development-only isolation PASS.
2. Inspected `python3 -B tools/check_dashboard.py`: 167 Markdown documents, 889 local
   links/anchors and eight frozen diagnostic hashes PASS; structural only.
3. Read-only stdlib report check: regular UTF-8, EOF/whitespace/fences, nine required
   sections, ten attributed public sources and eight conditional route blocks PASS.
4. Read-only stdlib JSON/arithmetic check: all six TASKS JSON packets parse; sampled
   schematic IDs/slots/outputs, ceiling/BOM/65-Azeroot arithmetic and cached-order
   rows/fields/counter accounting PASS. This is not new native or economic evidence.
5. Read-only manifest/packet/scope check: accepted eight-file manifest unchanged; all six
   JSON fence contents unchanged; exact untracked set includes only prior authorized
   files plus this new report. Original contracts/protected files/HEAD/index unchanged.
6. `git diff --check -- TASKS.md docs/guides/g02-route-validation.md`: exit 0. The untracked
   report is explicitly covered by check 3, not falsely claimed covered by Git diff.

Receipts and current recovery state are in TASKS. These are PRIMARY documentation checks,
not independent verification, Lua execution, client/API acceptance or release certification.
No Lua fixtures/native checks were rerun, no production code changed, and no installation,
game action, staging, commit, push or publication occurred or is authorized by this pass.
