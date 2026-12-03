# G01 — Inscription guide feasibility evidence

**Status: COMPLETE / PRIMARY ACCEPTED — research/report scope only.** 2026-11-29.
User approved G01 execution with “Yes”. SAME independent FULL STATIC review PASS; separate
PRIMARY acceptance checks4/4 PASS. Independent executable checks denied/unrun; native
feasibility remains unverified. No source implementation/install/native/game action authorized.
Contract: [TASKS G01](../../TASKS.md#g01-feasibility-contract).
Approved product direction: [guide design](inscription-proposal.md).

## Run ledger and protected start state

Baseline recorded **before G01 edits**. The existing PLAN/TASKS/design changes predate
G01 and must be preserved. G01 may change only this new report and its own TASKS area.

```json
{
  "head": "387d2d1d062fca55685c8269d5527143dde271d1",
  "indexTree": "21b64f842221e1f935bb0e031212a553a71fca43",
  "trackedCount": 226,
  "protectedCount": 226,
  "protectedManifestSHA256": "47138c7ff3899f03529a8c121e2ed80160fa9ba2bc0584354880b0ba64c18a40",
  "manifestAlgorithm": "Sort initial git ls-files paths plus docs/guides/inscription-proposal.md, exclude TASKS.md; concatenate path + NUL + SHA256(file bytes or symlink target text) + LF; SHA256 of UTF-8 record stream",
  "initialWorkingChanges": ["PLAN.md", "TASKS.md"],
  "initialUntracked": ["docs/guides/inscription-proposal.md"],
  "explicitHashes": {
    "PLAN.md": "be806840b5262da86098e2123f2af29b75184f527a3e7212c5f349639bb421cd",
    "TASKS.md": "d6723b81f38a7df9d8ddbe61d3fb4e7172bb770f2b27ce4768dbdb250965fd19",
    "docs/guides/inscription-proposal.md": "ed9e6354782829a1a8d4037277ed9c23176eac449768710b92c526141c38274c",
    "tools/check_dashboard.py": "9d19bb77f193afb0e8d4043cb176c821bf9e31d6a0838d871b5ebb1cb25f3d2e"
  },
  "initialReport": "ABSENT",
  "initialIndexChanges": "NONE"
}
```

The sorted record-stream digest commits to all 226 protected identities, rather than
printing every preserved historical document's hash here. Recompute against the unchanged
tracked set plus initial design path; exclude this newly created report and TASKS.
Initial index tree was obtained via `git write-tree`; it matched the already existing
HEAD tree and left HEAD/index unchanged. Do not repeat that object-writing command during
read-only validation; use HEAD tree identity and unchanged index entries/diff instead.

| G01 piece | Owner | Current state |
| --- | --- | --- |
| 1 — Recipe/action/order/pack evidence | PRIMARY | COMPLETE at static/repository level; native unrun |
| 2 — Inventory/content/export and next probe | PRIMARY | COMPLETE at research/specification scope; native gates open |
| 3 — Independent read-only review | SAME verifier; findings persisted by PRIMARY | COMPLETE — FULL STATIC PASS; executable checks denied/unrun |
| 4 — Report acceptance | PRIMARY | COMPLETE — research/report only, native gates remain open |

No Lua/client/native action checks run. PRIMARY checkpoint1 documentation checks PASS3/3:
structure/links (165Markdown/880local links/eight diagnostic hashes unchanged), scoped Git
whitespace, and protected-manifest/HEAD/index plus report whitespace. No failed/incomplete
documentation check. These checks do not validate game APIs or actions.

## Evidence vocabulary

- **Repository-observed:** implemented code/interface actually inspected in this repository.
- **Static-source supported:** behavior/declarations in a pinned public source snapshot;
  not proof of installed client behavior or addon permissions.
- **Candidate/secondary:** a possible API/route fact from incomplete/secondary evidence.
- **Unknown:** not established; never zero, absence, completeness or N/A.
- **Known incompatible:** demonstrated mismatch, with affected scope stated.
- **Native unrun:** no user/client execution in G01; cannot be relabelled PASS.

## Evidence domains

| Domain | Status at report creation |
| --- | --- |
| A — Recipe/manual action | Static/repository research addressed; permission/result semantics still native unrun |
| B — Crafting-order opportunities | Static/repository research addressed; live availability/credit/navigation unrun |
| C — Inventory/materials | Static APIs/current diagnostic inspected; freshness/usability native unrun |
| D — Inscription route/content | Secondary candidates/conflicts documented; route/catalogue not validated |
| E — Launch/expansion packs | Static/repository constraints addressed; bridge/load/isolation unrun |
| F — Auctionator | Release metadata and consumer evidence inspected; authoritative signatures/safe replacement unknown |

## Source register — pinned public evidence

S1–S9 refer to the public Blizzard UI **mirror**, revision
[`ab5cb850a3f65e742959e379c4689353a2f4549f`](https://github.com/Gethe/wow-ui-source/commit/ab5cb850a3f65e742959e379c4689353a2f4549f),
labelled **12.1.5 (70961)**, dated 2026-11-18. Inspected 2026-11-29; not installed-client proof.
Public source was read, not executed, imported into production or installed.

| ID | Source |
| --- | --- |
| S1 | [TradeSkillUI API/events](https://github.com/Gethe/wow-ui-source/blob/ab5cb850a3f65e742959e379c4689353a2f4549f/Interface/AddOns/Blizzard_APIDocumentationGenerated/TradeSkillUIDocumentation.lua) |
| S2 | [Recipe/schematic/operation/result structures](https://github.com/Gethe/wow-ui-source/blob/ab5cb850a3f65e742959e379c4689353a2f4549f/Interface/AddOns/Blizzard_APIDocumentationGenerated/TradeSkillUITypesDocumentation.lua) |
| S3 | [Native crafting page](https://github.com/Gethe/wow-ui-source/blob/ab5cb850a3f65e742959e379c4689353a2f4549f/Interface/AddOns/Blizzard_Professions/Blizzard_ProfessionsCrafting.lua) and [transaction](https://github.com/Gethe/wow-ui-source/blob/ab5cb850a3f65e742959e379c4689353a2f4549f/Interface/AddOns/Blizzard_ProfessionsTemplates/Blizzard_ProfessionsTransaction.lua) |
| S4 | [Order API](https://github.com/Gethe/wow-ui-source/blob/ab5cb850a3f65e742959e379c4689353a2f4549f/Interface/AddOns/Blizzard_APIDocumentationGenerated/CraftingOrderUIDocumentation.lua) |
| S5 | [Order/request/reagent structures](https://github.com/Gethe/wow-ui-source/blob/ab5cb850a3f65e742959e379c4689353a2f4549f/Interface/AddOns/Blizzard_APIDocumentationGenerated/CraftingOrderUISharedDocumentation.lua) |
| S6 | [Native order page](https://github.com/Gethe/wow-ui-source/blob/ab5cb850a3f65e742959e379c4689353a2f4549f/Interface/AddOns/Blizzard_Professions/Blizzard_ProfessionsCrafterOrderPage.lua) and [order view](https://github.com/Gethe/wow-ui-source/blob/ab5cb850a3f65e742959e379c4689353a2f4549f/Interface/AddOns/Blizzard_Professions/Blizzard_ProfessionsCrafterOrderView.lua) |
| S7 | [Addon API](https://github.com/Gethe/wow-ui-source/blob/ab5cb850a3f65e742959e379c4689353a2f4549f/Interface/AddOns/Blizzard_APIDocumentationGenerated/AddOnsDocumentation.lua) |
| S8 | [Native profession TOC](https://github.com/Gethe/wow-ui-source/blob/ab5cb850a3f65e742959e379c4689353a2f4549f/Interface/AddOns/Blizzard_Professions/Blizzard_Professions.toc) |
| S9 | [Native recipe schematic form](https://github.com/Gethe/wow-ui-source/blob/ab5cb850a3f65e742959e379c4689353a2f4549f/Interface/AddOns/Blizzard_ProfessionsTemplates/Blizzard_ProfessionsRecipeSchematicForm.lua) |

### A — Recipe state and manual Craft 1

**Repository-observed:** [Collectors](../../CraftArmy/Collectors.lua) lines313–357 guards
own visible/ready context, verified identity, source counter, revision and specialization
config; linked/guild/NPC-crafting/changing contexts fail closed. These are useful patterns,
not an existing recipe/action adapter. [Details](../../CraftArmy/Details.lua) does not
check learned recipes. [Commands](../../CraftArmy/Commands.lua) currently has no guide/craft
command or guide action driver.

**Static-source supported — S1/S2/S3/S9:**

| Read/action candidate | Exact declared inputs or observation | Limits |
| --- | --- | --- |
| `GetRecipeInfo` | `(recipeSpellID, recipeLevel?)` → nullable recipe info: learned, firstCraft, recipeID, skillLineAbilityID, previous/next recipe IDs, recipe type flags, canSkillUp/numSkillUps, disabled/craftable | A nil is unknown/loading, not unlearned. `numSkillUps` is not a success probability or guaranteed observed gain. |
| `IsRecipeFirstCraft` | `(recipeID)` → bool | Native form shows its bonus only in the learned, noninspection, nonrecraft context. False outside a qualified context must not imply reward already earned. |
| `GetRecipeSchematic` | `(recipeSpellID, isRecraft, recipeLevel?)` → schematic | Carries slots, type and quantityMin/Max. Unequal output bounds do not establish deterministic batch yield. |
| `GetCraftingOperationInfo` | `(recipeID, craftingReagents, allocationItemGUID?, applyConcentration)` → nullable operation | Projected quality/cost, not evidence of a craft or skill gain. Use explicit false for default Concentration policy. |
| `CraftRecipe` | `(recipeSpellID, numCasts=1, craftingReagents?, recipeLevel?, orderID?, applyConcentration?)` | No success return declared. A call cannot establish completion. Explicit `1`, correct reagent allocations, nil local-craft order and false Concentration are necessary but not yet sufficient for safe addon use. |

`CraftingReagentInfo` is **`reagent={itemID? or currencyID?}, dataSlotIndex, quantity`**
in S2, not the historical top-level `itemID` structure. Currency and item identity cannot
be conflated. Exact slot quantity/per-craft semantics require the schematic and native
validation; optional nil does not mean safe cheapest automatic allocation.

S3 native `GetCraftingReagentInfos` lines303–308 sends different reagent subsets for manual
versus automatic allocation. Therefore reproducing a call with a missing/empty reagent table
is not proof that chosen quality/cost constraints are enforced. Recipe types also differ:
`CraftEnchant` needs a target location, `CraftSalvage` a required target, and recrafts use
separate allocation/removal paths/warnings. Initially enable only ordinary item crafts
after validation; use native recipe opening for unsupported modes.

Native `CreateButton` invokes its transaction on an OnClick path. The generated
`AllowedWhenUntainted` secret-argument annotation is **not** a hardware-event/security
permission guarantee. Secondary search results include old `DoTradeSkill` hardware-event
reports, Classic `DoCraft` discussions and an emulator explicitly targeting a different
game build; none establishes Retail70961 permissions. Those are not implementation authority.
**Status: direct button plausible; addon permission/taint behavior unknown/native unrun.**

S1 events: `TRADE_SKILL_CRAFT_BEGIN(recipeSpellID)` marks a request/start, not completion;
item/currency result events carry result structures including `operationID`, first-craft
flag and amounts. Item results carry Concentration spent, but **no recipeID is declared
in the result structure**. Never infer attribution from output item alone or equate one
event to one skill-up. Future capture must combine a guarded in-flight recipe/context,
result evidence and post-operation recipe/base-skill observations; abandon ambiguous
attribution on context drift. Reward grouping across recipe levels/variants remains unknown:
previous/next IDs and first-craft flags alone do not prove independent Knowledge rewards.

**Smallest remaining native checks:** coherent own-recipe reads and before/after retention
without action first; separately approved one-click ordinary-item craft only with exact
user-selected recipe/reagent/resource scope. Confirm no unintended Concentration/quality
substitution, interruption behavior and before/after/result attribution. No automatic test
retry or secure-button/programmatic-click bypass is proposed.

### B — Crafting-order opportunities

**Static-source supported — S1/S4/S5/S6:** `GetCrafterOrders()` returns the current order
list; `GetClaimedOrder()` returns nullable claimed-order data. Neither alone identifies
successful query scope/completeness/freshness. `RequestCrafterOrders(request)` is asynchronous;
request fields include order type, selected skill-line ability, favorites/filter choices,
sorts, crafter flag, offset, callback and optional profession. Callback includes result,
order type, bucket-vs-detail mode, `expectMoreRows`, offset and sorted status. Respect request
readiness/throttling; native page uses `CRAFTINGORDERS_CAN_REQUEST`, focus/tab checks and
pagination. A bucket summary is not detailed stock/quality evidence.

Order records include spell/ability IDs, item ID, state, expiration/claim end, minimum
quality, recraft flag, reward/commission information and reagent entries. Each reagent entry
has source, slot index, basic flag and nested reagent identity/quantity. Numeric enum values
must be obtained from the actual client; no guessed public/personal/NPC/source constants.
Do not export customer names/GUIDs/notes/item-instance links for this feature's feasibility.

S6 checks station proximity and native order-tab availability on opening; native methods
such as `ViewOrder`/`SetOrder` are **private UI implementation**, not an established public
navigation API. Native order-mode opening also changes recipe/filter context. First probe
should observe orders after the user opens/queries them normally, not call request/open/
claim APIs or silently disturb the current UI. Detail navigation remains gated.

Native start checks include learned recipe, optional-slot availability, public claim limits
and inability to claim one's own order; claim limits have contextual exceptions in native
code, so don't reduce them to one guessed universal rule. `ClaimOrder` is explicitly marked
`HasRestrictions`; a valid-looking listing does not imply claimability. Native creation
checks cooldowns, reagent requirements and projected minimum quality. Its own-reagent
confirmation must not be bypassed. Craft and final fulfillment are separate operations.

Match a **goal**, not merely an output name: recipe/variant and actual eligible skill/first-
craft evidence must match; no assumption that a recraft earns an initial first-craft reward.
Customer receives the item, so the order cannot satisfy a later owned-intermediate demand.
`IsNPCCrafting` context and NPC/Patron order type are different concepts; verify their actual
behavior rather than accepting/rejecting an order from its name alone.

Supplied reagent/source/quality quantities are separate from player stock. Only an explicit
selected, currently verified claimed/usable order can back a conditional alternative; do
not reduce baseline shopping from an unclaimed listing or count a supplied reagent twice.
Expiry/release/lost context restores fallback demand and invalidates previews. Native result/
first-craft credit is unrun; listing flags and NPC bonus rewards do not substitute for it.

**Smallest remaining native checks:** inspect current native order-list/detail/claimed data
with query provenance declared unknown where unavailable; verify slot/source/quantity/quality
mapping and native limitations. No claim/craft/fulfill test until separately scoped approval.

### E — Dashboard launch and expansion-pack boundary

**Repository-observed:** [Dashboard](../../CraftArmy/Dashboard.lua) lines1301–1322 stores
the selected row and opens existing Details with GUID, skill-line ID, generation and archive
flag. That is the guide launch descriptor pattern to preserve, not a character selector.
[Commands](../../CraftArmy/Commands.lua) lines432–541 has addon-local `NS.runtime`, not a
public cross-addon registry; it must resolve `/ca guide` from current GUID, never dashboard
selection. [Storage](../../CraftArmy/Storage.lua) lines293–353 validates selected ownership
and returns expanded data/metadata through its handle boundary. Its legacy branch can
return live record tables; a future bridge must project/copy safe output, never expose DB
internals or assume every accessor is immutable. Core identity registries are Midnight-only.

[Base TOC](../../CraftArmy/CraftArmy.toc) currently loads eleven Lua files and only
`CraftArmyDB`; it is not a guide registry or load-on-demand content container. A small
explicit guide bridge/launcher is new work. Preserve existing commands and Details clicks;
do not put future pack-dependent state into dashboard scrolling paths.

**Static-source supported — S7/S8:** `C_AddOns` exposes metadata/info/loadability and
`LoadAddOn(name)` → nullable loaded flag and reason. **`IsAddOnLoaded(name)` has two returns:
`loadedOrLoading`, `loaded`.** A truthy first return is not completed registration. Reject
missing/disabled/failed or incompatible pack registration without guessing another expansion.
The native profession TOC demonstrates LoadOnDemand/dependency packaging, not proof that
our proposed addon metadata/load order has run. No unload-on-switch promise.

Keep shared engine and Midnight pack distinct; packs depend on engine, engine on base, no
base→all-packs dependency. A tiny known-pack metadata registry can discover choices before
loading route Lua. Cross-check actual registration version, expansion/skill-line and load
completion. Pure pack data has no login scan, timer, UI mutation or automatic selection.
Save/cache keys include explicit expansion-profession identity, generation and content
version; a new pack cannot reinterpret old observations. Old expansions need capabilities/
adapters, not guessed Midnight fields. Upcoming packs remain provisional/explicitly selected.

**Smallest remaining checks:** injected loader/registration/scope fixtures first, then a
separately approved engine/pack smoke test. The initial read-only recipe probe should not
need to change production storage/bridge/TOC merely to gather API evidence.

## Checkpoint 1 outcome

PRIMARY addressed A/B/E at static/repository scope. No native gate is closed. No external
blocker prevents independent C/D/F research. Next is piece2: inventory/content/Auctionator
and a read-only probe proposal, before independent review. Checkpoint1 documentation PASS3/3.

## Piece 2 — Materials, content and optional integration

### C — Inventory, quality and intermediate arithmetic

Additional pinned sources (same S1–S9 revision):
[Item API](https://github.com/Gethe/wow-ui-source/blob/ab5cb850a3f65e742959e379c4689353a2f4549f/Interface/AddOns/Blizzard_APIDocumentationGenerated/ItemDocumentation.lua),
[Bank API/events](https://github.com/Gethe/wow-ui-source/blob/ab5cb850a3f65e742959e379c4689353a2f4549f/Interface/AddOns/Blizzard_APIDocumentationGenerated/BankDocumentation.lua),
[Container API](https://github.com/Gethe/wow-ui-source/blob/ab5cb850a3f65e742959e379c4689353a2f4549f/Interface/AddOns/Blizzard_APIDocumentationGenerated/ContainerDocumentation.lua),
[ItemUtil](https://github.com/Gethe/wow-ui-source/blob/ab5cb850a3f65e742959e379c4689353a2f4549f/Interface/AddOns/Blizzard_FrameXMLUtil/ItemUtil.lua#L242-L248)
and [ProfessionsUtil](https://github.com/Gethe/wow-ui-source/blob/ab5cb850a3f65e742959e379c4689353a2f4549f/Interface/AddOns/Blizzard_FrameXMLUtil/ProfessionsUtil.lua#L140-L163).

**Static-source supported:**
`C_Item.GetItemCount(itemInfo, includeBank=false, includeUses=false,
includeReagentBank=false, includeAccountBank=false)` returns a numeric count. These are
inclusion flags, not independent exclusive bins or proof that caches are current/usable.
The existing [diagnostic probe](../../CraftArmy_Diagnostics/Probes.lua) lines44–53/352–367
already records bags, bags+personal/reagent bank, and an opt-in account-inclusive total.
It explicitly leaves freshness unknown. It is not a production stock-deduction service.

| Policy/read | Explicit flags (after itemInfo) | Interpretation |
| --- | --- | --- |
| Bags | false,false,false,false | Qualified current count; scope/quality still checked. |
| Default personal-inclusive | true,false,true,false | Includes bags: never add it to bag count. |
| Opt-in Warband-inclusive | true,false,true,true | Includes previous scopes: never add all three totals. |

Native `ItemUtil.GetCraftingReagentCount` always includes personal and reagent bank;
`characterInventoryOnly` controls **account-bank inclusion**, not bag-only inventory. Do
not call it assuming its name implements CraftArmy's independent bag/personal/Warband policy.
Raw counts should be preserved separately; a negative difference between snapshots is an
incoherent/unknown scope result, not negative stock to clamp into a convincing observation.

Bank `CanUseBank(bankType)` and `CanViewBank(bankType)` are separate declarations. Bank
open/close, bank-tab, personal slot and account-tab-slot events are observable invalidation
candidates, not evidence that all tabs have been loaded. Enum identities, remote cache
freshness and crafting usability need native evidence; frame visibility alone is inadequate.
`GetContainerItemInfo` may return nothing and includes itemID/stackCount/lock/binding and
**item rarity quality**, not reagent crafting rank. Quality variants need exact IDs/verified
reagent-quality metadata. Do not treat a bound item as universally unusable: it can be usable
by its owner; restrictions depend on the actual recipe/order/pool.

Pure planner contract remains: net owned intermediates first, then round up craft batches
using **verified deterministic output per craft**. If min/max outputs differ, preserve
uncertainty rather than treating their average as guaranteed. Expand only the chosen
buy-or-craft branch, aggregate shared inputs once, allocate exact usable quality pools once,
and keep expected versus contingency demand separate. No guaranteed random Multicraft/
Resourcefulness savings. Order-supplied allocations reduce only the selected order's
conditional player demand; they are never account stock or retained output.

**Remaining native gate:** compare one explicitly selected reagent's counts/scope/capability
observations during ordinary bank use; closed/unknown cache remains unknown. No item
movement, new bank tab, purchase or full bag export is needed or authorized by this report.

### D — Inscription content candidates and a substantive route conflict

Secondary guide pages inspected on 2026-11-29 (not game-data authority):

- [WoW-Professions leveling guide](https://www.wow-professions.com/guides/wow-inscription-leveling-guide)
  (mutable page; no page revision/date established by the retrieved text).
- [Method Inscription guide](https://www.method.gg/guides/midnight-inscription-profession-guide)
  (page says Roguery, 2026-03-05; many links explicitly target beta).

**Candidate milestones only:** both describe early milling/first crafts and specialization
access around base skill25, then trainer/first-craft work toward50. Maximum100 is a guide
claim consistent with historical repository Inscription evidence, not a fresh observed cap.
Neither source establishes the guide's complete Knowledge-ready access checklist. No
defensible price-backed **Budget stop** is established by this research; do not silently
adopt50/90/95 as its fixed definition. Trainer availability is not an economic breakpoint.

**Conflict requiring native/content validation:** WoW-Professions describes a treatise
continuation to100 with late uncertain gains. Method says treatises become grey at95 and
recommends alternate recipes after90. Both prescribe Calm Hands selection, and Method
additionally prescribes10 Knowledge investment. Neither recommendation is a valid default
under CraftArmy's preserve-build/no-required-investment policy. Selecting an initial tree,
buying ranks and learning the recipe are distinct gates; the exact requirement is unknown
until verified. Do not infer that10 points are universally required, or promise a default
build-neutral route to cap from these sources. Already-known validated recipes may be used;
new investment is an explicit optional branch. No investment is requested for evidence.

Representative **candidate recipe spell IDs**, copied as identifiers from the first page's
links, not inferred from labels or confused with output-item IDs:

| Candidate | Recipe spell ID | Research purpose / unresolved facts |
| --- | --- | --- |
| Faunatender's Baton | 1230055 | Ordinary item/first-craft candidate; verify learned state, schematic, skill band, reward and usability before any action test. |
| Munsell Ink / Sienna Ink | 1230017 /1230016 | Intermediate outputs; verify quantities per craft and exact input/quality variants. |
| Soul Cipher | 1230019 | Page lists both inks among inputs; check native schematic/output before using as an owned intermediate. |
| Codified Azeroot | 1230018 | Page lists Soul Cipher as an input; representative multi-stage dependency, not an approved BOM. |
| Thalassian Treatise on Inscription | 1230032 | Optional known-recipe/branch candidate; specialization requirement and late skill band conflict remain open. |

Thus an evidence-driven chain to inspect is **inks → Soul Cipher → Codified Azeroot**.
This is a candidate dependency shape, not validated quantities, output yield, quality or a
minimum-cost choice. Milling adds a targeted salvage/input-selection risk and uncertain
pigment yield; it must not be enabled through an ordinary-item CraftRecipe shortcut.
Guide quantities often describe craft operations while wiki snippets describe multiple
output items; resolve that unit difference via schematic, not arithmetic on page headings.

Full first-craft completion needs a maintained, expansion-qualified recipe/reward catalogue,
including unlearned/locked/discovery/Moxie/build/order cases and verified reward deduplication.
A journal filter or currently learned subset cannot prove exhaustive coverage. Other
sources/search results disagree on material ranks, milestone bands and weekly rewards;
none is adopted as authoritative. Weekly collection is outside this guide's current scope.
No copied route instructions, gear-equipping advice or purchases become task requirements.

The initially guessed `/midnight/inscription-leveling-guide` URL returned404; source discovery
found the actual `/guides/wow-inscription-leveling-guide` page. This is a URL correction,
not a claim that profession content is absent. Core route facts remain **candidate/native unrun**.

### F — Auctionator: public release known, safe integration still unverified

The [maintainer's CurseForge project](https://www.curseforge.com/wow/addons/auctionator)
and [release file9879114](https://www.curseforge.com/wow/addons/auctionator/files/9879114)
currently identify **357**, `Auctionator-357.zip`, dated2026-11-28 with Retail12.1.5 support.
That is public release metadata, **not the installed version**. Historical Q04 evidence
of installed341/method presence remains historical and does not establish current signatures.

Public repository lookups for `Auctionator/Auctionator` and `TheMouseNest/Auctionator`, and
the project-linked API wiki, returned404. The public file/download landing pages exposed
no direct source/download URL in inspected metadata; no package was installed, executed,
unpacked or written to disk. No authoritative current implementation was obtained. Search
indexes/DeepWiki/Context7 are secondary and include contradictory/retired “future API”
signatures. Do not turn them into an installed357 or341 integration contract.

Pinned consumer sources were actually re-read:

- [skillup-forever42fb022](https://github.com/cjber/skillup-forever/blob/42fb022a1e73840f8ba7fc255235389c34c676d7/UI/Shopping.lua#L116-L133)
  uses `ConvertToSearchString(caller, {searchString,isExact,quantity})` and
  `CreateShoppingList(caller,name,searches)`, including empty lists.
- [ShoppingConverter02dfc31](https://github.com/Tharavol/ShoppingConverter/blob/02dfc31ea58da832012e94f463decef94bf29406/Converter.lua#L143-L154)
  uses `GetShoppingListItems(caller,listName)` and `ConvertFromSearchString(caller,raw)`.

These corroborate **candidate** signatures only. No reliable installed-version ownership
token, safe replace/readback/rollback or empty-list behavior is established. Quantities,
reagent ranks versus item rarity, exact identity/localized names, price market/freshness/
coverage and partial-failure detection remain open. Unknown ownership blocks replacement;
recording a name in our own DB alone cannot prove another addon/user has not since changed it.

Recommendation: internal shopping + copyable text remain independently useful; disable
Auctionator method invocation/export until authoritative installed-version evidence and
explicitly scoped round-trip checks exist. The next probe may report namespace/method
presence/version **only**, not call any Auctionator function or inspect its SavedVariables.
No multisearch/temporary list or automatic price/list update. Preserve the single-list policy.

## Next-probe specification

### Recommendation: GP01 — standalone, session-only, read-only observation probe

**PROPOSED / NOT AUTHORIZED TO IMPLEMENT OR INSTALL.** G01 supplies this next task's
specification; it is not an executable source queue. Product direction is already approved;
this narrowly scoped technical probe proposal still needs explicit implementation approval.

Use a separate `CraftArmy_GuideProbe` addon, with **no SavedVariables and no production-addon
dependency/bridge changes**. This avoids changing accepted diagnostic snapshots/schema or
production collectors merely to learn recipe/order/count behavior. No action button in this
probe: it cannot test an actual CraftRecipe permission without a later explicit action scope.
It must never call craft/recraft/salvage/enchant, request/claim/release/fulfill orders, navigate
or filter profession UI, buy/train/spend/change gear, invoke Auctionator methods or upload data.

### Exact proposed nine-file manifest and ownership

| File | Future owner / purpose |
| --- | --- |
| `CraftArmy_GuideProbe/CraftArmy_GuideProbe.toc` | Implementer: Interface120105 candidate from existing target; exact four-Lua order below; no dependencies/SavedVariables/LoadWith. Confirm supported client metadata before installation. |
| `CraftArmy_GuideProbe/Core.lua` | Implementer: pure typed observations, sanitization, bounded report model, success retention and injectable environment. No load-time APIs. |
| `CraftArmy_GuideProbe/Capture.lua` | Implementer: explicit own-Inscription recipe/reagent/cached-order capture plans and guarded frame-step job; allowlisted reads only. |
| `CraftArmy_GuideProbe/SelfTests.lua` | Implementer: complete injected fixtures, forbidden-call spies and isolated test state; no live collection. |
| `CraftArmy_GuideProbe/Commands.lua` | Implementer: lazy `/cagprobe` driver, progress/cancel and sanitized copyable export; no base/diagnostic command changes. |
| `tests/guide_probe.lua` | Implementer: optional installed Lua5.1 runner of the same pure fixtures, no WoW or SavedVariables reads. |
| `tools/check_guide_probe.py` | Implementer: standard-library structural/TOC/manifest/docs/no-SavedVariables and protected-baseline checks; no downloading or code execution disguised as structure. |
| `docs/guides/guide-probe-validation.md` | Implementer: commands, API/permission boundaries, local results and proposed user-only validation protocol; instructions do not authorize install/native use. |
| `TASKS.md` GP01 status/delivery area only | PRIMARY prepares settled task; implementer updates assigned execution/checkpoint status after approval; PRIMARY persists independent review/acceptance. |

All are new except the narrowly assigned TASKS area. Preserve every other file, especially
existing diagnostic/core source/tests and this G01 evidence report. No third-party source
copying or module framework, install/dependency, README/AGENTS/config, history move or Git work.

### Capture/readiness/data contract

Proposed commands (not available today): `/cagprobe context`, `recipe <recipeID>`,
`inventory <itemID> [warband]`, `orders`, `status`, `cancel`, `export`, `selftest`.
Each recipe/inventory request targets exactly one validated numeric ID. PRIMARY supplies
candidate IDs from the evidence table; the user is not asked to research identifiers.

- Recipe/order plans require out-of-combat, own visible ready unstaged Midnight Inscription,
  positive current GUID held privately, base/child tuple `(773,2913,13,11)` corroborated
  from repository identity evidence, stable sourceCounter/config and revision/context.
  Explicit false linked/guild/NPC-crafting/changing guards are required, not nil defaults.
  Recipe membership must be confirmed with `IsRecipeInSkillLine(recipeID,2913)` before a
  learned/first-craft claim. Do not require knowledge trees to be recaptured or edited.
- Use `GetBuildInfo`, locale and coherent base/child profession info; permit only explicit
  recipe-info/schematic/first-craft/requirements/quality reads, and optional read-only
  operation preview with validated deterministic allocations and explicit Concentration false.
  Missing allocation evidence means preview unknown, not fabricated inputs.
- Capture recipe/ability IDs, recipe type/learned/first-craft/skill-up flags, output bounds,
  slot/data-slot/type/required quantities and exact available reagent identities/qualities.
  Separate unavailable/unsupported/unknown from false or0. No full recipe catalogue walk,
  generic global dump or parsing localized names into IDs; catalogue discovery remains a
  later bounded content task once representative behavior is known.
- Inventory plan is independent of profession-open readiness but requires safe current
  player context. Capture only the requested item count flags above and available bank
  can-view/can-use/type metadata; Warband is queried only with the explicit argument.
  No full bag contents or item-instance exports. Scope/freshness/usability remain independent
  evidence fields; the probe never emits a supposedly exact shopping deduction.
- Orders plan reads only current `GetCrafterOrders()`/`GetClaimedOrder()` results in the
  user-opened native order context. Never calls `RequestCrafterOrders` or UI methods.
  Unknown native query provenance means cached/partial/age-unknown, not current/exhaustive.
  Sanitize up to20entries with truncation/count/coverage explicit; no customer names/GUIDs/
  notes/links/order-instance IDs in export. Retain session-local ordinals for comparison.
  Source enums are observed values/mappings, not guessed constants; separate supplied
  quantities from player allocation and never mark a route complete.
- No actual craft/result listener needed initially; observe before/after coherent reads only
  when the player separately performs normal actions. A later action-specific probe has a
  distinct contract. No automatic event-triggered re-capture; events may invalidate/cancel
  in-flight context, including profession source changes, combat and relevant stock changes.
- Every read is protected/bracketed by the plan's identity and revision guards. One captured
  API unit per frame plus bounded constant guards; no synchronous drain. Maximum512units,
  512fields/64KiB serialized report,128entries per table/depth8/1024byte strings, five latest
  completed session captures. These are explicit probe budgets, not production account caps.
  On >100ms measured callback or exhausted budget, stop as INCOMPLETE; post-return timing
  is not preemption or native performance acceptance. No limit raising or hidden truncation.
- Cancel/close/combat/drift/nil/API error retires job ownership and stale callbacks. Retain
  the prior complete coherent report with its old timestamp, and show latest-attempt failure
  separately. Never publish partially refreshed data as a complete new capture.
- Copyable export shows build/version/source/time/coverage plus redacted typed observations.
  GUID is only an internal current-session guard, never exported; remove character/realm,
  instance links/customer notes and raw errors. A session-only `current player` label is
  sufficient. No file writes, clipboard API, saved data, automatic collection or network.
- Auctionator: metadata and namespace/method-presence checks only, guarded against loading
  state; no function calls, force-load or private DB access. Presence never means usability.

### Proposed implementation pieces and validation — future approval required

One synchronous project implementer, no child agents/parallel writers. Serial checkpoints:

1. **Implementation/testing:** scaffold exact manifest/core/read plans and pure fixture
   foundation, no gameplay calls. Return for PRIMARY scope/status checkpoint.
2. **Implementation/testing:** guarded capture scheduler/commands/export and complete fixtures/
   structural checker/validation guide. All dependent pieces block on unsafe/unsettled input;
   do not make the writer invent API semantics or unsupported quality allocation.
3. **Review:** independent read-only full source/fixtures/side-effect/contract review; PRIMARY
   persists findings, fixes return to the same writer and affected checks/review repeat.
4. **Acceptance:** PRIMARY local acceptance for the exact reviewed revision. Installation
   and read-only native checks require separate explicit target/operation approval afterward.

Already installed tools discovered2026-11-29: `/usr/bin/python3`, `/usr/bin/lua5.1`,
`/usr/bin/luac5.1`; none was installed or used to execute Lua for G01. Future exact commands,
after script inspection/GP01 execution approval:

```sh
python3 tools/check_dashboard.py
python3 tools/check_guide_probe.py
lua5.1 tests/guide_probe.lua
luac5.1 -p CraftArmy_GuideProbe/Core.lua CraftArmy_GuideProbe/Capture.lua CraftArmy_GuideProbe/SelfTests.lua CraftArmy_GuideProbe/Commands.lua
git diff --check -- TASKS.md CraftArmy_GuideProbe tests/guide_probe.lua tools/check_guide_probe.py docs/guides/guide-probe-validation.md
```

The future structural checker must also inspect new/untracked files' whitespace and compare
all protected initial identities; ordinary Git diff alone is insufficient. Retain the full
new-probe correctness/stress coverage: learned/unknown/unlearned; wrong profession/recipe/
alt/linked/order contexts; nil/malformed/secret/unavailable primitives; rare vs reagent quality;
nested reagent/currency schema; deterministic/variable output; state drift at every callback;
reentrancy, API exceptions, cancelled/superseded jobs, old callback retirement; output/table/
time budgets; counts overlap/Warband opt-in/unknown bank; cached/paged/expired order evidence;
privacy escaping/redaction; poisoned public output/immutable previous success; load-time
no-side-effect and **spies proving all forbidden actions/Auctionator calls remain uncalled**.
No accepted native test repeat, full-account dump or standalone display-cache crash study.

### Later native protocol and gates (not authorized by G01)

After approved probe implementation, independent review/local acceptance and explicit user-
only installation/read-only test approval: confirm actual build/Interface/addon versions;
observe own closed/ready/not-ready context, one representative already-known recipe and
one unavailable candidate if naturally present, compare native schematic/type/first-craft/
quantity labels, observe an existing intermediate chain without crafting, inspect one
item's ordinary bank scope with explicit Warband opt-in if chosen, and observe existing
native order results only where naturally available. Cancel/reopen/close should retain
coherent old report. User reviews sanitized text before sharing. No forced purchases,
profession changes, gear changes, new orders or resource spending to manufacture examples.
Unavailable cases remain UNRUN; failed/timing-stopped captures remain INCOMPLETE.

**Follow-on actions still need distinct approval:** actual manual Craft1 permissions/reagent
consumption, order fulfillment/first-craft credit, Auctionator signature/source inspection
and list round-trip, engine/pack smoke test, complete route/catalogue/Budget stop validation.
No base-addon integration should be approved from static source alone. The next probe can
reduce uncertainty without pretending it proves these action or full-content gates.

## Independent review and primary acceptance

**Checkpoint2:** all six evidence domains addressed; GP01 nine-file read-only probe
specification drafted, no probe source created. PRIMARY documentation checks PASS3/3:
structure/links(165Markdown/881local links/eight diagnostic hashes), scoped whitespace and
226protected identities/HEAD/index plus new-report whitespace. No failed/incomplete
documentation check. Lua/client/action tests remain UNRUN, not part of these passes.

**Independent review1: PARTIAL / acceptance INCOMPLETE. PRIMARY acceptance: PENDING.**
Verifier session `ses_ddac8f550ffeMBArXn2mFfU23m` independently read the full contract/report/
approved design, inspected the structural script and cross-checked repository/pinned public
source claims, representative IDs/treatise conflict and Auctionator metadata/consumer calls.
It identified **no substantive blocking finding** in the inspected research content.

Its shell identity/diff/check request was denied. Independent command execution, actual
baseline-relative TASKS delta, protected hashes and post-review preservation remain **UNRUN/
UNVERIFIED BY REVIEWER**, not PASS. No alternate-tool retry was made. PRIMARY's checkpoint
checks remain PRIMARY-only evidence. Review withheld acceptance pending PRIMARY supplying
the actual pre-G01 TASKS delta, current fingerprints/scope, frozen-report preservation and
post-review documentation/preservation evidence, then resuming the SAME reviewer.

This return is persisted before follow-up. No source/action capability gap is being disguised
as a report defect, and no denied reviewer command is being reattributed or retried. PRIMARY
may perform its separately approved checks and provide attributed results for static review;
independent executable checks remain denied/unrun. No acceptance until the review gate resolves.

No CI/hosting/IAM/deployment changes: platform review is N/A for this research/report task.
This does not authorize release, install, native checks or implementation. The initial
metadata invocation of `git write-tree` is explicitly disclosed in the baseline ledger;
no HEAD/index/protected-file drift resulted, and subsequent checks used read-only commands.

### PRIMARY comparison evidence supplied for SAME-reviewer resumption

**Producer: PRIMARY, not independently executed by reviewer.** The pre-G01 TASKS content
was reconstructed by inversing only these exact in-scope transformations, then SHA256-
checked against its recorded start-state hash:

| Initial region | Actual G01 delta supplied to review |
| --- | --- |
| Goal/authority, original lines175–179 | Replace pending DRAFT line with explicit user research-only approval and historical-label precedence; replace preparation-only sentence with later research approval. Product design/scope is not widened. |
| Serial-piece heading, original line229 | Rename approval-pending heading to approved research/report only; all four piece definitions/dependencies unchanged. |
| Run-state/report area, original lines281–287 | Replace unapproved/absent-report state with created-report/checkpoints1/2, source/native limitations and attributed PRIMARY checks; add read-only reviewer dispatch/frozen-report identity and returned denied/incomplete review status. |

The complete baseline-relative unified comparison was produced by PRIMARY from the exact
reconstructed start text versus actual current TASKS, not HEAD. Reconstructed initial hash
**`d6723b81f38a7df9d8ddbe61d3fb4e7172bb770f2b27ce4768dbdb250965fd19` MATCHES** the frozen
pre-edit value. Hence all non-G01 text, including pre-existing PLAN/UI task history, is
preserved. Compared TASKS snapshot hash:
`81abeecf8529d8943b8bd02f9aad6c0f13c4dce74e0d07ca9b4589d22973de80`.
Later changes to this TASKS area are review/acceptance bookkeeping only, not contract or
piece-scope changes; current fingerprints are supplied separately on resumption.

Complete working-tree scope from PRIMARY: tracked PLAN/TASKS modifications, untracked
approved design and new G01 report; no staged changes or other relevant untracked files.
Only TASKS/G01 report changed since G01 baseline. All226protected file identities still
match `47138c7ff3899f03529a8c121e2ed80160fa9ba2bc0584354880b0ba64c18a40`;
PLAN/design explicit hashes and HEAD/index remain as the run ledger. No source/test/tool/
configuration/private data changes. Research/probe sections are unchanged from the first
review; additions after its frozen hash are solely this review-result/comparison evidence.

Reviewer's denied shell commands remain **NOT RUN independently**. Supplying PRIMARY's
separately authorized comparison/check results does not turn them into independent execution.
The next review decision must expressly state whether full static content/evidence review
can be accepted with that limitation, or identify the remaining precise blocker.

### Independent review2 — COMPLETE / FULL STATIC PASS

SAME verifier `ses_ddac8f550ffeMBArXn2mFfU23m` resumed after receiving the attributed PRIMARY
comparison/preservation evidence and rereading the complete current report/contract. It
returned **COMPLETE; review acceptance PASS for research/report scope only; no findings**.
The earlier comparison-evidence blocker is resolved; review1's denied checks remain denied.

Reviewed candidate identities, explicitly **PRIMARY-computed**:
- Report SHA256 `02cc5dabed9e2f47e4cc2c5d9e46ced8d94f2f128c403c78cb28b70e25032841`.
- TASKS SHA256 `81abeecf8529d8943b8bd02f9aad6c0f13c4dce74e0d07ca9b4589d22973de80`.
- HEAD/protected identities as in the baseline; comparison covers unstaged PLAN/TASKS,
  pre-existing untracked design and new report, no staged changes. Only G01-authorized
  report/TASKS differences since G01 start, based on PRIMARY evidence.

Independent work: source/repository/content checks from review1 plus complete reread/static
assessment of supplied comparison evidence on resume. Reviewer did **not** execute shell,
hash, structure, preservation, Lua or native/action tests. It did not bypass/retry its denial.
PRIMARY's3/3 documentation/preservation checks and inverse reconstructions remain PRIMARY
results. PASS is neither independent executable verification nor runtime-feasibility acceptance.

The verifier identified no blocker to PRIMARY research-report acceptance. Native craft/order
behavior, inventory usability, complete route/catalogue/Budget stop, pack integration and
Auctionator safety remain open, not defects hidden by this result. Substantive changes
would require affected review/checks again. After this reviewed snapshot, only attributed
review/acceptance/run-state bookkeeping may change without a new substantive review.

### PRIMARY acceptance — COMPLETE for research/report, with open feature gates

PRIMARY separately accepts G01's actual output: all six domains researched and classified,
substantive recipe/source conflicts exposed, GP01 exact nine-file read-only probe and
validation/safety boundaries specified, independent FULL STATIC review PASS with denial
limits preserved. This is not craft/order/route/inventory/Auctionator runtime acceptance.

PRIMARY acceptance checks **4/4 PASS**:
1. Inspected `python3 tools/check_dashboard.py`:165Markdown files/881local links, eight
   diagnostic hashes unchanged; structure/links only, not Lua/client evidence.
2. `git diff --check -- TASKS.md docs/guides/g01-feasibility.md`: PASS.
3. Full tracked/untracked/staged/HEAD/index and protected-manifest plus new-report UTF-8/
   newline/trailing-whitespace audit: all226protected identities match, previous PLAN/design
   changes preserved and only G01 report/TASKS changed since the approved start state.
4. Exact inverse reconstruction matches pre-G01 TASKS hash and first-reviewed report hash;
   only G01 approval/status and report review/acceptance bookkeeping changed. The reviewed
   research, source claims and entire GP01 proposal remain unchanged.

No failed/incomplete PRIMARY documentation check. Reviewer executable checks remain DENIED/
UNRUN; Lua/client/source-action checks remain UNRUN. Final bookkeeping is checked again
before delivery; no substantive candidate correction or unreviewed implementation added.
Initial metadata `write-tree` invocation remains disclosed, not relabelled an approved Git
operation; its existing tree/HEAD/index/protected identities are unchanged. No further such
command, staging/commit/push, install or private/runtime access occurred.

**Run state:4/4 G01 pieces complete; no active agent/job.** Research/report approval is
consumed by this completed scope, not a perpetual source/native-operation permission.
**Exact next action:** user considers GP01 implementation approval for the proposed nine
files and pure/local tests only. PRIMARY must prepare/promote its full active task and
use one project implementer with bounded checkpoints after that approval. Installation/
native observations, any manual craft/order test, Auctionator calls/list changes and full
guide implementation remain separately gated; do not ask the user to repeat settled design.
