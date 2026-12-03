# IF01 — Retail 12.1.7 Interface update

**Target:** user-reported WoW 12.1.7.71240; Interface **120107**. Research2026-12-02, PRIMARY.
User authorizes necessary checks and metadata updates, not installation or native/game actions.
Current execution/review/acceptance lives in [TASKS](../../TASKS.md#if01--retail-1217-interface-update).

## Interface evidence

- [Warcraft Wiki API changes, revision6919765](https://warcraft.wiki.gg/wiki/Patch_12.1.7/API_changes?oldid=6919765)
  explicitly lists TOC120107. Retrieved2026-12-02; secondary technical reference.
- [MDRealmInfo author page](https://www.curseforge.com/wow/addons/mdrealminfo), updated
  December2,2026, explicitly states patch12.1.7/Interface120107. Corroboration, not CraftArmy
  native validation; no package downloaded/installed/executed.
- Pinned Blizzard UI mirror [b742986394310dcfa430a38362b9a36bd3b30d4e](https://github.com/Gethe/wow-ui-source/commit/b742986394310dcfa430a38362b9a36bd3b30d4e)
  is labelled12.1.7(71240); its [version.txt](https://github.com/Gethe/wow-ui-source/blob/b742986394310dcfa430a38362b9a36bd3b30d4e/version.txt)
  explicitly contains12.1.7.71240. Compared to accepted12.1.5(70961) mirror revision
  ab5cb850a3f65e742959e379c4689353a2f4549f. No installed-client inspection is claimed.

The value is explicitly sourced, not derived solely from patch digits. Native GetBuildInfo
fourth return remains the way to observe a particular client Interface; no new game check
is requested or performed here. Missing mirror .build.info/TOCData guesses returned404;
those misses were not Interface evidence. No denied database/path was retried.

## API compatibility screening

PRIMARY fetched and compared26generated documentation files directly at BOTH pinned
revisions, rather than relying on GitHub's potentially capped global comparison file list.
All26pairs retrieved successfully. Thirteen files are byte-identical, thirteen differ.
Top-level function/event/type blocks were compared as source text, not executed.

Files screened (under Interface/AddOns/Blizzard_APIDocumentationGenerated, suffix.lua):
TradeSkillUIDocumentation, TradeSkillUITypesDocumentation, ProfessionSpecUIDocumentation,
ProfessionSpecConstantsDocumentation, ProfessionConstantsDocumentation, TraitConfigDocumentation,
TraitConstantsDocumentation, SharedTraitsDocumentation, SharedTraitsEnumsDocumentation,
CurrencyInfoDocumentation, ItemDocumentation, ItemSharedDocumentation, BankDocumentation,
ContainerDocumentation, CraftingOrderUIDocumentation, CraftingOrderUISharedDocumentation,
CraftingOrderUIConstantsDocumentation, AddOnsDocumentation, SecretPredicateAPIDocumentation,
SecretPredicatesDocumentation, SecretAspectConstantsDocumentation, FrameScriptDocumentation,
BuildDocumentation, TooltipInfoDocumentation, TooltipInfoSharedDocumentation, UnitDocumentation.

Relevant findings:

- TradeSkill recipe/schematic types and profession-specialization APIs are unchanged;
  TradeSkillUI adds CanTradeSkillShowCraftingUI/HasNoReagentCost, without modifying its
  existing generated function blocks. No change required for the probe's current reads.
- TraitConfig is identical. SharedTraits adds optional TreeCurrencyInfo.spentInTree and
  TraitTreeInfo.cannotRefund plus unrelated group helpers; existing fields are retained.
  CraftArmy does not consume the new fields. Existing profession config enum values remain.
- Crafting-order API/types/constants files are identical. Profession CraftingOrderResult
  adds ClassTrial49; the probe does not decode/action these results.
- Item/GetItemCount and bank CanView/CanUse existing declaration blocks remain unchanged;
  bank adds helpers. Bag-index constants elsewhere shift account-bank indices and add tabs.
  Local source inspection found no hard-coded BagIndex/AccountBankTab/CharacterBankTab use;
  count calls and runtime BankType lookup are retained. This is not bank usability proof.
- AddOnEnableState/AddOnSecurityStatus declarations move to AddOnConstantsDocumentation,
  retaining their values. Addon metadata/load reads are unchanged. Secret predicate changes
  concern loss-of-control restrictions; SecretPredicateAPI is identical. Existing fail-closed
  guards remain; no claim that secret behavior is fully validated by text comparison.
- GetBuildInfo retains existing returns and adds game-family/type helpers. Other changed
  currency/item/tooltip/unit blocks are additions or unrelated to the current read paths.
- Public notes flag TOC variable directives and non-player GUID behavior. These addons use
  plain Lua TOC entries, not Game/Family variable expansion; own-character identity is not
  inferred from creature GUIDs. No runtime compatibility shim is justified by this screening.

Native profession UI layout/loading files have also changed. This metadata-only pass does
not certify frame readiness, event timing, runtime API availability, native performance,
complete recipe coverage or actual crafting on the new client. Fail-closed guards remain.
Old native packets and guide evidence keep their old build/Interface provenance.

## Narrow metadata and preservation design

Update only Interface120105→120107 in all three TOCs: CraftArmy, CraftArmy_Diagnostics and
CraftArmy_GuideProbe. Retain addon versions, saved-variable names, file order, dependencies,
load behavior and development-only isolation. No runtime Lua or old fixture data changes.

The structural checks pin old metadata/hashes. Preserve immutable evidence rather than
rewrite historical hashes or broadly rebase:

- Dashboard checker expects120107. For the historical diagnostic TOC hash only, reconstruct
  the original header120105 after requiring one exact current120107header; every other byte
  still has to match the frozen diagnostic hash. Missing/duplicate/old headers fail.
- Probe checker retains its original227protected/contract/native/HEAD/index checks. Exactly
  three protected files (production TOC, diagnostic TOC, dashboard checker) have an explicit
  old-hash/new-hash transition. Only an exact approved new hash maps to its historical hash
  for old-baseline comparison; all other hashes remain raw and fail normally.
- Raw digest/freeze results remain current bytes, including the new probe TOC. No hash is
  falsely presented as both original and current. Permit only the two new IF01 report/test
  paths in the exact untracked set. All old runtime Lua, fixtures, reports and native packets
  remain literal; targeted negative metadata fixtures check the exception cannot hide drift.

## Validation and limitations

Writer and PRIMARY receipts, source identities and independent static review are recorded
in TASKS. Dedicated metadata regressions, all three structural checks, full probe/diagnostic
pure suites, all19Lua parse checks and exact raw/historical preservation are required.
No runtime Lua changes mean the deferred dashboard Lua-process crash investigation and its
large historical stress commands are not reopened just to change TOC metadata.

Success here means current metadata and local/source-level compatibility screening, not a
new in-game acceptance. No install, broad native suite, gameplay action, dependencies,
staging, commit, push, package or publication follows from this task.

## IF01 writer validation — local metadata scope

WRITER,2026-12-02. This appendix preserves every byte of PRIMARY's research prefix
(SHA256a319fd540e5f193c25b454c10b483a493c4cda1121f85581fbb4e6dcdea8b9a6). PRIMARY's26source
comparisons remain PRIMARY-attributed; local mocked/static results below are not new public
research, native GetBuildInfo/API evidence, installation or an in-game acceptance.

Implementation changes only first Interface120105→120107 in the three TOCs; versions,
entries/order, notes, DB names and load/development-isolation behavior are byte-preserved.
Dashboard checker is the exact approved current metadata/helper change. Probe checker keeps
digest() RAW and uses separate baseline_digest() ONLY for historical227/initial-explicit-hash
comparisons. Only the three exact approved new hashes at their exact named paths map to old
hashes. No broad path exemption, header-only hash waiver or frozen manifest rebase. All three
current TOCs must have one first exact120107header; old/missing/duplicate/wrong headers fail.

| Current raw path | SHA256 |
| --- | --- |
| CraftArmy/CraftArmy.toc | e523e62d48f87078397e48ddc70b9a0e60336615a81db0abf591b8c2e67ebf1c |
| CraftArmy_Diagnostics/CraftArmy_Diagnostics.toc | d913edba17e97b123949058cd64e3b0904c42fb8d114fb3ebdbc4a155e269dc6 |
| CraftArmy_GuideProbe/CraftArmy_GuideProbe.toc | b4d80d6ba419b2bfaa993fc7ed8cd9e5ef7a76a7f41c299c1ac4247375ea0103 |
| tools/check_dashboard.py | 06d3a025333f330c620e166f9dd88224e378633fc5d7991d1a8c784c24e672d8 |
| tools/check_guide_probe.py | 8e3108500f120266b4097b4de2e972abfa52cf0b67969fe26fb48aacf3261e42 |
| tests/interface_metadata.py | 1b237da3cbb9e8f6e7aae69956247400c424308e6294a3ab6d86347e1788e76b |

All19Lua/source-fixture bytes remain literal, aggregate
b85670ef2842f138bfc762397e4fa71f7cc7d8053e6af03a4bcaac2a38c7e068. The old793Guide Probe
fixtures retain old injected build/Interface values and their original assertions; they are
not rewritten to imitate a new client. New98metadata cases use stdlib memory-only mock bytes/
hashes, never rewrite repository files or call game APIs. Positive cases cover exact header
inverses/version/order; negatives cover missing/old/wrong/duplicate/malformed/not-first header,
extra/version/order drift, reconstruction/hash/path exemption leakage, raw-digest semantics
and19runtime byte-drift rejections. Source retention is not Lua execution; both full pure
Lua suites are separately required below. No deferred production crash/stress suite reopened.

### Exact local validation commands

After inspection, using already installed tools, these are the six IF01 groups:

1. `python3 -B tests/interface_metadata.py`
2. `python3 -B tools/check_diagnostics.py`; `python3 -B tools/check_dashboard.py`;
   `python3 -B tools/check_guide_probe.py` (all three must pass).
3. `lua5.1 tests/guide_probe.lua`; `lua5.1 tests/run.lua` (both full suites).
4. `luac5.1 -p CraftArmy/*.lua CraftArmy_Diagnostics/*.lua CraftArmy_GuideProbe/*.lua`
5. The complete read-only stdlib preservation command below.
6. `git diff --check -- CraftArmy/CraftArmy.toc CraftArmy_Diagnostics/CraftArmy_Diagnostics.toc CraftArmy_GuideProbe/CraftArmy_GuideProbe.toc tools/check_dashboard.py tools/check_guide_probe.py tests/interface_metadata.py docs/compatibility/interface-120107.md TASKS.md`

Group5 prints current RAW identities separately from historical-normalized comparison.
It verifies all original contracts/baseline/A1/B1/C1.1/G01/G02/G03/six JSON/HEAD/index and
old414/766source reconstruction through the inspected probe checker, plus unchanged793/
19Lua bytes, exact3TOC/dashboard prospective hashes and inverses, exact untracked scope,
format of all owned files (including new/untracked), report research-prefix retention and
TASKS bytes outside ONLY IF01state. No external snapshot access, shell/Git subprocess or
staging is used by the stdlib command. Group6 alone does not cover untracked-file whitespace.

```sh
python3 -B - <<'PY'
from pathlib import Path
import re, runpy
m = runpy.run_path('tools/check_guide_probe.py', run_name='if01_preservation')
assert not m['check']()
sha, digest, historical = m['sha'], m['digest'], m['baseline_digest']
t = Path('TASKS.md').read_bytes()
normalized = re.sub(rb'\*\*IF01 Run state.*?(?=<!-- GP01_RUN_STATE_END -->)', b'**IF01 Run state\n', t, flags=re.S)
assert sha(normalized) == '2e39acab0603333f0d72ff50d37c61307c55c98ef72b68f06a5fd7164b712103'
d = Path('docs/compatibility/interface-120107.md').read_bytes()
assert sha(d.split(b'\n## IF01 writer validation')[0]) == 'a319fd540e5f193c25b454c10b483a493c4cda1121f85581fbb4e6dcdea8b9a6'
for name, (old, new) in m['IF01_HASH_TRANSITIONS'].items():
    assert digest(name) == new and historical(name) == old and new != old
    print('CURRENT RAW -> HISTORICAL comparison', name, new, old)
toc_old = {
    'CraftArmy/CraftArmy.toc': '7d5a0a06cff301c45a445757abbd4f22065883a487b19fac1da0d73d999d431b',
    'CraftArmy_Diagnostics/CraftArmy_Diagnostics.toc': '7535ac339322765645ae0b27f3da926ccffc2baf3a30105c63683a82b9a99434',
    'CraftArmy_GuideProbe/CraftArmy_GuideProbe.toc': 'b35415ce54126220fc7446e9003c04847beba226148b406cf789f44123069e45',
}
for name, old in toc_old.items():
    data = Path(name).read_bytes()
    assert data.startswith(b'## Interface: 120107\n') and data.count(b'## Interface:') == 1
    assert sha(data.replace(b'## Interface: 120107\n', b'## Interface: 120105\n', 1)) == old
assert digest('CraftArmy_GuideProbe/CraftArmy_GuideProbe.toc') == 'b4d80d6ba419b2bfaa993fc7ed8cd9e5ef7a76a7f41c299c1ac4247375ea0103'
lua = sorted(str(p) for root in ['CraftArmy', 'CraftArmy_Diagnostics', 'CraftArmy_GuideProbe'] for p in Path(root).glob('*.lua'))
assert len(lua) == 19
assert sha(''.join(p + '\0' + digest(p) + '\n' for p in lua).encode()) == 'b85670ef2842f138bfc762397e4fa71f7cc7d8053e6af03a4bcaac2a38c7e068'
assert digest('CraftArmy_GuideProbe/SelfTests.lua') == 'e5f2f796966ea20a404d36f17fa54ef0cfd7660d2a2213452f2bfd1790ba3ae7'
assert digest('docs/guides/guide-probe-validation.md') == '94d5d10aca45c7a5eeeadd3057505c4676757f2b0866b94451e367b3a1cd8fda'
assert digest('tests/guide_probe.lua') == 'e8095376930aa66d92234642c51758e31fad83ad4249f1b95d51417d91ca5947'
tracked, index, head = m['index_data']()
assert index == m['INDEX'] and head == m['HEAD']
protected = sorted((set(tracked) | {'docs/guides/g01-feasibility.md', 'docs/guides/inscription-proposal.md'}) - {'TASKS.md'})
assert len(protected) == 227
old_manifest = sha(''.join(p + '\0' + historical(p) + '\n' for p in protected).encode())
assert old_manifest == '44fb4a94b9770ec1cc40a9a3f5c8f32d25d7f84b5a6fdeb3ad442af8b283a3d3'
print('HISTORICAL-NORMALIZED227', old_manifest)
print('CURRENT RAW227', sha(''.join(p + '\0' + digest(p) + '\n' for p in protected).encode()))
owned = sorted(list(toc_old) + ['tools/check_dashboard.py', 'tools/check_guide_probe.py', 'tests/interface_metadata.py', 'docs/compatibility/interface-120107.md'])
for p in owned + ['TASKS.md']:
    data = Path(p).read_bytes(); text = data.decode('utf-8')
    assert data.endswith(b'\n') and not data.endswith(b'\n\n') and b'\r' not in data and b'\0' not in data
    assert all(line == line.rstrip() for line in text.splitlines())
for p in owned:
    print(digest(p), p)
print('IF01 seven non-TASKS paths CURRENT RAW aggregate', sha(''.join(p + '\0' + digest(p) + '\n' for p in owned).encode()))
print('PASS IF01 raw/inverse/format/exact-scope/research-prefix/outside-state/19Lua/evidence/HEAD/index; no denied snapshot access')
PY
```

### Execution receipts and remaining gates

Piece2 writer preliminary4/4PASS/98of98 metadata: no Lua suite/parser or report edit then.
This piece3 appendix adds no source/test/checker changes. Full six-group results and final
seven-path raw freeze are persisted in TASKS after execution; TASKS itself is excluded from
its embedded raw aggregate to avoid self-reference and separately protected by exact
outside-IF01state normalization. No original evidence hash is replaced by a current hash.

CURRENT RAW227protected aggregate bad82b72cb860b46cb2610a0b6f2beb25d9e09a421e54437e2110b766a9b0423
is distinct from HISTORICAL-NORMALIZED227comparison44fb4a94b9770ec1cc40a9a3f5c8f32d25d7f84b5a6fdeb3ad442af8b283a3d3.
Only the production TOC, diagnostic TOC and exact dashboard checker transition in that227set.
Probe TOC/checker current raw aggregate changes do not rewrite old C1acceptance/native packets.
Only the two new IF01report/test names extend allowed untracked scope, not the original
eight-path probe OWNED baseline. Denied snapshot/independent executable operations are not
retried through another tool or role. Writer results are not independent verifier results.

Independent full static review and separate PRIMARY exact-revision local acceptance remain
pending. No native test, install/manual copy, gameplay/resource/order/Auctionator action,
publication/release or broad Retail12.1.7compatibility claim follows from this appendix.

Writer piece3 local six-group series2026-12-02: **6/6PASS**, every command in the six groups
above exited0,0failed/0incomplete/0unrun in that series:

| Group | Actual result |
| --- | --- |
| 1 | 98/98IF01 pure metadata cases PASS; native behavior UNVERIFIED. |
| 2 | All three structural checks PASS: diagnostic9required files; dashboard17required files/169Markdown/898local links/anchors; probe current120107headers/exact3historical transitions/original contracts/native evidence/old fixtures/exact scope/HEAD/index/development isolation. No release archive check. |
| 3 | Full Guide Probe793/793PASS; full diagnostics23/23PASS. Injected pure fixtures, not live-client evidence. |
| 4 | All19unchanged addon Lua files parsed; exit0/no output. No production runtime/crash suite executed. |
| 5 | Exact documented stdlib body PASS: current raw vs historical identities, all3TOC inverses/exact predicted dashboard hash, full19Lua/old793source/414and766reconstruction, research prefix/outside-state/format/scope/native history/HEAD/index. |
| 6 | Exact scoped diff whitespace command exit0/no output; untracked-file format additionally covered by5 without staging. |

The first piece3 dispatch's PRIMARY-reported `getaddrinfo EAI_AGAIN chatgpt.com` was a transport
failure, not permission denial or a failed local test. SAME writer resumed2026-12-03 and
revalidated the already-written appendix and exact current file fingerprints against its
preceding actual local command receipts: no unexpected source drift. No source/runtime/test/
checker mutation is needed on this resume; no network or denied operation is retried by local
checks. Historical preparation prose/untracked-report mismatches stay recorded in TASKS.

After this receipt-only append, all six groups are re-executed for the final frozen delivery;
closing outcomes/final raw hashes live in TASKS. Independent review and PRIMARY acceptance
remain separate pending gates. Writer-local success is not new native/API coverage.
