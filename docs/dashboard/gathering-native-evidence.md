# Gathering and secondary profession evidence

User-run `/ca knowledgecapture` reports received2026-11-19: Retail12.1.5/build70961,
Interface120105/enUS. Static source pin297d7aaaa736f346b3e036f38ee088eaf7f8c07f is not the
native build ID. Coherent own contexts, unchanged source/config/runtime, unstaged throughout,
complete stable untruncated captures: Mining12paths, Herbalism14, Skinning10across9trees.
This normalized transcription is not an independent raw-report parser replay/native timing.

## Own-character metadata

| Profession / exact tuple | Base skill/cap / separate modifier | Moxie ID / observed amount | Tool evidence |
| --- | --- | --- | --- |
| Mining2916/186/6/11 | 86/100 /0 | 3264Artisan Miner's Moxie245 | slots23/24/25, Tool23item222481; total/neutral ITEM_MOD_FINESSE_SHORT79 |
| Herbalism2912/182/4/11 | 86/100 /5 | 3260Artisan Herbalist's Moxie300 | slots20/21/22, Tool20item222480; total/neutral Finesse79 |
| Skinning2917/393/11/11 | 105/105 /40 | 3265Artisan Skinner's Moxie55 | slots20/21/22, Tool20item238016; total/neutral ITEM_MOD_PERCEPTION_SHORT110 |

Moxie reported max0is not usable balance cap; never show245/0or clamp positive balance.
Keep Skinning105/105and separate40modifier without inferred racial/class cause.
Equal total/neutral stats do not prove enchant absence or a universal stat rule.
No captured balances/topology become production defaults.

## Reconciliation

| Profession | Shared spend currency | Spent / independent Unspent | Trees purchased/capacity | Total |
| --- | --- | --- | --- | --- |
| Mining | 3784 | 69/5 | 1107Plentiful Ores29/170;1105Meticulous Mining40/110;1106Over-LODED0/200 | 69/480 |
| Herbalism | 3778 | 81/4 | 1074Bountiful Harvests40/240;1073Botany41/120;1080Midnight Overload0/200 | 81/560 |
| Skinning | 3889 | 61/0 | 1120Thorough Tanning0/120;1119Gainful Gathering0/160;1121Talented Tracker61/120 | 61/400 |

Shared spend reconciles once, not summed over tab rows. maxQuantity nullable; auxiliary
3783/3779/3888spent3/max3and other auxiliary balances are not Unspent/capacity.
Observed zero is not absence/locked. Captures corroborate guarded native-rank accounting,
not all future-rank costs.

### Complete path projection

Columns profession,tab,path,children (`-` observed empty),purchased/max node ranks,
unlock/spend entry IDs,current cost currency. All36nodes type1/flags0/available true,
increased0,current/active rank=purchased,totalMax=max. Two distinct positive definitions:
unlock type9/max1,spend type7/max(node)-1,both entryCost arrays empty,current amount1.
GetSpendCurrencyForPath always returns shared profession currency, even auxiliary unlock costs.

```text
Mining,1107,105568,105567|105566|105565,30,51,130286,130282,3784
Mining,1107,105567,-,1,41,130285,130270,3784
Mining,1107,105566,-,1,41,130284,130260,3784
Mining,1107,105565,-,0,41,130283,130250,3875
Mining,1105,105475,105474|105473,41,41,130184,130181,3784
Mining,1105,105474,-,1,36,130183,130171,3784
Mining,1105,105473,-,1,36,130182,130161,3784
Mining,1106,105526,105525|105524|105523|105522,1,41,130240,130235,3784
Mining,1106,105525,-,0,41,130239,130225,3871
Mining,1106,105524,-,0,41,130238,130215,3871
Mining,1106,105523,-,0,41,130237,130205,3871
Mining,1106,105522,-,0,41,130236,130195,3871
Herbalism,1074,104481,104480|104479|104478|104477|104476,41,41,129113,129107,3778
Herbalism,1074,104480,-,1,41,129112,129097,3778
Herbalism,1074,104479,-,1,41,129111,129087,3778
Herbalism,1074,104478,-,1,41,129110,129077,3778
Herbalism,1074,104477,-,1,41,129109,129067,3778
Herbalism,1074,104476,-,1,41,129108,129057,3778
Herbalism,1073,104421,104420|104419,41,41,129047,129044,3778
Herbalism,1073,104420,-,1,41,129046,129034,3778
Herbalism,1073,104419,-,2,41,129045,129024,3778
Herbalism,1080,104707,104706|104705|104704|104703,1,41,129367,129362,3778
Herbalism,1080,104706,-,0,41,129366,129352,3816
Herbalism,1080,104705,-,0,41,129365,129342,3816
Herbalism,1080,104704,-,0,41,129364,129332,3816
Herbalism,1080,104703,-,0,41,129363,129322,3816
Skinning,1120,106089,106088|106087,1,41,130827,130824,3889
Skinning,1120,106088,-,0,41,130826,130814,3896
Skinning,1120,106087,-,0,41,130825,130804,3896
Skinning,1119,106059,106058|106057|106056,1,41,130794,130790,3889
Skinning,1119,106058,-,0,41,130793,130780,3893
Skinning,1119,106057,-,0,41,130792,130770,3893
Skinning,1119,106056,-,0,41,130791,130760,3893
Skinning,1121,106119,106118|106117,41,41,130860,130857,3889
Skinning,1121,106118,-,22,41,130859,130847,3889
Skinning,1121,106117,-,1,41,130858,130837,3889
```

For these observed max1unlock graphs only: positive purchased minus1, capacity max-1gives
69/81/61matching shared spend. Not a blanket minus-one formula. Entry active/next rank is
different (e.g.105568current30/active-entry29;104419current2/active-entry1;
106118current22/active-entry21); maxed nextEntry nullable.
Auxiliary CURRENT unlock costs correctly differ from shared spend currency, not capture
failure/truncation. All-rank costs remain unverified.

## Later user confirmations and limits

- Gathering numeric values agreed; later colors, Cooking/Fishing Moxie N/A, Deftness letter
  and gathering missing-enchant behavior accepted. No repeat reports/value checks requested.
- Screenshot Artisan Skinning Knife222490/slot20/expansion10showed
  ITEM_MOD_DEFTNESS_SHORT110and enchant0. Raw-key evidence only: no separate neutral query or
  build supplied in that image. Older gear does not require new gear/older profession rows.
- Gathering permanent-enchant applicability definitely confirmed. Cooking later confirmed
  by an already-existing Multicraft-enchanted Tool; Cooking-only warning/filter then accepted.
  These facts do not establish exact enchant ID/rank/amount/all historical item rules.
- Cooking intrinsic fixed multi-stat mix varies with rarity/quality, no exact names/amounts
  supplied. Multicraft enchant does not prove a sole intrinsic Mstat. User-described crafted
  Fishing Tools have Perception varying by rarity/quality, not a universal old/dropped rod/
  native-key/neutral-query/amount proof.
- Fishing enchant applicability remains pending, not ineligible; warning stays disabled.
  Hats are ordinary Head, rod-only profession slot28. No spending/equipping/enchanting to
  manufacture optional evidence.
- Ordinary refresh dot/estimate continuity and later startup recovery accepted separately.
  Original gathering observations alone were not broad error-free/timing/native-suite proof.

Current [dashboard behavior](README.md), [evidence limits](evidence.md) and
[PLAN](../../PLAN.md) supersede historical pending-activation/checkpoint wording.
