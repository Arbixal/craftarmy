# Lua lint and formatting — L01

## Scope and authorization

2026-12-03: user approved the six-file tooling scope and exact AGENTS command wording,
and reported StyLua installed. PRIMARY verified Luacheck1.1.2 (PUC Lua5.1) and StyLua2.6.0.
Lua Language Server is not installed; do not install it or pretend server diagnostics ran.
This task configures lint/editor/format checks, not addon behavior or a bulk style migration.

Six files only: new `.luacheckrc`, `.luarc.json`, `.stylua.toml`, this document, approved
additive `AGENTS.md` wording, and the narrow L01 queue/state in `TASKS.md`. PRIMARY owns
the instruction addition/contract/review/acceptance. One implementer owns three NEW configs,
the marked results below and only L01 execution state in TASKS. No README/PLAN/global agent/
permissions, old Lua/tests/tools, TOC, package, native, Git or dependency changes authorized.

Read the whole current L01 task and this contract. Preserve all unfamiliar work. Initial
working-tree baseline (not HEAD-only): `artifacts/lua-tooling-l01-2026-12-03/manifest.json`,
with actual AGENTS/TASKS preimages. PRIMARY's subsequent instruction/queue preparation is
explicit; compare writer protection to its separate prewriter state too. Packet originals
are immutable; agents use NEW logs/subdirectories only. No active source writer is assigned.

## Configuration decisions — settled

### Luacheck

- Configure Lua5.1 standard globals (`lua51`, not max/LuaJIT), explicit jobs=1, cache=false,
  codes=true and 120-character line limits. Retain undefined/global-write, unused local/
  argument/value, shadow/redefinition, unreachable and whitespace diagnostics. No broad
  ignore/only lists, allow_defined or blanket globals. Conventional `_` placeholders retain
  built-in behavior; allow unused implicit method `self` only (`self=false`). Do not turn
  off unused_args or whole diagnostic classes to make existing files appear clean.
- Use a named custom WoW standard for addon directories ONLY. Keep API globals read-only.
  The actual free-global inventory needs CreateFrame, UIParent and SlashCmdList, not every
  injected `env.*` field or arbitrary `C_*` name. Define CreateFrame as a function-like
  leaf, UIParent as a read-only object, SlashCmdList as a read-only table with the three
  existing fields CRAFTARMY, CRAFTARMYDIAGNOSTICS and CRAFTARMYGUIDEPROBE. No arbitrary writable
  SlashCmdList fields. Add verified new APIs explicitly as future code requires them.
- Permit reads of each addon's own SavedVariables/slash names within its directory:
  CraftArmyDB/SLASH_CRAFTARMY1 for CraftArmy; CraftArmyDiagnosticsDB/
  SLASH_CRAFTARMYDIAGNOSTICS1 for diagnostics; SLASH_CRAFTARMYGUIDEPROBE1 for GuideProbe
  (which has NO SavedVariables). Allow writes ONLY in the respective Commands.lua to
  its own saved-variable/slash globals and SlashCmdList registration field. The root
  SlashCmdList variable itself and other addons' registrations stay read-only.
- Remove standalone-host globals `arg`, `io`, `os`, `package`, `require`, `dofile`,
  `loadfile` and `debug` ONLY from addon paths. Tests retain normal lua51 host globals
  including their read-only debug/introspection helpers. Do not execute the code being
  linted. There are no Lua scripts under tools at preparation time.
- Use exact directory/per-file overrides that work for direct AND nested Lua files;
  smoke checks must verify resolution rather than assuming glob semantics. Scope
  lint discovery to the three addon roots and tests; exclude artifacts/backups/private
  WoW runtime trees and development caches. The documented explicit-root command checks
  all maintained Lua files, never immutable capture/profiling snapshots.
