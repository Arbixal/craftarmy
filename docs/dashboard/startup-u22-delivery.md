# U22 — startup saved-view recovery delivery

WRITER,updated2026-11-28; source revision2+PRIMARY Amendments1/2; loaded marker
`0.2.0-mvp+u22.1`. Implementation/testing/documentation complete through checkpoint6;
**PARTIAL task,6/7 complete**, paused before independent review/PRIMARY acceptance7.
Review acceptance: **None — not a review**. No installation, native acceptance or release.
Initial independent review1 remains **CHANGES REQUIRED/F1** until SAME verifier FULL re-review.
**OPEN validation risk: intermittent cross-baseline process SIGSEGV; root cause UNKNOWN.**
[TASKS U22](../../TASKS.md#u22--startup-player-dot-and-concentration-recovery) governs gates;
the [settled source contract](startup-u22-contract.md) remains authoritative.

## Problem, method and bounded change

The frozen [research report](startup-u22-investigation.md) reproduces a reachable retained
saved-view latch, not the actual Retail API trigger:16cases at48/96rows,64core+24movement
states. Enabled-native publication can fail capability checks, successfully migrate to
legacy, yet retain observed-only decoration/interaction. Ordinary frames do not requalify
that view; explicit saved-view Refresh did. Unsafe source and failed physical migration
were separate rejected controls, not successful recovery or usable zero observations.
The original report's planning/status labels are historical; later authority is TASKS/source2+A2.

The chosen fix schedules **one next-dashboard-frame original Refresh/StartBuild** only
after a current completed saved-model publication's production Render returns false,
publishing has cleared, and the same previously enabled native instance is capability-retired,
disabled and proven successfully migrated. Pending/dirty/migrating/unsafe/operation/busy
states, invalid source, initial probe decline, already-retained/incomplete source and ordinary
legacy paint failures cannot qualify. Native stays permanently disabled; ready legacy
publication is not evidence that native methods became safe.

A private ticket captures source/options/GUID context, build/render/write epochs, source
revision/collector identities, rows/completed, frame/viewport/roster and scroll/offset.
The frame consumes it **before callbacks**, validates the same owner/source/physical state,
shown/noncombat UI and unchanged original Refresh/StartBuild identities, and rechecks
ownership after callback-capable operations. Wrappers are refused, not bypassed. Lifecycle
DropCompleted/Refresh and accepted Retain/StopBuild clear tickets. Reentrant newer jobs,
source, selection, paint, hover or input are never cleaned up/restored by the old attempt.
Entering the ordinary rebuild skips the rest of that dashboard frame; rejection/throw does
not retry. With no ticket, only the new branch runs: no recovery allocation/query.

### Amendment1 — clock admission, not global clock policy

Original revision2's clock wording exposed a genuine design mismatch in the first runner:
the ordinary build accepts missing time as observed-only/no-cyan, whereas the recovery
assertion required retained/gated behavior. The writer stopped at120/121 rather than silently
changing that policy. PRIMARY Amendment1 explicitly adds four recovery-consumption lines:
one protected `collector.Now` query, ownership recheck, protected `C.Integer(now,0)` validation,
then ownership recheck before Refresh. Only an integer epoch>=0 admits the automatic attempt.

Missing/throwing/nonfinite/negative/fractional or other invalid admission time consumes the
ticket with **zero automatic Refresh/jobs**, retained actions gated and no idle300 retry.
The original gated-state assertion stays; only the approved admission-attempt expectation
changed1→0. Later time loss **inside** an admitted ordinary rebuild keeps its unchanged
observed-only/no-cyan semantics, valid source/actions and qualified GUID dot. Valid epoch0
is not fabricated observed zero and cannot justify gain before saved observation time.

### Amendment2 — F1 live captured-scope qualification

Independent FULL STATIC review1 found a medium blocking gap: late visibility/combat/clock/
integer-validation callbacks could mutate option values in place or apply saved observations
through the same handle without changing cheap ownership identities. Old173groups/full20PASS
did not cover that escape and remain old-candidate evidence, not validation of corrected bytes.

PRIMARY A2 makes recovery-local `current()` stronger at every existing callback boundary.
The ticket captures the unchanged pure `S.Revision` function identity and refuses replacement.
Cheap owner checks bracket the captured live same-handle revision query; reader/owner/revision
must still match. Then BOTH live options and context-options are compared to captured primitive
values through bounded raw iteration/rawget: plain tables, no metatables, maximum16keys.
A final cheap ownership check follows, with no helper/metamethod/collector/native callback
after those primitive comparisons. There is no recursive/global source/Storage policy change.

Same-reference value drift, same-handle revision drift or reader replacement consumes/refuses
the old ticket with **zero automatic Refresh/jobs**, preserving newer options/token/graph and
no300idle retry. This applies after visibility, combat, Now and Integer, immediately before
the exact original Refresh. Native remains retired; no safety flag is cleared to force ready.

## Source boundaries and data safety

- `CraftArmy/Dashboard.lua`: only the seven approved regions—marker, forward locals,
  lifecycle cancellation, frame branch, original Refresh binding, publication capture/arming,
  and original StartBuild binding/private consumption. No native fallback/repair/capability,
  rendering guard, U21 tuple-helper or ordinary build-clock policy change.
- `tests/refresh_continuity.lua`: exactly two loaded-marker literals u21.1→u22.1.
- New `tests/startup_recovery.lua`; this new report; numbered evidence and permitted U22
  execution state. All other source/tests/research/README/AGENTS/PLAN/config/media protected.
- Recovery rebuilds the **same saved handle**; no Scan/Request/Context acquisition, saved
  observation write, collector revision bump, reset, profession action or gear change.
  Predictions remain display-only, never saved/sorted/used for attention. Unknown, stale,
  observed, estimated and field-specific N/A remain distinct.

The source auditor inverses all seven regions back to PRIMARY's actual dirty/new u21.1
preimage and checks the exact two-marker adaptation,1128protected paths, research/prior
evidence and HEAD/index/staged diff. A1/A2 use only explicit amended contract/task expectations;
the original manifest/audit/preimages remain immutable. No HEAD-only comparison/rebaseline.

## Regression methods and results — WRITER only

The new runner extracts inspected helper definitions, never old testcase lists/research
executables for setup. Fresh private synthetic roots/widgets call actual production methods;
identity-preserving debug hooks count original Refresh/StartBuild/build entries, not opaque
public wrappers. Optional sole `--baseline` loads only Dashboard from the source preimage;
optional sole `--pre-f1` instead uses the immutable run24Dashboard snapshot. Normal execution
has no artifact dependency. Neither mode copies over production or substitutes function bodies.

| Evidence | Exact result |
| --- | --- |
| Historical A1 `lua5.1 tests/startup_recovery.lua --baseline` | run14 exit1;8genuine recovery REDs,4healthyPASS;613823assertions; original baseline, not A2validation |
| Historical A1 `lua5.1 tests/startup_recovery.lua` | run14 exit0;173/173groups,18,694,192assertions; old-candidate full20 run16/18/20/22 |
| `lua5.1 tests/startup_recovery.lua --pre-f1` | run26 exit1;201PASS/44genuineREDs;25,080,616assertions; corrected runner on frozen pre-F1 Dashboard |
| `lua5.1 tests/startup_recovery.lua` | run27 exit0;245/245groups,28,348,114assertions; corrected candidate; same result full20command1 run31 |
| Current `python3 -B artifacts/u22-comparison/source/batch.py writer N`, separately dispatched N=1,2,3,4 | run31/33/35/37 all exit0;20/20ordered commands PASS;0failed/incomplete/unrun IN THIS SERIES ONLY |

All173old regression bodies/assertions retained. Explicit173→245 expansion adds72groups:
48hook late-drift (two sizes×four boundaries×live/context/source×return/throw),8actual Now
callback drift,4reader-replacement and12raw-option-domain cases. Pre-F1's44REDs are genuine
zero-old-Refresh assertion failures:28late-return escapes (24hook+4actual Now),4reader and
12raw-domain cases; all173old groups and28new throw controls passed. Corrected245GREEN had
no failed GREEN attempt. Evidence/snapshots and exact correction diffs are frozen at run28.

Focused membership includes8automatic recovery cases,24ticket cancellations,96reentry
combinations,26clock-domain and2later-clock-loss cases, plus safety/healthy controls.
The explicit121→173 expansion added26+2+24 A1groups without removing unrelated assertions.
Eight48/96recoveries use one original automatic Refresh/StartBuild, two total source builds,
permanently retired native and no acquisition; persistent injected native failure stays
installed but is not called again. Source graphs/freshness/all-account token identities
survive, including300idle no-retry frames and explicit valid recovery after rejecting controls.

Ready recovery independently matches genuine legacy and explicit-refresh oracles for full
physical surfaces, all14cell/eight-tree-slot normal+Shift hovers, current-GUID dot, observed
bars and eligible cyan. Movement destination3/back0 is asserted independently; oracles get
identical movement history. Historical14hidden native/legacy cyan-width differences are
preserved, not normalized into false byte equality. Failed migration/unsafe source remain
fail-closed; completing a model or clearing retained alone is not physical safety proof.

U19 work/physical bounds and U21 flat immutable ledger/allocation controls remain covered.
The new recovery runner's debug-call tuple budget is not itself literal-constructor proof.
Separately, retained full20 command2 executes the complete U21 allocation runner:25groups,
5,603,806assertions; actual/literal constructors169for one move and1668for ten in legacy/
fallback at48/96, widget568/5673 and Check19/190. Native/direct/non-ready/wrapped/timer/
publication controls remain outside the helper. These are mocked operation/constructor
counts, not native heap/FPS/latency measurements.

Full20 also retains every legacy/display/transaction/native/renderdiff/scroll/profession/
continuity suite, dashboard512groups plus K6supplement744/K7supplement565checks, diagnostics
23/23, both structural checks and whitespace. Full46/100/200characters×two-profession rich
growth/archive/Details/reload coverage remains intact (92/200/400rows); no reduced stress.
Current full20 covers the complete original inventory, not a focused F1-only substitute.

### Evidence and comparison identity

All paths below are repository-relative; writer packets are under `artifacts/u22-comparison/`.

- Original actual-source manifest `source/manifest.json`, SHA256
  `be6b0e66da9fbfd116f8ccaf4d7021d73356e16635136135e8ca6bda6b6a607d`.
- Explicit A1 `source/amendment1.json`, SHA256
  `1e54d73fd31ed2089e537638dd3ac37c4e366c582b0289b36d9767502a351597`.
- Explicit A2 `source/amendment2.json`, SHA256
  `a80eea2e1f3376ab321e37d23b1c50e7c5fd9b8f022c103e040c0460c23df9af`.
- Corrected Dashboard SHA256 `aa77a88e28a5cdb8f82d40f85e53da5bad962145d6ed17b289c013355827a62f`.
- Corrected runner SHA256 `e9972207ac01c286c2e700e540abd94b1571e163ff4a1a4de95ad156ccc6fd2c`.
- Refresh runner SHA256 `cc2b51187c374341b2018fa05aa3f5f49c03c98075001aa5be45f787cb1e0093`.
- Research full16case data/report evidence: `writer/run-5/`, aggregation run6, results run7.
- Historical A1 focused commands/full logs/snapshots run14; source/A1 diffs run15; old full20
  run16/18/20/22, aggregation run23 and old review freeze run24 remain immutable.
- Old report snapshot run24 SHA256 `56ab23d887fd39e76c355ec9c3207981f9c7561d77048171ff3c13d870945f0e`.
- Initial independent finding: `review1/findings.md`; original review manifest remains immutable.
- A2 pre-F1 RED run26; corrected GREEN run27; exact candidate/correction/newtest diffs and
  outcome index `writer/run-28/results.json` (all173old groups retained).
- Current successful full20 batch1 commands1–5 run31; batch2 commands6–10 run33;
  batch3 commands11–15 run35; batch4 commands16–20 run37. Each `results.json` records
  exact argv/exits/full-log SHA256s and same corrected source identities.
- Complete [current full20 index](../../artifacts/u22-comparison/writer/run-38/full20.json) cross-checks
  every ordered argv/exit/log hash/current candidate. This is WRITER evidence, not independent execution.
- Corrected checkpoint6 final index `artifacts/u22-comparison/writer/run-39/results.json`: current
  target/report hashes and snapshots, complete actual-source-preimage-relative diffs,
  new test/report additions from absent baseline, separate PRIMARY A1/A2 planning deltas,
  pre-F1 correction/report deltas, all prior source/review1/run1–38 hashes (including failed
  outputs/triage/snapshots), copied exact20command index and documentation-check log hashes.
  It is the corrected review freeze, not HEAD; source/tests remain identical to run28.

### OPEN cross-baseline process-crash validation risk

Initial corrected batch1 run29 remains **FAILED/INCOMPLETE:3PASS,command4SIGSEGV(exit-11),
16unrun**. `lua5.1 tests/display_cache.lua` produced an empty full log; no test failure site
or root cause was established. Original results/logs and run30stop record remain unchanged.

Separately PRIMARY-attributed bounded triage, not writer full20 or independent acceptance:

- `source/primary-triage-1/results.json`: exact unchanged full suite exits0,0,-11; stop.
- `source/primary-triage-2/results.json`: stdout-unbuffered full suite three exit0 results;
  no crash location identified. Installed debugger tools unavailable; no installation authorized.
- `source/primary-triage-3/results.json`: full accepted-u21.1 Dashboard-only control exits0,-11;
  stop. Only the Dashboard loader was redirected to the immutable accepted-source preimage.

The same process signal with accepted U21 Dashboard shows the failure is **not unique to A2**.
It does **not identify a Lua-runtime/client/addon root cause or erase any failure**. Root cause
remains UNKNOWN; general process reliability is not established by passing local suites.
PRIMARY explicitly authorized one unchanged batch1 revalidation after triage; run31passed,
then separately dispatched batches2–4passed. The new20PASS applies only to that current
successful series. The single revalidation authority is consumed; no automatic retry loop.
**Carry this OPEN risk and immutable failure/triage evidence into SAME FULL re-review and
PRIMARY acceptance.** No debugger/dependency/native/private-data work is authorized here.

## Preserved failures, recovery and remaining gates

Research run1–3 fixture identity/extraction/queued-input failures and run4's superseded
complete data remain immutable. Implementation run8–13 includes genuine baseline RED,
failed fixture/candidate attempts, mismatched movement-history hidden widths and invalid
Lua5.1 tail-return probe assumptions, an overbroad invalid-handle classification, the final
clock blocker and a task-scope audit failure corrected before stop. None is relabelled PASS;
exact chronology is in TASKS/run12–15. A1 is an explicit PRIMARY amendment, not a quiet
assertion relaxation. Passing final tests do not erase those earlier outcomes.

When admission/source/physical qualification fails, the ticket is consumed without an
automatic retry. Existing explicit Refresh/reopen may recover after conditions become safe;
it cannot make invalid source or unsafe physical migration ready. No new scan/reset or native
re-enable is requested. No rollback/install/Git operation is authorized by this delivery.

No actual client-trigger diagnosis, Retail API tolerance validation, native smoothness,
estimate-accuracy acceptance or new user-native procedure follows from mocked/local PASS.
Historical independent executable denial remains NOT RUN. Next: PRIMARY reports6/7 and
20/20 and documentation checks4/4 with the OPEN risk, dispatches **SAME verifier FULL STATIC
re-review of the entire corrected frozen scope, not F1-only**, and persists findings/gate.
Only after review PASS may separate PRIMARY full20 checkpoints/local acceptance proceed.
Review1 CHANGES REQUIRED remains until that re-review; task7 is pending. The writer stops;
no child/reviewer was launched and no PRIMARY/native execution was borrowed as writer evidence.
