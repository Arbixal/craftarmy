# G01 — Guide feasibility and remaining API gates

Research is complete and accepted for report scope, including independent full static
review. That review did not independently execute commands; local documentation checks
were primary-attributed. Subsequent GP01/A1/B1/C1 probe implementation is complete.
Production guides remain unbuilt; no action, installation or publication is authorized here.

## Provenance

Public source research on2026-11-29 used Blizzard UI mirror
[ab5cb850a3f65e742959e379c4689353a2f4549f](https://github.com/Gethe/wow-ui-source/commit/ab5cb850a3f65e742959e379c4689353a2f4549f),
labelled12.1.5(70961). Relevant files under that revision:
`TradeSkillUIDocumentation.lua`, `TradeSkillUITypesDocumentation.lua`,
`CraftingOrderUIDocumentation.lua`, `CraftingOrderUISharedDocumentation.lua`,
`AddOnsDocumentation.lua`, `ItemDocumentation.lua`, `BankDocumentation.lua`,
`ContainerDocumentation.lua`, native Professions crafting/transaction/order helpers and
`ItemUtil.lua`. Declarations/private native usage are not installed-addon permissions.
Current TOCs target Interface120107; old evidence keeps its original build/scope.

## Manual Craft 1

`CraftRecipe` accepts explicit recipe/count/reagent/level/order/Concentration inputs;
native ordinary crafting dispatches from a click through a transaction. This is plausible
support, not hardware-event/taint/addon-call proof. `AllowedWhenUntainted` metadata is not
a universal security permission. Do not programmatically click native buttons as a bypass.

Before enabling: exact current GUID/generation/own ready profession/expansion, learned
recipe/variant/station/cooldown, usable stock and frozen exact allocations; Concentration
explicitly false by default. One deliberate click, one craft, no auto-retry/queue.
Recraft/salvage/enchant/dependent/order modes need distinct validation.

Craft-begin is not completion. Item result structures include operationID/reward/resource
fields but no declared recipeID; output item alone cannot establish attribution. Combine
guarded in-flight identity, result and post-operation skill/first-craft observations.
Abandon ambiguous attribution on drift. Previous/next recipes and first-craft flags do not
prove independent rewards. Any real craft test requires separate exact action/resource approval.

## Orders

`GetCrafterOrders`/nullable `GetClaimedOrder` expose cached data, not query coverage/age.
Requests are asynchronous, contextual, paged and throttled; bucket summaries do not supply
complete quality/stock detail. Numeric order/source enums need client evidence, not guesses.
`IsNPCCrafting` context is not the NPC/Patron order-type flag.

Claimability depends on learned recipe, state/expiry/limits/focus/quality and other native
checks. Native `ViewOrder`/`SetOrder` are private helpers, not verified public navigation APIs.
Keep review/claim/craft/fulfill in native UI initially. Own-reagent confirmations remain.

Only a verified goal-equivalent selected usable/claimed order supports conditional savings.
Customer output cannot satisfy owned-intermediate demand; supplied reagents are not player
stock. Keep baseline shopping, restore it on order loss and invalidate old previews.
Listing/reward flags alone prove neither fulfillment nor first-craft/skill credit.

## Inventory and materials

`C_Item.GetItemCount(itemID, includeBank, includeUses, includeReagentBank, includeAccountBank)`:

| Scope | Flags after itemID |
| --- | --- |
| Bags | false,false,false,false |
| Personal-inclusive | true,false,true,false |
| Warband-inclusive, explicit opt-in | true,false,true,true |

Inclusive totals overlap; never sum them. `ItemUtil.GetCraftingReagentCount` includes personal/
reagent bank; `characterInventoryOnly` controls account-bank inclusion, not bags-only mode.
Negative differences mean incoherent/unknown scopes, not stock to clamp into plausible zero.
CanViewBank/CanUseBank, loaded tabs, freshness and craft usability are separate evidence.
Events can invalidate but do not prove every tab loaded. No automatic other-alt deductions.

Exact reagent quality/slot/quantity and deterministic output units precede BOM expansion.
Use ceiling batches, allocate stock once, distinguish owned intermediates from buy alternatives,
and keep optional reagents/proc/skill-up contingency separate. Missing required identities or
schematics block exact dependent Shopping, not unrelated planning.

## Base bridge, loading and persistence

Dashboard selection already identifies GUID/profession generation/archive. Slash launch
must resolve current GUID independently. The addon-local namespace is not a public guide
registry. A narrow explicit bridge must return safe owned projections: legacy Storage reads
may return live tables. No raw DB/mutable internals or probe dependency.

Shared load-on-demand engine depends on base, expansion pack on engine, never base on every
pack. Discover via small metadata registry, then validate completed registration/version/
identity. `IsAddOnLoaded` returns loadedOrLoading and loaded: the first alone is not completion.
Missing/disabled/failed packs explain unavailability, not fallback to a guessed expansion.
No unload-on-switch promise. Schema/cache keys include GUID, expansion-profession, generation,
stable IDs and content version. Exact bridge/schema/migration/loader contract remains to settle.

## Content and integration

- Knowledge-ready is an access checklist, not just skill25. Final required gate membership
  and per-character applicability remain to curate.
- Practical Budget stop is a trainer/recipe progression boundary; missing prices alone
  do not block it. User confirms treatises reach cap with late green gains, not exact
  probabilities/counts or default Calm Hands investment.
- Complete first-craft catalogue/reward equivalence, recipe/access/schematic curation,
  deterministic intermediates and broader source coverage remain unfinished.
- Auctionator presence is not signatures, prices, ownership or safe replacement:
  [Q04](../questions/Q04.md). Keep fallback until verified.

## Next probe specification

The original probe proposal has been implemented, including candidate pages. Current commands,
budgets, trust/privacy boundaries and evidence limits live in the
[operational guide](guide-probe-validation.md), not old checkpoint permissions.
Reuse existing observations; any further focused native read/action needs its own scope.
Unavailable cases stay unrun/unknown, no purchases/build changes to manufacture examples.

See [route evidence](g02-route-validation.md), [candidate inventory](g03-catalogue-evidence.md),
[approved product design](inscription-proposal.md) and the [roadmap](../../PLAN.md).