- `std=lua51` restricts standard globals, not every parser extension. Lua5.1 syntax is
  independently checked with installed `luac5.1 -p` and StyLua's Lua51 parser. No claim
  that Luacheck proves target Retail API availability, field types or protected behavior.
  Dynamic `_G` / injected environment / string-loaded fixture code has static blind spots.

### Lua Language Server

- Strict JSON `.luarc.json`, keys WITHOUT a `Lua.` prefix. runtime.version="Lua 5.1";
  completion.autoRequire=false (TOC-loaded modules, not require modules).
- Addon-focused workspace: ignore artifacts, backups/captures/exports/tmp/dist, private
  WTF/SavedVariables and tooling caches, `.git`/`.opencode`, docs/media, tools and standalone
  tests. `diagnostics.ignoredFiles="Disable"`, workspace.useGitIgnore=true and
  workspace.checkThirdParty="Disable". No external absolute library paths, automatic
  downloads, guessed WoW SDK location, runtime plugin or global-regex wildcard.
- Disable io/os/package/debug built-in libraries for this editor workspace; normal Lua5.1
  base/math/string/table/coroutine remain. Luacheck, not LuaLS, supplies the separate
  standalone-test profile. Keep addon SelfTests.lua inside the workspace. Set
  workspace.preloadFileSize=2048 KiB so the existing large source files are not silently
  skipped; verify this covers actual maintained addon source sizes.
- diagnostics.globals is the exact union of the explicitly defined WoW API, SavedVariables
  and slash names above. Do not add NS/D/env as globals: addon namespaces are local varargs.
  Do not globally disable undefined-global, unused-local or other useful diagnostics.
- Set format.enable=false: StyLua is the single authoritative formatter. Do not enable
  a competing LuaLS codestyle profile. These settings are structurally checked against
  official LuaLS documentation; live server diagnostics remain NOT RUN when unavailable.

### StyLua

Use syntax="Lua51", indent_type="Spaces", indent_width=4, line_endings="Unix",
column_width=120 (a wrapping target, not proof every string fits),
quote_style="AutoPreferDouble", call_parentheses="Always", collapse_simple_statement="Never"
and sort_requires.enabled=false. Other StyLua2.6 defaults may remain implicit. Check mode
only against actual files; do not rewrite code. Existing compact source and fixture literals
will produce findings; report those as the initial baseline, never hide or mass-fix them.

## Routine commands

From the repository root, after inspecting configurations:

```sh
luacheck --config .luacheckrc CraftArmy CraftArmy_Diagnostics CraftArmy_GuideProbe tests
stylua --check --config-path .stylua.toml CraftArmy CraftArmy_Diagnostics CraftArmy_GuideProbe tests
```

At a Lua-changing checkpoint, use the same configs on the exact changed Lua paths.
Before final delivery, use all maintained roots above. Warnings/formatting differences
are failures of cleanliness, not a tool/config PASS. Distinguish inherited findings from
new diagnostics; new/modified code should introduce neither. A legacy cleanup requires
its own scoped approval. Missing tools are NOT RUN; never install or autoformat as a
fallback. Passing lint/style does not replace required runtime correctness/stress tests.
The older run_validation.py fixed batch is unchanged and does not acquire these checks.

## Serial checkpoints and ownership

Visible total remains FOUR top-level tasks: 1 planning inspection, 2 planning/scope,
3 implementation, 4 testing/review/acceptance. Tasks1–2 complete before dispatch.
Two bounded implementer calls execute task3 and writer testing within task4:

1. **Checkpoint A:** inspect baseline and source/global inventory, implement all three
   configs and groups1–3 below (configuration, lint smoke, style smoke). Persist state and
   return PARTIAL at this boundary even if all succeeds. No whole-tree lint/style yet.
2. **Checkpoint B:** SAME writer, after PRIMARY progress update. Run groups4–6, complete
   usage/results and freeze configs. No production fixes or further tooling changes to
   conceal group4/5 findings. Return before independent review/PRIMARY acceptance.

