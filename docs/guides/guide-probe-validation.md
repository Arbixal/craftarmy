# Guide Probe — DEVELOPMENT ONLY

`CraftArmy_GuideProbe` is a manual, read-only, session-only investigative addon,
**excluded from production release archives**. It is not a production guide or a
dependency of CraftArmy. It has no SavedVariables, addon dependencies, automatic
collection, login driver, forced loads or production/diagnostics bridge.

**No release archive exists or was built/checked.** The source-isolation check is
not a release-package check. Future packaging must explicitly allowlist production
addon folders and exclude both `CraftArmy_Diagnostics` and `CraftArmy_GuideProbe`.
No packager, installation, archive creation or publication is part of GP01.

Authority and immutable baseline: [active GP01 contract](../../TASKS.md#gp01-development-probe).
Research and remaining feasibility gaps: [G01](g01-feasibility.md#next-probe-specification).
The approved product design is not implemented by this probe.

## Evidence and gates

Local fixture results describe injected fakes, not real API return shapes, reagent
ranks, permissions, hardware/taint behavior, responsiveness or measured native
latency. **Target-client behavior is UNVERIFIED.** No addon was installed or used
in WoW by the writer. The first independent static review returned CHANGES REQUIRED
(R1/R2), subsequently closed under approved A1 by SAME-verifier STATIC PASS and
separate PRIMARY local acceptance of the old source. Those are historical gates,
not acceptance of the current **GP01-B1 bounded-batching/diagnostic correction**.
Historical R1 RED results remain evidence, not passing tests under unchanged semantics.
Current B1 implementation needs full-scope independent review and separate PRIMARY
acceptance. No writer self-acceptance or blanket native compatibility claim follows.
Prior G01 reviewer executable-check denial remains attributed to that reviewer;
writer/PRIMARY checks are not independent executable evidence or a denial bypass.

The TOC/report source version is now **`0.1.1-dev`**, Interface `120105`, schema1,
not proof of installed parity or compatibility. User manually installed/enabled old
`0.1.0-dev` and supplied focused native evidence: **4 PASS / 1 INCOMPLETE** (details
below and in TASKS). That old source's user-run checks do not validate B1. Manual
update and any focused native retry each require separate explicit approval. No gameplay
or Auctionator mutation authority follows from implementation, tests or review.

## Commands and window

Only the `/cagprobe` slash callback is registered at chunk load, and only when its
host table exists. The controller, window, event registrations and frame callback
are lazy. Nothing collects or prints at load/login. The private native window is
labelled **DEVELOPMENT ONLY** and says it is excluded from production releases.
There is one Close button and a scrollable, selectable copy box; no action buttons.

| Command | Effect |
| --- | --- |
| `/cagprobe` or `/cagprobe help` | Fixed usage text, without collection or frame creation. |
| `/cagprobe context` | Manual context/metadata/Auctionator-presence observation. Closed or unavailable profession frame can be reported without profession reads or a learned-absence claim. An open frame must qualify as safe own Inscription. |
| `/cagprobe recipe <recipeID>` | One verified own Midnight Inscription recipe, after membership proof. No catalogue walk or operation preview. |
| `/cagprobe inventory <itemID>` | Bags and overlapping personal-inclusive count, independent of profession-open state. No Warband count or account-bank capability access. |
| `/cagprobe inventory <itemID> warband` | Explicit opt-in adds overlapping Warband-inclusive count and available Account-bank capability reads. |
| `/cagprobe orders` | Existing cached crafter/claimed response only in the user's visible own native OrdersPage/focus context. No request/query/claim/navigation. |
| `/cagprobe status` | Reports progress without advancing the job or reading collection APIs. |
| `/cagprobe cancel` | Retires current work and leaves coherent old capture intact. No automatic restart. |
| `/cagprobe export` | Opens/selects sanitized latest capture plus latest observation-attempt metadata. No clipboard, file or network call. Does not advance work. |
| `/cagprobe selftest` | Runs the same pure injected fixtures on cancellable frame slices, out of combat; not a native API test. |

Use exact lowercase verbs/`warband`. IDs are whole decimal tokens, integer
`1..2147483647`; prefixes, signs, fractions, exponents, hex, suffixes, control bytes,
extra arguments and injection-like strings are rejected. No raw input is echoed
or saved in reports. Unknown input displays fixed usage without collection reads.
Only primitive secret-safety checks and the usage-output callback can run on that path.

The player opens ordinary profession, bank and order UI manually. The probe never
opens, switches, filters or refreshes it. Capture commands schedule work, not a
synchronous drain. Starting new work replaces old work. Reentrant start requests
during partial window construction fail closed; no partially configured UI is
published. Reentrant/stale callbacks cannot commit or retire a newer owner.

Esc, Close, hide, cancellation and applicable invalidation stop the job. After
retirement, event and OnUpdate handlers are removed; there is no closed-window
polling or automatic retry. User edits to copy text are restored from the private
sanitized buffer; text remains selectable. Native scroll/copy/keyboard behavior is
still unverified. Reopening/exporting shows old observed time rather than relabeling
it fresh. A failed UI presentation is not proof that native data collection succeeded.
On completion the window already contains the sanitized export: `export` is optional
reopen/select, not a second collection step. Progress/status show the fixed phase and
safe `api / project / list / encode` work summary without advancing collection.

## Read allowlist, context and projections

All runtime access is injected. Required calls fail closed on unavailable, secret,
throwing, malformed or unsafe returns. Raw errors never become report text. Native
tables are not cloned or enumerated generically: only schema fields below are
projected with bounded list validation. Metatable-provided data fields are rejected;
the only method receivers are explicitly held native UI objects.

**Approved GP01-A1 provider boundary:** native read-only context/clock/secret-check
primitives are trusted not to silently mutate previously observed state inside
their calls. Actual state changes and reentrant actions must synchronously notify
Invalidate/cancel/replace before publication. Arbitrarily hooked primitives that
silently change state without notification violate this provider contract; their
safety cannot be certified by the probe. This is an explicit user-approved trust
assumption, NOT target-client/API evidence or a universal atomicity guarantee.

### Context and metadata

- `UnitGUID("player")` is a private same-session identity guard, never exported.
- `InCombatLockdown()` must be explicitly false. Missing/unknown is not safe.
- `GetBuildInfo()` exports only bounded token-form version/build and numeric
  interface; date/free text is omitted. `GetLocale()` and `GetServerTime()` supply
  token-form locale and observed time. No name/realm/class/alt/DB inspection.
- `ProfessionsFrame:IsShown()`; for recipes/orders (and open-frame context capture),
  explicit false `C_TradeSkillUI.IsTradeSkillLinked`, `IsTradeSkillGuild`,
  `IsTradeSkillGuildMember`, `IsNPCCrafting`, `IsDataSourceChanging`, plus explicit
  true `IsTradeSkillReady` are required.
- `GetBaseProfessionInfo`/`GetChildProfessionInfo` must coherently identify own
  primary Inscription: parent `773`, child `2913`, profession `13`; the established
  tuple qualifies expansion `11`, not a localized label. First two `GetProfessions`
  positions and `GetProfessionInfo` parent ID prove learned-primary presence only.
- `C_ProfSpecs.GetConfigIDForSkillLine(2913)` must be positive and
  `C_Traits.ConfigHasStagedChanges(config)` explicitly false. Private GUID, sourceCounter,
  config, frame state and relevant revisions must remain stable at reads/yields/publication.
- Orders additionally require `ProfessionsFrame.OrdersPage:IsShown()==true` and
  `C_TradeSkillUI.IsNearProfessionSpellFocus(13)==true`. Missing/drifting OrdersPage
  disables capture; NPC crafting mode is not an NPC order-type test.
- `issecretvalue` is required as a guarded safety primitive. Safe monotonic clocks
  use `debugprofilestop`, otherwise `GetTimePreciseSec()*1000`. Neither is client
  performance certification. Missing, invalid or backward time stops work.

### Recipe

First `C_TradeSkillUI.IsRecipeInSkillLine(recipeID,2913)==true`, then:

- `GetRecipeInfo(recipeID)`: matching recipeID; skillLineAbilityID, previous/next IDs;
  learned, firstCraft, craftable, disabled; numSkillUps, canSkillUp, maxTrivialLevel;
  isRecraft/isSalvageRecipe/isEnchantingRecipe/isGatheringRecipe/isDummyRecipe flags.
- `GetRecipeSchematic(recipeID,false)`: matching ID, recipeType, outputItemID,
  quantityMin/quantityMax, isRecraft, hasCraftingOperationInfo. Reversed output bounds
  or unresolved recipe-variant mismatch is incomplete, never silently substituted.
- Slot projections: slotIndex, dataSlotIndex, dataSlotType, reagentType, required,
  hiddenInCraftingForm, orderSource, quantityRequired; bounded reagents and
  variableQuantities. A reagent has exactly one positive itemID or currencyID.
  Variable entries are nested `reagent={itemID?,currencyID?}` plus numeric `quantity`.
- Available `GetItemReagentQualityByItemInfo(itemID)` records an observed positive
  integer rank; nil stays unknown, absent API unsupported. It is not item rarity,
  an inferred quality choice, or evidence of support for arbitrary future ranks.
- `IsRecipeFirstCraft(recipeID)` records its independent raw boolean/unknown.
  `GetRecipeRequirements(recipeID)` exports only ordinal/met, not localized names.

All these are observations, not earned Knowledge, a completed route, guaranteed
skill gain or a validated allocation. `operationPreview="not collected"` is explicit:
there is no user-selected allocation, so no operation API is called. No result listener.

### Inventory

`C_Item.GetItemCount(itemID, includeBank, includeUses, includeReagentBank, includeAccountBank)`:

| Scope | Four flags after itemID |
| --- | --- |
| Bags | `false,false,false,false` |
| Personal-inclusive | `true,false,true,false` |
| Warband-inclusive, opt-in only | `true,false,true,true` |

These totals overlap. They are never summed, converted into a shopping deduction or
declared usable/fresh from zero. Optional `C_Bank.CanViewBank`/`CanUseBank` receive
validated runtime `Enum.BankType.Character`, and `Account` only with opt-in. Missing
enums/capabilities/nil remain unknown. No hardcoded numeric bank enums, tab requests,
item data requests, full bag scans, movements or item-instance exports.

### Orders and Auctionator

Only `C_CraftingOrders.GetCrafterOrders()` and `GetClaimedOrder()` are read. Cached
age/query provenance, completeness and availability remain unknown even for empty
tables. A nil claimed response is no qualified claimed observation, not confirmed absence.

- Up to 20 entry ordinals with spellID, skillLineAbilityID, itemID, orderType,
  orderState, expirationTime, claimEndTime, minQuality, isRecraft, isFulfillable,
  reagentState, finite tipAmount/consortiumCut. Expired records remain cached evidence,
  not an opportunity or a promise of availability.
- Reagents: slotIndex/source/isBasicReagent; nested reagentInfo dataSlotIndex/quantity
  and nested itemID-or-currencyID reagent. No assumed player allocation or order savings.
- NPC rewards: only explicitly supplied currencyType/count/itemID. Item links are
  not parsed to invent itemID. Claimed/cached identity matching is not inferred.
- Order IDs, names, customer/crafter GUIDs, notes, links and instance identifiers
  never enter public models or serialization. A >20 list is `orders_truncated`/
  incomplete, not a complete report with a full-count/current-absence claim.

Auctionator reads are only `C_AddOns.GetAddOnMetadata("Auctionator","Version")`,
`IsAddOnLoaded("Auctionator")` (loaded-or-loading and loaded retained distinctly),
and raw namespace/API.v1/method presence for ConvertToSearchString, CreateShoppingList,
GetShoppingListItems, ConvertFromSearchString. Missing metadata/presence stays unknown
or false presence, never usability. No API method is invoked, addon force-loaded or
private DB inspected. Signatures, ownership, prices and safe list replacement remain unknown.

## Invalidation and source evidence

All public-source references below are pinned to Blizzard UI mirror revision
`ab5cb850a3f65e742959e379c4689353a2f4549f`, labelled 12.1.5(70961). They support
declaration/identifier choices, not runtime availability or permission.

- [TradeSkillUI events/API](https://github.com/Gethe/wow-ui-source/blob/ab5cb850a3f65e742959e379c4689353a2f4549f/Interface/AddOns/Blizzard_APIDocumentationGenerated/TradeSkillUIDocumentation.lua):
  TRADE_SKILL_CLOSE, TRADE_SKILL_DATA_SOURCE_CHANGING/CHANGED, TRADE_SKILL_LIST_UPDATE,
  TRADE_SKILL_DETAILS_UPDATE, NEW_RECIPE_LEARNED invalidate profession-dependent jobs.
- [Container events](https://github.com/Gethe/wow-ui-source/blob/ab5cb850a3f65e742959e379c4689353a2f4549f/Interface/AddOns/Blizzard_APIDocumentationGenerated/ContainerDocumentation.lua):
  BAG_UPDATE/BAG_UPDATE_DELAYED invalidate inventory and stock-dependent recipe/order flags.
- [Bank events](https://github.com/Gethe/wow-ui-source/blob/ab5cb850a3f65e742959e379c4689353a2f4549f/Interface/AddOns/Blizzard_APIDocumentationGenerated/BankDocumentation.lua):
  BANKFRAME_OPENED/CLOSED, BANK_TABS_CHANGED, PLAYERBANKSLOTS_CHANGED invalidate stock;
  PLAYER_ACCOUNT_BANK_TAB_SLOTS_CHANGED is registered only on explicit Warband opt-in.
- [Order events/API](https://github.com/Gethe/wow-ui-source/blob/ab5cb850a3f65e742959e379c4689353a2f4549f/Interface/AddOns/Blizzard_APIDocumentationGenerated/CraftingOrderUIDocumentation.lua):
  CRAFTINGORDERS_CAN_REQUEST, HIDE_CRAFTER, CLAIMED_ORDER_ADDED/REMOVED/UPDATED,
  UPDATE_ORDER_COUNT, UPDATE_REWARDS, UNEXPECTED_ERROR (each with CRAFTINGORDERS_ prefix)
  invalidate cached-order work. No server request or result attribution is implied.
- [PlayerScript event](https://github.com/Gethe/wow-ui-source/blob/ab5cb850a3f65e742959e379c4689353a2f4549f/Interface/AddOns/Blizzard_APIDocumentationGenerated/PlayerScriptDocumentation.lua):
  PLAYER_IN_COMBAT_CHANGED invalidates current work without interpreting its payload;
  every frame also requires explicit out-of-combat state. Even combat exit does not restart.
- Recipe and order nested schemas are G01 sources S2/S5. OrdersPage identity is the
  contract's pinned native ProfessionsFrame registration, not a guessed alternative frame.

Only applicable events are registered during an active job. Registration must return
explicit true; unavailable/throwing/unknown/rejected registration makes the attempt incomplete; no invented
alternate event or payload interpretation. Invalidation never triggers collection.

## Bounds, retention and privacy

- Per capture: at most 512 scheduled units, 512 serialized fields, 64 KiB including
  latest-attempt metadata, 128 entries per table, depth 8 and 1024 bytes per string.
  Export is deterministic JSON with ordinal-keyed objects, not JSON arrays. Latest-attempt
  metadata is merged at the root so it does not add depth to nested reagent projections.
   Encoding allows500observation-model fields and64512bytes, reserving12fields and
   1024bytes for the latest-attempt envelope INSIDE the unchanged export caps. No
   observation projection is omitted to fit. Oversize required data stays INCOMPLETE.
- Each Step/frame has at most8local checkpoints and1captured API-read attempt plus
  bounded context guards; one coroutine.resume only. A checkpoint is a projected
  scalar/presence field, bounded list scan/visit or encoded scalar/table node. Yields
  happen BEFORE work that would exceed that frame's quota. Remaining allowance is
  shared across table/list/phase boundaries, including collection→encoding. Units
  remain scheduled frames, not micro-checkpoint/API/order counts or milliseconds.
  Owner and monotonic timing qualification precede each next claim. A >100 ms measured callback/unit stops
  incomplete after return; it cannot be preempted. Idle time between frames is not
  callback time. Limits are not raised to force completion.
- Progress callbacks are owner/timing guarded before final publication. Report-presentation
  cleanup occurs after collection; a UI-only failure is not native data validation.
  After the final guarded context and monotonic clock/secret checks, a callback-free
  local fence compares active ownership and relevant inventory/profession/order
  revision witnesses with the qualified context. No injected callback or yield
  intervenes between that fence and the private model/history/attempt commit.
  No unmeasured context read, extra atomic API or timing waiver was introduced.
- Five latest coherent complete captures retained privately for the current session;
  only the latest is exported. Failed/incomplete/truncated attempts never evict success.
  Public status/model tables are independent copies. No env, GUID or native object escapes.
  This qualification depends on GP01-A1's provider trust/notification boundary above;
  historical silent-mutation R1 evidence below is outside that amended provider contract.
- Latest-attempt metadata includes a request label derived only from the validated
  verb, positive numeric ID and explicit Warband flag, never raw slash input. Pure
  attempt initialization precedes fallible controller preflight and does not collect
   or replace the old observed capture. Its12field worst case is: root1 + original
   attempt5(status/kind/request/units/reason) + phase1 + work container1 + counters4.
   The model allowance was explicitly reallocated506→500, not the total cap raised.
- Selftest is a sequence of pure fixture slices, not a single 512-unit data capture.
  Each fixture's capture obeys the same caps. Complete stress/yield coverage can require
  many frames; there is no synchronous slash-stack drain or weakened in-client suite.
  Cancel/close/combat/time failure makes the suite incomplete, never PASS.
- No persistence, clipboard, file, network, account authentication, gameplay mutation,
  crafting/recraft/salvage/enchant operation, order request/claim/fulfill/release, buying,
  training, gear changes, Knowledge spending, filtering or Auctionator invocation.

### Latest-attempt diagnostics — B1

`latestAttempt` retains status/kind/request/units/reason and adds fixed `phase` and
`work={apiReads,projections,listSteps,encodedNodes}`. Phase is one of context, metadata,
recipe, inventory, orders_scan, orders_project, claimed, encoding, publish; idle may
omit diagnostics. Tokens never contain method labels, native/user text or raw errors.
Counters start0 and count **begun** captured-read attempts/checkpoints only, not successful
reads, context guard reads, native elapsed time or completeness. A waiting yield claims
nothing. Presence fields count as projections. Bounds: apiReads<=512; sum of the three
local counters<=4096; units<=512. Counter values need not equal each other or units.

Cancellation/invalidation/failure retains that exact attempt's phase/counters; replacement
starts a fresh context/zero-work attempt, and stale/busy callbacks cannot advance it.
Controller preflight failure is context/zero-work at zero units (R2). Published status/work/
model views are independent copies. Export appends only fixed tokens and bounded scalar
counters to already-encoded model text; no report walk/native callback on the slash stack.
The sibling work container adds no observation-model depth. Conservative worst metadata
(maximum request/reason/token/counter widths, even mutually unattainable counter maxima)
fits below1024bytes. Fixtures also cover an actual500field order model with12failed-attempt
fields, an exact64512byte synthetic retained model, and deepest permitted scalar leaves
before/after failure. These are pure bound proofs, not native cache shapes/performance.

## Local checks and execution ledger

Inspect scripts first, then run from repository root with already installed tools:

```sh
python3 tools/check_diagnostics.py
python3 tools/check_dashboard.py
python3 tools/check_guide_probe.py
lua5.1 tests/guide_probe.lua
luac5.1 -p CraftArmy_GuideProbe/Core.lua CraftArmy_GuideProbe/Capture.lua CraftArmy_GuideProbe/SelfTests.lua CraftArmy_GuideProbe/Commands.lua
git diff --check -- TASKS.md CraftArmy_GuideProbe tests/guide_probe.lua tools/check_guide_probe.py docs/guides/guide-probe-validation.md
```

The new stdlib checker reads no addon code as executable code. It verifies exact TOC,
development exclusion statements, production TOC isolation, owned-file UTF-8/EOF/
whitespace/private-path rules, frozen baseline body and exact PRIMARY-owned GP01-A1/
GP01-B1 body identities,0.1.1-dev TOC/report parity and diagnostic reserve/names,
227 protected dirty-baseline
identities, normalized TASKS, tracked paths/HEAD/index. It parses the local Git index
as data and fails closed on unsupported formats; no Git process, shell or download.
It does not inspect installed addons, runtime/private files or an archive. A separate
read-only scope comparison accounts for untracked files; no staging to expose them.

Writer checkpoint1: 150/150 pure fixtures and three-module syntax PASS (2/2 groups).
Its initial 134/139 failure and corrections/coverage expansion are retained in TASKS.
PRIMARY preflight 3/3 and checkpoint1 preservation evidence remain PRIMARY-attributed.

Writer checkpoint2 interim: expanded 249/249 pure fixtures and four-module syntax
PASS before further depth/envelope, final-unit observer and coverage additions.
The first six-group run passed5/6: diagnostics, dashboard (166 Markdown/884 local
links/eight frozen diagnostic hashes), 267/267 fixtures, syntax and scoped whitespace.
The new checker rejected a pre-existing historical runtime-path reference in protected
TASKS text. Corrected its private-path scan to the writer-owned run-state body (all
eight new files remain fully scanned), without changing protected history or baseline
checks. Added explicit unknown-event-registration rejection coverage afterward.
Writer final six-group rerun2026-11-30: **6/6 PASS**, every command exited0:

| Group (commands above, same order) | Actual result |
| --- | --- |
| 1 — diagnostic structure | PASS; nine required files/exact diagnostic TOC/schema naming; no Lua execution. |
| 2 — dashboard/docs/protected diagnostics | PASS; 166 Markdown files, 884 local links/anchors, eight diagnostic hashes unchanged. |
| 3 — development probe structure/baseline | PASS; eight owned files, exact TOC/dev isolation, 227 protected identities, normalized TASKS, tracked paths/HEAD/index. No archive check. |
| 4 — complete pure Lua suite | PASS268/268; all original150 foundation cases retained, plus command/UI/event/load-isolation/observer/boundary coverage. |
| 5 — four-module Lua syntax | PASS; Core/Capture/SelfTests/Commands. |
| 6 — scoped Git diff whitespace | PASS; new/untracked-file whitespace additionally covered by group3, without staging. |

At checkpoint2 no required local group remained failed, incomplete or unrun. Its file hashes and
frozen source identity are recorded in GP01 run state. Subsequent documentation/
state-only bookkeeping is rechecked separately with source identities unchanged.
No independent/native check, packaging result or release artifact is claimed.

### Historical R1/R2 correction checkpoint — PARTIAL, R1 blocked then

The independent full static review of checkpoint2 found R1 (a final clock/secret
callback after the context guard can change same-owner combat/GUID/source before
publication) and R2 (preflight failure could export the preceding complete attempt).
The review is CHANGES REQUIRED; independent executable checks were NOT RUN under
the prior denial. Writer/PRIMARY results are not reattributed as independent execution.

R2 is implemented locally: a new observation attempt/job is initialized without
reads before detach/combat/clock/window preflight. Failure cancels that exact new
attempt and exports the new sanitized incomplete request/reason at zero units,
retaining the old successful capture/time. Six new passing cases cover success
followed by combat, absent clock, window-Show failure and detach failure, plus
initial CreateFrame failure and preflight reentrant replacement. The cached UI
means CreateFrame is not normally repeated after success: the retained-success
window case exercises the reachable Show preflight; first construction is tested
separately. No reconstruction mechanism or new API was invented for the test.

At that checkpoint R1 was **not fixed**. Six genuine RED cases pinpointed the last timing call and
its secret-check callback for same-owner combat/GUID/source mutation after an
earlier success. Each requires INCOMPLETE plus retained prior success, but the
then-current source returned complete. The misleading callback-free comment was corrected,
not presented as a source fix. All previous 268 cases and all six R2 cases still pass.

**Historical prerequisite, subsequently resolved by approved GP01-A1:** settle the final context/
timing validation boundary under the permitted impure callback model. Appending a
guard repeats clocks inside that guard. Suppressing final guard clocks leaves its
callbacks outside the required post-return 100ms measurement; sampling afterward
reopens the context gap. No atomic context/time witness or trusted side-effect-free
closing primitive is declared. Writer did not guess one, assume native callback
purity or weaken the timing budget. This blocks R1, not independent R2 work.

Writer correction checks2026-11-30, exact six commands above: **5/6 PASS**.
Groups1/2/3/5/6 exited0 (including 166 Markdown/884 links, protected identities,
four-module syntax and formatting). Group4 exited1: **274/280**, with exactly the
six R1 late-clock cases failing (`complete != incomplete`). No group was unrun or
timing-stopped. This is an intentionally honest failing correction candidate, not
PASS or ready for acceptance. Its all-eight manifest was
`9a005a11b09ec69b955f55000f9f7be504b81c1b4cdfaeaf42732486009d7852`;
historical hashes and the current resume point remain in TASKS.

#### Quoted historical six silent-mutation scenarios — not active fixtures

The following is the exact original six-case source block, not executable documentation,
not skipped tests and not expected-PASS coverage. GP01-A1 explicitly authorizes changing
these six providers to same-callback notification. The other 274 passing intents remain.
For retention verification, the body after the first comment line through the final
newline has SHA256 `8c1937409cee007032b3f389b5cd5224d93a9b2e2ba96e5de101dd8283b93c3b`.

```lua
-- R1: reproduce the actual final timing callback, not an earlier observer/yield.
-- The same-owner clock/secret-context mutation has no explicit invalidation event.
for _, callback in ipairs({"clock", "clock secret"}) do
    for _, drift in ipairs({"combat", "GUID", "source"}) do
        case("R1 final " .. callback .. " same-owner " .. drift .. " preserves success", function()
            local kind = drift == "source" and "recipe" or "inventory"
            local id = kind == "recipe" and 101 or 401
            local controlEnv, controlState = fixture(); local control = NS.NewCapture(controlEnv)
            complete(control, "inventory", 401); complete(control, kind, id)
            local finalClock = controlState.calls.debugprofilestop
            local e, s = fixture(); local p = NS.NewCapture(e)
            complete(p, "inventory", 401)
            local prior = encode(p.View())
            local pending, fired = false, false
            local function mutate()
                fired = true
                if drift == "combat" then s.combat = true
                elseif drift == "GUID" then s.guid = "OTHER_PRIVATE_GUID"
                else s.source = s.source + 1 end
            end
            s.hook = function(name)
                if name == "debugprofilestop" and s.calls.debugprofilestop == finalClock then
                    if callback == "clock" then mutate() else pending = true end
                elseif name == "issecretvalue" and pending then pending = false; mutate() end
            end
            local result = capture(p, kind, id)
            yes(fired); eq(result.status, "incomplete")
            eq(p.Status().retained, 1); eq(p.View().observedTime, 12345); eq(encode(p.View()), prior)
            eq(p.Export():find("PRIVATE", 1, true), nil)
        end)
    end
end
```

Quoted original writer failure receipt excerpt (`lua5.1 tests/guide_probe.lua`, exit1;
other passing-group output omitted, not relabelled):

```text
R1 final clock same-owner combat preserves success: fixture equality failed: complete != incomplete
R1 final clock same-owner GUID preserves success: fixture equality failed: complete != incomplete
R1 final clock same-owner source preserves success: fixture equality failed: complete != incomplete
R1 final clock secret same-owner combat preserves success: fixture equality failed: complete != incomplete
R1 final clock secret same-owner GUID preserves success: fixture equality failed: complete != incomplete
R1 final clock secret same-owner source preserves success: fixture equality failed: complete != incomplete
274/280 pure Guide Probe full fixtures passed; native behavior UNVERIFIED
GROUP 4 full pure fixtures exit=1
Correction check groups passed=5/6
```

### GP01-A1 correction — approved semantic amendment, local checks PASS

Historical writer-delivery receipt follows. Subsequent A1 STATIC PASS and PRIMARY
local acceptance are recorded in TASKS; they do not accept the later B1 candidate.

User2026-11-30 explicitly approved the trust-boundary proposal. The exact contract
body in TASKS has SHA256 `64d7e9af840beef917f40c1cc50333ca9ac6b4d3f3754f91f87c1d8487f4fff9`;
the checker enforces its original bytes separately from ordinary writable run state.
The original baseline body, normalized contract, protected files and HEAD/index checks
are unchanged. No native permission, installation, additional API or budget increase.

The six active R1 cases now mutate and synchronously call Invalidate in the same last
clock/secret callback: combat / close for identity / profession for source. They retain
INCOMPLETE, old observation/time/model, privacy and retention assertions. They are
**amended provider scenarios**, not the historical silent-mutation scenarios passing
unchanged. Added 23 cases cover notification/replacement from each actual final context
getter and its result-secret callback (inventory/recipe/orders/closed context), final
clock/secret replacement, slow/backward final samples with both clock providers, and
no provider callback after the final secret during local commit. All 274 previously
passing case intents, R2 behavior and full stress/forbidden/privacy coverage remain.

The closing fence checks only private owner/revision scalars after all timed/guarded
callbacks return; it never appends a native read or yield. Actual late notifications
remain incomplete and stale callbacks never retire a replacement. Arbitrary silent
mutations by trusted primitives remain outside GP01-A1 and are not claimed safe.
Writer GP01-A1 validation2026-11-30: **6/6 PASS**, all six exact command groups above
executed after inspection and exited0 on the first A1 series:

| Group | A1 result |
| --- | --- |
| 1 — diagnostic structure | PASS; nine required files/exact diagnostic TOC/naming; no diagnostic Lua execution. |
| 2 — dashboard/docs/protected diagnostics | PASS; 166 Markdown files/884 local links/anchors; eight diagnostic hashes unchanged. |
| 3 — development structure/identity | PASS; exact dev-only TOC, all eight owned files' formatting, immutable A1 body and original baseline, 227 protected dirty-baseline identities, normalized TASKS, tracked paths/HEAD/index. |
| 4 — complete pure fixtures | PASS303/303: 274 unchanged passing intents, six explicitly amended notification-provider cases, 23 new closing-boundary cases. No skipped or expected-PASS silent-mutation tests. |
| 5 — four-module syntax | PASS; Core/Capture/SelfTests/Commands parsed. |
| 6 — scoped diff whitespace | PASS; untracked-file UTF-8/EOF/whitespace also checked by group3, without staging. |

No A1-series failed, incomplete/timing-stopped or unrun required group. Supplemental
read-only retention verification matched the quoted historical six-case source body
hash above; the old274/280 RED receipt remains quoted and unchanged. New results are
for the amended provider contract, not the old silent-mutation tests turning GREEN.
The final all-eight fingerprints/freeze/resume live in TASKS; subsequent doc/state
receipt edits are rechecked with runtime source unchanged. Independent reviewer
commands remain NOT RUN under the prior denial; these are writer-local results.
Same-verifier full-scope re-review and separate PRIMARY acceptance are still required.
No native/client/API/latency, installation, package, Git or release result is claimed.

## GP01-B1 delivery and preserved evidence

User approved “Proceed with recommendation” after PRIMARY's I1 read-only investigation.
Immutable B1 SHA256 is `835259f6e1407b97ee09c4457dbeed73fbcc9c343bffe07467efb3390d9b34ce`;
the checker enforces it separately from A1 and the original baseline/normalized contract.
Old I1 formulas/profile counts refer to the one-micro-checkpoint scheduler, **not B1**.
PRIMARY's49profiles/29asserted synthetic scenarios proved a local accounting mismatch;
native cache contents/stopping phase remain unknown. B1 changes granularity, not512frames,
100ms or total model limits. No arbitrary full-cache throughput promise.

All303pre-B1 fixture intents remain. Exactly three approved scheduling adaptations:
20detailed sample orders now reach field_budget (still no publication); fixed25inventory
yield drift now targets the final pending frame dynamically; exact model reserve506→500
fields leaves12metadata fields inside512. Separate20*128reagent data retains honest
512frame unit exhaustion before encoding. Other300original case bodies stay unchanged.
Task2's inverse reconstruction recovers the full old SelfTests hash
`cbad6a7679052bbe3f1532a30e46d4546620d85b316f7434b53b12cbc414c00f`; task3 appends tests only.
No case is skipped or expected-PASS; original silent-mutation source/RED receipt above remains
quoted unchanged under A1's explicit notification/trust semantics.

Task2 writer checks2/2 PASS356/356 (303original intents +53new). Six full model-equivalence
I1 shapes14/20minimal,7*1*2,4*4*2 and5/6*1*2with claimed succeed within500fields; tests compare
every serialized observation field. Quantum checks span every frame/table/phase transition,
including start/resume/final; actual resumes and captured-read spies are counted independently.
Deterministic injected work retains exact512frame success/513required failure coverage.
Clock/secret local-operation boundary, busy/stale, notified mutation/cancel/replace, local-field
latency/backward/absent clock and final A1 cases remain. Task2's failed fixture attempts and
corrections remain in TASKS: unsupported silent mutation of an already-returned trusted clock
sample was not turned into a new clock-purity promise; yielding inside a pcall test assertion
was corrected to scalar comparison. No coverage/budget/native-evidence relabelling.

Task3 adds serialized phase/work failures for every phase with/without retained success,
phase-by-phase cancel/replace, zero-work controller preflight, live/final UI/status copying,
progress reentrancy, saturated-frame counter/range checks, actual500model+12metadata versus
501failure, worst-envelope byte proof, exact64512byte retained model transitions and depth
qualification. B1 full-suite/six-group results are recorded below; current
candidate/fingerprints/precise review resume live in TASKS. Neither writer nor tests accept B1.

### B1 task3 writer validation —6/6 PASS,408/408 full fixtures

After inspecting all scripts/modules, the six exact commands in the Local checks section
each exited0: diagnostics structure; dashboard/docs structure (166Markdown/884links/eight
frozen diagnostic hashes); development-probe checker (original baseline/A1/B1/227protected/
normalized TASKS/HEAD/index plus0.1.1-dev provenance/reserve/isolation); full Lua fixtures;
four-module syntax; scoped whitespace. Required groups:6passed/0failed/0incomplete/0unrun
in the successful series. Untracked file formatting is checked by group3 without staging.

408active cases =303retained pre-B1 intents +53task2 +52task3. Initial task3 fixture run
was405/407, exit1: two new assertions mistook512scheduled frames for512captured reads and
Core's scalar-leaf depth8 for8JSON object levels. Corrected tests independently compare the
actual read spies (full128-key scans also consume frames), and verify7object levels plus
leaf8, unchanged by metadata; wrapping that model still fails depth_budget. Neither scheduler,
counter limits nor model depths were raised. Added the explicit0.1.1-dev provenance case.
No old303or task2case body changed to make this GREEN. Prior task2 failures remain in TASKS.

Conservative worst diagnostic envelope includes all12metadata fields, longest valid request/
reason/phase and maximum digit widths, fits<1024bytes even adding the no-model capture marker.
Actual500field orders +12field later failure serialize to exactly512fields;501field candidate
stays INCOMPLETE and retains that old model/time. Exact64512byte synthetic success remains
<=65536after the longest inventory request fails. These are budget proofs, not latency or
target-client observations. Final post-receipt checks/fingerprints are persisted in TASKS;
source is frozen for SAME verifier full-scope review, then separate PRIMARY acceptance.
Independent executable checks remain NOT RUN under the prior denial. No installation,
manual update, native retry, gameplay/Auctionator action, package/archive or Git mutation.

### B1-R1 review correction — writer local6/6 PASS,414/414 fixtures

SAME verifier's full-scope static review of candidate9d5ae2a5... returned **CHANGES REQUIRED**
solely for B1-R1: `read()` sampled time in tick before the full pre-read context guard, but
dispatched the captured collection API before rechecking time after that guard. A101ms last
context-result-secret callback could finish qualification, then GetCrafterOrders still ran
before the post-dispatch timing stop. This is latency during context validation, **not** an
out-of-contract silent mutation of a qualified clock sample. Independent executable/post-review
hash checks were NOT RUN under prior denial; writer/PRIMARY checks remain separately attributed.

The bounded correction calls the existing guarded monotonic clock AFTER the pre-read guard,
immediately BEFORE captured dispatch. It consumes no extra work allowance or resume, adds no
native collection API, and preserves A1 owner/secret/final publication fencing,512frames,
8local/1captured read per frame,100ms and all model/export caps. Already-claimed read attempts
remain counted even if pre-dispatch timing fails; they do not certify an actual successful call.

Six added cases target the actual last IsNearProfessionSpellFocus boolean-result secret check
while qualifying the fourth captured claim (GetCrafterOrders), not an earlier Step/run guard
or the numeric clock-secret callback. With both clock providers, inject101ms latency, backward
time or clock loss; assert zero GetCrafterOrders/GetClaimedOrder calls, correct sanitized reason/
orders_scan phase/counters, zero local work, retained previous inventory/model/time and privacy.
Before the source fix, full `lua5.1 tests/guide_probe.lua` exited1 with408/414 PASS: all six
reported `1 != nil` because GetCrafterOrders was invoked. No old408case failed. The unchanged
new cases then pass after the pre-dispatch clock qualification; no test-semantic amendment.

Writer correction validation after script inspection: the SIX exact Local checks commands
all exited0, **6/6 PASS /414of414 full fixtures**; diagnostics/dashboard/checker/syntax/scoped
whitespace PASS,166Markdown/884links/eight frozen diagnostic hashes and all baseline/A1/B1/
227protected/normalized TASKS/HEAD/index protections preserved. No failed/incomplete/unrun
required group in that successful series. Historical408/414 RED stays recorded, not erased.
All408prior cases remain byte-identical; six appended regressions only. Current fingerprints,
post-receipt final validation/freeze and precise resume live in TASKS. Task4 stays CHANGES
REQUIRED until SAME verifier full-scope re-review; task5 separate PRIMARY acceptance blocked.
No writer self-acceptance, native/manual update/retry, installation, gameplay/Auctionator,
package/archive or Git authority follows. Old0.1.0-dev native evidence remains unchanged below.

### Historical user-native outcomes — old0.1.0-dev only

Exact supplied packets and PRIMARY assessments remain immutable in TASKS. User-reported
client12.1.5.70961/probe0.1.0-dev, not installed-file identity:
- Focused own ready Inscription context PASS; recipe1230017 PASS for supplied raw observations
  only, not crafting/route/output-reward permissions. Context46/recipe362old units are not B1
  counts, native timing or performance evidence.
- Item245807 closed-bank capture PASS; bags/personal-inclusive0 are reported API observations,
  not empty-bank/usability/freshness proof. Bank-open comparison UNRUN; Warband not opted in.
- Orders INCOMPLETE512units/unit_budget, with prior inventory245807/time1795995365 retained.
  No order model/count/cache shape/failure phase inferred. B1 does not turn this into PASS.
- Focused failure retention/Esc/export reopen/preserved time, reported incomplete recipe after
  requested cancellation and working Close button accepted only as reported. Cancellation
  reason token was not supplied; no invented procedure/reason/universal UI acceptance.

Native total remains4PASS/1INCOMPLETE, no broad API/taint/permission/performance acceptance.
No new native dump, repeat of accepted checks, installation/manual update or order retry is
requested here. Independent B1 full-scope review then separate PRIMARY local acceptance must
precede any separately approved exact-target manual update/focused native observation.

## Historical proposed focused native protocol — NOT new B1 authorization

Only after independent review, PRIMARY local acceptance and separate installation/
read-only observation approval for an exact target:

1. User confirms installed build/Interface/version and the separately approved
   development-only addon target. Do not silently install/copy/load anything now.
2. Observe closed/ready/not-ready own context through normal UI use. Check that unsafe
   linked/guild/NPC/changing/staged contexts do not collect. Do not manufacture these
   contexts by profession or build changes.
3. PRIMARY selects a naturally available candidate from G01 (for example spell
   1230055, or ink 1230017/1230016); verify membership and observed native labels/
   schematic/first-craft/output quantities without crafting. Inspect an existing
   inks → Soul Cipher1230019 → Codified Azeroot1230018 chain only if available.
   These are research candidates, not validated recipes, costs or route steps.
4. PRIMARY supplies one exact itemID from a verified captured reagent, rather than
   asking the user to research IDs. During ordinary bank use compare bags/personal
   counts and capabilities; Warband only if separately chosen. No new tabs or movements.
5. Observe naturally present cached orders with the own OrdersPage open and focus
   satisfied. Empty/unavailable data remains unknown; no request, new order or claim.
6. Cancel/close/Esc/reopen/export and compare old observed-time retention. Review the
   sanitized text before voluntarily sharing anything. No full-account dump or accepted
   dashboard/startup repetition is needed. Pure selftest is not an API acceptance substitute.

Unavailable cases stay UNRUN. Failed/timing-stopped jobs or suites stay INCOMPLETE;
do not raise limits, reduce coverage or require a native cutoff suite as a blanket
gate. No purchases, crafting, training, specialization/gear changes, order actions,
Auctionator calls or resource spending to create evidence. Craft1 permissions,
order credit/material equivalence, Auctionator list round-trip, full catalogue/
Budget stop/route validation and engine/pack smoke tests require separate future scopes.

## GP01-C1 — Current candidate-page extension,0.1.2-dev

This appended section supersedes the historical current-version/pending-B1 labels above
without rewriting their evidence. Authority is [C1.1](../../TASKS.md#gp01-c1--approved-candidate-page-probe-extension);
candidate inventory/provenance is [G03](g03-catalogue-evidence.md#fixed-candidate-inventory--29-recipes-eight-pages).
The development-only/session-only/no-production-dependency boundary is unchanged. C1 is
implementation plus local tests only; independent static review and separate PRIMARY local
acceptance remain pending at writer delivery. **No installation, native observation, gameplay
action, network/dependency operation, packaging or Git mutation is authorized.** Prior source-
version/native outcomes remain attributed to their original source/procedures in TASKS; none
is promoted into C1 API evidence. User-confirmed treatise-to-cap is accepted planning content,
not an experiment to repeat. No release archive exists or was built/checked.

### Manual catalogue command and honest coverage

`/cagprobe catalogue <page>` accepts exactly one decimal integer token1..8, no other arguments.
For example, `catalogue 1` requests only the first four fixed candidates; `catalogue 8` requests
only1230058. No implicit remembered page, automatic next-page job, all-pages traversal,
GetAllRecipeIDs/GetFilteredRecipeIDs call or UI filter/source/recipe navigation is introduced.
Missing, fractional, signed, out-of-range, suffix/injection/control-byte or extra-token inputs
only show fixed help and cannot start/replace work or change retained observations. Pure
`Start("catalogue",page)` independently validates integer1..8; page is not a recipe/item ID.

The same lazy DEVELOPMENT ONLY window displays the validated `catalogue N` request, status,
phase/work counters, old coherent observation time and read-only selectable export. Status
and export never advance collection; callbacks run only on the manual frame driver. Esc/
Close/hide/cancel/combat/source/inventory changes retire work without automatic restart.
Catalogue registers ordinary profession/bag/personal-bank invalidation, not order-specific
events or account-bank opt-in events. OrdersPage/focus is NOT required; own visible ready
unstaged Midnight Inscription tuple773/2913/13/11 and existing A1/B1 identity/context fencing
are required. No profession/build/gear changes or extra native procedure are requested.

The model has kind `catalogue`, inventoryVersion1, page/pageCount8, candidateTotal29,
startOrdinal/endOrdinal, requestedCount4 (last page1), processedCount including explicit
unknown/excluded rows, and rows in the fixed G03 order. Coverage is exactly
`curated candidates; not exhaustive`. Common build/probe0.1.2-dev/schema1/locale/observedTime/
context metadata remains. Complete means this one page was collected, never all pages,
profession catalogue/reward coverage, trainer unlock validation or a completed route.

Per row:
- Always recipeID (the requested spell ID), membership and status. Membership is read first.
  Explicit false produces `excluded`; nil produces membership/status `unknown`. Neither
  permits GetRecipeInfo or IsRecipeFirstCraft; info/firstCraftAPI say `not collected`.
- Explicit true permits GetRecipeInfo and separate IsRecipeFirstCraft. A matching positive
  info recipeID yields `qualified`; nil info remains info/status `unknown`, NOT learnedfalse,
  while the independent firstCraftAPI read can still be observed. Missing optional info
  fields say `unknown`. Matching IDs never come from localized labels or item names.
- Qualified info retains skillLineAbilityID, previous/next IDs, learned/firstCraft/craftable/
  disabled, canSkillUp/numSkillUps/maxTrivialLevel and all old type flags. New optional
  relativeDifficulty is integer0..3; sourceType/categoryID are raw nonnegative integers.
  Zero remains raw, not trainer/absence; nil remains unknown. Invalid/nonfinite/fractional/
  negative/secret fields or malformed/mismatched info stop the entire attempt safely.
- Separate firstCraftAPI and info.firstCraft may disagree; neither is merged into a reward,
  earned credit, guaranteed skill gain or probability. No labels/requirements prose, private
  identities, order instances, recipe chains, bulk schematics or operation previews are added.

The same three raw optional fields are also added to individual `recipe` info with identical
validation; every previous schematic/output/material/requirement/first-craft observation and
failure policy remains. All original commands continue unchanged. A failed page retains a
prior recipe/inventory/order/page capture and its original time, with a separate sanitized
latest-attempt failure. Rows/fields are never dropped to fit.

One captured read attempt/frame, eight shared local checkpoints/frame,512scheduled frames,
100ms post-return timing stop,500model fields/64512bytes plus12field/1024byte diagnostic reserve
inside512export fields/64KiB, depth8/table128/string1024 and five complete session captures
are unchanged. Page-list processing, projection and encoding share those quotas across phases.
Copied public views cannot poison private reports. Unknown/failed data is not zero or absence.

### C1 local validation and reproducible preservation check

All checks are writer-local, pure/static only: **native behavior UNVERIFIED**. After inspection,
the six C1 final groups (different ordering from historical GP01 receipts above) are:

1. `python3 -B tools/check_guide_probe.py`
2. `python3 -B tools/check_dashboard.py`
3. `lua5.1 tests/guide_probe.lua`
4. `luac5.1 -p CraftArmy_GuideProbe/Core.lua CraftArmy_GuideProbe/Capture.lua CraftArmy_GuideProbe/SelfTests.lua CraftArmy_GuideProbe/Commands.lua`
5. The exact inline stdlib preservation/format/scope command below.
6. `git diff --check -- TASKS.md CraftArmy_GuideProbe tests/guide_probe.lua tools/check_guide_probe.py docs/guides/guide-probe-validation.md`

The checker retains all original baseline/normalized TASKS/A1/B1/227protected/HEAD/index
checks, and adds immutable C1.1, literal TASKS outside ONLY the writable C1 run state, G02/G03,
all six unchanged JSON bodies, exact29IDs/eight pages/parser/field/budget structure and414old
fixture reconstruction. Its name-only untracked-scope walk prunes ignored directories and
never follows symlinks or reads runtime/private contents; it supports the frozen project's
simple local ignore rules, not arbitrary Git global/extended rules. Unexpected nested/complex
ignore rules fail closed. No baseline rebase, shell/Git/download process or addon execution
is used by this checker. Source isolation is not release-archive validation.

```sh
python3 -B - <<'PY'
from pathlib import Path
import re, runpy
m = runpy.run_path('tools/check_guide_probe.py', run_name='c1_preservation')
assert not m['check']()
sha = m['sha']
digest = m['digest']
s = Path('CraftArmy_GuideProbe/SelfTests.lua').read_bytes()
old = s.split(b'-- C1 capture checkpoint:')[0] + b'function NS.NewSelfTests()' + s.rsplit(b'function NS.NewSelfTests()', 1)[1]
old = old.replace(b'eq(model.probeVersion, "0.1.2-dev")', b'eq(model.probeVersion, "0.1.1-dev")')
assert sha(old) == 'ae1f56ecfa5f1ffd8ee35a8e156c092950d43f69cc19d36eeaeda92e931bfb89'
d = Path('docs/guides/guide-probe-validation.md').read_bytes()
assert sha(d.split(b'\n## GP01-C1')[0]) == '83a77876348d2434ad18068d6ba76a9e5fa48d3968842d2cf307627e80c63a00'
a = Path('CraftArmy_GuideProbe/Capture.lua').read_text()
g = Path('docs/guides/g03-catalogue-evidence.md').read_text()
ids = [int(n) for n in re.findall(r'\d+', re.search(r'local CANDIDATES = \{(.*?)\}', a, re.S)[1])]
assert ids == [int(n) for n in re.findall(r'^\| [1-8] \| (\d+) \|', g, re.M)]
assert len(ids) == len(set(ids)) == 29 and ids == sorted(ids)
assert [len(ids[i:i+4]) for i in range(0, 29, 4)] == [4,4,4,4,4,4,4,1]
core = Path('CraftArmy_GuideProbe/Core.lua').read_text()
for token in ['if fields > 500 then', 'if bytes > 64512 then', 'if depth > 8 then', '#keys > 128', '#v > 1024']:
    assert token in core
manifest = ''.join(p + '\0' + digest(p) + '\n' for p in sorted(m['OWNED']))
for p in sorted(m['OWNED']):
    print(digest(p), p)
print('candidate aggregate', sha(manifest.encode()))
print('PASS C1 preservation/format/exact-scope/old414 reconstruction/G03 pages/shared caps; supplied baseline fingerprints only, no external baseline access')
PY
```

The denied external baseline-directory listing is NOT retried/accessed. Original comparison
is against supplied PRIMARY fingerprints and exact original-source reconstruction, not a new
snapshot read or HEAD-only comparison. Piece2 preflight/706of706/parse receipts remain in
TASKS. Original414cases/helpers/runner are retained, with exactly one necessary version
assertion update from0.1.1-dev to0.1.2-dev; no scheduling, data or failure assertion changed.
Piece2 added292cases, piece3 adds60parser/controller/window/event/reentrancy cases: **766total**.
All414old order/B1 correctness/stress/privacy/forbidden-call cases remain fully executed.

Initial integration checks: `lua5.1 tests/guide_probe.lua` exit0,766/766; updated probe checker
exit0. The first final-series attempt stopped after group2: group1PASS, group2exit1 because
the existing Markdown link scanner interpreted two bracket-indexed Python calls in the new
fenced example as local links to `p`; groups3–6UNRUN. Bound a local digest helper in the example
instead; no checker/production guard or test coverage was weakened. Final six-group receipts
and exact candidate fingerprints are recorded in TASKS at
delivery; no independent executable, native/API, latency, installation or acceptance claim.
Synthetic exact/over field/byte/frame/timing cases prove local quotas, not real page size or
native speed. Required next gate is independent full static review, then PRIMARY local
acceptance. Only afterward may PRIMARY propose a separately justified exact-target manual
installation/read-only observation scope; no new native protocol is executable here.

Writer C1 piece3 final local series2026-12-01: **6/6 PASS**,0failed/0incomplete/0unrun in
that successful series, all six exact commands above exited0:

| Group | Result |
| --- | --- |
| 1 | Exact dev-only0.1.2-dev TOC/export parity/isolation; original baseline/A1/B1/C1.1/227protected/normalized TASKS/C1-only state/G02/G03/six JSON/HEAD/index/untracked set PASS. No release archive check. |
| 2 | 168Markdown documents/896local links and anchors/eight frozen diagnostic hashes PASS. |
| 3 | 766/766 full pure fixtures PASS;414old +292capture +60integration. Native behavior UNVERIFIED. |
| 4 | Four Lua5.1 modules parsed; no output. |
| 5 | Exact original414 source reconstruction (one version assertion normalization), entire prior validation-doc prefix unchanged, fixed29IDs/eight pages/shared caps, full format/scope/protected identities and candidate fingerprints PASS. No denied-directory access. |
| 6 | Scoped diff whitespace exit0; untracked/new-file UTF-8/EOF/whitespace additionally checked by1/5 without staging. |

After this receipt-only append, the same six groups are rerun for the final frozen candidate;
the exact final hashes and closing results live in TASKS. Historical first-series group2
failure remains recorded above, not erased by the successful series. No implementation/
test-semantic change followed the successful766/766 integration run. Independent review and
PRIMARY acceptance are still pending; passing local checks do not supply native authority.

### C1-R1 correction — writer local validation

Independent full static review1 returned CHANGES REQUIRED for C1-R1MEDIUM: the controller's
command timer began after fallible detach/combat, and its frame combat callback returned
without controller-time requalification before capture.Step/selftest work. A101ms combat
callback could therefore precede a newly timed captured read or runner slice. This is
elapsed callback work, not silent mutation of a previously qualified trusted clock sample.
Review findings/attribution and bounded correction authority are preserved in TASKS. The
writer does not close the independent gate; SAME full static re-review is required.

Only Commands.lua timing boundaries changed: pure attempt/job initialization still happens
first; the existing guarded monotonic timer now starts BEFORE detach/combat, is rechecked
after detach and after combat, and the frame timer is rechecked after combat BEFORE either
capture.Step or the selftest runner advances. Owner/secret/reentrancy fences and the100ms
post-return stop remain. No capture API, saved data, trust assumption, scheduler/export limit,
version or page/field behavior changed. Capture/Core/TOC/runner remain reviewed-byte-identical.

Added27cases, keeping all766reviewed bodies/helpers/runner literally unchanged. Eighteen
target the exact frame-combat, preflight-detach and preflight-combat boundaries for catalogue,
inventory and selftest, with profile and precise-seconds clocks. Each injects101ms latency,
requires timing_budget/INCOMPLETE before any new captured API/unit/runner slice or factory
(except an already-created frame runner), detached callbacks, retained old coherent inventory/
time/export, stale-callback suppression and no privacy leakage. Nine additional slow/reentrant
replacement cases prove old cleanup/timing failure cannot retire newer zero-work ownership.

**Genuine RED before Commands correction:** `lua5.1 tests/guide_probe.lua`, exit1,
**775/793PASS;18FAIL**. All original766 and the nine replacement cases pass. The six frame
cases report `1 != 0` (capture unit or runner slice already advanced); the twelve preflight
cases report `running != incomplete`. These are actual failures against reviewed Commands
SHA256dd6aaf71cc1c2015da9572b0708b5bb7fcfd53fc2a1b1a022d09090c41b9dbcb, not simulated expected
failures or a passing historical receipt. The unchanged new cases after the source fix:
`lua5.1 tests/guide_probe.lua`, exit0, **793/793PASS**, native behavior UNVERIFIED.

Full correction coverage is793=766retained+27new. The original414 reconstruction formula
and sole version-assertion normalization remain unchanged. The checker additionally removes
only the C1-R1 additive block to reconstruct the entire reviewed766-source SHA256
a5b67cb7cdb5c0c71410e7df289427e4208fca24fc014f1d542c536789fbcf9a; no retention check is weakened.
All earlier validation-guide bytes, source/native receipts, failures and gates remain intact.

The six C1 final groups above apply unchanged. Group5 runs the previously documented full
inline preservation command AND this additional exact stdlib correction-scope command:

```sh
python3 -B - <<'PY'
from pathlib import Path
import runpy
m = runpy.run_path('tools/check_guide_probe.py', run_name='c1_r1_preservation')
assert not m['check']()
sha, digest = m['sha'], m['digest']
s = Path('CraftArmy_GuideProbe/SelfTests.lua').read_bytes()
reviewed = s.split(b'-- C1-R1 additive correction regressions:')[0] + b'function NS.NewSelfTests()' + s.rsplit(b'function NS.NewSelfTests()', 1)[1]
assert sha(reviewed) == 'a5b67cb7cdb5c0c71410e7df289427e4208fca24fc014f1d542c536789fbcf9a'
d = Path('docs/guides/guide-probe-validation.md').read_bytes()
assert sha(d.split(b'\n### C1-R1 correction')[0]) == 'c344ccee6e5afc1a16dc450089ac5dccdf3fb57af5214c48a6aef9aae4ee6767'
fixed = {
    'CraftArmy_GuideProbe/Capture.lua': 'b19dc560553a967b2de7b3eb5807a2ea1d04f48e5d6065da08c91e9bc1afe1a6',
    'CraftArmy_GuideProbe/Core.lua': '76f9ca86259d62d155dda6ad6f16fb78377c518fbb59dfac4bf8a18ca1a11529',
    'CraftArmy_GuideProbe/CraftArmy_GuideProbe.toc': 'b35415ce54126220fc7446e9003c04847beba226148b406cf789f44123069e45',
    'tests/guide_probe.lua': 'e8095376930aa66d92234642c51758e31fad83ad4249f1b95d51417d91ca5947',
}
for name, expected in fixed.items():
    assert digest(name) == expected
print('PASS C1-R1 reviewed766 reconstruction/append-only doc/all four frozen paths; no external baseline access')
PY
```

Final six-group results/fingerprints and exact resume are recorded in TASKS after execution.
These are writer-local mocked/static results, NOT independent execution, native API/latency
evidence or installation/acceptance permission. No external denied-directory or reviewer-
executable retry, native action, package, dependency/network or Git mutation is performed.

Writer C1-R1 correction full local series2026-12-02: **6/6PASS**, all six C1 groups exited0,
0failed/0incomplete/0unrun in that GREEN series. Probe checker preserves all original identity/
isolation checks plus reviewed766 reconstruction; dashboard checker reports168Markdown/
896local links and eight diagnostic hashes unchanged; full fixture suite793/793; all four
Lua modules parse; group5's two exact stdlib bodies pass original414/reviewed766/append-only
doc/four frozen paths/29IDs/pages/caps/format/scope/HEAD/index; scoped diff whitespace passes.
The genuine18RED regressions remain recorded above, not relabelled PASS against old code.
Receipt-only append is followed by closing checks/final fingerprints in TASKS. No further
runtime/fixture change follows this GREEN series. C1-R1 remains an independent CHANGES
REQUIRED finding until SAME full static re-review; PRIMARY acceptance is still blocked.
