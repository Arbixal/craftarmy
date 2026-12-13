# Guide Probe — DEVELOPMENT ONLY

`CraftArmy_GuideProbe` is a manual, read-only, session-only investigative addon,
**excluded from production release archives**. No SavedVariables, dependencies, login
collection, forced loads or production/Diagnostics bridge. It is not a production guide.
**No release archive has been built/checked for this probe delivery.** Source isolation is
not packaging proof. Future production packages must explicitly exclude both development
addons. Installation, native observations, gameplay and publication need separate approval.

## Current status and evidence

GP01/A1/B1/C1 implementation, review and local acceptance are complete. Current TOC/report
version **0.1.2-dev**, Interface **120107**, report schema1. No active writer/native-test queue.
Local injected fixtures are not target-client API/taint/hardware/latency proof: unobserved
behavior remains **UNVERIFIED**. Old captures keep their original source/build attribution.

User-supplied12.1.5.70961samples: own context and recipe1230017/output245801; closed-bank
item245807bags/personal-inclusive0with can-view/use false; old0.1.0-devorders attempt stopped
incomplete at512units. Later0.1.1-devbounded cached orders collected11entries/19reagent rows/
19reward rows in121scheduled units. That completion proves neither age/query completeness,
claimability, action/reward credit nor native speed. Candidate-page/native coverage is not
established by local C1 tests. See [route evidence](g02-route-validation.md).

## Commands and window

Only slash registration occurs at chunk load when its host table exists. Controller/window/
events/frame work are lazy; no login print or capture. Native window is labelled DEVELOPMENT
ONLY, with close and selectable scrollable copy text, no gameplay action buttons.

| Command | Effect |
| --- | --- |
| `/cagprobe` or `/cagprobe help` | Fixed help; no collection/window creation. |
| `/cagprobe context` | Context/build/locale/time/Auctionator presence; closed context does not imply unlearned. |
| `/cagprobe recipe <recipeID>` | One own Midnight Inscription recipe after membership proof; no operation preview. |
| `/cagprobe catalogue <1..8>` | One fixed four-or-one candidate page; never auto-continues or claims exhaustive catalogue. |
| `/cagprobe inventory <itemID>` | Bags/personal-inclusive count, no Account-bank capability access. |
| `/cagprobe inventory <itemID> warband` | Explicit opt-in adds overlapping Warband-inclusive count/available Account-bank capability. |
| `/cagprobe orders` | Existing cached/claimed response in user-opened own OrdersPage/focus; no query/claim/navigation. |
| `/cagprobe status` | Progress only, no advancement/API reads. |
| `/cagprobe cancel` | Retire work, retain prior capture, no automatic retry. |
| `/cagprobe export` | Reopen/select private sanitized capture plus latest-attempt metadata; no new collection/clipboard/file/network. |
| `/cagprobe selftest` | Cancellable out-of-combat pure injected fixtures, not native API tests. |

Exact lowercase grammar; IDs whole decimal1..2147483647, catalogue page1..8. Reject signs/
fractions/exponents/hex/control/extra tokens/aliases, never echo raw input. Invalid commands
do not create capture/window work. Player opens profession/bank/orders UI normally; the
probe never opens/switches/filters/refreshes it. Commands schedule, never synchronously drain.

New work retires old. Esc/Close/hide/cancel/combat/applicable invalidation remove events and
OnUpdate. No hidden polling/auto-recapture. Reentrant partial window construction fails closed;
stale callbacks/cleanup cannot commit or retire newer ownership. Copy text restores from
private sanitized buffer. Reopen shows original observed time, never a relabelled fresh capture.
Failed presentation is not evidence collection succeeded.

## Read allowlist and provider trust

Only bounded schema projection, no generic native-table dumps/metatable-provided fields/raw
errors. Missing/secret/throwing/malformed required returns fail closed. **A1 trust assumption:**
native context/clock/secret-check primitives do not silently mutate prior observed state
within calls; actual changes/reentry synchronously invalidate/cancel/replace before publication.
Arbitrarily hooked silent mutations violate this contract. This is not universal atomicity proof.

### Context

- UnitGUID(player) private session guard, never exported; InCombatLockdown explicitly false.
- Bounded token version/build/locale, numeric Interface/server time; omit build date/free text.
- Open ProfessionsFrame; own nonlinked/nonguild/non-NPC/nonchanging ready context. Exact
  parent773/child2913/profession13/expansion11, learned-primary presence from roster.
- Positive specialization config and explicitly unstaged. GUID/sourceCounter/config/frame/
  revisions stable across reads/yields/publication.
- Orders additionally visible OrdersPage and near profession spell focus13. NPC crafting
  context is not an NPC order-type test.
- Required guarded issecretvalue; protected monotonic debugprofilestop or precise-seconds
  fallback. Missing/invalid/backward time stops; no native performance claim.

### Recipe and candidate pages

