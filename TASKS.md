# TASKS — CraftArmy

> Current implementation handoff and recovery point. Read with [PLAN](PLAN.md).
> Historical contracts are linked below, not active instructions.
> Use `living-plan` for maintenance and `agent-handoff` before delegation.

## L02 — Lua lint and formatting cleanup

**CURRENT EXECUTABLE TASK2026-12-03:** user requests fixing Luacheck/StyLua findings. This
supersedes the pre-tidy-up pause for THIS scoped source cleanup only; no guide feature work,
native/install or Git operations authorized. Prior checkpoint bd7491fd5e43b9dc28e48539c95661deec555576
was committed/pushed and tree clean; publication approval consumed. Primary owns task/design/
review/acceptance; one synchronous implementer, no children/parallel agents.

### Goal, why and comparison

Make both exact maintained-root commands exit0 with diagnostics/settings unchanged, preserve
runtime behavior and full test coverage. [L02 report](docs/references/lua-cleanup-l02.md)
records inherited2351warnings/37style failures, method and limits. PRIMARY inspected configs,
source-sensitive fixture setup and formatter support. No missing tools or design blocker.

Immutable comparison manifest `artifacts/lua-cleanup-l02-2026-12-03-5ao4d1t3/manifest.json`
captures clean actualHEADbd7491fd5e43b9dc28e48539c95661deec555576,244tracked nonsecret identities,
index hash and all37Lua preimages in sibling `before/` mirror. That manifest/mirror NEVER
changes. New logs/canonical formatted comparisons go ONLY in NEW child directories of this
L02artifact root. No old/denied snapshot access, secret/runtime/private scan or packet rewrite.
This is an explicitly scoped CURRENT cleanup comparison, not replacement of historical
GP01/C1/IF01 hashes or a claim that their frozen checkers pass. Python checkers/metadata tests
stay unchanged; their pre-existing historical-baseline/artifact-discovery limits remain open.

### Exact writable manifest —39paths

The37Lua paths below, ONLY L02 Run state/receipt area below in TASKS, and append-only Results
in new docs/references/lua-cleanup-l02.md. PRIMARY owns contract; writer must not alter it or
the report's existing authority/method prefix. All other files, configs, TOCs/versions,
AGENTS/README/PLAN, Python/tools/old docs/evidence/assets and prior task history frozen.
```
CraftArmy/Collectors.lua
CraftArmy/Commands.lua
CraftArmy/Core.lua
CraftArmy/Dashboard.lua
CraftArmy/Data.lua
CraftArmy/Details.lua
CraftArmy/Knowledge.lua
CraftArmy/KnowledgeCheck.lua
CraftArmy/SelfTests.lua
CraftArmy/Storage.lua
CraftArmy/ViewModel.lua
CraftArmy_Diagnostics/Commands.lua
CraftArmy_Diagnostics/Core.lua
CraftArmy_Diagnostics/Probes.lua
CraftArmy_Diagnostics/SelfTests.lua
CraftArmy_GuideProbe/Capture.lua
CraftArmy_GuideProbe/Commands.lua
CraftArmy_GuideProbe/Core.lua
CraftArmy_GuideProbe/SelfTests.lua
tests/collection_continuity.lua
tests/cooking_enchant.lua
tests/dashboard.lua
tests/display_cache.lua
tests/fontstring_continuity.lua
tests/gathering_activation.lua
tests/guide_probe.lua
tests/legacy_ready_scroll.lua
tests/native_viewport.lua
tests/profession_completion.lua
tests/profession_expansion.lua
tests/refresh_continuity.lua
tests/render_diff.lua
tests/render_transactions.lua
tests/run.lua
tests/scroll_performance.lua
tests/setter_allocation.lua
tests/startup_recovery.lua
```

### Settled design and five-piece serial queue

1. **Planning COMPLETE:** current comparison/39path scope/constraints/tests prepared PRIMARY.
2. **Implementation — bounded SAME-writer checkpoints, report progress between calls:**
   A) Inspect all affected sources/runners. Run18default reference suites from pristine
   L02before mirror (same code, separate attribution/logs; no optional flags/old artifacts).
   On failure STOP for PRIMARY classification before edits. Then pure formatting of exact37
   paths with installed StyLua/config/--verify, archive exact formatted inputs/outputs/diff
   and per-file verification results; parse37 and run full lint/style for remaining findings.
   NO manual lint edits/test-anchor fixes in A. Return checkpoint even if routine work remains.
   B) Correct lint findings in19addon Lua files only (including their SelfTests), retain
   scoped binding map/manual delta vs verified formatted files; syntax/lint/style changed
   files and probe793/diagnostic23 suites. Return checkpoint; no standalone test edits yet.
   C) Correct18standalone Lua test findings and strictly equivalent source-extraction/private-
   binding anchors required by formatting/renames. Preserve all assertions/case matrices/
   loops/workloads/error expectations. No role/config/fixture/environment relaxation. Parse/
   lint/style/full suites, return checkpoint before final validation. Block on an unapproved
   design fork or unexplained behavior change; do not choose runtime fixes to clear warnings.
3. **Testing/documentation:** SAME writer full six groups below, preservation/freeze and
   appended Results, return. No self-review/acceptance; later corrections same writer.
4. **Independent review:** full current scope plus semantic delta vs verified formatting;
   read-only verifier, prior executable denials remain NOT RUN; PRIMARY persists complete
   findings/gate before correction/acceptance. Platform N/A: no CI/hosting/IAM/release changes.
5. **PRIMARY acceptance:** exact reviewed revision, separate full six groups; static/local
   acceptance distinct from native/release. No staging/commit/push from prior permission.

Allowed lint mechanics: whitespace/wrapping/comments and byte-equivalent literal splitting;
scope-aware local/argument/loop renames, conventional ignored placeholders preserving argument
positions and all side-effectful evaluation; shadow fixes preserving correct lexical binding,
public names and receiver semantics. Preserve debug-inspected private bindings or strictly
map equivalent names in tests; never switch actual-production checks to mocks. Test-only
rawget/rawset for intentional standard-library probes/hooks is permitted only with the same
observed predicate/hook/restore/fault behavior, not as a blanket way to hide global writes.
No automatic purchases/crafts/Knowledge/Concentration/order/Auctionator/new APIs or runtime
features. No removal of validation, coverage, timing limits, stress sizes or difficult cases.

### Required validation — six groups, writer3 and PRIMARY5 separately

Inspect configs/scripts first; installed tools only. Logs below L02 NEW run directories,
exact argv/exit/full stdout-stderr/hashes/attribution. No prior packet overwrite or new tool
installation. Announce long indivisible suites; failures keep actual exit/coverage and stop
for PRIMARY classification, never unbounded retry or reduced coverage/limits.

1. `luacheck --config .luacheckrc CraftArmy CraftArmy_Diagnostics CraftArmy_GuideProbe tests`
   —37files,0warnings/0errors required. No ignores/suppression/config change.
2. `stylua --check --config-path .stylua.toml CraftArmy CraftArmy_Diagnostics CraftArmy_GuideProbe tests`
   —all37PASS; per-file initial pure-format --verify evidence retained separately. Formatter
   writes authorized ONLY those37Lua paths; manual changes use patch, not broad text rewrites.
3. Installed `luac5.1 -p <path>` for EACH of37files; no luac.out or fixture execution hidden
   as parse, no parser/version downgrade or coverage loss.
4. ALL18default standalone commands, serial, no flags, each full coverage; compare baseline
   cases/assertions and candidate, keep intentional fault scenarios. Order: `lua5.1 tests/`
   display_cache.lua,render_transactions.lua,native_viewport.lua,render_diff.lua,
   scroll_performance.lua,cooking_enchant.lua,fontstring_continuity.lua,
   collection_continuity.lua,refresh_continuity.lua,profession_completion.lua,
   gathering_activation.lua,profession_expansion.lua,dashboard.lua,run.lua,
   legacy_ready_scroll.lua,setter_allocation.lua,startup_recovery.lua,guide_probe.lua.
   No optional --baseline/--pre-f1 ignored historical-code execution. Reference runs use the
   NEW pristine37file mirror at its root, inspected to have no external dependencies in
   default mode. Known intermittent Lua process SIGSEGV is NOT solved by this cleanup;
   on crash record INCOMPLETE/FAIL exactly and return, do not start runtime investigation.
5. Read-only manifest/scope/equivalence: all244baseline files outside owned39paths unchanged;
   no new files except report/ignored own logs; original HEAD/index/config/TOC/old native/task
   packets/old docs preserved. Compare all37 to original and verified-format baseline; explicit
   manual binding/fixture-anchor/literal delta; all fixture coverage retained, hook/spy behavior
   unchanged. Preserve TASKS outside only L02state and report before Results, with body hashes.
   Runtime source changes here are intentional, never relabel old byte-hash guards as fresh
   current PASS. Existing Python historical-checker/doc-snapshot limitations remain explicit;
   no checklist skip or misleading aggregate ALL-PASS across non-current historical gates.
6. `git diff --check -- CraftArmy CraftArmy_Diagnostics CraftArmy_GuideProbe tests TASKS.md docs/references/lua-cleanup-l02.md`
   plus explicit UTF8/EOF/whitespace for new report; no staging. Local checks/mocks do not
   certify new-client API behavior, native FPS/permissions or guide content completeness.

### Report back

At every stop: writer records done/checkpoint/blocked/exactresume, lint/style warnings/files/
errors with code counts, parse and full-suite passed/failed/incomplete/unrun counts, actual
commands/log identities, raw candidate path hashes+aggregate, scope/config/history protection,
AST-format vs manual semantic delta and fixture preservation. Return full agent-handoff
envelope. No active contract/other files while writer runs. PRIMARY owns user progress,
finding persistence and final acceptance. Any required scope expansion returns first.

<!-- L02_STATE_START -->
**L02 Run state — COMPLETE,5/5complete, PRIMARY local acceptancePASS:**1planning,
2implementation,3testing/documentation,4independent static review,5PRIMARY acceptance done.
PRIMARY separately executed SIXgroups6/6PASS,59/59requiredchecksPASS,0failed/incomplete/unrun:
exactfull lint0warnings/0errors/37files; style37PASS;parse37PASS;fresh18/18default runtime
suitesPASS in originalorder, preserving reference summaries/assertioncounts/orderedcases;
scope/equivalence/protection and whitespace/reportUTF8/EOF PASS. Five preservationproof
subchecks freshly5/5PASS, separately counted. No sourcewrites during review/PRIMARY checks.
Receipts NEW checkpoint5-primary/acceptance-results.json,commands.json,runtime-results.json,
runtime-summary.json,final-protection.json; logs/hashes and effective primaryproof scripts
retained. Primary batch checkpoints6/12/18 retained in conversation; no referencebatch rerun.
Final state/report-only bookkeeping check follows this append; no sourcecheck invalidation.
ReviewPASS frozen39target e8a1530e2bc5d5466cdaee0d5708bff73fb6e75c4c0fd176e7303d0cb9cfe2ef,
source da7d40a517f82f76e94000edd940f25b826612b7f5d9238b6090ea47bc8d5290; no blockingfindings.
Verifier ses_dc4672e25ffeF4tGVEJ9R2I5pf reviewed full postformatdelta/664bindings/15specials/
literalfixtures/10anchors/14ranges/wrapper; no behavior/coverage/publickey regression found.
Reviewer ran NO executablechecks. Initial readonly shell denied and not retried; HEAD/index/
hash/inventory/endtree unavailable independently; fingerprints supplied, not recomputed.
PRIMARY confirmed ALL39live hashes plus HEAD/index match frozenreviewtarget before this
state/report append. Source remains frozen; docchanges now only attributed gatebookkeeping.
Platform/.NET/React review N/A: no corresponding changes. Historical checker/SIGSEGV limits
remain open; no new native/API/FPS/guidecontent/12.1.7compatibility acceptance. No activewriter/
runtimejob after completion. At acceptance allchanges uncommitted and HEAD/index/configs/
history preserved; subsequent explicitly approved publication below intentionally changes
HEAD/index, without rebasing immutable acceptance/history receipts.

**One-time L02 publication approval:** user now requests "commit and push these changes".
PRIMARY may stage ONLY exact39L02paths (37Lua manifest above,TASKS.md,thisL02report), create
one cleanup commit on main with parentbd7491fd5e43b9dc28e48539c95661deec555576, then normal
non-force push HEAD to origin refs/heads/main at github.com/Arbixal/craftarmy. No tags,other
branches,release/install/deployment/dependency or additional sourcecleanup. Source37matches
acceptedaggregate da7d40a517f82f76e94000edd940f25b826612b7f5d9238b6090ea47bc8d5290; onlythis
state/report approval notes changed after review. PRIMARY preflight: exact39scope/no staged
or unfamiliar files,liveorigin/main matches parent,no active hooks/workflows. Do not rerun
full accepted suites for unchangedsource; verify stagedbytes/scope and whitespace instead.
Actualoperation status/commitSHA/remoteidentity/clean-tree evidence retained in NEW ignored
artifacts/lua-cleanup-l02-2026-12-03-5ao4d1t3/publication/receipt.json and Git history, avoiding
a self-referential follow-up bookkeeping commit. Read receipt/liveGit at any interruption;
never infer retry or another commit/push authority after completedoperation. Publication is
separate from localacceptance; native/client/historicalchecker limits remain unchanged.
Exactnext: finish this scoped publication and report verified result. Subsequent guidework
keeps its existing planning/content/integration gates; no continuing Git authority.

**Historical task3 completion receipts — writer attribution, not PRIMARY execution:**
Six WRITERgroups6/6PASS;59requiredchecks59PASS/0failed/incomplete/unrun,proofsubchecks5/5PASS.

Fresh task3 receipts `artifacts/lua-cleanup-l02-2026-12-03-5ao4d1t3/checkpoint3/`.
Completed IDs/categories:1planning,2implementation,3testing/documentation. six-group-summary.json
and group5/group6-results.json record all six current groups. Group6 exactscoped gitdiff--check
exit0, emptylogs, reportUTF8/EOF/whitespace PASS. Final document-tail/39path review-target and
packet freeze are recorded in final-bookkeeping.json/final-review-target.json after this
completion update. Source-review snapshot/diffs/maps below remain unchanged after checks.
Current37aggregate remainsda7d40a517f82f76e94000edd940f25b826612b7f5d9238b6090ea47bc8d5290;
frozen-source/ exactreview snapshot and candidate-lua.json raw37hashes. Freshgroups1–3 PASS:
exactfulllint0warnings/0errors/37files, exactfullstyle37PASS,37Lua5.1parsesPASS. Freshgroup4
18/18defaultcandidatecommands PASS in exactcontract order,0failed/incomplete/unrun, no flags,
reference rerun or borrowed oldresults. Every command retains original reference summary/
assertion counts and ordered PASS-case lists. static/commands.json and candidate-suites/
commands.json retain exactargv/cwd/exits/fullstdout-stderr hashes and attribution IMPLEMENTER.

Freshgroup5 PASS:206protectedtracked hashes(all244baseline identities covered by scoped
source/TASKS comparisons),37current snapshots,8priorpackets,39mirror/configs,HEAD/index and
exactsource/untracked scope preserved; TASKSoutside-state and original/fullpreTask3report
prefixes unchanged. Five fresh equivalence subchecks PASS:initial7addon subset;19addon full
model/literals;15special deltas+wrapper actual target;18standalone whole/executable-literal
and10anchors;14exacthelper ranges/unique loader/painter statement. Freshmaps32initial+397addon+
235standalone=664alpha bindings;15special delta scopes separately audited, plus1explicitly
approved real forwarding normalization. No unexpectedcapture/behavior defect or source fork.

review-source-manifest.json compares all37original/verified2A/finalraw identities;32files
have postformatmanual deltas,5remain pureformatonly(Knowledge,diagnosticsCore/SelfTests,
tests guide_probe/run). Complete3diffs original-to-verified2A,verified2A-to-final,original-to-
final and review-map-index.json freeze full comparison/manualmap/proof pointers for review.
Originalaggregate753e29295c1582132820ac19ab4f84c9c9fa9916b439d9aa758c74fe779d3c41;
verified2A90dfe12f09468b79c0d362f0180c01906df970702832747421b22274dae72ade. Prior pureformatter
AST lineage retained, not reexecuted by writing frozenLua. Historical failed helpers/fixtures,
unrebased Python/doc-snapshot limits, prior independent execution/path denials and deferred
Lua-process crash-risk issue remain attributed/open. Local/staticPASS is not native/API/FPS,
independent review, PRIMARY acceptance or release. Exact next: PRIMARY publishes3/5progress
(1planning,2implementation,3testing/documentation), then dispatches read-only independent
review4 on final-review-target.json/frozen-source and completecomparison/maps. Persist all
findings/gate before correction or PRIMARYacceptance5; no source changes while review runs.

**Historical completed2C checkpoint below — prior6PASS/12UNRUN attribution preserved:**

Current correction receipts:
`artifacts/lua-cleanup-l02-2026-12-03-5ao4d1t3/checkpoint2c-wrapper-correction/`.
Final37aggregateSHA256da7d40a517f82f76e94000edd940f25b826612b7f5d9238b6090ea47bc8d5290;
candidate-lua.json raw37hashes and candidate/ snapshot; wrapper-correction.diff exactdelta
against prior1b7a0c6...candidate. Only existing U02 case changed: private originalFunctions
table retains original local/store; wrapper genuinely reads originalFunctions[key](self,...).
Other36Lua byte-frozen. No dummy read, extra assertion, removed table/mutation or suppression.
No source writes after candidate capture; all seven older packets preserved, failures intact.

IMPLEMENTER45/45core checks PASS,0failed/incomplete/unrun:37Lua5.1parses, exactfulllint0warnings/
0errors/37files, exactfullstyle37PASS, and authorized6default commands serial/fullcoverage.
dashboard512/512 plus K6supplement744checks/K7supplement565checks PASS;diagnostics23/23PASS;
legacy_ready_scroll37groups/21656897assertionsPASS;setter_allocation25groups/5603806assertions
PASS;startup_recovery245groups/28348114assertionsPASS;guide_probe793/793PASS. All six retain
exact original reference summaries/counts and ordered PASS-case lists; no reference rerun.
Exactargv/cwd/exits/loghashes in final-static/commands.json and runtime-six/commands.json;
runtime-six/summary.json retains actual6/6 denominator. Corrected candidate's full18batch
coverage is6PASS/12UNRUN; the preceding12PASS remain old48737d9...revision attribution. Do NOT
claim fresh18PASS. Task3must freshly run all18 in full contract order on this corrected scope.

Reaudited15special deltas15/15PASS, no additional capture defect. wrapper-forwarding-proof.json
proves tablefresh/plain/private; fixedsixdistinct keys; sole storage/read references; unchanged
entry after install; same original function/receiver/varargs/return/error forwarding and counts.
Original verified2A U02case is token-equal after only approved table-name/callee normalization;
all literals/hooks/assertions retained. special-delta-binding-audit.json records actual scopes.
Existing2C235binding/10anchor/14helper-range proofs remain frozen and applicable to unchanged
standalone files. Pre-runtime guards3/3PASS and final guards3/3PASS:206protectedtracked hashes,
36frozenLua,7priorpackets,39mirror/configs,HEAD/index, exactscope/candidate37 and TASKS/report
prefixes; whitespace and reportUTF8/EOF PASS. Final document-tail/packet freeze follows in
final-bookkeeping.json. No native/API/performance/crash-risk or independent acceptance claim.

PRIMARY published2/5(1planning,2implementation); task3 READY for SAME writer ONLY: fresh full
six-group validation/all18candidate suites plus final equivalence/protection/documentation.
All37Lua now frozen at da7d40a517f82f76e94000edd940f25b826612b7f5d9238b6090ea47bc8d5290;
no source edits in task3. New evidence checkpoint3/ only; preserve all earlierpackets. Stop
on unexpectedfailure/crash and return for classification; no silent retry. Return before
independent review4. Review/PRIMARY acceptance/release separate; no install/native/Git authority.

**Historical narrow2C addon-correction stop below — preserved1W241/7UNRUN candidate evidence:**

New receipts `artifacts/lua-cleanup-l02-2026-12-03-5ao4d1t3/checkpoint2c-addon-correction/`.
Only SelfTests13596table binding and13599write were renamed to PRIMARY's example name
_originalFunctions. Allocation/mutation/hook/assertions preserved; allother36Lua byte-frozen.
Exact corrected37aggregateSHA2561b7a0c6acf17222ac55d5bbc56eebfbf555c51a845ccbc0a621e126acad11380;
candidate-lua.json raw37hashes and candidate/ snapshot; correction.diff exacttwoidentifierdelta.

All15special manualdeltas independently audited against actual lexical bindings and verified
2Aoriginal semantics:15/15PASS, no additional capture defect found. The corrected table and
its sole mutation resolve to the same collision-free local, distinct from numeric loop_;
ignored scheduler/fixture slots, palette mutation, predicate/sort hooks and Storage declaration
split have explicit resolution receipts in special-delta-binding-audit.json. This is static
scope evidence, not runtime PASS. Initial receipt-only ignored-name probe `__` also emitted
W241; that unsuccessful convention probe is retained separately, not hidden as target tests.

Correction checks45planned:37PASS/1FAIL/0incomplete/7UNRUN =37Lua5.1parsesPASS, exactfulllint
exit1 with1W241/0errors/37files:SelfTests.lua13596:15 `_originalFunctions` is mutated but never
accessed. Fullstyle NOTRUN after first candidate-checkfailure; all6runtime commands UNRUN
(dashboard full512+supplements,run,legacy_ready_scroll,setter_allocation,startup_recovery,
guide_probe). No suppressed diagnostic/configchange, no extra alias/read/mutation alteration.
static-checks/commands.json and summary.json retain exactargv/cwd/exits/loghashes; stopped
2C's original511/1failure and12PASS remain attributed to old48737d9...candidate, not current.

PRIMARY W241 classification: legitimate unused mutation; named underscore prefixes are not
ignored by frozen lint settings. Settled equivalent mechanic READY: name private table
originalFunctions; preserve original local/table write, and wrapper forwards through
originalFunctions[key](self, ...) instead of original(self, ...). Table is fresh/plain/private,
keys are distinct fixedsixstrings, entries never overwritten after storage; calledfunction,
receiver/varargs/returns/counts remain identical. No fake read, addedassertion or allocation
removal. ONLY that case in CraftArmy/SelfTests.lua writable; allother36Lua remain frozen.
New checkpoint2c-wrapper-correction/ evidence, priorpackets unchanged. Revalidate fullstatic,
audit all15specialdeltas and wrapper target equivalence, preservation/whitespace, then same
6runtimecommands in order, stop unexpectedfailure. Return beforetask3, which freshlyruns18.
Independent corrected-reference proof PASS: exactlytwoidentifier changes and exactlyone
intentional resolution delta (mutation numericloop_→allocatedtable); all other references/
literals unchanged. Stop protection/whitespace/reportUTF8 3/3PASS:206protected hashes,36frozen
Lua,6priorpackets,39mirror/configs,HEAD/index, candidate37, TASKSoutside/reportprefixes and
exact modified/untracked scope preserved. correction-binding-proof.json and stop-protection-
results.json retain evidence. Final document-tail/packet freeze in final-bookkeeping.json;
none of these passing guards clears1W241 or supplies the7UNRUN checks.

**Historical stopped2C state/classification below — preserved failed candidate evidence:**

Current2C receipts: `artifacts/lua-cleanup-l02-2026-12-03-5ao4d1t3/checkpoint2c/`.
Actual37aggregateSHA25648737d9e9eeb06f50a99d26672d4b875f2cba730a98aa193168e39d8336d9cdf;
candidate-lua.json raw37hashes; candidate/ exactsnapshot; standalone-manual-vs2B.diff.16standalone
paths changed; guide_probe.lua/run.lua unchanged. All19addon hashes remain frozen at2B.235test
bindings renamed with identical lexical resolution;10exact extraction-anchor pairs mapped;
197long lines wrapped via inspected proposals/patch with token/literal equivalence. Executable
long-string fixture chunks retain canonical code/literal values; all case/assertion/loop/stress/
spies/production selection tokens retained. Maps/proofs in binding-map.json, extraction-anchor-
map.json, source-equivalence-results.json and extraction-equivalence-results.json(14helperranges).
No private-upvalue selector rename was needed; same recursive debug selectors and function IDs.

IMPLEMENTER2C final57checks51PASS/1FAIL/0incomplete/5UNRUN =39staticPASS(37parses+exactfull
lint0warnings/0errors/37files+style37PASS), candidate18suites12PASS/1FAIL/5UNRUN. Passed suites1–12
retain exact pristine reference coverage summaries/assertion counts and ordered PASS-case lists.
Suite13 `lua5.1 tests/dashboard.lua` exits1:511passed/1failed of512, empty stderr, no crash.
Failure: `U02 five silent normal cells clear hide existing gear then exact Shift diagnostic
selection leave`; CraftArmy/SelfTests.lua:13599 attempt to index local '_' (a number value).
Suites14–18(run,legacy_ready_scroll,setter_allocation,startup_recovery,guide_probe) NOTRUN in
this batch. Dashboard standalone K6/K7 supplements also UNRUN after its early exit. Old2B
probe793/diagnostic23 PASS remains historical, not fresh execution for these five commands.
Exact argv/cwd/exits/coverage/loghashes in final-static/commands.json and candidate-suites/
commands.json; candidate-suites/summary.json records stopAt. No reference rerun/native claim.

Static failure inspection only: frozen2B SelfTests local functions table became `local _ = {}`
at13596; its following `for _, key` declares a numeric loop_ that captures `_[key] = original`
at13599. This is an addon-binding regression, not a2C extraction failure or client API issue.
Earlier2B15manualtoken-model proof allowed that textual replacement but did NOT prove this
special replacement's binding resolution; its claimed PASS cannot certify runtime equivalence.
The397proposal alpha-binding proofs remain separately attributed; no blanket ALL-PASS claim.
PRIMARY must classify/reopen tightly scoped addon correction (currently outside2Cownership)
and specify affected revalidation/resume. Never remove table mutation/hook/fixture to clear it.

Recovery: usage interruption left seven binding proposals applied; usage-reset-recovery.json
confirmed exact proposals and19frozenaddons before continuing. Refresh proposal then applied;
one application comparison caught indentation-only V01 lines, corrected before runtime checks.
18/18complete binding applications matched proposals. First wrapping proposals were refined
before application to avoid Lua5.1 newline-before-call ambiguity; original proposal packet
preserved unused.13/13applied wrap files matched safe proposals. Formatter--verify18/18 twice
PASS; first lint197expectedW631 then final0/stylePASS; all prior receipts preserved. No guessed
runtime/source fork. Independent stop-scope/whitespace/reportUTF8 preservation3/3PASS:
206protected tracked hashes,19frozenaddons, all5priorpackets and recovered2Cinputs/proposals,
39mirror files/configs, originalHEAD/index, exactsource/untracked scope, candidate37unchanged,
TASKSoutside-state and original/fullpre2Creportprefixes. stop-protection-results.json records
the exact whitespace command/exit0 and hashes. Final document-tail/packet freeze is recorded
separately in final-bookkeeping.json; this does not close the failed runtime gate.

PRIMARY classification: confirmed SelfTests13596 tableplaceholder '_' is shadowed by numeric
for-loop '_' at13597, so13599mutates the wrongbinding. This is an L02introduced regression;
previous15manualdelta proof was incomplete, not certified behavior. Narrow correction READY:
SAME writer may edit ONLY CraftArmy/SelfTests.lua to rename that table and its mutation to
a collision-free named ignored local (e.g. _originalFunctions); retain table allocation,
storedfunctions/hookbody and all assertions. No blanket underscore renames or coverage removal.
Audit all15special manualdelta entries against actual lexical bindings for similar capture;
other defect found => STOP/report before expanding fixes.18standalone/other18addonLua frozen.
NEW checkpoint2c-addon-correction/ only; preserve failed2Cpacket. Compare currentaggregate
48737d9e9eeb06f50a99d26672d4b875f2cba730a98aa193168e39d8336d9cdf, verified2A+original for audit.
After fix37parse/exactfull lint/style, lexicalproof and preservation/whitespace checks, then
rerun ONLY failed dashboard (full512+supplements) followed by remaining5commands in original
order, stopping first unexpectedfailure. Earlier12PASS remain attributed to their oldcandidate;
task3must freshly run all18 for corrected candidate. Do not rerun reference18. Return before
task3 even if2Ccomplete. Overall1/5; review/acceptance/release not started or authorized.

**Historical completed2B checkpoint below — frozen comparison/results, not current2C state:**

Continuation receipts: `artifacts/lua-cleanup-l02-2026-12-03-5ao4d1t3/checkpoint2b-continuation/`.
Current37aggregateSHA256df5ec9c01a76311c0b4c9ccaf85e85687010a4522efbc50fea8dfebb41f71545;
candidate-lua.json raw37hashes and16actual changed addonpaths vsverified2A; candidate/ snapshot;
manual-vs-verified2A.diff full manual delta. No standalone source/anchor edits. Private binding
maps and explicit manual token deltas are retained for2C; source-sensitive suite adaptation
is NOT certified or executed by2B. No source changes after current candidate capture.

IMPLEMENTER final2B25checks24PASS/1FAIL/0incomplete/unrun:19addonparsesPASS,addonlint/stylePASS,
fullstyle37PASS,probe793/793PASS,diagnostics23/23PASS; full lintFAIL is432unchanged standalone
warnings/0errors/37files, addon0warnings/errors.552remaining addon warnings removed this call;
all596addon warnings from2A are now gone. Codes remaining W211196,W21218,W2139,W4111,W4214,
W4317,W631197. Candidate18suitecoverage remains2PASS/16UNRUN,0failed/incomplete; prior reference
18PASS not repeated. No native/API/crash-risk acceptance. Exact argv/cwd/exits/loghashes in
final-checks/commands.json; inventory in remaining-inventory.json. Earlier preparatory addon
lint was113then76then6warnings; final0. Formatter--verify9/9 each of3continuation passes and
9parses each oflast2passes PASS; no settings change or standalone formatting.

New Lua-aware lexers handle bothquotes/comments/longstrings and longest operators. Fresh
proposals inspected then patched, not old partial proposals. Independent continuation source
audit PASS19/19:397new alpha-renamed bindings preserve reference resolution, memberkeys and
implicit receivers; exact remaining token delta is15enumerated manual changes; literal-byte
chains vsverified2A preserved (explicit equivalent probe/hook keys recorded). complete-binding-
map.json, explicit-manual-token-delta.json, source-preservation-results.json retain proof and
limits. Factoryself now collectorState/commandController/uiState/detailsController; colon
receivers unchanged. Write-only placeholders retain evaluation/positions; two explicit local
placeholder scopes avoid capturing loop_. Existing sort hook/restore uses test-onlyrawset;
optional math predicate rawget has same check. Long native fixture string splits retain bytes;
comments/layout changed only for other W631s. Full fixtures/assertions/matrices/workloads stay.

Continuation helper development receipts retain failed prepare.py (placeholder binding
collision detected safely) and proposal-v2 timeout120s (proposal-only, no sourcewrites).
Unique ignored parameter names plus explicit scope resolved the collision; fast equivalent
lexer resumed only missing3proposals with allproofsPASS. Source application comparison found
two misplaced env-placeholder hunks; corrected before formatting/runtime tests and full
SelfTests exact-equality to inspectedproposal confirmed before later manualchanges. No new
unexplained behavior or unapproved choice; stopped7file corrected literal audit PASS.

Independent final protection/whitespace/reportUTF8 guards3/3PASS:206protectedtracked files,
18standalone hashes, all4priorpackets,39mirror files/configs, originalHEAD/index, candidate37,
exact modified/untracked scope, original/fullpre-continuation reportprefixes and TASKSoutside
state preserved. Corrected sourceaudit19PASS separately; oldfailed/unrun guards unchanged.
protection-results.json and scoped-whitespace stdout/stderr retain command/result/hashes.
Final document-tail bookkeeping is recorded separately after this status update.

PRIMARY reported1/5(1planning)/2Bcomplete;2C is now READY for SAME writer to fix432standalone
warnings and strictly equivalent extraction/private-binding anchors, using saved397bindingmap/
15manualdelta plus earlier frozen map.2C source ownership is18standaloneLua only;19addonLua
frozen at aggregate above. Keep all assertions/cases/stress sizes/private production checks.
Run required2C parsing/lint/style and all18candidate suites serially; announce long suites,
stop on any unexplained behavior/crash/design fork, never guessed runtime/coverage fixes.
Return after2C before task3final six-group validation. No reference-batch repetition.

**Historical stopped2B subset state below (superseded by current continuation above):**
3testing/documentation pending2;4review pending3;5acceptance pending4. No active writer/check
job, no children. Two preserved helper failures stop remaining2B: factory-binding proposal
assertion on a Dashboard public-self member token (no source proposals applied); independent
literal-preservation guard mismatch in CraftArmy_GuideProbe/Core.lua (causeUNKNOWN, no retry
or presumed byte-equivalence). No architecture/runtime fix chosen. Return before2C.

Seven actual addon paths changed vs2A: CraftArmy/Core.lua, CraftArmy/Data.lua,
CraftArmy_Diagnostics/Commands.lua, CraftArmy_Diagnostics/Probes.lua,
CraftArmy_GuideProbe/Commands.lua, CraftArmy_GuideProbe/Core.lua,
CraftArmy_GuideProbe/SelfTests.lua. Corethree scoped alpha-renames; long literal splits;
GuideProbe27ignored first callback args preserve positions, ignored local second returns,
zero dead-initializer evaluation retained in placeholder, same coroutine.resume hook/restore
via test-onlyrawset, unchanged shape matrices/loops/assertions. Complete intended map and
manual delta retained; GuideCoreliteral preservation is NOT certified after guard failure.
Capture.lua's attempted whitespace-only wrap was reverted by formatter to exact2Abytes;
it remains unchanged with inheritedW631. No factory self renames or standalone edits.

Validation21checks:19PASS/2FAIL,0incomplete/unrun =8formatter--verifyPASS+8parsePASS+changed-
inputlintFAIL(1W631 in unchangedCapture)+full lintFAIL+fullstylePASS+probePASS+diagnosticsPASS.
Seven actually changed files have0lintwarnings/errors. Full lint984warnings/0errors/37files:
552addon+432unchangedstandalone;44warnings removed, remaining552addon unfinished2B. Codes
W1222,W1432,W211276,W212243,W21324,W2313,W2412,W3113,W4117,W42119,W4231,W431128,W4322,W631272.
Exact full style37/37PASS. `lua5.1 tests/guide_probe.lua`793/793PASS; `lua5.1 tests/run.lua`
23/23PASS. Candidate18command coverage now2PASS/16UNRUN,0failed/incomplete; full batch NOTRUN,
Core/dashboard changed behavior not certified by those two suites. Reference18not repeated.

Separate proposal-helper0/1PASS,1FAIL; separate preservation/document3checks0PASS/1FAIL/
2UNRUN. Guard confirmed206protected hashes,18frozenstandalone,3priorpackets,39mirrorfiles,
37candidate identities and actual7owned changed paths before its raw-literal-chain mismatch.
Five preceding per-file raw literal audits passed; GuideCoreFAILED, GuideSelfTests auditUNRUN.
Final TASKS/report-prefix/HEAD/index/scope tail, scopedwhitespace/reportUTF8 checks did NOT
execute; overall final preservation INCOMPLETE, not PASS. Preflight had verified all frozen
identities/HEAD/index/TASKSoutside/reportprefix before source edits; do not extend its scope.

Receipts `artifacts/lua-cleanup-l02-2026-12-03-5ao4d1t3/checkpoint2b/`: exactcommands/cwd/
exits/loghashes in commands.json; current full warning inventory remaining-inventory.json;
intended map manual-review-map.json; manual-before-formatter/ and candidate/ snapshots;
manual.delta.diff and stopped-final.delta.diff (actual7path finaldelta vsverified2A).
stop-candidate.json raw37hashes+actual7paths+allstop/checkcoverage/resume details, SHA256
b4b76a169eabc22b5f4ff40b1b226726f000b742876b69789be601e923fbebc9;
current37aggregateSHA256dabf11db1d7f6f95f96928f6ee13721f57b8e5a37bead32d0a80580abd970349
(sortedpath+NUL+rawSHA256+LF). candidate-lua.json's changedFrom2A list records8pre-formatter
inputs, NOT finalactualpathcount; stop-candidate.json supersedes that list without rewriting.
Proposal stderrSHA2565fc9e0478fc6be552caef33a2f482ae7b37ffc40afb6c63d27ac47925f651266;
protection stderrSHA2564d40c9ca2715ca147bad1892cbecbb657aa2e639edf1fd4bc155487ecf2fa82a.
Allpacketfiles frozen in checkpoint-log-hashes.json after result bookkeeping. Prior receipts/
configs/TOCs/Python/history/native evidence unmodified/unrebased; no source changes after
candidate capture, deniedpathretry/native/install/Git/dependency operation or children.

PRIMARY classified both helper failures by reading their source, tracebacks and actualdelta.
Literal audit uses only double-quote regex and is desynchronized by Core.quote's single-
quoted strings containing double quotes (e.g. return '"'); its extracted final literals
include Lua source, not string values. Actual GuideCoredelta only splits the reason-token
literal at an ASCII space: old orders_truncated + space + fixture_failure bytes retained.
No runtime defect found in that diff; preservation helper needs a Lua-token-aware literal
audit supporting both quote forms/comments/long strings, not a waived comparison. Preserve
failed helper and receipt unchanged. New helper/evidence only NEW checkpoint2b-continuation/.
Proposal lexer treats concatenation '..' as TWO '.' tokens: at Dashboard char147208 the
preceding tokens are '(', '"Selected: "', '.', '.', 'self', '.', 'selected'. This is factory
self after concatenation, NOT a .self public member. Correct operator tokenization in a NEW
proposal helper, retaining member-key and explicit/implicit receiver protections. Reinspect
all proposed bindings before patch application; preserve old partial proposals unused.
Exact next: SAME writer remaining2B only (Collectors,Commands,Dashboard,Details,KnowledgeCheck,
SelfTests,Storage,ViewModel,GuideProbe/Capture), under settled mechanics. Revalidate current
aggregate dabf11db1d7f6f95f96928f6ee13721f57b8e5a37bead32d0a80580abd970349;18standalone files
still frozen. Complete addon lint/style/parse + probe/diagnostics and corrected protection/
whitespace checks; return before2C. No unapproved runtime/coverage fork or review/acceptance.

**Historical2A/first-correction receipts and PRIMARY classifications (preserved):**

IMPLEMENTER executed18default reference commands serially in pristine before/:18PASS,
0FAIL/incomplete/unrun, including793/793probe,23/23diagnostics,512dashboard cases plus744/565
supplement checks. No baseline crash; deferred intermittent SIGSEGV/rootUNKNOWN not resolved.
Pure StyLua2.6.0 `--verify --config-path .stylua.toml <path>` once per exact37:37PASS/37changed;
`luac5.1 -p <path>`37/37PASS. Exact full lint exit1:1085warnings/0errors/37files; codes
W1224,W1432,W211277,W212270,W21324,W2314,W2412,W3114,W4117,W42119,W4232,W431129,W4323,W631338.
Exact full style exit1:20/37diff paths,17without diffs,0stderr/parser errors reported after
first verified pass. No formatting retry/config change/manual lint/binding/literal/anchor
edit. All37candidate bytes equal archived verified outputs. Candidate functional18suites
allUNRUN; no native evidence. A's94checks:92PASS/2FAIL,0incomplete/unrun (18reference+37AST+
37parse+lint+style); supplemental protection FAIL separately, scoped whitespace UNRUN.

Receipts: `artifacts/lua-cleanup-l02-2026-12-03-5ao4d1t3/checkpoint2a/` and appended Results
in docs/references/lua-cleanup-l02.md. `reference-results.json` records exact18argv/cwd/exits/
coverage/loghashes; `format-commands.json` records all formatter/parse/lint/style commands;
format-inputs/ and verified-format/ plus pure-format.diff preserve exact comparisons.
`remaining-inventory.json` has complete per-path/code/style totals (ANSI-aware parsing of
saved output; initial format-summary.json's null aggregate retained, no rerun).
`candidate-lua.json` raw37hashes+aggregateSHA256
ffbbd3470ca46b6c5f12b4536a7d8fdc5f842637a997e0b750f7a3c3bacd6830
(sorted UTF8path+NUL+rawSHA256+LF); manual delta NONE. `checkpoint-log-hashes.json` SHA256
a5bd0e65db9c72aeba90b28fb579fd60e3515579329c9edb75573c11ef2efebd freezes all current receipt
files, including separate stdout/stderr and helper source.

Preflight verified baselineHEAD/index,206protected tracked files,37source/mirror hashes,
TASKS outside state and original report. Supplemental final helper confirmed206protected
files and37original mirror/input/current-vs-verified Lua identities, then failed its line28
exact37-file directory assertion: before/ also contains .luacheckrc/.stylua.toml config
copies. No Lua/hash mismatch reported. Its later TASKS/report-prefix/UTF8/HEAD/index/scope/
whitespace checks did NOT execute; full final protection INCOMPLETE, not PASS. Actual failure
retained in protection-receipt.stderr SHA256
d3c5238d868b3e7386e3ed15bbc29268f681aa5c45ac941b15c377ee0e7a7f33; no correction/retry.
Only formatter37Lua, this state body, appended Results and new ignored checkpoint2a receipts
were written. No old evidence/config/TOC/history/HEAD/index mutation intentionally performed;
historical frozen checkers remain unrebased/unrun. Optional tool-managed inspection-output
read outside project was denied external_directory and not retried; project sources/mirror
remained readable. Prior independent/path denials retain attribution, no bypass.

PRIMARY classification2026-12-03: inspected saved full-stylua-check.stdout and helper source.
Remaining style changes are table/list/call layout, wrapping and table trailing commas after
first pass; no formatter parser/AST failure shown. Authorize ONE additional pure-format pass
with --verify on only the20 inventoried paths, archive new inputs/outputs/diff under NEW
checkpoint2a-correction/; original checkpoint2a/ remains frozen. Then37parses and exact full
lint/style commands. If style still fails STOP again, no third pass or manual lint edits.
Helper line28 wrongly compares39mirror files to37Lua paths. Correct in a NEW helper only:
require exact manifest Lua paths PLUS .luacheckrc/.stylua.toml, verify both copied config
hashes against frozen manifest configs and current originals. Preserve old helper/traceback.
Complete missing protection and whitespace checks using new candidate/verified-pass hashes;
retain original preflight/freeze identities and all206protected checks, HEAD/index and scope.
PRIMARY revalidated37candidate hashes, manifest, HEAD, TASKS outside-state and39mirror paths
before this amendment. No candidate regression rerun or repeated18suite reference batch.
Exact next: SAME writer2A correction ONLY; return after new receipts even on success.2B/2C
remain unstarted until next primary checkpoint. Overall1/5; original94checks92PASS/2FAIL and
failed helper retained; correction results a separate denominator. No review/acceptance.

**Correction actual result — IMPLEMENTER2026-12-03, STOPPED:** exactly one additional
`stylua --verify --config-path .stylua.toml <path>` on the20inventoried paths:20/20PASS,
20changed; other17Lua unchanged from first-pass snapshots. Per-file `luac5.1 -p <path>`
37/37PASS. Exact full lint exit1:1028warnings/0errors/37files; codes W1224,W1432,W211277,
W212270,W21324,W2314,W2412,W3114,W4117,W42119,W4232,W431129,W4323,W631281. Exact full style
exit1:8/37diff paths,29without diffs; no stderr/parser errors reported. Continuing diff
paths: CraftArmy_Diagnostics/SelfTests.lua; CraftArmy/KnowledgeCheck.lua; tests/gathering_activation.lua;
tests/profession_expansion.lua; CraftArmy/Storage.lua; tests/refresh_continuity.lua;
CraftArmy/Dashboard.lua; CraftArmy/SelfTests.lua. STOP gate obeyed; no third pass or manualfix.
Correction59core checks57PASS/2FAIL,0incomplete/unrun; three subsequent protection/whitespace/
UTF8checks allUNRUN. Original18referencePASS not repeated; candidate18functional allUNRUN.

New receipt root: `artifacts/lua-cleanup-l02-2026-12-03-5ao4d1t3/checkpoint2a-correction/`.
commands.json/check-results.json preserve exact argv/cwd/exits/stdout/stderr hashes; new
format-inputs/verified-format mirrors all37 and91745-byte pure-format.diff preserve the
20path correction. Raw37candidate hashes in candidate-lua.json, aggregateSHA256
4f878b43bc853c681a83abe076f7f4c09dbcb35db5103328d21a62e1b456c55c
(same sortedpath+NUL+rawSHA256+LF encoding). Manual semantic/binding/anchor delta NONE;
AST-only formatting does not certify text-sensitive extraction;2Cretains that work.
remaining-inventory.json has exact per-path/code/style inventories; summary.json records
actual counts/stop/unrun. checkpoint-log-hashes.json SHA256
5eae77d086b2268fdf4b7ffe339a4680fa35f8ad9870e79eb22c6cf09824b498.

New preflight PASS before formatting:206protected paths; originalHEAD/index; immutable
manifest/37beforeLua; exact39mirror files and both copiedconfig hashes vs frozen/current
originals; full originalcheckpoint2a packet hashes; original/PRIMARY-appended report prefixes;
TASKS normalized outside-state. Final preservation/helper completion and scoped whitespace/
UTF8checks were NOT executed after continuingstyleFAIL. No corrected final helper written;
it remains pending behind stop. Originalpacket/mirror/configs were never written by this
correction. No forbidden externalinspection/pathdenial retry, runtime tests, native/Git/
install/dependency operation. No source changes after corrected candidate capture.
PRIMARY second classification: read full saved59-style.stdout; all8paths show continued
nested-call/table wrapping, not an AST/parser failure. Settled bounded stabilization:
SAME writer may run at most THREE further --verify passes, each ONLY currently failing
style paths. After EACH pass archive inputs/outputs/diff and exact full style result in
NEW checkpoint2a-stabilization/pass-N/; preserve all prior packets. Continue only when style
diff hunk count strictly decreases, no path/hash cycle and all AST verifications PASS;
otherwise STOP. Stop at first stylePASS or maximum3passes; no manual lint edits here.
Then37parses, full lint inventory and final corrected protection/whitespace/UTF8 checks.
Protection is independent of remaining lint/style findings: complete it even if bounded
stabilization exhausts without stylePASS, unless source/AST/parse/protection mismatch blocks
safety. New helper must retain exact39mirror/config checks and all original guards above.
Final checks/results have a separate announced denominator, not relabeling old failures.
Exact resume: SAME writer stabilization/protection ONLY, return before2B even on success.
Overall1/5; reference18PASS not repeated, candidate18functionalUNRUN; no review/acceptance.

**Stabilization actual result — IMPLEMENTER2026-12-03:** one further pure verified pass on
exact8currently failing paths; all8ASTPASS, remaining29Lua unchanged by this pass. Style
exit0/empty stdout-stderr;14hunks/8diffpaths became0; no path/hashcycle. Stopped at firstPASS,
passes2/3not needed/executed.37/37Lua5.1parses PASS. Exact full lint exit1:1028warnings/0errors/
37files; code totals unchanged from correction (W631281; other code counts above).
New receipt root `artifacts/lua-cleanup-l02-2026-12-03-5ao4d1t3/checkpoint2a-stabilization/`:
pass-1/inputs and verified-outputs archive37inputs/outputs;13152-byte pure-format.diff; all
per-path AST verification/hash/hunk/cycle evidence in pass-1/results.json; exactcommands/
argv/cwd/exits/fullstdout-stderr hashes in commands.json. final-verified/ equals current37Lua.
candidate-lua.json raw37hashes aggregateSHA256
90dfe12f09468b79c0d362f0180c01906df970702832747421b22274dae72ade
(same sortedpath+NUL+rawSHA256+LF). Manual semantic/binding/anchor delta NONE;2Csource-sensitive
anchor adaptation/full fixtures remain unrun, not certified by AST equivalence alone.

Corrected independent protection helper PASS:206protectedtracked files; exact39mirror files
(37Lua+two frozen config copies) and both copied/currentconfig hashes; all old2A/correction
packets; original37preimages; new candidate/current/verified equality; TASKSoutside-state and
original/fullpre-dispatch reportprefix hashes; originalHEAD/index; exactscope/noextraGitvisible
files. Scoped `git diff --check -- CraftArmy CraftArmy_Diagnostics CraftArmy_GuideProbe tests TASKS.md docs/references/lua-cleanup-l02.md`
exit0 and explicit reportUTF8/EOF/whitespace PASS. Threechecks3/3PASS, no guard dropped;
oldhistorical bytecheckers remain unrebased/unrun, no native/API acceptance inferred.
protection-results.json SHA256a89d86ad6991b52446aa5dd903a9bccd32beacfa7d60d40ea032971be3ab8811;
delivery.json SHA256f7a4128a7488efd7956547193b6a4f64520998b610324ba001bf52b249c78b55
records finalcounts/commandidentities/remainingwork. remaining-inventory.json gives current
1028warnings and zero stylediffs. summary.json retains earlier stage's threeUNRUN, superseded
by actual protection-results/delivery receipts, not edited evidence. Final receiptbookkeeping
logs and packet-wide newfile hashes are final-bookkeeping.json/checkpoint-log-hashes.json.
Only pureformatter-ownedLua, this statebody, appendedResults and newstabilization receipts
were written; no source changes after candidatecapture, no deniedpathretry/child/native/
install/dependency/Git mutation. No remaining2A blocker; normal checkpointreturn before2B.
PRIMARY freeze: immutable baseline manifestSHA2565726f16af82b253ed4ec22aa1ae4479af606e3b508272a80757b5de7f909978b;
TASKS normalized outside L02state d868b62dd1401224b18bce068ee428286bc08446629cec3d3718e2169e8f5ee8;
entire initial append-only report50bf38bfd3169c8be80eb856532a64de27afb7fa9428d083b6d018da3b152f20.
Those frozen identities are preserved comparison targets, not claims of final post-edit
checks that were unrun. No prior denied snapshot/source operation may be retried by this task.
<!-- L02_STATE_END -->

## Pre-tidy-up Git checkpoint — 2026-12-03

**CURRENT HANDOFF: pause addon/guide work; tidy-up scope awaits user direction.** This gate
supersedes older ACTIVE/next/approval labels below. User requests committing/pushing current
changes while remembering verification state, then tidying before continuing. No implementation,
native testing, autoformat, history relocation or instruction/README edit is authorized here.

**One-time Git authority:** stage the24explicit current source/docs/tooling paths below,
create one checkpoint commit on local `main`, push normally/fast-forward to `origin/main`
at `github.com/Arbixal/craftarmy`. Prior local HEAD/live remote both
387d2d1d062fca55685c8269d5527143dde271d1. No active hooks or workflow files found; no force,
tag, release, package, install, deploy, secret/runtime/capture/artifact publication or extra
source cleanup. Preserve the already-approved L01 AGENTS addition as-is; do not edit it.

Exact24-path publication manifest (all existing pending changes, no ignored outputs):
```
.luacheckrc
.luarc.json
.stylua.toml
AGENTS.md
CraftArmy/CraftArmy.toc
CraftArmy_Diagnostics/CraftArmy_Diagnostics.toc
CraftArmy_GuideProbe/Capture.lua
CraftArmy_GuideProbe/Commands.lua
CraftArmy_GuideProbe/Core.lua
CraftArmy_GuideProbe/CraftArmy_GuideProbe.toc
CraftArmy_GuideProbe/SelfTests.lua
PLAN.md
TASKS.md
docs/compatibility/interface-120107.md
docs/guides/g01-feasibility.md
docs/guides/g02-route-validation.md
docs/guides/g03-catalogue-evidence.md
docs/guides/guide-probe-validation.md
docs/guides/inscription-proposal.md
docs/references/lua-tooling.md
tests/guide_probe.lua
tests/interface_metadata.py
tools/check_dashboard.py
tools/check_guide_probe.py
```

### Verification recovery point — preserve these distinctions

- **GP01-C1/probe0.1.2-dev:** locally accepted after independent STATIC re-review closed the
  controller timing finding. Last exact-scope PRIMARY6/6 includes793/793pure fixtures. It adds
  manual29candidate/eight-page catalogue capture; not an exhaustive first-craft catalogue.
- **IF01:** all3TOCs120107 for user-reported12.1.7.71240; local acceptance5/5/PRIMARY6/6,
  independent STATIC PASS,98metadata cases/793probe/23diagnostic fixtures and19Lua parses.
  Those are earlier exact-scope results, NOT a fresh claim that the enlarged current tree or
  future Git baseline passes every frozen check. No runtime Lua was changed by IF01/L01.
- **L01:** configuration/instruction scope locally accepted, independent STATIC PASS and
  separate PRIMARY config/smoke/protection checks PASS. This is NOT clean-source acceptance.
  LuaLS remains absent/live diagnostics NOT RUN. New lint/format commands remain required.
- **Native scope:** prior focused probe evidence was on12.1.5.70961; cached orders succeeded
  with0.1.1-dev. No supplied native0.1.2-dev catalogue result or12.1.7compatibility acceptance.
  Manual update/installation and focused native scope remain separately gated; do not repeat
  accepted context/recipe/inventory/control tests by default. Bank/Warband/ordering/rewards/
  full catalogue/action/Auctionator feasibility limits remain open in the linked reports.
- Practical Budget stop follows useful trainer unlocks/available recipe bands, not mandatory
  price optimization. User confirms treatises reach cap; do not re-prove through crafting.
  Production guide remains unbuilt. Dashboard performance sufficient for now; standalone
  Lua-process SIGSEGV investigation remains DEFERRED/rootUNKNOWN. Old timing-stopped native
  suite stays INCOMPLETE, not a prerequisite to unrelated work. Independent executable checks
  remain NOT RUN following prior denials; no retry or reattribution through another role.

### Fresh checkpoint checks — PRIMARY, not a clean release

Inspected configs/scripts before execution. Five concrete command checks executed:
**1PASS/4FAIL,0incomplete/unrun** (existing findings/verification infrastructure, not waived).

- `luacheck --config .luacheckrc CraftArmy CraftArmy_Diagnostics CraftArmy_GuideProbe tests`
  —exit1,2351warnings/0errors/37files; matches recorded L01 inherited-warning totals.
- `stylua --check --config-path .stylua.toml CraftArmy CraftArmy_Diagnostics CraftArmy_GuideProbe tests`
  —exit1,37/37nonconforming maintained paths; matches L01 style baseline. Check-only, no rewrite.
- `python3 -B tools/check_diagnostics.py` —exit0, structural PASS, not live-client evidence.
- `python3 -B tools/check_dashboard.py` —exit1,164broken-link findings ALL in ignored L01
  writer-b/writer-c snapshot copies, no live-document finding reported. Future tidy-up may
  scope proper publication-document discovery; do not alter/delete immutable snapshots.
- `python3 -B tools/check_guide_probe.py` —exit1,4findings: C1-only TASKS boundary, original
  TASKS contract, untracked scope and protected-file identity no longer match after separately
  approved L01. The impending commit additionally changes HEAD/index/tracked/untracked state.
  **Do not silently overwrite historical baselines/hashes to obtain PASS.** Before future
  source work, prepare an explicitly approved baseline/checker transition preserving old
  contracts/native packets/evidence and distinguishing historical from current identities.

Supplemental read-only fingerprint PASS: all19runtime Lua aggregate remains
b85670ef2842f138bfc762397e4fa71f7cc7d8053e6af03a4bcaac2a38c7e068, identical to IF01 accepted
runtime. Both check-only tools left all24publication candidates unchanged. No addon Lua suite,
new native test or deferred runtime investigation repeated for this publication checkpoint.

Local ignored receipts: `artifacts/git-checkpoint-2026-12-03-zhvjfp0c/` — preflight24path hashes,
exact lint/style output/hash/exit, structural outputs and runtime hash. These logs are NOT
included in Git; published summary above is the durable verification handoff. Publication
result/commit/remote/status receipt will be written there after actual operations. This
document records checkpoint intent, not an invented successful push. On interrupted recovery,
inspect actual HEAD/remote and receipt before any retry; never replay consumed Git authority.

**Exact next action:** stage/check the explicit24paths, commit once with verification caveats
in its message, normal push and verify remote/tree. After successful push: STOP and await
user-selected tidy-up scope before further guide/native/source work. No cleanup is started
merely because lint/style or frozen-baseline checks fail.

<a id="current-status--2026-11-22"></a>
## Current status — 2026-11-29

- **L01 Lua tooling — LOCALLY ACCEPTED2026-12-03;4/4 tasks complete.** Six-file
  configuration/instruction scope is complete; existing lint/style cleanliness remains
  FAIL. No further source cleanup/addon task authorized; GP01/B1 receipts stay attributed below.
- **Current executable task: GP01 development-only Guide Probe.** User approves implementation/
  local tests and requires investigative code outside production/release packages. The active
  GP01 contract below supersedes older no-source/pending labels for this exact nine-file task
  only. No install/native use/gameplay/Auctionator/Git/release approval. G01 report stays frozen.
- **Current direction2026-11-29:** user considers dashboard performance improved sufficiently
  for now; revisit if it becomes a problem again. Move to the first complete Inscription
  guide, with approach and UI approval **before implementation**. No new performance/native
  startup checks or standalone Lua-crash investigation are requested.
- **Planning-only file scope approved2026-11-29:** update PLAN/TASKS and create
  [Inscription approach/UI proposal](docs/guides/inscription-proposal.md). No source/test,
  README/AGENTS, archive/history relocation, implementation or Git publication permission.
  Revised design is now approved below; no writer/check job or executable guide queue.
- **Guide revision direction2026-11-29:** dashboard-selected character/profession, current-
  character-only guide command, no guide character selector or Knowledge tab. Investigate
  manual Craft buttons, useful crafting orders and future expansion packaging; first-craft
  Knowledge belongs in routes. Weekly dashboard columns remain future work. Revised default/
  extra-route/pack choices are now design-approved below; no implementation/gameplay authority.
- **Guide design APPROVED2026-11-29:** user says “Yes, that looks better.” following the
  revised proposal and request to prepare G01. Confirms Route/Shopping, dashboard-selected
  scope/current-character command, separate First-craft Knowledge route, conditional Craft1/
  native order handoff and shared engine/per-expansion packs. Only G01 contract preparation
  is authorized now; its research execution and all source/native/Git operations remain gated.
- **Git checkpoint COMPLETE:** local receipt `artifacts/git-checkpoint-2026-11-28/04-verification.json`
  verifies `387d2d1d062fca55685c8269d5527143dde271d1` pushed to `origin/main`, with a clean
  tree at that checkpoint. Historical one-time scope below is consumed, not future authority.
  Current changes are planning-only; no new staging/commit/push/install/release/deploy approval.

- **Current build: `0.2.0-mvp+u22.1`, locally accepted2026-11-28 WITH OPEN runtime-risk caveat.**
  One-shot guarded saved-view rebuild after safely migrated startup capability failure
  restores qualified legacy dot/estimates/hovers in local tests; native stays disabled.
  SAME independent FULL STATIC re-review PASS/F1closed; separate PRIMARY full20PASS20/20,
  source inverse/exact marker adaptation/1128protected paths/HEAD/index PASS. No source/test
  change after review; no active writer/check job or executable queue. Nothing installed.
- **OPEN validation risk:** standalone display-cache Lua process intermittently SIGSEGVs
  on both corrected and accepted-u21Dashboard controls; rootUNKNOWN. Successful writer and
  PRIMARY full20series do not erase crashes or prove reliability. Full evidence/limits below.
- **User decision2026-11-28 — crash investigation DEFERRED:** “I do not think it is worth
  pursuing now. Instead, commit and push these changes.” Retain the unresolved risk and all
  failure evidence; no further runtime triage/debugger/dependency work or retest requested.
- **One-time Git checkpoint scope2026-11-28:** user authorizes staging/committing the current
  accumulated accepted project source/tests/docs/agent instructions and pushing local
  `main` to public `Arbixal/craftarmy` `origin/main`, normal fast-forward only. This also
  publishes existing local commit `06ee43ed23922f52373992c2bee7413f62fb7a4b`; live origin/main
  preflight is `cfb72b54b0903f9cb43a4c9be9ccd1d088d03fc2`.72explicit nonsecret candidate paths;
  no artifacts/runtime/private/local OpenCode config, force/tags/release/install/deploy.
  No workflows or active hooks found. Exact operation/commit/push verification receipts
  live locally under `artifacts/git-checkpoint-2026-11-28/`. This is single-use authority,
  not an executable future queue: consult those receipts/current HEAD/live remote on recovery
  before any mutation; do not replay a historical approval. Addon work remains complete.
  Indexed whitespace check additionally reports20historical decision/session/task archive
  files with an extra blank line at EOF. These are preserved accepted snapshots, not new
  source defects. PRIMARY retains their exact bytes and records this as a nonblocking
  publication-format warning, NOT a staged-whitespace PASS; no archive rewrite authorized.
- **U22 focused user-native acceptance2026-11-28:** regular startup initially lacks the player
  dot and Concentration estimation, then updates to include both without manual Refresh.
  Automatic recovery is confirmed; immediate first-paint display/recovery timing, tooltips,
  actual native/legacy path, estimate accuracy and overall performance are not inferred.
  No repeat startup check, screenshot/dump or new source work requested.
- **Historical user feedback2026-11-27:** “That is looking better.” Focused improvement only,
  not overall scrolling smoothness acceptance. Player dot and Concentration calculations
  still missing until Refresh, as reported; startup issue remains open. User requests
  reporting changes before further addon work. Reporting is now complete, and user says
  **“Let's move on to the startup dot/concentration issue.”** U22 is now locally addressed
  and automatic dot/estimate recovery user-confirmed above. No guessed API patch/native re-enable/new
  capture, install or further fix is authorized by local acceptance.
- **Reporting maintenance complete2026-11-27, user-approved project-only scope:** additive
  rules in `AGENTS.md` and `.opencode/agents/implementer.md` require numbered/category-labelled
  task totals, bounded checkpoints with main-conversation updates, same-writer resumption,
  check counts and honest blockers/denominator changes. PRIMARY scope/inverse/frontmatter/
  protection checks, `python3 tools/check_dashboard.py` and scoped whitespace PASS. Scope
  check caught incidental existing-list indentation, restored before passing. No addon,
  README, configuration/permissions or global-skill changes; no child-runtime trial or
  addon-suite rerun. Existing U21 evidence stays immutable; later instruction maintenance
  does not change accepted addon bytes. No active job; await user direction.
- **U20 research accepted2026-11-27:** independent FULL STATIC PASS with nonblocking L1
  caveat; separate PRIMARY raw-data/identity checks PASS. Source/tests unchanged. Next
  proposed source scope: avoid allocating setter tuples before exact-hit comparison on
  ready legacy/fallback painting; preserve fresh ledgers/guards/visual/native behavior.
  User approved allocation-only implementation with “Yes”; U21 now locally accepted below.
  U20's historical next-source approval labels are superseded by U21, not a second queue.
- **U19 follow-up received2026-11-27:** user reports “Normal use scrolling renders quickly.
  Repeated scrolling is still laggy.” Normal-use responsiveness is confirmed at that focused
  scope; overall/repeated-scroll smoothness remains **NOT accepted**. U21 local allocation
  results do not establish client improvement; no repeated ordinary-use check requested. No measured FPS,
  latency, active native/legacy path or precise repetition pattern was supplied. U19 does
  not fix the separate first-load fallback/tooltip/estimate/dot issue or re-enable native.
- **U17b feedback received 2026-11-23:** user confirms u17b.1 loads correctly and shows
  existing data after closing/loading again, but scrolling still has a performance hit.
  Overall scrolling smoothness is **NOT accepted**. U18 investigated remaining
  scrolling cost and first-load fallback/recovery (tooltips, estimates and dot); screenshot
  evidence and next performance proposal are [recorded](docs/dashboard/native-feedback-2026-11-23.md).
  U17b/U18/U19 are completed local deliveries, not permission to resume a source writer.
  No marker interview, diagnostic dump or repeat accepted checks requested.
- **Performance policy:** prefer source-invalidated, precomputed/read-mostly display over
  perfect passive freshness. Saved-data integrity, destructive-action checks and honest
  unknown/observed/estimated semantics remain strict. Predictions never drive saved values,
  sorting or attention. Future scope may change old display-validation constraints explicitly.
- Existing crafting dashboard sign-off and focused profession-expansion feedback stand.
  P01/P02/P03 implementation is complete; gathering values and all four P03 refinements are
  user-confirmed. Broader unreported native acceptance is not inferred.
- **R04 refresh continuity is user-confirmed fixed.** Historical R02/R03 native failures
  remain recorded, not current fix queues. P04 Cooking warning/filter is user-confirmed.
  Fishing permanent-enchant applicability remains pending, not N/A.
- Guides are unbuilt; Inscription approach/UI planning is now the priority. Details remains
  Inscription-only; no guide implementation is authorized.

## Active planning queue — Inscription approach and UI

**Status: revised design APPROVED; G01 preparation authorized; IMPLEMENTATION BLOCKED.**
Primary owns the four-part revision queue; no delegation or source change is included.
The initial planning pass completed4/4 with PRIMARY documentation checks4/4; its three-tab/
character-picker design was not approved and is superseded by the user's revision direction.
This is a new four-part planning revision, not additional implementation completion.

1. **Planning — review/request mapping: COMPLETE.** Preserve dashboard selection as the
   launch scope; command stays current-character-only; Knowledge moves into routes; weekly
   columns and previous/upcoming expansion content are future scope, not immediate delivery.
2. **Planning — craft/order/pack feasibility research: COMPLETE at static level only.**
   Public Blizzard UI mirror pinned to `ab5cb850a3f65e742959e379c4689353a2f4549f`, labelled
   12.1.5(70961). Craft APIs/native click path and order recipe/reagent/quality/paged results
   support further investigation, not hardware/taint/client/credit proof. Recommend common
   engine + load-on-demand expansion packs. Evidence/limits are in the revised proposal.
3. **Documentation — revised proposal/requirements/gate: COMPLETE.** Same approved
   three-file manifest: PLAN.md, TASKS.md, docs/guides/inscription-proposal.md. No new files,
   history moves, source/test/README/AGENTS edits, live actions or Git operations.
4. **Review — consistency/checks/presentation: COMPLETE.** PRIMARY reviewed requested scope,
   command-vs-dashboard GUID separation, two-tab/first-craft route design, manual-action safety,
   conditional order savings/no retained customer output and expansion isolation. PRIMARY
   documentation checks PASS4/4: this consistency review, structural/link check(164Markdown/
   868links/eight diagnostic hashes unchanged), scoped whitespace and exact three-file scope/
   unchanged HEAD/index. No independent verifier or Lua/client tests; craft/order/loading
   runtime feasibility is UNVERIFIED, not a passing documentation test. Source discovery's
   initial404 was resolved to the actual pinned path; no source-read failure is hidden.

**Revision outcome:** planning revision4/4 complete; user subsequently approves design.
No initial/revision review is being counted as G01 execution or native feasibility.

**Current preparation queue — four pieces:**
1. **Planning — confirm approval/evidence gaps: COMPLETE.** Revised design accepted; static
   findings do not prove live crafting, order credit, inventory scope or route catalogue.
2. **Planning — bound G01 outputs/gates: COMPLETE as draft.** Primary-owned public/repository
   research/report, two research checkpoints, independent review and primary acceptance;
   no native harness or gameplay action in this first pass.
3. **Documentation — approval/contract: COMPLETE.** Same three planning files only:
   PLAN.md, TASKS.md, docs/guides/inscription-proposal.md. G01's future report is not created.
4. **Review — checks/presentation: COMPLETE.** PRIMARY consistency/permission review plus
   structure/links, whitespace and exact-change checks PASS4/4:164Markdown/870local links,
   eight diagnostic hashes unchanged; only the existing three planning files differ,
   HEAD/index unchanged, future report absent. No failed/incomplete documentation check;
   Lua/client/source-action checks UNRUN for this preparation, no independent review claimed.

**Run state: STOPPED; G01 preparation4/4 complete; execution UNAPPROVED; no active writer/job.**
**Resume:** await approval to execute the bounded G01 research/report contract below.
Do not execute research checkpoints, create the report, write/load addon code or perform
gameplay actions from design/preparation approval. Git remains unapproved. On research
approval, follow G01's own piece1/checkpoint/resume instructions, not the completed UI queue.

**Blockers/remaining:** no external preparation blocker. G01 execution approval is outstanding;
target-build recipe/first-craft/inventory/source/skill-up facts, craft-button restrictions,
order query/navigation/goal equivalence, pack loading and safe Auctionator signatures/
ownership/replacement require future focused validation. No invented
route values or repeated accepted dashboard checks. Full local coverage remains required
for future source work; the deferred standalone crash issue is not silently reopened.

<a id="g01-feasibility-contract"></a>
## G01 — Guide feasibility evidence and next-probe specification

### Goal and authorization

**G01 research/report execution APPROVED2026-11-29; source/native actions remain BLOCKED.**
User answered “Yes” to running this bounded research pass. This authority covers the
four pieces and two-file manifest below, including future independent read-only review;
it does not authorize a probe/addon implementation or live action. The completed UI/
preparation queues and earlier pending labels above are historical, superseded here.
Turn the approved guide design into an evidence-backed feasibility matrix and a bounded
next-probe specification. This first G01 pass is **research/report only**: it can resolve
source facts and expose native uncertainties, not certify in-client action safety.
Design/preparation approval alone did not approve execution; the later explicit research
approval above does. This is not implementation or gameplay-action approval.
Approved product direction: [guide design](docs/guides/inscription-proposal.md); the pinned
static sources there are starting evidence, not claims about the currently installed client.

### Ownership and exact future file manifest

- PRIMARY owns user interaction, both research checkpoints, report writing, status updates,
  design forks and acceptance. There is no implementation writer in this docs-only pass.
- Future writes, **only after execution approval**: create `docs/guides/g01-feasibility.md`;
  update only this G01 run state/checkpoint/review/acceptance area in TASKS.md. If the report
  already exists or unfamiliar changes appear, inspect/reconcile; never overwrite by assumption.
- Independent read-only reviewer may inspect the report, cited public sources and relevant
  repository code after checkpoint2; PRIMARY persists its attributed findings. Follow
  `agent-handoff` before that boundary; no reviewer edits or child delegation.
- Protect every source/test/tool/TOC/asset, PLAN, design document, README/AGENTS, question/
  history/evidence packet and local runtime/private/configuration file. No source code,
  install package or new script is an authorized output of G01.

### Evidence domains and required report

For each domain record exact source revision/version/path or URL, API candidates/signatures,
readiness/context and event/result semantics, provenance, coverage gaps, hazards and the
smallest outstanding native check. Mark **repository-observed**, **static-source supported**,
**candidate/secondary**, **unknown**, **known incompatible**, and **native unrun** separately.
Unreachable/changed external sources stay unknown, not absence; retain prior evidence.

| Domain | Required questions / output |
| --- | --- |
| A — Recipe and manual action | Learned/unknown/unlearned and first-craft grouping; skill-up/result attribution; explicit allocations/quality/Concentration-off; one-click craft restrictions, different recipe types, source drift/cancellation and safe native fallback. Do not treat native UI helpers as public APIs. |
| B — Order opportunity | Own-character order readiness/query filters, pagination/throttles/freshness and safe navigation; actual supplied quantities/quality, output minimum, state/expiry/claim limits, first-craft/skill credit uncertainty and no retained intermediate. Specify conditional demand/fallback behavior without calling claim/craft/fulfill. |
| C — Inventory/materials | Bags/personal/reagent/Warband scopes and overlap, usability and cache invalidation; intermediates, deterministic output rounding, quality constraints, stock allocation once and separate skill-up allowance. Unknown bank stock is not zero. |
| D — Inscription content | Evidence-backed candidate access/budget/max milestones and route dependencies; recipe/reward catalogue discovery and deduplication for full first-craft coverage, costs/gates and remaining validation. Research a representative skill/first-craft step and intermediate chain where evidence permits; no fabricated IDs/quantities or full-route-tested claim. Identify unverified/unreachable branches explicitly. |
| E — Launch and expansion packs | Existing namespace/snapshot bridge constraints; dashboard GUID vs current-character command isolation; shared-engine/Midnight-pack dependency/registration/version boundary, no eager loading, save/cache expansion isolation and missing/incompatible/provisional-pack behavior. No actual pack/bridge implementation. |
| F — Auctionator | Current publicly verifiable API/version/signature provenance, price coverage/age, list ownership/readback/replacement/fidelity/failure hazards, and copy fallback. No Auctionator client calls or SavedVariables access. Missing authoritative public source leaves installed-version checks pending. |

The report ends with a **next-probe specification**, not code: exact proposed source/test/
documentation file manifest, ownership/dependencies, capture fields and safe minimal report,
readiness/identity guards, bounded cancellation/retention, candidate commands, fixture and
native acceptance coverage. Separate read-only observations from action tests. Identify
whether any source/native evidence is still needed before that manifest can safely be settled;
do not invent APIs or delegate an unresolved product/architecture fork to a writer.

For a later manual Craft1 test, specify a user-approved own-character recipe and exact
reagent/quality/count/resource limit, default Concentration off, result/cancel/drift checks
and stop/reconciliation conditions **before** requesting action permission. Consumed reagents
cannot be promised a rollback. No current craft,
purchase, training, build/gear change or order mutation is requested or authorized.
Future export mutation also needs explicit operation/list scope. The existing dashboard
native suite and deferred Lua crash investigation are not prerequisites or G01 research topics.

### Serial execution pieces — approved research/report only

1. **Planning/research — API/action/pack evidence.** Resolve A/B/E from pinned public source
   and relevant repository interfaces, building the report incrementally. Stop and report
   completed/total pieces, evidence limits, blockers and exact resume point before checkpoint2.
2. **Planning/documentation — material/content/export evidence and probe specification.**
   Depends on1 for shared identity/action constraints. Complete C/D/F, cross-check all six
   domains and propose the smallest next probe with exact manifest/tests/safety gates.
   If a dependency is blocked, proceed only with independent evidence; label report PARTIAL.
   Return after this checkpoint before independent review; do not start a probe writer.
3. **Review — independent read-only evidence/contract review.** Depends on2. Check citations,
   semantic claims, command/dashboard scope, side effects, order material equivalence, unknown
   handling, expansion isolation and completeness of the proposed next-probe contract.
   PRIMARY persists findings/gate; correct report-only issues and obtain re-review as needed.
4. **Acceptance — PRIMARY research/report acceptance.** Depends on3. Separately validate
   manifest/docs/check outputs and unresolved gates; accept the report's actual evidence scope,
   not native craft/order/route feasibility. Present the next action/contract for approval.
   No source execution, installation or native procedure begins automatically.

### Allowed research, checks and acceptance limits

After G01 approval: read relevant tracked repository sources/tests/docs and public source/
reference URLs; pin revisions and identify secondary evidence. No secrets, installed-addon
or user runtime files, account authentication, network/game mutations, dependency installs,
server polling, Git mutations or code generation. Never retry denied paths via another tool.
Public reference retrieval is read-only; no third-party code/text is copied into production.

Inspect scripts before commands. Required G01 documentation checks:

```sh
python3 tools/check_dashboard.py
git diff --check -- TASKS.md docs/guides/g01-feasibility.md
```

Also check UTF-8/newline/trailing whitespace in the new report explicitly (ordinary Git diff
does not inspect an untracked file), verify only the two future authorized paths changed
relative to the G01 start-state manifest, and verify HEAD/index plus all protected files
unchanged. Preserve the pre-existing three planning-file edits; a HEAD-only path comparison
is insufficient because PLAN/design edits predate G01. Record a start-state hash manifest
in the report's run ledger before edits, including the initial TASKS identity; do not
stage files to make whitespace checks cover them. Source/Lua/native tests are UNRUN for
this report-only task, not mislabeled passing or waived for future source work.

Acceptance requires all six domains addressed with attributable evidence or explicit gaps,
a bounded next-probe specification (or concrete blockers preventing its completion), no
unsafe confirmed-absence/success claims, preserved user/source data, documentation checks,
independent review with persisted findings, and separate PRIMARY gate. A PARTIAL report
or unavailable review remains PARTIAL/INCOMPLETE; passing structure never closes runtime gates.
No fixed gold/skill/recipe/probability value is invented merely to finish a report.

### Run state, report back and exact next action

**Execution: COMPLETE /4 of4; independent FULL STATIC PASS; PRIMARY report acceptance PASS.**
**Current output:** [report](docs/guides/g01-feasibility.md), with protected start-state
manifest recorded before TASKS edits. HEAD/index unchanged; prior PLAN/design edits frozen.
**Resume:** STOP; await explicit GP01 read-only probe implementation approval for the proposed
nine-file manifest. G01 research/report is accepted, not an executable source queue. No
active agent/job. Substantive native/content/integration gates remain UNRUN/UNKNOWN; no
installation, native observation, craft/order action or Auctionator mutation is authorized.
Report now documents conflicting treatise late-skill/unlock guidance and no defensible Budget
stop, overlapping bank count semantics, unavailable authoritative Auctionator APIs (current
public release357, not installed-version proof), and proposed GP01 standalone read-only
session probe/nine-file manifest. GP01 is NOT implementation/installation/native approval.
Report piece counts, evidence status, actual changed files, check passed/total plus failures/
incomplete/unrun, independent versus PRIMARY attribution, blockers and exact next action
at every stop. No Git/install/native or implementation approval follows from any G01 result.

**Piece3 review dispatch scope:** full G01 contract area plus complete new report, including
its protected baseline and proposed GP01 manifest/guards/tests. Read-only verifier; no edits,
children, Lua/client/actions, package/dependency installation or Git mutations. Permitted
local checks after inspection are the G01 documentation commands and read-only identity/
scope/new-report whitespace verification; independent validation must be attributed.
Compare against G01's actual pre-existing dirty baseline, not HEAD alone. No active writer/
check job while review runs. PRIMARY records candidate report hash before dispatch, supplies
exact current TASKS/PLAN/design fingerprints, and persists all findings/acceptance before
advancing. No external denial bypass; unavailable sources remain limitations, not absent APIs.
PRIMARY frozen report SHA256:
`0e686102b73c6f02cbbcfadb513ba365be58f3ca8218ed3c5b6a6501a9c09c85`.
Review1 returned PARTIAL/INCOMPLETE in verifier `ses_ddac8f550ffeMBArXn2mFfU23m`: no substantive
content finding, but reviewer shell identity/diff/check access denied. PRIMARY persists full
attributed result in report before follow-up. Independent commands NOT RUN; no bypass/retry.
**Review1 requested action (subsequently fulfilled):** PRIMARY supplies baseline-relative TASKS delta, current file/scope/
protected identities and post-review documentation checks under its existing authority,
clearly PRIMARY evidence; resume SAME reviewer for static assessment before piece4.
Frozen research/probe content has not been corrected; only review-result bookkeeping added.

**Piece3 resolved:** SAME verifier resumed and returned COMPLETE/FULL STATIC PASS with no
findings for report `02cc5dabed9e2f47e4cc2c5d9e46ced8d94f2f128c403c78cb28b70e25032841`,
TASKS `81abeecf8529d8943b8bd02f9aad6c0f13c4dce74e0d07ca9b4589d22973de80` (PRIMARY-computed).
Its source/repository/static rereview accepted supplied PRIMARY delta/preservation evidence;
independent shell/hash/command execution remains DENIED/UNRUN, never reattributed. Full
result and old incomplete gate are preserved in report. No substantive candidate correction.
**Review2 requested action (subsequently fulfilled):** PRIMARY performs separate piece4 documentation/preservation/
actual-baseline-delta acceptance checks, then accepts only research/report scope and presents
GP01 for approval. Review PASS creates no source/probe/install/native/Git authority.

**Piece4 PRIMARY acceptance2026-11-29:** G01 COMPLETE/ACCEPTED for research/report only;
separate PRIMARY acceptance checks4/4 PASS (structural165Markdown/881links/eight diagnostic
hashes; scoped whitespace;226protected/full scope/HEAD/index/new-report whitespace; exact
pre-G01 TASKS/first-reviewed report inverse reconstructions). Independent FULL STATIC PASS
stands with independent executable checks DENIED/UNRUN. No Lua/client/action tests run.
All native/content/export feasibility gaps remain explicit. No source change, probe file,
install, gameplay action or publication. Report holds the full findings/limits and GP01
proposal. After reviewed target, changes are review/acceptance/status bookkeeping only.
**Current exact next action:** await user approval of GP01 source/pure-test scope, then
PRIMARY prepares/promotes its contract and delegates one bounded project implementer.
No implementation from this completed research queue. G01's operation scope is consumed;
future installation/native/gameplay/Git operations need explicit separately scoped approval.

## Active implementation queue

### L01 — WoW Lua 5.1 lint and formatting configuration

#### Goal

Add Luacheck/LuaLS/StyLua configuration and the user-approved routine-check instructions,
without rewriting existing Lua or concealing its inherited lint/style findings.

#### Why

User explicitly requests lint/styling for generated Lua, .luarc.json/.luacheckrc and
AGENTS commands, approves the six-file proposal/exact wording and reports StyLua installed.
Complete settled [contract and usage](docs/references/lua-tooling.md); PLAN D04 workflow
and current addon/native gates remain unchanged.

#### Run state

<!-- L01_RUN_STATE_START -->
**LOCALLY ACCEPTED — PRIMARY2026-12-03;4/4 top-level tasks complete.** Independent FULL
STATIC review PASS/no findings of all six files/full40023-byte diff; exact reviewed scope
at packet `review1/manifest.json`/`report.txt`. Reviewer executed no commands or hashes.
PRIMARY separately passed4/4 final groups1,2,3,6:38Lua5.1 parse-only checks, JSON/TOML/
documented settings, all227lint/discovery cases, StyLua/compiler guards and preservation.
Reviewed configs/AGENTS remain exact;239protected baseline files/all37Lua/HEAD/index unchanged.
No active writer/reviewer/check job; no source cleanup or addon executable tests performed.

**Code cleanliness remains FAIL:** writer full lint2351warnings/0errors/37files and style
37/37nonconforming, both exit1. These are preserved inherited findings, not waived or a clean
suite PASS. Writer groups4/6 PASS +2/6 completed with findings; no current incomplete/unrun
writer group. PRIMARY did not rerun full baselines or borrow their attribution. LuaLS live
diagnostics NOT RUN (server unavailable), structural configuration evidence separate.

PRIMARY final receipts: `primary/results.json` plus `primary/resume1/results.json` and
`acceptance-checks.json` under `artifacts/lua-tooling-l01-2026-12-03/`. Initial PRIMARY
helper stopped while parsing ANSI-coloured successful discovery output; receipt/source
retained, parsed saved output correctly and ran only missing checks. No completed check
repeated, no product/config change to accommodate helper. Original writerB discovery failure
and bounded Amendment1 correction also remain intact. Original optional denied installed
tool-source read was not retried. Next: use approved routine checks in future scoped work;
any old-warning remediation/style migration/install/Git operation requires separate scope.

**Historical writer receipt — IMPLEMENTER2026-12-03; tasks1–3/4 then complete.** Completed IDs/categories:
1 planning/inspection, 2 planning/approved scope (PRIMARY), 3 implementation (writer).
**Writer checkpoint B complete after PRIMARY Amendment1 correction; STOPPED for review.**
Only four `.luacheckrc` include patterns changed to authorized ROOT/**/*.lua; every other
config byte preserved. Original B failure remains immutable:2351warnings/15non-Lua parsing
errors/52files, exit2, caused by broad discovery; never reclassified as inherited Lua errors.
Current validation: **4/6 groups PASS (1,2,3,6); 2/6 COMPLETE WITH FINDINGS (4,5)**.
All six groups covered; no current unexpected failure, incomplete or unrun writer group.
Groups1/2 affected revalidation PASS; group2now227subcases = all225prior stdin probes plus
2actual-directory cases (eight intended root/nested Lua fixtures,87excluded invalid inputs).
Group3 remains prior writer-A PASS, exact unchanged StyLua config/fixtures; not rerun.
Corrected group4 exact command ONCE: exit1,2351inherited warnings/0errors/37Lua files;
all warning code/file aggregates unchanged from B's Lua findings. Group5 exact command ONCE:
exit1,37/37maintained paths nonconforming, no parser errors; complete5.48MBdiff retained.
**Lint/style cleanliness FAIL**; neither baseline is called a clean/config PASS. No source
fix, diagnostic relaxation, mass-format or weaker-options retry. Group6protection PASS:
239protected paths/all37Lua/prior48packet files, approved AGENTS inverse, TASKS outside
L01/settled queue, explicit amended contract outside RESULTS, HEAD/index and all config
bytes outside authorized correction preserved. Frozen full six-file identities/diffs at
`artifacts/lua-tooling-l01-2026-12-03/writer-c/delivery.json` and `actual-preimage.diff`.
Complete230new check commands/stdin/exits/output pointers and227profile/discovery cases:
`writer-c/commands.json`; summaries `writer-c/final-groups.json`, `luacheck-summary.json`,
`stylua-summary.json`, `discovery-summary.json` (same packet). Prior A/B evidence retained.
LuaLS live NOT RUN (absent); no addon executable suites/full runner/native checks, installs
or Git/source mutations. Optional denied installed-tool source read remains stopped/unretried.
No implementation blocker remained. **Task4 was pending; not self-accepted by writer.**
**Historical writer next step (now complete):** PRIMARY publish3/4tasks and4/6PASS+2baseline-findings progress, persist
independent read-only review of frozen six-file candidate/full diff/negative cases, then
separately run approved final groups1–3/6 acceptance. Attribute writer baseline4/5 unless
actually rerun; no automatic source cleanup, install, release or Git authority follows.
<!-- L01_RUN_STATE_END -->

#### Design — four top-level tasks, two bounded writer checkpoints

- [x] **1. Planning / inspection.** Source, tools, globals, host/fixture separation.
- [x] **2. Planning / approved scope.** Six files, exact instructions, complete contract,
  readonly baselines. PRIMARY prepares prewriter state before dispatch.
- [x] **3. Implementation.** Checkpoint A: three configs, validation groups1–3 and return.
- [x] **4. Testing / review / acceptance.** Checkpoint B SAME writer: groups4–6 and results/
  freeze, then stop. PRIMARY independent read-only review persistence and separate final
  structural/smoke/protection acceptance; no fake clean baseline or addon test execution.

#### Files

Implementer: NEW .luacheckrc/.luarc.json/.stylua.toml; only L01_RESULTS marker body in
docs/references/lua-tooling.md and L01 status/run-state fields in this task. PRIMARY:
approved AGENTS insertion, contract, task preparation/reviews/acceptance and artifacts.
No edits outside those six approved targets or writer-owned marker/status fields.

#### Tests

Six groups/exact commands/negative cases and baseline outcome policy in the contract.
Group4/5 existing warnings/style diffs stay explicit; no mass fixes/suppressions. Whole
Lua executable suites/full validation runner/native checks are NOT authorized by L01.

#### Out of scope

Existing Lua/tests/tools/READMEs/PLAN/TOC/media/config/global agents, GP01/history edits,
runtime/API evidence, tool installation, changed quality gates or Git/release operations.

#### Report back

Persist4task count, current checkpoint/group counts, actual findings/gaps and exact resume
at every stop. Link complete logs/argv/exits, config hashes and preservation. Return to
primary after A and B separately; no writer acceptance or children. No concurrency opt-in.

<a id="gp01-development-probe"></a>
## GP01 — Development-only read-only Guide Probe

### Goal, approval and settled boundary

**READY — source implementation and local tests approved2026-11-29.** User says:
“Yes. Investigative code that will not likely be used in the actual production implementation
should instead be implemented throught CraftArmy_Diagnostics or similar development addon
that will not get packaged as part of any actual release.”

Implement the [G01 next-probe specification](docs/guides/g01-feasibility.md#next-probe-specification)
with the explicit details/limits below. This current task, not the historical proposed GP01
or U22 queues, is execution authority. Production guide implementation is NOT authorized.

PRIMARY chooses the already proposed **`CraftArmy_GuideProbe` development-only sibling**,
not edits to `CraftArmy_Diagnostics`: the latter has persistent DB/sample/schema semantics
and eight frozen evidence identities. Keep those untouched. Probe has no SavedVariables,
production dependencies, forced addon loads, gameplay actions or production bridge changes.
UI/TOC/docs explicitly say development-only and excluded from production release archives.
There is no release packager/workflow today; do not invent a packaging/deployment task or
claim a produced release archive was checked. Future packaging must allowlist production
folders and exclude `CraftArmy_Diagnostics` and `CraftArmy_GuideProbe` entirely.

### Ownership and exact nine-file implementation manifest

One synchronous project implementer, two bounded writing checkpoints; children launch no
children. PRIMARY owns design/interaction/contract/acceptance and preserves the pre-existing
dirty tree. Writer may change only:

1. `CraftArmy_GuideProbe/CraftArmy_GuideProbe.toc` — NEW; Interface120105, version
   `0.1.0-dev`, title `CraftArmy Guide Probe (Development Only)`, notes identifying manual
   read-only/session-only/no release packaging, custom `X-CraftArmy-DevelopmentOnly: 1`.
   Exactly Core.lua → Capture.lua → SelfTests.lua → Commands.lua. No SavedVariables,
   Dependencies/RequiredDeps/OptionalDeps/LoadWith/LoadOnDemand/production references.
2. `CraftArmy_GuideProbe/Core.lua` — NEW; pure typed/private observations, bounds,
   deterministic sanitized export, copied public views, retained coherent success.
3. `CraftArmy_GuideProbe/Capture.lua` — NEW; injected environment, guarded capture jobs,
   schema projections and explicit read allowlist; no live reads at chunk load.
4. `CraftArmy_GuideProbe/SelfTests.lua` — NEW; complete pure injected correctness/stress/
   forbidden-call/privacy fixtures with no production SavedVariables or live reads.
5. `CraftArmy_GuideProbe/Commands.lua` — NEW; lazy `/cagprobe` controller/frame driver,
   manual progress/cancel/status and read-only copy window, no base/diagnostics edits.
6. `tests/guide_probe.lua` — NEW; Lua5.1 runner of the same injected fixtures; no WoW data.
7. `tools/check_guide_probe.py` — NEW; stdlib read-only structural/identity/whitespace/
   development-isolation checker described below. No output artifacts/downloads/code execution.
8. `docs/guides/guide-probe-validation.md` — NEW; development-only purpose, complete command/
   API/field/budget/privacy limitations, local check receipts, focused native protocol and
   explicit separate installation/native gates; implementation results are not client proof.
9. `TASKS.md` — only the GP01 run-state marker area below. Writer updates own checkpoints,
   check outcomes/blockers/resume/report there; no contract/baseline/other task/history edits.

PRIMARY's preceding PLAN update records the user's requirement; PLAN is now protected from
the writer. Protect all other source/tests/TOCs/assets/tools, existing diagnostics, G01
report, approved design, README/AGENTS/configuration/history/private/runtime files. No edits
to accepted evidence, third-party code imports, external paths, dependencies or Git operations.

### Exact behavior — no design forks for writer

**Module/controller:** Lua5.1/native UI, private addon namespace, injected factories for
all runtime interfaces. At chunk load only define functions and register the slash callback
if its host tables exist. Do not call CreateFrame, collection APIs, clocks, print or load
another addon at load/login. No persistent event driver or automatic capture. A controller
owns at most one job; reentrant/superseded callbacks cannot commit or retire newer work.

**Commands:** `/cagprobe [help]`, `context`, `recipe <positive recipeID>`,
`inventory <positive itemID> [warband]`, `orders`, `status`, `cancel`, `export`, `selftest`.
Parse whole tokens strictly; IDs integer1..2147483647, no prefixes/trailing arguments,
injection-like strings or implicit Warband opt-in. Unknown verbs explain usage with no read.
The player opens normal profession/bank/order UI manually; never navigate/filter it.

**Identity/context:** all commands that capture require current nonsecret GUID held
privately, explicit out-of-combat false from InCombatLockdown and safe clocks. Recipe/orders
also require own visible ready Inscription with child2913/parent773/profession13, coherent
base info/learned-primary presence, stable sourceCounter/config and explicit unstaged false.
Use the existing context concepts, not production DB access. Linked/guild/guild-member/
NPC-crafting/changing guards must explicitly be false; nil/error fails closed. For orders,
also require `ProfessionsFrame.OrdersPage:IsShown()==true` and
`C_TradeSkillUI.IsNearProfessionSpellFocus(13)==true`. This is presence/readiness observation,
not authority to call private UI helpers or equate NPC crafting mode with NPC order type.
The pinned native `Blizzard_ProfessionsFrame.lua` registers OrdersPage; nil/drift disables
order capture, not permission to invent another frame. Context-only capture may report
profession closed/unknown without calling profession reads; it cannot claim learned absence.
Inventory capture is independent of profession-open state but still guards player/combat
and inventory-event revision. Do not call UnitName/GetRealmName, collect offline alts or DBs.

**Reads and projections:** protect every read with context/owner checks on both sides,
including reentrancy/secret/throwing native returns; raw error payloads never escape.
Use raw bounded projections, never clone arbitrary API tables/frames/metatables wholesale.
Allowed collection calls only (presence is not blanket permission to invoke anything else):

- Environment/context: UnitGUID(player), GetBuildInfo, GetLocale, GetServerTime;
  InCombatLockdown; GetProfessions/GetProfessionInfo for own learned-primary presence;
  ProfessionsFrame/OrdersPage IsShown; C_TradeSkillUI IsTradeSkillLinked/IsTradeSkillGuild/
  IsTradeSkillGuildMember/IsNPCCrafting/IsDataSourceChanging/IsTradeSkillReady,
  GetBaseProfessionInfo/GetChildProfessionInfo/IsNearProfessionSpellFocus;
  C_ProfSpecs.GetConfigIDForSkillLine and C_Traits.ConfigHasStagedChanges.
- Recipe: first prove `C_TradeSkillUI.IsRecipeInSkillLine(recipeID,2913)==true`, then
  GetRecipeInfo(recipeID), GetRecipeSchematic(recipeID,false), IsRecipeFirstCraft(recipeID),
  GetRecipeRequirements(recipeID). Record only numeric/bool/ID fields: recipeID,
  skillLineAbilityID, previousRecipeID/nextRecipeID, learned/firstCraft/craftable/disabled,
  numSkillUps/canSkillUp/maxTrivialLevel, type/recraft/salvage/enchant/gathering/dummy flags;
  schematic recipeID/type/outputItemID/quantityMin/quantityMax/hasCraftingOperationInfo;
  slotIndex/dataSlotIndex/type/reagentType/required/hidden/orderSource/quantityRequired,
  bounded variableQuantities and reagent itemID-or-currencyID choices. Requirements export
  only ordinal/met, not free-text names. Observe exact item reagent quality through
  GetItemReagentQualityByItemInfo(itemID) if present; nil/unsupported rank stays unknown.
  Recipe/name labels or UI rarity never become reagent rank. **No operation preview in
  GP01**: there is no user-selected allocation, so report `operationPreview=not collected`
  and do not call operation APIs with guessed ingredients. No result-event listener.
  `variableQuantities` entries project only nested `reagent={itemID?,currencyID?}` and numeric
  `quantity` (pinned TradeSkillUITypesDocumentation lines328–334). Never infer schema from
  a display name. Returned recipe/schematic IDs must match the requested verified recipe;
  unresolved variant mismatch stops incomplete. Record first-craft/skill flags as raw
  observations, not an earned reward/completed route or guaranteed future skill gain.
- Inventory: `C_Item.GetItemCount(itemID,flags...)` for bags(false,false,false,false) and
  personal-inclusive(true,false,true,false); Warband-inclusive(true,false,true,true) only
  with explicit argument. Never add inclusive totals or claim usability/freshness from0.
  Optional C_Bank.CanViewBank/CanUseBank with runtime Enum.BankType.Character, and Account
  only on opt-in; validate enum values, never hardcode numeric enums. Pinned native
  `Blizzard_UIPanels_Game/Mainline/BankFrame.lua` uses those names. Missing capability stays
  unknown; do not request tabs, item data, bag scans, movements or item-instance exports.
- Orders: only C_CraftingOrders.GetCrafterOrders()/GetClaimedOrder(), no server requests.
  Export up to20entry ordinals and allowed spellID/skillLineAbilityID/itemID/orderType/
  orderState/expirationTime/claimEndTime/minQuality/isRecraft/isFulfillable/reagentState,
  tipAmount/consortiumCut if finite; reagent slot/source/basic flag and nested numeric IDs/
  quantities; NPC rewards only currencyType/count/itemID if explicitly available (no links).
  Raw orderIDs/customer/crafter GUIDs/names/notes/links/instance IDs never enter public views
  or serialization. Any claimed identity remains private; no guessed match between caches.
  Even empty tables mean cached response only; provenance, completeness and availability
  stay unknown. >20 or bounded schema omissions show truncation/incomplete coverage, not
  a full count/current absence. No shopping reductions/credit or order actions in this probe.
- Auctionator: C_AddOns.GetAddOnMetadata/IsAddOnLoaded only plus raw namespace/API.v1 and
  candidate method-presence booleans. Respect distinct loaded-or-loading and loaded return
  values. No force-load/API invocation/internal DB inspection. Use only bounded token-form
  version/locale/build metadata; omit free text, raw errors and arbitrary object traversal.

Missing required context/plan data, exceptions, identity/revision/source drift or malformed
required structures stop INCOMPLETE and preserve previous success. Expected optional nil/
missing metadata (quality rank, bank capability, API presence) can be explicit unknown/
unsupported without inventing values; collection completion is not field/data completeness.
`GetClaimedOrder()==nil` is reported unknown/no qualified claimed observation, not confirmed
absence. Do not blindly import source annotations as runtime presence/permission proof.

**Scheduler/state:** one captured API unit per frame plus constant guarded context reads;
also step bounded projection/serialization work, not huge synchronous nested loops. Hard
budgets:512units,512fields,64KiB serialized single capture/export including metadata,
128entries/table, depth8,1024bytes/string, five retained complete session captures. Caps
are probe budgets only. Export latest selected coherent capture plus concise latest-attempt
metadata, not five reports concatenated past64KiB. Failed/incomplete attempts never evict
complete success. Views/export data own copies; caller mutation cannot poison private state.
No public path exposes env/GUID/native tables or attempts with raw payloads.

Use debugprofilestop or finite GetTimePreciseSec×1000 monotonic timing; absent/bad/backward
clock disables/stops capture. Callback>100ms or exhausted total budget stops INCOMPLETE
after return, not preemption or performance acceptance. No limit raising/coverage weakening.
Command/event/frame/clock callbacks may reenter; check owner before and after every injected
callback and before publish/retire. Cancellation, replacement, combat, profession close/
source change, relevant bag/bank or order invalidation events retire the current job and
stale callbacks; no auto-restart. Event names must be those corroborated in G01/pinned docs;
handle schema/event unavailability honestly rather than guessing payload attribution.

**UI/privacy:** lazy native scroll/copy window titled DEVELOPMENT ONLY; selectable read-only
text, Esc/close retires capture, no background polling while closed, no Craft/buy/order action
buttons. Show request/status/progress and sanitized failure reason; preserve last success
with its old observed time. No generic API labels/free text/user inputs saved as report data,
no clipboard/file/network or SavedVariables APIs. Same pure fixtures available through
`selftest`; `/cagprobe selftest` is not native API evidence. Selftest cannot drain a huge
synchronous loop on the slash stack: drive its bounded units on the same cancellable frame
scheduler, out of combat. `status` during a job reports, never advances it on command stack.

### Development-only structure and full local validation

The new stdlib checker enforces exact TOC/order/metadata and no dependencies/SavedVariables;
`X-CraftArmy-DevelopmentOnly:1`, development-only title/notes/docs, no reference from the
production CraftArmy TOC or future production guide TOCs (when present), no private paths.
It must explicitly distinguish this source-isolation check from a nonexistent release
archive check; no package is built. It checks all owned new files' whitespace/UTF-8/EOF,
all protected identities below, and TASKS contract/outside-run-state identity. No staging
to make untracked files visible. No shell/download/import of addon code for structural checks.

Required checks after script inspection, using already installed tools; complete new-probe
fixtures/stress coverage is mandatory, not a focused substitute:

```sh
python3 tools/check_diagnostics.py
python3 tools/check_dashboard.py
python3 tools/check_guide_probe.py
lua5.1 tests/guide_probe.lua
luac5.1 -p CraftArmy_GuideProbe/Core.lua CraftArmy_GuideProbe/Capture.lua CraftArmy_GuideProbe/SelfTests.lua CraftArmy_GuideProbe/Commands.lua
git diff --check -- TASKS.md CraftArmy_GuideProbe tests/guide_probe.lua tools/check_guide_probe.py docs/guides/guide-probe-validation.md
```

Fixture coverage: valid/closed/linked/guild/NPC/changing/wrong-expansion/alt/relearned context;
missing/false/0/invalid/secret/throwing primitives; staged config and source drift at each
yield/read/publication; nested item-vs-currency schema and variable output; unknown rank vs
rarity; optional nil vs failed required data; bank overlap/opt-in/enum/capability; cached/
partial/expired/overlimit orders and redaction; cyclic/oversize/deep/sparse/malformed data;
all budgets including timing stop/backward clocks; reentrant API/clock/UI/frame callbacks;
cancel/replace/close/combat/invalidations; retained-success/caller-mutation/privacy/export
escaping; invalid command prefixes/args; load-time no calls and **spies proving all forbidden
craft/recraft/salvage/enchant/request/claim/fulfill/release/buy/train/filter/Auctionator/load/
  network/saved-data paths never invoked**. No mocking framework dependency. Don't infer native
rank/output/permission evidence from fixtures. Existing production/diagnostics code is frozen;
  check their hashes/structure, do not reopen the deferred display-cache crash investigation.

At checkpoint1, absent optional metadata is not permission to invent a working stub: expose
unknown and test it. A resource-limited/truncated required capture remains INCOMPLETE and
cannot replace success; when optional scope is intentionally not collected, show that scope
explicitly without calling the whole data set complete. No broadening limits for fixtures.

### Serial five-piece queue and bounded dispatch

1. **Planning — contract/dev boundary:** PRIMARY; complete before writer launch.
2. **Implementation/testing — core/capture checkpoint:** writer owns Core.lua/Capture.lua,
   SelfTests.lua/tests runner foundation and own TASKS run state only. Implement the whole
   pure/guarded read job foundation, substantive tests, run `lua5.1 tests/guide_probe.lua`
   and `luac5.1 -p` for the existing three Lua modules (Commands not yet written). Return
   PARTIAL at this boundary with task2done/remaining/check counts and safe resume. Do not
   claim full final structure/coverage before remaining files/command fixtures exist.
3. **Implementation/testing — controller/report/checker completion:** SAME writer resumes,
   completes all eight new files, all required correctness/stress tests and six check groups,
   validates development-only isolation/protected identities and persists delivery/fingerprints.
   Return before review; no writer can accept itself. Never rewrite old diagnostic/source data.
4. **Review — independent verification:** PRIMARY dispatches read-only verifier for full
   new source/fixtures/privacy/effect/contract review, persists findings before advancing.
   Previous G01 reviewer shell denial remains historical; do not retry a denied operation
   through another tool/agent. If independent commands are denied, preserve that limit and
   provide separately attributed PRIMARY results for static review, not independent execution.
5. **Acceptance — PRIMARY:** separately verify frozen reviewed files, run approved local
   checks, accept only local development-probe behavior with native/API gates UNRUN. No
   installation, game access, packaging/release or Git operation follows. Follow-on scoped
   user-native protocol only after a separate installation/observation approval.

No source edits outside the manifest. A blocked dependency blocks dependents; only truly
independent pieces can proceed. Stop for unexpected API/schema/permission/design forks;
do not make the writer guess. Writer persists checkpoint/run/check state and returns in
agent-handoff format; report completed/total and failed/incomplete/unrun check groups honestly.

### Protected baseline and run state

Baseline is recorded by PRIMARY after this contract/PLAN refinement and before dispatch.
All tracked files plus pre-existing untracked design/G01 report are protected except TASKS.
TASKS itself is protected after normalizing ONLY the two marker-body regions below to
empty bodies (preserving marker lines); its digest is outside-write protection without
self-reference to the embedded baseline. Writer may edit only RUN_STATE body, not baseline.
Hash sorted `path + NUL + SHA256(file bytes or symlink target text) + LF` records as UTF-8.
Preserve tracked path set and initial untracked names; extra new files only the eight owned
paths above. No writes outside scope, no removal/replacement of unfamiliar files.

<!-- GP01_BASELINE_START -->
```json
{
  "head": "387d2d1d062fca55685c8269d5527143dde271d1",
  "indexEntriesSHA256": "a3f1e8e62dafa37b8ded83d05a41c0869ea9b321dbc3fb00880d82bea64ec698",
  "trackedCount": 226,
  "trackedPathsSHA256": "0f30057575bcd909d2d5d012b44a0f524bed3e22e04ee06ae3299ba3f51249bf",
  "protectedExtraPaths": [
    "docs/guides/g01-feasibility.md",
    "docs/guides/inscription-proposal.md"
  ],
  "protectedCount": 227,
  "protectedManifestSHA256": "44fb4a94b9770ec1cc40a9a3f5c8f32d25d7f84b5a6fdeb3ad442af8b283a3d3",
  "normalizedTASKSSHA256": "420ea1d1519665d16bd1f9e84ff9e0e892f9edf1c2d898d4396887a0edb1e4a3",
  "ownedNewPaths": [
    "CraftArmy_GuideProbe/CraftArmy_GuideProbe.toc",
    "CraftArmy_GuideProbe/Core.lua",
    "CraftArmy_GuideProbe/Capture.lua",
    "CraftArmy_GuideProbe/SelfTests.lua",
    "CraftArmy_GuideProbe/Commands.lua",
    "tests/guide_probe.lua",
    "tools/check_guide_probe.py",
    "docs/guides/guide-probe-validation.md"
  ],
  "initialExplicitHashes": {
    "PLAN.md": "b115996a34736d7ab27508f01c9a04c35109043dde17fff3d05a13aaad41db53",
    "docs/guides/g01-feasibility.md": "1816c6c1253ad8a68162935ba506f4a62f389d02386e207e85b33796accd2c2c",
    "docs/guides/inscription-proposal.md": "ed9e6354782829a1a8d4037277ed9c23176eac449768710b92c526141c38274c"
  },
  "initialSourceState": "all eight probe paths absent; no source/test/TOC/tool changes; earlier planning work preserved"
}
```
<!-- GP01_BASELINE_END -->

<!-- GP01_RUN_STATE_START -->
**Current follow-on GP01-B1: LOCALLY ACCEPTED,5/5 complete; user-native cached-order follow-up1/1 PASS on0.1.1-dev.**
Task1 Planning and tasks2/3 Implementation/testing are done locally; task4 Review and task5
Acceptance remain. The GP01-A1 acceptance/native/I1 receipts below are
historical evidence, not acceptance of B1. Current B1 delivery/resume follows its immutable body.

**Status: GP01 LOCALLY ACCEPTED under approved GP01-A1;5/5 complete2026-11-30.**
R1 under approved A1 and retained R2 passed SAME verifier full-scope static re-review;
separate PRIMARY exact-candidate local acceptance6/6 PASS is recorded below.
No active writer/capture/check job. Source/local-test approval
and fixed development-only/session-only boundary stand; no install/native/package/release/
Git authority is implied. PRIMARY acceptance is LOCAL ONLY. Independent static review is recorded below;
independent executable checks remain NOT RUN.

**Per-piece status:** [x]1 Planning — PRIMARY contract/dev boundary; [x]2 Implementation/
testing — writer core/capture foundation; [x]3 Implementation/testing — SAME writer controller/
report/checker/full coverage; [x]4 Review — independent verifier; [x]5 Acceptance — PRIMARY local.
Current activity:5/5 local pieces complete. User manually installed/enabled the probe with
matching reported client/probe versions and now explicitly approves focused read-only native
checks. Original0.1.0-dev native checklist4/5focused PASS with orders INCOMPLETE is historical;
B1 user-native0.1.1-dev follow-up1/1now PASS for11cached entries/121units below. Controls retain
their exact reported scope; bank-open comparison UNRUN. No further native checks requested.
No further source work or agent-performed installation is authorized.
PRIMARY reported2/5 and revalidated checkpoint1 before this SAME-writer task3 resume.

**Historical correction-stop status (writer, superseded by GP01-A1 below):** [!]R1 publication fence needs PRIMARY resolution
of the final-context/timing callback boundary before a safe source correction; [x]R2 independent
preflight-attempt correction/regressions locally done, awaiting later full-scope re-review. A trailing `guard` alone still invokes
`clock` internally through guard reads, so simply appending/reordering it repeats R1. Suppressing
those final timing callbacks leaves the final guard callbacks outside the required post-return
100ms check; taking another clock sample recreates the same context gap. The contract currently
permits same-owner context mutation in clock/secret callbacks without a revision notification.
No new atomic context/time provider or trusted callback-purity exception is declared. Writer
did not guess one or weaken the timing budget. Six exact late-clock RED regressions are now
present; independent R2 is done. Return to PRIMARY to settle that boundary before more R1 code.

**Checkpoint1 done (writer, historical receipt):** created only Core.lua/Capture.lua/SelfTests.lua under CraftArmy_GuideProbe/
and tests/guide_probe.lua. Injected session-private guarded jobs cover context, verified single
recipe/nested reagent and variable quantities, independent inventory/explicit Warband counts,
cached orders/claimed observation, and Auctionator presence only. One captured API unit per
Step; projection/serialization yield; strict identity/source/config/unstaged/owner guards,
secret/throwing-return handling, cancellation/invalidation, timing/unit/schema/export budgets,
five coherent successes, copied views and sanitized deterministic export. Byte/field budgets
reserve space for the latest-attempt envelope inside64KiB/512fields, not extra capacity.
No operation preview/result listener, native/action/Auctionator invocation or production reads.
150 pure foundation cases include every recipe-yield source drift and inventory-yield cancel,
read/clock/frame/secret-callback reentrancy, all model budgets, schema/privacy/forbidden spies,
retention/mutation and load-time no-call checks. Same fixture runner yields between bounded
units for the later controller; no huge synchronous selftest drain is required in-client.

**Checkpoint1 validation — writer execution,2/2 PASS on then-current source:**
- `lua5.1 tests/guide_probe.lua` — PASS150/150 pure foundation cases, exit0.
- `luac5.1 -p CraftArmy_GuideProbe/Core.lua CraftArmy_GuideProbe/Capture.lua CraftArmy_GuideProbe/SelfTests.lua`
  — PASS, exit0. Commands.lua intentionally absent at this checkpoint.
- Initial run: Lua134/139 FAIL (optional absent raw-access zero-return bug; three unsafe-order
  fixture argument setup errors; model table-budget expectation), syntax PASS. Corrected those
  issues without raising budgets/reducing coverage; expanded foundation148/148 PASS, then added
  two secret-safety cases for final150/150 PASS. All three syntax invocations passed. No
  remaining failed/incomplete checkpoint check; these are injected/local results, NOT client proof.
- Separate writer read-only preflight1/1 and post-source preservation/scope/UTF-8/whitespace1/1
  PASS:227protected files at actual dirty baseline, normalized TASKS, HEAD/index unchanged;
  exactly four owned new files, other four targets absent. No artifacts or Git mutations.
- PRIMARY-reported preflight3/3 PASS remains attributed to PRIMARY: dashboard/docs165Markdown/
  882links/eight diagnostic hashes, diagnostic structure, protected/contract/HEAD/index/absence.
- At checkpoint1 the final six-group task3 set/command/UI/event coverage was UNRUN; that
  staged limitation is now resolved by task3 below, not retroactively called checkpoint1 PASS.
  Native/API/permission/performance behavior remains UNVERIFIED; install/live/WoW tests UNRUN.

**Source/schema notes:** pinned G01 S1/S2/S5 read publicly as needed; nested variable reagent/
quantity and order reagentInfo/reward projections follow those declarations. Initial guessed
CraftingOrderTypesDocumentation.lua URL returned404; resolved to G01's actual S5
CraftingOrderUISharedDocumentation.lua. No denial bypass, third-party code import or changed
frozen G01 evidence. Missing optional data is unknown/unsupported, never an invented stub.

**Historical checkpoint1 candidate SHA256 (before task3 edits):**
- Core.lua: `d9046af4ee5e5ce2bdbfa2dd06c5af7baec84f10abb37a3af2634bb5adedefec`
- Capture.lua: `7294f90b07cf6f10d3fd81aa94843d7e6bf6d16c9e64c8b46f6fe2c3b6798ba4`
- SelfTests.lua: `27b4e5920c36efcc9d1be7fad5b66cbe459a51fed8af8ac8bb7c471a87c039c1`
- tests/guide_probe.lua: `723a66281e22dce4e147386ee1b4be46823b30a1233623301cfe5e97d31c23d9`
- Sorted four-file `path+NUL+SHA256+LF` manifest:
  `faa8eaf8b0d5755c62f83b2bd43a0d9e2b950f3c71f04b0e52d1cafab6663183`.
  Protected manifest remains `44fb4a94b9770ec1cc40a9a3f5c8f32d25d7f84b5a6fdeb3ad442af8b283a3d3`;
  normalized TASKS `420ea1d1519665d16bd1f9e84ff9e0e892f9edf1c2d898d4396887a0edb1e4a3`;
  HEAD `387d2d1d062fca55685c8269d5527143dde271d1`, baseline index unchanged.

PRIMARY checkpoint comparison PASS: actual four-file manifest and227protected identities,
normalized TASKS, HEAD/index and exact new-file scope match recorded checkpoint evidence;
revalidated again before task3 resume. No PRIMARY Lua rerun or native claim at this checkpoint.

**Checkpoint2 done — writer task3:** all eight new manifest paths now exist. Added exact dev-only
TOC, lazy guarded slash/native copy controller, applicable-event invalidation, cancellable frame
selftest scheduler, read-only stdlib checker and `docs/guides/guide-probe-validation.md` covering
all commands/reads/projections/budgets/privacy/evidence/future-native gates. Retained all150
foundation cases, expanded to268 pure cases with strict parsing, UI/copy/close/Esc, every
applicable invalidation, stale/reentrant frame/UI/API/clock/runner callbacks, publication fences,
unknown event-registration failure, complete export envelope bounds and forbidden-call spies.
The local runner also protects all four chunks with load-time global/table spies; only lazy
slash registration is allowed. No source outside the eight new files changed.

Core/capture refinements: key-string cap, root-merged latest-attempt JSON so nested variable
reagent data stays within depth8 including metadata, and a guarded/timed progress observer
BEFORE publication (including the last unit) so callback failure/drift cannot replace success.
No raised budgets, weakened suite or guessed operation allocation. Selftest is many bounded
fixture slices, not a single512unit observation; each underlying capture keeps the same caps.
Native methods/registration/quality/output/permission behavior is still unverified. Runtime
registration must explicitly return true; unknown/throw/rejection stops incomplete.

**Checkpoint2 validation — writer execution, all six required final groups6/6 PASS, exit0:**
1. `python3 tools/check_diagnostics.py` — PASS;9 required files/exact diagnostic TOC/naming.
2. `python3 tools/check_dashboard.py` — PASS;166Markdown/884local links/anchors; eight frozen
   diagnostic hashes unchanged. Structural only, no production Lua/crash-triage execution.
3. `python3 tools/check_guide_probe.py` — PASS; exact dev-only TOC/order/no persistence/deps,
   eight owned files UTF-8/EOF/whitespace,227protected identities, frozen baseline body,
   normalized contract, tracked paths/HEAD/index and production TOC isolation. It uses stdlib
   Git-index parsing, no shell/download/addon import/execution or output artifacts. Source
   isolation only: no release archive exists or was built/checked.
4. `lua5.1 tests/guide_probe.lua` — PASS268/268 complete pure fixtures (including all150
   foundation cases), not mocked evidence of target-client API behavior or performance.
5. `luac5.1 -p CraftArmy_GuideProbe/Core.lua CraftArmy_GuideProbe/Capture.lua CraftArmy_GuideProbe/SelfTests.lua CraftArmy_GuideProbe/Commands.lua`
   — PASS; all four modules parsed.
6. `git diff --check -- TASKS.md CraftArmy_GuideProbe tests/guide_probe.lua tools/check_guide_probe.py docs/guides/guide-probe-validation.md`
   — PASS; untracked file formatting additionally covered by group3, no staging.

**Earlier task3 results/fixes:** interim fixture/syntax run PASS249/249 and syntax; after
export-depth/publication/coverage additions first six-group run PASS5/6, with267/267 Lua and
syntax PASS. New checker falsely applied its private-path rule to a historical protected TASKS
reference; restricted that content scan to the writer-owned run-state body while keeping full
scans of all eight new files and ALL immutable/baseline checks. No historical bytes changed.
Added unknown-registration regression (total268), reran all six groups6/6 PASS. No remaining
failed/incomplete/unrun required local group. Full receipts/limits are in the new validation
guide. Subsequent receipt/run-state-only bookkeeping is checked with runtime source unchanged.

Separate writer resume preflight1/1 and final read-only scope/identity comparison1/1 PASS:
checkpoint1 source identity verified before edits; exactly eight owned new paths plus the two
pre-existing guide docs now untracked;227protected files/normalized TASKS/HEAD/index unchanged.
No artifacts, install, package, game/Auctionator calls, private-data inspection or Git mutation.
PRIMARY preflight/checkpoint results above remain PRIMARY-attributed. Prior G01 reviewer shell
denial remains historical, not retried or relabelled independent executable evidence.

**Historical frozen checkpoint2 candidate SHA256 — all eight paths, relative to actual dirty baseline:**
- CraftArmy_GuideProbe/CraftArmy_GuideProbe.toc:
  `84c62464837284dc1784acdfb91779b836f8a021bdf19189185200cc05dff18f`
- CraftArmy_GuideProbe/Core.lua:
  `be6d8db18ac04f13519fe9a6cb0e168b938ed6ae37b22f07f8bea70d367fe5ce`
- CraftArmy_GuideProbe/Capture.lua:
  `2132ba7dcf81cc1238332af9bc4e4df6a31dd4ff5d9bf145c14f7b8a9d2d2f25`
- CraftArmy_GuideProbe/SelfTests.lua:
  `67afc52f562e8609b3fb8da95d2bf169adb2c981ec7131f868f1e7e93eddbb23`
- CraftArmy_GuideProbe/Commands.lua:
  `57036d68b970e4ea1ba079bfd90926fc163c9e7b15ddd74d346293a0f31b076d`
- tests/guide_probe.lua:
  `e8095376930aa66d92234642c51758e31fad83ad4249f1b95d51417d91ca5947`
- tools/check_guide_probe.py:
  `6c2c1419eb296cbf284107ac9d58d330a449bace52a35dec17d7ebc9d6ef1d3c`
- docs/guides/guide-probe-validation.md:
  `9f062cf2f1e0b784e74d2f327524f1159aaa5fa1d40d8429d1dc25ab6cb07bf9`
- Sorted eight-file `path+NUL+SHA256+LF` manifest:
  `ff3049416cb66e077b7b5aefa52f140cc85594fb378d03112ab550c8966d4062`.
  Protected manifest/normalized TASKS/HEAD/index remain the frozen baseline identities above.

**Independent task4 review2026-11-30 — COMPLETE review, CHANGES REQUIRED (verifier):**
Full eight-file checkpoint2 candidate `ff3049416cb66e077b7b5aefa52f140cc85594fb378d03112ab550c8966d4062`
and GP01 run-state delta reviewed against actual dirty baseline. Independent static reads of
contract/design/code/fixtures/checker/docs and pinned declarations; independent executable
checks NOT RUN, respecting prior denial. Writer6/6/268fixtures and PRIMARY structural/identity
evidence remain separately attributed, not independent execution. No reviewer edits/native tests.
- R1 MEDIUM/BLOCKING, Capture.lua388–399: final clock after final guard can mutate same-owner
  combat/GUID/source (including through secret callback) and publish without renewed context
  validation. Correct publication fence and misleading no-intervening-callback comment; add
  late-clock/secret drift regressions with retained success remaining intact and INCOMPLETE.
- R2 MEDIUM/BLOCKING, Commands.lua127–132/251–264 and Capture.lua405–432: fallible controller
  preflight occurs before capture.Start; combat/clock/window failure updates controller state
  but capture.Cancel has no active attempt, so Export latestAttempt wrongly stays previous
  complete capture. Record sanitized observation attempt before fallible preflight, without
  reads or replacing retained success. Test combat/missing clock/UI preflight failure after a
  success; new failed request must appear as incomplete while old observed capture remains.
PRIMARY persists these findings before correction dispatch. No design expansion authorized.

**Correction checkpoint outcome (writer):** R2 pure request/job initialization now precedes
fallible detach/combat/clock/window preflight. Failure cancels/exports that new incomplete
attempt, never the preceding complete attempt; the old coherent capture/time remain intact.
Latest-attempt metadata adds only a bounded request label derived from validated verb/ID/
explicit Warband inputs, not raw slash text. The five attempt fields plus one root field fit
the unchanged six-field reserve inside512fields/64KiB. No collection/effect, budget increase,
API guess or production change. Corrected the misleading final callback-free comment for R1,
but did NOT claim its publication defect fixed. R1 requires the decision above.

Retained all268 existing cases and added12: six R1 late-clock/secret same-owner combat/GUID/
source regressions (all RED), and six passing R2 regressions for retained success followed by
combat/missing clock/window Show/detach failure, initial CreateFrame failure and reentrant
preflight replacement. Since the private UI is cached after success, the retained-success UI
test targets reachable Show preflight; first construction failure is tested separately without
inventing UI reconstruction. All268 old cases and six R2 cases pass; no suite reduction.

**Correction validation — all six exact required commands executed after inspection;5/6 PASS:**
1. `python3 tools/check_diagnostics.py` — PASS, exit0; diagnostic structure only.
2. `python3 tools/check_dashboard.py` — PASS, exit0;166Markdown/884links/eight diagnostic hashes.
3. `python3 tools/check_guide_probe.py` — PASS, exit0; dev-only structure, formatting,227protected
   dirty-baseline identities, frozen baseline body, normalized TASKS, tracked paths/HEAD/index.
4. `lua5.1 tests/guide_probe.lua` — FAIL, exit1;274/280 passed. Exactly six R1 cases fail
   `complete != incomplete`: final clock and final clock-secret callback, each with same-owner
   combat/GUID/source drift after prior success. These genuine REDs preserve the unresolved
   defect as evidence, not native/API proof, expected PASS, waiver or a complete correction.
5. `luac5.1 -p CraftArmy_GuideProbe/Core.lua CraftArmy_GuideProbe/Capture.lua CraftArmy_GuideProbe/SelfTests.lua CraftArmy_GuideProbe/Commands.lua`
   — PASS, exit0.
6. `git diff --check -- TASKS.md CraftArmy_GuideProbe tests/guide_probe.lua tools/check_guide_probe.py docs/guides/guide-probe-validation.md`
   — PASS, exit0; owned untracked formatting additionally covered by group3, without staging.
No incomplete/timing-stopped/unrun local group. Later receipt/doc/state-only edits rechecked
with groups2/3/6; runtime source and the RED suite are unchanged. R2 is writer-tested, not
independently verified or accepted; historical review CHANGES REQUIRED remains intact.

Writer correction preflight1/1 PASS: exact starting checkpoint2 eight-file manifest,227protected
dirty-baseline identities, normalized contract, exact untracked scope, HEAD/index revalidated
before edits. Post-source/doc supplemental scope/identity1/1 PASS with the same protection.
Only Core/Capture/Commands/SelfTests/new validation doc and this run-state body changed during
this correction. TOC/local runner/checker unchanged. No artifacts/Git mutation/live/API calls.
Post-bookkeeping groups2/3/6 PASS. An auxiliary read-only receipt-parser assertion initially
failed because its path regex also matched the aggregate manifest-label line (not a file or
candidate mismatch). Restricting it to owned-path prefixes gave PASS: all eight recorded hashes
and exact untracked scope match; runtime source unchanged. No source/test correction or waived
check resulted from that auxiliary harness fix; the six R1 failures remain unresolved.

**Historical PARTIAL correction candidate SHA256 — then NOT ready for acceptance/re-review as fixed:**
- CraftArmy_GuideProbe/CraftArmy_GuideProbe.toc:
  `84c62464837284dc1784acdfb91779b836f8a021bdf19189185200cc05dff18f`
- CraftArmy_GuideProbe/Core.lua:
  `72a6a2918a2198452c910b64737c21d700779e255fc92c05735545c65a6ad66f`
- CraftArmy_GuideProbe/Capture.lua:
  `7992834f57a6c13fb32034ac1e437a451b5aa9869d1374b093ce05dd10ec73f1`
- CraftArmy_GuideProbe/SelfTests.lua:
  `0c1d0f006c75826736968e4fe6dbefc9fae21957822f80c7058974ccb2f83199`
- CraftArmy_GuideProbe/Commands.lua:
  `a0aa362ed71787b41bd63837f63be5ca944b562bc05ed690eefad0fe8013f842`
- tests/guide_probe.lua:
  `e8095376930aa66d92234642c51758e31fad83ad4249f1b95d51417d91ca5947`
- tools/check_guide_probe.py:
  `6c2c1419eb296cbf284107ac9d58d330a449bace52a35dec17d7ebc9d6ef1d3c`
- docs/guides/guide-probe-validation.md:
  `a47c7c6d10405ad4fe10c72091b1d8d5cec1ebfad75cc13c68a6ad4fdd09e61a`
- Sorted eight-file `path+NUL+SHA256+LF` manifest:
  `9a005a11b09ec69b955f55000f9f7be504b81c1b4cdfaeaf42732486009d7852`.
  Protected/normalized TASKS/HEAD/index remain the frozen original baseline identities.

**Historical blocker/owner (now settled by approved GP01-A1):** PRIMARY must settle R1's closing context/timing callback boundary without
assuming an undeclared atomic provider, callback purity or an unapproved timing exception.
R1 source correction and full GREEN validation remain; only then same-verifier full-scope
re-review can close findings. Remaining:
task4 independent full read-only verification and task5 separate PRIMARY acceptance. Native/API/
permission/latency/route/content/export integration behavior UNVERIFIED; installation/native
checks, live actions, packaging/release/publication/Git operations remain UNRUN/unauthorized.
PRIMARY pre-review comparison PASS: eight-file manifest matches checkpoint2; independently
executed inspected `python3 tools/check_guide_probe.py` PASS (structural/227protected/contract/
HEAD/index/source isolation only). No PRIMARY fixture rerun yet. Platform-review applicability:
N/A for this candidate: no workflows/infrastructure/hosting/IAM/release tooling or behavior
changed; development-source isolation documentation/checking is not a package implementation.
**Historical PRIMARY proposal — subsequently approved by user below:** arbitrary silent
same-owner state mutation by every injected read/timing/secret callback makes an atomic
publication guarantee impossible with sequential reads: another final read can change an
earlier checked value, while a final timing read reopens the context gap. Merely appending
guards or clocks cannot settle this, and an always-incomplete probe is not the approved goal.
Propose explicitly trusting native read-only context/clock/secret primitives not to silently
mutate observed state within their calls; actual state changes/reentrant actions must invalidate
the job through the owned revision/epoch fence before publication. This is a contract/trust-
boundary clarification, not a claim the six RED cases pass or permission to silently replace
them. Fixture semantics/limits and exact closing fence must be specified after confirmation;
preserve the original failing-case evidence and all existing validation requirements. No
timing-limit increase, native acceptance, extra API or gameplay action is proposed. User may
instead retain the stricter requirement, in which case R1 remains blocked pending a demonstrable
atomic witness rather than a guessed fix. PRIMARY requests confirmation before any amendment.

<!-- GP01_A1_START -->
### GP01-A1 — Approved publication trust boundary and correction contract

User2026-11-30: “Yes, approved” to PRIMARY's proposed trust boundary. This task-specific
amendment supersedes only the stronger arbitrary-silent-callback-mutation interpretation of
GP01/R1. Original baseline, historical RED results and all other scope/operation gates stand.
Native read-only context, clock and secret-check primitives are trusted not to silently change
observed state within their calls. Actual state changes and reentrant actions must synchronously
invalidate/replace/cancel the owned job before publication. Arbitrary hooked/injected primitives
that silently mutate previously checked state without notification violate this provider contract;
the probe cannot certify their safety. This is an assumption, NOT target-client/API evidence.

Closing sequence: retain full timed work/progress/context qualification and the final monotonic
clock/secret checks; immediately before publication perform a callback-free check of the active
owner and relevant private revision witnesses against the job's qualified context. No injected
callback or yield may intervene between that closing local fence and the model/history/attempt
commit. Existing owner checks before/after every callback remain; notification/replacement from
the last clock, its secret check or any final context getter must stop INCOMPLETE, preserve
previous success and never retire a newer job. No new atomic native API or clock-purity probe.
Do not append an unmeasured final context read or waive the100ms/backward-clock checks.

Fixture amendment: retain all274 previously passing cases unchanged in intent. Preserve the
original six silent-mutation R1 scenarios and274/280 failure receipt as explicitly historical
quoted source/evidence in the owned validation document, not skipped/expected-PASS fixtures.
Revise those six active cases to notify Invalidate in the same callback as combat/GUID/source
mutation (combat / close for identity / profession scopes respectively), still targeting the
actual final clock and its secret callback, with INCOMPLETE/old-success assertions intact.
Add exact closing-boundary notification/replacement cases for final context getter/secret
callbacks and final-clock slow/backward results; retain all correctness/stress/forbidden/privacy
coverage and budget values. Announce that six scenarios change provider semantics under this
explicit approval; never claim the historical silent-mutation defect now passes unchanged.

Writer ownership remains the eight new paths plus ordinary GP01_RUN_STATE body. This A1 marker
body is PRIMARY-owned immutable contract despite its run-state location; writer must not edit
it. Extend the owned checker to enforce its exact PRIMARY-supplied SHA256 in addition to the
unchanged original baseline body,227protected manifest, normalized TASKS and HEAD/index checks.
All six final command groups must pass before SAME verifier full-scope re-review of all eight
files, R1/R2, this amendment and updated fixtures/docs. Separate PRIMARY acceptance follows;
no installation/native/gameplay/Auctionator/package/publication/Git authority is added.
<!-- GP01_A1_END -->

PRIMARY pre-resume verification: inspected original checker PASS; actual partial eight-file
manifest `9a005a11b09ec69b955f55000f9f7be504b81c1b4cdfaeaf42732486009d7852` and exact untracked
scope match writer receipt.227protected files/original normalized contract/baseline/HEAD/index
unchanged. No PRIMARY Lua rerun; historical5/6 groups/274of280 stays attributed to writer.
This is a task-specific contract clarification, not a production requirement/PLAN amendment.

**GP01-A1 writer delivery — correction pieces [x]R1 under A1, [x]R2 retained, local only:**
Full work/progress/context qualification and final monotonic clock/secret checks remain timed.
Immediately before private publication, a callback-free fence checks active ownership and
relevant inventory/profession/order revision witnesses against the qualified context. Recipe/
orders now explicitly hold their stock revision witness too. No injected callback or yield
intervenes between that fence and model/history/latest-attempt commit. No extra native read,
atomic API, clock-purity probe, unmeasured tail guard, budget increase or timing/backward-clock
waiver. R2 controller initialization/export behavior is unchanged from the partial correction.

This implements the explicitly APPROVED provider boundary: read-only context/clock/secret
primitives are trusted not to silently mutate prior observations; actual state/reentrant changes
must synchronously invalidate/cancel/replace before publication. Arbitrary silent-mutating
providers remain outside the amended contract. This is NOT native/API/atomicity evidence.

**Approved six-case semantic amendment/evidence:** all274 previously passing bodies remain
byte-for-byte unchanged. Six active R1 cases now notify Invalidate in the SAME callback as
combat/GUID/source mutation (combat/close/profession respectively) at the actual last clock
or its secret check; INCOMPLETE/old-success/time/privacy assertions remain. The exact original
silent-mutation six-case source AND274/280 RED receipt are quoted as historical evidence in
`docs/guides/guide-probe-validation.md`, not skipped, expected-PASS or relabelled GREEN unchanged.
Added23 cases: final context getter/result-secret notification/replacement for all four capture
kinds; final clock/secret replacement preserving newer owner; actual final slow/backward
samples for both clock providers; no provider callback after final secret in local commit.
Total303 active cases =274 unchanged +6 explicitly amended +23 new. Queue total remains five.

Owned checker additionally enforces exact immutable A1 body SHA256
`64d7e9af840beef917f40c1cc50333ca9ac6b4d3f3754f91f87c1d8487f4fff9` and its run-state location,
without changing/removing original baseline-body/normalized-contract/227protected/HEAD/index
or development-isolation checks. A1 body itself was not edited. Only Capture.lua, SelfTests.lua,
owned checker/new validation doc and ordinary run state changed in this A1 checkpoint.

**GP01-A1 writer validation —6/6 required groups PASS, all exit0, after script inspection:**
1. `python3 tools/check_diagnostics.py` — PASS;9 required diagnostic files/exact TOC/naming.
2. `python3 tools/check_dashboard.py` — PASS;166Markdown/884local links/anchors; eight diagnostic
   hashes unchanged. No production Lua or deferred crash-triage execution.
3. `python3 tools/check_guide_probe.py` — PASS; exact dev-only structure/formatting, immutable
   A1/original baseline,227protected dirty-baseline identities, normalized TASKS, tracked paths/
   HEAD/index. Source-isolation check only; no archive was built or checked.
4. `lua5.1 tests/guide_probe.lua` — PASS303/303 pure fixtures, full correctness/stress/privacy/
   forbidden-call/load-isolation coverage. Six scenarios have the approved provider-semantic
   change above; historical silent-mutation REDs are not claimed to pass unchanged.
5. `luac5.1 -p CraftArmy_GuideProbe/Core.lua CraftArmy_GuideProbe/Capture.lua CraftArmy_GuideProbe/SelfTests.lua CraftArmy_GuideProbe/Commands.lua`
   — PASS, all four modules parsed.
6. `git diff --check -- TASKS.md CraftArmy_GuideProbe tests/guide_probe.lua tools/check_guide_probe.py docs/guides/guide-probe-validation.md`
   — PASS; group3 also checks untracked-file UTF-8/EOF/whitespace, without staging.
No failed/incomplete/timing-stopped/unrun required group in this A1 series. Historical writer
5/6/274of280 and all original review findings/denial attribution above are preserved, not waived.
Post-receipt/state bookkeeping is rechecked with runtime source unchanged before return.

Writer A1 resume preflight1/1 PASS: starting eight-file manifest9a005a11..., exact untracked
scope, immutable A1,227protected/original normalized contract/HEAD/index before edits. Separate
historical-retention1/1 PASS: quoted original six-case body hash
`8c1937409cee007032b3f389b5cd5224d93a9b2e2ba96e5de101dd8283b93c3b` matches. Supplemental
inverse/scope/identity1/1 PASS: replacing only the amended/new fixture block in memory with
that quote exactly reconstructs prior SelfTests hash
`0c1d0f006c75826736968e4fe6dbefc9fae21957822f80c7058974ccb2f83199`, proving every other274
body unchanged; all227protected/A1/contract/HEAD/index and exact untracked scope still match.
No source/evidence reset, artifact, install, package, gameplay/Auctionator call or Git mutation.
PRIMARY pre-resume results and independent static CHANGES REQUIRED remain separately attributed;
independent commands NOT RUN under the prior denial. No denial bypass or independent PASS claimed.

**Frozen GP01-A1 candidate SHA256 — actual dirty baseline, all eight files:**
- CraftArmy_GuideProbe/CraftArmy_GuideProbe.toc:
  `84c62464837284dc1784acdfb91779b836f8a021bdf19189185200cc05dff18f`
- CraftArmy_GuideProbe/Core.lua:
  `72a6a2918a2198452c910b64737c21d700779e255fc92c05735545c65a6ad66f`
- CraftArmy_GuideProbe/Capture.lua:
  `c32ba4c5618095a0b647984bdb970eeb01d5f8ab2dbcb2f540326d0fe2a81b4c`
- CraftArmy_GuideProbe/SelfTests.lua:
  `cbad6a7679052bbe3f1532a30e46d4546620d85b316f7434b53b12cbc414c00f`
- CraftArmy_GuideProbe/Commands.lua:
  `a0aa362ed71787b41bd63837f63be5ca944b562bc05ed690eefad0fe8013f842`
- tests/guide_probe.lua:
  `e8095376930aa66d92234642c51758e31fad83ad4249f1b95d51417d91ca5947`
- tools/check_guide_probe.py:
  `c6ff92d707e9c5902fafa8ab82fb7291d5cafe69c56fcf036ee745392aca83f7`
- docs/guides/guide-probe-validation.md:
  `c926cdf5128665da79197215dd1c103a419b134c167f6de5a927b0e702fc3252`
- Sorted eight-file `path+NUL+SHA256+LF` manifest:
  `3332136a9532284c72783f7f48299fcd2b97cf08a0bc54e650110fec94137a3d`.
  Original protected manifest/normalized TASKS/HEAD/index and immutable A1 are unchanged.

**Current blockers/remaining:** no local GP01 blocker; all five pieces complete after approved
A1, SAME verifier STATIC PASS and separate PRIMARY local acceptance. Follow-on native gates
remain separate, not unfinished local task pieces or inferred approvals.
Native/client/API/output/rank/permission/latency behavior UNVERIFIED; install/live/native tests
and all gameplay/Auctionator/packaging/release/Git operations remain UNRUN/unauthorized.
PRIMARY pre-re-review freeze PASS: inspected updated checker and ran it successfully, verifying
immutable A1/original baseline/227protected/normalized contract/HEAD/index/source isolation.
Separately computed actual eight-file manifest3332136a9532284c72783f7f48299fcd2b97cf08a0bc54e650110fec94137a3d
and exact untracked scope; both match writer receipt. Reported3/5 and writer6/6/303fixtures.
No concurrent writer/check job; full candidate now frozen for SAME verifier re-review.
**Independent task4 full-scope re-review2026-11-30 — COMPLETE, STATIC PASS under approved A1:**
SAME verifier reviewed all eight files, GP01 run state/amendment and actual dirty-baseline
comparison at candidate3332136a9532284c72783f7f48299fcd2b97cf08a0bc54e650110fec94137a3d.
R1 CLOSED under explicit A1: timed qualification followed by callback-free owner/revision
fence; notification/replacement preserves prior success/newer ownership. Silent-mutating
providers stay outside approved boundary, not proven safe. R2 CLOSED: attempt initialization
before fallible preflight exports the new incomplete request while preserving prior success.
No further findings from full command/UI/scheduler/schema/privacy/retention/budget/fixture/
checker/documentation/development-isolation review. Platform review remains N/A as above.
Independent executable/end-of-review hash checks NOT RUN; prior denials respected. Writer
6/6/303fixtures and PRIMARY checker/candidate/protection comparisons remain separately
attributed. No reviewer edits/native/package validation. No static blocker under A1.
PRIMARY persists this PASS before task5; local acceptance still pending exact reviewed bytes.
**PRIMARY task5 acceptance2026-11-30 —6/6 required local groups PASS, all exit0:**
Scripts/runner/runtime modules inspected before execution. Exact commands are the six in the
immutable validation section above; independently executed by PRIMARY, not borrowed results:
1. Diagnostic checker PASS:9 required files/exact diagnostic TOC/naming; structural only.
2. Dashboard checker PASS:17 required files,166Markdown/884links/anchors, eight frozen diagnostic
   hashes unchanged; no production Lua/deferred crash investigation executed.
3. Guide-probe checker PASS: exact development-only structure/formatting/source isolation,
   immutable A1/original baseline/227protected identities/normalized TASKS/HEAD/index unchanged.
4. Full `lua5.1 tests/guide_probe.lua` PASS303/303 pure correctness/stress/privacy/forbidden/
   load-isolation fixtures.274 unchanged +6 explicitly A1-amended +23new; no native claim.
5. Four-module `luac5.1 -p` PASS.
6. Exact scoped `git diff --check` PASS; untracked formatting additionally checked by group3.
No failed/incomplete/timing-stopped/unrun required group in this PRIMARY acceptance series.
Post-check PRIMARY identity/scope comparison PASS: all eight reviewed file identities still
manifest3332136a9532284c72783f7f48299fcd2b97cf08a0bc54e650110fec94137a3d; exact untracked scope,
227protected/original normalized contract/A1/HEAD/index unchanged. Historical-six-source
retention and inverse reconstruction separately PASS: restoring the quoted original block
exactly recovers prior SelfTests SHA2560c1d0f006c75826736968e4fe6dbefc9fae21957822f80c7058974ccb2f83199,
proving the other274 bodies unchanged. No source/fixture/doc edits after static re-review.
Only ordinary TASKS run-state bookkeeping followed; writer-delivery documentation remains a
frozen receipt of its then-pending gates, not a competing current state. This run state governs.

PRIMARY accepts ONLY the reviewed development-only/session-only local implementation under
the explicit A1 provider trust/notification boundary. Historical silent-mutation REDs are not
claimed fixed under their old semantics; native API shapes/permissions/taint/UI/performance,
actual order/inventory/quality observations and production guide feasibility remain unverified.
Independent static PASS, independent executable NOT RUN, writer6/6 and PRIMARY6/6 retain
distinct attribution. Existing production/diagnostics and frozen evidence remain unchanged.

**User-reported manual installation follow-up:** user elected to install manually, then says
“CraftArmy Guide Probe does exist as an installed addon.” This confirms only reported addon
presence/visibility, not enabled/load/version parity, commands, captures or native API behavior.
No target installation path was accessed and no agent installation was performed. User now
reports client12.1.5.70961 and probe enabled/version0.1.0-dev, matching the source target/version.
This is user-reported metadata, not installed file identity or command/API compatibility proof.
At installation confirmation no capture result was reported. User subsequently answered “Yes, approved” to starting focused
read-only checks, beginning with one Inscription context capture. This authorizes user-run
observations on their reported client12.1.5.70961/probe0.1.0-dev, not agent installation or
gameplay/resource/Auctionator mutations, production implementation, packaging or Git work.

**Focused native checklist — separate from completed local GP01 five-piece queue:**
User-visible total5, all category TESTING;4/5 focused PASS,0failed/1incomplete/0unrun groups.
Piece3 PASS is CLOSED-BANK capture only; its ordinary bank-open comparison subcheck remains
UNRUN, not silently counted complete or used to certify personal-bank stock/freshness.
1. DONE/FOCUSED PASS — user-supplied own ready Inscription context export below. Accepted only
   for this supplied ready-state capture/export; unsafe/closed variants not exercised or inferred.
2. DONE/FOCUSED PASS — user-supplied recipe1230017 capture below; matching recipe/schematic,
   learned state/output/reagent ranks observed. No craft, route, permission or reward acceptance.
3. DONE/FOCUSED CLOSED-BANK PASS — item245807 user-supplied capture below; personal-bank-open
   comparison UNRUN. Warband NOT opted in; no stock deductions/usability/freshness/absence claim.
4. INCOMPLETE/PAUSED — user order attempt exhausted512unit budget; no order model published.
   No retry/limit increase/reduced coverage/request/claim authorized; order data remains unknown.
5. DONE/FOCUSED REPORTED-OUTCOME PASS — failure-retention/Esc/reopen/preserved-time plus reported
   incomplete recipe following requested cancellation and working Close button. Exact cancellation
   reason token was not supplied; no claim of independently verified cancellation cause. Do not
   repeat accepted dashboard checks or require full native selftest. Unavailable cases stay UNRUN;
   failure/timing cutoff stays INCOMPLETE. Task completion must not imply broad API acceptance.
Run serially, one focused request/result checkpoint at a time. Unknown/unavailable/failed
required data blocks dependent selections; do not invent success, raise limits or ask for
broad dumps. No universal/native performance/API acceptance follows from a focused result.

**USER-NATIVE context evidence — exact supplied export:**
```json
{"latestAttempt":{"status":"complete","kind":"context","request":"context","units":46},"auctionator":{"loaded":true,"loadedOrLoading":true,"methods":{"ConvertFromSearchString":true,"ConvertToSearchString":true,"CreateShoppingList":true,"GetShoppingListItems":true},"namespacePresent":true,"usability":"unknown; no API invoked","v1Present":true,"version":"357"},"build":"70961","collection":"complete","dataCompleteness":"not certified","developmentOnly":true,"interface":120105,"kind":"context","locale":"enUS","observedTime":1795995095,"player":"current player","probeVersion":"0.1.0-dev","profession":{"child":2913,"config":37461002,"expansion":11,"learnedPrimary":true,"parent":773,"profession":13,"sourceCounter":1,"staged":false,"visible":true},"schema":1,"source":"manual session observation; native behavior unverified","version":"12.1.5"}
```
PRIMARY assessment: focused ready-context capture/export PASS; latestAttempt and capture agree,
matching build70961/interface120105/probe0.1.0-dev, visible learned-primary Inscription child2913/
parent773/profession13/expansion11, sourceCounter1/config37461002/staged false. Auctionator357
reports loaded/API.v1/four method presence only; usability/permissions/list replacement remain
unknown and no invocation is inferred.46 scheduled units is not latency/performance evidence.
ObservedTime retained exactly as supplied; no fresh timestamp relabelling. This user-supplied
report is not independently observed game access, full installed-source identity or validation
of linked/guild/NPC/closed/unsafe rejection. No further context capture is required now.

**USER-NATIVE recipe evidence — supplied JSON body (outer conversational quotation marks omitted):**
```json
{"latestAttempt":{"status":"complete","kind":"recipe","request":"recipe 1230017","units":362},"build":"70961","collection":"complete","dataCompleteness":"not certified","developmentOnly":true,"firstCraftAPI":false,"info":{"canSkillUp":false,"craftable":true,"disabled":false,"firstCraft":false,"isDummyRecipe":false,"isEnchantingRecipe":false,"isGatheringRecipe":false,"isRecraft":false,"isSalvageRecipe":false,"learned":true,"maxTrivialLevel":30,"nextRecipeID":"unknown","numSkillUps":1,"previousRecipeID":"unknown","recipeID":1230017,"skillLineAbilityID":52501},"interface":120105,"kind":"recipe","locale":"enUS","observedTime":1795995204,"operationPreview":"not collected","player":"current player","probeVersion":"0.1.0-dev","profession":{"child":2913,"config":37461002,"expansion":11,"learnedPrimary":true,"parent":773,"profession":13,"sourceCounter":1,"staged":false,"visible":true},"requestedID":1230017,"requirements":{"1":{"met":false,"ordinal":1}},"rewardAndFutureSkillGain":"unknown","schema":1,"schematic":{"hasCraftingOperationInfo":true,"isRecraft":false,"outputItemID":245801,"quantityMax":2,"quantityMin":2,"recipeID":1230017,"recipeType":1,"slots":{"1":{"dataSlotIndex":1,"dataSlotType":1,"hiddenInCraftingForm":false,"orderSource":0,"quantityRequired":3,"reagentType":1,"reagents":{"1":{"currencyID":"unknown","itemID":245882,"quality":"unknown"}},"required":true,"slotIndex":1,"variableQuantities":{}},"2":{"dataSlotIndex":1,"dataSlotType":2,"hiddenInCraftingForm":false,"orderSource":0,"quantityRequired":20,"reagentType":1,"reagents":{"1":{"currencyID":"unknown","itemID":245807,"quality":1},"2":{"currencyID":"unknown","itemID":245808,"quality":2}},"required":true,"slotIndex":2,"variableQuantities":{}},"3":{"dataSlotIndex":2,"dataSlotType":2,"hiddenInCraftingForm":false,"orderSource":0,"quantityRequired":10,"reagentType":1,"reagents":{"1":{"currencyID":"unknown","itemID":245865,"quality":1},"2":{"currencyID":"unknown","itemID":245864,"quality":2}},"required":true,"slotIndex":3,"variableQuantities":{}},"4":{"dataSlotIndex":3,"dataSlotType":2,"hiddenInCraftingForm":false,"orderSource":0,"quantityRequired":5,"reagentType":1,"reagents":{"1":{"currencyID":"unknown","itemID":245867,"quality":1},"2":{"currencyID":"unknown","itemID":245866,"quality":2}},"required":true,"slotIndex":4,"variableQuantities":{}},"5":{"dataSlotIndex":4,"dataSlotType":2,"hiddenInCraftingForm":false,"orderSource":0,"quantityRequired":1,"reagentType":2,"reagents":{"1":{"currencyID":"unknown","itemID":246447,"quality":"unknown"},"2":{"currencyID":"unknown","itemID":246448,"quality":"unknown"},"3":{"currencyID":"unknown","itemID":246449,"quality":"unknown"},"4":{"currencyID":"unknown","itemID":246450,"quality":"unknown"},"5":{"currencyID":"unknown","itemID":247719,"quality":"unknown"},"6":{"currencyID":"unknown","itemID":247724,"quality":"unknown"},"7":{"currencyID":"unknown","itemID":247725,"quality":"unknown"},"8":{"currencyID":"unknown","itemID":247726,"quality":"unknown"},"9":{"currencyID":"unknown","itemID":260630,"quality":"unknown"},"10":{"currencyID":"unknown","itemID":247788,"quality":"unknown"}},"required":false,"slotIndex":5,"variableQuantities":{}}}},"source":"manual session observation; native behavior unverified","version":"12.1.5"}
```
PRIMARY assessment: focused single-recipe capture/export PASS, not route/native crafting
acceptance. Matching requested/info/schematic1230017; learned true; output item245801 quantity
min=max2. Required slot quantities3/20/10/5; alternatives/ranks preserved separately. Item245807
rank1 and245808 rank2 are alternatives in slot2, not additive requirements; same distinction
for slots3/4. Slot5 optional, not required shopping stock. Unknown quality for245882/optional
choices remains unknown, not N/A or inferred rank. Both firstCraft flags false; canSkillUp false
with numSkillUps1/maxTrivialLevel30 retained as distinct raw fields, not future skill guarantee.
craftable true alongside requirements[1].met false is an unresolved API-semantic observation,
not permission to craft or grounds to overwrite either value. No operation preview or reward
credit. Stable source/config tuple across the supplied captures does not prove universal drift
handling.362units is scheduled work count, not timing/FPS evidence.

User asks whether the visible window already contains export data. PRIMARY inspected current
Commands.lua: drive calls display on job termination, display fills copy box with capture.Export;
explicit export just shows/repopulates/focuses/highlights it, without collection. Thus ordinary
completed captures can be copied directly; do not require redundant export commands. This code
fact is not inferred acceptance of native selection/Esc/retention checks (piece5 still UNRUN).

**USER-NATIVE inventory evidence — supplied JSON body (outer conversational quotation marks omitted):**
```json
{"latestAttempt":{"status":"complete","kind":"inventory","request":"inventory 245807","units":35},"bank":{"Character":{"bankType":0,"canUse":false,"canView":false}},"build":"70961","collection":"complete","countSemantics":"overlapping inclusive counts; never add or deduct","counts":{"bags":0,"personalInclusive":0,"warbandInclusive":"not collected"},"dataCompleteness":"not certified","developmentOnly":true,"interface":120105,"kind":"inventory","locale":"enUS","observedTime":1795995365,"player":"current player","probeVersion":"0.1.0-dev","requestedID":245807,"schema":1,"source":"manual session observation; native behavior unverified","stockFreshness":"unknown","stockUsability":"unknown","version":"12.1.5"}
```
User explicitly reports no bank window open; only the Inscription window was open. PRIMARY
assessment: focused closed-bank capture/export PASS; requested/latestAttempt agree, bags0 and
personalInclusive0 are API observations, not independent manual inventory confirmation or proof
that the personal bank is empty. Runtime Character bankType0 is valid observed enum, not missing
data; canView=false/canUse=false accurately retained as reported and consistent with closed UI,
not a universal banking-capability judgment. Stock freshness/usability remain unknown, Warband
explicitly not collected.35units not performance evidence. No bank trip, stock movement, extra
capture or Warband opt-in requested. Bank-open comparison stays UNRUN until ordinary bank use.

**USER-NATIVE order-attempt evidence — exact supplied export:**
```json
{"latestAttempt":{"status":"incomplete","kind":"orders","request":"orders","units":512,"reason":"unit_budget"},"bank":{"Character":{"bankType":0,"canUse":false,"canView":false}},"build":"70961","collection":"complete","countSemantics":"overlapping inclusive counts; never add or deduct","counts":{"bags":0,"personalInclusive":0,"warbandInclusive":"not collected"},"dataCompleteness":"not certified","developmentOnly":true,"interface":120105,"kind":"inventory","locale":"enUS","observedTime":1795995365,"player":"current player","probeVersion":"0.1.0-dev","requestedID":245807,"schema":1,"source":"manual session observation; native behavior unverified","stockFreshness":"unknown","stockUsability":"unknown","version":"12.1.5"}
```
PRIMARY assessment: order capture INCOMPLETE, stopped at512scheduled units/unit_budget, not
timing_budget or a successful order capture. Root collection=complete/kind=inventory refer
to the retained previous inventory success, not the latest order request. Inventory245807/
observedTime1795995365/counts preserved unchanged: focused native evidence of fail-retention
subcheck only. No partial order data exported, order count/cache shape/rewards/provenance and
reason for exhausting this workload beyond the explicit cap remain unknown. Do not infer a
large cache count or duration from512units. No special retry, limit raise, coverage reduction,
server request or new source correction authorized by this feedback. Local GP01 acceptance
stands with this newly observed native order-coverage limitation open.

**USER-NATIVE piece5 control feedback:** user confirms Esc closes the probe window and
`/cagprobe export` reopens it showing the previous incomplete order attempt with observedTime
1795995365. PRIMARY accepts only these focused Esc/reopen/preserved-time subchecks; no duplicate
export, repeat Esc/reopen, broad keyboard/UI acceptance or active-job cancellation is inferred.
At that checkpoint no Close-button result was reported; piece5 then remained in progress.

**Previously issued native procedure — remaining piece5 controls:** out of combat in own normal
Midnight Inscription recipe tab, start `/cagprobe recipe 1230017` and immediately issue
`/cagprobe cancel` while it is running. Report status/reason and whether old inventory245807/
observedTime1795995365 remains; no duplicate full export needed. If recipe completes before
cancel, report that rather than repeat or invent a cancellation PASS. This is one bounded
cancellation procedure, not a second request to revalidate recipe correctness. Then use the
probe's Close button and report whether it closes; do not require another export reopen.

**USER-NATIVE final controls feedback:** user reports status “incomplete”, kind “recipe” and
last coherent observedTime1795995365 in response to the requested start/cancel procedure;
also explicitly confirms the Close button correctly closes the window. PRIMARY accepts the
focused reported incomplete-attempt/retained-time/Close outcomes along with prior Esc/reopen.
User did not supply a cancellation reason token or full export; do not invent reason=cancelled,
unreported timing, hidden callbacks or broad API safety. No additional dump/retry requested.

**Focused native checkpoint outcome:**4of5 groups have focused reported-outcome acceptance;
orders remain INCOMPLETE, not PASS or confirmed absence. Bank-open comparison remains UNRUN,
Warband not opted in, unsafe context variants not tested; no broad native/API/performance or
production guide acceptance. Keep local5/5/source/review receipts distinct from native4PASS/
1INCOMPLETE. No more gameplay observations needed at this stop.

### GP01-I1 — Approved read-only order-budget investigation

User instruction: “Do the investigation”, following the proposed bounded read-only work-
accounting investigation. PRIMARY owns this three-piece investigation; no implementation
writer or source correction is authorized. Compare frozen GP01-A1 source candidate
3332136a9532284c72783f7f48299fcd2b97cf08a0bc54e650110fec94137a3d and supplied native order
attempt512/unit_budget with retained inventory evidence above. Do not infer cache contents.

**Scope/files:** inspect Core/Capture/Commands/SelfTests/runner and current validation evidence;
no source/fixture/checker/PLAN/README/AGENTS/evidence edits. Persist contract/findings/results
only in ordinary GP01_RUN_STATE body, never immutable A1/baseline/outside-run-state text.
No new files, installed-path/runtime-data reads, network/game calls or child agents. Isolated
in-memory Lua5.1 analysis of inspected probe modules with synthetic injected fakes is allowed
to count exact yields/encoding work under UNCHANGED caps; use stdin, no output artifacts or
source rewrites. Do not execute production addon/old crash investigation. Inspector commands
are read-only fingerprint/format checks. This permission does not bypass prior independent
reviewer executable denials; PRIMARY analysis stays separately attributed.

**Serial three-piece queue:** [x]1 Planning — scope/authority prepared; [x]2 Review — trace
budget and reproduce synthetic workload thresholds/stages; [x]3 Documentation — record source
references, checks/limits, proven findings versus unknown native workload, and next proposal.
No source implementation, budget raising, field/order/fixture coverage reduction, filtering,
new in-game request/retry, gameplay/Auctionator action, installation/package or Git mutations.

**Validation/report:** inspected source identity/protected baseline checks before/after;
record exact synthetic scenarios/counts/failure stages and native-evidence limitations, not
mock/native performance. Preserve report data/privacy; no raw cached orders or secrets read.
Finish with original source identities unchanged and scoped TASKS formatting check; no full
correctness-suite rerun needed for a no-source-change investigation. Findings may propose a
bounded fix, not authorize it. If tracing cannot distinguish stages, report that limit.

**I1 run state:**3/3 COMPLETE — PRIMARY read-only investigation, no implementation. Source
candidate remains3332136a9532284c72783f7f48299fcd2b97cf08a0bc54e650110fec94137a3d. No native
retry requested/performed or timing/model/unit limit changed. Findings below do not turn the
previous INCOMPLETE order attempt into PASS, nor authorize a source correction.

**I1 findings — source-backed, PRIMARY analysis:**
- Capture.lua149–167/169–194 yields for each read, projected scalar and list-validation/visit
  step; Core.lua38–81 then yields AGAIN per serialized scalar/table node. Capture.lua370–395
  charges one scheduled unit per coroutine resume and caps the whole capture at512. Units
  are not API call counts, elapsed milliseconds or order counts. Context guards are extra
  bounded read envelopes inside those units; they affect work, not the unit counter directly.
- Capture.lua288–295 reads cached crafter entries, fully projects them, THEN reads claimed
  order and projects it separately, THEN run346–349 serializes the entire model. These phases
  share the same512unit allowance. Claimed/cached observations are deliberately not deduplicated
  by guessed identities. No server-wait/retry loop or order request exists in this path.
- The model's own caps are different:20cached entries and506model fields plus6reserved export
  fields (512total),64KiB including reserve,128entries/table/depth8/string1024. A model can fit
  those caps but still exhaust the finer-grained scheduled-unit limit. Existing SelfTests.lua
  369–371 already expects a20sample-order workload to stop unit_budget; it tests safe stopping,
  not successful20order throughput. This investigation does not change that regression.
- Capture.lua351–354/437–448 discards an incomplete candidate, preserves coherent success and
  merges the failed attempt metadata into its export. Supplied native orders512/unit_budget
  with retained inventory245807/time1795995365 matches that safe-failure behavior. It does NOT
  locate the failing phase: latestAttempt exposes no projection/encoding stage or cache count.

**I1 quantitative accounting — synthetic regular shapes, not native cache observations:**
For n cached orders each with r reagent rows and w reward rows, no claimed order, the current
schema requires `U =39 + n*(34 +19*r +9*w)` scheduled resumes to complete, provided no other
guard/model limit stops earlier. A separately returned claimed order of the same shape adds
`31 +19*r +9*w`. Raw optional values are still projected/encoded as unknown where absent;
they do not remove schema fields/work. This formula describes these uniform injected fixtures,
not malformed/sparse/native data in general. For mixed valid rows, the same per-row additions
can be summed; no native row counts were available to substitute.

Breakdown: empty ordered-cache/no-claimed envelope is5captured reads (three environment plus
two cache reads),1empty top-list validation yield,32serialized node yields and1initial resume
=39units. Each cached order adds13scalar projections,4list scan/visit yields and17serialized
nodes; each reagent adds7projections/2list yields/10nodes; each reward adds3/2/4. Claimed data
avoids2top-list yields and replaces one unknown scalar (hence per-row cached cost minus3).
With no claimed data, model fields are `31 + n*(17 +10*r +4*w)`; claimed adds
`16 +10*r +4*w`. Six export-reserve fields stay inside the unchanged512total field cap.

| Injected shape (n/r/w; claimed) | Full units required by formula | Actual unchanged-cap result | Model fields |
| --- | ---: | --- | ---: |
| 0/0/0; no | 39 | COMPLETE39 | 31 |
| 13/0/0; no | 481 | COMPLETE481 | 252 |
| 14/0/0; no | 515 | INCOMPLETE512, encoding | 269 |
| 20/0/0; no | 719 | INCOMPLETE512, encoding | 371 |
| 6/1/2; no | 465 | COMPLETE465 | 241 |
| 7/1/2; no | 536 | INCOMPLETE512, encoding | 276 |
| 3/4/2; no | 423 | COMPLETE423 | 226 |
| 4/4/2; no | 551 | INCOMPLETE512, encoding | 291 |
| 5/1/2; yes | 462 | COMPLETE462 | 240 |
| 6/1/2; yes | 533 | INCOMPLETE512, encoding | 275 |
| 1/16/15; no | 512 | COMPLETE512 | 268 |
| 1/17/13; no | 513 | INCOMPLETE512, encoding | 270 |

Required totals beyond512 above are source-derived predictions, NOT uncapped executions:
the actual module always stops at512. In the7/1/2 case,512charged/yielded steps comprise5reads,
182projections,71list steps and254encoding nodes; complete encoding would require277nodes.
In20/1/2 exploratory profiling, work stops BEFORE claimed-order read/encoding. Thus either
projection or serialization can exhaust the same cap; the native packet cannot distinguish.
21cached entries stops orders_truncated26units in these fakes, before any claimed read, not
the unit budget. No fixed native count can be inferred from a512unit failure.

**I1 checks — PRIMARY only, isolated fakes and read-only commands:**
1. Inspected `python3 tools/check_guide_probe.py` preflight PASS: original baseline/A1/
   227protected identities/normalized contract/HEAD/index/source isolation. Separate eight-file
   manifest/exact untracked scope comparison PASS against the approved freeze.
2. `lua5.1 -` stdin profiling PASS/exit0 across49synthetic scenarios: n in
   {0,1,2,3,4,5,6,7,8,10,12,13,20,21}, shapes(r,w)={(0,0),(1,2),(4,2)}, claimed absent;
   plus n0..6/(1,2)/claimed present. Core/Capture loaded only; synthetic safe context,
   stable clock/metadata, bounded generated ID-only arrays. Replaced Encode/coroutine.yield
   references only inside that process to count phases, without changing caps or file bytes.
   Profiles confirm failures in both collection and encoding and prior-success retention.
3. Separate inspected `lua5.1 -` formula/boundary harness PASS29/29 asserted scenarios:
   minimal n0..20 plus the eight non-minimal/claimed/exact512/513 cases in the table. Yield
   sites classified by inspected Capture source lines155/164/176/190 and Encode phase (not
   Lua debug function names, which can be absent on tail calls). Asserted formula for every
   completing case, expected unit_budget for overlimit cases, exact counter sums, all modeled
   fields plus reserve<=512, and preservation of previous inventory/time/retained count for
   failures. Exact512success vs513failure rules out a generic cap off-by-one in these cases.
- Initial exploratory harness exited1 before order profiling: the in-memory Encode observer
  assumed a trace existed while seeding prior inventory success. Fixed that observer to pass
  through before profiling, then reran successfully. This was analysis-harness failure, NOT
  a source/test/native failure or a denied-operation retry. No source change/limit waiver.
- Full303fixture regression suite and native tests NOT rerun: no source changed and no need
  to repeat accepted tests or require extra user dumps. Prior writer/independent-static/
  PRIMARY/native attributions remain distinct. No independent reviewer execution claimed.
4. Post-report inspected checker PASS; `git diff --check -- TASKS.md` PASS; separate final
   eight-file/exact-untracked comparison PASS. Original source manifest/A1/baseline/227protected/
   normalized contract/HEAD/index unchanged; no new artifacts. Only ordinary run-state text
   changed. These are PRIMARY preservation/document checks, not additional native validation.

**I1 recommendation — proposal only, implementation NOT authorized:** design a bounded
batching correction for LOCAL scalar projection/list traversal/encoding, rather than spending
an entire scheduled frame-unit on each tiny operation. Keep512scheduled-frame cap, one captured
API read/frame,100ms stop, field/byte/depth/string/entry caps, all projected fields and complete
correctness/stress/privacy/reentrancy/retention coverage. Specify a small hard per-frame local
operation quantum and guard/publication fences explicitly. This changes scheduler granularity
and must be an approved executable amendment, not a covert limit increase or altered fixtures.
Some valid-shaped data will still exceed model caps: retain honest INCOMPLETE, never trim it
silently or promise arbitrary full-cache completion. Add bounded sanitized failure-stage/work
counters within existing export caps so a future failure is actionable without raw-order dumps.
No order-ID matching, API request, narrowed native cache/filter, shopping reduction or gameplay
effect is proposed. Approve/prepare that source scope separately, then use same writer/reviewer
and full regression checks; no additional native test until a reviewed correction is ready
and separately approved for manual update/focused observation.

<!-- GP01_B1_START -->
### GP01-B1 — Approved bounded batching and failure-counter correction

**Goal/why/approval:** user says “Proceed with recommendation” after I1 findings and proposed
bounded local batching/failure counters. Source/local tests and the five-piece queue below
are approved. I1's earlier no-implementation labels describe its completed scope, superseded
ONLY for B1 below. Native order attempt remains INCOMPLETE; actual cached rows/stopping phase
unknown. This is a development-probe correction, not production guide or gameplay authority.

**Ownership/comparison:** SAME synchronous implementer, no children, two bounded checkpoints.
Writer owns only the same eight GP01 paths in baseline ownedNewPaths and ordinary GP01_RUN_STATE
body. PRIMARY owns this B1 marker body, original A1, baseline/contract and coordination. All227
protected paths/PLAN/production/diagnostics/accepted evidence/README/AGENTS/config remain frozen;
no new paths/artifacts. Compare actual dirty pre-B1 eight-file candidate
3332136a9532284c72783f7f48299fcd2b97cf08a0bc54e650110fec94137a3d, not HEAD alone. Original
baseline JSON/original normalized TASKS identity and A1 bytes remain unchanged. B1 is additive
PRIMARY-owned immutable contract inside run state; checker must enforce its supplied SHA256.

**Settled scheduler design:** units remain scheduled Step/frame callbacks, hard cap512. Each
Step may perform at most8LOCAL micro-checkpoints and1CAPTURED API-read attempt, plus bounded
context/owner/timing guards. No raised frame/time/model limits. This explicitly changes the
old one-micro-checkpoint-per-frame granularity, not a claim of unchanged total tiny-operation
throughput. Local checkpoint means one projected scalar, one bounded list scan/visit step,
one encoded scalar/table node, or one presence-field step. Existing bounded table helpers
(<=128keys/table, bounded sorting/quoting) remain bounded helpers, not arbitrary native walks.

Use the existing single coroutine and ONE coroutine.resume per Step, with conditional yields
BEFORE a local checkpoint if this frame has already used8, or BEFORE a captured read if it
has already used1. Resume continues the pending operation with fresh frame allowance, not an
unbounded drain/resume loop. Work budget is shared across phase transitions within a frame:
no resetting quantum for each list/table/phase and no extra captured read on that transition.
Units increments once per accepted Step, busy/stale tokens cannot advance work. Keep512frame
exhaustion as unit_budget; no live reads on command/status/export/load stacks or auto-retry.

Preserve all existing context/read brackets, secret/exception checks, invalidation, cancellation,
replacement/busy ownership and A1 trust boundary. Before each next local checkpoint/captured
read, owner and monotonic timing checks must stop an already-exhausted100ms callback after
return and before more local work; frame start/end plus progress remain timed. Full context
guard stays at Step start/end and around every captured API read; no new native collection
API. Notification/replace from any intra-batch callback stops before next operation. Final
guard/clock/secret validation then callback-free owner/private-revision fence still precedes
atomic model/history/attempt publication, including completion in the middle of a batch.

**Diagnostic schema/limits:** retain all projected observation fields and strict whole-capture
INCOMPLETE on required/model budget failures, not partial success, omissions or reduced order
scope. Latest-attempt metadata retains status/kind/request/units/reason and adds:
- phase: fixed token from context, metadata, recipe, inventory, orders_scan, orders_project,
  claimed, encoding, publish (idle may omit it); never method labels/native/user text.
- work: copied bounded counters apiReads, projections, listSteps, encodedNodes. They count
  begun capture-read attempts/local checkpoint operations, NOT native elapsed time, completeness,
  successful API reads or context guards. Presence fields count as projections. Values start0,
  update only when an operation actually claims frame allowance (not while waiting at yield),
  max apiReads512 and sum local counters4096. Capture phase/counters survive safe retirement,
  including cancel/preflight and budget failure, without exposing native rows/IDs/errors/env.

Keep total export<=512fields/64KiB/depth8/string1024/table128 with metadata included, under
arbitrary retained-success/failure transitions. Allocate12fields for worst-case latestAttempt
envelope (root1 + old attempt5 + phase1 + work container1 + four counters), so model limit is
500fields instead of506. This explicitly reallocates6fields to diagnostics INSIDE the unchanged
512total cap; NO observation field is removed or silently truncated. Oversize models remain
INCOMPLETE with prior success intact. Keep1024byte envelope reserve/model64512byte cap; prove
diagnostic maximum fits it. Pure state/export stays bounded and does not serialize a whole
report on the slash stack. The extra work container must not increase observation-model depth.
Attempt initialization before controller preflight (R2) remains; preflight failure phase=context/
zero counters. Public status/model/work views are independent copies, not private references.

**Provenance/controller/docs:** source version0.1.1-dev in TOC and report probeVersion, same
Interface120105/schema1/title/development flags/order/no dependencies/no SavedVariables. This
version is local source provenance, not installation/native evidence; user still has0.1.0-dev.
Update controller progress/status to show safe phase/counter summary without advancing work.
Completed window already contains export; export is optional reopen/select. No action buttons,
new events, capture verbs, API calls/requests/filters, order-ID matching or claimed deduplication.
Update owned validation guide with current semantics/limits, preserved old receipts/native4PASS/
1INCOMPLETE, local results and separate manual-update/native gates. Never rewrite historical
I1 counts/native packets/A1 silent-provider REDs as results for the new batching semantics.

**Tests/coverage:** retain all303 pre-B1 fixture intents and full correctness/stress/forbidden/
privacy/load/UI/event/reentrancy coverage. Adapt scheduling-dependent counts/stop points with
explicit old-to-new-intent receipts; no dropped/skipped cases or raised budgets to make GREEN.
Old20sample-order unit_budget fixture now checks honest field_budget if its serialized model
exceeds500; ADD a separate bounded oversized-projection fixture exhausting512scheduled frames
before encoding (e.g.20cached entries each128reagents). Keep exact512/513frame-boundary coverage
using deterministic injected work, not historical one-micro-step formulas. At every frame and
phase transition assert <=8local operations/<=1captured API read, including start/resume/final
frames; no extra operation on a stale/reentrant callback or quantum reset on table boundaries.

Add complete model/field-equivalence and within-cap success cases for I1 shapes14/20minimal,
7orders*1reagent*2rewards and4orders*4reagents*2rewards, plus claimed cases. Do not promise
20detailed rows fit500fields. Cover500model+12metadata exact cap,501model failure, worst-envelope
byte/depth bounds after retained success and later failure, counter saturation/ranges/copy/
privacy, failure phases in scanning/projection/claimed/encoding/publication/preflight, canceled
and replaced attempts retaining correct owner/counters. Cover secret/read/frame/progress/clock
callbacks mutating/canceling/replacing at each intra-batch boundary and final A1 qualification;
slow/backward/absent clocks stop honestly without unmeasured final guard or time-limit waiver.
Full suite is mandatory, not just new cases. Escalate actual design/permission forks.

**Serial five-piece queue and validation:**
1. Planning — PRIMARY freezes this settled contract/protected source baseline and dispatch.
2. Implementation/testing checkpoint1 — SAME writer changes Core/Capture/SelfTests/runner
   and ordinary run state ONLY: bounded scheduler/core reserve and substantive regressions,
   retain all303 intents. Run full `lua5.1 tests/guide_probe.lua` and all-four-module luac
   syntax check below. Return before task3; counters/provenance/UI/checker/docs may remain
   staged for task3, do not claim complete final structure/diagnostic coverage at checkpoint1.
3. Implementation/testing checkpoint2 — SAME writer finishes all eight paths/counters/UI/
   provenance/checker/docs/full regressions, freezes candidate and runs SIX exact groups:
   `python3 tools/check_diagnostics.py`; `python3 tools/check_dashboard.py`;
   `python3 tools/check_guide_probe.py`; `lua5.1 tests/guide_probe.lua`;
   `luac5.1 -p CraftArmy_GuideProbe/Core.lua CraftArmy_GuideProbe/Capture.lua CraftArmy_GuideProbe/SelfTests.lua CraftArmy_GuideProbe/Commands.lua`;
   `git diff --check -- TASKS.md CraftArmy_GuideProbe tests/guide_probe.lua tools/check_guide_probe.py docs/guides/guide-probe-validation.md`.
   Inspect scripts first. Checker preserves every old protection plus immutable B1 identity,
   updates only explicitly superseded version/diagnostic expectations. Return before review.
4. Review — SAME independent verifier full corrected eight-file/contract/B1/baseline/fixtures
   scope, not just hunks. PRIMARY persists findings/gates first. Prior reviewer command denials
   stand; do not retry/bypass or reattribute writer/PRIMARY execution as independent. Platform
   review N/A: no workflows/infrastructure/hosting/IAM/package/release behavior changes.
5. Acceptance — separate PRIMARY exact reviewed candidate comparison/all six local groups;
   no install/manual-update/native retry follows. Passing tests or review never grants Git work.

**Report/stop:** at both writer checkpoints update B1 run state outside immutable markers with
per-piece done/blockers/remaining/exact resume, actual commands/results/counts/failures/fixes,
all eight file fingerprints/candidate manifest and303-intent adaptation receipts. No concurrent
writers/checks or primary assigned-file rewrites. Return agent-handoff envelope, no self-accept.
After correction, affected full-scope review/checks repeat. Preserve user work, immutable A1/
baseline/B1 and original227protected identities; no secrets/installed-data/native access,
production guide work, purchases/crafts/orders/Auctionator effects, packaging or Git mutations.
<!-- GP01_B1_END -->

**B1 run state:** LOCALLY ACCEPTED,5/5 complete; B1-R1 independently closed with full-scope
STATIC PASS, separate PRIMARY6/6/414fixtures PASS on exact reviewed candidate below.
[x]1 Planning — PRIMARY; [x]2 Implementation/testing — writer scheduler/Core/regression foundation;
[x]3 Implementation/testing — same writer diagnostics/controller/provenance/checker/docs/final checks;
[x]4 Review — SAME verifier STATIC PASS under A1/B1;
[x]5 Acceptance — separate PRIMARY local. No active writer/check
job at return. PRIMARY pre-dispatch preflight
PASS: inspected original checker verified A1/baseline/227protected/normalized TASKS/HEAD/index;
separate eight-file/exact-untracked comparison matches starting3332136a... candidate. No new
artifacts/source change at that preflight. Same implementer/verifier sessions retained.

**Task2 delivery — bounded scheduler and Core reserve, WRITER2026-11-30:**
Changed ONLY Core.lua/Capture.lua/SelfTests.lua and ordinary run state outside A1/B1. Runner
was inspected and retained unchanged; Commands/TOC/checker/validation doc remain byte-identical
to pre-B1. No new files or changes to the immutable contracts/baseline/227protected files.
- One coroutine.resume per accepted Step; conditional yield BEFORE a checkpoint once that
  frame's eight local operations or one captured-read attempt is used. Resume claims fresh
  frame allowance; phase/list/table/collection-to-encoding transitions never reset it. Units
  still count scheduled Steps, capped512; no raised time/model limit or observation removal.
- Owner/monotonic clock check before each claim and after resuming a pending checkpoint.
  Full context/read brackets, timed frame start/end/progress, busy/stale suppression, R2 and
  final A1 callback-free owner/private-revision fence remain. Publication can occur mid-batch.
- Core model allowance500fields reserves12for eventual attempt diagnostics, within512total;
  model64512byte allowance/depth8/table128/string1024 limits remain. All projections retained.
- Private per-frame counters and work/phase snapshots scaffold task3. Status returns copied
  work; cancellation/replacement/failed-retirement snapshots retain the correct owner. Six
  Auctionator presence checkpoints count as projections. Counters/phase are NOT yet exported
  or shown by controller; probe/TOC still0.1.0-dev. No complete final diagnostic/schema claim.

**All303 pre-B1 intents retained — explicit scheduling adaptations:**
1. Old20sample-order unit_budget case now expects field_budget: batching reaches encoding and
   that full model exceeds500fields. Still INCOMPLETE/no publication/no limit change. Separate
   new20cached*128reagent bounded fixture exhausts512frames in projection, before claimed read
   or encoding, and preserves prior inventory/model/time/retention. No unit-exhaustion loss.
2. Old fixed25inventory-yield identity-drift stop now derives the final pending frame from a
   control capture, then mutates GUID before that frame. Still rejects before publication;
   no dependence on historical one-micro-checkpoint scheduling counts.
3. Exact-field reserve fixture changes506model fields to500model fields, reserving12instead
   of6inside512. A new501field negative case keeps strict whole-model failure coverage.
All other300case bodies are unchanged, including final A1 actual-clock/getter ordinals,
per-yield cancellation/source/config safety, R2/UI/events/privacy/forbidden/load/stress cases.
Writer in-memory inverse verification PASS: removing only the new B1 block and reversing
these three adaptations reconstructs the ENTIRE pre-B1 SelfTests SHA256
`cbad6a7679052bbe3f1532a30e46d4546620d85b316f7434b53b12cbc414c00f` byte-for-byte. No test skips,
expected-PASS failure cases or historical I1 count/native packet rewrites.

**53 new task2 regression cases (356total):** six complete model/field-equivalence I1 shapes
14/0/0,20/0/0,7/1/2,4/4/2 cached and5/1/2,6/1/2 plus claimed. Independent expected projected
models compare every serialized observation field; source-derived projection/list/node totals
and actual captured-read spies agree. Every frame/start/resume/final/phase transition checks
<=8local/<=1captured read, ranges/copy/stale suppression; all four capture kinds independently
count exactly one actual coroutine.resume per Step. Separate deterministic injected encoding
work proves exact512frame COMPLETE versus513required INCOMPLETE/unit_budget without using old
I1 micro-step formulas or increasing limits. Includes oversized-projection retention and501cap.
24matrix cases exercise8intra-batch boundaries each (192scenarios): local projection/list/node
clock/secret cancellation, notified source invalidation, replacement and busy-Step no-advance;
clock samples also test slow/backward. Three local-field-secret cases exercise8boundaries each
for slow/backward/clock-unavailable returns BEFORE next claim. Twelve captured-read/frame-method/
progress boundary cases cover cancel/replace/notification/slow return. Historical final A1
and all303existing intents also execute. Local fakes are NOT native/API/performance evidence.

**Actual writer command/result history, after inspecting runner and all four modules:**
- Initial scheduler/adaptation full `lua5.1 tests/guide_probe.lua`: PASS303/303, exit0.
- First new-regression attempt: exit1,356/365 PASS. Nine new synthetic scenarios wrongly
  demanded zero further work after removing the executing clock or silently changing its
  already-returned sample inside its own secret check. These violate the retained A1 trusted
  provider boundary, not a new accepted clock-purity guarantee. Corrected only new scenarios:
  keep all notified clock/secret cancel/replace/source cases; exercise latency/backward/absence
  at actual local-field-secret return (not the last clock-sample secret check). No A1 contract,
  original303intent or required coverage changed; no extra clock-purity probe/timing waiver.
- After that fixture correction: full suite PASS356/356, exit0.
- Added busy-Step assertion initially used yielding Encode inside a native pcall callback:
  fixture-harness error; full suite exit1,332/356 PASS, syntax exit0 (1/2groups). Corrected
  assertion to callback-free scalar comparison; no production source change to hide failure.
- Final required task2 series **2/2 PASS**, both exit0:
  1. `lua5.1 tests/guide_probe.lua` —356/356 full pure fixtures PASS, none skipped/incomplete.
  2. `luac5.1 -p CraftArmy_GuideProbe/Core.lua CraftArmy_GuideProbe/Capture.lua CraftArmy_GuideProbe/SelfTests.lua CraftArmy_GuideProbe/Commands.lua`
     — all four modules parse PASS; Commands unchanged.
- Supplemental read-only inverse check initially failed twice because the analysis script's
  new-block delimiter incorrectly expected a newline before trailing comment text; no source
  defect or edits. Correct delimiter then reconstructed prior SelfTests hash exactly, PASS.
- Writer pre/post-source fingerprint/scope checks PASS: pre-B1 manifest3332136a..., immutable
  A1/B1, original227protected/normalized contract/HEAD/index/exact untracked scope; only the
  three authorized Lua files changed. Original baseline body is separately checked at freeze.
- Final post-bookkeeping read-only freeze PASS: original baseline body SHA256df02a51d...,
  immutable A1/B1, normalized TASKS,227protected/HEAD/index/exact scope and all eight actual
  fingerprints/manifest match the durable receipt below. No runtime edits after GREEN2/2.
No failed/incomplete/unrun required check in the FINAL task2 series. Earlier failures above
remain attributed to writer fixtures/harness, not silent GREEN receipts. Final six-group set,
checker B1 enforcement and complete diagnostic/envelope/privacy/failure-phase/UI/provenance
coverage are PENDING task3, not claimed done. Other four final command groups UNRUN at task2.
Independent execution remains NOT RUN under prior denial; no reviewer-denial bypass/reattribution.

**Frozen task2 candidate — all eight SHA256 identities:**
- CraftArmy_GuideProbe/CraftArmy_GuideProbe.toc:
  `84c62464837284dc1784acdfb91779b836f8a021bdf19189185200cc05dff18f`
- CraftArmy_GuideProbe/Core.lua:
  `76f9ca86259d62d155dda6ad6f16fb78377c518fbb59dfac4bf8a18ca1a11529`
- CraftArmy_GuideProbe/Capture.lua:
  `7e47fb677dd6db0a7c68c5f14d09085784c34a00b1eb5d2e1cbe1a68a1557324`
- CraftArmy_GuideProbe/SelfTests.lua:
  `5c58d8d3717562b887f7fcc650c8d07704ad088a30b725cc157cb9ebe4e741d1`
- CraftArmy_GuideProbe/Commands.lua:
  `a0aa362ed71787b41bd63837f63be5ca944b562bc05ed690eefad0fe8013f842`
- tests/guide_probe.lua:
  `e8095376930aa66d92234642c51758e31fad83ad4249f1b95d51417d91ca5947`
- tools/check_guide_probe.py:
  `c6ff92d707e9c5902fafa8ab82fb7291d5cafe69c56fcf036ee745392aca83f7`
- docs/guides/guide-probe-validation.md:
  `c926cdf5128665da79197215dd1c103a419b134c167f6de5a927b0e702fc3252`
- Sorted eight-file `path+NUL+SHA256+LF` manifest:
  `9e600916cc317977881bc1fa174a660aedc57dfe907a015f639e412b240bb1cc`.

**Historical task2 blockers/remaining:** no writer blocker. Normal authorized checkpoint pause; task3 finishes
export/controller phase/work wiring, diagnostic maximum-envelope proof and full counter/failure-
phase matrix,0.1.1-dev TOC/report provenance, checker B1 protection and validation docs; then all
six groups/freeze/return before independent task4 review and separate task5 PRIMARY acceptance.
Preserve native4PASS/1INCOMPLETE/bank-open UNRUN, immutable I1 counts/report/packets and A1 RED
evidence. Installed0.1.0-dev remains unchanged; no agent/native retry/install/gameplay/Git work.
PRIMARY checkpoint comparison PASS: inspected current scheduler/Core delta and writer receipt,
ran unchanged structural checker PASS (original baseline/A1/227protected/contract/HEAD/index),
separately verified actual eight-file candidate9e600916.../immutable B1/exact untracked scope.
No PRIMARY fixture rerun. Reported2/5 and writer356/356/checks2/2 before SAME-writer task3 resume.

**Task3 delivery — WRITER2026-11-30, local implementation complete, NOT reviewed/accepted:**
Completed copied/exported phase/work diagnostics, controller live/final/preflight progress/status,
0.1.1-dev TOC/report provenance, immutable B1 checker protection and current validation guide.
Task3 changed Capture.lua/SelfTests.lua/Commands.lua/TOC/checker/owned guide and ordinary run state
ONLY. Task2 Core.lua and runner remain unchanged; no new paths or artifacts. A1/B1/baseline/
original normalized TASKS/227protected/HEAD/index remain frozen. All task2 scheduler/time/model
limits and final A1 callback-free fence remain; no new APIs/events/commands/actions/filtering.

LatestAttempt emits fixed phase plus copied bounded apiReads/projections/listSteps/encodedNodes.
Export concatenates scalar metadata to pre-encoded observation text, no report traversal/native
read on slash stack. Private snapshot retirement preserves correct owner/counters; replacements
start context/zero and stale callbacks cannot update them. Controller status copies the current
capture work/phase/units for its matching request; progress shows a fixed safe counter summary.
R2 preflight is context/zero counters/zero units even following retained success. Selftest status
does not inherit an old capture's diagnostics. Final phase is publish before A1 qualification;
no injected callback added between owner/revision fence and commit.

Total report bounds remain512fields/65536bytes/depth8/table128/string1024. Model allowance500/
64512 reserves12fields/1024bytes. Proven actual500field order success plus12field later failed
metadata=512;501field candidate fails and preserves prior success/time. Conservative maximum
metadata widths fit<1024bytes; exact64512byte synthetic retained model remains bounded after
longest inventory-request failure. Work is a root sibling, not an extra observation wrapper;
7object levels plus scalar-leaf8 remain legal, an extra wrapper still fails depth_budget.
apiReads<=512 and sum local work<=4096, units<=512. Bounded list validation may spend frames
without captured reads; counters are begun attempts/checkpoints, not successes/elapsed time.

**Coverage/303-intent receipt:**408/408 active cases =303retained pre-B1 intents +53task2 +52task3.
Task3 appends tests only: all356task2 case bodies byte-identical. Removing the task3 block
reconstructs exact checkpoint2 SelfTests SHA256
`5c58d8d3717562b887f7fcc650c8d07704ad088a30b725cc157cb9ebe4e741d1`; then reversing ONLY the
three documented task2 adaptations recovers full303pre-B1 source SHA256
`cbad6a7679052bbe3f1532a30e46d4546620d85b316f7434b53b12cbc414c00f`. Both writer in-memory
inverse checks PASS. All300other original bodies untouched. The three adapters remain:
20detailed full-model field_budget instead of old micro-step unit_budget, dynamic final pending
inventory frame instead of25fixed yields,500model+12metadata instead of506+6. Separate bounded
20*128reagent fixture retains512frame projection exhaustion; deterministic work retains exact
512success/513required failure. No skips, reduced budgets/coverage or silent I1 count relabels.
Quoted original A1 six-case body hash8c193740... and274/280RED receipt remain unchanged; writer
historical-source retention check PASS. Native packets/I1 report unchanged, never used as B1 PASS.

52new task3 cases cover provenance, zero-work start/cancel purity/copying; every fixed phase's
failure with/without old success; cancel/replace per phase; controller combat/clock/Show/detach/
initial-CreateFrame preflight; live/final status/progress text and no-advance/copy behavior; UI
progress cancellation/replacement/notified invalidation with stale callback suppression;512frame
counter/range saturation versus actual read spies;500/501models; maximum-envelope bytes; exact
64512byte retained success/failure; deepest leaf8 versus forbidden observation wrapper. Existing
secret/read/frame/clock/progress intra-batch and final A1 matrices all execute, not replaced by
these diagnostics checks. Public work/model/status mutations never poison private counters.

**Actual task3 writer failures/fixes and validation:**
- Resume fingerprint preflight PASS against9e600916...: immutable baseline/A1/B1/normalized
  contract,227protected/HEAD/index/exact untracked scope and all eight checkpoint identities.
- Initial new-diagnostics suite `lua5.1 tests/guide_probe.lua` exited1,405/407 PASS. Two NEW
  test assertions were wrong: full128key pre-scans spend frames without API reads, so512frames
  need not mean512reads; Core counts scalar leaves in depth, so leaf8is7JSON object levels.
  Corrected only those assertions to independently counted captured-read spies/ranges and
  unchanged7object+leaf8qualification with extra-wrapper depth failure. Added provenance test.
  No runtime limit/counter/depth/source change to manufacture GREEN; all original356passed.
- Successful full six-group series **6/6 PASS**, all exit0 after script/module inspection:
  1. `python3 tools/check_diagnostics.py` — PASS9required diagnostic files/exact TOC/naming.
  2. `python3 tools/check_dashboard.py` — PASS17required files/166Markdown/884local links and
     anchors; eight frozen diagnostic hashes unchanged. No production Lua/crash investigation.
  3. `python3 tools/check_guide_probe.py` — PASS exact dev-only structure/formatting/no persistence/
     dependencies; original baseline+A1+B1/227protected/normalized TASKS/HEAD/index;0.1.1-dev TOC/
     report parity and diagnostic reserve/names; source isolation only, no release archive.
  4. `lua5.1 tests/guide_probe.lua` — PASS408/408 complete pure fixtures/stress/privacy/forbidden/
     command/UI/event/reentrancy/load-isolation coverage; no native/API/performance evidence.
  5. `luac5.1 -p CraftArmy_GuideProbe/Core.lua CraftArmy_GuideProbe/Capture.lua CraftArmy_GuideProbe/SelfTests.lua CraftArmy_GuideProbe/Commands.lua`
     — PASS all four modules.
  6. `git diff --check -- TASKS.md CraftArmy_GuideProbe tests/guide_probe.lua tools/check_guide_probe.py docs/guides/guide-probe-validation.md`
     — PASS; group3also covers untracked UTF-8/EOF/whitespace without staging.
No failed/incomplete/timing-stopped/unrun required group in successful series. Historical405/407
and task2 failures remain attributed above, not erased. Post-receipt final six-group repeat
also6/6PASS/all exit0,408/408fixtures, same166Markdown/884links and original protections; no
runtime edits. Final all-eight actual fingerprint/manifest/receipt/exactscope comparison PASS
after that series. Supplemental inverse/historical-retention and preservation fingerprints
PASS separately; not an independent review or denied-check retry.

**Frozen B1 task3 candidate — all eight SHA256 identities:**
- CraftArmy_GuideProbe/CraftArmy_GuideProbe.toc:
  `7fc5b5b825e1a8fb9dd64e90816044067716cb329dfd6efb77cd112b731a54cf`
- CraftArmy_GuideProbe/Core.lua:
  `76f9ca86259d62d155dda6ad6f16fb78377c518fbb59dfac4bf8a18ca1a11529`
- CraftArmy_GuideProbe/Capture.lua:
  `0df9a72cc8df95ad202c70e7268b835c45c4883aefe52ad789b19f091be89c6b`
- CraftArmy_GuideProbe/SelfTests.lua:
  `8eaa474e0e8d440a3d6cda1cbff4be309e59f8b2db56489bb11186cb2a70e30b`
- CraftArmy_GuideProbe/Commands.lua:
  `f199a014e31919a7f78aad0f1e6058f7c87c2c6539f189ea320b2329154ea500`
- tests/guide_probe.lua:
  `e8095376930aa66d92234642c51758e31fad83ad4249f1b95d51417d91ca5947`
- tools/check_guide_probe.py:
  `5c63df85afa83ef788159b800104b858d78674b6d32f425103cc272a252811ee`
- docs/guides/guide-probe-validation.md:
  `400e86a5093eded254974db35a8b6969ef168b5dc62419b51877cb5c43ccacd9`
- Sorted eight-file `path+NUL+SHA256+LF` manifest:
  `9d5ae2a5809276abff5693e1154f23f37d30d8f42e92d2f029a7a199dfcc4c42`.

**Current blockers/remaining:** none for writer. Normal checkpoint pause before task4 full-scope
independent read-only review, then separate task5 PRIMARY acceptance of exact reviewed candidate.
Prior independent executable denials stand: NOT RUN, no bypass or reattribution. Writer6/6,
PRIMARY checkpoint checker/fingerprint results, old independent static review and native4PASS/
1INCOMPLETE remain separately attributed. Installed0.1.0-dev remains unchanged;0.1.1-dev is source
provenance only. Native cache contents/stopping stage/API/permission/taint/performance remain
unknown; bank-open comparison UNRUN. No new native retry/update/installation/gameplay authority.
PRIMARY pre-review freeze PASS: inspected updated checker, ran it successfully for immutable
A1/B1/original baseline/227protected/normalized TASKS/HEAD/index/isolation/provenance; separately
computed actual eight-file candidate9d5ae2a5809276abff5693e1154f23f37d30d8f42e92d2f029a7a199dfcc4c42
and exact untracked scope. Reported3/5/writer6of6/408fixtures; no PRIMARY fixture rerun yet.
No writer/check job active. Platform review remains N/A under unchanged B1 applicability.

**Independent B1 task4 review — COMPLETE review, CHANGES REQUIRED:** SAME verifier full static
inspection of all eight files, contracts/A1/B1/run state, fixtures/checker/docs/native/I1 evidence
at candidate9d5ae2a5809276abff5693e1154f23f37d30d8f42e92d2f029a7a199dfcc4c42 versus actual
dirty pre-B1 source3332136a... . No reviewer edits. Independent executable/post-review hash
checks NOT RUN respecting prior denial; writer6/6/408fixtures and PRIMARY checker/fingerprints
remain separately attributed. Native4PASS/1INCOMPLETE on0.1.0-dev is not B1 validation.
- B1-R1 MEDIUM/BLOCKING, Capture.lua149–168/50–60: tick checks time before pre-read context
  guard, but invoke dispatches collection API before another timing check. A final context-
  result-secret callback (e.g. IsNearProfessionSpellFocus result) consuming101ms can finish the
  guard, then GetCrafterOrders still executes before its post-read timing_budget stop. This
  is callback latency, not out-of-contract silent state mutation during the clock sample.
  Correct by checking monotonic timing AFTER pre-read context guard and BEFORE captured API
  dispatch; retain A1/caps/ownership. Add exact final context-result-secret latency regression,
  assert no collection after exhaustion and old success retained. No other finding reported.
PRIMARY persists finding/gate before SAME-writer bounded correction. Task4/5 remain pending.
No new design fork/permission is required for this in-scope timing enforcement correction.

**B1-R1 bounded correction delivery — WRITER2026-11-30, local only:**
Completed the persisted review correction without contract amendment/design fork. `read()` now
calls the EXISTING owner/secret/monotonic clock immediately AFTER its full pre-read context
guard and BEFORE `invoke()` dispatches the captured API. Previously tick's sample preceded
that guard, so its last context-result-secret callback's latency could be detected only after
the collection dispatch. This is callback latency during context qualification, NOT an exempt
silent mutation of a previously qualified clock sample. A1 trust/ownership/final callback-free
publication fence, R2 and every read bracket remain. No extra resume/claim, quantum reset,
collection API or budget raise;512frames/8local+1captured/100ms/500model+12metadata unchanged.
Capture read counter still counts the begun claim even if pre-dispatch qualification fails.

Changed ONLY Capture.lua, SelfTests.lua, owned validation guide and ordinary run-state receipt.
Other five owned files unchanged. Immutable baseline/A1/B1,227protected/original normalized
TASKS/HEAD/index and exact untracked scope preserved; no new files/artifacts/native/Git work.

**Exact regression and honest RED→GREEN receipt:** six appended cases (profile/precise fallback
each slow/backward/unavailable) arm ONLY the last IsNearProfessionSpellFocus BOOLEAN RESULT's
secret check while qualifying GetCrafterOrders, when phase=orders_scan/apiReads=4. Earlier
Step/run guards and waiting yield have only3claims and cannot arm it; numeric timing-secret
checks are ignored. Stable context;101ms latency, backward sample or absent clocks then must
stop BEFORE GetCrafterOrders. Assertions: zero cached/claimed API dispatches, correct sanitized
reason/phase/work, zero local operations, retained prior inventory/model/time/history/privacy.
- Before source correction, full `lua5.1 tests/guide_probe.lua` exited1:408/414 PASS. All six NEW
  cases failed `fixture equality failed: 1 != nil` at the no-GetCrafterOrders assertion. All408
  existing cases passed; this genuinely reproduces B1-R1, not an out-of-contract provider case.
- After the single pre-dispatch clock insertion, all414pass unchanged. No fixture adaptation
  or omitted coverage to obtain GREEN.303original intents/three approved B1 adaptations and
  all task2/3 matrices remain.414=303+53task2+52task3+6B1-R1, queue total stillfive.

**Writer correction validation —6/6 PASS, all exit0 after script/module inspection:**
1. `python3 tools/check_diagnostics.py` — PASS9required files/exact TOC/naming; structural only.
2. `python3 tools/check_dashboard.py` — PASS17required files/166Markdown/884links/anchors;
   eight frozen diagnostic hashes unchanged. No production Lua/deferred investigation executed.
3. `python3 tools/check_guide_probe.py` — PASS original baseline/A1/B1/227protected/normalized
   TASKS/HEAD/index/dev-only structure/formatting/provenance/reserve/isolation; no archive check.
4. `lua5.1 tests/guide_probe.lua` — PASS414/414 FULL pure fixtures/stress/privacy/forbidden/
   command/UI/event/reentrancy/load coverage; no native/API/performance evidence.
5. `luac5.1 -p CraftArmy_GuideProbe/Core.lua CraftArmy_GuideProbe/Capture.lua CraftArmy_GuideProbe/SelfTests.lua CraftArmy_GuideProbe/Commands.lua`
   — PASS all four modules.
6. `git diff --check -- TASKS.md CraftArmy_GuideProbe tests/guide_probe.lua tools/check_guide_probe.py docs/guides/guide-probe-validation.md`
   — PASS; group3covers all untracked file UTF-8/EOF/whitespace without staging.
No failed/incomplete/timing-stopped/unrun required group in successful correction series;
the genuine408/414RED above remains preserved separately. Post-receipt/frozen repeat also
6/6PASS/all exit0,414/414fixtures,166Markdown/884links and all original protections; final
all-eight actual fingerprint/manifest/receipt/exactscope comparison PASS, no runtime edits.
Prior writer408/6of6 and PRIMARY pre-review fingerprint/
checker PASS remain historical and separately attributed. Independent commands/posthash NOT RUN
respecting denial; do not use this writer execution as independent re-review evidence.

Supplemental resume fingerprint preflight PASS against9d5ae2a5... and immutable baseline/A1/B1/
227protected/normalized TASKS/HEAD/index/exactscope. In-memory inverse/preservation PASS after fix:
removing ONLY six-case B1-R1 block reconstructs full prior SelfTests SHA256
`8eaa474e0e8d440a3d6cda1cbff4be309e59f8b2db56489bb11186cb2a70e30b`, proving all408bodies
byte-identical; removing ONLY clock/comment insertion reconstructs prior Capture SHA256
`0df9a72cc8df95ad202c70e7268b835c45c4883aefe52ad789b19f091be89c6b`. Original A1 quoted six-case
hash8c193740... unchanged. Baseline/A1/B1/227protected/normalized TASKS/HEAD/index/exactscope PASS;
only three owned paths above differ, other five match the reviewed candidate. Native/I1/history
evidence unchanged; no denied-command bypass, installation/update or gameplay/Auctionator action.

**Frozen B1-R1 corrected candidate — all eight SHA256 identities:**
- CraftArmy_GuideProbe/CraftArmy_GuideProbe.toc:
  `7fc5b5b825e1a8fb9dd64e90816044067716cb329dfd6efb77cd112b731a54cf`
- CraftArmy_GuideProbe/Core.lua:
  `76f9ca86259d62d155dda6ad6f16fb78377c518fbb59dfac4bf8a18ca1a11529`
- CraftArmy_GuideProbe/Capture.lua:
  `e11041c8eb55fdbccd5b21dffa48f3e5f0e8ed229d81e65c52be6bd8511734c3`
- CraftArmy_GuideProbe/SelfTests.lua:
  `ae1f56ecfa5f1ffd8ee35a8e156c092950d43f69cc19d36eeaeda92e931bfb89`
- CraftArmy_GuideProbe/Commands.lua:
  `f199a014e31919a7f78aad0f1e6058f7c87c2c6539f189ea320b2329154ea500`
- tests/guide_probe.lua:
  `e8095376930aa66d92234642c51758e31fad83ad4249f1b95d51417d91ca5947`
- tools/check_guide_probe.py:
  `5c63df85afa83ef788159b800104b858d78674b6d32f425103cc272a252811ee`
- docs/guides/guide-probe-validation.md:
  `83a77876348d2434ad18068d6ba76a9e5fa48d3968842d2cf307627e80c63a00`
- Sorted eight-file `path+NUL+SHA256+LF` manifest:
  `db03381bfdc326554ecff95a074f19e6451648d6fa281a27b9e79acc59393a3e`.

**Correction blockers/remaining:** no local B1 blocker; B1-R1 independently closed by SAME
verifier full-scope STATIC PASS below and separate PRIMARY task5 local acceptance complete.
Native4PASS/1INCOMPLETE remains old0.1.0-dev only; bank-open
UNRUN, no native retry/manual update/install/API/performance claim. Review/acceptance/release
are distinct; no additional operation authority follows.
PRIMARY pre-re-review freeze PASS: inspected single post-context/pre-dispatch clock correction
and six new regressions; updated checker PASS verifying original baseline/A1/B1/227protected/
normalized TASKS/HEAD/index/isolation/provenance. Separately computed actual corrected eight-file
manifestdb03381bfdc326554ecff95a074f19e6451648d6fa281a27b9e79acc59393a3e and exact scope,
matching writer receipt. Reported3/5, writer6of6/414fixtures; no PRIMARY fixture rerun yet.
No active writer/check job; corrected full candidate frozen for SAME verifier re-review.
**Independent B1 full-scope re-review — COMPLETE, STATIC PASS under unchanged A1/B1:** SAME
verifier reviewed all eight files/current run state/contracts/fixtures/checker/docs versus actual
dirty pre-B1 candidate3332136a... at corrected manifestdb03381bfdc326554ecff95a074f19e6451648d6fa281a27b9e79acc59393a3e.
B1-R1 CLOSED: Capture.lua165–171 guarded clock now requalifies after full context guard before
collection dispatch. Six exact context-result-secret regressions/both clock providers, zero
cache-dispatch and prior-success assertions address the defect without weakened expectations.
No additional full-scope findings;8local/1read/single-resume/512frame/100ms/model/metadata limits,
copied diagnostics/retention/A1/R2/privacy/development isolation consistent. Platform review N/A.
Independent executable/post-review hash checks NOT RUN respecting denials; writer RED408/414
then GREEN414/414/6groups and PRIMARY candidate/checker evidence remain separately attributed.
No reviewer edits. Native4PASS/1INCOMPLETE remains old0.1.0-dev, not B1 evidence. PRIMARY persists
PASS now before task5; exact reviewed bytes/local results still need separate acceptance.
**PRIMARY B1 task5 local acceptance — all SIX required groups6/6 PASS, all exit0:**
Inspected checker/runner/runtime modules and new regression blocks before execution. PRIMARY
executed exact B1 command manifest, independently of writer execution (not independent reviewer):
1. `python3 tools/check_diagnostics.py` PASS9required files/exact TOC/naming, structural only.
2. `python3 tools/check_dashboard.py` PASS17required files,166Markdown/884links/anchors/eight
   frozen diagnostic identities. No production Lua/deferred crash investigation executed.
3. `python3 tools/check_guide_probe.py` PASS dev-only structure/formatting/0.1.1-dev provenance,
   original baseline/immutableA1/B1/227protected/normalized TASKS/HEAD/index/source isolation.
4. `lua5.1 tests/guide_probe.lua` PASS414/414 complete pure fixtures/stress/privacy/forbidden/
   load/event/UI/reentrancy/throughput/budget/diagnostic/envelope/pre-dispatch-timing coverage.
5. Four-module exact B1 `luac5.1 -p` command PASS.
6. Exact B1 scoped `git diff --check` PASS; untracked formatting additionally covered by group3.
No failed/incomplete/timing-stopped/unrun required check in this PRIMARY acceptance series.
Post-check PRIMARY comparison PASS: reviewed eight-file manifest
db03381bfdc326554ecff95a074f19e6451648d6fa281a27b9e79acc59393a3e unchanged, exact untracked
scope/HEAD/index unchanged, no new artifacts. No source/fixture/doc edits after static PASS;
only ordinary TASKS run-state receipt bookkeeping followed. Source0.1.1-dev accepted LOCALLY
under exact A1/B1 boundaries, not as a native order capture fix already proven in-client.

The408prior fixture bodies plus6B1-R1 regressions passed;303pre-B1 intents retain the three
explicit batching/reserve adaptations above, not weaker coverage or relabelled historical
outcomes. Formerly over-budget within-model-cap synthetic order shapes complete with all
expected fields under512frames; over-model-cap/oversized input still stops INCOMPLETE. Total
export512fields/64KiB and100ms cap retained; model500fields reserves12for diagnostics. These
are synthetic/local correctness results, not native latency or guaranteed arbitrary-cache
completion. Original native order512/unit_budget remains INCOMPLETE on installed0.1.0-dev;
bank-open/Warband/unsafe-context/unreported-cancellation-reason limits remain unchanged.
Independent STATIC PASS/independent executable NOT RUN, writer6/6 and PRIMARY6/6 stay separately
attributed. Existing production/diagnostics/evidence and all protected user work unchanged.

**User-native B1 follow-up authority:** user reports “I have updated the addon. What do I need
to test?” This confirms user-performed manual update (installed bytes/version not yet evidenced)
and requests the focused read-only correction test. No agent installed-path/copy action occurred
or is authorized. Source target0.1.1-dev; obtain actual probeVersion from the resulting capture
rather than repeat a metadata interview. If game has not reloaded since copying, user reloads
normally so updated chunks run. No old native result is relabelled for the updated source.

**B1 focused follow-up checklist —1 testing item total,1/1 focused PASS,0failed/incomplete/unrun:**
1. DONE/FOCUSED PASS — user-supplied0.1.1-dev cached-order capture complete121units/publish,
  11cached entries; exact packet/limits below. Previously requested procedure: own normal
   station/focus context; ONE `/cagprobe orders` capture from existing cached data, no Search/
   Refresh/server request/claim/fulfillment. Wait for terminal status, review/copy the window's
   text directly and share voluntarily. Check latestAttempt status/reason/phase/work and report
   probeVersion0.1.1-dev where available. Incomplete is evidence, not PASS; no repeated retries
   or limits/coverage changes. If station/tab unavailable, leave UNRUN rather than force data.
   Context/recipe/closed-bank/Esc/reopen/Close checks already have focused acceptance and are
   not requested again. Bank-open/Warband/unsafe-context gates remain unchanged.

**USER-NATIVE B1 successful order evidence — exact supplied export:**
```json
{"latestAttempt":{"status":"complete","kind":"orders","request":"orders","units":121,"phase":"publish","work":{"apiReads":5,"projections":333,"listSteps":121,"encodedNodes":485}},"availability":"unknown","build":"70961","claimed":"unknown; no qualified claimed observation","claimedCacheMatch":"not inferred","collection":"complete","coverage":"unknown","dataCompleteness":"not certified","developmentOnly":true,"entries":{"1":{"claimEndTime":0,"consortiumCut":28368,"expirationTime":1796051347,"isFulfillable":false,"isRecraft":false,"itemID":245764,"minQuality":1,"npcRewards":{"1":{"count":1,"currencyType":"unknown","itemID":"unknown"}},"orderState":2,"orderType":3,"ordinal":1,"reagentState":1,"reagents":{"1":{"isBasicReagent":true,"reagentInfo":{"dataSlotIndex":1,"quantity":1,"reagent":{"currencyID":"unknown","itemID":236950}},"slotIndex":1,"source":0},"2":{"isBasicReagent":true,"reagentInfo":{"dataSlotIndex":2,"quantity":1,"reagent":{"currencyID":"unknown","itemID":236951}},"slotIndex":2,"source":0},"3":{"isBasicReagent":true,"reagentInfo":{"dataSlotIndex":2,"quantity":8,"reagent":{"currencyID":"unknown","itemID":236775}},"slotIndex":4,"source":0}},"skillLineAbilityID":52502,"spellID":1230018,"tipAmount":567370},"2":{"claimEndTime":0,"consortiumCut":43525,"expirationTime":1796569433,"isFulfillable":false,"isRecraft":false,"itemID":245773,"minQuality":1,"npcRewards":{"1":{"count":1,"currencyType":"unknown","itemID":"unknown"},"2":{"count":1,"currencyType":"unknown","itemID":"unknown"}},"orderState":2,"orderType":3,"ordinal":2,"reagentState":2,"reagents":{},"skillLineAbilityID":52539,"spellID":1230055,"tipAmount":870503},"3":{"claimEndTime":0,"consortiumCut":33183,"expirationTime":1796569203,"isFulfillable":false,"isRecraft":false,"itemID":245775,"minQuality":2,"npcRewards":{"1":{"count":1,"currencyType":"unknown","itemID":"unknown"},"2":{"count":30,"currencyType":3261,"itemID":"unknown"}},"orderState":2,"orderType":3,"ordinal":3,"reagentState":1,"reagents":{"1":{"isBasicReagent":true,"reagentInfo":{"dataSlotIndex":1,"quantity":1,"reagent":{"currencyID":"unknown","itemID":245882}},"slotIndex":1,"source":0},"2":{"isBasicReagent":true,"reagentInfo":{"dataSlotIndex":1,"quantity":5,"reagent":{"currencyID":"unknown","itemID":236775}},"slotIndex":2,"source":0},"3":{"isBasicReagent":true,"reagentInfo":{"dataSlotIndex":3,"quantity":1,"reagent":{"currencyID":"unknown","itemID":245806}},"slotIndex":4,"source":0}},"skillLineAbilityID":52506,"spellID":1230022,"tipAmount":663670},"4":{"claimEndTime":0,"consortiumCut":25650,"expirationTime":1796569403,"isFulfillable":false,"isRecraft":false,"itemID":245768,"minQuality":2,"npcRewards":{"1":{"count":1,"currencyType":"unknown","itemID":"unknown"},"2":{"count":1,"currencyType":"unknown","itemID":"unknown"}},"orderState":2,"orderType":3,"ordinal":4,"reagentState":2,"reagents":{},"skillLineAbilityID":52541,"spellID":1230057,"tipAmount":513002},"5":{"claimEndTime":0,"consortiumCut":34147,"expirationTime":1796569792,"isFulfillable":false,"isRecraft":false,"itemID":245778,"minQuality":1,"npcRewards":{"1":{"count":1,"currencyType":"unknown","itemID":"unknown"},"2":{"count":1,"currencyType":"unknown","itemID":"unknown"}},"orderState":2,"orderType":3,"ordinal":5,"reagentState":2,"reagents":{},"skillLineAbilityID":52508,"spellID":1230024,"tipAmount":682938},"6":{"claimEndTime":0,"consortiumCut":31515,"expirationTime":1796051026,"isFulfillable":false,"isRecraft":false,"itemID":245787,"minQuality":1,"npcRewards":{"1":{"count":1,"currencyType":"unknown","itemID":"unknown"},"2":{"count":30,"currencyType":3261,"itemID":"unknown"}},"orderState":2,"orderType":3,"ordinal":6,"reagentState":1,"reagents":{"1":{"isBasicReagent":true,"reagentInfo":{"dataSlotIndex":1,"quantity":1,"reagent":{"currencyID":"unknown","itemID":245881}},"slotIndex":1,"source":0},"2":{"isBasicReagent":true,"reagentInfo":{"dataSlotIndex":2,"quantity":2,"reagent":{"currencyID":"unknown","itemID":245806}},"slotIndex":4,"source":0}},"skillLineAbilityID":52523,"spellID":1230039,"tipAmount":630306},"7":{"claimEndTime":0,"consortiumCut":26475,"expirationTime":1796051284,"isFulfillable":false,"isRecraft":false,"itemID":245755,"minQuality":0,"npcRewards":{"1":{"count":1,"currencyType":"unknown","itemID":"unknown"}},"orderState":2,"orderType":3,"ordinal":7,"reagentState":1,"reagents":{"1":{"isBasicReagent":true,"reagentInfo":{"dataSlotIndex":1,"quantity":3,"reagent":{"currencyID":"unknown","itemID":245881}},"slotIndex":1,"source":0},"2":{"isBasicReagent":true,"reagentInfo":{"dataSlotIndex":1,"quantity":1,"reagent":{"currencyID":"unknown","itemID":245802}},"slotIndex":3,"source":0},"3":{"isBasicReagent":true,"reagentInfo":{"dataSlotIndex":2,"quantity":1,"reagent":{"currencyID":"unknown","itemID":245806}},"slotIndex":4,"source":0}},"skillLineAbilityID":52518,"spellID":1230034,"tipAmount":529506},"8":{"claimEndTime":0,"consortiumCut":36579,"expirationTime":1796267025,"isFulfillable":false,"isRecraft":false,"itemID":245763,"minQuality":0,"npcRewards":{"1":{"count":1,"currencyType":"unknown","itemID":"unknown"},"2":{"count":1,"currencyType":"unknown","itemID":"unknown"}},"orderState":2,"orderType":3,"ordinal":8,"reagentState":1,"reagents":{"1":{"isBasicReagent":true,"reagentInfo":{"dataSlotIndex":1,"quantity":3,"reagent":{"currencyID":"unknown","itemID":245881}},"slotIndex":1,"source":0},"2":{"isBasicReagent":true,"reagentInfo":{"dataSlotIndex":2,"quantity":1,"reagent":{"currencyID":"unknown","itemID":236951}},"slotIndex":2,"source":0}},"skillLineAbilityID":52510,"spellID":1230026,"tipAmount":731583},"9":{"claimEndTime":0,"consortiumCut":34763,"expirationTime":1796267082,"isFulfillable":false,"isRecraft":false,"itemID":245757,"minQuality":0,"npcRewards":{"1":{"count":1,"currencyType":"unknown","itemID":"unknown"},"2":{"count":30,"currencyType":3261,"itemID":"unknown"}},"orderState":2,"orderType":3,"ordinal":9,"reagentState":1,"reagents":{"1":{"isBasicReagent":true,"reagentInfo":{"dataSlotIndex":1,"quantity":3,"reagent":{"currencyID":"unknown","itemID":245881}},"slotIndex":1,"source":0},"2":{"isBasicReagent":true,"reagentInfo":{"dataSlotIndex":2,"quantity":1,"reagent":{"currencyID":"unknown","itemID":245806}},"slotIndex":4,"source":0}},"skillLineAbilityID":52516,"spellID":1230032,"tipAmount":695259},"10":{"claimEndTime":0,"consortiumCut":38253,"expirationTime":1796569473,"isFulfillable":false,"isRecraft":false,"itemID":245760,"minQuality":0,"npcRewards":{"1":{"count":1,"currencyType":"unknown","itemID":"unknown"},"2":{"count":1,"currencyType":"unknown","itemID":"unknown"}},"orderState":2,"orderType":3,"ordinal":10,"reagentState":1,"reagents":{"1":{"isBasicReagent":true,"reagentInfo":{"dataSlotIndex":2,"quantity":1,"reagent":{"currencyID":"unknown","itemID":236950}},"slotIndex":2,"source":0},"2":{"isBasicReagent":true,"reagentInfo":{"dataSlotIndex":1,"quantity":1,"reagent":{"currencyID":"unknown","itemID":245802}},"slotIndex":3,"source":0},"3":{"isBasicReagent":true,"reagentInfo":{"dataSlotIndex":2,"quantity":1,"reagent":{"currencyID":"unknown","itemID":245806}},"slotIndex":4,"source":0}},"skillLineAbilityID":52513,"spellID":1230029,"tipAmount":765063},"11":{"claimEndTime":0,"consortiumCut":31925,"expirationTime":1796051246,"isFulfillable":false,"isRecraft":false,"itemID":245879,"minQuality":1,"npcRewards":{"1":{"count":1,"currencyType":"unknown","itemID":"unknown"}},"orderState":2,"orderType":3,"ordinal":11,"reagentState":1,"reagents":{"1":{"isBasicReagent":true,"reagentInfo":{"dataSlotIndex":3,"quantity":2,"reagent":{"currencyID":"unknown","itemID":251285}},"slotIndex":3,"source":0}},"skillLineAbilityID":52534,"spellID":1230050,"tipAmount":638508}},"interface":120105,"kind":"orders","locale":"enUS","observedTime":1796027488,"player":"current player","probeVersion":"0.1.1-dev","profession":{"child":2913,"config":37461002,"expansion":11,"learnedPrimary":true,"parent":773,"profession":13,"sourceCounter":1,"staged":false,"visible":true},"provenance":"cached; query and age unknown","rewardCredit":"unknown","schema":1,"shoppingReduction":"not applied","source":"manual session observation; native behavior unverified","version":"12.1.5"}
```
PRIMARY focused assessment: PASS for this supplied cached-order capture on reported0.1.1-dev/
client12.1.5 build70961/interface120105, own ready2913/773/13 context/sourceCounter1/config37461002/
staged false. Latest attempt/capture agree orders/complete;121scheduled units, publish phase,
5begun captured reads (context guards additional),333projections/121list steps/485encoded nodes.
Eleven entry ordinals with19reagent rows and19reward rows account for these work counts; no
claimed observation qualified. These are11CACHED entries, not a full/live available-order count.
PRIMARY read-only supplied-JSON parse/accounting check PASS:484model fields/495total fields,
all three local work counters match independently counted projected/list/node structure and
their sum939fits121*8local allowance. Metadata captured-read count5fits frame cap. This checks
report structure/accounting, not per-frame native timing or total cache completeness.
All isFulfillable flags false stay raw; orderType3/reagentState/source enums are not decoded
without separate evidence. Missing reward item/currency IDs remain unknown despite count1;
currency3261/count30 is observed in three reward rows, not named, credited or earned here.
No reward links/labels/names/identities are guessed. Coverage/availability/cache-age/provenance
remain unknown, claimed absence is NOT established, shopping reductions not applied.

This closes the focused B1 batching/counter follow-up only. Historical0.1.0-dev512/unit_budget
failure remains preserved, not retroactively PASS or assumed to have the same cached workload.
121scheduled units is not duration/FPS/performance acceptance. No agent game access/installed
byte verification, craft/claim/request/fulfillment or actual order/reward feasibility inferred.
No repeat capture or accepted control/context/recipe/bank test required. Native order collection
now has a focused successful0.1.1-dev observation; earlier native4PASS/1INCOMPLETE receipts retain
their version/scope, not universal5/5new-version certification. Other open feasibility and bank/
Warband/unsafe-context/permission/integration/route gates remain unchanged.

### G02 — Approved read-only Midnight Inscription route validation

**Goal/why/authority:** user answered “Yes” to the proposed bounded read-only route/content
validation pass after B1's focused native success. Turn approved guide design into an evidence-
classified route proposal, material dependencies, access milestones, Budget-stop rationale/
limits, remaining gates and next implementation contract FOR APPROVAL. Research is executable;
production implementation, new probe code, game actions and arbitrary gap-filling are not.
Native successful context/one recipe/closed-bank/cached-order/control observations above retain
their exact scopes, not complete catalogue/skill/reward/stock-usability proof.

**Files/ownership:** PRIMARY performs research/review/documentation, no delegated writer or
child agents. Write only NEW `docs/guides/g02-route-validation.md` and ordinary GP01_RUN_STATE
body in TASKS. New path absence checked. All eight accepted probe paths at manifest
db03381bfdc326554ecff95a074f19e6451648d6fa281a27b9e79acc59393a3e,227protected baseline files,
original normalized TASKS/A1/B1, accepted native packets and previous G01/design remain frozen.
G02 report is an explicitly authorized extra untracked research path, not a probe/package file.
PLAN/README/AGENTS/config/source/fixtures/accepted validation doc/evidence unchanged. No source
task becomes executable because its proposed contract is written in the report.

**Evidence questions:** (a) Knowledge-ready access requirements, not one assumed skill number;
(b) build-neutral trainer/first-craft leveling blocks and optional known-recipe branches;
(c) conflicting late skill bands, specialization selection versus point investment versus
recipe acquisition; (d) profession-specific Budget stop justified by costs/access, not an
arbitrary25/50/90/95; (e) exact recipe/item identity, deterministic outputs, quality-alternative
slots and retained-intermediate dependencies; (f) first-craft eligibility/catalogue completeness/
reward deduplication; (g) smallest next guide-engine/Midnight-pack scope that can honestly run
without unresolved native/action/integration claims. Preserve unknowns/conflicts explicitly.

**Method/validation:** public read-only sources (official statements/client declarations where
applicable, then attributed secondary guides/databases) with URL/date/context/short evidence
excerpts; triangulate, don't treat consensus/search snippets as target-client proof. Use supplied
native facts first, do not rerequest accepted tests or user ID research. No credential/secret/
installed/runtime inspection or Blizzard API authentication. No external code imports/execution,
downloads/install, changes to Knowledge/build/equipment, purchases/crafts/order requests or
Auctionator invocation. Missing price/skill/catalogue evidence must block corresponding claims,
not the research report. No new in-game task unless separately justified/proposed/approved.
Read-only local document/source/fingerprint/JSON/arithmetic checks allowed after inspection;
no production Lua/crash work or redundant414fixture rerun for report-only changes. Check source/
baseline identities and documentation links/formatting; new-file UTF-8/EOF checks explicitly.

**Four-piece queue:** [x]1 Planning — scope/boundaries/evidence questions; [x]2 Research —
milestones/leveling candidates/BOM/Budget sources; [x]3 Review — PRIMARY evidence/conflict/gate
audit (not independent verification); [x]4 Documentation — report and proposed next contract.
**Run state:**4/4complete; G02 research/report accepted by PRIMARY at its partial-evidence scope.
No independent review claimed.
New [G02 report](docs/guides/g02-route-validation.md) records source register, per-source access
gates, conditional route blocks, native sample BOM, unresolved Budget/max-skill/first-craft gates
and proposed evidence-prerequisite/shared-engine/Midnight-pack pilot contracts, NOT executable.
Six PRIMARY check groups6/6PASS,0failed/incomplete/unrun:1inspected `python3 -B tools/check_guide_probe.py`
(227protected/original contracts/normalized TASKS/HEAD/index/dev isolation);2inspected
`python3 -B tools/check_dashboard.py` (167Markdown/889local links/eight diagnostic hashes);
3read-only stdlib report UTF-8/EOF/whitespace/fences/nine sections/ten sources/eight blocks;
4six JSON packets parse/sample schematic/BOM ceiling/65Azeroot/order row-field-counter arithmetic;
5accepted eight-file manifest/six JSON fence bytes/exact untracked scope including G02report;
6`git diff --check -- TASKS.md docs/guides/g02-route-validation.md` exit0. New untracked report
format covered explicitly by3, not Git diff. PRIMARY only; no independent verification/Lua/
native/API/route/economic acceptance claimed. No source/native actions or Git mutations.
Public-source research complete: Knowledge access gates differ; treatise95/100conflict unresolved,
no fresh prices/complete target-build catalogue. These block route claims, not report completion.
Pre-documentation check PASS: accepted eight-file manifest db03381bfdc326554ecff95a074f19e6451648d6fa281a27b9e79acc59393a3e,
227protected/original contracts/HEAD/index unchanged. Six TASKS JSON fences aggregate SHA256
18f854f3f8bb259ddedf7f3d836dc8e665862df399be33d30861e550180eb847; retain across G02 edits.
No writer/source work/native requests started. Research remains PRIMARY, not independent review.

**Findings/remaining gates:** candidate build-neutral early trainer/first-craft blocks only;
Knowledge-ready is per-source access, not automatic skill25completion. Treatise95/100conflict,
full build-neutral max route, economic Budget stop, complete first-craft reward catalogue and
whole-route BOM remain unresolved. Orders/bank/actions/Auctionator gates unchanged. These
limit claims, not report acceptance; no active writer/check job or executable source queue.

**G02 handoff at completion (superseded by G03 below):** report G02 outcome and await approval for the proposed bounded G03
development-only catalogue/recipe evidence checkpoint, then a separately scoped shared-engine/
Midnight-pack planning pilot. Neither proposal is executable; exact source manifest/contracts/
budgets/design and local-test scope need preparation/approval before writer launch. No new
native test is requested. No local B1/native task is reopened; existing metadata and accepted
checks need not be requested again. No gameplay/crafting/order request/claim/Auctionator action,
packaging, stage/commit/push/publication or production guide code is authorized by G02.

### G03 — Catalogue/recipe evidence and clarified Budget-stop policy

**Current authority2026-11-30:** user clarifies that a logical profession-specific Budget
stop normally exhausts useful trainer recipe unlocks, then carries available recipes to a
suitable skill band (green is a candidate), before restricted/costly progression such as
Spark recipes dominates. This is NOT a universal mandatory green cutoff, fixed skill or
price-optimized threshold. Prices remain explanatory/alternative-selection evidence, not a
prerequisite to defining that practical milestone. User confirms Inscription treatises DO
reach max despite green late skill-ups; use that user-supplied content confirmation for
route planning. No mandatory Spark finish or arbitrary95cap. Do not re-request experimental
crafts to resolve the historical source disagreement. Exact transition/probability is not
new native evidence; learned-recipe/build access remains a separate condition.

User is “happy to continue with recommended next steps”: proceed with bounded read-only
G03 catalogue/recipe research and prepare any necessary development-only extension contract.
No production/probe implementation, native test/install/gameplay/Git operation inferred.
Confirmed refinement supersedes G02's price-backed-stop prerequisite and unresolved treatise
cap claim for current planning; G02 stays frozen as historical research. PLAN reconciliation
belongs to the next explicit protected-baseline transition, not a silent edit of227frozen
identities. This current clarification is durable here and in the linked G03 report meanwhile.

**Exact write manifest/ownership:** PRIMARY only, ordinary GP01_RUN_STATE body in TASKS and
NEW `docs/guides/g03-catalogue-evidence.md` (absence checked). No agents/writers. PLAN/design/
G01/G02/source/fixtures/README/AGENTS/config/installed files unchanged. Preflight PASS original
contracts/227protected/HEAD/index/source manifest db03381bfdc326554ecff95a074f19e6451648d6fa281a27b9e79acc59393a3e;
six JSON fences aggregate18f854f3f8bb259ddedf7f3d836dc8e665862df399be33d30861e550180eb847;
G02 SHA256 ba0a72e68b9e6f9f0b86c7dec4508e36ae434559502ab6e4a7f88ade0e6ab285.

**Evidence scope/limits:** retrieve pinned target-era native UI/API declarations and public
recipe-link catalogue; distinguish enumeration coverage from complete first-craft rewards,
relative difficulty from gain probabilities, trainer acquisition from learned state, and
spell/item/ability IDs. Correlate exact supplied native IDs, not names as keys. No denied
database retries, credentials, external-code execution/import, downloads/install, UI filter
mutation, whole-runtime dumps, order/Auctionator calls or repeated accepted checks. Prepare
bounded pages/fields/guards/budgets/test and file manifest IF further probe code is needed;
that proposal is not an executable writer queue. No new game procedure requested.

**Four-piece queue:** [x]1 Planning — clarified policy/scope; [x]2 Research — catalogue/
identity/difficulty/API evidence; [x]3 Review — PRIMARY coverage and next-probe contract;
[x]4 Documentation/testing — report/preservation/link/format checks.
**Run state:**4/4complete; PRIMARY G03 research/report acceptance at stated source-only scope.
[G03 report](docs/guides/g03-catalogue-evidence.md) records current user clarification, pinned
client-source semantics,29linked candidate IDs/eight fixed pages and exact proposed GP01-C1
nine-file source contract (approval required). Native list uses filtered IDs and normalizes
recipe chains; it cannot certify independent-reward catalogue coverage. Nullable difficulty
supports current band observation, not numeric probabilities/future thresholds. No complete-
catalogue or new native gain-band claim. No blocker to report, no source writer/job.
Six PRIMARY check groups6/6PASS,0failed/incomplete/unrun:1inspected `python3 -B tools/check_guide_probe.py`
preservation/dev isolation/original contracts/227protected/normalized TASKS/HEAD/index;
2inspected `python3 -B tools/check_dashboard.py` (168Markdown/893local links/eight diagnostic hashes);
3report UTF-8/EOF/whitespace/seven sections/29unique sorted IDs/eight4-or-1pages/nine proposed paths;
4four retrieved sources/29exact secondary spell-link ID-label pairs/API fields/difficulty enum/
native filtered-normalized list assertions;5accepted eight-file source manifest/G02/six JSON
fences/exact untracked set with G02+G03 preserved;6scoped `git diff --check` exit0. Untracked
report format checked explicitly by3. No Lua/native rerun or independent verification claimed.

**G03 handoff at completion (superseded by C1 below):** report G03 completion and request approval for the report's proposed
GP01-C1 nine-file development-only extension and full local tests. No source queue executable
until that scoped approval and active implementer contract are recorded; no writer/check job
active. User manual install/update/new native capture and protected-baseline/PLAN reconciliation
remain separate. Do not retest accepted procedures or experimentally re-prove treatise-to-cap.

### GP01-C1 — Approved candidate-page probe extension

<!-- GP01_C1_START -->
**Goal/why/authority — revision C1.1,2026-11-30:** user answers “Yes” to implementing the
G03 development-only extension and running its local tests. [G03 specification](docs/guides/g03-catalogue-evidence.md#proposed-gp01-c1-extension-contract)
is now implementation/local-test scope, with the settled details below. Add manual fixed
candidate pages and missing difficulty/source/category observations to support practical
Budget-stop curation. User-confirmed treatise-to-cap remains accepted planning content,
not something to experimentally prove. No production guide, installation, native test,
game action, packaging or Git mutation is authorized. Platform review N/A: no CI/AWS/hosting/
IAM/release tooling or production security-boundary change; dev-only local observation code.

**Ownership/files:** one synchronous implementer, no children; serial checkpoints2then3,
independent STATIC verifier4, PRIMARY5. Writer owns ONLY these nine paths:
1. `CraftArmy_GuideProbe/Capture.lua` — fixed catalogue pages and recipe fields.
2. `CraftArmy_GuideProbe/Core.lua` — validation/export support only if needed; retain limits.
3. `CraftArmy_GuideProbe/Commands.lua` — manual catalogue command, progress/help/window.
4. `CraftArmy_GuideProbe/SelfTests.lua` — retain all414old fixtures/bodies, add full C1coverage.
5. `CraftArmy_GuideProbe/CraftArmy_GuideProbe.toc` —0.1.2-dev, same interface/order/dev boundary.
6. `tests/guide_probe.lua` — runner/registration only if needed; retain isolation.
7. `tools/check_guide_probe.py` — version/C1structure, retain all original identity checks.
8. `docs/guides/guide-probe-validation.md` — append C1scope/receipts, preserve prior evidence.
9. `TASKS.md` — ONLY C1 Run state/report-back after GP01_C1_END and before GP01_RUN_STATE_END.
PRIMARY owns contract/approvals/review/acceptance; never edits assigned files while writer runs.
No new repo files, no other changes. G01/G02/G03,PLAN/design/README/AGENTS/config,production/
diagnostics/evidence and original immutable baseline/A1/B1 stay frozen. No baseline rebase.

**Comparison/preflight:** actual dirty/untracked accepted0.1.1-dev baseline, NOT HEAD-only.
PRIMARY baseline copies (read-only for children) at `/tmp/opencode/craftarmy-gp01-c1-baseline-fo0d83ai/`
have the same relative eight owned paths. PRIMARY verified aggregate
db03381bfdc326554ecff95a074f19e6451648d6fa281a27b9e79acc59393a3e using sorted path+NUL+SHA256+LF.
Baseline per-path SHA256 (plain text, not new native packets):
```
e11041c8eb55fdbccd5b21dffa48f3e5f0e8ed229d81e65c52be6bd8511734c3 CraftArmy_GuideProbe/Capture.lua
f199a014e31919a7f78aad0f1e6058f7c87c2c6539f189ea320b2329154ea500 CraftArmy_GuideProbe/Commands.lua
76f9ca86259d62d155dda6ad6f16fb78377c518fbb59dfac4bf8a18ca1a11529 CraftArmy_GuideProbe/Core.lua
7fc5b5b825e1a8fb9dd64e90816044067716cb329dfd6efb77cd112b731a54cf CraftArmy_GuideProbe/CraftArmy_GuideProbe.toc
ae1f56ecfa5f1ffd8ee35a8e156c092950d43f69cc19d36eeaeda92e931bfb89 CraftArmy_GuideProbe/SelfTests.lua
83a77876348d2434ad18068d6ba76a9e5fa48d3968842d2cf307627e80c63a00 docs/guides/guide-probe-validation.md
e8095376930aa66d92234642c51758e31fad83ad4249f1b95d51417d91ca5947 tests/guide_probe.lua
5c63df85afa83ef788159b800104b858d78674b6d32f425103cc272a252811ee tools/check_guide_probe.py
```
Existing227protected identities/original normalized TASKS/A1/B1/baseline/HEAD/index checks
stay exact. G02SHA256 ba0a72e68b9e6f9f0b86c7dec4508e36ae434559502ab6e4a7f88ade0e6ab285;
G03SHA256 0ab715ddc1b68e5274a84d2b75858c68c4b4da20065f0b5bde7f5f70253e0ecc;
six JSON fence aggregate18f854f3f8bb259ddedf7f3d836dc8e665862df399be33d30861e550180eb847.
Exact untracked set is original protected extras+eight owned paths+G02+G03 minus tracked
paths. Candidate source hashes change legitimately; original baseline copies never change.

**Design — settled executable behavior:**
- Fixed inventory exactly G03's29ascending IDs, version1, pages1..8 of4entries (last1).
  `/cagprobe catalogue <page>` requires one decimal integer token1..8, no other arguments;
  missing/invalid/fractional/out-of-range/extra tokens never start a job or change old data.
  api.Start("catalogue",page) validates integer1..8 as well. Page is never a recipe/item ID.
  No automatic all-pages traversal; no API enumeration/filter setters or implicit page memory.
- Catalogue uses own ready visible unstaged tuple773/2913/13/11, A1trust boundary and B1
  scheduler; include inventory invalidation like recipe because returned eligibility may
  depend on inventory. Orders tab/focus is NOT required for catalogue. Prior commands unchanged.
- Model kind catalogue, inventoryVersion1, page/pageCount8/candidateTotal29, start/end ordinal,
  requestedCount4-or-1, processedCount including terminal unknown/excluded rows, rows in fixed
  order, coverage exactly `curated candidates; not exhaustive`. Common build/probe/time/context
  metadata retained. Complete means this page collected, never full catalogue/reward coverage.
- Per row always requested recipeID, membership and explicit status. Guarded membership read
  first: true permits further info/first-craft reads, false yields excluded row, nil yields
  unknown row. Other types/secret/API error/malformed structures fail entire attempt safely.
  False/unknown membership MUST NOT call GetRecipeInfo/IsRecipeFirstCraft for that row.
- Qualified info table requires matching positive recipeID; projection preserves abilityID,
  learned/firstCraft/disabled/craftable,canSkillUp/numSkillUps/maxTrivialLevel,previous/next IDs,
  plus relativeDifficulty/sourceType/categoryID. Separate firstCraftAPI, no merged reward claim.
  Nil info is explicit unknown info/status, not learned=false; when membership true the separate
  firstCraftAPI read may still be collected even with nil info. Missing optional fields unknown.
  ID mismatch or malformed returned table fails safely; no partial/new publication.
- relativeDifficulty optional integer0..3; sourceType/categoryID optional nonnegative integer
  (zero retained raw, NOT decoded as trainer/absence). Invalid/nonfinite/negative/fractional
  raw values fail safely. Same three optional fields added to individual recipe info with
  identical validation; preserve every old observation field, command and failure behavior.
- No bulk schematics/requirements/operation preview/chain following. Existing individual
  recipe command remains path for detailed material/output evidence. No label-as-ID matching,
  character identifiers, localized requirement prose, order instance/customer or extra dumps.
- Retain one captured read attempt/frame, eight local checkpoints/frame,512scheduled frames,
  100ms callback stop,512export fields/64KiB and500model fields/64512bytes after12field/1024byte
  diagnostics reserve; existing table/depth/string caps/five complete captures unchanged.
  All new data reads/projections/list processing/encoding respect shared quotas; no phase reset.
  Unknown/excluded rows explicit; fail budget/secret/error/drift/cancel/reentrancy preserves old
  success and latest-attempt failure separately. No hidden truncation/limit raise/field removal.
- Keep session-only dev boundary;0.1.2-dev metadata/export match. Do not query orders,
  Auctionator, UI filters, training, purchases, craft/recraft/salvage, reset/Knowledge/gear/
  Concentration changes, network or force-load. No load-time capture/production DB bridge.

**Five serial pieces/dependencies:**1PRIMARY planning complete before dispatch;
2writer capture/model/fields/new fixture checkpoint (only Capture/Core/SelfTests plus C1run
state writes), return;3SAME writer commands/version/checker/docs/full tests after PRIMARY
checkpoint (all nine manifest paths), return/freeze;4independent full static source/fixtures/
contracts review (read-only, no executable retry following prior role denials), PRIMARY
persists findings, same writer corrects if needed;5PRIMARY exact-revision local acceptance.
Never count implementation as review/acceptance. No installation/native permission follows.

**Tests — inspect scripts before running; installed tools only, no dependencies:**
Writer2focused/full fixtures and luac parse allowed; version/checker mismatch during partial
checkpoint is reported explicitly as pending3, not falsely fullPASS. Writer3 and PRIMARY5
must each complete six groups with separate attribution:
1. `python3 -B tools/check_guide_probe.py` — all original identity/protected checks+C1structure.
2. `python3 -B tools/check_dashboard.py` — existing production/diagnostic/docs local links.
3. `lua5.1 tests/guide_probe.lua` — full old414+new fixture correctness/stress, no coverage cut.
4. `luac5.1 -p CraftArmy_GuideProbe/Core.lua CraftArmy_GuideProbe/Capture.lua CraftArmy_GuideProbe/SelfTests.lua CraftArmy_GuideProbe/Commands.lua`.
5. Read-only stdlib snapshot/hash/UTF-8/EOF/untracked-scope check against this baseline plus
   all immutable original contracts/G02/G03/sixJSON; compare old test definitions/bodies to
   preserve coverage, only documented necessary version-expectation updates allowed. Count
   actual coverage growth. Independently check fixed29IDs/pages/shared scheduler/export limits.
6. `git diff --check -- TASKS.md CraftArmy_GuideProbe tests/guide_probe.lua tools/check_guide_probe.py docs/guides/guide-probe-validation.md`.
Required new cases: every page/boundary/invalid argument;29IDs exact; member false/nil blocks
later reads; nil info versus learnedfalse; malformed/secret/error fields, first-craft conflicts;
all4difficulties/unknown/source-category0/missing/invalid; ID mismatch; profession/identity/
inventory/source/config drift and reentrant replacement; cancel/close/combat; retain prior
recipe/inventory/order/page; quotas/nearfield-byte-time-unit exhaustion; no dropped rows/fields;
no auto page continuation; forbidden calls; controller/window; preserve old orders/B1stress.
No fresh native suite, accepted-check repeats, extra snapshots or gameplay experiment.

**Report back/persistence:** at every stop writer updates only C1run state below: done piece,
exact commands/pass/fail/incomplete/unrun counts, blocked/deferred groups, per-path candidate
hashes+aggregate, immutable/scope comparison, original414fixture retention, next action. Include
complete concise command/output receipt here and detailed validation doc only when owned3.
Return agent-handoff envelope. Unexpected architecture/API uncertainty blocks affected work
for PRIMARY; no unapproved defaults. PRIMARY persists reviewer full findings/exact candidate/
static-only limits and acceptance gate before advancing. No Git/release/install authority.
<!-- GP01_C1_END -->

**C1 Run state — LOCALLY ACCEPTED,5/5complete (PRIMARY,2026-12-02).**
[x]1 Planning — PRIMARY contract/dev boundary; [x]2 Implementation/testing — capture/model/
fixture checkpoint; [x]3 Implementation/testing — commands/version/checker/docs/full validation;
[x]4 Review — independent full static re-review PASS/C1-R1closed;
[x]5 Acceptance — PRIMARY exact candidate LOCAL PASS.
No active writer/check/capture job. WRITER6/6, independent STATIC PASS and PRIMARY6/6 remain
distinct. Independent executable checks NOT RUN after prior role denials; no retry authority.
No installation/native/gameplay/Git/network/dependency operation performed. Source0.1.2-dev
NOT user-updated/native-validated here.

**Piece2 done:** changed ONLY Capture.lua and SelfTests.lua, plus this C1 run-state body.
Core.lua needed no change; all six remaining owned source/test/tool/doc paths are exact baseline.
Capture now accepts pure `Start("catalogue",page)` integer1..8 and collects only that fixed
page from the29G03 IDs. It retains explicit membership/status/unknown/excluded rows and
separate firstCraftAPI, never follows chains or collects schematics/requirements/orders/
Auctionator for a page. Nil info is unknown; unavailable membership never permits later
row reads. Qualified rows keep every old recipe-info field plus the three validated raw
difficulty/source/category fields, also added to individual recipe capture. Existing A1/B1
ownership, read/local/frame/export quotas and inventory invalidation apply without reset or
limit change. Common metadata and private-copy/five-success retention remain intact.

**Checkpoint validation — WRITER,2/2 approved executable groups PASS;0failed/incomplete in
this final series.** After reading runner/all four sources and relevant fixture helpers:
1. `lua5.1 tests/guide_probe.lua` — exit0, `706/706 pure Guide Probe full fixtures passed;
   native behavior UNVERIFIED`. Final candidate has414old+292new cases. All original414
   definitions/bodies/helpers/runner retained byte-for-byte: removing only the additive C1
   block reconstructs baseline SelfTests SHA256
   `ae1f56ecfa5f1ffd8ee35a8e156c092950d43f69cc19d36eeaeda92e931bfb89`.
2. `luac5.1 -p CraftArmy_GuideProbe/Core.lua CraftArmy_GuideProbe/Capture.lua CraftArmy_GuideProbe/SelfTests.lua CraftArmy_GuideProbe/Commands.lua`
   — exit0, no output (parse only).
Earlier incremental complete-suite/parse pairs also exited0:663/663, then706/706. The final
706/706 run follows the additional exact500field/64512byte boundary assertions; no failed
Lua/parse run was hidden. Mocked shapes/timing/quota instrumentation are not native evidence.
New coverage includes all eight pages/29IDs, page bounds/invalid pure requests, false/nil
membership short-circuit, nil info vs learnedfalse, every info field missing/secret/malformed,
difficulty0..3/unknown/invalid, source/category0/upper bounds, conflicting first-craft flags,
last-row atomic failure, all context/read/yield/final-notified ownership and inventory guards,
cancel/close/combat/replacement, retained recipe/inventory/order/page, privacy/forbidden-call
spies, copied views/no automatic continuation, shared per-frame quotas and synthetic exact/
over field/byte/512frame limits. Original orders/B1 stress cases remain fully executed.

**Ancillary read-only preservation receipts — WRITER PASS, not final group5 completion:**
`python3 -B -` inline stdlib preflight verified all eight readable baseline-copy file bytes
against current accepted0.1.1-dev and aggregate db03381bfdc326554ecff95a074f19e6451648d6fa281a27b9e79acc59393a3e
before edits. C1.1 body hashing excludes the opening marker's newline and retains the trailing
newline; its exact hash matches the contract. Subsequent stdlib fingerprint/UTF8/EOF/trailing-
whitespace assertions used only the inspected checker's `sha`/`digest`/`index_data` helpers
(via `runpy.run_path`, NOT `check()`), exact original BASELINE/A1/B1/C1 marker-body hashes,
original normalized TASKS,226tracked paths/227protected identities, G02/G03, unchanged HEAD/
index, all eight candidate formats and the original414 source reconstruction: PASS.
All six JSON bodies parse; concatenated-body digest is
`8a1ceb7abd625f3e7cd74db98965293beb66cd62f9384ebb71f685c61eff98ac` (this explicitly different
concatenation receipt does NOT replace PRIMARY's original fence aggregate). The complete
TASKS bytes outside ONLY this C1 run-state body hash to
`16b95e5571e0153ac8f440989f61609f492cbcf6a5c321d822a0582c7bc14874`; closing verification must
keep that value, preserving all earlier native JSON/contracts/history literally.
Closing stdlib verification after this run-state write PASS: that exact outside-body digest,
candidate aggregate/227protected/HEAD/index, TASKS whitespace,29IDs exactly matching the G03
table/eight page counts, and unchanged1read/8local/512frame/100ms scheduler thresholds.
An ancillary dedicated-tool directory listing of the external baseline-copy directory was
DENIED `external_directory` AFTER the successful shell preflight. No retry/bypass followed;
later checks use supplied fingerprints/original-source reconstruction, not that denied path.
This does not block piece2; PRIMARY retains its separately attributed baseline-copy evidence.

**Candidate freeze at piece2:** sorted path+NUL+SHA256+LF aggregate
`d74f5262f90f2b8dca2a50af159a86a2ac25a8cde93786ed223189a2dc2bc08c` over these eight paths:
```
745160ece1b43ada145235472c6373bd10ab34173412327c7e0084f6a8e83372 CraftArmy_GuideProbe/Capture.lua
f199a014e31919a7f78aad0f1e6058f7c87c2c6539f189ea320b2329154ea500 CraftArmy_GuideProbe/Commands.lua
76f9ca86259d62d155dda6ad6f16fb78377c518fbb59dfac4bf8a18ca1a11529 CraftArmy_GuideProbe/Core.lua
7fc5b5b825e1a8fb9dd64e90816044067716cb329dfd6efb77cd112b731a54cf CraftArmy_GuideProbe/CraftArmy_GuideProbe.toc
0ba53108c05e5b3ffccbe5fe9d6b5e84a5088889ff587535c96e84e37e9b45e5 CraftArmy_GuideProbe/SelfTests.lua
83a77876348d2434ad18068d6ba76a9e5fa48d3968842d2cf307627e80c63a00 docs/guides/guide-probe-validation.md
e8095376930aa66d92234642c51758e31fad83ad4249f1b95d51417d91ca5947 tests/guide_probe.lua
5c63df85afa83ef788159b800104b858d78674b6d32f425103cc272a252811ee tools/check_guide_probe.py
```

**Historical piece2 remaining/pending3 (fulfilled below):** then-final six-group validation2/6PASS (groups3/4), group5
PARTIAL as attributed above (exact untracked-scope/final comparison still pending), groups1/2/6
UNRUN; none falsely waived. Catalogue slash parsing/controller/help/window cases are NOT yet
implemented/tested. TOC/export still0.1.1-dev deliberately at this bounded checkpoint; updating
both to0.1.2-dev and the single necessary old version expectation belongs to3, together with
checker C1 enforcement/docs. No final integration/isolation/review/acceptance claim.
**PRIMARY checkpoint2 coordination2026-12-01:** writer return/durable receipts read; user-visible
2/5progress and706/706writer fixture result reported. Proceed with SAME implementer
`ses_dd3b26c8cffeKjCWnhv3hfFaIQ` piece3 only. Preserve ancillary denied external-directory
listing: do NOT retry/access the denied directory via another tool/role; use recorded PRIMARY
baseline fingerprints and old source reconstruction evidence instead. No independent executable
retry or acceptance implied. No source/contract design change at this checkpoint.
**Piece3 implementation/testing done — WRITER,2026-12-01:** SAME writer resumed after PRIMARY
reported2/5. Revalidated exact C1.1 body, piece2 aggregate d74f5262f90f2b8dca2a50af159a86a2ac25a8cde93786ed223189a2dc2bc08c
and TASKS outside-C1-state digest before editing. No external baseline-directory read/listing/
retry was attempted. Added strict manual catalogue parser/help/controller routing, all-page
window/status/copy/no-autocontinuation, invalid-command no-read/no-replacement, all relevant
event/close/cancel and UI/final-progress reentrancy cases. Export and TOC now match0.1.2-dev.
Checker adds C1.1/exact-outside-state/G02/G03/six-JSON/29ID-page-parser-field-quota/original414
and name-only local-ignore exact-untracked protections while retaining every original
baseline/A1/B1/227protected/normalized TASKS/HEAD/index/dev-isolation check. Validation doc
APPENDED C1 scope, limits, evidence attribution, exact reproducible group5 command/receipts;
its entire earlier prefix reconstructs SHA25683a77876348d2434ad18068d6ba76a9e5fa48d3968842d2cf307627e80c63a00.
Core.lua and tests/guide_probe.lua remain baseline-identical; no new repo file or other edit.

**Coverage/retention:** final766cases =414original +292piece2 +60piece3; no skipped/expected-PASS
or reduced stress tests. Exactly ONE necessary old assertion changed: B1 source-provenance
test's probeVersion0.1.1-dev→0.1.2-dev. Removing the additive C1 block and normalizing only that
assertion recovers the entire original SelfTests file SHA256
ae1f56ecfa5f1ffd8ee35a8e156c092950d43f69cc19d36eeaeda92e931bfb89. All other original414 bodies,
helpers and runner remain literal. Pure mocked/API/quota/timing tests are not target-client
schema, permission, responsiveness, recipe catalogue or reward/skill-gain evidence.

**Piece3 full final validation — WRITER6/6PASS,0failed/0incomplete/0unrun in final series.**
All scripts/modules inspected first. Exact commands and actual output receipts:
1. `python3 -B tools/check_guide_probe.py` — exit0; exact dev-only TOC/order/no persistence/
   dependencies, all eight UTF8/EOF/whitespace files, original baseline/A1/B1/C1.1/227protected/
   normalized TASKS/C1-only-state/G02/G03/sixJSON/HEAD/index,0.1.2-dev parity,29IDs/eight pages/
   parser/fields/shared quotas/414reconstruction/exact untracked set PASS. Source isolation,
   NOT a release archive check or Lua/client execution.
2. `python3 -B tools/check_dashboard.py` — exit0;17required files/exact production TOC/order/
   paths/metadata/isolated DB/no dependencies;168Markdown/896local links and anchors/eight
   frozen diagnostic hashes PASS. Structural only.
3. `lua5.1 tests/guide_probe.lua` — exit0; `766/766 pure Guide Probe full fixtures passed;
   native behavior UNVERIFIED`.
4. `luac5.1 -p CraftArmy_GuideProbe/Core.lua CraftArmy_GuideProbe/Capture.lua CraftArmy_GuideProbe/SelfTests.lua CraftArmy_GuideProbe/Commands.lua`
   — exit0; no output. Parse only.
5. `python3 -B -` with the EXACT complete inline body under
   `docs/guides/guide-probe-validation.md#c1-local-validation-and-reproducible-preservation-check`
   — exit0; all protected/immutable/format/scope checks via inspected checker plus original414
   reconstruction, earlier documentation-prefix retention, independent G03-ID/page/shared-cap
   assertions PASS; all eight hashes and aggregate printed below. Uses supplied baseline
   fingerprints and reconstruction, NOT new baseline snapshot access or HEAD-only comparison.
6. `git diff --check -- TASKS.md CraftArmy_GuideProbe tests/guide_probe.lua tools/check_guide_probe.py docs/guides/guide-probe-validation.md`
   — exit0; no output. Groups1/5 also cover untracked-file UTF8/EOF/whitespace; no staging.

**Full-series attribution/failure history:** initial integration fixture766/766 and probe
checker both exit0. First six-group attempt then stopped honestly with1PASS/1FAIL/4UNRUN:
group1PASS, group2exit1 with two `broken local link ... -> p` errors from the Markdown scanner
misreading bracket-indexed Python calls in the new fenced preservation example; groups3–6
UNRUN due fail-fast. Bound the local digest helper in that example (no checker weakening,
production edit or fixture-semantic change). Subsequent six-group series6/6PASS; after a
receipt-only doc append, final full six-group rerun again6/6PASS/766of766 for the freeze below.
No failed Lua/parse run in piece3; first-series docs failure remains historical, not relabelled.
Prior role executable denials and baseline-directory denial remain unchanged/not retried.
Post-run-state closing groups1/2/5/6 all exit0: checker,168documents/896links, exact documented
preservation command plus asserted final aggregate, scoped whitespace. Runtime source,
fixtures, checker and validation doc remain byte-identical to the final six-group freeze.

**Final candidate freeze for review:** sorted path+NUL+SHA256+LF aggregate
`6ab48d5d67bc0747ceefdad8ace9e7c37b019d7874cbb8214e2a4650bb5dbdd8`:
```
b19dc560553a967b2de7b3eb5807a2ea1d04f48e5d6065da08c91e9bc1afe1a6 CraftArmy_GuideProbe/Capture.lua
dd6aaf71cc1c2015da9572b0708b5bb7fcfd53fc2a1b1a022d09090c41b9dbcb CraftArmy_GuideProbe/Commands.lua
76f9ca86259d62d155dda6ad6f16fb78377c518fbb59dfac4bf8a18ca1a11529 CraftArmy_GuideProbe/Core.lua
b35415ce54126220fc7446e9003c04847beba226148b406cf789f44123069e45 CraftArmy_GuideProbe/CraftArmy_GuideProbe.toc
a5b67cb7cdb5c0c71410e7df289427e4208fca24fc014f1d542c536789fbcf9a CraftArmy_GuideProbe/SelfTests.lua
c344ccee6e5afc1a16dc450089ac5dccdf3fb57af5214c48a6aef9aae4ee6767 docs/guides/guide-probe-validation.md
e8095376930aa66d92234642c51758e31fad83ad4249f1b95d51417d91ca5947 tests/guide_probe.lua
35a46f065ee0ca50a130b6a7d9192d94c5b23deecf56d2fb590a957dd9ec73c5 tools/check_guide_probe.py
```
Compared to actual supplied accepted0.1.1-dev aggregate db03381bfdc326554ecff95a074f19e6451648d6fa281a27b9e79acc59393a3e
and piece2d74f5262..., six approved eight-manifest paths differ; Core/runner remain exact.
Tracked set226,227original protected files, G02/G03 and entire TASKS outside ONLY this C1state
remain unchanged; all six literal JSON bodies remain unchanged (including original PRIMARY
fence aggregate identity; no packet or baseline rebase). Exact expected untracked names are
eight owned paths+G01/design/G02/G03 minus tracked paths, with no extra repo output. Full
required coverage retained. All runtime source/fixtures/docs/checker are frozen for review.

**PRIMARY checkpoint3 coordination2026-12-02:** user “Usage reset, continue” resumes the
existing approved scope, not a new operation approval. Reported3/5 and writer6/6/766of766;
PRIMARY read-only fingerprint check confirms frozen aggregate6ab48d5d67bc0747ceefdad8ace9e7c37b019d7874cbb8214e2a4650bb5dbdd8
and C1.1/G02/G03 unchanged. No denied baseline access, executable review retry or new source
edit. No active writer; dispatch serial independent STATIC review next.
**Independent review1 — COMPLETE/CHANGES REQUIRED,2026-12-02:** verifier
`ses_dc9abbc1cffeJ874y5wIOgs6TG`, full static review, C1.1body3ce416ac3027653a4d69806cd02495dc5bd41a94f1044f5f0ab13edecec2462a,
candidate6ab48d5d67bc0747ceefdad8ace9e7c37b019d7874cbb8214e2a4650bb5dbdd8 vs attributed
accepted baseline db03381bfdc326554ecff95a074f19e6451648d6fa281a27b9e79acc59393a3e.
Full returned findings/scope/limitations persisted here before correction:

- **C1-R1 MEDIUM/BLOCKING — controller timing starts too late or is rechecked after collection
  already resumes.** Commands.lua224–248,262–279 at reviewed candidate. Concrete static trace:
  first-frame controller InCombatLockdown consumes101ms and returnsfalse; drive's combat call
  returns at228 without controller clock requalification, then capture.Step at246 begins its
  independent timer AFTER101ms and may perform captured GetBuildInfo before progress callback
  at247finally notices elapsed time. Corresponding preflight gap: detach/combat276–277 precede
  timer initialization278, so slow callbacks may leave a new job running rather than incomplete.
  This is actual elapsed callback work, not silent mutation by a trusted clock primitive.
  Violates retained100ms post-return stop/before-further-work requirement (B1/C1). Existing
  slow-UI/captured-pre-read tests do not cover exact controller boundaries. Introduction date
  NOT independently established; finding is in current full source, not asserted newly introduced.
  Suggested correction: timer before fallible detach/combat; requalify after combat before
  capture/selftest advances; preserve pure new-attempt initialization before fallible preflight,
  ownership semantics and limits; regress INCOMPLETE/no subsequent captured reads/old-success
  retention/callback detachment at exact boundaries.
- Otherwise catalogue identity/member gating/unknowns/projections/strict parsing/shared quotas/
  retention/privacy/dev boundaries match C1.1; no additional findings reported.
- Reviewer read/grep ONLY all eight owned files IN FULL (four Lua sources,TOC,pure runner,
  structural checker,validation guide), all fixture bodies/generators including352additions,
  old coverage/reconstruction/synthetic boundary instrumentation/forbidden spies/scheduler/
  publication/reentrancy/runner isolation; checker protection and docs/version; AGENTS/PLAN,
  complete active GP01/C1/A1/B1/run state/G03 and linked design/probe requirements.
- WRITER6/6/766fixtures/414retained+352new/reconstruction/doc-prefix retention are reported-only
  to reviewer, not independent execution. PRIMARY fingerprints/HEAD387d2d1d062fca55685c8269d5527143dde271d1/
  index digest a3f1e8e62dafa37b8ded83d05a41c0869ea9b321dbc3fb00880d82bea64ec698 likewise attributed.
  Dirty/untracked eight-path scope plus TASKS state included; Core/runner unchanged and six
  files differ as reported. Pre-existing protected user changes not classified as C1changes.
- Independent executable/hash/diff/post-review comparison NOT RUN; no denied baseline access,
  role retry, writes or native evidence. Platform review N/A as original contract. Reviewer
  requests PRIMARY reverify exact candidate after review; drift invalidates affected checks.

**C1-R1 correction scope — READY within approved C1 safety contract:** SAME writer only,
bounded Commands.lua/SelfTests.lua plus necessary C1checker coverage-reconstruction expectations
and append-only validation guide/C1run-state receipts. No change to C1.1/A1/B1/original baseline,
Capture/Core/TOC/runner/protected files/research reports. Initialize timing after pure attempt
registration but BEFORE detach/combat; recheck after those fallible preflight boundaries and
after frame combat BEFORE capture.Step or selftest runner work. Preserve original attempt/
epoch/retention and unchanged100ms/other limits; no silent trust-boundary broadening or rewrite.
Add exact slow controller-combat FRAME and command-preflight detach/combat regressions,
cover capture/catalogue and selftest as applicable, prior coherent-result retention, zero
subsequent captured reads/units, reason timing_budget, detached callbacks and newer-owner
protection. New fixtures must genuinely RED on reviewed Commands then GREEN after fix;
old766remain fully retained. Rerun full six groups with updated count/reconstruction/freeze;
preserve historical failure/review receipts. STOP for SAME independent full static re-review,
not writer self-acceptance. Earlier baseline-directory/role-execution denials remain unchanged.

**C1-R1 writer correction checkpoint2026-12-02 — local work done; review gate NOT closed.**
SAME writer revalidated reviewed aggregate6ab48d5d67bc0747ceefdad8ace9e7c37b019d7874cbb8214e2a4650bb5dbdd8,
C1.1/protected identities before editing; no drift, baseline access/retry or new authority.
Changed ONLY Commands.lua, additive SelfTests.lua, necessary checker766retention expectation,
append-only validation guide and this C1run state. Capture/Core/TOC/runner remain exactly the
reviewed hashes below. Commands now starts its existing monotonic preflight timer after pure
attempt/job registration but before detach/combat, rechecks after detach and after combat,
and rechecks frame time after combat BEFORE capture.Step/selftest work. Existing guards,
ownership/retention and all100ms/read/local/frame/export/depth/table/string limits unchanged.

**Genuine full-suite RED/GREEN — WRITER:** added27regressions BEFORE source correction, then
ran `lua5.1 tests/guide_probe.lua` against reviewed Commands SHA256
dd6aaf71cc1c2015da9572b0708b5bb7fcfd53fc2a1b1a022d09090c41b9dbcb: exit1,775/793PASS,18FAIL.
All766reviewed cases and9new replacement cases PASS. The18actual failures are the complete
Cartesian product of three boundaries × catalogue1/inventory401/selftest × profile/precise
fallback clocks, each101ms latency:
- Six `C1-R1 slow frame combat ...` cases: `fixture equality failed: 1 != 0` because a capture
  unit or selftest runner slice had already advanced before the controller's timing stop.
- Six `C1-R1 slow preflight detach ...` cases: `running != incomplete`.
- Six `C1-R1 slow preflight combat ...` cases: `running != incomplete`.
After ONLY the source timing fix, the SAME793cases: exit0,793/793PASS, native behavior
UNVERIFIED. No regression expectation or old body changed between RED and GREEN. Requirements:
timing_budget/incomplete,0new units/captured reads/runner work, old coherent model/time retained,
detached event/frame callbacks, stale callbacks harmless and privacy preserved. Nine slow
replacement cases cover all three boundaries and command kinds, proving newer zero-work
ownership survives and can finish. The genuine18RED results remain historical, not old code PASS.

**Retention/protected comparison — WRITER PASS:**793=766old+27new. Removing ONLY the C1-R1
additive block reconstructs entire reviewed SelfTests SHA256
a5b67cb7cdb5c0c71410e7df289427e4208fca24fc014f1d542c536789fbcf9a, including every766body/helper/
runner unchanged. Original414 reconstruction and sole version normalization remain exactly
as before. Validation guide prior-prefix SHA256c344ccee6e5afc1a16dc450089ac5dccdf3fb57af5214c48a6aef9aae4ee6767
is preserved; all earlier review/native/failure receipts remain literal. Read-only stdlib
inverse assertions also reconstruct reviewed Commands dd6aaf71... by undoing ONLY early timer/
post-detach/post-combat requalification, and reviewed checker35a46f065ee0ca50a130b6a7d9192d94c5b23deecf56d2fb590a957dd9ec73c5
by removing ONLY its three additive reviewed766retention lines: PASS. No other source delta.
Original baseline/A1/B1/C1.1/227protected/G01/G02/G03/sixJSON/normalized TASKS/C1-only state/
tracked226/exact untracked set/HEAD/index remain exact; no snapshot-directory access/retry.

**Full six local groups — WRITER6/6PASS;0failed/0incomplete/0unrun IN FINAL GREEN SERIES.**
Scripts/modules inspected before execution; exact commands/results:
1. `python3 -B tools/check_guide_probe.py` — exit0; original frozen contract/protected/dev-only/
   format/isolation/C1structure/HEAD/index/untracked protections PASS; added reviewed766 source
   reconstruction PASS. Structural only, no archive or Lua/client evidence.
2. `python3 -B tools/check_dashboard.py` — exit0;17required files/exact production TOC/DB
   isolation;168Markdown/896local links/anchors/eight diagnostic hashes unchanged PASS.
3. `lua5.1 tests/guide_probe.lua` — exit0; `793/793 pure Guide Probe full fixtures passed;
   native behavior UNVERIFIED`.
4. `luac5.1 -p CraftArmy_GuideProbe/Core.lua CraftArmy_GuideProbe/Capture.lua CraftArmy_GuideProbe/SelfTests.lua CraftArmy_GuideProbe/Commands.lua`
   — exit0; no output.
5. `python3 -B -` with BOTH exact complete inline bodies in validation guide: original
   `c1-local-validation-and-reproducible-preservation-check` plus appended
   `c1-r1-correction--writer-local-validation` — both exit0. All original414/reviewed766/
   append-only doc/four frozen paths/29IDs/eight pages/shared caps/format/exact-scope checks PASS;
   candidate per-path hashes/aggregate printed below. Supplied baseline fingerprints and
   reconstruction only; no new external snapshot or HEAD-only comparison.
6. `git diff --check -- TASKS.md CraftArmy_GuideProbe tests/guide_probe.lua tools/check_guide_probe.py docs/guides/guide-probe-validation.md`
   — exit0; no output. Groups1/5 separately validate untracked file UTF8/EOF/whitespace.
Initial correction full six-group series6/6PASS/793of793; after receipt-only doc append the
same full six groups again6/6PASS/793of793, producing the final freeze below. The earlier
775/793RED is a separate intentional regression demonstration, not a passing series. No
failed/incomplete/unrun group in either correction GREEN series. Prior piece3 docs failure,
review CHANGES REQUIRED and all denied-role/path limitations remain recorded/not retried.
Post-state closing checks all exit0: probe checker, dashboard168documents/896links, read-only
asserted final aggregate/reviewed766/append-only doc/protected/exact scope, scoped whitespace.
Source/fixtures/checker/doc remain byte-identical to the final corrected six-group freeze.

**Corrected final candidate for SAME re-review:** sorted path+NUL+SHA256+LF aggregate
`dc937814263895363f65089f259658002c9afe7ac0099961db1a9bce24b7f637`:
```
b19dc560553a967b2de7b3eb5807a2ea1d04f48e5d6065da08c91e9bc1afe1a6 CraftArmy_GuideProbe/Capture.lua
63c6d34255bdf35c30c0fcdc9cb6e3e3a55031b1093abde5a7ca74859467a694 CraftArmy_GuideProbe/Commands.lua
76f9ca86259d62d155dda6ad6f16fb78377c518fbb59dfac4bf8a18ca1a11529 CraftArmy_GuideProbe/Core.lua
b35415ce54126220fc7446e9003c04847beba226148b406cf789f44123069e45 CraftArmy_GuideProbe/CraftArmy_GuideProbe.toc
e5f2f796966ea20a404d36f17fa54ef0cfd7660d2a2213452f2bfd1790ba3ae7 CraftArmy_GuideProbe/SelfTests.lua
94d5d10aca45c7a5eeeadd3057505c4676757f2b0866b94451e367b3a1cd8fda docs/guides/guide-probe-validation.md
e8095376930aa66d92234642c51758e31fad83ad4249f1b95d51417d91ca5947 tests/guide_probe.lua
c76c674a7c4de4ebaa8da95e32cc7ae86ab37b99e847ff9c7c562b810bc0d01f tools/check_guide_probe.py
```
Compared to reviewed6ab48d5d..., ONLY the four correction-owned eight-manifest paths differ
(Commands/SelfTests/checker/append-only guide), plus writable C1state. No new repo files or
other edits. Source/fixture/checker/doc freeze ready for SAME independent full static re-review;
implementation is not acceptance, mock timing is not native performance/permission evidence.

**Current gate/exact next action:**3/5complete (1Planning,2/3Implementation/testing); piece4
review1 remains CHANGES REQUIRED due C1-R1 until SAME verifier re-review, piece5BLOCKED on4.
PRIMARY reported correction6/6/793of793 and retained18RED history; read-only hash check
confirms exact corrected eight-file aggregate dc937814263895363f65089f259658002c9afe7ac0099961db1a9bce24b7f637
before resuming verifier `ses_dc9abbc1cffeJ874y5wIOgs6TG` for full STATIC re-review of corrected scope.
No writer/check/capture job active at return; no further implementation, self-review/acceptance,
denied executable/path retry, native/install/gameplay/network/dependency/Git/release operation.

**Independent re-review2 — COMPLETE/PASS,2026-12-02:** SAME verifier
`ses_dc9abbc1cffeJ874y5wIOgs6TG`, unchanged C1.1body3ce416ac3027653a4d69806cd02495dc5bd41a94f1044f5f0ab13edecec2462a;
corrected aggregate dc937814263895363f65089f259658002c9afe7ac0099961db1a9bce24b7f637 vs
review1 6ab48d5d67bc0747ceefdad8ace9e7c37b019d7874cbb8214e2a4650bb5dbdd8 and original
db03381bfdc326554ecff95a074f19e6451648d6fa281a27b9e79acc59393a3e. Identities are WRITER/
PRIMARY attributed, NOT independently computed. Full returned review/gate persisted:
- **C1-R1 MEDIUM/BLOCKING CLOSED.** Commands269–285 preserves pure attempt/job registration
  before timing, measures detach/combat and requalifies afterward;228–231 requalifies frame
  timing aftercombat before capture/selftest advances. Owner-qualified failure cleanup and
  prior coherent observations retained. No remaining full-scope static findings; catalogue/
  privacy/ownership-publication/scheduler/export/dev isolation consistent with C1.1/A1/B1.
- Reviewer read all eight owned paths IN FULL:Capture/Commands/Core/SelfTests/TOC/runner/
  checker/validation guide; reconciled C1contract/runstate/review1/correction/preservation/G03.
  Reviewed all fixture bodies/generators, not just27new. New SelfTests2287–2372 target18slow
  boundary cases (catalogue/inventory/selftest,both clocks) plus9replacement; zero further
  units/reads/runner, timing failure/retention/detachment/newer-owner survival asserted.
- Checker293–295 retains original protections and adds766-source reconstruction; no weakened
  identity check observed. Appended docs preserve history/attribution. WRITER775/793RED/18FAIL,
  same793/793GREEN/old766retention/6of6 are attributed reports, not independent execution.
- PRIMARY freeze/hash/HEAD/index/protected scope attributed; only four correction paths plus
  TASKSstate differ from review1; Capture/Core/TOC/runner unchanged. HEAD remains
  387d2d1d062fca55685c8269d5527143dde271d1. No edits/denied operation or baseline access.
  Independent executable/command/hash/diff/post-review comparison NOT RUN. Mock results do not
  establish client/API compatibility/performance. Platform review N/A as unchanged contract.
- No blockers for STATIC gate. Changed candidate would need affected checks/re-review;
  PASS grants no installation/native/Git/release authority. PRIMARY acceptance still separate.

**Historical acceptance checkpoint:**4/5complete; piece4STATIC PASS/C1-R1closed. PRIMARY5READY:
inspect and run all six local acceptance groups against exact corrected candidate, with
separate attribution and preservation/identity checks. PRIMARY3/6PASS,3unrun,0failed/incomplete:
group1inspected probe checker exit0/all immutable/protected/C1/dev checks;group2inspected
dashboard checker exit0/168Markdown/896links/eight diagnostic hashes;group3inspected runner/
isolated fixture/source boundaries then `lua5.1 tests/guide_probe.lua` exit0/793of793PASS.
Groups4parse/5preservation/6whitespace pending. No active writer; native evidence UNVERIFIED.
No installation/native/gameplay/Git/release operation authorized.

**PRIMARY exact-revision acceptance — LOCAL PASS,2026-12-02:**5/5pieces complete;6/6required
local groups PASS,0failed/incomplete/unrun IN THIS PRIMARY series. Scripts/runner, pure
environment/forbidden-call boundaries, source/data/timing changes and both documented group5
bodies inspected before execution. Same eight-file corrected/reviewed aggregate
dc937814263895363f65089f259658002c9afe7ac0099961db1a9bce24b7f637 retained (per-path hashes in
corrected freeze above); no runtime/fixture/tool/doc source change after review2 or checks.

1. `python3 -B tools/check_guide_probe.py` — exit0/all original baseline/A1/B1/C1.1/outside-C1-
   state/sixJSON/G02/G03/227protected/HEAD/index/exact untracked/dev-only/no dependency/version/
   fixed29ID/eight page/parser/field/quota/original414/reviewed766 retention checks PASS.
2. `python3 -B tools/check_dashboard.py` — exit0/17required files/production TOC/DB isolation,
   168Markdown/896local links and anchors/eight frozen diagnostic hashes PASS.
3. `lua5.1 tests/guide_probe.lua` — exit0, `793/793 pure Guide Probe full fixtures passed;
   native behavior UNVERIFIED`. Original414 +352C1 +27R1, full coverage retained; mocks only.
4. `luac5.1 -p CraftArmy_GuideProbe/Core.lua CraftArmy_GuideProbe/Capture.lua CraftArmy_GuideProbe/SelfTests.lua CraftArmy_GuideProbe/Commands.lua`
   — exit0/no output; syntax only.
5. `python3 -B -` — both exact inspected group5 stdlib bodies from validation guide, combined
   unchanged assertions with PRIMARY's extra exact-reviewed-aggregate and original NUL-joined
   six-JSON aggregate assertions: exit0. Original414/reviewed766 whole-source reconstruction,
   earlier validation-doc prefixes, four correction-frozen paths, all formats/29IDs/eight pages/
   unchanged caps/immutable+scope/hash checks PASS. Printed exact eight hashes and corrected
   aggregate. Original six-fence digest18f854f3f8bb259ddedf7f3d836dc8e665862df399be33d30861e550180eb847
   unchanged. Supplied PRIMARY baseline fingerprints/reconstruction; no denied snapshot access.
6. `git diff --check -- TASKS.md CraftArmy_GuideProbe tests/guide_probe.lua tools/check_guide_probe.py docs/guides/guide-probe-validation.md`
   — exit0/no output. Untracked/new-file UTF8/EOF/whitespace independently covered by1/5.

**Acceptance limits:** independent STATIC review2PASS closes C1-R1; independent executable
checks NOT RUN. WRITER genuine18RED/prior docs failure remain historical and attributed,
not erased or relabelled. Local checks/static/mocked timing do not certify native API pages,
full first-craft catalogue/rewards/trainer bands/probabilities/latency/crafting permissions.
Candidate29page inventory is curated, not exhaustive. No protected-baseline/PLAN reconciliation,
production guide or game action occurred; user-confirmed practical Budget policy/treatise-to-
cap remains current as G03. All original observations/comparison evidence preserved.

PRIMARY closing receipt check after this acceptance write: PASS inspected probe/dashboard
checks, exact reviewed aggregate/JSON/reviewed766/doc-prefix preservation and scoped whitespace;
168Markdown/896links. Source remains exact793/793-tested revision; no denied baseline access.
No runtime/fixture/checker/validation-doc changes after static re-review or PRIMARY full tests.

**New target-client notice — USER2026-12-02:** WoW client now12.1.7.71240. This is a user-
reported version/build, not an agent-inspected runtime or Interface value. Existing production
and probe TOCs still declare120105 (read from source); addons may consequently be marked
out-of-date. Actual warning/load failure and current native Interface are not yet observed.
Keep all12.1.5.70961native packets/source-mirror evidence at their original scope; no automatic
transfer of API/behavior/load compatibility to12.1.7.71240. C1exact-revision LOCAL acceptance/
793pure fixtures and static review remain valid at those local scopes, not new-client proof.
No TOC bump, source/checker baseline change, installed-path inspection, addon install/update,
load-out-of-date setting change or new native procedure authorized by this informational notice.
PRIMARY notice-only checks2/2PASS: inspected `python3 -B tools/check_guide_probe.py` and
`git diff --check -- TASKS.md`, both exit0. No Lua/native retest or source change.

**Pre-IF01 notice next action (superseded below):** acknowledge new target and scope a12.1.7compatibility check before
proposing USER manual update/read-only catalogue observation. Verify actual Interface and
relevant API/schema/event changes, not merely alter TOCs to hide warnings. Implementation,
protected-baseline transition, manual installation and focused native checks remain separately
gated. No repeat of accepted old-client checks requested by default.
No agent install/copy/installed-path access, native protocol or repeated accepted check is
authorized now. No active source queue, broad native suite, gameplay/recipe-learning/build/
Knowledge/gear/purchase/craft/order/Auctionator action, Git operation or release permission.

### IF01 — Retail 12.1.7 Interface update

**Goal/why/authority2026-12-02:** user explicitly requests whatever checks are necessary to
bring Interface metadata up to date after reporting12.1.7.71240. Research confirms120107
from retrieved wiki revision6919765 plus current author release page; pinned UI mirror
b742986394310dcfa430a38362b9a36bd3b30d4e/version.txt explicitly matches12.1.7.71240.
[Evidence/screening report](docs/compatibility/interface-120107.md) records26old/new API doc
pairs,13identical/13changed, relevant additions/moves and limits. No blocking required API
change found in screened read paths. This authorizes scoped metadata/checks/tests, not game
installation/native procedures, runtime feature changes, evidence rewrites or Git operations.

**Ownership/exact eight-file manifest:** PRIMARY owns research/contract/review/acceptance;
one synchronous project implementer (no children) owns metadata/tests/checkpoints:
1.CraftArmy/CraftArmy.toc;2.CraftArmy_Diagnostics/CraftArmy_Diagnostics.toc;
3.CraftArmy_GuideProbe/CraftArmy_GuideProbe.toc — ONLY first Interface line120105→120107;
4.tools/check_dashboard.py — current expected Interface and narrow diagnostic historical hash;
5.tools/check_guide_probe.py — current expected Interface, exact3protected-path hash transitions,
two new allowed paths, retaining ALL original checks;
6.NEW tests/interface_metadata.py — pure stdlib positive/negative regression matrix;
7.NEW docs/compatibility/interface-120107.md — PRIMARY research exists; writer append-only
validation receipts, preserving research prefix;
8.TASKS.md — ONLY IF01 Run state below, before GP01_RUN_STATE_END. All preceding C1run state
including accepted/failure/native/source history and IF01contract remain frozen. No active
writer while PRIMARY prepares this contract. No edits to README/AGENTS/PLAN/config/evidence,
runtime Lua/oldfixtures/oldreports, or other files; no baseline/manifest rebase.

**Preflight/comparison:** current dirty/untracked source, not HEAD-only. Original probe checker
PASS before changes; original C1raw aggregate dc937814263895363f65089f259658002c9afe7ac0099961db1a9bce24b7f637.
All19runtime Lua files across the three addon roots remain frozen; sorted path+NUL+SHA256+LF
aggregate b85670ef2842f138bfc762397e4fa71f7cc7d8053e6af03a4bcaac2a38c7e068. Existing227protected
historical manifest44fb4a94b9770ec1cc40a9a3f5c8f32d25d7f84b5a6fdeb3ad442af8b283a3d3 is
preserved via ONLY these exact raw old→new exceptions (PRIMARY prospective-byte computation):
```
CraftArmy/CraftArmy.toc 7d5a0a06cff301c45a445757abbd4f22065883a487b19fac1da0d73d999d431b e523e62d48f87078397e48ddc70b9a0e60336615a81db0abf591b8c2e67ebf1c
CraftArmy_Diagnostics/CraftArmy_Diagnostics.toc 7535ac339322765645ae0b27f3da926ccffc2baf3a30105c63683a82b9a99434 d913edba17e97b123949058cd64e3b0904c42fb8d114fb3ebdbc4a155e269dc6
tools/check_dashboard.py 9d19bb77f193afb0e8d4043cb176c821bf9e31d6a0838d871b5ebb1cb25f3d2e 06d3a025333f330c620e166f9dd88224e378633fc5d7991d1a8c784c24e672d8
```
Probe TOC rawold b35415ce54126220fc7446e9003c04847beba226148b406cf789f44123069e45 → rawnew
b4d80d6ba419b2bfaa993fc7ed8cd9e5ef7a76a7f41c299c1ac4247375ea0103, not a protected227path.
Old probe checker rawhash c76c674a7c4de4ebaa8da95e32cc7ae86ab37b99e847ff9c7c562b810bc0d01f.
No external snapshot directory read/retry; previous denials persist. Original contract/A1/B1/
C1.1/baseline/sixJSON/G02/G03/HEAD/index and historical normalization remain exact. New IF01
paths are explicit extras in exact untracked scope, never silently classed as old probe files.

**Settled design:** preserve versions, TOCentryorder, SavedVariables declarations and dev boundary; change only
Interface line in TOCs. Dashboard checker replaces expected120105with120107 once and its
diagnostic hash call with `diagnostic_baseline_bytes(name, path)` (otherwise exact source).
Insert the following EXACT helper followed by two newlines before existing `def check():`;
its prospective whole-file newhash is pinned above. Fail on hash mismatch, do not improvise:
```python
def diagnostic_baseline_bytes(name, path):
    data = path.read_bytes()
    if name == "CraftArmy_Diagnostics/CraftArmy_Diagnostics.toc":
        marker = b"## Interface: 120107\n"
        if not data.startswith(marker) or data.count(b"## Interface:") != 1:
            return b"IF01 invalid diagnostic Interface"
        return data.replace(marker, b"## Interface: 120105\n", 1)
    return data
```
Probe checker: keep raw `digest` semantics unchanged. Add an explicit three-path old/new
hash table and a separate `baseline_digest(name)` used ONLY by historical protected227
aggregate and initialExplicitHashes comparisons; return oldhash ONLY when current rawhash
matches exact approved newhash, otherwise return rawhash. Other files/bytes are never exempt.
Keep original baseline/contract constants and checks unchanged, including diagnostic hash
evidence; current metadata assertion must reject old/missing/duplicate headers on all3TOCs.
Keep raw CURRENT freeze outputs distinct from historical-normalized comparison output.
Add IF01_EXTRA_PATHS containing only new test/report to exact expected untracked names.
No broad ignore/exemption, relaxed fixtures, changed native packets, runtime or fixture edits.
Metadata tests mock inputs in memory and never rewrite repository files or invoke game APIs.

**Serial queue/dependencies:** [x]1Research/contract PRIMARY; [ ]2Implementation writer TOCs/
checkers/testfile (no report edits yet), preliminary metadata/structural checks, STOP checkpoint;
[ ]3Testing/docs SAME writer full six local groups and append-only report receipts/freeze;
[ ]4independent full STATIC review (prior executable denials stand), PRIMARY persists findings;
[ ]5PRIMARY exact-revision six groups/local acceptance. Corrections same writer/reviewer.
Platform review N/A: no release tooling/deployment/IAM/CI/hosting/security boundary changes.

**Required checks — writer3 and PRIMARY5 separately; inspect scripts before execution:**
1.`python3 -B tests/interface_metadata.py`: positive120107all3/version/load-order unchanged,
diagnostic reconstruction exactoldhash, reject missing/duplicate/old/wrongInterface/extra-byte
TOCchanges, exact3protected-transition maps, unlisted/wrong-hash bytes never exempt, rawdigest
remains raw; no read/write game/secrets/network. Assert all old793fixtures/source bytes intact.
2.`python3 -B tools/check_diagnostics.py`;`python3 -B tools/check_dashboard.py`;
`python3 -B tools/check_guide_probe.py` — all3mustPASS, diagnostics only metadata normalized.
3.`lua5.1 tests/guide_probe.lua` (full793);`lua5.1 tests/run.lua` (full diagnostics) — installed
Lua5.1only, no installs/native tests. Full existing coverage retained, no fixture rewrites.
4.`luac5.1 -p CraftArmy/*.lua CraftArmy_Diagnostics/*.lua CraftArmy_GuideProbe/*.lua` —19unchanged
Lua files parse, not runtime/API evidence. Production standalone crash/stress suite remains
deferred: no production Lua change and this metadata-only task does not reopen that work.
5.Read-only stdlib raw/inverse fingerprints/UTF8EOF/whitespace/exactuntracked scope/19Lua/
old414+766retention/G01G02G03/6JSON/immutablecontract/HEAD/index verification; all3TOCs and
dashboardchecker exactly predicted newhashes; only8manifestpaths may change. Preserve report
research prefix and TASKS bytes outside ONLY IF01run state. New checker must not waive hashes
for prior files except EXACT3old→new transition. Report raw and historical-normalized separately.
6.`git diff --check -- CraftArmy/CraftArmy.toc CraftArmy_Diagnostics/CraftArmy_Diagnostics.toc CraftArmy_GuideProbe/CraftArmy_GuideProbe.toc tools/check_dashboard.py tools/check_guide_probe.py tests/interface_metadata.py docs/compatibility/interface-120107.md TASKS.md`.
Untracked/new-file format explicitly in5, not falsely attributed to Git diff.

**Report back/out-of-scope:** writer updates ONLY IF01state below at each stop: done/pending/
blocker/exactresume, commands+actualpassfailedincompleteunrun counts, candidate per-path rawhash
and aggregate, transition/runtime/originalevidence retention receipts. Scope/API uncertainties
return to PRIMARY, never expand or change baseline. Reviewer read-only full scope and exact
newcandidate; independent commands/hash not retried. No Git/install/packaging/native/gameplay/
CraftArmy guide implementation/PLANrebalance/secret or user-runtime inspection. PRIMARY owns
research evidence and final acceptance; no universal12.1.7behavior claim from metadata/tests.

**IF01 Run state — LOCALLY ACCEPTED,5/5complete (PRIMARY,2026-12-03).**
[x]1 Research/planning — PRIMARY evidence/contract; [x]2 Implementation — TOCs/checkers/new
metadata matrix and preliminary checks; [x]3 Testing/documentation — SAME writer full six
groups/report appendix/freeze; [x]4 Review — independent full STATIC PASS; [x]5 Acceptance — PRIMARY LOCAL PASS.
No active writer/check job or implementation blocker. Piece2 had no report edit/Lua execution;
piece3 now has only appended report receipts and approved local pure Lua/parse checks below.
No native/install/gameplay/Git mutation/release/network/dependency work, children or denied retry.

**Piece2 done:** changed only first Interface120105→120107 in the three TOCs; their pinned
prospective raw hashes match exactly and inverse headers recover the original raw hashes.
Versions, file order, DB names/notes/dev isolation/load behavior unchanged. Dashboard checker
is EXACT approved helper/metadata/hash-call change, whole-file raw SHA256
06d3a025333f330c620e166f9dd88224e378633fc5d7991d1a8c784c24e672d8, not an improvised variant.
Probe checker keeps digest() raw; a separate baseline_digest maps ONLY the three exact
approved raw new hashes at their exact paths to historical hashes, and is used ONLY for
protected227aggregate/initialExplicitHashes comparisons. Adds only the new IF01test/report
untracked names, current first/unique120107header assertion for all3TOCs, and scans the two
IF01 files for format/private-path safety. Original contracts/baseline/A1/B1/C1.1/native JSON/
G02/G03/runtime/fixture/HEAD/index/dev-isolation checks remain; output distinguishes current
raw bytes from historical-normalized comparisons. Added tests/interface_metadata.py with
98pure stdlib cases, all negative inputs/hash substitutions memory-only (no repository writes).

**Preliminary checks — WRITER4/4PASS;0failed/0incomplete/0unrun in this checkpoint's series.**
Inspected all three checkers and new test before execution. Exact commands/output receipts:
1. `python3 -B tests/interface_metadata.py` — exit0; `98/98 IF01 pure metadata cases passed;
   native behavior UNVERIFIED`. Covers exact120107/header-only inverses/version/order,
   missing/old/wrong/duplicate/malformed/not-first headers on all3TOCs through checker calls,
   version/load-order/extra-byte drift, exact diagnostic reconstruction, no path/hash/exemption
   leakage, digest raw semantics, exact two extras/three transitions, original793fixture
   source and all19Lua frozen bytes,19memory-only Lua-drift rejections and outside-state bytes.
2. `python3 -B tools/check_diagnostics.py` — exit0;9required files/exact diagnostic TOC/order/
   paths/metadata/one DB name PASS. Structural only.
3. `python3 -B tools/check_dashboard.py` — exit0;17required files/exact TOC/order/paths/metadata/
   isolated production DB/no dependencies;169Markdown/898local links/anchors/eight diagnostic
   historical hash comparisons PASS. Current diagnostic TOC raw bytes differ as approved;
   only its exact header is reconstructed for the original evidence comparison.
4. `python3 -B tools/check_guide_probe.py` — exit0; current120107headers/all original structural/
   fixture-retention/contract/native/protection/HEAD/index/untracked checks PASS;227historical-
   normalized identities use ONLY exact three IF01transitions; digest stays raw. Eight probe
   plus two IF01 files UTF8/EOF/whitespace PASS. No release archive or Lua/client evidence.
Both the initial preliminary series and rerun after precise raw/historical output wording
passed4/4/98of98; no metadata/structural failure hidden. At piece2 stop no Lua suite/parser ran.

**Preliminary preservation — WRITER PASS, not final six-group completion:** `python3 -B -`
inline read-only stdlib assertions verified exact pinned3TOC+dashboard current hashes, all
three exact header inverses, raw vs historical transition results, original227historical
manifest, current RAW227aggregate,19Lua aggregate, unchanged old guide validation/runner,
research-report hash, original C1.1/baseline/A1/B1/G01/G02/G03/six JSON/HEAD/index and exact
untracked scope through inspected probe checker, all seven non-TASKS IF01 paths' format and
TASKS bytes outside ONLY IF01state. No external snapshot path accessed/listed/retried.
Original accepted C1raw aggregate dc937814263895363f65089f259658002c9afe7ac0099961db1a9bce24b7f637
was verified BEFORE metadata edits. All19runtime Lua frozen aggregate remains
b85670ef2842f138bfc762397e4fa71f7cc7d8053e6af03a4bcaac2a38c7e068; old793fixture source is literal,
not rewritten to match new metadata. Original probe baseline OWNED list is still eight paths,
not rebased to include IF01files. No pre-existing dirty user change was discarded.

**Historical PRIMARY/preflight attribution preserved:** PRIMARY prospective-byte/runtime
receipts remain in the immutable IF01contract above. Before edits, WRITER also verified all
original protections and confirmed the old checker's ONLY mismatch was the EXPECTED newly
authorized research-report untracked name; the explicit IF01extras resolve it, not a broad
ignore. Earlier PRIMARY preparation private-path-pattern prose failure was corrected before
dispatch (no guard/source weakening), as previously recorded. No role/external-denial retry.

**Historical piece2 fingerprints:** all seven non-TASKS IF01 paths RAW sorted path+NUL+SHA256+LF
aggregate `bc041c2afbf7ae32d7981c143c6c5c60e637e50ec701fac3230c9714f6b665ca`:
```
e523e62d48f87078397e48ddc70b9a0e60336615a81db0abf591b8c2e67ebf1c CraftArmy/CraftArmy.toc
d913edba17e97b123949058cd64e3b0904c42fb8d114fb3ebdbc4a155e269dc6 CraftArmy_Diagnostics/CraftArmy_Diagnostics.toc
b4d80d6ba419b2bfaa993fc7ed8cd9e5ef7a76a7f41c299c1ac4247375ea0103 CraftArmy_GuideProbe/CraftArmy_GuideProbe.toc
a319fd540e5f193c25b454c10b483a493c4cda1121f85581fbb4e6dcdea8b9a6 docs/compatibility/interface-120107.md
1b237da3cbb9e8f6e7aae69956247400c424308e6294a3ab6d86347e1788e76b tests/interface_metadata.py
06d3a025333f330c620e166f9dd88224e378633fc5d7991d1a8c784c24e672d8 tools/check_dashboard.py
8e3108500f120266b4097b4de2e972abfa52cf0b67969fe26fb48aacf3261e42 tools/check_guide_probe.py
```
TASKS is excluded from its own embedded raw freeze to avoid self-reference; its exact
outside-IF01state digest remains2e39acab0603333f0d72ff50d37c61307c55c98ef72b68f06a5fd7164b712103
(replace only `**IF01 Run state` through before GP01_RUN_STATE_END with fixed heading+newline).
Research prefix remains entire unchanged report a319fd540e5f193c25b454c10b483a493c4cda1121f85581fbb4e6dcdea8b9a6.
CURRENT RAW227aggregate is bad82b72cb860b46cb2610a0b6f2beb25d9e09a421e54437e2110b766a9b0423;
HISTORICAL-NORMALIZED227comparison remains44fb4a94b9770ec1cc40a9a3f5c8f32d25d7f84b5a6fdeb3ad442af8b283a3d3.
Current C1eight-path RAW aggregate is63575a35f92644ce46286addea660758351925815bb5d1fd1287ab235a36d277,
not the old dc937814... value (only probe TOC/checker bytes legitimately changed in that set).
These current raw hashes never replace original native/evidence/baseline identities.
Post-state closing rerun: metadata98/98 plus all three structural commands again exit0;
outside-IF01state digest/seven-path raw freeze/unchanged research report/TASKS format PASS.
No source/report bytes changed after the recorded piece2 freeze.

**PRIMARY checkpoint2 coordination:** read writer receipts/freeze; reported2/5 and WRITER
98/98metadata/three structural checks PASS to user. No source/contract change; resume SAME
writer `ses_dd3b26c8cffeKjCWnhv3hfFaIQ` for piece3 only, then STOP for independent review.
First piece3 resume dispatch returned transport `getaddrinfo EAI_AGAIN chatgpt.com`; no piece3
result/check/source change is claimed from it. PRIMARY retries SAME writer under unchanged
scope (transient service failure, not a denied-operation retry). Piece3 remains pending return.
**Piece3 testing/documentation done — WRITER,2026-12-03:** resumed exact piece2 seven-path
raw freeze bc041c2afbf7ae32d7981c143c6c5c60e637e50ec701fac3230c9714f6b665ca and outside-IF01state
digest before work. Appended ONLY writer scope/commands/preservation body/actual receipts to
docs/compatibility/interface-120107.md, preserving original research prefix literally. No TOC,
checker, test or runtime source edit during piece3. Inspected local runners and their pure
injected dependencies before execution. All19Lua original bytes and all793old probe fixtures
remain unchanged, as do old source/evidence/acceptance/failure/native packets and research.

**Full six groups — WRITER6/6PASS,0failed/0incomplete/0unrun IN FINAL LOCAL SERIES.**
Nine concrete command invocations across six groups, all exit0:
1. `python3 -B tests/interface_metadata.py` — `98/98 IF01 pure metadata cases passed; native
   behavior UNVERIFIED`.
2. `python3 -B tools/check_diagnostics.py` —9required files/exact order/paths/metadata/one DB
   name PASS; `python3 -B tools/check_dashboard.py` —17required files/exact TOC/metadata/DB
   isolation/no dependencies,169Markdown/898local links/anchors/eight historical diagnostic
   comparisons PASS; `python3 -B tools/check_guide_probe.py` —current120107headers on all3,
   exact dev-only TOC/version/isolation, original baseline/A1/B1/C1.1/contracts/native JSON/
   G02/G03/old414+766retention/HEAD/index/exact scope and ONLY3historical transitions PASS.
   Structural only; no archive or installed-client evidence.
3. `lua5.1 tests/guide_probe.lua` — `793/793 pure Guide Probe full fixtures passed; native
   behavior UNVERIFIED`; `lua5.1 tests/run.lua` — `23/23 pure fixture cases passed (not
   live-client evidence)`. Both FULL old pure suites, no coverage reduction/fixture rewrite.
4. `luac5.1 -p CraftArmy/*.lua CraftArmy_Diagnostics/*.lua CraftArmy_GuideProbe/*.lua` —exit0,
   no output,19unchanged Lua files. This is syntax only; no production runtime/crash suite run.
5. `python3 -B -` with EXACT complete inline body under
   `docs/compatibility/interface-120107.md#exact-local-validation-commands` —exit0; raw/inverse/
   format/exact-untracked/research-prefix/outside-state/19Lua/original793source/evidence/
   HEAD/index PASS. All3TOCs and dashboard checker match pinned prospective new hashes; only
   their exact approved header inverses/historical mappings restore the old comparison.
   Current raw seven-path/RAW227 and historical-normalized227 hashes printed separately.
6. `git diff --check -- CraftArmy/CraftArmy.toc CraftArmy_Diagnostics/CraftArmy_Diagnostics.toc CraftArmy_GuideProbe/CraftArmy_GuideProbe.toc tools/check_dashboard.py tools/check_guide_probe.py tests/interface_metadata.py docs/compatibility/interface-120107.md TASKS.md`
   —exit0/no output. Group5 explicitly covers all untracked/new-file UTF8/EOF/whitespace,
   without staging. No Git mutation performed.

**Execution/failure attribution:** an initial actual writer-local six-group series passed6/6
(98metadata,793probe,23diagnostic). PRIMARY's reported EAI_AGAIN service/DNS transport failure
is retained above as transport, not a failed test or permission denial. On SAME writer retry,
re-read full contract/coordination and revalidated already-written writer appendix/raw current
aggregate3429d00698faa785f977bc39610abf809a8e0f760338db230946e5fd6ada4b4a/report032cb67b...
against the preceding actual local tool receipts: no unexpected source drift or overwrite.
After receipt-only append, final ALL six groups re-executed and again6/6PASS/98/793/23 for
the frozen candidate below. No local test failure, incomplete or unrun required group hidden.
Earlier PRIMARY preparation prose/untracked-report mismatches and prior denied snapshot/
independent executable operations remain recorded; no denial bypass or network operation.

**Final IF01 RAW freeze:** sorted path+NUL+SHA256+LF over the seven non-TASKS manifest paths,
aggregate `c5218f767da2b19e0604ac92c2e04e77df7df32770a713ce68a7ae4631ef1244`:
```
e523e62d48f87078397e48ddc70b9a0e60336615a81db0abf591b8c2e67ebf1c CraftArmy/CraftArmy.toc
d913edba17e97b123949058cd64e3b0904c42fb8d114fb3ebdbc4a155e269dc6 CraftArmy_Diagnostics/CraftArmy_Diagnostics.toc
b4d80d6ba419b2bfaa993fc7ed8cd9e5ef7a76a7f41c299c1ac4247375ea0103 CraftArmy_GuideProbe/CraftArmy_GuideProbe.toc
d06a7aa368166eb6641770f137b5b3e128a77f5cde3e20db68d97615e88bf865 docs/compatibility/interface-120107.md
1b237da3cbb9e8f6e7aae69956247400c424308e6294a3ab6d86347e1788e76b tests/interface_metadata.py
06d3a025333f330c620e166f9dd88224e378633fc5d7991d1a8c784c24e672d8 tools/check_dashboard.py
8e3108500f120266b4097b4de2e972abfa52cf0b67969fe26fb48aacf3261e42 tools/check_guide_probe.py
```
Compared to piece2bc041c2a..., ONLY report APPEND and this IF01state changed in piece3; the
other six raw file hashes are identical. TASKS excluded from its embedded raw freeze to avoid
self-reference; outside ONLY IF01state remains2e39acab0603333f0d72ff50d37c61307c55c98ef72b68f06a5fd7164b712103.
Report research prefix remainsa319fd540e5f193c25b454c10b483a493c4cda1121f85581fbb4e6dcdea8b9a6.
All19Lua raw aggregate remainsb85670ef2842f138bfc762397e4fa71f7cc7d8053e6af03a4bcaac2a38c7e068.
CURRENT RAW227 remainsbad82b72cb860b46cb2610a0b6f2beb25d9e09a421e54437e2110b766a9b0423;
HISTORICAL-NORMALIZED227 remains44fb4a94b9770ec1cc40a9a3f5c8f32d25d7f84b5a6fdeb3ad442af8b283a3d3.
Historical original hashes are NOT rewritten or reported as current. Probe OWNED baseline
stays eight paths; only2IF01untracked extras permitted, no new output/artifact or broad ignore.
G01/G02/G03, six native JSON packets, all original contracts and prior C1run-state history,
tracked226/HEAD/index, README/AGENTS/PLAN/config/assets/user changes remain exact. No external
denied snapshot access/listing/retry. Metadata/source-screening success is not native/API/
performance/guide-route feasibility acceptance; deferred dashboard crash investigation stays
deferred. Writer did not spawn review, self-accept, install/copy, craft/order/buy, publish or
perform a Git/release operation.

**PRIMARY checkpoint3 coordination2026-12-03:** reported3/5 and WRITER6/6/98metadata/793probe/
23diagnostic. Read-only per-path check confirms exact seven-file raw freeze
c5218f767da2b19e0604ac92c2e04e77df7df32770a713ce68a7ae4631ef1244. Dispatch independent
STATIC verifier next; no active writer/source edit, external baseline access or test reattribution.
**Remaining/exact next action:**3/5pieces complete (1Research/planning,2Implementation,
3Testing/documentation);4independent full STATIC review PENDING,5PRIMARY local acceptance
PENDING4. No blocker known; normal review checkpoint. PRIMARY reports3/5 and writer6/6 with
98/98metadata/793probe/23diagnostic, rechecks this exact freeze, then dispatches serial full
STATIC read-only review including entire eight-file contract/scope, helper/transition safety,
new98negative fixtures, retained runtime/evidence/raw-vs-historical/report-prefix/TASKS limits.
Independent executable denials remain NOT retried; reviewer attributes writer/PRIMARY results
separately. Persist full findings/gate before any correction or acceptance. No active writer/
check job; STOP here, no independent review/PRIMARY/native acceptance claim.
Post-state closing receipts: metadata98/98, all3structural commands, read-only asserted final
seven-path raw freeze/outside-state/research-prefix/19Lua/evidence/scope and scoped whitespace
all exit0. Source/test/checker/report bytes stay identical to the final six-group candidate.

**Independent IF01 review — COMPLETE/PASS,2026-12-03:** verifier
`ses_dc9abbc1cffeJ874y5wIOgs6TG`, full eight-file scope, current seven-file RAWfreeze
c5218f767da2b19e0604ac92c2e04e77df7df32770a713ce68a7ae4631ef1244 vs supplied pre-IF01
fingerprints/prospective changes. Identity checks attributed to WRITER/PRIMARY, not independent.
Complete returned scope/findings/limits persisted before acceptance:
- No findings. All3TOCs120107; versions, loadorder, SavedVariables declarations and dev isolation unchanged.
  EXACT3named-path/exact-new-hash historical transitions, digest remainsRAW; diagnostic inverse
  requires exact current FIRST/UNIQUEheader and every other byte remains subject to oldhash.
  Report separates sourcedmetadata/API screening from nativebehavior. Platform review N/A.
- Reviewer read/grep ONLY all8paths IN FULL:3TOCs,2checkers,newmetadata test,compatibility
  report,TASKSfullIF01contract/state. Also AGENTS/PLAN,unchanged diagnostic checker/evidence
  linkage and relevant repoAPIusage. New98positive/negative cases memory-only actualchecker
  paths/inverses/malformed-duplicate-oldheaders/nonheaderdrift/mappingleaks/rawdigest/19Lua
  immutability. All227historical/contract/native/HEAD/index/exactuntracked protections enforced;
  only2newextras. OutsideIF01state/research-prefix checks separate; no oldfixture rewrites.
- WRITER6/6,98metadata/793probe/23diag/19parse/3structural/preservation/whitespace are reported
  results, not reviewer execution. PRIMARY freeze and Interface/source screening attributed.
  Frozen19Lua b85670ef2842f138bfc762397e4fa71f7cc7d8053e6af03a4bcaac2a38c7e068;
  CURRENT RAW227bad82b72cb860b46cb2610a0b6f2beb25d9e09a421e54437e2110b766a9b0423 vs
  HISTORICAL-NORMALIZED22744fb4a94b9770ec1cc40a9a3f5c8f32d25d7f84b5a6fdeb3ad442af8b283a3d3
  remain distinct. HEAD387d2d1d062fca55685c8269d5527143dde271d1/index unchanged per receipts.
- Independent executable/hash/diff/post-review comparison NOT RUN; no edits/network/external
  snapshot/denied-operation retry. Static/source comparisons are not runtime/nativeperformance.
  No blockers for STATICgate; subsequent candidate edits require affected checks/review.

**PRIMARY acceptance attempt1 —1/6PASS,2FAILED,3UNRUN:** group1metadata97/98exit1 and
group2probe structural exit1 due ONLY PRIMARY's new review-receipt prose matching the private-
path regex (SavedVariables followed by slash-dev shorthand); other2structural commands PASS.
Group3full probe793/793 and diagnostic23/23PASS. Groups4/5/6UNRUN, no incomplete result.
Corrected ONLY that PRIMARY-owned IF01receipt wording, preserving meaning; no source/hash/
guard/fixture change and no protection waiver. Independent reviewed source freeze unchanged.
This first series remains FAILED, not relabelled PASS. Rerun all six groups against same
reviewed source plus corrected IF01receipt. Independent review not invalidated by this allowed
receipt-only change; no source writer/correction needed.

**Historical acceptance checkpoint:**4/5complete; independent STATIC PASS. PRIMARY5inprogress,
full six-group rerun pending after receipt wording correction. No writeractive or install/
native/Git/release authority.

**PRIMARY IF01 exact-revision acceptance — LOCAL PASS,2026-12-03:**5/5pieces complete;
final PRIMARY series6/6groups PASS,0failed/incomplete/unrun. All scripts/runners, metadata
fixtures, narrow checker transitions and exact documented preservation body inspected first.
No source/test/checker/TOC/report changes after independent STATIC review. Same seven-path
RAWaggregate c5218f767da2b19e0604ac92c2e04e77df7df32770a713ce68a7ae4631ef1244 verified by
PRIMARY group5 against every per-path fingerprint above. Exact results:
1.`python3 -B tests/interface_metadata.py` —exit0,98/98puremetadata cases PASS.
2.`python3 -B tools/check_diagnostics.py`;`python3 -B tools/check_dashboard.py`;
  `python3 -B tools/check_guide_probe.py` —all exit0. Diagnostic9required files, dashboard17/
  169Markdown/898links/8historical comparisons, probe exact120107all3headers/originalcontracts/
  nativeJSON/historical227withONLY3transitions/HEAD/index/dev-isolation/exactscope PASS.
3.`lua5.1 tests/guide_probe.lua` —exit0,793/793fullpure fixtures PASS;
  `lua5.1 tests/run.lua` —exit0,23/23fullpure diagnostics PASS; not native behavior evidence.
4.`luac5.1 -p CraftArmy/*.lua CraftArmy_Diagnostics/*.lua CraftArmy_GuideProbe/*.lua` —exit0,
  no output,19files parsed. No production runtime/crash/stress investigation reopened.
5.`python3 -B -` —exact inspected preservation body under compatibility report's local
  commands, executed only after verifying frozen report rawhashd06a7aa368166eb6641770f137b5b3e128a77f5cde3e20db68d97615e88bf865;
  additionally asserts exact seven-file reviewed aggregate. Exit0/all raw-vs-historical/
  TOCinverse/pinnedhashes/19Lua/old793/414+766retention/researchprefix/outsideIF01state/
  fullformat/untracked-scope/contracts/nativeJSON/G01G02G03/HEAD/index PASS. No external
  snapshot/denied-operation access; no current raw hash replaces historical evidence.
6.`git diff --check -- CraftArmy/CraftArmy.toc CraftArmy_Diagnostics/CraftArmy_Diagnostics.toc CraftArmy_GuideProbe/CraftArmy_GuideProbe.toc tools/check_dashboard.py tools/check_guide_probe.py tests/interface_metadata.py docs/compatibility/interface-120107.md TASKS.md`
  —exit0/no output. Untracked/new-file whitespace/UTF8/EOF independently covered by5.

PRIMARY closing checks after acceptance receipt:98/98metadata matrix PASS (including all3
structural tools), exact reviewed seven-path RAWfreeze/outsideIF01state/scoped whitespace PASS.
No source/report drift; no Lua rerun needed for receipt-only text.

**Accepted scope/limits:** all three source TOCs120107; addonversions/loadorder/DBnames/dev
isolation unchanged, all19runtime Lua bytes unchanged at b85670ef2842f138bfc762397e4fa71f7cc7d8053e6af03a4bcaac2a38c7e068.
Current RAW227bad82b72cb860b46cb2610a0b6f2beb25d9e09a421e54437e2110b766a9b0423 vs original
HISTORICAL-NORMALIZED22744fb4a94b9770ec1cc40a9a3f5c8f32d25d7f84b5a6fdeb3ad442af8b283a3d3
remain distinct and verified, not a baseline reset. WRITER6/6, independent STATICPASS and
PRIMARY6/6 are separately attributed; independent executable checks NOT RUN under prior
restrictions. PRIMARY first acceptance series remains1PASS/2FAIL/3UNRUN due its own prose
pattern mismatch, now corrected only in allowed IF01receipt; not an old failed-source PASS.
Earlier transport failure/history preserved. Public API screening/local mocks/metadata tests
do not certify in-game12.1.7readiness/event timing/bank use/performance/crafting permissions.

**Exact next action:** report completed metadata update. User may separately choose manual
installation/update and focused read-only native validation; no agent installed-path/copy
operation, new native checklist, broad accepted-test repeats, gameplay/order/Auctionator
action, staging/commit/push/package/publication or other source task authorized now.
<!-- GP01_RUN_STATE_END -->

### U22 completed recovery record — not an executable queue

U22 below is preserved delivery/recovery evidence; its historical approval/next labels do
not authorize additional startup/performance source work.

### U22 — Startup player-dot and Concentration recovery

#### Goal

Restore qualified current-character dot, Concentration estimates and normal saved-row
interaction on first usable dashboard publication without requiring a manual Refresh.
First reproduce and separate capability retirement from unsafe-source/physical failure;
do not assume the actual client API trigger or remove fail-closed behavior.

#### Why

User asks to move on to the startup issue after approving checkpoint reporting. Existing
[user/screenshot evidence](docs/dashboard/native-feedback-2026-11-23.md) and
[U18 investigation](docs/dashboard/performance-investigation-2026-11-23.md#reproduction-methods-and-results)
show capability-failure retention can reproduce missing dot/estimates and Refresh restores
legacy, not native. Latest “looking better” is focused scrolling improvement only. This
task is the current authority; historical no-startup-work labels do not supersede it.

#### Run state

**Current PRIMARY gate2026-11-28: u22.1 LOCALLY ACCEPTED WITH OPEN runtime-risk caveat;7/7complete.**
USER-NATIVE follow-up confirms regular-startup automatic dot/estimate recovery without
manual Refresh. Initial absence is still observed; no instantaneous-display/latency/tooltip/
path/estimate-accuracy claim. Existing local evidence packets remain unchanged and runtime
SIGSEGV caveat stays OPEN. This focused acceptance creates no new task/check/install authority.
SAME reviewer `ses_de452194fffeul1pGCel1uPHrC` full corrected335-identity scope, no new
implementation findings; complete return persisted at `artifacts/u22-comparison/review2/findings.md`
before runtime advancement. Read/grep only; independent executable verification stays NOT RUN.
PRIMARY full20:20/20PASS,0failed/incomplete/unrun IN THIS SERIES; batches1–4 under
`artifacts/u22-comparison/source/primary/run-1/` through run-4, all exact argv/log hashes/
source identities verified; startup245groups/28,348,114assertions, U2125groups/5,603,806 and
U1937groups/21,656,897assertions. `source/primary/validated-freeze.json` preserves separate
PRIMARY attribution,1128protection/source inverse/marker/HEAD/index and334nonTASKSreview
identities unchanged. OPEN process-crash caveat retained; no cause/reliability/native claim.
Source/tests frozen run39/run28; corrected writer successful series20/20. OPEN cross-baseline
SIGSEGV/rootUNKNOWN remains explicit, not resolved by review/PASS. No active writer/check job
or executable queue. Await user direction; no new source, dependency/debugger install,
Git/release/native procedure or broad acceptance authorized. Historical run
states/results below retain their original attribution and do not supersede this gate.

**PARTIAL — corrected checkpoint6 COMPLETE; normal pause before SAME FULL re-review7; WRITER2026-11-28.**
Current6/7 complete:1 planning/scope PRIMARY,2 investigation WRITER,3 source planning PRIMARY,
4 implementation/regressions WRITER,5 testing/full regression/stress WRITER,6 documentation/
freeze WRITER. Updated delivery `docs/dashboard/startup-u22-delivery.md`; corrected review
freeze `artifacts/u22-comparison/writer/run-39/results.json`: full actual-source-baseline-relative
candidate/newtest/report diffs, snapshots/target hashes, exact20command index and all prior
source/review1/run1–38 evidence hashes (including failures/triage) verified immutable. Required
documentation checks4/4PASS (A2audit/dashboard structure/diagnostic structure/whitespace), no
Lua/full20rerun. Source/tests remain exact run28. Task7pending; review1 CHANGES REQUIRED/F1
not cleared by writer correction or20PASS. OPEN cross-baseline SIGSEGV/rootUNKNOWN risk remains.
Source2+A2 correction; focused
245/245groups PASS,28,348,114assertions; same expanded runner against pre-F1 Dashboard gives
44genuineREDs/201PASS,25,080,616assertions. Explicit173→245coverage expansion; all173old
groups/bodies retained. Focused criteria3/3 (genuine RED,full focused GREEN,preservation).
Successful corrected full20 series now20/20PASS (commands1–20 all exit0),0failed/incomplete/unrun
IN THIS SERIES. Checkbox5 checked only after all4exact packets/ordered argv/exits/full-log
hashes/per-command records/current source identities verified in new run38/full20.json.
No failed/incomplete command in this successful series. Exact argv/exits/full-log hashes/source
identities: batch1 `artifacts/u22-comparison/writer/run-31/results.json`; batch2
`artifacts/u22-comparison/writer/run-33/results.json`; batch3
`artifacts/u22-comparison/writer/run-35/results.json`; batch4
`artifacts/u22-comparison/writer/run-37/results.json`. Full current-series index:
`artifacts/u22-comparison/writer/run-38/full20.json`; checkpoint/final preservation output in
that run38. Documentation6 now complete; no review/PRIMARY runtime work started by writer.
The single batch1 revalidation authorization remains consumed; no extra retry or active check job.
Original run29 remains FAILED/INCOMPLETE:3PASS/command4exit-11SIGSEGV/16unrun, empty log,
at `artifacts/u22-comparison/writer/run-29/results.json`; failure stop record run30 unchanged.
This successful series does not relabel or erase that failure or diagnose its cause.
**OPEN validation-risk caveat:** intermittent process SIGSEGV also reproduced under PRIMARY's
accepted-u21.1 Dashboard-only control; not unique to A2, root cause UNKNOWN. Keep original/
triage failures and this caveat in delivery6/SAME FULL re-review/PRIMARY acceptance. No proof
of addon/client or Lua-runtime cause, no independent/native acceptance implied by this PASS.
Exact corrected candidate/diffs/log hashes/new evidence and preservation index:
`artifacts/u22-comparison/writer/run-28/results.json`; bounded report `checkpoint4-a2.md`
there. Checkpoint4 remains complete. PRIMARY's bounded triage and one-revalidation decision
below govern further execution; no active writer/check job at return.
PRIMARY triage scope2026-11-28: inspect unchanged display-cache entrypoint/dependencies and
current frozen candidate; run at most THREE fresh-process executions of the already-approved
exact `lua5.1 tests/display_cache.lua`, exclusive primary triage logs/results. Stop at the
first further nonzero exit; no source/test/runtime/limit change, reduced coverage, debugger,
dependency or alternate command form. This is explicit failure triage, not a denied-operation
retry or full20 substitute. Preserve original run29 SIGSEGV. If all3pass, same writer may
revalidate the unchanged full batch1 once, with a new result; unexplained original runtime
failure remains recorded, never relabelled PASS or diagnosed as an addon/client defect.
PRIMARY triage1 complete: unchanged exact suite exits0,0,-11 in three fresh processes;
`artifacts/u22-comparison/source/primary-triage-1/results.json`, original failure preserved.
Crash reproduces intermittently; no batch resume/acceptance. Next bounded diagnostic scope:
at most THREE fresh installed-Lua invocations with ONLY stdout unbuffering before the exact
full unchanged suite: `lua5.1 -e "io.stdout:setvbuf('no'); dofile('tests/display_cache.lua')"`.
Stop at first nonzero, exclusive primary triage2 logs, no source/body/limits/coverage change.
Read-only discovery of already-installed lua5.1/gdb allowed; no debugger execution, core/
private data read, package install or additional command variant authorized by this scope.
Purpose is last-completed-case evidence, not replacing failed full20 or retry-until-PASS.
PRIMARY triage2: three full unbuffered runs all exit0,76groups/4,325,624assertions each;
no failure site identified. Installed gdb/lldb/valgrind/catchsegv unavailable; no installation
attempt. Next independent control scope: up to FIVE full unchanged display-cache executions
with ONLY Dashboard load redirected to frozen accepted u21.1 source preimage by NEW
`source/primary-triage-3/baseline.lua`; stop at first nonzero. No production file/body edit,
coverage cut, saved/private data, runtime flags or acceptance substitution. Capture exact
loader identity/count and full logs; this tests whether the crash also occurs with accepted
source, not whether a passing retry erases either prior SIGSEGV. No writer/batch2 authorized.
PRIMARY triage3: full accepted-u21.1 Dashboard-only control exits0,-11, then stops; exact
logs/loader hash/accepted source SHA at `source/primary-triage-3/results.json`. Same native
process signal with accepted Dashboard means the failure is not unique to A2; root cause
remains unknown (not declared an addon/client or proven Lua-runtime defect). No code changed.
PRIMARY now authorizes ONE complete unchanged corrected-candidate batch1 revalidation by
SAME writer; preserve run29/triage failures, no reduced tests/runtime tweaks or further retry.
If any command fails, STOP for debugger-scope decision; do not proceed batch2. If all5pass,
continue normal separately dispatched batches2–4. Cross-baseline intermittent process crash
remains an OPEN validation-risk caveat in delivery/re-review/acceptance, never erased by PASS.
No package/debugger install or native procedure authorized. Current4/7; corrected successful
full20 series begins at0/20 for this one explicit revalidation, original3pass/1fail retained.

Independent FULL STATIC review7 remains CHANGES REQUIRED/F1 until SAME FULL re-review;
writer focused PASS is not review acceptance. PRIMARY's persisted initial finding:
PRIMARY persists full return at `artifacts/u22-comparison/review1/findings.md` before advancing.
Reviewer `ses_de452194fffeul1pGCel1uPHrC` read/grep only; no independent execution/hash/Git checks.
Late visibility/combat/clock/integer callbacks can mutate option values or same-handle source
revision without changing identities checked by current(); old ticket can enter changed scope.
Original173groups/full20PASS remain historical writer evidence for the old candidate, not
validation of A2bytes. Seven-task denominator unchanged. PRIMARY owns final-scope admission,
new full revalidation/documentation and review/acceptance gates.
PRIMARY source Amendment2 now settles F1 in the linked contract: recovery-local current()
checks live same-handle revision through the captured pure reader, then bounded raw primitive
option comparisons/owner identity after every late callback. No shared source/Storage policy
change. Actual callback in-place option/source drift must reject with0automaticRefresh/jobs,
preserve new state and noidleRetry. Original reader replacement rejects. New `--pre-f1` mode
uses immutable run24Dashboard snapshot for genuine REDs; no normal-mode artifact dependency.
Exact next: PRIMARY report6/7tasks, prior20/20successful-series checks and docchecks4/4 with
OPEN runtime caveat; dispatch SAME verifier `ses_de452194fffeul1pGCel1uPHrC` for FULL STATIC
re-review of ENTIRE corrected run39frozen scope (not F1-only). Persist findings/gate before
separate PRIMARY full20/local acceptance ONLY if reviewPASS. Original crash stays OPEN risk.
Writer stopped at checkpoint6; no source/test/review/PRIMARY execution or active check job.

Historical pre-review state:
Source revision2+PRIMARY Amendment1. Seven top-level tasks,6/7 complete:1 planning/scope PRIMARY,
2 planning/investigation WRITER,3 source planning PRIMARY,4 implementation/regressions WRITER,
5 testing/full regression/stress WRITER,6 documentation/freeze WRITER.
Focused run-14 GREEN exit0:173/173groups,18,694,192assertions. Same final runner --baseline
exit1:8genuine recovery REDs/4healthyPASS/613823assertions. Focused criteria3/3 satisfied
(genuine baseline RED,focused GREEN,preservation). No implementation blocker or active job.
Full20/task5 now20/20 PASS (commands1–20, all exit0);0failed/incomplete/unrun full20commands.
Task5 checked only after all4batches/exact order/argv/exits/full-log hashes/current candidate
aggregation PASS. Task6 delivery complete; independent review/PRIMARY acceptance7 NOT RUN.
PRIMARY review freeze: `artifacts/u22-comparison/review1/manifest.json`,174identities and
all20writer log hashes/order verified;1128protected paths/source inverse/marker/HEAD/index
exact. First independent reviewer launch `ses_de452194fffeul1pGCel1uPHrC` stopped at usage
limit before a review result; no review PASS or executable evidence inferred. User reports
usage reset; resume that same reviewer for frozen FULL STATIC scope, then persist its gate
before separate PRIMARY full20. No source/test changes or repeated writer checks requested.
Exact batch results: batch1
`artifacts/u22-comparison/writer/run-16/results.json`; batch2 `writer/run-18/results.json`;
batch3 `writer/run-20/results.json`; batch4 `writer/run-22/results.json` under the same U22
packet. Full20 aggregation `artifacts/u22-comparison/writer/run-23/full20.json` preserves all
20exact argv/exits/log hashes/batch packet hashes/source identities. No source/test change
during any batch; no active check job.

A1 correction is ONLY four lines in private recovery consumption: after shown/noncombat,
pcall collector.Now once, ownership recheck, protected C.Integer(now,0), ownership recheck;
only valid integer>=0 enters original Refresh. Missing/throw/invalid time consumes with
zero automatic Refresh/jobs/idle300retry and retained gating. Original gated-state assertion
intact; authorized admission expectation1→0. Normal later nil-clock observed-only/no-cyan
policy is unchanged and covered separately. Corpus explicitly expands121→173groups:
26clock-domain +2later-loss +24clockcallback/validation reentry; seven-task total unchanged.
All old regression assertions except that authorized admission expectation remain intact.

Actual source baseline manifest unchanged:
`artifacts/u22-comparison/source/manifest.json` SHA256
`be6b0e66da9fbfd116f8ccaf4d7021d73356e16635136135e8ca6bda6b6a607d`.
A1 explicit expectation manifest/auditor preserve amended contract without rebaseline.
Final source inverse/exact marker adaptation/1128protected paths/research/HEAD/index PASS;
all run-1–13 evidence unchanged. Run-14 has final baseline/GREEN/full logs/source snapshots/
prior-output hashes. Focused completion details/diffs/candidate hashes/full outcome index:
`artifacts/u22-comparison/writer/run-15/checkpoint4-a1.md` and `results.json` there.
Research report/failures/partial run8–13 remain historical, not relabelled PASS. New delivery
`docs/dashboard/startup-u22-delivery.md`; final actual-source-baseline-relative diffs, new
test/report snapshots, review-target hashes and complete evidence/check index:
`artifacts/u22-comparison/writer/run-24/results.json`. Documentation checks4/4PASS:
A1preservation, exact dashboard/diagnostic structural commands and whitespace; no Lua/full20
rerun. Source/tests unchanged from run15; all old run1–23/source evidence preserved.
No native re-enable/client-trigger claim/independent review or release authority. No blocker,
active writer or check job at return. Review acceptance None—not a review.
Exact next step: PRIMARY relay6/7 tasks and20/20 checks (checkpoint6checks4/4), arrange
independent FULL STATIC review on exact run24 frozen targets and persist findings/gate before
separate PRIMARY full20/local acceptance. Writer stops; no reviewer or PRIMARY execution started.

#### Design — seven tasks and checkpoint boundaries

- [x] **1. Planning — scope/evidence.** PRIMARY reconciles current gates, preserved startup
  feedback/U18 and current accepted source. No repetition of scrolling profiles required.
- [x] **2. Planning/investigation — source-preserving reproduction.** First writer dispatch
  owns ONLY this checkpoint. Trace actual first-open/saved-view publication, native
  capability retirement/migration, Retain, normal frame processing, subsequent Refresh
  and legacy repair on u21.1. New artifact fixture loads unchanged modules; extract
  inspected helper-only slices, never execute old testcase lists for setup. For48/96rows
  run eight explicitly isolated variants: healthy native; genuine legacy initial-decline;
  one-shot rich-publication UpdateScrollChildRect throw; persistent same native-method
  failure; stale rich-publication range; one-frame deferred range; native fault while
  source/context becomes invalid; native fault with migration SetParent/readback failure.
  Log full initial publication → ordinary frame/second frame → explicit UI Refresh/rebuild
  states, independently classify path/disabled/retained/job/migration/physical safety,
  observed/cyan/dot/hover surfaces, offsets and saved-root/token preservation. Injections
  are reachability tests, not actual Retail API evidence. No profession scan or snapshot
  write to recover the view. Retain genuine failures/inconclusive variants. Count16cases
  explicitly; report invalid source as rejected/unknown, never zero or usable observations.
  Explain candidate recovery boundary and safety preconditions, no implementation or
  source-body counterfactual. Persist result and return PARTIAL at this normal checkpoint,
  reporting1/7 then2/7 only if all research requirements complete; later work stays blocked.
- [x] **3. Planning — settle fix.** Depends2; PRIMARY owns exact design and source task,
  allowed files/adaptations/fresh preimages, rejecting tests and full validation inventory.
  Aim at bounded fully validated legacy recovery, not speculative native API changes.
  Any unresolved product or safety fork blocks implementation; research alone grants none.
- [x] **4. Implementation — fix and regression tests.** READY under
  [source revision2](docs/dashboard/startup-u22-contract.md). Same writer resumes ONLY4:
  new baseline RED, narrow fix/focused GREEN/preservation; return before full suites.
- [x] **5. Testing — full regression/stress.** BLOCKED by4. Preserve
  full current U21full19 inventory plus new runner; announce approved independent batches
  and actual checks passed/total, with all failures/unrun checks explicit. No coverage cut.
- [x] **6. Documentation — delivery/freeze.** BLOCKED by4/5. Report exact source/candidate,
  changes/results/limits/recovery and freeze before independent review; no README changes.
- [x] **7. Review and acceptance — distinct gates.** Completed in order after5/6. Independent FULL STATIC
  review first (historical independent executable denial unchanged); persist findings/gate;
  separate PRIMARY complete runtime validation and local acceptance on reviewed bytes.
  No installer/Git/release or native acceptance follows automatically.

#### Files

Research checkpoint2: one implementer owns NEW `docs/dashboard/startup-u22-investigation.md`,
NEW files only inside `artifacts/u22-comparison/writer/run-N/` for positive decimal N, and
ONLY U22 research checkbox/Run state/Report back execution updates. Primary owns task/design,
baseline/manifests/scripts/review/acceptance. All other files protected, including every
production/test/tool/PLAN/README/AGENTS/config/media path and all prior evidence. No children
or parallel agents. Primary does not edit assigned files/active contract while writer works.
Source ownership for4–6 will require a later explicit settled manifest, not inferred here.

**PRIMARY source revision2 manifest (supersedes the research-only ownership for4–6):**
same implementer owns `CraftArmy/Dashboard.lua` ONLY seven source regions in
`docs/dashboard/startup-u22-contract.md`; existing `tests/refresh_continuity.lua` ONLY two
marker literals; NEW `tests/startup_recovery.lua`, `docs/dashboard/startup-u22-delivery.md`;
new original U22 `writer/run-N/` artifacts and ONLY U22 checkboxes4/5/6, Run state/Report back.
Research report and all completed research outputs are frozen/protected. PRIMARY owns
source contract/baseline/auditor/batch scripts/manifests and checkpoints3/7. No source/test
edits during checkpoint5 batches or review. All other ownership/safety restrictions remain.

#### Tests

Research only, installed Lua5.1, project root, scripts/helper slices inspected first:

```sh
lua5.1 artifacts/u22-comparison/writer/run-N/reproduce.lua
python3 -B artifacts/u22-comparison/audit.py
git diff --check -- TASKS.md docs/dashboard/startup-u22-investigation.md
```

N is a positive decimal integer, new script/output paths only. Preserve completed/failed
logs, scripts and results before numbered corrections; never overwrite existing evidence.
Finite local fixture runs may use timeout0; no polling/background-progress invention.
Read-only source/Git/hash inspection and JSON/result aggregation/logging within owned
artifacts permitted. No Lua subprocess/network/private data, old suite/runner execution,
source-body substitutions or denial retries. No new CPU/heap/profile work. Research
preservation PASS is not Lua/client correctness or future source permission.

**Source revision2 exact additional commands**, inspected first, project root/Lua5.1:

```sh
lua5.1 tests/startup_recovery.lua --baseline
lua5.1 tests/startup_recovery.lua --pre-f1
lua5.1 tests/startup_recovery.lua
python3 -B artifacts/u22-comparison/source/audit-a2.py
python3 -B artifacts/u22-comparison/source/batch.py writer N
```

Batch N is1,2,3or4, each exactly five commands from source/commands.json (full20).
Run only the NEXT dispatched batch, return/checkpoint after it. Full20 includes NEW runner
then all19U21 commands; direct individual inventory commands allowed for focused checks
when dispatched. Freeze source/tests after4; any failure during5 returns to PRIMARY before
correction/restart. PRIMARY separately uses the same batch.py with actor `primary` at7.
All full logs/results are exclusive numbered runs; timeout0 allowed. No old full19 fixed
runner as a replacement, no skipped coverage, source change, native/denial retry.
Original source/audit.py/manifest remain immutable historical revision2. Amendment1 changes
only the linked source-contract clock wording and this exact task contract; its separate
manifest/auditor verify those approved deltas while retaining all old source-region bounds.
Amendment2's separate source/amendment2.json/audit-a2.py add only the approved F1 contract/
task expectation changes over A1. All original manifests/auditors, pre-A2 contract/task and
review1/writer evidence are preserved; source seven-region/old-test marker bounds stay exact.

#### Out of scope

No production/tests edits before3, native re-enable, guessed API tolerances/guard relaxation,
unbounded automatic retries, saved-value/schema/destructive-action changes, scans/resets,
profession/training/purchase/gear changes, additional scrolling architecture, private data,
native checks/captures, dependencies, instruction/README/config/global-skill edits or Git/
install/release/deploy. Platform review N/A for local research; reassess source scope at3.

Source revision2 allows ONLY its bounded one-shot normal saved-view rebuild, not arbitrary
retries or native re-enable. Platform review remains N/A: local Lua/test change, no CI/CD,
hosting/security/IAM/release behavior. Native procedures and all unrelated work stay outside.

#### Report back

WRITER checkpoint2 return2026-11-27: PARTIAL task, normal pause;2/7 top-level tasks complete
(1 planning/scope PRIMARY;2 planning/investigation WRITER). New report
`docs/dashboard/startup-u22-investigation.md` freezes full16case membership/64core+24movement
states and candidate safety boundary, not a chosen fix. Final complete script/data/full logs:
`artifacts/u22-comparison/writer/run-5/`; `writer/run-6/aggregation.json` verifies all16 streamed
records, source/containment/offset/saved graph,36full cell/tree normal+Shift hover comparisons
and30strict legacy-family surfaces.14hidden cyan width differences versus healthy native
preserved, not normalized. Original failed fixture attempts run-1 (numeric-ID misuse),run-2
(slice endpoint),run-3 (native input queued, not synchronous) remain immutable; run-4 complete
but augmented by run-5 full pool evidence. One failed read-only JSON-summary inspection is
documented under run-6. No addon defect inferred from fixture failures.

Final exact commands/exits/log/file hashes and preservation/scope index:
`artifacts/u22-comparison/writer/run-7/results.json`. Required research checks3/3: final Lua
reproduction, preservation audit, scoped diff; supplemental read-only aggregation exit0.
All1094protected paths/all4accepted U21 targets/HEAD/index/staged diff unchanged. Source,
tests, tools, prior evidence/PLAN/README/AGENTS/config untouched. Only owned new report/new
numbered artifacts/U22execution fields changed. No production-body substitution, old case
list/full suite execution, scans to recover, source restoration, native retry/re-enable,
profile/timing/client trigger claim, install/Git/dependency/native ask or denial retry.
Review acceptance None—not a review; historical independent executable denial stays NOT RUN.

Smallest candidate boundary: current completed valid source + capability-only retirement +
proven legacy migration, requalified under current owner before ready decorations. Unsafe
source/physical failures do NOT qualify; clearing retained/completed alone is insufficient.
PRIMARY owns task3 settlement of exact recovery semantics/file/preimage/regression/full-check
contract. Current activity: planning/investigation frozen at checkpoint; five tasks remain.
Exact resume: PRIMARY relays progress/settles3, then resumes SAME writer for bounded approved
implementation4. No executable source queue or open research blocker at this normal pause.

PRIMARY task3 settlement2026-11-27: inspected all research/report/source evidence; verified
16case/64core+24movement membership, exact array/log equality, no acquisition/source writes,
token/offset/latch/recovery expectations and frozen identities; preservation1094paths/all4U21
PASS. `artifacts/u22-comparison/research-primary-validation.json` preserves attribution; no Lua
rerun or actual-client diagnosis. Chosen source design: one-shot next-frame normal saved-view
Refresh/StartBuild ONLY after enabled-native completed publication fails capability and
successfully migrates; stale/unsafe/failed migration excluded, exact ticket requalification,
native permanently retired. Full source boundary/semantics/regressions/checkpoints in
`docs/dashboard/startup-u22-contract.md`. User startup-fix request supplies objective authority;
no new product fork. Seven-task denominator unchanged; PRIMARY3 complete →3/7.

PRIMARY checkpoint4 blocker persisted/resolved2026-11-27: WRITER run12 full handoff/failed
120/121focused state inspected before resumption; new clock prerequisite is explicit in
source contract Amendment1. Safe existing observed-only behavior is not called a data bug.
Recovery-specific preflight gate preserves nil-clock retained assertion without changing
global source-build semantics or weakening safety; clock callback itself must reject newer
owners. Source scope still seven regions, marker-only old test adaptation, full20 unchanged.
Historical failing run8–13 and original task/contract preserved; no full-suite authority
until checkpoint4 GREEN. SAME writer resumes focused4 only; top-level total still7.

WRITER checkpoint4 PARTIAL/BLOCKED2026-11-27:3/7 complete, NOT4/7. Implemented only the
seven Dashboard windows/marker u22.1 and exact two refresh marker literals; NEW
`tests/startup_recovery.lua` uses inspected old helper-only definitions, never testcase
lists/research artifacts for setup. Source retains disabled native; ticket consumed before
callbacks; full source/options/identity/epoch/physical/visibility/noncombat qualification,
exact production Refresh/StartBuild identities, lifecycle cancellation, no cleanup/retry of
newer owner. No saved writes/acquisition/revision bump/flag-clear/native retry to recover.

Exact executed commands: `lua5.1 tests/startup_recovery.lua --baseline` exit1, genuine8REDs/
4healthyPASS/613823assertions (run-8); `lua5.1 tests/startup_recovery.lua` exit1 on runs9/10/11:
78/95groups PASS with17fail;119/121PASS with2fail; final120/121PASS with1fail,
13,197,520assertions. Every log/script/source snapshot preserved under new run-N. Run-9's
eight raw hidden-width movement differences were unequal movement history, fixed by giving
both independent legacy/explicit oracles identical actions, no normalization. Eight Check
reentry probes used nonexistent Lua5.1 tail-return events, corrected to real call identity.
Run-10 invalid-handle decline assertion was overbroad (disabled need not mean capability);
new unsafe-context control uses valid handle plus changed revision, not an options decline.
All prior failures immutable. No old production function body or old assertion changed.

Sole final failing requirement: `consumed failed rebuild clock`. With Now=nil, unchanged
normal source pipeline completes observed-only source and allows actions while suppressing
cyan; the new runner's fail-closed gating assertion rejects it. It also proves one automatic
attempt/two builds, no retry through300idle frames, no saved graph/token changes and safe
explicit recovery after valid clock, before retaining the failure. Contract line107 says
invalid clock must stay fail-closed, but chosen ordinary Refresh/StartBuild accepts nil time.
PRIMARY owns exact interpretation/amendment and (if needed) bounded clock-gate/source/test
semantics. Writer stopped rather than adding a new clock query/policy or weakening rejection.

`python3 -B artifacts/u22-comparison/source/audit.py` preflight/pre-GREEN/final exit0:
seven-region inverse/exact two-marker adaptation/1128protected paths/research/prior evidence/
HEAD/index/staged diff preserved. Exact commands/exits/log hashes/candidate snapshots/actual
preimage-relative source/test/task diffs: `artifacts/u22-comparison/writer/run-12/results.json`;
implementation/coverage/blocker detail in that directory's `checkpoint4-report.md`.
Focused3criteria:2satisfied (genuine RED,preservation),1FAILED (full GREEN). Full20commands,
docs6, independent review/PRIMARY runtime acceptance/native/API checks NOT RUN. Review
acceptance None—not a review. No client-trigger/performance/smoothness claim or new native ask.
Exact next step: PRIMARY resolves nil-clock prerequisite, then SAME writer finishes4 and
returns; no batch5 until all focused requirements pass. No check job remains active.
One post-report audit exit1 caught an execution-reason edit in the PRIMARY-owned task4
description; restored exact original wording, leaving only authorized [!] checkbox and
execution fields. Failure log run-12/audit.log retained; corrected final audit in run-13.

WRITER Amendment1/checkpoint4 completion2026-11-27: PARTIAL task at normal checkpoint,
4/7 complete (1 planning/scope PRIMARY;2 investigation WRITER;3 source planning PRIMARY;
4 implementation/regressions WRITER). A1 preflight source/audit-a1.py exit0, resumed partial
source/runner hashes match dispatch. Added only recovery-specific four-line protected clock
admission within seventh approved source region; no global Refresh/StartBuild clock policy
change. Invalid/missing/throw/nonfinite/negative/fractional clock consumes, retains, enters
zero Refresh/jobs and does not retry in300idle frames. Valid0and200 qualify; later nil clock
inside normal build preserves observed-only/no-cyan/valid-source behavior. Native stays retired.

Exact final focused commands in run-14: `lua5.1 tests/startup_recovery.lua --baseline` exit1,
8genuine recovery REDs/4healthyPASS/613823assertions; `lua5.1 tests/startup_recovery.lua` exit0,
173groups/0failed/18,694,192assertions. Final runner/source frozen before both commands; no
post-GREEN source/test change. All8recoveries/24cancellations/96reentry combinations PASS,
full legacy surfaces/14cell+8tree normal/Shift hovers/token/source/offset/idle/U19/U21 budgets
retained. A1 adds26clock-domain,2later-loss,24clock-callback/validation reentry groups; explicit
121→173test-group expansion, seven-task total unchanged. Nil-clock gated-state assertion stays;
only PRIMARY-authorized admission-attempt expectation1→0 changed. No other assertion relaxed.
No new failed correction attempt; all old failed/partial outputs remain unchanged.

`python3 -B artifacts/u22-comparison/source/audit-a1.py` preflight/final exit0:1128protected,
seven-region inverse/exact two-marker adaptation/research/prior evidence/HEAD/index/staged
diff preserved. Explicit Amendment1 expectation deltas only; historical audit.py not rerun.
Final exact commands/exits/log hashes/actual-preimage and A1-only diffs/candidate hash index:
`artifacts/u22-comparison/writer/run-15/results.json`; bounded completion/clock/coverage record
in `checkpoint4-a1.md` there. Full run1–13 identities rechecked against run14 preflight capture.
Focused criteria3/3 satisfied; full20commands0/20 NOT RUN, no delivery6/review/acceptance/native
or timing/profile check. Historical independent executable denial remains NOT RUN. Review
acceptance None—not a review; focused GREEN is not acceptance or client API/rootcause proof.
No blocker. Exact next action: PRIMARY relay4/7 progress, dispatch task5 batch1 ONLY to SAME
writer, then return after those five commands. No full-suite command started at this stop.

WRITER checkpoint5 BATCH1 ONLY2026-11-27: PARTIAL normal checkpoint pause,4/7 tasks complete
(1 planning/scope PRIMARY,2 investigation WRITER,3 source planning PRIMARY,4 implementation/
regressions WRITER). Testing5 partial:5/20 approved commands PASS,15NOT RUN. Exact inspected
entrypoint `python3 -B artifacts/u22-comparison/source/batch.py writer 1` with timeout0 exit0,
exclusive packet `artifacts/u22-comparison/writer/run-16/`:1 startup_recovery,2 setter_allocation,
3 legacy_ready_scroll,4 display_cache,5 render_transactions, each `lua5.1 tests/<name>.lua`,
all exit0. Complete argv/exits/full-log SHA256s at run16/results.json and per-command JSON.
No reduced assertions/stress or old fixed runner substituted. Source hashes match frozen
run15 before/during/after batch. Original/A1 manifest hashes exact, no rebaseline.

New batch execution (WRITER, not independent): startup173groups/18,694,192assertions;
allocation25/5,603,806;legacy37/21,656,897;display76/4,325,624;transactions38/2,284,059,
all0failed. Checkpoint4 focused results remain separately prior WRITER evidence; batch1
reruns startup as command1 of full20, not an independent verification. Source/audit-a1.py
preflight/final exit0,1128protected/seven-region inverse/exact marker/HEAD/index preserved.
Checkpoint record/final audit log under new run17. Source/tests/prior evidence unchanged;
only new batch/checkpoint artifacts and U22execution fields written. No active check job.

No blocker, failed or incomplete batch1 command. Commands6–20/batches2–4, delivery6,
independent review/PRIMARY acceptance/native/API/timing checks NOT RUN; historical independent
executable denial remains NOT RUN. Review acceptance None—not a review. No client-trigger,
API behavior or native performance/acceptance inferred from local fixture PASS. Exact next:
PRIMARY report4/7 and5/20 progress, dispatch ONLY batch2 to SAME writer, then return after it.
Task5 checkbox remains unchecked; no batch2/task6 command or source correction authorized here.

WRITER checkpoint5 BATCH2 ONLY2026-11-27: PARTIAL normal checkpoint pause;4/7 tasks complete
(1 planning/scope PRIMARY,2 investigation WRITER,3 source planning PRIMARY,4 implementation/
regressions WRITER). New batch2 commands6–10 all exit0; cumulative full20 progress10/20PASS,
commands11–20/batches3–4 NOT RUN. Prior batch1 five PASS remains separately WRITER-attributed
at run16; no independent runtime or client/native/API inference. No active process/blocker.

Inspected exact scripts/dependent helper loaders/workloads/termination, then executed ONLY
`python3 -B artifacts/u22-comparison/source/batch.py writer 2` with timeout0, exit0. Exclusive
run18 packet:6 `lua5.1 tests/native_viewport.lua`,7 `lua5.1 tests/render_diff.lua`,
8 `lua5.1 tests/scroll_performance.lua`,9 `lua5.1 tests/cooking_enchant.lua`,
10 `lua5.1 tests/fontstring_continuity.lua`; complete argv/exits/full logs/SHA256s at
`artifacts/u22-comparison/writer/run-18/results.json` and per-command JSON. All original
assertions/full stress retained, no source/test changes or unapproved correction.
New WRITER results: native106groups/3,530,233assertions;renderdiff29/3,194,563;
scroll25/2,029,825;Cooking12/81,968;font9/1,331,614; all0failed. These are synthetic/local
correctness/operation results, not actual client API behavior, rootcause or native acceptance.

Original source/A1 manifest and frozen run15 source identities exact, prior unchanged-source
batch1 PASS verified before entry; batch runner checks same candidate before/after. A1
preservation preflight/final exit0:1128protected/seven-region inverse/exact marker/HEAD/index
unchanged. New checkpoint/final audit evidence in run19. Only new run18/run19 artifacts and
U22execution fields written; prior evidence/source/tests untouched. No batch3/task6/new native
ask/install/Git/dependency/private-data/denial retry. Review acceptance None—not a review;
historical independent executable denial remains NOT RUN. Task5 remains unchecked.
Exact next action: PRIMARY report4/7 and10/20, dispatch ONLY batch3 to SAME writer, then return
after its five commands. Do not continue silently to batch4 or mark20/20 before execution.

WRITER checkpoint5 BATCH3 ONLY2026-11-27: PARTIAL normal checkpoint pause;4/7 tasks complete
(1 planning/scope PRIMARY,2 investigation WRITER,3 source planning PRIMARY,4 implementation/
regressions WRITER). Commands11–15 all exit0; cumulative full20 progress15/20PASS. Remaining
commands16–20/batch4 NOT RUN; no failed/incomplete command in batches1–3, no active process.
Prior batches1–2 remain separately WRITER-attributed at run16/run18; no independent runtime,
target-client API/trigger/rootcause or native performance acceptance claimed.

Inspected full U22/revision2+A1 contract, runner and five entrypoints/dependent helper loaders,
then executed ONLY `python3 -B artifacts/u22-comparison/source/batch.py writer 3`, timeout0,
exit0. Exclusive packet `artifacts/u22-comparison/writer/run-20/results.json` contains exact
argv/exits/full-log SHA256s and frozen candidate identities, with full logs/per-command JSON:
11 `lua5.1 tests/collection_continuity.lua`,12 `lua5.1 tests/refresh_continuity.lua`,
13 `lua5.1 tests/profession_completion.lua`,14 `lua5.1 tests/gathering_activation.lua`,
15 `lua5.1 tests/profession_expansion.lua`. Original full assertions/stress retained.
New WRITER results: collection31groups/859,923assertions;refresh61/1,339,768;
completion15/31,278;gathering12/13,223;expansion16/221,046; all0failed (synthetic/local only).

Exact original/A1 manifests and run15 candidate identities verified; prior run16/run18
same-candidate PASS/log hashes checked. No drift/rebaseline/source/test correction. A1
preservation preflight/final exit0:1128protected/seven-region inverse/exact marker/HEAD/index
unchanged. Checkpoint/final audit evidence at run21; only new run20/run21 evidence and U22
Run state/Report back written. No batch4/delivery6/children/native/install/dependency/private/
Git/release/denial retry. Review acceptance None—not a review; independent executable denial
remains NOT RUN. No blocker. Task5 stays unchecked until20/20. Exact next: PRIMARY relay4/7
tasks and15/20 checks, dispatch ONLY batch4 to SAME writer, then return before documentation6.

WRITER checkpoint5 BATCH4 ONLY2026-11-27: PARTIAL normal checkpoint pause;5/7 tasks complete
(1 planning/scope PRIMARY,2 investigation WRITER,3 source planning PRIMARY,4 implementation/
regressions WRITER,5 testing/full regression/stress WRITER). Commands16–20 all exit0;
cumulative full20commands20/20PASS,0failed/incomplete/unrun. All4batches were separately
dispatched and checkpointed; prior15 results remain WRITER-attributed, not independent review.

Inspected full current U22/revision2+A1 contract, exact runner/commands, dashboard/diagnostic
entrypoints and relevant fixture runners/stress work, both structural scripts and whitespace
command. Executed ONLY `python3 -B artifacts/u22-comparison/source/batch.py writer 4`, timeout0,
exit0. Exclusive packet `artifacts/u22-comparison/writer/run-22/results.json` and per-command
JSON/full logs preserve exact argv/exits/SHA256s:16 `lua5.1 tests/dashboard.lua`,
17 `lua5.1 tests/run.lua`,18 `python3 tools/check_dashboard.py`,
19 `python3 tools/check_diagnostics.py`,20 `git diff --check`. No source/test change,
reduced stress/assertions or old fixed full19 runner substitute. Dashboard512PASS/0failed,
K6supplement744checks/K7supplement565checks0failed;diagnostics23/23PASS;both structural
checksPASS;whitespace exit0/emptylog. Full46/100/200x2 rich growth retained (400rows at200).

Preflight verified exact original/A1 manifests, run15 frozen candidate and prior run16/18/20
ordered argv/exits/full-log hashes. New run23/aggregate.py exit0 verifies all4results packet
identities,20exact ordered argv,20exit0, all full-log SHA256s/per-command JSON/current frozen
candidate. Full evidence `artifacts/u22-comparison/writer/run-23/full20.json`; only after
this aggregate PASS was checkbox5 marked done. A1 preservation preflight exit0:1128protected,
seven-region inverse/exact marker/research/HEAD/index unchanged; final audit in run23/audit.log.
No rebaseline/HEAD substitution; prior failed/incomplete attempts stay immutable historical.

Only new run22/run23 evidence and U22checkbox5/Run state/Report back written; no active job.
No blocker. Stopped before documentation6/review7; independent executable denial remains
NOT RUN. Review acceptance None—not a review. Writer local fixture/structural/stress PASS
does not establish actual Retail trigger/API behavior/native performance or PRIMARY acceptance.
No native/install/private/dependency/children/Git mutation/release/denial retry. Exact next:
PRIMARY report5/7 tasks and20/20 checks, separately dispatch ONLY documentation6 to SAME writer,
then return before independent review7. No delivery document created by this batch dispatch.

WRITER checkpoint6 documentation/freeze ONLY2026-11-27: PARTIAL normal checkpoint pause;
6/7 tasks complete (1 planning/scope PRIMARY,2 investigation WRITER,3 source planning PRIMARY,
4 implementation/regressions WRITER,5 testing/full regression/stress WRITER,6 documentation/
freeze WRITER). New `docs/dashboard/startup-u22-delivery.md` records research16cases/64core+
24movement states; chosen one-shot original saved-view Refresh/StartBuild path, capability-only
retirement/migration preconditions, native permanently disabled, lifecycle/owner/reentry refusal,
A1clock admission versus unchanged later clock-loss policy, seven source regions/two markers,
saved graph/token/noacquisition safety, full surfaces/hovers/independent offsets, U19/U21 control
limits, genuine8baselineREDs/4healthyPASS, focused173/173/18,694,192assertions and full20PASS.
Historical research/implementation/clock/audit failures and explicit PRIMARY A1 are preserved,
not relabelled successful or inferred client behavior. Report adds no new runtime policy.

Preflight rechecked source manifest SHA256be6b0e66da9fbfd116f8ccaf4d7021d73356e16635136135e8ca6bda6b6a607d,
A1manifest1e54d73fd31ed2089e537638dd3ac37c4e366c582b0289b36d9767502a351597, run15 candidate,
focused/early frozen evidence, all4batch result hashes/exact20ordered argv/exits/full-log
SHA256s/per-command JSON and current candidate against run23 aggregation. Prior run1–23/file
hashes captured before documentation and verified unchanged at final freeze; source directory
identities unchanged. No rebaseline/HEAD-only diff or old artifact edits.

Checkpoint6 checks4/4PASS (WRITER; separate from prior full20):
`python3 -B artifacts/u22-comparison/source/audit-a1.py` preflight/final exit0,1128protected/
seven-region inverse/exact marker/research/HEAD/index preserved;
`python3 tools/check_dashboard.py` exit0,155Markdown/861local links/eight diagnostic hashes;
`python3 tools/check_diagnostics.py` exit0;`git diff --check` exit0/emptylog. Scripts inspected
first. Exact argv/exits/full logs/hashes: `artifacts/u22-comparison/writer/run-24/checks.json`;
no full20/Lua rerun or reducedcoverage. Full20 remains WRITER20/20 (run16/18/20/22), not
independent execution. Untracked targets/new report also directly checked for whitespace.

Final new run24/results.json freezes complete actual-source-preimage-relative Dashboard/
refresh/task diffs, new runner/report additions from absent baseline, separate PRIMARY A1
contract/task deltas, source/test/delivery/research/contract/task snapshots and target hashes,
all prior-run evidence index and final log/file hashes. Source/test hashes remain exact run15;
only NEW delivery/run24 artifacts and U22checkbox6/Run state/Report back changed. No blocker,
active writer or check job at return. Independent FULL STATIC review, historical denied
independent executable verification, PRIMARY full20/local acceptance, native/API/performance
acceptance and installation/release remain NOT RUN. Review acceptance None—not a review.
No children/native/private/dependency/install/Git mutation/denial retry. Exact next: PRIMARY
report6/7 and20/20 (docchecks4/4), arrange independent FULL STATIC review against run24 frozen
targets, persist its gate, then separately handle PRIMARY execution/acceptance. Writer returns
before any review or PRIMARY runtime work; no release authority implied.

INDEPENDENT REVIEW12026-11-27: verifier `ses_de452194fffeul1pGCel1uPHrC` COMPLETE/FULL STATIC
CHANGES REQUIRED, F1 medium, persisted at `artifacts/u22-comparison/review1/findings.md` before
any correction. Full old candidate Dashboard10cc3f2c…1f4bc/runner1a204bb7…8a5a3 and174freeze
identities. Late callback can mutate option values/same-handle source without changing cheap
identities, violating exact ticket admission.96old reentry cases do not cover those mutations.
Reviewer read/grep only, all381test lines/helper prefixes/relevant source/full diff/reports/
all20writerlogs inspected; no executable/hash/Git checks, no writes/children/denial retry.
Raw29MBresearch not exhaustively reread; scripts/aggregation/reports inspected. All prior
fingerprints/protection remain PRIMARY-attributed. No client/native/performance acceptance.
PRIMARY Amendment2 settles recovery-local live-revision/raw-options current() checks and
genuine pre-F1 REDs; source/research baseline and prior outcomes preserved. Tasks4–6reopened,
current3/7; affected full20 rerun/re-freeze/SAME FULL re-review required before acceptance.

WRITER source2+A2/F1 correction checkpoint4 ONLY2026-11-27: PARTIAL normal checkpoint pause,
4/7complete (1 planning/scope PRIMARY,2 investigation WRITER,3 source planning PRIMARY,
4 implementation/regressions WRITER). Only approved publication/consumption windows changed:
ticket captures pure S.Revision reader, refuses replacement; consumption ownerCurrent() keeps
cheap checks, stronger current() checks owner→captured live revision→owner/reader/revision→
bounded raw/plain max16keys options AND context-options versus captured values→cheap owner.
No helper/native/collector callback after final primitive comparison, no recursive/global
source/clock/timer/Storage policy change. Every existing late-boundary current() is stronger.
No old test/marker, saved write/acquisition/native capability/repair or delivery6 change.

New --pre-f1 mode loads ONLY Dashboard from immutable run24 snapshot. Same expanded runner
first executes on unchanged old source: `lua5.1 tests/startup_recovery.lua --pre-f1` run26 exit1,
201PASS/44genuineRED/25,080,616assertions; all173old groups and28new throw controls PASS.
44REDs=28late return drift escapes(24hook+4actual Now)+4reader replacement+12raw option domain;
all fail zero-old-Refresh assertion, not fixture setup. Corrected source:
`lua5.1 tests/startup_recovery.lua` run27 exit0,245/245PASS,28,348,114assertions. No failed GREEN
attempt. All old assertion bodies remain exact; only loader option/header and new cases added.
Coverage explicitly173→245:48hook late drift(2sizes×4boundaries×live/context/source×return/throw),
8actual Now callback drift,4reader-replacement,12raw-domain cases. Same-handle Apply mutations
are deliberate fixture observations; graphs/new tokens/options/cheap identities survive,
automaticRefresh/builddelta0/nojob/retainedgated/no300idleRetry; full old surface/owner/budget
controls retained. Not client-trigger/API/native acceptance evidence.

Preflight exact original/A1 manifests/starting run15candidate/review identities except approved
TASKS/contract amendments; source/audit-a2.py preflight/pre-GREEN/final exit0,1128protected/
seven-region inverse/exact marker/research/HEAD/index preserved. All prior run1–24/source/
review1/old delivery hashes captured run25/prior-evidence.json and unchanged at final freeze.
Full exact argv/exits/log SHA256s/source snapshots: run26/run27/results.json; source/A2delta/
newtest/task diffs/candidate hashes/full evidence index run28/results.json and checkpoint4-a2.md.
New full20=0/20NOT RUN; old20PASS remain oldcandidate only. No delivery6 edit or full-suite
batch/children/native/private/install/dependency/Git mutation/denial retry. Review acceptance
None—not a review; initial independent CHANGES REQUIRED remains until SAME FULL re-review.
No implementation blocker or active process. Exact next: PRIMARY report4/7,245/245focused,
0/20new full20; dispatch ONLY new task5batch1 to SAME writer, then return before batch2.

WRITER corrected checkpoint5 BATCH1 ONLY stop2026-11-28: PARTIAL/BLOCKED,4/7tasks remain
complete (1 planning/scope PRIMARY,2 investigation WRITER,3 source planning PRIMARY,
4 implementation/regressions WRITER). Inspected full U22/source2+A2, exact batch runner/five
entrypoints/helper dependencies/full workloads/termination; no source/test/doc6 edit.
`python3 -B artifacts/u22-comparison/source/batch.py writer 1` timeout0 exited1. Exclusive
packet `artifacts/u22-comparison/writer/run-29/results.json` preserves exact argv/exits/full-log
SHA256s/per-command records/current source identities. Commands1–3 exit0: startup245groups/
28,348,114assertions,allocation25/5,603,806,legacy37/21,656,897; all0failed groups.
Command4 `lua5.1 tests/display_cache.lua` exit-11 (SIGSEGV); its full04.log is empty,
SHA256e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855. No test summary,
assertion failure, crash location or rootcause inferred. This suite remains INCOMPLETE.
Command5render_transactions and commands6–20/batches2–4 NOT RUN; current full20=3PASS/1failed/
16unrun out of20. Batch runner stopped immediately and checked unchanged source after exit.

Preflight original/A1/A2 manifest/run28candidate and correction/prior evidence hashes exact;
A2preservation audit preflight PASS1128protected/seven-region inverse/exact marker/research/
HEAD/index. Final preservation output/stop record at new run30. Frozen candidate unchanged:
Dashboardaa77a88e28a5cdb8f82d40f85e53da5bad962145d6ed17b289c013355827a62f;
startuprunnere9972207ac01c286c2e700e540abd94b1571e163ff4a1a4de95ad156ccc6fd2c;
refreshcc2b51187c374341b2018fa05aa3f5f49c03c98075001aa5be45f787cb1e0093.
Only new run29/run30 evidence and U22Run state/Report back written. Prior successful/failed
evidence/source/tests/research/delivery untouched. No fix, rerun, coverage reduction, child,
native/private/install/dependency/Git mutation/denial retry. No active process. Review acceptance
None—not a review; review1 CHANGES REQUIRED remains. Writer mocks/oldfull20 do not prove client
API/trigger/performance or validate corrected unrun suites. PRIMARY owns this runtime-validation
blocker. Exact next: PRIMARY report4/7 and3/20,1failed/incomplete/16unrun; inspect run29/run30
and settle explicit bounded triage/resume scope before SAME writer execution. Task5 unchecked;
do not advance batch2 or docs6 on FAILED/INCOMPLETE batch1.

WRITER corrected checkpoint5 BATCH1 ONE explicit revalidation2026-11-28: PARTIAL normal
checkpoint pause,4/7tasks complete (1 planning/scope PRIMARY,2 investigation WRITER,
3 source planning PRIMARY,4 implementation/regressions WRITER). Consumed PRIMARY's explicit
single unchanged complete-batch authorization after bounded triage; NOT an automatic retry.
Rechecked full U22/source2+A2, exact runner/commands, previously fully inspected entrypoints/
helper dependencies and unchanged file identities. Executed exactly
`python3 -B artifacts/u22-comparison/source/batch.py writer 1`, timeout0, exit0. Exclusive
`artifacts/u22-comparison/writer/run-31/results.json` records all5exact argv/exits/full-log
SHA256s/per-command JSON/frozen corrected identities:1startup_recovery,2setter_allocation,
3legacy_ready_scroll,4display_cache,5render_transactions, each `lua5.1 tests/<name>.lua`, exit0.
Full original stress/assertions/runtime settings unchanged. New WRITER results:
startup245groups/28,348,114assertions;allocation25/5,603,806;legacy37/21,656,897;
display76/4,325,624;transactions38/2,284,059; all0failed. Successful corrected series5/20PASS,
15unrun(commands6–20);0failed/incomplete command in this revalidation. Task5 remains unchecked.

Original run29 stays FAILED/INCOMPLETE(3PASS/1failed/16unrun), command4SIGSEGV-11/emptylog;
no outcome overwritten. PRIMARY triage attribution remains separate: exact unchanged suite
triage1exits0,0,-11;stdout-only-unbuffered full triage2three0;accepted-u21.1 Dashboard-only
full triage3exits0,-11. Their complete packets remain at source/primary-triage-1/2/3/results.json;
writer did not repeat those commands or borrow their PASS as current full20. Root UNKNOWN;
cross-baseline crash not unique to A2 but not proved an addon/client/Lua-runtime defect.
**OPEN validation risk must remain in delivery6/re-review/PRIMARY acceptance even after PASS.**
Unavailable installed debugger tools do not authorize install or debugger execution.

Preflight exact original/A1/A2 manifests/run28+run29candidate/old entrypoint+dependency hashes,
run29and all PRIMARY triage log hashes verified. A2audit preflight/final PASS1128protected/
seven-region inverse/exact markers/research/HEAD/index. Batch runner checked identical source
before/after. Only new run31/run32 evidence and U22Run state/Report back written; no source/
test/doc6/runtimeflag/coverage/oldartifact change, batch2, extra retry, debugger, child, native,
private/install/dependency/Git mutation/denial retry. No active process at return. Review
acceptance None—not a review; review1 CHANGES REQUIRED remains until SAME FULL re-review.
Exact next: PRIMARY report4/7 and5/20successful series with OPEN runtime caveat; dispatch ONLY
batch2 to SAME writer, then return before3. This batch1 authority is consumed; no auto advance.

WRITER corrected checkpoint5 BATCH2 ONLY2026-11-28: PARTIAL normal checkpoint pause;
4/7tasks complete (1 planning/scope PRIMARY,2 investigation WRITER,3 source planning PRIMARY,
4 implementation/regressions WRITER). Current successful corrected series10/20PASS;
commands11–20/batches3–4 NOT RUN; no failed/incomplete command in run31/run33 series. Task5
remains unchecked; no active job. Read full U22/source2+A2, exact runner/command manifest,
re-inspected load/termination boundaries and verified previously fully inspected command6–10/
helper identities unchanged. Executed ONLY `python3 -B artifacts/u22-comparison/source/batch.py writer 2`,
timeout0, exit0. Exclusive `artifacts/u22-comparison/writer/run-33/results.json` and per-command
JSON/full logs preserve exact argv/exits/SHA256s/current source identity:
6 `lua5.1 tests/native_viewport.lua`,7 `lua5.1 tests/render_diff.lua`,
8 `lua5.1 tests/scroll_performance.lua`,9 `lua5.1 tests/cooking_enchant.lua`,
10 `lua5.1 tests/fontstring_continuity.lua`; all exit0. New WRITER synthetic/local results:
native106groups/3,530,233assertions;renderdiff29/3,194,563;scroll25/2,029,825;
Cooking12/81,968;font9/1,331,614; all0failed, full stress/assertions/runtime settings unchanged.

Original/A1/A2 manifests/run28 candidate exact, current run31 five PASS ordered argv/exits/
full-log hashes verified; old candidate full20 not counted. Original run29 failure and PRIMARY
triage log hashes intact. A2audit preflight/final PASS1128protected/seven-region inverse/exact
markers/research/HEAD/index; final output/checkpoint at run34. Source/tests untouched during
batch; batch runner checked source before/after. Only new run33/run34 evidence and U22Run
state/Report back written. No extra retry, correction, runtime/coverage change, batch3/doc6,
debugger/children/native/private/install/dependency/Git mutation or denial retry.

**OPEN cross-baseline intermittent SIGSEGV/rootUNKNOWN remains:** run29 FAILED/INCOMPLETE and
PRIMARY triage1(0,0,-11)/triage2(three full unbuffered passes)/triage3acceptedDashboard(0,-11)
stay immutable/separately attributed; new PASS neither erases failure nor proves a Lua/addon/
client cause. Carry caveat into delivery6/SAME FULL re-review/PRIMARY acceptance. Review
acceptance None—not a review; independent review1 CHANGES REQUIRED remains, independent runtime/
native/API/performance/PRIMARY acceptance NOT RUN. Exact next: PRIMARY report4/7 and10/20 with
OPEN caveat, dispatch ONLY batch3 to SAME writer, return after those five commands before4.

WRITER corrected checkpoint5 BATCH3 ONLY2026-11-28: PARTIAL normal checkpoint pause;
4/7tasks complete (1 planning/scope PRIMARY,2 investigation WRITER,3 source planning PRIMARY,
4 implementation/regressions WRITER). Successful corrected series15/20PASS,5unrun(commands
16–20/batch4);0failed/incomplete command in run31/run33/run35 series. Task5 stays unchecked.
Read full current U22/source2+A2 and exact runner, re-inspected command11–15load/termination
boundaries and verified previously fully inspected entrypoint/helper identities unchanged.
Executed ONLY `python3 -B artifacts/u22-comparison/source/batch.py writer 3`,timeout0,exit0.
Exclusive `artifacts/u22-comparison/writer/run-35/results.json` contains exact argv/exits/full-log
SHA256s/source identities, with complete logs/per-command JSON:11 `lua5.1 tests/collection_continuity.lua`,
12 `lua5.1 tests/refresh_continuity.lua`,13 `lua5.1 tests/profession_completion.lua`,
14 `lua5.1 tests/gathering_activation.lua`,15 `lua5.1 tests/profession_expansion.lua`;all exit0.
New WRITER results:collection31groups/859,923assertions;refresh61/1,339,768;completion15/31,278;
gathering12/13,223;expansion16/221,046;all0failed. Full stress/assertions/runtime unchanged.

Original/A1/A2manifest/run28corrected candidate exact, new batch1run31/batch2run33 ordered
argv/exits/full-log hashes/same-source PASS verified, not old-candidate substitutes. Original
run29failed and PRIMARY triage logs unchanged. A2audit preflight/final PASS1128protected/
seven-region inverse/exact marker/research/HEAD/index; final output/checkpoint run36. Batch
runner checked unchanged source before/after. Only new run35/run36 evidence and U22execution
fields written;no source/test/doc6/runtimeflag/coverage/oldartifact edit,extra retry,batch4,
debugger/children/native/private/install/dependency/Git mutation/denial retry. No active job.

**OPEN cross-baseline SIGSEGV/rootUNKNOWN risk remains**: run29FAILED/INCOMPLETE and separately
PRIMARY-attributed triage1(0,0,-11),triage2three full unbuffered passes,triage3acceptedDashboard
(0,-11) are preserved,not relabelled by PASS or diagnosed as Lua/addon/client defect. Carry
caveat into delivery6/SAME FULL re-review/PRIMARY acceptance. Review acceptance None—not review;
review1CHANGES REQUIRED remains; no independent/native/API/performance acceptance inferred.
Exact next: PRIMARY report4/7tasks and15/20successful checks with OPEN caveat; dispatch ONLY
batch4 to SAME writer, then return before doc6. No current batch4 execution authority.

WRITER corrected checkpoint5 BATCH4 ONLY2026-11-28: PARTIAL normal checkpoint pause;
5/7complete (1 planning/scope PRIMARY,2 investigation WRITER,3 source planning PRIMARY,
4 implementation/regressions WRITER,5 testing/full regression/stress WRITER). Successful
corrected series20/20PASS/0failed/incomplete/unrun IN THIS SERIES; historical crashes unchanged.
Read full current U22/source2+A2 and runner, re-inspected structural/diagnostic entrypoints,
confirmed full previously inspected correctness/stress/supplement/diagnostic dependencies
unchanged. Executed ONLY `python3 -B artifacts/u22-comparison/source/batch.py writer 4`,timeout0,
exit0. Exclusive `artifacts/u22-comparison/writer/run-37/results.json` holds exact argv/exits/
full-log hashes/source identities plus per-command JSON/logs:16 `lua5.1 tests/dashboard.lua`,
17 `lua5.1 tests/run.lua`,18 `python3 tools/check_dashboard.py`,
19 `python3 tools/check_diagnostics.py`,20 `git diff --check`;all exit0. Dashboard512PASS/0failed,
K6supplement744checks/K7supplement565checks0failed;diagnostics23/23PASS;both structuralPASS
(dashboard161Markdown/861links/eight diagnostic hashes);whitespace exit0/emptylog. Full rich
growth46/100/200×two professions yields92/200/400rows, archive/Details/reload coverage retained.
No reduced assertions/stress/runtime flags or command substitution.

Preflight exact original/A1/A2manifests/run28candidate, current run31/33/35ordered15PASS/log
hashes, oldrun29/PRIMARY triage evidence intact. New run38/aggregate.py exit0 verifies ALL20
ordered argv/exit0/full-log hashes/per-command JSON/current candidate across ONLY run31/33/35/37,
not oldcandidate packets or failedrun29; full20.json records exact commands/packet hashes/
suite summaries/growthcounts/historical failure+triage identities/OPEN risk. Checkbox5 marked
only after aggregatePASS. A2audit preflight/final PASS1128protected/seven-region inverse/exact
markers/research/HEAD/index; final output run38/audit.log. Source/tests unchanged from run28;
only new run37/run38 evidence/U22checkbox5/Run state/Report back written. No doc6/source/test/
runtime/oldartifact edit,extra retry,debugger,children,native,private,install,dependency,
Git mutation/release/denial retry. No active writer/check job at return.

**OPEN validation-risk caveat remains despite20PASS:** run29 FAILED/INCOMPLETE(3PASS/command4
SIGSEGV-11/16unrun) and PRIMARY triage1(0,0,-11),triage2three full unbuffered passes,
triage3accepted-u21.1Dashboard full control(0,-11) preserved/separately attributed. Crash is
not unique to A2; rootUNKNOWN, not proved addon/client/Lua-runtime defect. Carry into doc6/
SAME FULL re-review/PRIMARY acceptance; no general reliability/native/API/performance acceptance
inferred. Review acceptance None—not review; review1 CHANGES REQUIRED remains until SAME FULL
re-review. Exact next: PRIMARY report5/7tasks and20/20successful checks with OPEN caveat,
separately dispatch ONLY documentation6 to SAME writer; return before independent review or
PRIMARY runtime work. Documentation6/re-review/PRIMARY acceptance remain pending.

WRITER corrected checkpoint6 documentation/freeze ONLY2026-11-28: PARTIAL normal checkpoint
pause;6/7tasks complete (1 planning/scope PRIMARY,2 investigation WRITER,3 source planning
PRIMARY,4 implementation/regressions WRITER,5 testing/full regression/stress WRITER,
6 documentation/freeze WRITER). Updated owned `docs/dashboard/startup-u22-delivery.md` for
source2+A2 captured pure Revision reader/live revision/bounded raw max16-key live+context
options checks after every late callback; no global Storage/clock/native policy change.
Records genuine pre-F1run26 201PASS/44RED/25,080,616assertions, correctedrun27 245/245GREEN/
28,348,114assertions, all173old bodies retained, explicit72newgroups and original baseline/
A1results separately historical. Current20/20PASS/0failed/incomplete/unrun applies ONLY to
successful corrected run31/33/35/37series, not run29/PRIMARY triage or independent validation.

Reread full current U22/PLAN/AGENTS/source2+A2, relevant prior freeze/correction/aggregation,
auditors and both structural scripts. Exclusive new run39/freeze.py preflight verified original
source/A1/A2manifests/run28candidate/new correction log+snapshot hashes/oldrun24freeze+report,
all4current packets/exact20orderedargv/exit0/full-log hashes/per-command JSON/source identities,
original failedrun29 and PRIMARY triage1/2/3 logs/loader/accepted source identities. Captured
all prior source/review1/writer run1–38 file hashes BEFORE report/state edits, then verified
unchanged at final freeze. No HEAD-only comparison/rebaseline or oldartifact edits.

Required documentation checks4/4PASS (WRITER; separate from priorfull20):
`python3 -B artifacts/u22-comparison/source/audit-a2.py` exit0;1128protected/seven-region inverse/
exact two-marker adaptation/research/HEAD/index/staged diff unchanged;
`python3 tools/check_dashboard.py` exit0;162Markdown/861links/eight diagnostic hashes unchanged;
`python3 tools/check_diagnostics.py` exit0;`git diff --check` exit0/emptylog. Exact argv/exits/
full-log hashes run39/checks.json; preflight/final preservation and post-state whitespace logs
also retained. No Lua/full20rerun. Direct whitespace verification includes untracked target/
new artifact text. Source/test hashes exact run28. Final run39/results.json freezes full
actual-source-preimage-relative Dashboard/refresh/task diffs, new runner/report additions from
absent original baseline, PRIMARY A1/A2 contract/task deltas, separate pre-F1 candidate/test/
delivery and this checkpoint's task execution-only deltas, source/test/report/research/contract/
TASKS snapshots, complete old/new evidence and exact current20command index/full-log hashes.

**OPEN process-crash validation risk retained explicitly in delivery/re-review/acceptance:**
run29FAILED/INCOMPLETE(3PASS/command4SIGSEGV-11/16unrun,emptylog), PRIMARY triage1(0,0,-11),
triage2(three full stdout-unbuffered passes),triage3accepted-u21.1Dashboard-only fullcontrol
(0,-11) all immutable/separately attributed. Same process signal with accepted U21 Dashboard
means not unique to A2, but does NOT identify Lua-runtime/client/addon root cause or erase
failures. RootUNKNOWN, no broad reliability/native/API/performance acceptance inferred.
Single authorized unchanged revalidation consumed; no further retry/install/debugger authorized.

Only owned live delivery/newrun39/U22checkbox6/Run state/Report back changed. No source/tests/
researchreports/oldartifacts/PLAN/README/AGENTS/config/media/children/native/private/dependency/
install/Git mutation/release/denial retry. No documentation blocker or active writer/check job
at return. Review acceptance None—not review; review1 CHANGES REQUIRED/F1 remains until SAME
FULL re-review. Task7 and PRIMARY full20/local acceptance pending; historical independent
executable denial stays NOT RUN. Exact next: PRIMARY report6/7tasks,prior20/20/docchecks4/4
with OPEN caveat; dispatch SAME verifier for FULL STATIC re-review of ENTIRE run39scope, not
F1-only. Persist findings/gate; PRIMARY full20/local acceptance only after reviewPASS. Writer
returns at checkpoint6; no reviewer/PRIMARY/native work started and no release authority.

PRIMARY ACCEPTANCE2026-11-28: independent SAME-verifier FULL STATIC re-review PASS/F1closed
persisted in `review2/findings.md` BEFORE PRIMARY runtime validation. Separate PRIMARY four
five-command batches all20exit0 on unchanged reviewed bytes; exact ordered full inventory,
allloghashes/sourceidentities and frozen335review identities minus explicitTASKS state verified.
No old correctness/stress case removed, limits/runtime flags unchanged; all8startup baseline
REDs and44pre-F1REDs are WRITER-attributed frozen evidence, not reexecuted/re-attributed here.
Source actual-tree inverse/seven approved regions, two old marker literals,1128protected
paths/research/evidence and HEAD/rawindex/stageddiff PASS. Actual client-trigger/startup result,
nativeAPI/smoothness/estimate accuracy and process reliability remain unverified.

Local acceptance EXPLICITLY retains OPEN cross-baseline display-cache process-crash risk:
run29command4exit-11; PRIMARY triage1exactcurrent0,0,-11,triage2unbuffered3PASS,triage3ONLYaccepted
Dashboard0,-11. Accepted control shows notuniqueA2, not a root-cause diagnosis/exoneration.
No historical failure relabelledPASS; current writer20PASS and PRIMARY20PASS are separately
attributed successful complete series, not proof the intermittent risk vanished. Further
debugger/runtime investigation needs scoped authorization; no package install performed.
No installation/copy/Git/release/native request. Pre-acceptance task retained at
`artifacts/u22-comparison/source/primary/TASKS-before-acceptance.preimage`; final acceptance/
explicit status-amendment proof at `artifacts/u22-comparison/acceptance.json`. No executable queue.

USER-NATIVE FOLLOW-UP2026-11-28: user says **“Confirmed that after a regular startup it
initially displays without the player dot and the concentration estimation but it will
update to include those missing items without a manual refresh.”** Focused U22 automatic
startup dot/estimate recovery ACCEPTED. Preserve initially absent → automatic update as the
observed sequence, not immediate first-paint readiness or a measured delay. No tooltips,
precise API trigger/path, latency/FPS/overall scrolling smoothness, estimate accuracy or
standalone Lua-process reliability was reported. Those outcomes remain separately gated;
no repeated startup procedure/capture/marker, source/test fix or broader native test requested.
PRIMARY records this confirmation in PLAN/current status/acceptance gaps/priority only;
immutable local acceptance/review/log packets and addon bytes are not rewritten or rerun.

### U21 — Allocation-free ready setter lookup

#### Goal

Avoid temporary setter-argument lookup tuples on qualified ready legacy/fallback paints,
preserving all accepted physical, ownership, guard, ledger, data and native behavior.

#### Why

User **“Yes”** approves U20's allocation-only proposal. See
[settled contract](docs/dashboard/performance-u21-contract.md),
[research](docs/dashboard/performance-u20-investigation.md#ranked-leads-and-smallest-proposed-next-source-scope)
and [qualified acceptance](artifacts/u20-comparison/acceptance.json). Work avoidance only;
repeated-scroll client smoothness and startup fallback remain unresolved.

#### Run state

**COMPLETE — u21.1 LOCALLY ACCEPTED by PRIMARY2026-11-27.** WRITER pieces1–3;
independent FULL STATIC PASS/no findings; separate PRIMARY full19 all19 exit0 and
953protected paths/source inverse/exact marker adaptation/HEAD/index preservation PASS.
No source/test changes after review. No design fork/blocker or active job.
Review persisted at `artifacts/u21-comparison/review1/findings.md` before advancing.
Source restricted to approved three regions and
exact two-marker test adaptation, loaded marker u21.1. run-5 focused baseline exit1:
15groups pass/10genuine REDs (eight counts/two identity),5,748,352assertions; GREEN exit0:
25groups/5,603,806assertions. One3/warm10 constructor counts1814/18128→169/1668; actual
literal tables independently observed; physical568/5673 and Check19/190 unchanged.
All controls retain exact baseline counts/zero helper calls. Initial fixture errors and
first candidate false-sentinel bug/failing logs remain immutable in run-1–4; corrected
without weakening assertions. run-6 explicit full19 serial runner exit0, all19commands
exit0 including every old correctness/stress suite, both structural checks/whitespace.
Final post-report checks,953protected paths/three-region inverse/exact marker adaptation/
HEAD/index and candidate hashes/full baseline-relative diff/evidence index: writer/run-7.
Dashboard SHA256 `9878c2485df6af1b044a7e752074d216fab290f5bd9f3877819e752cabac838d`.
New runner SHA256 `765d09014a6caae659c2690bca9ed7374ff2429c0feb2c61d12c71f04ab48259`.
Exact next action: none executable; await user direction on remaining dashboard performance.
No new native check/dump/screenshot or startup/source fix requested. Independent executable
verification remains NOT RUN; separate PRIMARY execution is not independent runtime review.
PRIMARY actual dirty/new baseline frozen at
`artifacts/u21-comparison/manifest.json`, SHA256
`8bd7aa9e6e956ba0256a4d3d29d532577f4c931d9d8dfcf17f2e17460f9d4650`.
956 nonsecret identities including prior ignored artifacts;953 protected paths/all9accepted
U19 baseline targets/HEAD/index exact at preflight. Dashboard/refresh/TASKS preimages and
two-marker-only expected test adaptation frozen; explicit full19 inventory. PRIMARY prepare/
audit exit0. One serial writer only; no pending design fork or active native request.

#### Design — serial pieces

- [x] **1. Rejecting fixture.** Inspect helpers/scripts, create new allocation runner with
  baseline mode. Run genuine count/identity REDs against frozen accepted U19 preimage;
  preserve nonzero exit/full logs and explain failures. Do not alter existing assertions.
- [x] **2. Narrow implementation.** Depends1. Execute exact source boundary/tuple semantics
  in linked contract; marker u21.1 and exact two marker-only test adaptations. New runner
  GREEN with all semantic/ownership/surface/native controls; stop on design forks.
- [x] **3. Full regression/freeze.** Depends2. Inspect and run complete full19 serial inventory,
  no truncation/reduced stress. Audit source inverse/protected tree, record hashes/logs/
  counts in new delivery/results and U21 run state. Writer COMPLETE is not acceptance.

#### Files

One implementer owns existing `CraftArmy/Dashboard.lua` ONLY contract's three regions and
`tests/refresh_continuity.lua` ONLY two exact u19.1→u21.1 loaded-marker literals (lines929/991
in baseline); NEW `tests/setter_allocation.lua`, `docs/dashboard/performance-u21-delivery.md`;
NEW files inside `artifacts/u21-comparison/writer/run-N/` for positive decimal N, no overwrites
of completed logs/evidence. Only U21 checkboxes/Run state/Report back in TASKS are writer-owned.
PRIMARY owns contract/baseline/scripts/manifests/review/acceptance. Every other path protected,
including all old tests/SelfTests/tooling, PLAN, every README/AGENTS, TOC/config/media and prior
evidence. No children/concurrent agents. No mutation of assigned files/contract by primary
while writer active. Old command scripts may be read, not modified or repurposed to bypass scope.

#### Tests

After inspection, already-installed Lua5.1 only; from project root:

```sh
lua5.1 tests/setter_allocation.lua --baseline
lua5.1 tests/setter_allocation.lua
python3 -B artifacts/u21-comparison/audit.py
python3 -B artifacts/u21-comparison/run.py writer
```

`run.py writer` executes exactly the full19 inventory frozen at `commands.json`: NEW runner
then all18 `artifacts/u19-comparison/commands.json` commands, serial full output with exclusive
logs. Direct individual commands from that inventory may also run after inspection. This
explicit runner, not A05's fixed batch, includes the new and U19 suites. Finite local commands
may use shell `timeout:0` or background completion without polling. Script/helper inspection,
read-only Git/hash/JSON aggregation and scoped artifact logging permitted. No independent
executable denial retry or old native suite expansion. Unavailable/denied/failing/incomplete
checks are reported as such; preserve originals before numbered corrections.

#### Out of scope

No shared/native/non-ready setter optimization, map recycling, frame-pool/geometry cache,
guard relaxation, startup fallback recovery/native re-enable, data changes, native checks/
screenshots/dumps, dependency installs, private data or Git/install/release/deployment actions.
Do not fix U20 L1 evidence. Platform review N/A: local Lua allocation/test change, no hosting,
CI/CD, IAM/security or release-behavior change. Root README/AGENTS remain protected.

#### Report back

WRITER COMPLETE2026-11-27: all three pieces; focused final RED/GREEN/audit in
`artifacts/u21-comparison/writer/run-5/results.json`; full19 exact argv/exits/full-log hashes
in `writer/run-6/results.json`; final candidate hashes/full baseline-relative diff/log/order/
source inverse/marker adaptation/preservation proof and complete evidence index in
`artifacts/u21-comparison/writer/run-7/results.json`. Paths beginning writer/ here are within
the U21 packet. Full19 explicitly executed with timeout0, all19exit0; new25groups/
5,603,806assertions, U19 37groups/21,656,897assertions; all512dashboard/all19U07/K6/K7/
23diagnostic cases, every earlier suite/full stress and both structural/whitespace PASS.
Prior run-1–4 failures/source/runner snapshots remain immutable, not relabelled PASS.
Complete methods/counts/semantic coverage/uncertainties:
`docs/dashboard/performance-u21-delivery.md`. Source/new-runner bytes match pre-full19
run-5 snapshots; refresh exactly PRIMARY expected.953protected paths/seven other accepted
U19 targets/HEAD/rawindex/staged diff exact; only approved Dashboard regions/two literals
change among old files. No old assertions/ceilings/stresses modified or discarded.
One denied read of auto-retained shell output outside repository (`external_directory`)
was not retried; historical independent executable denial remains NOT RUN. No measured
bytes/time/FPS/latency/GC/leak/client-speed/native-API conclusion. Startup/U20 L1 untouched;
no native asks/dependency/install/Git/release actions. Review acceptance None—not a review.
Remaining gate, exact resume: PRIMARY frozen-candidate dispatch →
independent FULL STATIC review → persist findings/gates → separate PRIMARY full19 execution/
local acceptance. Historical independent executable denial remains NOT RUN. Neither tests
nor local acceptance establish client speedup or authorize installation/Git/release.

INDEPENDENT REVIEW2026-11-27: `ses_de58f51beffeoWmfQXGRkeYsv6` COMPLETE/FULL STATIC PASS,
no findings/blockers, exact83-identity freeze `review1/manifest.json`. Full read-only return
persisted in `review1/findings.md` before primary validation. Reviewer inspected complete diff,
new tests/helper prefixes/relevant production, preserved failures/final RED/GREEN/all19 logs;
no executable/hash/Git checks, writes/denial retries/native asks. Protection/fingerprints
remain separately PRIMARY-attributed. Full source semantics/isolated native/guard/ledger/
alias/reentry/bounds/constructor rejecting coverage PASS at STATIC scope. Platform N/A local
Lua/tests, no infrastructure/security/release behavior. Next PRIMARY unchanged-byte full19
execution/local acceptance; startup/U20 L1/native smoothness remain separate and unresolved.

PRIMARY ACCEPTANCE2026-11-27: inspected new runner/source/diff, old runtime entrypoint
loaders/workloads/termination and structural tools; rechecked frozen non-TASKS identities;
`python3 -B artifacts/u21-comparison/run.py primary` with timeout0 completed all19 serial
commands exit0. Full logs/argv/exits/hashes in `artifacts/u21-comparison/primary/run-1/results.json`;
separate aggregation/preservation in `primary/validated-freeze.json` and post-full19 audit log.
New25groups/5,603,806assertions and unchanged U19 37groups/21,656,897assertions PASS; all old
correctness/stress/structural/whitespace checks retained. PRIMARY independently saw169/1668
constructors at one3/warm10 for both48/96legacy/fallback, same568/5673widget and19/190Check
counts; native/excluded controls unchanged. WRITER's final baseline10genuineREDs verified
from frozen logs, not reexecuted/re-attributed to PRIMARY. All82non-TASKS reviewed identities
exact;953protected paths/inverse/marker/HEAD/index PASS. Accepted unchanged reviewed source
locally, not FPS/bytes/time/GC/leak/native-API/client-speed or repeated-scroll smoothness.
Historical independent executable denial remains NOT RUN. No install/copy/dependency/Git/
release/deploy/native requests. Current status/priority1 plus U21 execution-state bookkeeping
are explicit PRIMARY post-freeze changes; pre-acceptance task preserved in
`artifacts/u21-comparison/primary/TASKS-before-acceptance.preimage`. Final local acceptance
and status-amendment proof: `artifacts/u21-comparison/acceptance.json`. No executable queue.

### U20 — Repeated-scroll repaint and allocation investigation

#### Goal

Attribute remaining repeated-scroll work on accepted u19.1 and produce the smallest justified
next source proposal, without claiming mock costs identify the actual client bottleneck.

#### Why

User says **“let's continue then”2026-11-27** after focused feedback: normal-use scrolling
renders quickly, repeated scrolling remains laggy. U19 reduced certification/burst paints,
but its legacy/fallback warm10 fixture still issues5585 widget calls across10 paints.
[U19 evidence](docs/dashboard/performance-u19-delivery.md#operation-counts-and-preserved-surfaces).
This task is investigation only; no unapproved UI/cache architecture is assigned to a writer.

#### Run state

**COMPLETE — research accepted by PRIMARY2026-11-27 WITH nonblocking LOW L1 caveat.**
Revision1+A1; independent FULL STATIC PASS plus separate PRIMARY602record/identity review.
No source scope change. All three
research pieces complete; no active process. Full return: review1/findings.md in U20 packet.
L1:20supplementary native-bounds trials lack an independent expected-destination assertion;
do not accept the report's universal exact-destination claim for those20. Main count/profile
movement evidence remains separate and sufficient for the work-avoidance proposal.
Original interrupted evidence remains immutable; no source/test changes.
PRIMARY baseline/preflight complete:
`artifacts/u20-comparison/manifest.json`, SHA256
`302e7173bdf2298200bb49d5f35019485e470380d23a38a2a5ded21c2795b874`.
219 nonsecret paths captured; preservation PASS218 protected paths/all9accepted U19
targets/HEAD/index; immutable TASKS preimage retained. Initial helper attempt failed on
Path-versus-bytes hashing before manifest creation, preserved in prepare-failure-1.json;
artifact-only correction verified rather than overwrote the preimage. No source changed.
WRITER read the complete contract/helper slices and separately ran
`python3 -B artifacts/u20-comparison/audit.py` exit0 (PASS218/all9/HEAD/index), then
`sha256sum artifacts/u20-comparison/manifest.json CraftArmy/Dashboard.lua` exit0; both
match the supplied identities. NEW trace command hit the shell120000ms timeout after35of42
complete streamed records; original script/unfinished JSON/log preserved, no active job.
Post-stop audit exit0 PASS218/all9/HEAD/index. A1 resume preflight audit exit0;
original interrupted evidence exact. NEW
`lua5.1 artifacts/u20-comparison/writer/run-1/trace.lua` with timeout0 exit0: full42cases,
per-step overlap/rebinding/method categories, all cell/tree normal+Shift strict surface/hover
and saved-root proofs. Root profile exit0:210bareCPU/210bounded stopped-GC heap/60retention
trials (five/case). NEW run-2 profile exit0:60matched no-movement controls/20native100move
pool-bound trials. All three finite Lua commands used timeout0; logs/arrays complete and agree.
Final report ranks opportunities and proposes allocation-only ready legacy/fallback tuple-hit
work, not an implemented architecture or exclusive-CPU/client bottleneck claim. Full final
commands/results/frozen identities: `artifacts/u20-comparison/writer/run-3/results.json`.
Root partial `writer/results.json` remains immutable. PRIMARY separately parsed all602
complete records, verified three exact array/log equalities, phase/case/trial membership,
count categories/heavy-work exclusions/tuple-map arithmetic, finite CPU and bounded heap;
all frozen non-TASKS identities and218protected paths/all9U19/HEAD/index remained exact.
`artifacts/u20-comparison/primary-validation.json` and audit log preserve separate attribution.
No Lua/measurements/suites rerun. L1's20supplementary bounds records are NOT accepted as
independent destination proof; original report claim is explicitly qualified, not rewritten.
Exact next action: user scope approval and PRIMARY technical settlement of allocation-only
compare-before-tuple follow-up; no new source writer, startup fix or native check authorized.
U19 stays locally accepted; repeated-scroll smoothness unaccepted. No source changes.

#### Design — serial pieces

- [x] **1. Current-source trace/counts.** Inspect source/fixture helpers before execution;
  verify fresh actual-tree manifest and accepted Dashboard identity. Trace repeated ready
  native, genuine legacy and repaired-disabled fallback paths. Count actual widget methods,
  layout/geometry/getters versus content setters, root/options guards, setter tuple/ledger
  activity, estimates/model work and row rebinding. Track overlapping/destination row reuse
  to quantify potential work avoidance without implementing a frame-pool design. No actual
  native/legacy user path or repetition pattern is inferred from feedback.
- [x] **2. Bare CPU/heap experiments.** Depends1. Rich48/96 rows, identical observations/
  clock/action sequences; ready native/genuine legacy/repaired fallback qualify independently.
  Cover one3row move, warm10 reversals,100 reversals,100 traversing/backtracking moves,
  five-notches-before-frame burst, idle300 and movement coincident with a due timer. Full
  fixture/build/cache fill remains outside movement measurements. >=5 bare trials/case;
  count/attribution runs separate, no hook/wrapper timings mixed with bare CPU. Stream logs
  and keep completed fixture graphs/results out of later timed trials; alternate size/path
  order to reduce order bias. Separate normal-GC CPU, bounded10move GC-stopped heap growth
  and post-full-GC retained heap/ledger bounds across100moves. No GC optimization in addon.
  Record variance and first/last block behavior without inventing native FPS or a leak.
  Baseline must retain real widget semantics; no production-body changes or guard-off
  controls. Remove only fixture transcript/counter overhead with exact explained transforms.
  Supported state/surface/saved-root checks occur outside measured intervals; unexplained
  drift/path rejection invalidates that case, not a zero/N/A result to hide.
- [x] **3. Report/proposal/freeze.** Depends1/2. Rank physical setter/geometry, tuple/ledger
  allocation, paint math and owner-guard opportunities by actual counts/separate local evidence.
  Separate body call counts from exclusive CPU attribution, fixed setup from cumulative
  retention, and reusable overlap from native cost assumptions. Recommend a minimal next
  production scope with semantic/test/memory tradeoffs still requiring primary settlement;
  no implementation by investigator. Preserve failures/inconclusive results; freeze scripts,
  full raw results/source identity and update execution state for independent static review.

#### Files

One implementer owns NEW `docs/dashboard/performance-u20-investigation.md`; NEW artifacts
under `artifacts/u20-comparison/writer/` exactly `trace.lua`, `trace.json`, `trace.log`,
`profile.lua`, `profile.json`, `profile.log`, `results.json`; correction runs use NEW `run-N/`
with the same names, no overwrites. ONLY U20 checkboxes/Run state/Report back in TASKS are
writer-owned. PRIMARY owns manifest/preimage/prepare.py/audit.py and review/acceptance.
Every other path is protected, including all production/tests/tools, every README/AGENTS/
PLAN/config/TOC/media and all prior evidence. No children or concurrent agents.

#### Tests

After inspecting newly written scripts/all helper slices, exact authorized commands from
project root, already-installed Lua5.1 only:

```sh
lua5.1 artifacts/u20-comparison/writer/trace.lua
lua5.1 artifacts/u20-comparison/writer/profile.lua
lua5.1 artifacts/u20-comparison/writer/run-1/trace.lua
python3 -B artifacts/u20-comparison/audit-amendment1.py
git diff --check -- TASKS.md docs/dashboard/performance-u20-investigation.md
```

**PRIMARY Amendment1 (2026-11-27, execution clarification only):** NEW numbered correction
directories already permitted under Files may run the same inspected `trace.lua` or
`profile.lua` using `lua5.1 artifacts/u20-comparison/writer/run-N/trace.lua` or
`lua5.1 artifacts/u20-comparison/writer/run-N/profile.lua`, where N is a positive decimal
integer and that run's outputs do not exist yet. This explicitly includes run-1 above;
it does not authorize other scripts, arbitrary arguments or directory escape. Preserve
original scripts/unfinished JSON/logs. Finite local42case/count/profile batches may use shell
`timeout:0` (or background completion notification without polling), not120000ms cutoff.
No coverage/trial/native suite limit or production behavior is reduced/raised. This resolves
a tool scheduling interruption, not a permission denial or a measured latency failure.
Original manifest/audit/preimages stay immutable. Amendment1's separate manifest/checker
verifies the original protected identities plus this exact amended task contract; do not
use the original execution-only audit to conceal the explicit contract change.

Read-only source/Git inspection, JSON/hash aggregation and artifact logging permitted.
No existing testcase body/list/full suite/validation runner is executed just to seed data;
new scripts may compile inspected helper-only slices. No external processes/network/private
SavedVariables from Lua. Preserve exact failures before in-scope artifact correction;
denied operations never retried via another form/agent. No timing/coverage cap or surface
normalization to manufacture PASS; stop if authorized files/commands are insufficient.

#### Out of scope

No production/test changes, third cache/frame-pool implementation, relaxed guards/features,
startup API diagnosis-as-fact/native re-enable, destructive/data semantics changes, installs,
Git mutations, private user data or native checks/captures. Do not repeat accepted normal-use/
profession/visual/refresh checks. Historical independent executable denial remains NOT RUN.
Platform review N/A: isolated local research/report, no infrastructure/security/release change.

#### Report back

WRITER PARTIAL2026-11-27: inspected full contract/source/helper slices, preflight audit/hash
identity PASS. `lua5.1 artifacts/u20-comparison/writer/trace.lua` interrupted at shell120000ms;
35complete count/path/surface/tree-hover/saved-root records, NOT complete42case dataset.
`trace.log` retained; `trace.json` deliberately remains an unfinished array. No addon failure
or bare CPU conclusion inferred from instrumented command duration. Correction needs explicit
run-N command authorization rather than overwriting evidence or guessing exact-command scope.
Full partial methods/leads/limits/resume: `docs/dashboard/performance-u20-investigation.md`;
exact commands/outcomes/frozen hashes: `artifacts/u20-comparison/writer/results.json`.
No profile.lua/CPU/heap experiment; no final ranked proposal. No source/test/helper changes,
denial retry, native ask or architectural implementation. Review acceptance None—not a review.
PRIMARY persisted Amendment1 before resuming: command-family/timeout clarification only;
all original outputs and baseline retained, pre-amendment task backed up. Resume same writer,
complete42 counts/per-step trace then every specified profile/heap case. No new user testing.
WRITER A1 COMPLETION2026-11-27: all42count cases complete in NEW run-1/trace.json/log,
not the interrupted root array. Separate root profile:210normal-GC bareCPU samples,
210bounded stopped-GC heap samples,60post-full-GC100move retention trials; all five/case.
Separate NEW run-2 profile:60matched no-movement controls and20native100move pool bounds.
All three inspected Lua commands exit0 with timeout0; no polling/concurrent agent/process.
Every case qualifies native/genuine legacy/repaired-disabled fallback and passes exact
destination/full same-clock strict surface/all cell+tree normal/Shift hovers/tree binding/
saved-root/fresh/prepared identity edges. Raw JSON arrays equal streamed logs; no case hidden.
Legacy/fallback one3:568physical methods,1814tuple constructors,934widget/seen map pairs,
248geometry/77getters;9/12overlap but all12widgets rebound.100reversals:56700methods versus
native4000 with actual overlap reuse. Bare timings/heap support local allocation/work leads,
not real-client exclusive CPU/FPS/path/GC diagnosis.64KiB retained step also occurs in
no-movement controls; ledger934widgets/1584–1585entries remains bounded. No leak proof.
Full current methods/raw pointers/variance/controls/proposal/limits are in the report;
`writer/run-3/results.json` freezes exact commands/exits/hash identities/source preservation.
Proposed narrow next scope: compare setter hit before allocating tuple; keep fresh ledger,
physical work, guards/epochs, native path and strict semantics. Technical tuple-sharing/
failure/alias/reentry/test decisions remain PRIMARY-owned before a new executable task.
All original partial evidence exact; final A1 preservation and scoped whitespace checks PASS.
Review acceptance None—not a review. No architecture/source/Git/install/native authority.
After resumed completion: freeze → independent read-only STATIC review (no Lua/Python/suite
execution) → PRIMARY data/identity review/acceptance. No smoothness/leak/root-cause claim.

INDEPENDENT REVIEW2026-11-27: verifier `ses_de5f3b849ffepOJT11GOFnvjnC` FULL STATIC PASS,
no blocking findings; complete return at U20 review1/findings.md. NonblockingLOW L1:20native
bounds/control moving trials omit an independent expected-offset assertion; their strict
surface oracle at current offset is insufficient for the report's universal destination
claim. Main count/profile movement sequences remain independent support for the proposal.
Reviewer read/grep only, no independent runtime or aggregate/hash recomputation; limits
persisted before primary advancement. Future harness correction needs explicit scope;
do not overwrite frozen evidence or silently relabel those20trials as destination proof.

PRIMARY ACCEPTANCE2026-11-27: all602complete arrays/logs parsed and matched, exact phase
counts42/210/210/60/60/20 and five trials/profile group verified; raw medians/count sums/
zero-heavy-work/tuple+map arithmetic and heap interval bounds checked. Frozen script/report/
result identities and original interrupted records remain exact; preservation PASS218paths/
all9accepted U19/HEAD/index. No new measurement, source edit or test/native execution. Accepted
research with L1 caveat only, not a GC/leak/client-bottleneck/FPS/latency/smoothness conclusion.
Proposed compare-before-tuple-allocation targets1645candidate constructions/legacy paint,
not guaranteed bytes/time savings;169remainingconstructor opportunities are source arithmetic.
Keep fresh per-paint maps, exact aliases/method/arity/failure ownership and every guard/epoch/
final boundary/physical/native effect; settle sharing/primitive/reentry semantics and full
rejecting regression coverage before source implementation. No future source authority.
Task current-status/priority updates after freeze are explicit PRIMARY bookkeeping; original
pre-acceptance TASKS is preserved under `artifacts/u20-comparison/TASKS-before-acceptance.preimage`.

### U19 — Coalesced legacy wheel and transaction-bounded ready painting

#### Goal

Combine legacy/fallback wheel input per frame and remove repeated per-widget source/options
certification from qualified ready scrolling; preserve surfaces and strict data/action checks.

#### Why

User **Yes 2026-11-23** approves the recommended source scope after U18. Complete settled
revision1: [U19 contract](docs/dashboard/performance-u19-contract.md). PRIMARY adopts the
read-only architect proposal (`ses_dfa7a1d97ffeBziPJUwT7Xwz9v`) with exact scheduling/test
adaptation map, eligibility/epoch/strict-path gates and operation targets in that contract.
No startup-fallback fix/native re-enable is included; no unresolved fork is assigned to writer.

#### Run state

**LOCALLY ACCEPTED by PRIMARY 2026-11-27.** Implementation and FULL independent STATIC
re-review PASS2026-11-26; M1 closed. PRIMARY then separately ran all18 commands serially
on unchanged reviewed bytes: all exit0, corrected new corpus37groups/21,656,897assertions,
all old correctness/stress workloads, both structural checks and whitespace PASS.
`artifacts/u19-comparison/primary1/results.json` holds exact argv/exits/full logs/hashes;
`validated-freeze.json` verifies identities, all209 protected paths, exact six test
adaptations/native-body reversal and HEAD/index/staged diff. No active job remains.
Prior independent FULL STATIC review CHANGES REQUIRED identified missing normal/Shift
tree-hover equivalence and tree-binding checks after admitted scrolling/recycling. WRITER
added the missing assertions and rejecting fixture sensitivities; same verifier completed
FULL corrected-candidate re-review PASS and closed M1. No new blocking findings.
Full return/limits: `artifacts/u19-comparison/review2/findings.md`.
Full returned scope/finding/limits: `artifacts/u19-comparison/review1/findings.md`.
Same writer resumed after user usage-reset approval; preserved
interrupted work and PRIMARY recovery identities in
`artifacts/u19-comparison/recovery-2026-11-26.json`. All four pieces complete; no active check
job. Frozen delivery marker `0.2.0-mvp+u19.1`.

Original actual-tree baseline/preflight remains:
`artifacts/u19-comparison/manifest.json`, SHA256
`3fa31af9f180d09656d42b69ad3d735dd9374239252636fe72d766e7996cca2b`.
217 nonsecret paths, eight exclusive source/test/task preimages, six exact adaptation
expectations and full18 `commands.json` captured; preservation audit PASS209 protected paths/
HEAD/index. PRIMARY recovery audit PASS209 protected paths/HEAD/index/contract; six old-test
files were baseline-unchanged at recovery and now match all six exact approved `.expected`
files (17 drains/two build literals; every other old-test byte preserved). WRITER full18 serial
run-7: all exit0, including new33 groups/16,592,004 assertions, all original suites/512dashboard
cases/all19/K6/K7/23diagnostics, both structural checks and whitespace. Final preservation
audit PASS209 protected paths/contract/HEAD/index and exact adaptations.

Original RED exit1 (8 rejecting groups/healthy native control), focused run-1 PASS and expanded
run-2 timeout/truncated log remain intact; correction runs3–5 failed and run-6 passed. Full
methods/results/costs/limits: `docs/dashboard/performance-u19-delivery.md`; complete18 outcomes:
`artifacts/u19-comparison/writer/run-7/results.json`; final diff/hashes/attribution manifest:
`artifacts/u19-comparison/writer/run-9/results.json`. No optional CPU profile/native run performed.

M1 correction complete: WRITER run-10 corrected full new runner exit0:37 groups/21,656,897
assertions, plus both structure checks/whitespace/audit exit0. Complete all-slot tree binding/
normal+Shift hover oracle includes hidden/recycled slots, rich48/96 and secondary transitions;
eight deliberate fixture binding/content faults are rejected. All original assertions/ceilings
retained. Source/old17 full-suite outcomes remain WRITER run-7, NOT falsely rerun. Final affected
doc/preservation rechecks and complete corrected freeze: `writer/run-11/results.json` under
`artifacts/u19-comparison/`; full diff and ten target hashes alongside it.
Production Dashboard and six exact old-test files remain
FROZEN to run-9 hashes. No production fix, extra old adaptation, new scope/denial retry,
install/Git/native request. Follow-up2026-11-27 now confirms normal-use scrolling renders
quickly, while repeated scrolling remains laggy. Exact next action: scope a focused
repeated-scroll follow-up, without another marker/screenshot/dump or repetition of accepted
ordinary-use/profession/visual/refresh checks. No source/test changes followed review or
PRIMARY checks. A further source task needs separately settled scope. First-load fallback
trigger/recovery remains open; overall native smoothness and estimate accuracy remain
unaccepted/unverified respectively.

#### Design — serial pieces

- [x] **1. Baseline/RED corpus.** New legacy_ready_scroll runner rejects uncoalesced wheel
  and widget-scaled ready certification; rich genuine/fallback/native fixtures, source pin.
- [x] **2. Wheel queue.** Depends1; one private accumulating wheel/absolute drag queue,
  existing driver, native forwarding, serial ownership/reentry, synchronous direct ScrollTo.
- [x] **3. Ready paint.** Depends2; exact owned unwrapped admission, full entry/final
  source/options plus cheap effect guards, existing evidence/epoch/ledger bounds, strict
  excluded paths. No relaxed persistence/actions or guessed startup API behavior.
- [x] **4. Full validation/freeze.** Depends3; exact preapproved drains/two build literals,
  all18 commands, reversal/protected-file/cost/surface evidence; stop for review/acceptance.

#### Files

Seven existing owned files, two NEW files, precise old-test drain/literal locations and
artifact allowlist are fully enumerated in the [contract](docs/dashboard/performance-u19-contract.md#writer-ownership).
Writer may update ONLY U19 checkboxes/Run state/Report back. PRIMARY owns immutable task/
contract/comparison helpers and review/acceptance. Every other source/test/doc/README/PLAN/
AGENTS/config/tool/media/history is protected; no children or concurrent agents.

#### Tests

Full18 exact commands, new corpus/operation budgets and exception rules:
[U19 validation](docs/dashboard/performance-u19-contract.md#exact-permittedrequired-delivery-commands).
Inspect before executing; preserve full old correctness/stress coverage. No new installs,
old denial retries, full native suite or diagnostic request. Independent verification is
STATIC-only; writer and PRIMARY execute separately attributed required local checks.

#### Out of scope

Startup/native capability fix/re-enable/idle work, retained-audit relaxation, new caches,
schema/API/feature changes, README/AGENTS/PLAN/config/TOC/tool changes, captures/private data,
install/copy or Git/publication/deployment. No automatically authorized extra adaptations.
Platform review N/A: local Lua/UI/test/report only, no infrastructure/release change.

#### Report back

PRIMARY recovery 2026-11-26: partial implementation/tests exist despite stale pre-dispatch
status; preserved, not reverted. Reported tool error was usage-limit interruption, not a
completed delivery or acceptance. Same writer is the resume target; no replacement writer.

WRITER resumed: initial RED exit1 (8 expected rejecting groups/1 healthy control), focused
run-1 exit0 (9 groups) and timed-out run-2 expanded execution (120000ms, truncated log,
failures, INCOMPLETE) remain preserved. No full18 or old-test adaptation yet. Delivery report
now records partial implementation and exact next correction point; no acceptance claimed.

WRITER COMPLETION 2026-11-26: run-7 executed all18 commands serially, all exit0; complete argv,
duration, log path and SHA256 in `writer/run-7/results.json`. All old cases/assertions/ceilings
remain intact; audit certifies six exact primary adaptations,209 protected paths and unchanged
contract/HEAD/index. No unapproved adaptation, source exclusion or target increase. Root/options
work stays bounded for both48/96 and both legacy paths: single19Checks, cold5=95, warm10=190,
burst5=51 and drag100=613; respective renders1/5/10/1/1. No Active/Read/heavy copy/build/sort/
newframe/acquisition on qualified movement; clocks1/paint and <=12estimates/paint.

New corpus covers full strict surface/hover equivalence, final validation without clock,
dispatch identity restoration, callback and newer-owner return/throw/lifecycle preservation,
postcommit queues and physical epoch invalidation; complete old suites preserve all original
stress, strict audits, migration/actions/confirmation and collector continuity. Full diff and
exact target hashes frozen in `writer/run-9/full-diff.patch`, `writer/run-9/target-hashes.json`
and final `writer/run-9/results.json`; delivery report is the durable evidence index. Failed
records and first freeze retained; final refreeze corrects report-only reentry arithmetic
(60 combinations, not120); all source/test bytes unchanged from complete18 run-7.
Review acceptance None — not a review. Optional comparative CPU profile NOT RUN; wall durations
are command bookkeeping, not performance claims. Client API/fallback cause/FPS/native smoothness
unknown; independent STATIC/PRIMARY acceptance remain separate. Next: PRIMARY dispatches the
frozen full candidate for STATIC review, not further implementation or release.
INDEPENDENT FULL STATIC review 2026-11-26: verifier `ses_de822f112ffemagrMJIdv57V9T`
completed full-source/diff/new-runner/helpers/old-adaptations/report/log review. Acceptance
CHANGES REQUIRED: M1 missing tree binding/normal+Shift tree hover coverage on READY
scroll/recycled/hidden slots. No production correctness defect established. Reviewer
execution is read/grep only; all writer/local/native attribution limits retained.

PRIMARY correction scope (no design/old-test amendment): same writer may change ONLY
NEW `tests/legacy_ready_scroll.lua`, delivery report and U19 execution state/allowed new
run-N artifacts; retain every existing assertion/ceiling. Assert bound active tree identity,
no stale hidden/recycled tree interaction, and normal/Shift full tooltip equivalence to
same-clock strict Render on both genuine legacy/repaired fallback. Dashboard and all six
old-test adaptations pinned to run-9 hashes. Re-run corrected new suite, affected docs/
whitespace/preservation checks, refreeze full candidate/evidence. Original full18 source/
unchanged-old-suite results stay attributed; PRIMARY will separately run full18 after
corrected independent static re-review. No extra source change permitted for a test gap.

WRITER M1 started: new assertions inspect every visible row/eight physical tree slots,
exact `b.tree == destinationRow.trees[n]`, populated/hidden transitions and full normal/Shift
lines/provenance/owner/no-link equivalence at the same clock against strict Render. Sensitivity
injects only private fixture bindings/tooltip effects (no source/function-body rewrite) and
requires rejection even though the old pixel serializer remains equal. Original assertions/
ceilings preserved; source/old tests remain frozen. Next: corrected full new runner, both
structural checks, whitespace and audit; then corrected full-candidate freeze/re-review.

WRITER M1 COMPLETION: `writer/run-10/results.json` records exact five commands/log SHA256s,
all exit0: corrected `lua5.1 tests/legacy_ready_scroll.lua` (37groups/21,656,897assertions),
`python3 tools/check_dashboard.py`, `python3 tools/check_diagnostics.py`, `git diff --check`,
`python3 -B artifacts/u19-comparison/audit.py`. Final report/execution updates, affected rechecks,
full actual-baseline diff, ten target hashes and correction attribution are frozen in
`writer/run-11/`. Seven production/old-test hashes equal run-9; audit PASS209/exact six approved
adaptations/contract/HEAD/index. New runner changes are additive only; no earlier assertion or
ceiling removed. Original full18 run-7 source-pinned evidence remains separately attributed;
only corrected new runner and affected checks rerun. Fixture-only faults prove the new oracle
rejects visible/hidden stale bindings (even with equal old pixel serialization) and wrong
normal/Shift full content/provenance. These are injected test sensitivities, not addon defects
or client API evidence. Prior review CHANGES REQUIRED remains historical; WRITER claims no
review acceptance. Next: SAME verifier FULL STATIC re-review, then PRIMARY full18/acceptance.

INDEPENDENT FULL STATIC RE-REVIEW: same verifier PASS, M1 closed, no additional blockers;
full corrected corpus/report/evidence inspected and original full source review retained
only for seven byte-identical source/old-test files. Read/grep-only; no independent
execution or native acceptance. PRIMARY persisted return at review2/findings.md before
advancing. The writer's previous local evidence is not borrowed as PRIMARY execution.

PRIMARY ACCEPTANCE2026-11-27: inspected corrected scripts/helpers/full diff, then separately
executed complete18 serial checks; all exit0. Full results/logs are under primary1/ and
remain distinct from WRITER run-7/run-10 and read-only verifier evidence. Final identity/
log/command/order proof passed for all18; reviewed nine code/test/report target bytes stayed
exact, six approved old-test modifications reverse exactly, native implementation is exact
after reversing only two fallback wheel callbacks. Protected209 paths, README/AGENTS/PLAN/
tools/config/earlier evidence, HEAD/rawindex/staged diff unchanged. No new source change.

Accepted locally as u19.1, NOT native/API/FPS/estimate-accuracy acceptance. Local fixture
burst5 changes5renders/5893Checks to1render/51Checks; this is bounded operation evidence,
not measured client speed. First-load tooltip/estimate/dot fallback remains a separate
unfixed issue. Next ordinary-use feedback only; no installation/Git/release authority.
Final task current-status/remaining-performance-priority updates are PRIMARY bookkeeping
after source freeze; original pre-acceptance task is retained in primary1/.

USER-NATIVE FOLLOW-UP2026-11-27 (U19 follow-up context; no new marker check):
“Normal use scrolling renders quickly. Repeated scrolling is still laggy.” This confirms
only the reported normal-use responsiveness; no measured latency/FPS, broad smoothness,
memory/GC diagnosis, actual native/legacy path, repeated-scroll direction/duration or
startup recovery acceptance is inferred. Overall performance objective remains unmet.

PRIMARY correlation with existing local evidence, not a new runtime profile: U19's ready
legacy/fallback warm10 fixture still makes5585 widget calls/10 paints despite reducing
Check calls to190. Repeated row/widget painting and allocation remain a justified next
investigation lead, not a proven client bottleneck or an authorized architecture change.
No source edits/tests/new diagnostic request from recording this feedback. Original
review/validation/acceptance packets stay immutable; new work needs a settled scoped task.

Record exact commands/results/logs, source/candidate identities/full diff,
RED/GREEN, adaptation reversal, all18 coverage, cost/surface/strict-boundary/reentry proofs,
blockers and resume. Gate: frozen full candidate → independent STATIC review → PRIMARY
separate validation/acceptance. No local evidence grants native smoothness or release.

### U18 — Native fallback and remaining scrolling-cost investigation

#### Goal

Identify reproducible fallback assumptions and measure remaining native/legacy scrolling
cost on the actual current working tree before settling the next production optimization.

#### Why

User approved the proposed investigation with **“Let's do it” 2026-11-23**, following the
[screenshot/source trace and next performance proposal](docs/dashboard/native-feedback-2026-11-23.md).
This authorizes isolated research scripts/evidence and a recommendation, not an addon fix.
Keep the tooltip/Concentration-estimate/current-dot recovery issue linked to performance.

#### Run state

**COMPLETE — revision 1, investigation accepted by PRIMARY 2026-11-23.** All four pieces,
independent STATIC review and separate PRIMARY data/identity checks complete; no active
writer/reviewer/check job. Healthy immediate/delayed/layout variants
did not reproduce; injected publication throw/stale range reproduced the full signature,
then refreshed into still-disabled legacy. Profiling: 72 current-path cases, five bare CPU
trials each, separate counts/heap, six ready/retained native/fallback/genuine-legacy paths
at 48/96 rows. No production edit or architecture decision. Native trigger/FPS unknown.

Failed reproduction attempt 1 (exit 1, fixture-only invalid metadata source) remains intact
in `writer/reproduction.json`; corrected attempt exit 0 and final COMPLETE RESULT are
append-only in `writer/investigate.log`. Profile exit 0; no results overwritten. Final
preservation-only audit PASS: all 214 protected paths, original membership, primary scripts,
HEAD/index/staged diff exact; TASKS execution-only. Baseline manifest SHA256:
`fbae8fc0558b312a0c3352da65abe14fc8b7880ab3ffe76598a1b8fc837253f1`.
Full report: `docs/dashboard/performance-investigation-2026-11-23.md`; commands/results/
hashes: `artifacts/performance-2026-11-23/writer/result-manifest.json`.

Independent verifier STATIC review PASS/no blocking findings; full returned scope/limits
persisted in `artifacts/performance-2026-11-23/review-report.md`. PRIMARY confirmed all 12
frozen identities and separately checked raw 72-case/360-sample medians/offsets, 36 size-paired
count maps, 12 complete fallback/legacy surface pairs and seven reproduction variants:
`primary-validation.json`. No Lua/timing run was repeated; timing remains WRITER-attributed.

Exact next action: user approves or amends the proposed production scope, then PRIMARY
settles a new executable contract. Recommendation: coalesce legacy/fallback wheel input
and reduce repeated ready-scroll paint certification, preserving rich surfaces and strict
data/actions. Native idle/cold-binding work is secondary; do not guess the actual startup
API fault, remove fallback or silently re-enable native. No source implementation/native
acceptance or release is authorized by this research acceptance.

#### Design — serial pieces

- [x] **1. Preflight and trace.** Read this complete contract, feedback report, current
  Dashboard/Commands/Storage/ViewModel paths and fixture support before execution. Verify
  primary actual-tree manifest and preserve existing dirty/new files. Trace initial completed
  view publication, callback/readback qualification, fallback, retained gating and refresh/
  legacy repair. Identify every candidate check separately; no guessed client root cause.
- [x] **2. Isolated reproduction.** Depend on 1. Write a NEW artifact-only harness loading
  unchanged current modules and extracted inspected fixture helpers, not executing old
  testcase lists. Exercise healthy immediate/delayed/layout callbacks, first open, hide/reopen,
  current-character-like source revision/refresh, genuine capability failure and post-fallback
  recovery. Log initial/after-refresh path, retained/disabled/pending state, hover readiness,
  dot and observed/estimated surfaces. Record which variants reproduce the screenshot
  signature and which do not; injected failure is not a discovered real-client cause.
- [x] **3. Current-path profiling.** Depend on 1; healthy/forced-fallback variants from 2
  qualify path identity. Compare rich 48/96-row ready native, ready legacy after fallback,
  genuine legacy and retained movement. Cover five cold three-row moves, ten warm reversals,
  five wheel inputs coalesced into one movement, drag, unchanged-offset no-op and 300 idle
  frame callbacks. Measure >=5 bare CPU trials/case and separately attributed operation counts;
  sample Lua heap growth separately with controls outside measured intervals. Separate
  cold-fill/setup from movement; preserve consistent clocks/content/offsets and complete
  visible surfaces. If retained movement is unavailable, record NOT APPLICABLE with source/
  fixture justification, not zero cost. No FPS/native API/latency claims from mocks.
- [x] **4. Report/freeze.** Depend on 2/3. Save full methods/results/failures and hypotheses,
  unchanged-source proof and a concise recommended next scope with unresolved decisions.
  Do not choose or implement a new architecture. Update this task's execution fields and
  stop for independent static review, primary interpretation and separate implementation
  approval. A failed piece blocks dependent conclusions; preserve inconclusive outcomes.

#### Files

- Primary owns this contract, `artifacts/performance-2026-11-23/prepare.py`, `audit.py`,
  immutable `manifest.json`/baseline preimages, and review/acceptance records.
- One implementer owns NEW `artifacts/performance-2026-11-23/writer/investigate.lua`,
  `profile.lua`, `reproduction.json`, `profile.json`, `investigate.log`, `profile.log`,
  `result-manifest.json`; NEW `docs/dashboard/performance-investigation-2026-11-23.md`;
  and ONLY U18 checkbox/run-state/Report-back execution updates in TASKS. No children.
- All other files are protected, including source, tests, tools, PLAN, every README,
  AGENTS, configs/global agents/skills, original screenshot report, prior artifacts and media.
  Actual-tree baseline is the primary manifest, not HEAD. New script outputs must not
  overwrite existing results; preserve harness failures and report before resuming if
  more files/commands are needed. No secret/SavedVariables/user-directory reads.

#### Tests

Already-installed `/usr/bin/lua5.1` is available. After inspecting each NEW script and all
helper prefixes it compiles, allowed writer commands from the project root are exactly:

```sh
lua5.1 artifacts/performance-2026-11-23/writer/investigate.lua
lua5.1 artifacts/performance-2026-11-23/writer/profile.lua
python3 -B artifacts/performance-2026-11-23/audit.py
git diff --check -- TASKS.md docs/dashboard/performance-investigation-2026-11-23.md
```

Read-only source/Git inspection and artifact-only logging are permitted. Scripts may use
in-memory fixture changes for callback/readback variants and reversible instrumentation
wrappers in separate count trials; do not rewrite production function bodies, weaken guards
in a purported baseline, acquire game data or run existing suites/validation runner. No
shell/network/package/game processes from Lua. Log failures before artifact-only harness
correction; denied commands/paths are not retried via another form or agent. Independent
execution previously denied for U17b remains NOT RUN; this new writer investigation is not
a retry or independent-validation substitute. Primary/reviewer need their own attribution.

#### Out of scope

No addon fix, saved-schema/capability change, test adaptation, feature removal, native
diagnostic/request, reinstall/copy, new dependency, full suite, prior-denial retry or Git
mutation. No source changes to experiment. GC control may only bracket isolated measurement
trials, never become an addon/scrolling optimization. Keep observed/estimated/unknown safety,
strict source writes/destructive scope, current-GUID semantics and accepted visuals intact.
Platform review N/A: local research scripts/report only; no CI/IaC/security/release changes.

#### Report back

WRITER completed pieces 1–4; [full methods, candidate-check trace, results, failure and
proposal](docs/dashboard/performance-investigation-2026-11-23.md). Actual dirty/new baseline
is the primary manifest, not HEAD. No old testcase body/list or full suite executed.

Exact authorized command outcomes (full logs/results/hashes in writer result-manifest):
- `lua5.1 artifacts/performance-2026-11-23/writer/investigate.lua`: initial exit 1 from
  fixture itemExpansion.source validator rejection, preserved; corrected exit 0. Final
  reproduction dataset is the COMPLETE RESULT in investigate.log, not failed reproduction.json.
- `lua5.1 artifacts/performance-2026-11-23/writer/profile.lua`: exit 0, 72 cases/360 CPU
  samples, separate function-identity-preserving call-hook counts and GC-bracketed heap.
- `python3 -B artifacts/performance-2026-11-23/audit.py`: initial/final exit 0, PASS
  preservation only (214 protected paths; native/performance acceptance NOT CHECKED).
- `git diff --check -- TASKS.md docs/dashboard/performance-investigation-2026-11-23.md`:
  exit 0; untracked report is not included by Git diff. Read-only absence preflight exit 2
  was expected for fresh targets. No denied operation or prior-denial retry.

Healthy fixtures remain native; injected publication failures reproduce restricted hover,
missing dot/cyan and retained footer, then refresh into legacy without re-enabling native.
Ready legacy/fallback wheel bursts paint five times versus one native transaction; retained
movement and ready idle allocations remain additional candidates. Counts/heap are consistent
across row sizes, but CPU has substantial variance; no client cause/FPS/latency inferred.
Saved graphs and complete surfaces retained; exact native/legacy hidden-width differences
are reported, not normalized away. Recommendation/design options remain primary-owned.

INDEPENDENT REVIEW: verifier `ses_dfa86cfb2ffevQLQqKZfpcZnhy` completed read/grep-only
review of full scripts/helpers/report/source/logs; STATIC PASS/no blockers. No shell/Lua/
Python/native execution or denial retry. Reviewer did not recompute large JSON aggregates,
setup medians or fingerprints; those limits remain explicit in the primary-persisted report.
Healthy callback non-reproduction covers only modeled interleavings, not universal API proof.

PRIMARY: frozen script/result/report/TASKS hashes matched before acceptance; preservation
audit PASS. Separately recomputed all raw CPU medians and offsets, equal size-paired count
maps and complete fallback/legacy surfaces, and inspected the final seven-variant COMPLETE
dataset in investigate.log. Original failed reproduction.json remains intact. Accepted as
investigation/proposal evidence only, not a root-cause fix or independent executable result.

Next proposal: ready legacy/fallback wheel coalescing plus cheaper transaction-bounded
passive painting, without changing observations, predictions, sorting/attention, rich
visuals or destructive-action safety. This targets demonstrated repeated work regardless
of the unknown native fallback trigger. No third model cache/native re-enable/first-load
API patch is silently selected. User scope approval and a complete new source task precede
implementation; retain full required regression/stress coverage under that future contract.

### A05 — Serial validation bookkeeping runner

#### Goal

Automate serial command/log/result/hash/attribution bookkeeping without changing addon
behavior, dropping local coverage, or granting acceptance/release authority.

#### Why

User approved [efficiency item 5](docs/references/agent-skill-efficiency-review.md) and the
complete scope. [A05 contract](docs/references/validation-runner-contract.md) defines fixed
CLI/batch, safe outputs/snapshots, errors, regression matrix and exact delivery validation.

#### Run state

**LOCALLY ACCEPTED 2026-11-22 — all seven pieces complete.** Full final independent review
PASS/no remaining findings; verifier separately executed all 36 isolated tests and
PLAN_ONLY/18-command plan, exit 0. PRIMARY then independently ran the same two commands,
both Python structural checks and whitespace, all PASS. No active writer/reviewer/check job.

Reviewed/frozen four-file delivery plus exact three prospective config asks and complete
contract: `artifacts/validation-runner-comparison/review2/review-manifest.json` and
`report.txt`; full source/config diff 64,077 bytes. Six reviewed hashes stayed exact through
review and PRIMARY checks. Final test hash: `3f7269d577488cf49d3eae4770c63e235741b591e0eb80ab14244be2c8599ade`.
All original 34 test bodies/assertions remain exact; two cleanup regressions close the LOW
fixture-only finding, without changing production runner/README/guide after first review.

PRIMARY logs/results and 492 preservation assertions: comparison packet `primary-final/`.
README reverses exactly; task content outside A05, old source/tests, global agents/skills,
HEAD/index and all other protected inputs remain exact. The two outside-owned doc updates
stay pinned to Amendment1 observations; the original failed/INCOMPLETE freeze is preserved,
not relabeled or silently rebased. Earlier writer/reviewer results keep their own attribution.

Detailed chronology/RED→GREEN/four hashes remains in the three `artifacts/a05-writer*`
directories and packet review1/review2 records. Complete pre-acceptance A05 state is retained
at `primary-final/TASKS-before-acceptance.preimage`; current state is intentionally concise.
The PRIMARY logging helper stopped after check 3 due to its own argv-summary assumption;
only checks 4–5 resumed, without rerunning completed checks or changing product code.

Next: future use only within a newly approved task/batch scope. Real full batch/old Lua/
native checks were NOT RUN by A05; no prior-denial retry, install, Git write, publication
or alteration of historical addon/native acceptance. U17b's pending feedback stays pending.

#### Design — serial pieces

- [x] **1. Inspect/baseline/RED.** Two approved structure baselines; isolated regressions
  demonstrate absent runner; inspect current scripts and preserve all existing work.
- [x] **2. Fixed CLI and reports.** Planning default; explicit declared actor/execute;
  fixed eighteen-command manifest, sequential subprocesses and exclusive atomic outputs.
- [x] **3. Snapshot/failure safety.** Nonsecret Git-visible identity and read-only metadata;
  missing tools, failure, drift and interruption never PASS; no retries or destructive cleanup.
- [x] **4. Complete matrix/docs.** Full controlled fixture corpus, tools guide and additive
  root Development note. No real full-batch execution from tests or delivery commands.
- [x] **5. Scoped final validation/freeze.** Amendment 1 authorizes preservation/report
  resume only, with four delivery hashes frozen. Original protection stop retained; amended
  comparison must record exact outside-owned doc observations. Then independent review/PRIMARY.
- [x] **6. Fixture cleanup RED→GREEN.** Actual failing-assertion probe before release;
  unconditional cleanup/reaping registered before temporary removal, including already-exited
  child handling. Test file only; production runner/README/guide/config frozen.
- [x] **7. Scoped revalidation/refreeze.** Approved tests/plan/two structure checks/whitespace,
  exact amended protection and new test hash; full independent re-review then PRIMARY.

#### Files

Writer: new tools/run_validation.py, tests/test_validation_runner.py, tools/README.md;
root README Development addition; A05 task statuses/run state only. Primary: contract,
backlog, config permissions, packet and acceptance. Everything else protected; no children.

#### Tests

Exact delivery commands/matrix in contract. Fixed full batch retains seventeen old checks
plus its own regressions, but is NOT executed during delivery. Tool approval must cover
all child commands; caller-provided role is not independent-execution authentication.

#### Out of scope

No AGENTS/PLAN/addon/old-test/tool edits, global agents/skills, native/repeated accepted
checks, arbitrary commands, packet validator, installs, previous-denial retries or Git writes.

#### Report back

Persist progress/blockers/resume at each stop. Link exact commands/results/logs, fixture
coverage, preservation and four hashes. No PRIMARY/independent/native evidence reattribution.
Passing runner checks is not a full-addon validation or acceptance/publication decision.

### U17b — Private expanded/prepared display cache and scalar timer

#### Goal

Reuse unchanged profession expansion, prepared rows and selection order; remove full-record
reads from qualified native Concentration ticks while preserving rich visuals and write safety.

#### Why

User approved the next stage after confirming U17a functionality but reporting continued
scrolling cost. The [complete U17b contract](docs/dashboard/performance-u17b-contract.md) and
[phase profile](docs/dashboard/performance-profile-2026-11-21.md) explain the settled design.
The contract is a completed delivery record, not permission to start another writer.

#### Run state

**LOCALLY ACCEPTED 2026-11-22; all nine pieces complete. Focused user feedback received
2026-11-23: loads/displays existing data, but native scrolling performance remains unaccepted.**
Second FULL independent STATIC review PASS/no findings after F1–F4 corrections. Independent
execution/reproduction/hash comparison remains **NOT RUN** after prior denial; no retry,
bypass or reattribution from PRIMARY or writer results.

PRIMARY separately ran all 17 required commands serially: new 76 groups/4,325,624 assertions,
all older suites including 512 dashboard cases/all19/K6/K7/23, both Python checks and whitespace
PASS. Full-diff/source-protection/history and post-review freeze proofs passed. No source/test
changes followed review. [Review and acceptance](docs/dashboard/performance-u17b-review.md).

Accepted delivery is the actual working tree, **not HEAD-only**. Nine reviewed identities and
the 88,231-byte diff are preserved under ignored `artifacts/u17b-comparison/correction1/`;
diff SHA256 `0c4491db1d64468c01373bc348911a667694ae9ba2e61dc9dcdfb4ea06806fa9`.
PRIMARY commands, logs, profiles, preservation and acceptance: `artifacts/u17b-comparison/primary-final/`.
Earlier REDs, the 511/512 timing-assumption pause, corrections and denied operations remain in
the [full U17b snapshot](docs/tasks/archive/U17b.md), not unresolved implementation blockers.

No source work resumes from this completed queue. Further native-widget, idle-guard or lazy-age
work needs a separately settled, approved executable contract and a fresh actual-tree snapshot.
No install/copy, Git mutation, new native diagnostics or repeated profession/Cooking/refresh tests.

#### Design — serial pieces

- [x] **1. Baseline/REDs.** Sixteen baseline commands; genuine repeated-build/timer regressions.
- [x] **2. Display iterator.** Detached scalar descriptors and private miss requests;
  at most 128 directory edges and one catalogue dependency per Step.
- [x] **3. Private model cache.** Opaque handle; at most 128 retained entries/16MiB deterministic
  accounting; one prepared variant and one bounded selection. Outputs independently owned.
- [x] **4. Dashboard/timer integration.** Closure-private cache, guarded locale/clock setup;
  qualified ready timers consume existing scalar evidence. Strict source/action paths remain.
- [x] **5. Corpus/build/docs.** Complete matrix, u17b.1, exact old-test adaptations.
- [x] **6. Full validation/profile/freeze.** Seventeen serial checks and full candidate proof.
- [x] **7. Four additional RED matrices.** Retained payload aliases, usable-budget boundary,
  final accounting reentry and clock reentry leaving a replacement job pending.
- [x] **8. F1–F4 corrections.** Preparation-only owned inputs, reserve-aware admission,
  post-accounting owner check and clock capture before constructor ownership changes.
- [x] **9. Revalidation/review/acceptance.** Repeated full17/profile/freeze, full static
  re-review PASS, then separate PRIMARY validation and local acceptance.

#### Files

Delivered scope: `CraftArmy/Storage.lua` additive display iterator; `CraftArmy/ViewModel.lua`
private cache/opt-in job; `CraftArmy/Dashboard.lua` cache/timer/setup/build integration;
new `tests/display_cache.lua`; `tests/native_viewport.lua`; `tests/refresh_continuity.lua`;
`CraftArmy/SelfTests.lua`; root README and dashboard README. Nine targets total.

Old-test adaptations were limited to three predicates in one timer case, two build literals
and one testcase-local clock line in SelfTests. Whole-file reversal proofs preserve all other
bytes; no production scheduler delay was added. Other source/tests/tools/assets stayed protected.
These completed permissions do not authorize future edits. Comparison packets are immutable.

#### Tests

Both rich48/96 hot builds perform zero source/catalogue expansion, Row preparation, directory
iteration or sorting. Emission remains incremental and independently owned. Changed time reuses
expansion but prepares text and clones callback inputs; exact-time age semantics are preserved.
One-profession changes invalidate affected entries; no-match scalar filters skip expansion/prep.

Qualified timers: zero Active/Read/full-record copies/build/new widgets, one clock and at most
12 estimates; due+movement shares one transaction. Ordinary scrolling performs no model-cache
lookup/admission/account walk and retains U17a bounds: per three-row move <=24 root checks/
128 flat comparisons; five cold moves <=100 checks/2000 widget calls; warm move <=96 widget
calls and zero painter/math/clock work. Sixteen physical slots/twelve whole visible rows remain.

Cache <=128 entries/16MiB accounted units, not a character cap or exact global heap limit.
Oversize entries bypass admission; large accounts still render fully. Mutation isolation,
newer-owner/cancellation/reentry, freshness, unknown/N/A, full surfaces, actual collectors,
strict confirmation guards and all original regression suites pass locally.

#### Out of scope

This stage does not remove cold entering-row widget/geometry work, idle guards or full
refresh/handoff/direct/repair audits. First cache fill costs more; later-second age text still
reprepares. Local paired CPU/allocation measurements show cheaper hot/reopen/refresh/timer
work, **not systematic wheel improvement or native FPS acceptance**. Lazy diagnostics and
timeless preparation remain follow-ups, not an executable queue. No policy/visual/guide,
third-party, persistence, install or publication scope is added.

#### Report back

User-native feedback 2026-11-23: u17b.1 loads correctly and displays existing data after
closing/loading again; exact reload/logout procedure was not specified. Scrolling still
has a performance hit, with no measured timing/FPS or comparative improvement reported.
On first load, user reports history/refresh-related tooltips for every character; refreshing
the current character restores regular tooltips across characters/professions. Follow-up
screenshot supplies exact retained-hover notice and **native viewport unavailable** footer.
User additionally reports Concentration calculations and current-character dot are absent
until refresh. Observed bars remain visible in the image; no exact duration, quantitative
performance, data loss or actual offline-alt refresh inferred.

PRIMARY read-only source inspection: Dashboard.lua:248–249/629–655 gates hovers on a shared
retained/publishing state; a completed view build clears it at 2967–2968. Commands.lua:434
rebuilds the dashboard on collector notifications. This explains account-wide hover recovery
without making offline observations fresh. Dashboard.lua:965/3029 requests a build on opening;
the documented restriction is temporary, not a requirement to scan before using saved hovers.
Screenshot follow-up narrows the path: Dashboard.lua:1498–1623 emits that footer during
nativeFallback and sets disabled=true. Its repair path reconciles into the legacy viewport,
not a re-enabled native scroll path; restored hovers do not prove native movement resumed.
The triggering API/check and actual cost contribution remain unestablished. Detailed image
transcription, attribution limits, source trace and proposed next performance steps:
[2026-11-23 evidence](docs/dashboard/native-feedback-2026-11-23.md). No runtime reproduction
or source changes performed. Continue performance planning without reopening U17b or
requesting another native capture/repeat accepted checks; new implementation needs a settled task.

Do not infer smoothness, timing, estimate accuracy or broader API acceptance. Any new approved queue must
specify owner/files/dependencies/tests, exact stop/resume state and separate review/acceptance.
Platform review was N/A for this local Lua UI/test/docs delivery; no release authority follows.

## Open issues and acceptance gaps

- [x] **Dashboard performance — sufficient for now, user2026-11-29:** revisit only if it
  becomes a problem again; no measured FPS/latency/native-path certification inferred.
  The following reports remain historical evidence, not an open optimization prerequisite.
  U16a/b and U17a improved
  reported behavior without smoothness sign-off; U16c user reported roughly70→20FPS.
  User reports u17b.1 still has a scrolling performance hit (2026-11-23); native active-path/
  cost shares remain unmeasured. Loading/existing-data display feedback does not accept performance.
  U19 follow-up2026-11-27: normal-use scrolling renders quickly, repeated scrolling still
  laggy. Latest sufficient-for-now decision supersedes the old priority/status, without
  erasing those observations. No repeated native diagnostic/ordinary-use check requested.
- [x] **Startup dot/estimate auto-recovery — focused user-native acceptance2026-11-28:**
  regular startup initially lacks both, then updates to show them without manual Refresh.
  U22's one-shot saved-view rebuild remains locally validated; this does not confirm immediate
  first-paint display, recovery timing, tooltips, actual triggering API/path or estimate
  accuracy. Preserve historical
  [feedback](docs/dashboard/native-feedback-2026-11-23.md) and
  [delivery/limits](docs/dashboard/startup-u22-delivery.md). No new screenshot/dump/repeated
  accepted-check round or further source queue requested.
- [ ] **Standalone Lua process-crash risk:** intermittent display-cache SIGSEGV reproduced
  with both current and accepted-u21Dashboard; rootUNKNOWN. Successful current full20series
  do not clear it. Full failure/triage packets and explicit caveat retained in U22 acceptance;
  user DEFERRED investigation2026-11-28 in favor of commit/push. No additional triage,
  debugger/package install or speculative addon/runtime fix authorized; not relabelled resolved.
- [ ] **Fishing permanent enchant:** applicability is unverified; warnings remain pending,
  not evidence of ineligibility. Rod-only profession gear is confirmed; hats use regular Head.
  Cooking support and Cooking-only missing-enchant warning/filter are accepted, not pending.
  [Field evidence](docs/dashboard/gathering-native-evidence.md).
- [ ] **Remaining semantics/coverage:** authoritative roster absence/automatic unlearning
  is unsupported; transient nil must not retire observations. Broad five-profession/native
  API/input/hover and intrinsic-versus-enchant attribution coverage is not universally verified.
  Cooking fixed multi-stat mix and Fishing Perception amounts vary by rarity/quality;
  do not infer a base stat from an enchant or invent missing names/amounts. [Q03](docs/questions/Q03.md).
- [ ] **Concentration estimate accuracy:** quantified offline accuracy remains unverified;
  distinguish observed/historical/unknown and approximate estimates.
- [ ] **Evidence limits:** full native suite **INCOMPLETE87/149**, all-rank costs **UNVERIFIED**.
  Independent executable/comparison verification remains NOT RUN after denial. Missing evidence
  stays missing; never retry/bypass or relabel PRIMARY results independent. Native-suite cutoff
  completion is not a blanket prerequisite for unrelated work.

## Accepted behavior to preserve

- Preserve snapshots through failures; unknown is not zero/absence/N/A. N/A requires
  field-specific evidence and has no matching field warning/filter. No forced rescans,
  learning/unlearning, purchases, enchants or gear changes to obtain optional evidence.
- No fixed character/profession storage cap, data reset or silent snapshot eviction.
  The bounded runtime display cache does not cap account storage or visible result membership.
- Filter first, current-GUID rows first with name dot, sorting within current/other groups.
  Keep the scrollbar/wheel/range footer and recycled visible rows.
- Keep accepted24px gear icons/28px rows/gaps/6px outer gutters, red older-gear borders,
  quality/enchant badges and Tool letters; normal gear hovers native-item-only, Shift details.
- Centered Moxie/no `!`, uniform green strictly above600; observed blue/cyan estimated
  Concentration and approximate total. Predictions never save/sort/drive attention.
- Retain Skill-only non-max filtering, meaningful unknown/stale/archive/pending cues,
  full Shift provenance and accepted R04 continuity. Preserve original/packaged icon assets.
- Do not repeat accepted profession values/P03 features/P04 Cooking/R04 refresh/visual checks;
  unreported procedures or broader sign-off are not inferred.

## Deferred work and priorities

1. **Inscription first guide — approach/UI planning now:** confirmed policies are in PLAN;
   [revised design](docs/guides/inscription-proposal.md) is user-approved. Routes,
   guide observations, material calculations and Auctionator integration remain unbuilt.
   No executable guide queue; G01 research/report contract is drafted for separate approval,
   not implementation by inference. No native action authority follows from design approval.
2. **Dashboard performance — sufficient for now:** user2026-11-29 wants to revisit only if
   it becomes a problem again. U18/U19/U21/U22/U20 remain completed local work/research;
   no performance writer/native round is queued. U22 automatic dot/estimate recovery is
   user-confirmed, not immediate first paint or measured delay. Preserve historical
   [feedback](docs/dashboard/native-feedback-2026-11-23.md), full local coverage and write
   safety; optional optimization ideas are not active tasks. Standalone Lua-crash
   investigation remains explicitly deferred, not resolved or a guide-planning blocker.
3. Details redesign remains parked; general Knowledge-gated recipe/benefit catalogue,
   computed bonuses and other-profession Details remain deferred/unverified. The proposed
   first-craft route needs its own narrow validated catalogue, not an assumed delivered one.
4. Older/upcoming expansion guide packs are future-compatible design scope only; current
   delivery stays Midnight Inscription and dashboard rows stay current-expansion. Archaeology
   remains excluded. Weekly Knowledge dashboard columns need separate design; cross-account
   sync, general route optimization and weekly tracking retain their individual
   [parking-lot](docs/parking-lot/P01.md) policies.
5. The [agent/skill improvement backlog](docs/references/agent-skill-efficiency-review.md)
   is separate proposal work, not permission to change agents or the active addon gates.
   New defects, runtime changes or further maintenance need their own appropriate scope.

## Validation and handoff rules

Preserve all required local correctness/stress coverage; inspect scripts first and use only
already-installed tools. For a future source change, follow its settled contract. The latest
U17b commands below are a validation inventory, **not a request to rerun them for this cleanup**:

```sh
lua5.1 tests/display_cache.lua
lua5.1 tests/render_transactions.lua
lua5.1 tests/native_viewport.lua
lua5.1 tests/render_diff.lua
lua5.1 tests/scroll_performance.lua
lua5.1 tests/cooking_enchant.lua
lua5.1 tests/fontstring_continuity.lua
lua5.1 tests/collection_continuity.lua
lua5.1 tests/refresh_continuity.lua
lua5.1 tests/profession_completion.lua
lua5.1 tests/gathering_activation.lua
lua5.1 tests/profession_expansion.lua
lua5.1 tests/dashboard.lua
lua5.1 tests/run.lua
python3 tools/check_dashboard.py
python3 tools/check_diagnostics.py
git diff --check
```

Structural/docs checks are not Lua/native/API evidence. Record results and execution owner;
do not raise limits, reduce coverage or relabel incomplete native checks. One synchronous
writer only after settled approval; primary persists review before acceptance. See
[validation/recovery](docs/references/validation-and-recovery.md), [schema](docs/dashboard/schema.md)
and [dashboard guide](docs/dashboard/README.md). No denied-path retries or evidence-packet edits.

## Repository and authorization recovery

- Public [Arbixal/craftarmy](https://github.com/Arbixal/craftarmy); delivered checkpoint
  `cfb72b54b0903f9cb43a4c9be9ccd1d088d03fc2` was pushed before U16 work.
- Local fallback HEAD `06ee43ed23922f52373992c2bee7413f62fb7a4b` was committed, **not pushed**.
  Later U16c/U17a/U17b and planning changes remain local/uncommitted. Do not reset/discard them.
  Check actual status before future authorized operations; a historical clean checkpoint
  is not a claim that today's working tree is clean.
- Prior bootstrap/checkpoint permissions are consumed. No staging, commit, push, tag, release,
  merge, deployment, install/copy or future experiment publication is authorized by old queues.
- Preserve ignored comparison snapshots, user work, media and unrelated planning/config files.
  User-native, writer, static-review and PRIMARY evidence remain separately attributed.

## Done / historical queue index

History is not executable permission or universal native acceptance. U17b's handoff and pending
feedback remain above; its archive is a full pre-cleanup snapshot. Dates are2026 run dates.
Old heading/explicit anchors are retained beside the corresponding archive pointers.

| Queue | Completed implementation / retained limits | Dates | Preserved contract/report |
| --- | --- | --- | --- |
| U17b | Local acceptance complete; native-performance feedback remains hot above | Nov21–22 | [U17b](docs/tasks/archive/U17b.md) |
| <a id="u17a--transaction-level-ready-scroll-validation-and-physical-setting-reuse"></a><a id="why-1"></a><a id="run-state-1"></a><a id="design--serial-pieces-1"></a><a id="report-back-1"></a>U17a | Coarse ready-scroll validation and setter reuse; functional feedback accepted | Nov21 | [U17a](docs/tasks/archive/U17a.md) |
| <a id="u16--prepared-rendering-and-scrolling-performance"></a><a id="existing-work-git-checkpoint-prerequisite-2026-11-20"></a>U16 investigation and checkpoint | Initial profiling, source-boundary decisions and consumed pushed checkpoint | Nov20–21 | [U16 investigation and checkpoint](docs/tasks/archive/U16.md) |
| <a id="u16c--separate-scroll-movement-from-dashboard-rendering"></a><a id="why-2"></a><a id="run-state-2"></a><a id="design--serial-pieces-2"></a><a id="report-back-2"></a>U16c | Native recycled viewport; local correctness accepted, native performance not accepted | Nov20–21 | [U16c](docs/tasks/archive/U16c.md) |
| <a id="u16b--owner-scoped-redundant-setter-suppression"></a>U16b | Setter suppression; reported improvement without smoothness acceptance | Nov20–21 | [U16b](docs/tasks/archive/U16b.md) |
| <a id="u16a--ready-list-scrolling-refresh-validation-unchanged"></a>U16a | Ready-list optimization; reported improvement without smoothness acceptance | Nov20–21 | [U16a](docs/tasks/archive/U16a.md) |
| <a id="p04--cooking-missing-enchant-warning"></a><a id="why-3"></a><a id="run-state-3"></a><a id="design--serial-pieces-3"></a><a id="tests-3"></a><a id="report-back-3"></a>P04 | Cooking-only missing-enchant warning/filter; focused native accepted | Nov20 | [P04](docs/tasks/archive/P04.md) |
| <a id="r04--empty-fontstring-read-incorrectly-invalidates-continuity"></a><a id="why-4"></a><a id="run-state-4"></a><a id="design--serial-pieces-4"></a><a id="tests-4"></a><a id="report-back-4"></a>R04 | Empty FontString normalization; focused dot/estimate continuity native accepted | Nov20 | [R04](docs/tasks/archive/R04.md) |
| <a id="r03--collection-handoff-continuity-follow-up"></a>R03 | Handoff correction; locally accepted, native follow-up failed before R04 | Nov20 | [R03](docs/tasks/archive/R03.md) |
| <a id="v01--loaded-dashboard-build-identification"></a><a id="why-5"></a><a id="run-state-5"></a><a id="design--serial-pieces-5"></a><a id="tests-5"></a><a id="report-back-5"></a>V01 | Loaded Dashboard identifier; focused identifier accepted, not whole-install proof | Nov20 | [V01](docs/tasks/archive/V01.md) |
| <a id="r02--safe-refresh-continuity-for-estimate-and-current-player-dot"></a>R02 | Refresh continuity; locally accepted, native symptom persisted before R04 | Nov19–20 | [R02](docs/tasks/archive/R02.md) |
| <a id="p03--profession-na-colours-deftness-and-gathering-enchant-warnings"></a>P03 | N/A/colours/Deftness/gathering warnings; focused native accepted | Nov19 | [P03](docs/tasks/archive/P03.md) |
| <a id="p02--verified-gathering-field-activation"></a>P02 | Verified gathering activation; reported numeric agreement, broader limits retained | Nov19 | [P02](docs/tasks/archive/P02.md) |
| <a id="p01--capability-aware-profession-foundation-and-gathering-evidence"></a>P01 | Thirteen-family foundation/read-only capture; later field gates recorded | Nov19 | [P01](docs/tasks/archive/P01.md) |
| <a id="current-status--2026-11-18"></a><a id="current-status--2026-11-20"></a>Prior status and housekeeping | Prior status/open/deferred/index snapshot; stale next steps are historical | Nov22 snapshot | [Prior status and housekeeping](docs/tasks/archive/dashboard-status-2026-11-22.md) |

### Earlier archived queues

Existing archive pointers and compatibility anchors are preserved below without replacing
their historical evidence. The [archive index](docs/tasks/README.md) records extraction maps.

| Queue | Completed work | Run date | Preserved contract/report |
| --- | --- | --- | --- |
| <a id="u15--native-only-gear-hovers-and-concise-normal-tooltips"></a><a id="goal"></a><a id="why-pointer"></a><a id="-u15-run-state"></a><a id="design--serial-numbered-pieces"></a><a id="files"></a><a id="tests--exact-old-byte-preservation"></a><a id="out-of-scope"></a><a id="report-back--u15"></a>U15 | Native normal gear hovers / concise normal tooltips / Shift diagnostics | Nov18 | [U15](docs/tasks/archive/U15.md) |
| <a id="completed-u14-record--non-executable-history"></a><a id="u14--uniform-moxie-brightness-and-efficient-endpoint-clear-scrolling"></a><a id="goal-1"></a><a id="why-pointer-1"></a><a id="-u14-run-state"></a><a id="design--serial-numbered-pieces-1"></a><a id="files-1"></a><a id="tests--old-byte-preservation"></a><a id="out-of-scope-1"></a><a id="report-back--u14"></a>U14 | Moxie brightness / coalesced scrolling / thumb bounds | Nov18 | [U14](docs/tasks/archive/U14.md) |
| <a id="completed-u13-record--non-executable-history"></a><a id="u13--dashboard-attention-estimates-scrollbar-and-current-character"></a><a id="goal-2"></a><a id="why-pointer-2"></a><a id="-u13-run-state"></a><a id="design--serial-numbered-pieces-2"></a><a id="files-2"></a><a id="tests--permitted-old-assertion-adaptations"></a><a id="out-of-scope-2"></a><a id="report-back--u13"></a>U13 | Moxie / estimated Concentration / scrollbar / current-character grouping | Nov18 | [U13](docs/tasks/archive/U13.md) |
| <a id="completed-u12-record--non-executable-history"></a><a id="u12--unclipped-tool-letter-and-outer-gear-padding"></a><a id="goal-3"></a><a id="why-pointer-3"></a><a id="-u12-run-state"></a><a id="design--serial-numbered-pieces-3"></a><a id="files-3"></a><a id="tests--preservation"></a><a id="out-of-scope-3"></a><a id="report-back--u12"></a>U12 | Unclipped Tool letter / outer Gear gutters | Nov18 | [U12](docs/tasks/archive/U12.md) |
| <a id="completed-u11-record--non-executable-history"></a><a id="u11--decorated-item-link-metadata-fix-and-compact-gear-spacing"></a><a id="goal-4"></a><a id="why-pointer-4"></a><a id="-u11-run-state"></a><a id="design--numbered-pieces"></a><a id="files-4"></a><a id="tests--exact-old-byte-preservation-1"></a><a id="out-of-scope-4"></a><a id="report-back--u11"></a>U11 | Decorated-link metadata parser / compact gear spacing | Nov17 | [U11](docs/tasks/archive/U11.md) |
| <a id="completed-u10-record--non-executable-history"></a><a id="u10--combined-gear-icon-redesign"></a><a id="goal-5"></a><a id="why-pointer-5"></a><a id="-u10-run-state"></a><a id="design--numbered-pieces-1"></a><a id="files-5"></a><a id="tests--authorized-expectation-adaptations"></a><a id="out-of-scope-5"></a><a id="report-back--u10"></a>U10 | Combined gear icons / rarity-quality-enchant / intrinsic Tool metadata | Nov17 | [U10](docs/tasks/archive/U10.md) |
| <a id="completed-u09-record--non-executable-history"></a><a id="u09--concentration-bar-and-tooltip-only-estimates"></a><a id="goal-6"></a><a id="why-pointer-6"></a><a id="-u09-run-state"></a><a id="design--numbered-pieces-2"></a><a id="files-6"></a><a id="tests"></a><a id="out-of-scope-6"></a><a id="report-back--u09"></a>U09 | Concentration bar / initial tooltip-only estimates, superseded by U13 | Nov17 | [U09](docs/tasks/archive/U09.md) |
| <a id="completed-u08-record--non-executable-history"></a><a id="u08--dashboard-title-bar-icon"></a><a id="goal-7"></a><a id="why-pointer-7"></a><a id="-u08-run-state"></a><a id="design--serial-numbered-pieces-4"></a><a id="files--tests"></a><a id="out-of-scope-7"></a><a id="report-back--u08"></a>U08 | Title icon | Nov17 | [U08](docs/tasks/archive/U08.md) |
| <a id="completed-m01-record--non-executable-history"></a><a id="m01--import-user-supplied-icon-pack"></a><a id="goal-8"></a><a id="why-pointer-8"></a><a id="-m01-run-state"></a><a id="design--serial-numbered-pieces-5"></a><a id="files--exact-source-manifest"></a><a id="tests--acceptance"></a><a id="out-of-scope-8"></a><a id="report-back--m01"></a>M01 | Preserved original / packaged icon assets and manifest | Nov17 | [M01](docs/tasks/archive/M01.md) |
| <a id="completed-u07-record--non-executable-history"></a><a id="u07--skill-only-attentionfilter-refinement"></a><a id="goal-9"></a><a id="why-pointer-9"></a><a id="-u07-run-state"></a><a id="design--serial-numbered-pieces-6"></a><a id="files--compatibility-scope"></a><a id="tests-1"></a><a id="out-of-scope-9"></a><a id="report-back--u07"></a>U07 | Skill-only attention/filter / marker refinement | Nov17 | [U07](docs/tasks/archive/U07.md) |
| <a id="completed-u06-record--non-executable-history"></a><a id="u06--skill-column-progress-bar"></a><a id="goal-10"></a><a id="why-pointer-10"></a><a id="-u06-run-state"></a><a id="design--serial-numbered-pieces-7"></a><a id="files--ownership"></a><a id="tests-2"></a><a id="out-of-scope-10"></a><a id="report-back--u06"></a>U06 | Skill progress bar | Nov17 | [U06](docs/tasks/archive/U06.md) |
| <a id="completed-r01-record--non-executable-history"></a><a id="r01--retain-completed-dashboard-during-incremental-redraw"></a><a id="goal-11"></a><a id="why-pointer-11"></a><a id="-run-state"></a><a id="design--serial-numbered-pieces-8"></a><a id="files--ownership-1"></a><a id="tests--acceptance-1"></a><a id="out-of-scope-11"></a><a id="report-back-implementer-updates-primary-persists-review-before-acceptance"></a>R01 | Completed dashboard retained during redraw / focused visibility accepted | Nov17 | [R01](docs/tasks/archive/R01.md) |
| <a id="next-active-task--s01-shared-definitions-and-independently-bounded-saved-records"></a>S01 | Storage / focused refresh and older-snapshot retention accepted; redraw resolved by R01 | Nov16–17 | [S01](docs/tasks/archive/S01.md) |
| <a id="next-active-task--u05-dashboard-colors-dropdowns-header-sorting-and-flat-window"></a>U05 | Dashboard UI / subsequent refinements and milestone accepted | Nov16 | [U05](docs/tasks/archive/U05.md) |
| <a id="next-active-task--k09-numeric-knowledge-for-the-other-seven-crafting-professions"></a>K09 | Eight-profession numeric Knowledge / focused native values accepted | Nov16 | [K09](docs/tasks/archive/K09.md) |
| <a id="next-active-task--k08-frame-stepped-read-only-crafting-knowledge-evidence"></a>K08 | Read-only Knowledge capture / focused profession reports | Nov15–16 | [K08](docs/tasks/archive/K08.md) |
| <a id="next-active-task--e05-explicit-empty-enchant-field-means-observed-absence"></a>E05 | Explicit-empty enchant correction | Nov10–15 | [E05](docs/tasks/archive/E05.md) |
| <a id="next-active-task--e04-supplied-enchant-categories--engineering-resourcefulness"></a>E04 | Supplied enchant categories / Engineering Resourcefulness | Nov10 | [E04](docs/tasks/archive/E04.md) |
| <a id="next-active-task--e03-remaining-six-crafting-identities-and-moxie-activation"></a>E03 | Remaining six crafting identities / Moxie | Nov10 | [E03](docs/tasks/archive/E03.md) |
| <a id="next-active-task--e02-enchanting-moxie-and-supplied-currency-catalogue"></a>E02 | Moxie catalogue / Enchanting mapping | Nov10 | [E02](docs/tasks/archive/E02.md) |
| <a id="next-active-task--e01-enchanting-identity-and-guarded-dashboard-scans"></a>E01 | Enchanting dashboard slice | Nov10 | [E01](docs/tasks/archive/E01.md) |
| <a id="next-active-task--t02-snapshot-dashboard-mvp"></a>T02 | Dashboard MVP/corrections; later milestone signed off, evidence limits retained | Nov5–10 | [T02 with R/K/U/V passes](docs/tasks/archive/T02.md) |
| <a id="previous-task--t01-read-only-retail-api-diagnostic"></a>T01 | Diagnostic harness/R1; broader feasibility partial | Nov5 | [T01](docs/tasks/archive/T01.md) |

## Maintenance recovery

- User confirmed the fifteen-file2026-11-22 TASKS cleanup manifest. All5,619original lines
  are preserved in archives; wording is unchanged except mechanical relative-link rebasing.
  Current U17b handoff/open gates, accepted behavior, deferred priorities and consumed approvals
  were carried forward. Superseded pending Cooking/coverage/refresh/capture summaries are not
  active instructions. Historical denials, failures and native limitations remain recorded.
- [Extraction maps](docs/tasks/README.md) and [maintenance ledger](docs/rebalance-log.md)
  identify ranges/backups/retention and unchanged-source checks. Backup/proofs are under
  ignored `artifacts/tasks-cleanup-2026-11-22/`; prior evidence packets stay immutable.
- No addon/Lua/native retest, Git mutation, installation, agent-configuration or conductor
  update is part of this cleanup. PLAN and AGENTS remain unchanged. Keep **check → collapse →
  evict**, approved manifests and no active writer; never archive away live conditions.