The writer may correct config mechanics while remaining within the settled decisions;
an underspecified policy/API/tool fork returns BLOCKED, not a guessed relaxation. Once
writer stops, primary may persist reviews; do not alter assigned files/contract meanwhile.
AGENTS addition is PRIMARY-only; an agent denial cannot be bypassed by another tool/writer.

## Validation — six writer groups; no addon fixture execution

Use installed tools only, execute serially and preserve exact argv/exit/logs. New isolated
fixtures/a checker/logs may be created ONLY in new ignored L01 artifact directories or
/tmp/opencode, never new project test/tool files. Fixtures are static inputs to parsers,
not installed addon code. Inspect configs before invoking Luacheck (its config is Lua).

1. **Config structure / syntax:** JSON/TOML parsing and expected fields; Lua5.1 parse-only
   `.luacheckrc` and all maintained Lua files, using one `luac5.1 -p` per file (no luac.out).
   Confirm actual inventory/no exclusions of live source, current binaries/versions,
   documented LuaLS keys and source-size coverage. No LuaLS executable means its live
   execution is separately NOT RUN, not a substitute for structural evidence.
2. **Luacheck positive/negative smoke:** stdin fixtures with --filename selecting intended
   paths, actual config, no source writes. Test root and nested addon matches; valid vararg
   namespace/API reads; correct own Commands registrations/saved writes; reject a misspelled
   API, API reassignment, unknown custom global and SlashCmdList root/foreign-field writes;
   reject own saved/slash writes outside Commands and cross-addon writes. A non-Commands
   read of its own saved value is allowed. Standalone io/os/package/debug/loadfile in tests
   allowed but flagged under addon profiles, with an ordinary unused-local warning still
   active. Positive exit0; expected negative warnings/nonzero count as PASS of guard behavior.
   Use representative syntax-valid snippets without introducing incidental unused warnings.
3. **StyLua smoke:** actual config parsed by installed StyLua; formatted fixture passes,
   wrong indent/spacing fixture fails non-mutating --check, and Lua5.2+ goto/label fixture
   fails Lua51 parsing. Check source bytes unchanged; no project code autoformat. Syntax-only
   compiler probes also demonstrate newer syntax is rejected without executing it.
4. **Full Luacheck baseline:** exact routine command above; save complete stdout/stderr/exit
   and aggregate by warning code/file. Existing source is unchanged from manifest, so record
   initial inherited findings honestly. Syntax/config errors block delivery; existing code
   warnings do not authorize fixes, warning suppression or a fabricated clean result.
5. **Full StyLua baseline:** exact routine command above, check-only; complete diff/output
   and exit. Report number of checked/nonconforming paths when derivable. Existing style
   differences are not a config defect or a clean-tree PASS; don't mass-format or retry
   with weaker options. Tool/parser failures are blockers, missing tools are NOT RUN.
6. **Preservation / freeze:** prove only six approved targets changed, exact approved AGENTS
   insertion/reversal, TASKS changes limited to header/L01 queue, unchanged source/tests/
   READMEs/PLAN/tools/config/HEAD/index and prior packet bytes. Freeze three config hashes
   and full actual-preimage six-file diff; no source fixes, installs or Git mutations.

Report groups passed/6 plus findings/failures/incomplete/unrun separately. A completed
baseline invocation with warnings/diffs is not a cleanliness PASS. Configuration acceptance
may succeed with those preserved existing findings if tools/config/smokes/preservation
pass. Unknown new failures or scope drift block; never relabel old crashes or runtime gaps.

Independent verifier: full six-file diff/contract/config semantics and negative cases,
read-only; no fixes/children. Run commands ONLY if permitted and newly approved, never a
previous-denial retry or wrapper. A static review may use attributed writer/primary logs;
it is not independent execution. PRIMARY separately runs groups1–3/6 on final reviewed
bytes and records baseline4/5 as writer-reported unless actually rerun. No need to repeat
whole-tree baseline solely to borrow attribution. Platform review N/A: no CI/cloud/deploy
or runtime security-boundary changes; static host-global allowlists aren't an OS sandbox.

