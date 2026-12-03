# G03 — Catalogue evidence and practical Budget stops

**Status: read-only research complete; probe extension proposed, NOT executable.**
PRIMARY, 2026-11-30. Authority/current queue: [TASKS](../../TASKS.md#g03--cataloguerecipe-evidence-and-clarified-budget-stop-policy).
No code, installation, native test, game action or Git mutation is authorized by this report.
The accepted [G02 report](g02-route-validation.md) is preserved; current clarifications below
supersede its affected planning assumptions without rewriting its historical evidence.

## User clarification — current planning authority

User describes the usual logical Budget stop as the point where no useful trainer recipes
remain to unlock and available recipes have been carried to a suitable skill band, perhaps
green. Further progression often becomes Spark-dependent in other professions. This is a
**practical progression boundary**, not a universally price-optimized breakpoint or a hard
green cutoff. Do not invent a numeric stop before examining the profession's recipe path.
Prices can explain costs or select validated alternatives; missing price data alone no
longer blocks defining this practical milestone. Affordability exceptions remain explicit.

User also confirms that **Inscription treatises can reach maximum skill**, with green
skill-ups near the end. Accept this as **user-supplied content confirmation** for planning;
do not require experimental crafting to settle G02's older 95-versus-100 source conflict.
Do not label it a newly captured client/API result or infer a precise probability/transition.

Consequences:

- Inscription Maximum skill need not have a mandatory Spark finish or arbitrary 95 cap.
- Treatise access still depends on the character's learned recipe/build. Confirmation of
  the skill range does not authorize selecting Calm Hands or investing Knowledge points.
- Budget and Maximum remain distinct targets even if the same accessible recipe spans
  both: the practical stop can precede a long green-skill-up continuation.
- The exact Inscription Budget skill is still to curate from trainer unlocks and suitable
  available recipe bands, not wait for a price optimizer. Green is useful guidance rather
  than a rule to apply indiscriminately to every intermediate or optional recipe.
- First-craft opportunities remain separate from guaranteed skill gains; no fixed craft
  count, reward total, unlimited treatise demand or automatic completion follows.

The clarification is recorded in the current TASKS body while the old probe baseline
protects PLAN. The next explicitly approved baseline transition must reconcile PLAN D08
and the guide's detailed policy without silently changing or weakening frozen identities.

## Sources and classifications

Retrieved 2026-11-30, public read-only access. No external source was executed or imported.
U = user clarification; C = pinned client-source declaration/usage; S = secondary recipe
link; N = existing supplied native packet; P = proposed contract. These are not interchangeable.

Client mirror revision [ab5cb850a3f65e742959e379c4689353a2f4549f](https://github.com/Gethe/wow-ui-source/commit/ab5cb850a3f65e742959e379c4689353a2f4549f)
is labelled 12.1.5 (70961), dated November 18 in the accepted G01 evidence. Matching the
reported client build makes it relevant, not proof of installed behavior.

| ID | Retrieved source | What it supports |
| --- | --- | --- |
| C1 | [TradeSkillUI declarations](https://github.com/Gethe/wow-ui-source/blob/ab5cb850a3f65e742959e379c4689353a2f4549f/Interface/AddOns/Blizzard_APIDocumentationGenerated/TradeSkillUIDocumentation.lua) | GetRecipeInfo is nullable; recipe membership, first-craft, requirements and schematic reads are separate functions. |
| C2 | [Recipe types](https://github.com/Gethe/wow-ui-source/blob/ab5cb850a3f65e742959e379c4689353a2f4549f/Interface/AddOns/Blizzard_APIDocumentationGenerated/TradeSkillUITypesDocumentation.lua) | Relative difficulty enum and recipe-info fields; requirements include met/type/name; schematic output quantities are separate. |
| C3 | [Native profession helpers](https://github.com/Gethe/wow-ui-source/blob/ab5cb850a3f65e742959e379c4689353a2f4549f/Interface/AddOns/Blizzard_ProfessionsTemplates/Blizzard_Professions.lua) | Native list uses GetFilteredRecipeIDs, recipe-chain normalization and separate learned/unlearned groups; filter helpers mutate native UI state. |
| C4 | [Native recipe list](https://github.com/Gethe/wow-ui-source/blob/ab5cb850a3f65e742959e379c4689353a2f4549f/Interface/AddOns/Blizzard_ProfessionsTemplates/Blizzard_ProfessionsRecipeList.lua) | Relative difficulty selects low/medium/high skill-up indicators and difficulty colors. No numeric gain probability established. |
| S1 | [WoW-Professions recipe overview](https://www.wow-professions.com/midnight/inscription-guide) | Explicit spell/item link targets and displayed trainer candidates. Link mappings, not authoritative native schematics or exhaustive coverage. |
| N1 | [Existing native evidence in TASKS](../../TASKS.md#g02--approved-read-only-midnight-inscription-route-validation) | Sample recipe1230017 and 11 cached orders contain stable spell/output IDs; no new capture. |

The public repository tree was retrieved without truncation to locate the native helper
files. This establishes source-file discovery coverage, not game-recipe coverage. Prior
WowDB403 and empty Wowhead retrievals were not retried or bypassed; S1's links were read
from S1 itself, not represented as fetched Wowhead content.

## Catalogue and skill-field findings

### Enumeration does not prove completeness

C3 around lines 836–850 iterates `GetFilteredRecipeIDs()`, gets recipe info, normalizes
through previous-recipe chains and checks expansion membership. Around 870–900 it groups
learned and unlearned entries; around 1157–1199 it reads/applies filters. Native screen
contents therefore must not be treated as all recipes or all independent first-craft rewards.
Do not call those native filter/apply/default helpers from a read-only probe, even if the
code would later restore the old settings.

`GetAllRecipeIDs` and `GetFilteredRecipeIDs` are absent from the inspected generated C1
function declarations; C3 nevertheless calls the filtered function. This is a documentation
gap, not evidence that either API is absent at runtime. No filter-independent enumeration
semantics sufficient to certify all Midnight recipes were established here. Rather than
invent them, the next bounded probe should query an explicit curated candidate list.

### Relative difficulty is usable evidence, not a probability model

C2 declares `relativeDifficulty` nullable, with enum Optimal0, Medium1, Easy2, Trivial3.
It separately declares `maxTrivialLevel`, `canSkillUp`, `numSkillUps`, `sourceType` (nullable),
`learned`, `firstCraft`, `categoryID`, recipe/ability IDs and optional previous/next IDs.
C4 maps Easy to the low-skill-up indicator and EASY_DIFFICULTY_COLOR; Medium and Optimal
have their own indicators. This supports collecting **current relative difficulty** to
help curate a practical stop. It supplies neither an exact gain probability nor all future
orange/yellow/green/grey thresholds. Do not turn maxTrivialLevel into the green transition.

`sourceType` is not itself a trainer unlock skill. Requirements/type/met do not replace
learned state or prove crafting permission. S1's displayed trainer thresholds remain
secondary claims until correlated with appropriate evidence. Current difficulty can change
with skill/context and must retain its observation provenance.

### Concrete identity progress

S1 explicitly links Munsell Ink spell1230017 and item245801, correlating its label to the
existing N1 schematic output without localized-name matching. Its treatise link maps
Inscription spell1230032 to the already observed cached order's output item245757; the
page also links item245757 under that label. Codified Azeroot spell1230018 and the tool,
missive and treatise spell IDs below similarly permit comparisons with existing order rows.
These are **S+N correlations**, not proof that the localized native name, complete schematic,
trainer threshold, first-craft reward or actual skill gain has been observed for every row.

## Fixed candidate inventory — 29 recipes, eight pages

These IDs are explicit S1 spell-link targets, not adjacent-ID guesses. This is a route
candidate inventory, **NOT the complete profession catalogue**. Seven profession-stat
missives, vendor/renown/specialization gear, decor, later-patch recipes and milling are not
silently included or certified absent. Display labels are secondary reference text only.

Proposed deterministic pages: ascending recipe ID, four entries per page, final page one.
Recipe IDs are identity keys; item IDs and skillLineAbilityIDs remain separate fields.

| Page | Recipe spell ID | S1 reference label |
| --- | --- | --- |
| 1 | 1230016 | Sienna Ink |
| 1 | 1230017 | Munsell Ink |
| 1 | 1230018 | Codified Azeroot |
| 1 | 1230019 | Soul Cipher |
| 2 | 1230020 | Hobbyist Rolling Pin |
| 2 | 1230021 | Hobbyist Alchemist's Mixing Rod |
| 2 | 1230022 | Hobbyist Scribe's Quill |
| 2 | 1230026 | Thalassian Treatise on Blacksmithing |
| 3 | 1230027 | Thalassian Treatise on Mining |
| 3 | 1230028 | Thalassian Treatise on Herbalism |
| 3 | 1230029 | Thalassian Treatise on Jewelcrafting |
| 3 | 1230030 | Thalassian Treatise on Enchanting |
| 4 | 1230031 | Thalassian Treatise on Leatherworking |
| 4 | 1230032 | Thalassian Treatise on Inscription |
| 4 | 1230033 | Thalassian Treatise on Tailoring |
| 4 | 1230034 | Thalassian Treatise on Alchemy |
| 5 | 1230035 | Thalassian Treatise on Skinning |
| 5 | 1230036 | Thalassian Treatise on Engineering |
| 5 | 1230037 | Thalassian Missive of the Quickblade |
| 5 | 1230038 | Thalassian Missive of the Peerless |
| 6 | 1230039 | Thalassian Missive of the Harmonious |
| 6 | 1230040 | Thalassian Missive of the Fireflash |
| 6 | 1230041 | Thalassian Missive of the Feverflare |
| 6 | 1230042 | Thalassian Missive of the Aurora |
| 7 | 1230050 | Vantus Rune: Radiant |
| 7 | 1230055 | Faunatender's Baton |
| 7 | 1230056 | Floratender's Crutch |
| 7 | 1230057 | Rootwarden's Lamp |
| 8 | 1230058 | Faunatender's Trust |

Querying every page could complete this candidate inventory only, not all first crafts.
No instruction to run all eight pages is issued. Existing first-craft false on1230017 is
not evidence about any other row. Eleven linked treatise recipes are not eleven certified
independent rewards or a guaranteed discovery sequence.

## Proposed GP01-C1 extension contract

**PROPOSAL / implementation approval required.** This is the recommended bounded next code
checkpoint, not another open-ended general research pass. It adds candidate observations
to the existing development-only/session-only probe, never production guide source.

### Exact proposed nine-file write manifest

- `CraftArmy_GuideProbe/Capture.lua`: fixed inventory and one explicit page capture plan;
  add difficulty/source/category fields to individual recipe captures without removing old fields.
- `CraftArmy_GuideProbe/Core.lua`: only page-model validation/export support if necessary;
  retain generic budgets, sanitization and success retention.
- `CraftArmy_GuideProbe/Commands.lua`: `/cagprobe catalogue <1..8>`; help/progress/window,
  no automatic page traversal or recapture. Existing commands remain compatible.
- `CraftArmy_GuideProbe/SelfTests.lua`: full retained fixtures plus new page/field/guard tests.
- `CraftArmy_GuideProbe/CraftArmy_GuideProbe.toc`: development-only version0.1.2-dev,
  same Interface120105, four-file order, no persistence/dependencies/production loading.
- `tests/guide_probe.lua`: only new fixture registration/runner compatibility if needed.
- `tools/check_guide_probe.py`: version/page structure checks; preserve original immutable
  contract, baseline, A1/B1 and all227protected identity checks without rebasing them.
- `docs/guides/guide-probe-validation.md`: new command, honest coverage/limitations and
  separately attributed local results; preserve earlier receipts and immutable evidence.
- `TASKS.md`: ordinary GP01_RUN_STATE checkpoint/status/PRIMARY review and acceptance only.

G01/G02/G03, PLAN, production/diagnostics/config/README/AGENTS and evidence remain frozen.
Writer must not modify the task's original baseline or A1/B1 bodies. The accepted source
manifest is the pre-change baseline, not a hash the new candidate must still equal. PRIMARY
records candidate identities separately. No package, Git operation, install or native call.

### Settled proposed behavior and limits

- Manual page request only, own ready unstaged Midnight Inscription, out of combat, same
  identity/revision/context trust boundary and ownership-retirement rules as accepted A1/B1.
  No alt/linked/guild/NPC/order context or fallback to a guessed profession.
- Page header: fixed inventory version, page/count/range, candidate total29, page count8,
  requested4-or-1, processed count and `coverage=curated candidates; not exhaustive`.
  A complete page is not a complete catalogue or an all-pages session claim.
- For each fixed ID: membership read first. Only on explicit true may info/first-craft
  reads proceed. False membership is a retained exclusion, unknown remains unknown.
- Project recipeID, abilityID, learned, firstCraft and separate IsRecipeFirstCraft result,
  canSkillUp/numSkillUps/maxTrivialLevel, relativeDifficulty, sourceType, categoryID,
  disabled/craftable, previous/next IDs. Missing fields stay unknown; preserve disagreements.
  No localized requirement prose, character identity, output-instance or private data dump.
- Nil recipe info is an explicit unknown row, not unlearned or successful recipe validation.
  Malformed/error/secret/context failure retires the attempt and retains previous complete
  evidence. All requested rows need terminal qualified or explicit unknown/excluded states
  before a page publishes; never silently truncate or drop an unavailable row.
- Individual recipe captures retain schematic/requirements/output/alternatives and add
  the three raw info fields relativeDifficulty/sourceType/categoryID. No bulk schematics,
  operation allocations, automatic following of previous/next IDs or inferred reward totals.
- Keep B1 limits unchanged: one captured API-read attempt and at most eight local processing
  checkpoints per frame; max512scheduled frames,100ms callback stop,512export fields/64KiB,
  500model fields/64512model bytes after diagnostic reserve. Five latest complete captures,
  existing per-table/depth/string bounds unchanged. Oversize/incomplete means no publication;
  never drop old fields or raise limits to fit a page.
- No GetFilteredRecipeIDs/GetAllRecipeIDs calls in this slice, filter/source/recipe navigation,
  profession UI mutation, training, purchases, Knowledge/reset/equipment/Concentration changes,
  craft/salvage/recraft, order calls or Auctionator invocation. No force-loading other addons.

### Serial execution and validation proposal

1. **Implementation/testing:** same project implementer, no children; preflight protected
   identities, add capture/model/new fixtures, retain all414existing cases; checkpoint return.
2. **Implementation/testing/documentation:** same writer adds command/help/version/checker/
   validation guide, completes full old+new fixture and structural/parse/preservation checks;
   checkpoint return with candidate manifest and exact results. No user-native tests yet.
3. **Review:** independent read-only verifier, PRIMARY persists findings before advancement;
   independent executable checks only if separately permitted. Corrections return to same writer.
4. **Acceptance:** PRIMARY exact-revision local checks. Manual install/update and any justified
   focused native capture require separate approval; no existing native suite rerun by default.

Required new cases: pages1/8 and every page boundary; invalid/missing/fractional page; fixed
29-ID inventory/order; member false/unknown; missing/nil/malformed/secret info fields; all
four difficulty values/unknown; conflicting first-craft flags; learned false versus unknown;
source/category zero/missing/invalid; stable context then drift/reentrancy/cancel/close/combat;
failed page retains prior recipe/inventory/order/page capture; scheduled/API/local/export
budgets including near-limit failures; no silent truncation; command smoke/window behavior;
forbidden-call spies, no auto page continuation, all existing order/batching/stress coverage.

Proposed commands, only after script inspection and implementation/local-test approval:
`python3 -B tools/check_guide_probe.py`, `python3 -B tools/check_dashboard.py`,
`lua5.1 tests/guide_probe.lua`, `luac5.1 -p` on the four probe Lua files, and scoped
`git diff --check` plus explicit untracked-file format/fingerprint checks. Installed Lua5.1
only; no dependencies installed, broad native suite or production Lua-crash work.

## PRIMARY review and next action

The practical Budget-stop policy and user-confirmed treatise-to-cap behavior are sufficient
to stop treating prices or the historical 95 claim as blockers to route planning. Remaining
work is recipe/access/difficulty/material curation and honest first-craft coverage, not a
new requirement to prove the user's report through experimental gameplay.

The proposed fixed-page extension avoids unsupported enumeration semantics and is useful
for the first guide's candidate content. It cannot certify every trainer unlock or a full
first-craft catalogue; that remains explicit. Existing native evidence is reused, not repeated.
PRIMARY review is not independent verification. Stop for the extension's implementation/
local-test approval; do not launch a writer from this research report alone.

## G03 validation receipt

PRIMARY documentation/evidence checks **6/6 PASS**, 0 failed/incomplete/unrun in this series:

1. Inspected `python3 -B tools/check_guide_probe.py`: development-only structure, original
   contracts/baseline,227protected identities, normalized TASKS and HEAD/index unchanged.
2. Inspected `python3 -B tools/check_dashboard.py`:168Markdown documents,893local links/
   anchors and eight frozen diagnostic hashes PASS; structural only.
3. Read-only report UTF-8/EOF/whitespace/section/scope checks:29unique ascending IDs,
   eight pages with counts4/4/4/4/4/4/4/1 and nine proposed file paths PASS.
4. Public-source assertions PASS:29exact S1 spell-link ID/label pairs, required C1 function
   declarations, C2 fields/difficulty enum and C3 filtered/normalized native list. Source
   retrieval only, no remote Lua execution or denied-database retry.
5. Read-only fingerprints PASS: accepted eight-file manifest, original227protected identities,
   G02 report and six TASKS JSON fence contents unchanged; exact expected untracked scope
   includes the separately authorized G02/G03 reports; HEAD/index unchanged.
6. `git diff --check -- TASKS.md docs/guides/g03-catalogue-evidence.md`:exit0. Untracked
   report formatting is explicitly checked by3, not falsely attributed to Git diff.

Receipts/recovery are in TASKS. PRIMARY only, not independent verification. No Lua execution
or game tests belonged to this report pass. Source retrieval proves source text only, not
runtime behavior, performance, probability or completed crafting. No source edits, installation,
gameplay, staging, commit, push or release occurred. The next extension remains unapproved.
