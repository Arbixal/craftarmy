# G02 — Midnight Inscription route evidence

Research complete2026-11-30; not a validated whole guide. G03's later practical Budget-stop
policy and user-confirmed treatise-to-cap behavior supersede the earlier price/95cap blockers.
Production route/content implementation remains in [PLAN](../../PLAN.md).

## Sources and limits

Retrieved public secondary references:
[WoW-Professions leveling](https://www.wow-professions.com/guides/wow-inscription-leveling-guide),
[overview](https://www.wow-professions.com/midnight/inscription-guide),
[Method Inscription](https://www.method.gg/guides/midnight-inscription-profession-guide)
(March5,2026),
[Icy Veins](https://www.icy-veins.com/wow/professions-inscription)
(August2026),
[Knowledge sources](https://www.method.gg/guides/all-profession-knowledge-point-sources-in-midnight),
[treasures](https://www.method.gg/guides/location-of-all-midnight-profession-knowledge-treasures),
[reset discussion](https://www.method.gg/guides/how-to-reset-profession-knowledge-points-in-wow-midnight).
These provide candidates, not target-client thresholds/prices/rewards/probabilities.
Wowhead retrieval gave no usable content; WowDB returned403, not retried/bypassed.

Blizzard's [Silvermoon overview](https://worldofwarcraft.blizzard.com/en-us/news/24243213)
locates trainer/supplies, not recipe economics. The
[12.1.5 notes](https://worldofwarcraft.blizzard.com/en-us/news/24304162/1215-content-update-notes)
pre-Midnight decor cost reduction does not validate a Midnight decor route. Historical early-
access double Knowledge is not a current multiplier. Secondary weekly reward claims conflict;
do not calculate an adopted fixed total or request Knowledge resets.

## Reused native sample

User observations: client12.1.5.70961/Interface120105, own ready Inscription tuple
773/2913/13/11. These are not catalogue-wide availability proof.

- Recipe1230017 learned, both first-craft flags false; output245801, min=max2.
  Required slots3/20/10/5, separate optional slot. craftable=true, requirement1met=false,
  canSkillUp=false, numSkillUps=1, maxTrivialLevel=30 are distinct raw fields, not a
  permission/guaranteed gain/future band. No operation allocation preview collected.
- Item245807: closed-bank bags/personal-inclusive both0, bank can-view/use false.
  Freshness/usability unknown; Warband not collected. No general usable-bank deduction.
- Probe0.1.1-dev cached orders:11entries/19reagent rows/19reward rows, complete collection
  at121scheduled units. Age/query coverage/availability unknown; all raw fulfillable flags
  false, no qualified claimed absence or reward credit. Three currency3261/count30rows
  are not named/earned Knowledge. No order requested/claimed/fulfilled.
- Original0.1.0-dev512-unit attempt was incomplete; collection completion does not establish
  native timing, action feasibility or broad new-source compatibility.

## Knowledge-ready and route candidates

Final required access checklist membership remains open. Separate prerequisites, observed
state and safe next instruction; optional acquisition does not become a required gate.

| Candidate | Treatment |
| --- | --- |
| Learn profession | Trainer district known; new-character level/training prerequisites still to verify. |
| Specialization allocation | Skill25 is secondary candidate; base skill, no default tree selection/spending. |
| Treasures | Secondary says usable after learning at1, allocation at25; exact identities/rewards/coordinates/completion unverified. Do not defer all treasures to25or require all to finish leveling. |
| Trainer weekly/introduction | Keep introduction and skill gates distinct; chain/account/character dependencies and reward amount unresolved. |
| Treatise consumption | Separate from self-crafting; use/reward/cooldown gates unknown, no automatic consumption. |
| Treatise crafting | Require actually learned eligible recipe; do not impose Calm Hands/10KP as default. User confirms progression to cap including late green gains. |
| First crafts/books/orders | Individually conditional; optional purchases/build branches, no default Moxie spending or current opportunity claim from cache. |

Candidate progression: preparation/access → needed milling/inks/intermediates → eligible
trainer first crafts → Knowledge-access gates → remaining affordable first crafts →
practical Budget stop or accessible Maximum-skill continuation. First-craft Knowledge can
revisit opportunities independently at cap. Numeric trainer bands10/15/20/25/50 and web
counts are research leads, not curated production instructions. Never promise fixed random
milling yields, treatise discovery sequence, resale, profit or skill gains.

Budget stop remains numerically unselected: inspect useful trainer unlocks and available
recipe bands, not a universal economic knee/green cutoff. Prices can explain alternatives;
cost unknown is not cheapest and does not prevent defining the practical milestone.
Maximum skill still needs a connected character-eligible route, not a forced Spark finish.

## Sampled schematic arithmetic

| Recipe1230017 required input | Per craft |
| --- | --- |
| item245882 | 3 |
| alternatives245807quality1 /245808quality2 | 20total, not each |
| alternatives245865quality1 /245864quality2 | 10total |
| alternatives245867quality1 /245866quality2 | 5total |
| Output245801 | 2 |

Optional slot5is separate. Demand7outputs requires ceil(7/2)=4crafts,8outputs and required
inputs12/80/40/20. This is arithmetic, not four skill-ups, craft permission or a buying instruction.
Web “ink crafts” are not automatically output units. Secondary Azeroot example
`3*8 + 8 + 8 + 10 + 10 + 5 = 65` checks its stated uses only, not milling/skill totals.

Candidate dependency edges herbs→pigments→inks→Soul Cipher→Codified Azeroot and inks/motes/
vellum→treatises/missives need full validated schematics. Vendor inputs are not free stock.
Expand an acyclic selected dependency graph with deterministic ceiling batches, retained
surplus and exact quality choices. Buy-intermediate alternatives replace raw inputs.
Allocate usable stock once; never sum inclusive bags/bank/Warband totals or subtract cached
order reagents. No guaranteed Multicraft/Resourcefulness/Concentration/skill-up savings.

## Remaining implementation/content gates

Complete recipe membership/access/material curation; first-craft catalogue and reward
equivalence; Knowledge-ready membership; verified inventory scopes/usability; Craft1/result
attribution; contextual order quality/supply/goal equivalence; pack loading/persistence; and
safe Auctionator ownership/replacement remain open. Do not deduplicate Knowledge rewards by
localized name/output/quality/family/adjacent ID, or assume separate recipes mean separate rewards.

G03 research and candidate-page probe extension are complete, not the next executable queue.
A future engine/pack vertical slice may show conditional blocks and copyable Shopping, with
unknown/blocked targets explicit; that pilot cannot be accepted as the requested complete guide.
Exact source/schema/bridge scope needs a selected task. Approved
[interaction design](inscription-proposal.md) and [API constraints](g01-feasibility.md) remain.
