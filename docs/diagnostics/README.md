# CraftArmy Diagnostics

Manual read-only API evidence harness, not a production collector or a CraftArmy dependency.
Current addon0.1.1-diagnostic/Interface120107, DB schema1. T01/R1 implementation and supplied
23/23client fixture/complete Inscription path capture are accepted in scope; broader API
feasibility remains incomplete. No old R1 retest/installation queue is pending.
[Evidence and limits](evidence.md), [Q03](../questions/Q03.md), [Q04](../questions/Q04.md).

## Manual installation/removal — only when approved

Exit WoW, back up the diagnostic folder and its SavedVariables while not being written.
Copy **only** `CraftArmy_Diagnostics` to Retail Interface/AddOns; TOC/four Lua files directly
inside, not tests/tools/docs. Preserve unfamiliar folders, WTF and other-addon data.
Interface declaration is not proof of actual client/build. Report load mismatches rather
than blindly enabling out-of-date metadata. Auctionator optional, never force-loaded.

Removing the addon folder need not delete samples. Erasing samples requires explicit choice:
with WoW closed, back up/remove only its own `CraftArmy_Diagnostics.lua`/`.lua.bak`
SavedVariables files. Never delete the whole WTF directory or production observations.

## Commands

| Command | Effect |
| --- | --- |
| `/cad help` | Safety/privacy/usage, no sample. |
| `/cad scan [label]` | One current-character manual sample. |
| `/cad inventory <itemID>` | Normal metadata, bags and overlapping personal/reagent-bank-inclusive counts. |
| `/cad inventory <itemID> warband` | Explicit opt-in adds account-inclusive count. |
| `/cad currency <currencyID>` | Candidate ID observation, not an automatic Moxie mapping. |
| `/cad selftest` | Injected pure fixtures, no collection/saved writes. |
| `/cad export` | Selectable current-character retained reports, manual copy/Esc/close. |

Positive numeric IDs, no localized-name identity. Verbs case-insensitive, other arguments
case-sensitive. No automatic UI opening, polling/event retry, item-load request, gameplay,
clipboard/network/upload. Loading/nil stays unknown until explicit later observation.

## Interpretation and safety

- Fields retain status/time/source: observed/empty/unknown/unsupported/error/not_applicable.
  timeKnown=falsewith0sentinel is not an observed epoch;0/falsecan be real values.
  Empty requires explicit false existence at an evidenced slot, not nil/cache miss.
- Failed attempts can show historical lastObserved/time/source from prior retained samples;
  skipped dependencies are not silently copied into a new fresh sample.
- Visible own ready profession and explicitly false linked/guild/NPC/changing guards;
  missing safeguards fail closed. Visibility alone is not ownership or zero skill proof.
- Numeric slots retain raw evidence; harness does not certify Tool/accessory role, intrinsic/
  enchant separation, reagent rank from rarity or absence from no permanent-tooltip lines.
- Knowledge uses excludeStagedChanges=true; committedPurchased only with explicitly
  unstaged config. Raw free/increased/max ranks are not purchased/capacity totals.
- Compact paths_onlycapture attempts tab/currency/root/list summaries before breadth-first
  per-tab round-robin path detail. Non-path perk nodes intentionally omitted. Full path
  coverage is not all perks, KP arithmetic or all-rank cost proof.
- Coverage retains counts/known-versus-unknown, lower bounds, repeats/cycles/errors/limits,
  budgetDrops/truncation. Missing node/list/root is never a complete observed empty tree.
- Inventory flags after itemID: bags false,false,false,false; personal true,false,true,false;
  opt-in Warband true,false,true,true. Never sum inclusive totals. Bank visibility is not
  scope/freshness/usability; even observed zero is not verified absence. No other-alt stock.
- Auctionator metadata/namespace/candidate methods only: **no methods invoked**, readback
  unsupported rather than empty. No list/search/purchase/internal write.

## Retention, bounds and privacy

Only **CraftArmyDiagnosticsDB**, schema1. Max20manual samples/character, oldest removed on
21stsuccessful save; max20characters, new over-limit refused, no other-alt eviction. Reload
preserves samples; invalid/unknown schema refused without reset.

Per sample≤512fields/65536serialized field-key bytes; over-limit omitted with explicit
truncated flag. Sanitization strings≤1024bytes, tables≤128entries/depth8, labels≤80bytes.
Probe limits8slots/tabs/currencies,64paths/path-node details per tab,16children,
128raw node-list inspections,64tooltip lines/8permanent lines/32stat keys.
During Knowledge ordinary writes reserve4096bytes/one field (61440bytes/511fields) for final
coverage. Rejected writes counted. knowledgeCoverageFailedmeans coverage could not fit;
falsemeans accounting stored, not complete native data.

Deterministic JSON text (numeric keys serialized as object keys), escaped quotes/control/
backslashes/WoW pipes, no arbitrary globals/errors/functions/userdata/cycles or addon internals.
**Reports can contain GUID, name/realm, locale, item links/IDs and user labels. Review/redact
before sharing.** This harness is not the stricter session-only GuideProbe privacy projection.
Nothing is transmitted automatically.

## Validation and observations

[Maintained runner](../../tools/README.md) selects current diagnostic structure and
`tests/run.lua`fixtures (same Core/Probes/SelfTests, not host Commands). Static/fixture
success does not prove client APIs or authorize installation.
Any future focused native protocol needs primary coordination and exact scope. Reuse prior
evidence, unavailable cases stay unrun. No spending, profession unlearning, gear/enchant
changes, staged commitments or order/export actions to manufacture examples.
