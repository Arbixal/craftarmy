# Retail12.1.7 / Interface120107

IF01 metadata update is complete. All three TOCs declare120107; addon versions, DB names,
load order and development isolation retained. No active compatibility checkpoint queue.

## Sources — researched2026-12-02

User-reported client12.1.7.71240; corroborating
[API-change revision6919765](https://warcraft.wiki.gg/wiki/Patch_12.1.7/API_changes?oldid=6919765)
explicitly lists120107. UI mirror
[b742986394310dcfa430a38362b9a36bd3b30d4e](https://github.com/Gethe/wow-ui-source/commit/b742986394310dcfa430a38362b9a36bd3b30d4e)
version.txt states12.1.7.71240; compared with12.1.5.70961mirror
ab5cb850a3f65e742959e379c4689353a2f4549f. Interface is sourced, not inferred only from patch digits.
No installed-client inspection/native execution was performed by this metadata research.

## Compatibility screening and limits

Direct pinned comparison of26generated declaration files found13identical/13changed:
TradeSkill recipe/schematic and specialization APIs retained; TraitConfig/order APIs/types/
constants unchanged. Relevant item count/bank capability/addon metadata/load declarations
retained. Added helper/result/optional fields did not justify a runtime compatibility shim.
Addon enable/security enums moved with values retained. Account-bank index constants shifted,
but these addons do not hardcode BagIndex/tab indices; runtime BankType/count reads retained.
Secret/readiness guards remain fail-closed. Plain Lua TOCs do not use new variable directives,
and own-character identity is not inferred from nonplayer GUIDs.

Native profession layout/loading changed: declaration screening does not prove frame
readiness/event timing/runtime return shapes, safe actions, bank usability, complete recipes
or measured performance. Old native evidence keeps its original build attribution.
Observe GetBuildInfo fourth return for a particular client when a focused approved check
actually needs it; no new native test is requested by this reference.

Current structural checks cover exact header/metadata/order/isolation. Historical inverse-
header/hash-transition validators remain prohibited snapshots, not current byte freezes.