Membership `IsRecipeInSkillLine(recipeID,2913)==true` precedes reads. Info: matching recipeID,
ability/previous/next IDs, learned/firstCraft/craftable/disabled/type flags, numSkillUps/
canSkillUp/maxTrivialLevel; difficulty0..3/sourceType/categoryID nullable. Independent
IsRecipeFirstCraft and ordinal/met requirements retain disagreements, no localized prose.

Individual schematics: exact variant/type/outputID/min-max quantities, optional/required
slots/index/type/orderSource/quantity, nested reagent itemID-or-currencyID and variable
quantities. Invalid/reversed output bounds fail, never substitute another variant.
Observed positive reagent quality rank is not item rarity or a chosen allocation.
No operation API/allocation/result listener or earned Knowledge/gain/permission inference.

Pages use [fixed29-ID inventory](g03-catalogue-evidence.md#fixed-candidate-inventory--29-recipes-eight-pages).
Metadata: inventoryVersion1/page/pageCount8/candidateTotal29/range/requested/processed and
`curated candidates; not exhaustive`. True membership permits info; false exclusion/unknown
remain explicit. All rows terminal before publication, no hidden truncation. No full recipe
enumeration/filter mutation/bulk schematics/auto-following chains or reward deduplication.

### Inventory

GetItemCount flags after itemID:
bags false,false,false,false; personal-inclusive true,false,true,false; opt-in Warband-
inclusive true,false,true,true. Never sum overlapping totals or declare zero usable/fresh.
CanViewBank/CanUseBank use validated runtime Character/Account enums, Account only opt-in.
No guessed numeric enums, tab/item requests, full scans, movements or instance exports.

### Orders and Auctionator

Only cached GetCrafterOrders/GetClaimedOrder. Nil claimed is unknown, not confirmed absence;
empty cached list is not current/exhaustive absence. At most20entries; oversized incomplete.
Project spell/ability/item/type/state/expiry/claim/quality/recraft/fulfillable/reagent flags,
finite commission/cut, source/slot/nested reagent quantities and explicit reward identities.
No guessed enum names/savings/reward credit or identity inferred from links.

Auctionator metadata/loadedOrLoading-versus-loaded and raw API.v1/method-presence only
(ConvertToSearchString/CreateShoppingList/GetShoppingListItems/ConvertFromSearchString).
**No Auctionator method invocation**, force-load, internals, price/search/list mutation.
Presence is not verified signature/usability/ownership/replacement; see [Q04](../questions/Q04.md).

## Invalidation, budgets and privacy

Profession close/source/list/details/learn changes invalidate profession work; bag/bank/
reagent/account-slot changes invalidate affected stock work; crafting-order update events
invalidate order work. Invalidation records a small fixed reason, not an automatic capture.
Pinned declaration/event source: [UI mirror ab5cb850](https://github.com/Gethe/wow-ui-source/commit/ab5cb850a3f65e742959e379c4689353a2f4549f);
static names do not establish target-client timing/availability.

- One captured API-read attempt and at most8local checkpoints per frame; every scheduled
  frame counts, max512, no phase reset/yield-resume multiplication.
- Max100ms observed callback work stops incomplete after return; no preemption. Controller
  timing starts before detach/combat, rechecks after them and before capture/selftest advance.
  Idle gaps are not callback work; slow final guards/UI publication cannot become success.
- Export≤512fields/65536bytes, model≤500fields/64512bytes reserving12fields/1024bytes for
  latest attempt diagnostics. Per-table128entries/depth8/string1024bytes; five latest
  complete captures in session. These are probe limits, not production account caps.
- Stop on overrun/incomplete/error/drift/cancel; retain previous coherent model/time.
  No silent truncation, limit raising or partial new “complete” report.
- Diagnostics: fixed request/phase/counters/reason/observed-attempt state only, not raw
  user arguments/API errors. Export distinguishes latest failure from latest complete capture.
- Do not export character/realm/GUID/config/source IDs, order/customer/crafter IDs/names/
  notes, links/instances or raw errors. Internal identity guards are session-only.
- Reject secret values before inspection/stringification/comparison, propagate unsafe
  context retirement. Sanitization is bounded, not permission to share private captures.

## Validation and further observations

Use the [maintained runner](../../tools/README.md), not historical
`tools/check_guide_probe.py`/`tools/check_dashboard.py` snapshot validators. Runtime fixtures
remain in `tests/guide_probe.lua`; structural gates check current isolation/metadata/safety.
Local fixtures protect pages, counts/quotas, secret/privacy, errors, exact/over limits,
context drift/reentry and forbidden-call spies. No source-copy/hash-prefix checkpoint ceremony.

Any proposed manual installation/native observation must name exact target/version and
necessary checks. Reuse accepted context/recipe/inventory/order evidence, no routine broad
repeat. User reviews sanitized text before sharing. No forced learning/Knowledge/gear changes,
purchase/craft/claim/fulfill/export or resource spending to manufacture examples.
