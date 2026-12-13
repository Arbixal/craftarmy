# G03 — Candidate catalogue and practical Budget stops

Research and GP01-C1 candidate-page implementation are complete. No production guide or
new native/action permission follows. Remaining outcomes live in [PLAN](../../PLAN.md).

## Confirmed policy

Budget stop is a practical progression boundary: useful trainer unlocks exhausted and
available recipes carried to suitable bands before costly/gated continuation. Not necessarily
a price optimum or hard green cutoff. Missing prices alone do not block curating it; exact
Inscription stopping skill remains unselected.

User confirms treatises reach maximum Inscription skill with late green gains. Accept as
user-supplied content, not new API proof, exact probabilities/counts or permission to spend
Knowledge/select Calm Hands. Gate access on actually learned recipes. Budget/Maximum can
share a recipe while remaining different goals. Do not repeat experimental crafting to
reconfirm the user statement or impose the obsolete95cap/mandatory Spark finish.

## Provenance and enumeration limits

Research2026-11-30: pinned UI mirror
[ab5cb850](https://github.com/Gethe/wow-ui-source/commit/ab5cb850a3f65e742959e379c4689353a2f4549f)
(12.1.5.70961), generated TradeSkillUI/recipe types and native profession helpers/list.
Native UI uses filtered IDs, previous-chain normalization and learned/unlearned groups.
Do not equate its screen with every independent first-craft reward, or call filter/apply/
default helpers in a read-only probe. Generated declaration gaps do not prove APIs absent.
No filter-independent exhaustive catalogue semantics have been established.

Secondary [recipe overview](https://www.wow-professions.com/midnight/inscription-guide)
provided exact spell-link targets below, not adjacent-ID guesses or authoritative schematics.
Munsell Ink1230017→245801correlates with the native schematic; treatise1230032→245757and
other linked recipe/output IDs correlate with cached orders. These S+N correlations do not
validate every native label, unlock band, reward or gain.

Relative difficulty enum Optimal0/Medium1/Easy2/Trivial3 supports current skill-up guidance,
not exact probabilities/all future color thresholds. maxTrivialLevel is not the green
transition. sourceType is not trainer unlock skill, requirements/met is not learned/craft
permission. Preserve nullable fields and disagreements with timestamps/context.

## Fixed candidate inventory — 29 recipes, eight pages

Ascending IDs, four per page, final page one. Labels are secondary reference text.
This is **not the complete catalogue**: profession-stat missives, vendor/renown/specialization
gear, decor, later-patch recipes and milling are not silently included or certified absent.

| Page | Recipe spell ID | Reference label |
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

Querying every page establishes at most this inventory's coverage, not every first craft.
Eleven treatise recipes are not eleven certified independent rewards/discoveries.

## Current probe behavior

Manual `/cagprobe catalogue <1..8>` only; no auto traversal. Membership true precedes info/
first-craft reads. Explicit false exclusion/unknown rows remain visible. Page metadata
declares curated-not-exhaustive coverage and requested/processed counts. Nil info stays
unknown; malformed/secret/error/context failure retains prior complete capture.

RecipeID, abilityID, learned/firstCraft flags, relative difficulty/source/category, skill-up
fields and previous/next identity remain separate. Individual recipe capture also has
schematics/requirements/output; pages do not bulk-fetch them or infer reward totals.
No enumeration/filter/navigation/crafting/orders/Auctionator call is added by pages.
Budgets/trust/privacy remain in the [probe operational guide](guide-probe-validation.md).