## Documentation sources

- [Luacheck configuration](https://luacheck.readthedocs.io/en/stable/config.html)
- [Luacheck CLI and standards](https://luacheck.readthedocs.io/en/stable/cli.html)
- [LuaLS settings](https://luals.github.io/wiki/settings/)
- [StyLua configuration and check mode](https://github.com/JohnnyMorganz/StyLua#configuration)

## Results — implementation and validation

### Amendment 1 — Lua-only directory discovery correction

PRIMARY persisted checkpoint B's failed group4 before correction: include patterns such
as CraftArmy/** cause Luacheck to select non-Lua files. These15parser errors are a real
configuration defect, not historical Lua errors. Preserve the failed candidate/logs and
all2351existing code warnings; no silent rebaseline or diagnostic suppression.

Within the original six-file scope, SAME writer is authorized to change ONLY the four
`.luacheckrc` include patterns to `CraftArmy/**/*.lua`, `CraftArmy_Diagnostics/**/*.lua`,
`CraftArmy_GuideProbe/**/*.lua`, `tests/**/*.lua`. No standard/diagnostic/permission/style
policy change or source edit. If these patterns do not correctly match both root and
nested files, return the precise blocker instead of guessing broader patterns.

Extend group2 with actual-directory discovery regressions: isolated temp tree, byte-exact
candidate-config copy rooted there, root and nested Lua fixtures under all four maintained
roots, and deliberately non-Lua content in TOC/image/README/Python files. Invoke the same
directory command inside that isolated tree and prove ONLY intended Lua files are selected.
Also test a whole-fixture-root invocation to prove artifacts/private/cache/outside-source
Lua is excluded. Do not execute any fixture, load config through denied tool source or
recreate these files in the real addon. Keep temp code/artifacts outside production roots.

Revalidate affected group1 config syntax/structure and group2 (all225prior probes plus new
discovery cases). Group3 StyLua/parser evidence remains applicable only while its exact
config/fixtures are unchanged. Denominator remains SIX groups; report new subcase count
explicitly. After correction checks, repeat exact group4 once on corrected config, then
run groups5–6. Warnings/style diffs remain baseline failures of cleanliness, not a clean
PASS. Expected non-Lua exclusion is not suppression of Lua diagnostics. Return at final
checkpoint for full independent review and PRIMARY acceptance. No new user approval is
needed for this bounded mechanics correction under the already-approved scope; any scope
or policy fork still stops. Original packet and primary-amendment1 preimages are immutable.

<!-- L01_RESULTS_START -->
**Current status — LOCALLY ACCEPTED2026-12-03,4/4 top-level tasks complete.** The configuration
and approved instruction scope is complete, not the removal of historical lint/style debt.
Independent FULL STATIC review PASS/no findings and separate PRIMARY final checks PASS
are recorded at the end of this results section. Existing source cleanliness remains FAIL:
2351Luacheck warnings,0errors;37/37StyLua paths nonconforming. No source was rewritten.

**Current receipt: corrected final writer checkpoint below.** Writer delivery is complete,
top-level tasks3/4; independent review/PRIMARY acceptance remain pending. Groups1/2/3/6PASS,
groups4/5 COMPLETE WITH FINDINGS (cleanliness FAIL), no current unrun/incomplete writer group.
The A/B receipts below are preserved historical execution states, including the real B failure.

**IMPLEMENTER checkpoint A2026-12-03: PARTIAL at normal pause.** Top-level tasks1–3/4
complete (1 planning/inspection and2 planning/scope by PRIMARY;3 implementation by writer).
Three configs implemented without changing maintained Lua. Task4 testing/review/acceptance
remains incomplete; no independent verification or primary acceptance is claimed.

Writer groups **3/6 PASS**; groups4–6 **UNRUN** until checkpoint B. No unexpected failed or
incomplete started group. Full-source lint/style cleanliness remains UNKNOWN, not PASS.

- **1 PASS — structure/syntax:** strict JSON and TOML expected-value checks; official LuaLS
  settings page checked for all used keys/types/enums (unprefixed `.luarc.json` keys).
  `luac5.1 -p <path>` separately for `.luacheckrc` and all37maintained Lua files:38/38PASS,
  no addon execution or `luac.out`. Largest addon source `CraftArmy/SelfTests.lua`958600bytes
  is below2048KiB/2097152bytes preload limit. Addon SelfTests stay included; no tools Lua.
  Writer tool versions: Luacheck1.1.2/PUC Lua5.1, StyLua2.6.0, Lua/compiler5.1.5.
  **LuaLS live diagnostics NOT RUN (binary absent)**; settings validation is structural only.
- **2 PASS —225static stdin profile probes:** actual `.luacheckrc`, `--filename` selecting
  root/nested addon and test paths, plus all37actual maintained filenames. Valid vararg/API
  reads and own Commands writes pass; unknown/misspelled globals, API/root/foreign registration
  writes, cross-addon writes, non-Commands own writes, host globals under addons and unused
  locals/args are rejected with expected codes/nonzero. Nested Commands gets no root-file write
  exception. Standalone test hosts/debug remain available/read-only. Implicit unused method
  self and `_` retain allowed behavior. Expected warnings are successful negative guard probes,
  not source cleanliness evidence. Exact snippets, argv, exits and diagnostic text are saved.
- **3 PASS — StyLua/compiler smoke:** formatted fixture exit0; wrong-indent/spacing fixture
  check exit1; Lua5.2+ goto/label fixture StyLua Lua51 parse exit2 and `luac5.1 -p` exit1.
  All checks non-mutating; fixtures and all37maintained Lua source hashes unchanged afterward.

Exact reproducible entrypoint (inspected before execution):
`python3 artifacts/lua-tooling-l01-2026-12-03/writer-a/checkpoint_a.py` — exit0.
Complete272command argv/stdin/stdout/stderr/expected and actual exits:
`artifacts/lua-tooling-l01-2026-12-03/writer-a/commands.json`; all exits matched expectations.
Group outcomes: `writer-a/groups.json`; inventory/sizes/hashes: `writer-a/inventory.json`;
inspected config text: `writer-a/inspected-configs.json`; LuaLS structural attribution:
`writer-a/luals-structure.json` (all under the same L01 artifact packet).
Stop-time ownership sanity: `writer-a/checkpoint-status.json` confirms unchanged protected
source/AGENTS/index and marker/status-only document deltas; this is not the final group6freeze.

Preliminary config SHA256 (final freeze remains group6):

| Config | SHA256 |
| --- | --- |
| `.luacheckrc` | `0f2ecfd3bd9bb7bd178e29b77fb1145d5332e02addf053919036f925f78000d7` |
| `.luarc.json` | `d164779222e77ceb7b557ede5ef46cbdbfaaec1e098ff81594bebb7884566dd6` |
| `.stylua.toml` | `a4e818d19b6bf96192fb4c9fcd59a5f8035bbf8a77ab4b452cb86421e956d841` |

Actual dirty-tree/prewriter contract/AGENTS/TASKS identities and protected baseline were
verified before checks, HEAD/index unchanged at that point. PRIMARY's earlier bare inventory
exit1/16expected global warnings/0errors/37files is discovery ONLY, not a writer configured
baseline. Optional dedicated-tool read of `/usr/share/lua/5.1/luacheck/globbing.lua` was
**DENIED (external_directory)**; that operation stopped with no retry, wrapper or alternate
access. Public configuration documentation and actual profile probes supplied the required
mechanics evidence; no permission relaxation. No required check was denied. No source tests,
full fixture runner, native checks, autoformat, source fixes, tool installs or Git mutations.

**Resume:** PRIMARY reports3/4top-level tasks and3/6writer groups in the main conversation,
then resumes SAME writer at checkpoint B group4. Run exact full lint/style baselines(groups4/5),
record inherited findings without suppression/cleanup, finish group6protection/full actual-
preimage diff/freeze and results, then stop for independent review/separate PRIMARY acceptance.
No blocking design question at checkpoint A; that was the mandatory checkpoint pause, not completed L01.

### Checkpoint B — BLOCKED at group4 (IMPLEMENTER2026-12-03)

PRIMARY published the required3/4task,3/6check update and resumed this SAME writer. Original
contract outside RESULTS, A hashes/evidence, baseline files, AGENTS and index revalidated
before execution; prior packet identities captured in `writer-b/entry.json`. No A check rerun.

**Current writer result:3/6 groups PASS (prior1–3), group4 FAILED, groups5–6 UNRUN.** Task
count stays3/4: planning1–2 and checkpoint A implementation3 done; task4 testing/review/
acceptance is now blocked, not merely at a normal pause. No independent review/acceptance.

**[!] Group4 configuration defect:** exact command
`luacheck --config .luacheckrc CraftArmy CraftArmy_Diagnostics CraftArmy_GuideProbe tests`
exited2, reporting **2351warnings /15errors in52files**. All37maintained Lua files were
included, but the broad `include_files` patterns such as `CraftArmy/**` override Lua-only
discovery and also select15non-Lua files: three TOCs, nine icon images, icon README and two
Python tests. Each produces E011 when parsed as Lua. This is a configuration discovery
failure, **not an inherited Lua syntax failure and not a completed clean baseline**. The
2351warnings on unchanged maintained Lua are inherited findings; they authorize no cleanup.
The A stdin/`--filename` profile probes passed but did not cover actual directory discovery
of non-Lua paths. Those probe outcomes stand only for their tested static profile behavior.

Execution entrypoint (inspected):
`python3 artifacts/lua-tooling-l01-2026-12-03/writer-b/baselines.py` — exit1 because its
explicit guard stopped after the Luacheck exit2. **No retry, config edit or suppression.**
Exact argv/cwd/exit/log pointers: `writer-b/baseline-commands.json`; complete raw output:
`writer-b/luacheck.stdout.log` (187096bytes), `writer-b/luacheck.stderr.log` (empty).
Aggregated codes/files and selected/non-Lua paths: `writer-b/failed-baseline-summary.json`.
All paths in this B receipt are under `artifacts/lua-tooling-l01-2026-12-03/`.

Group5 was not started; group6(final preservation/freeze) was not completed. Per the B
dispatch's explicit stop-on-genuine-contract-defect instruction, no further execution
continues independently. Stop-time identity/scope checks and full six-file actual-preimage
diff are recorded in `writer-b/blocked-candidate.json` and `writer-b/actual-preimage.diff`;
these identify the **known-defective, not review-ready candidate**, not a successful freeze.
Config hashes remain exactly the preliminary A values above. Existing packet/A bytes,
source/tests/tools/README/PLAN, AGENTS, HEAD/index and outside-marker contract/task fields
are protected; no source correction, autoformat, installation, Git mutation or runtime test.
LuaLS absent/live NOT RUN; optional denied installed-tool source read not retried.

**Required next action (PRIMARY):** report the blocker and authorize bounded correction of
Lua-only discovery mechanics plus actual-directory discovery regression/affected smokes.
Do not relax diagnostic policy or change maintained Lua. After correction/revalidation,
run group4again, then exact5and6serially before independent review/PRIMARY acceptance.

### Corrected final writer checkpoint — Amendment1 implemented2026-12-03

**PARTIAL / normal stop for independent review, not blocked.** Completed top-level IDs:
1 planning/inspection,2 planning/approved scope (PRIMARY),3 implementation (writer).
Task4 testing/review/acceptance remains pending; implementation delivery is not acceptance.

PRIMARY's explicit Amendment1 authorized ONLY four include-pattern substitutions. Exact
mechanical correction to `ROOT/**/*.lua` completed; no other `.luacheckrc` bytes changed,
and `.luarc.json`/`.stylua.toml` remain byte-identical to A. The failed B candidate/logs/
15non-Lua parser errors remain immutable historical failure evidence, not a hidden rebaseline.

**Final six-group accounting:4/6 PASS (1,2,3,6),2/6 COMPLETE WITH FINDINGS (4,5).** All six
groups covered; no current unexpected failed, incomplete or unrun writer group. **Lint and
style cleanliness both FAIL** on inherited source findings; never report6/6clean PASS.

| Group | Final writer evidence |
| --- | --- |
| 1 PASS | A's unchanged JSON/TOML/settings/37source parse evidence retained; corrected config independently Lua5.1 parse-only checked, exact permitted byte delta/source identities/size coverage revalidated. |
| 2 PASS | All225prior stdin profiles rerun with identical expected exits/codes; **two new real-directory cases**, total227subcases. |
| 3 PASS — prior A | Exact unchanged StyLua config/fixtures and packet identities preserve A's style/parser probes; NOT rerun or attributed as new execution. |
| 4 COMPLETE WITH FINDINGS | Corrected exact full command run ONCE: exit1,2351warnings/0errors across37maintained Lua files only. All warning code/file aggregates equal B's Lua-only warnings; no new/missing warning inventory. Cleanliness FAIL. |
| 5 COMPLETE WITH FINDINGS | Exact full StyLua command run ONCE: exit1,37/37maintained paths nonconforming, no parser errors, empty stderr. Full5481624byte diff retained without rewriting source. Cleanliness FAIL. |
| 6 PASS | All239protected original paths/37Lua and48prior packet files unchanged, AGENTS approved insertion inverse exact, TASKS outside L01 and settled queue preserved, amended contract outside RESULTS preserved, HEAD/index unchanged. Only authorized six-file candidate delta; full original-actual-preimage and amendment-authorized diffs and final hashes frozen. |

The isolated discovery tree contained96files: one byte-exact corrected config, eight valid
root/nested Lua fixtures under all four maintained roots,24invalid non-Lua TOC/image/README/
Python inputs and63invalid Lua under excluded artifact/private/cache/outside-source paths.
Both the **same explicit-four-root command** and a **whole-fixture-root command** selected
exactly the eight intended Lua files, exit0/0warnings/0errors; all87invalid inputs excluded,
all fixture bytes unchanged. No fixture/addon code was executed. This specifically closes
the directory-discovery gap that stdin-only profiles did not cover; it adds two subcases,
not a seventh group or a relaxed standard.

Inspected entrypoints, executed from the repository root:

```sh
python3 artifacts/lua-tooling-l01-2026-12-03/writer-c/checks.py
python3 artifacts/lua-tooling-l01-2026-12-03/writer-c/freeze.py verify
python3 artifacts/lua-tooling-l01-2026-12-03/writer-c/freeze.py final
```

Writer checks exit0; protection/freeze exit0. `checks.py` records230exact command invocations:
one affected config parse,225stdin profiles,two directory cases,and the two exact full
baseline commands. Full argv/cwd/stdin/expected and actual exits/stdout/stderr or raw-output
paths: `writer-c/commands.json`. Complete raw baseline output: `group4-luacheck.stdout.log`,
`group4-luacheck.stderr.log`, `group5-stylua.stdout.log`, `group5-stylua.stderr.log` under
`writer-c/`. Aggregates: `luacheck-summary.json` by warning code/file, `stylua-summary.json`
by nonconforming path, `discovery-summary.json` by selected/excluded fixture and
`final-groups.json` for six-group status/attribution. All under the original L01 artifact root.

Final three-config SHA256:

| Config | SHA256 |
| --- | --- |
| `.luacheckrc` | `1696d4ba464e3d658ac3ad1a69466735bda30b074c4ae2ffd8a846e1b32b4259` |
| `.luarc.json` | `d164779222e77ceb7b557ede5ef46cbdbfaaec1e098ff81594bebb7884566dd6` |
| `.stylua.toml` | `a4e818d19b6bf96192fb4c9fcd59a5f8035bbf8a77ab4b452cb86421e956d841` |

Full six-file final identities and scope/inverse checks: `writer-c/delivery.json`;
candidate byte copies: `writer-c/final-candidate/`; full six-file original working-tree
comparison: `writer-c/actual-preimage.diff`; correction-only authorized-candidate comparison:
`writer-c/authorized-correction.diff`. Original manifest/prewriter plus explicit PRIMARY
amendment—not HEAD-only—are the comparison inputs. No earlier packet/log/diff overwritten.

**Gates remaining at writer stop (now completed below):** independent read-only review, then separate PRIMARY groups1–3/6 final
acceptance; baseline4/5 remain writer-attributed unless actually rerun. LuaLS live NOT RUN
(absent), structural settings evidence separate. No addon executable suite/full runner/native
check, source fix, style migration, installation or Git mutation occurred. Optional denied
installed-tool source read was not retried. No implementation blocker or new design choice;
PRIMARY should report3/4tasks,4/6PASS+2baseline findings and dispatch the frozen review.

### Independent review and PRIMARY acceptance — 2026-12-03

Independent verifier `ses_dc682fe97ffekXFz0pGwzZdFU5`: FULL STATIC PASS, no findings or
required corrections. Reviewed all six delivered files/entire40023-byte actual-preimage
diff, original task/contract+Amendment1, negative probes, real-directory regressions and
attribution/protection. Exact scope at packet `review1/manifest.json`/`report.txt`; manifest
PRIMARY SHA2562793fe1d6f286412cca2f6043fac22f0e29f761b88f9c986b84fae0fa6462bb8.
Reviewer did not execute commands, recompute hashes or retry denied tool-source access.
Platform review N/A for this local static tooling/configuration scope; no CI/cloud/deployment.

Separate PRIMARY final validation: **4/4 groups PASS (1,2,3,6)** on the exact reviewed
three-config/AGENTS bytes. JSON/TOML/settings/source-size checks;38Lua5.1 parse-only
commands;225lint profile inputs plus two actual-directory cases; three StyLua smokes and
one compiler newer-syntax rejection;239protected baseline files/all37maintained Lua,
AGENTS exact inverse, TASKS outside L01/amended contract outside RESULTS and HEAD/index.
Prior writer/packet evidence stayed exact. No addon executable test or native check.

PRIMARY's initial reporting helper stopped after a successful directory command because
its path parser did not strip ANSI colour codes. All264commands executed before that
stop had expected exits; the original helper/results are retained under `primary/`.
The inspected `primary/resume.py` parsed saved output correctly, ran ONLY the remaining
whole-fixture-directory/style/compiler/protection commands and retained prior results
with explicit attribution. No completed check repeated or source/config change made for
that bookkeeping issue. Final `primary/resume1/acceptance-checks.json` and `results.json`
reference the original `primary/results.json`; pre-acceptance document state retained in
`primary/pre-acceptance/`. Both helper invocations/stop and resumption are PRIMARY results,
not independent reviewer execution.

**Acceptance decision:** six-file Lua tooling/instruction configuration is locally accepted.
This does not certify a clean existing codebase: writer groups4/5 retain2351warnings and
37nonconforming paths, cleanlinessFAIL, not rerun/reattributed by PRIMARY. Group2 protects
undefined globals and scoped API/saved/slash writes; it is not a WoW SDK/type-safety proof.
LuaLS live diagnostics remain NOT RUN because the server is absent. Optional denied source
inspection remains denied/unretried. Any inherited-warning cleanup, formatting migration,
server installation, addon execution or Git/publication work requires its own scope.
<!-- L01_RESULTS_END -->
