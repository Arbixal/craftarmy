# Test categorisation and current validation coverage

## Authority and status

The user approved the10-file categorisation/current-gate checkpoint. [TR03](../../TASKS.md#tr03--test-categorisation-and-current-validation-gates)
is the active executable contract; [PLAN D13](../../PLAN.md#d13--meaningful-efficient-tests-through-one-maintained-runner-)
records settled direction. This document distinguishes implemented profile behavior from
proposed future case splits. No legacy workload is moved to extended merely because slow.

## Current versus historical coverage map

### Reading this map

STATIC inventory approved at TR03 piece2; **C01–C13 implemented at bounded3A**, with
27/27focused regression methods and209attributable negative fixture outcomes passing after
the separately user-approved, PRIMARY-performed four-backtick formatting exception. Actual
current checker exits0 with0findings at that checkpoint; prior two-C12FAIL evidence remains
below. Bounded3B implements schema3/current-historical profile wiring, not category promotion.
The tables remain the approved replacement contract. `D` means
the existing, unchanged `tools/check_diagnostics.py`; `G` means retained runtime behavior in
the existing `tests/guide_probe.lua` host entrypoint. `H` means frozen context proof, not a
current regression. Source citations are repository-relative `path:lines` at this checkpoint.
No failed current predicate becomes historical merely because it fails.

Exactly `tools/check_dashboard.py`, `tools/check_guide_probe.py` and
`tests/interface_metadata.py` are visible, execution-prohibited
`historical_snapshot` entries after piece3B. Their source bytes are preserved; none is executed
by the runner. Other structural checks remain
current. Full/integration plans must retain all17legacy Lua entrypoints and3migrated host
suites; retained runtime coverage here describes source intent, not newly observed PASS.

### Accepted current contracts, independently specified

These are explicit expectations, not values to derive from the candidate being checked:

| Addon | Metadata and exact ordered Lua entries | Current owner |
| --- | --- | --- |
| CraftArmy | First single `## Interface: 120107`; Version `0.2.0-mvp`; nonempty Title; sole SavedVariables `CraftArmyDB`; no Dependencies/RequiredDeps/OptionalDeps/LoadWith, additional saved-variable declarations or placeholders. Order: Core, Storage, Data, Knowledge, Collectors, KnowledgeCheck, Details, ViewModel, Dashboard, SelfTests, Commands. | C02–C05; source `CraftArmy/CraftArmy.toc:1–16`, old dashboard checker:11–17,50–76. SelfTests remains packaged **now**; its later removal requires separate scope. |
| Diagnostics | First single `## Interface: 120107`; Version `0.1.1-diagnostic`; nonempty Title; sole SavedVariables `CraftArmyDiagnosticsDB`; no dependency/loading directives, extra saved-variable declarations or placeholders. Order: Core, Probes, SelfTests, Commands. | D for existing required/order/metadata/DB checks; C02 for exact current first header, C03 for accepted version and C04 for stronger no-follow safety. Source `CraftArmy_Diagnostics/CraftArmy_Diagnostics.toc:1–11`; D:19–69. |
| GuideProbe | Exactly Interface `120107`, Title `CraftArmy Guide Probe (Development Only)`, Version `0.1.2-dev`, Notes `Development-only manual read-only, session-only probe; excluded from production release archives.`, X-CraftArmy-DevelopmentOnly `1`; no other metadata/persistence/dependencies/loading directives. Order: Core, Capture, SelfTests, Commands. | C02–C05; source `CraftArmy_GuideProbe/CraftArmy_GuideProbe.toc:1–10`, old probe checker:272–287. |

All names above have `.lua` suffixes. GuideProbe report provenance must contain the one
declared `probeVersion = "0.1.2-dev"`, matching this explicit version contract, not a candidate
value used as its own oracle (`CraftArmy_GuideProbe/Capture.lua`, old probe checker:290–291).

### Current predicate and proposed negative-case inventory

Each negative must assert an attributable finding/non-success, not merely that some other
stale historical check failed. Positive fixtures must author the accepted contracts above
independently. Tests use private temporary fixtures, not edits to the repository, Git state,
old checker execution, snapshot substitution or private Lua binding extraction.

| ID | Every current predicate covered; original source | Proposed normal replacement and meaningful negative cases |
| --- | --- | --- |
| C01 | Required file existence: dashboard:14–17,44–49; probe OWNED/IF01 extras/TASKS:17–20,36,252–268. | Current checker verifies safe regular-file presence for the still-required manifests, host entrypoints, checker sources and named docs (including existence, not body/hash certification, of historical evidence docs). D retains its9required paths. Historical3sources remain present/visible, never executable via runner. Remove each required path; replace file/parent with symlink or directory; unreadable file. Missing TOC produces a finding without attempting later unsafe reads. |
| C02 | Exact single first current Interface on all3TOCs: probe:82–83,269–271; dashboard:66–68; interface_metadata:101–126,213–221. | Current checker checks raw first-line bytes `## Interface: 120107\n` and exactly one Interface declaration, with no historical reconstruction. For **each** TOC: missing, old120105, wrong120106, duplicate current, duplicate old, not-first/comment prefix, malformed missing space; also invalid UTF-8/CR/BOM/no final newline must not evade the header/content checks. D's six-digit test alone is insufficient. |
| C03 | Malformed/duplicate metadata; exact accepted versions, dashboard Interface/DB, nonempty Title, GuideProbe exact metadata: dashboard:50–76; probe:272–287; interface_metadata version drift:128–141. | Current checker for dashboard/GuideProbe and accepted Diagnostics version/header supplement; leave D's generic metadata checks unchanged. Mutate every specified value; empty Title; missing colon; duplicate any key (including same-value duplicate); unknown GuideProbe key. Do not treat “header valid” as metadata valid. |
| C04 | Exact order, no duplicate or unsafe/missing entries: dashboard:59–65; probe:281–287; interface_metadata load-order drift:128–141. `local_path`:56–64 also expresses genuine containment safety. | Current checker validates manifests without following file **or ancestor** symlinks; D continues existing Diagnostics order/containment checks, supplemented by common no-follow protection. For each manifest: swap entries, omit/add/duplicate, nonexistent entry, absolute path, `..`, backslash traversal, symlink file and parent, nonregular target. Assert no external-target content read; safe path normalization must not bypass the exact manifest. |
| C05 | Sole permitted DB and no dependencies/loading/placeholder declarations: dashboard:66–76; probe:283–287. | Current checker dashboard/GuideProbe; D:48–60 retains Diagnostics. Mutate DB; add SavedVariablesPerCharacter/extra SavedVariables key; add each Dependencies/RequiredDeps/OptionalDeps/LoadWith; GuideProbe persistence declaration; placeholder `@TOKEN@`, TODO/TBD/PLACEHOLDER or angle-bracket placeholder. GuideProbe exact metadata also rejects any added directive. |
| C06 | Production DB naming consistency, excluding fixture sentinels: dashboard:77–83. | Current checker retains the **naming-only** scan of ten production Lua files, excluding SelfTests, expecting exactly `CraftArmyDB`. Wrong/additional DB identifier or removing all expected references fails; a fixture-only sentinel in SelfTests does not fail. D:61–69 independently retains Diagnostics naming consistency. Neither regex proves global/data-flow or absence of all possible writes. |
| C07 | GuideProbe file hygiene and private/runtime path disclosure: probe:252–267; no-follow early return:267–268. | Keep UTF-8, single final newline, no CR/NUL/trailing whitespace on maintained GuideProbe TOC/4Lua, host and validation doc, plus TASKS; negative each defect and safe-read error. Keep private absolute/runtime-path rejection on those named files other than TASKS; negative home/Users, Windows and account/SavedVariables path forms. Historical3sources/compatibility report are preserved bytes, not newly content-certified (H03); C01 retains presence. The old TASKS **GP01-run-state-only** privacy slice is H03; do not invent a new marker extraction or claim a blanket whole-TASKS privacy audit. Shared runner input policy still excludes private inputs. |
| C08 | GuideProbe report version provenance: probe:290–291. | Current checker declaration-level scan only (not Lua parsing): missing, wrong or duplicate provenance assignment fails; changing TOC and report together to an unapproved version fails independently. G10 additionally retains runtime export/controller version assertions. |
| C09 | No development addon references from production TOCs: probe:325–330. | Current checker safely inventories Git-visible maintained production `CraftArmy*/*.toc` inputs, excluding the two development addons. Inject GuideProbe or Diagnostics reference, including case variants; unsafe/unreadable discovered current TOC fails. This is source isolation, not archive inspection. No ignored/private recursive content read. |
| C10 | GuideProbe directory contents exactly TOC+4Lua; runtime no production/Diagnostics DB, loadfile/dofile/require/loadstring/io./os. references: probe:331–337. | Current checker retains closed directory-name inventory and scan of Core/Capture/Commands (not host/selftest imports). Add unexpected file/directory or symlink; inject each forbidden token; replace runtime source with symlink/unreadable content. G11 retains injected load-time/no-side-effect behavior, but is not a substitute for this structural isolation check. |
| C11 | Operational development/native/release warnings: probe:338–341. | Current checker on allowlisted `docs/guides/guide-probe-validation.md`: retain DEVELOPMENT ONLY, excluded from production release archives, No release archive, UNVERIFIED, installation, native warnings. Remove each warning individually; missing/unsafe/unreadable document fails. Presence is documentation consistency, **not** installation permission, native acceptance or proof an archive is absent. |
| C12 | Local-link existence/containment and local anchors; headings, duplicate-heading suffixes and explicit HTML id/name: dashboard:20–29,95–108. | Current checker uses the exact11document allowlist in TR03 and shared maintained runner policy. Positive same-file/cross-file/percent-encoded links, duplicate-heading anchors and explicit HTML anchors; negatives missing allowed source/target, missing anchor, traversal, symlink file/parent, invalid UTF-8/read error. External URL is not fetched. Excluded private/ignored/evidence target and non-Markdown fragment is explicitly unverified with reason, never universal link PASS. A safe maintained current link failure remains failure. |
| C13 | Interface metadata positive checks: interface_metadata:97–109; mixed non-header drift:128–141. | C01–C08 plus D replace current structural invocations and explicit accepted metadata/order contracts. New tests call current definitions only. A harmless extra dashboard/Diagnostics TOC comment is **not** a historical hash failure if current syntax/metadata/order/hygiene hold. GuideProbe retains its old closed parsed content: an unexpected nonempty comment/text line is rejected as an extra manifest entry (:281–287), not merely by hash. Duplicate/extra executable entry or metadata is rejected everywhere. Exact inverse header transition and any-byte/hash drift remain H05, not a live “all bytes immutable” rule. |

C07's original checked file set was GuideProbe TOC/Core/Capture/SelfTests/Commands,
`tests/guide_probe.lua`, `tools/check_guide_probe.py`,
`docs/guides/guide-probe-validation.md`, `tests/interface_metadata.py`,
`docs/compatibility/interface-120107.md`, and `TASKS.md`. The two historical validator sources
in that set and the IF01 report remain under actual-baseline preservation, not fresh body
lint/link/hash acceptance by the current checker. This is the frozen-file portion of H03,
not an exemption for maintained runtime/doc defects. Historical source presence does not
authorize executing it. Evidence-document existence in C01 does not authorize reading its
immutable body for link or hash recertification. No complete secret scan is promised.

The11current link-source documents are PLAN, TASKS, root README, AGENTS, docs/testing,
tools/README, docs/dashboard/README, docs/dashboard/schema, docs/diagnostics/README,
docs/guides/guide-probe-validation, and this document, each with `.md` suffix. The list is a
contract description here; implementation keeps its executable policy in the shared runner,
not independent inventories. Sources are not recursively expanded through their targets.
Safe Git-visible maintained Markdown targets may be checked without making them additional
link sources. Immutable reports/ignored/private targets are not content-read. Unknown/new
Markdown is nonruntime but not automatically link-certified. Instruction/workflow changes
still block before docs-only selection. Documentation-only selection must explain no addon
runtime evidence; this is a deliberate bounded replacement for the old unbounded `rglob`,
not recertification of every historical document.

### Source-sensitive runtime predicates: retained behavior, not token parity

All `G` rows are **implemented existing host protections, statically located; NOT RUN here**.
They remain normal integration in TR03. Citations below are to
`CraftArmy_GuideProbe/SelfTests.lua` unless noted. The host actually loads Core/Capture/
SelfTests/Commands and drains `NS.NewSelfTests()` (`tests/guide_probe.lua:43–75`); these are
behavior assertions, not proposed new substring/private-binding tests. They are mocked/local
tests, never evidence of Retail API availability or native timing. Original byte identities
and counts414/766/793 are H04/H05, not the behavioral oracle.

| ID | Old probe checker predicate | Retained meaningful cases and observed-property oracle |
| --- | --- | --- |
| G01 | `if fields > 500`, `if bytes > 64512`:292–293; reserve12fields/1024bytes inside512fields/65536bytes export envelope. | `exact field budget reserves the attempt envelope`:1883 onward; B1 `501model fields fail while 500 still fit reserved12`:2656–2680; `exact64512byte retained model remains bounded after worst request failure`:3327 onward; C1 shared synthetic quotas:4085–4167 cover field500/501, byte64512/64513. Assert completion at allowed boundary, incomplete on overrun, bounded envelope and prior successful model retained. |
| G02 | Counters apiReads/projections/listSteps/encodedNodes; phases orders_scan/orders_project/publish:294–296. | B1 independent read/projection/list/encoded count formulas:2510–2547; every-frame/phase quantum and single resume for context/recipe/inventory/orders:2551–2585; oversized projection stops in orders_project before encoding:2587–2605; failure phase/counters:3028 onward and retirement diagnostics:3080 onward. Successful controller capture reaches publish; failing cases assert actual phase/work rather than source token presence. |
| G03 | Exact ascending29 CANDIDATES equal C1_IDS and G03 table:297–301. | Independent29-ID oracle:3463–3493; `C1 fixed page identity/order/quantum`:3570–3651 covers all8pages and compares actual recipeIDs/API-read IDs against independent slices, including final one-row page. Wrong/missing/reordered/duplicated candidate changes fail these behaviors. Equality to frozen G03 **document bytes/table** is H02; the current fixed catalogue behavior is not historical. |
| G04 | Integer catalogue page1..8; inventoryVersion1/page/pageCount8/candidateTotal29; `(page-1)*4+1` and min(first+3,#CANDIDATES):302–305. | Same all8page cases assert page, inventoryVersion, pageCount, candidateTotal, start/end, row/read order, max4rows and final page; strict controller invalid pages:4327–4376; all valid pages:4377–4391. No inference from localized recipe names. |
| G05 | `curated candidates; not exhaustive`; processedCount increment:305. | All8page cases:3600–3651 assert literal coverage warning, `processedCount == requestedCount == #rows`, attempted/read counters, bounded per-Step work and completion. This protects published meaning, not the particular increment expression. |
| G06 | relativeDifficulty/sourceType/categoryID optional fields and difficulty integer0..3:306–307. | C1 optional difficulty/source/category cases:3708–3815; catalogue integer bounds:4170–4190. Valid values are observed; missing, invalid/fractional/negative, out-of-range difficulty and provider error remain truthful unknown/error rather than invented values. |
| G07 | Shared `frameReads >= 1`, `frameLocal >= 8`, `units >= 512`:308. | B1 per-frame actual-read/resume/work assertions:2510–2585; deterministic512/513 scheduled-frame boundary:2607–2654. C1 all8page quantum:3570–3651 and shared quota cases:4085–4167 assert no reset between phases, <=1API read and <=8local work per frame, completion/retention at exact frame boundary. |
| G08 | Callback elapsed threshold `value - j.frameStart > 100`:308. | B1/C1 slow/backward/unavailable-clock failures preserve prior capture; C1 pre-read context-secret qualification:4290–4323 refuses slow reads before later API calls; catalogue final UI progress slow:4544–4579; C1-R1 slow frame-combat/preflight-detach/preflight-combat × requests × profile/precise clocks:4584 onward, including `s.clock + 101` fault. Existing precise fallback/idle-gap case:1079 onward distinguishes callback work from idle time. These are injected-clock semantics, not native100ms performance acceptance. |
| G09 | `catalogue <1..8>` help and bounded parser/controller branch:311–313. | Rejected commands:4327–4376 include aliases, casing, missing/all/zero/9/negative/fraction/exponent/hex/huge/long/extra arguments and invalid inventory/recipe forms; assert no UI, factory or capture. All valid pages and help/open/no-capture:4377–4407; stale callbacks/latest owner:4444 onward. Equivalent parser refactoring need not preserve token text. |
| G10 | Export provenance behavior underlying declaration check:290–291. | Controller catalogue normalized export/provenance:4408–4443 asserts `probeVersion=0.1.2-dev`, version/header/page identity and no private error payload; C08 remains the separate structural declaration check. |
| G11 | Runtime meaning behind source isolation:325–337. | Host load-time traps for native APIs, production/Diagnostics DB and other-addon tables: `tests/guide_probe.lua:3–60`; catalogue forbidden API traps:3494–3568 and `s.forbidden==0` in all8page cases; controller invalid-command no-call assertions:4327–4376. C09/C10 still retain the source-level forbidden import/persistence and production-TOC checks; runtime fakes cannot certify arbitrary dynamic data flow or release packaging. |

### Frozen context proofs kept historical

| ID | Original predicates (complete context groups) | Why historical; retained limit/current counterpart |
| --- | --- | --- |
| H01 | Dashboard diagnostic reconstruction helper:32–39; evidence hash-list length8/latest reviewed hash selection and normalized hash equality:84–94. | Proves one old reviewed diagnostic packet after a narrowly allowed Interface transition, not current Diagnostics correctness. Preserve source/evidence; D and C01–C06 cover current packaging/naming/header. Do not rewrite baseline hashes to make current validation green. |
| H02 | Probe constants/IF01 exact transitions:21–49; baseline_digest:74–79; Git-index/header/checksum/version/stage/path/ref parser:86–131; frozen-ignore/untracked name parser:134–183; contracts/marker/body/outside-state/sixJSON/G02/G03 hashes and locations:188–219; baseline identity/normalization/manifest, exact tracked/untracked227protected set, HEAD/index and explicit hashes:220–251. | All are old GP01/IF01 task-context and byte-identity proofs, including parser restrictions needed for that frozen comparison. They must not constrain today's task layout or authorize reading old/private/denied inputs. Current runner separately preserves accepted dirty-baseline snapshots, safe additive selection and protection; it does not revive this old index parser. C03/C04/G03 preserve actual metadata/containment/catalogue behavior. |
| H03 | Probe OWNED/extras exact **old ownership** manifest, frozen historical source/report hygiene and GP01 TASKS run-state extraction/privacy:17–20,36,236–237,252–266. | Historical ownership/marker boundaries are not today's authorization. C01/C07 retain applicable presence and maintained-file hygiene/private-path checks; immutable checker/report bytes remain baseline-protected rather than body-read for recertification. TASKS GP01-only slice and old frozen whole-task permission remain historical. No generic marker/hash exemptions, new private reads or whole-TASKS privacy claim. |
| H04 | Probe original414fixture reconstruction, necessary old version-expectation reversal and reviewed766 additive-only fixture hash:314–324. | Protects original fixture bytes in that task, not a meaningful current API/behavior acceptance criterion. Sources stay unchanged; G01–G11 and complete retained GuideProbe host execution remain real protection. |
| H05 | Interface_metadata TOC/hash transition constants:20–36; original19Lua/fixture hashes and exact transition/extra/protected/contract constants:74–96; raw/new and inverse-old TOC hashes:101–109; arbitrary extra-byte hash drift:128–141; Diagnostic historical reconstruction/raw-other-path tests:144–172; path/hash exemption/no-cross-path/raw-stays-raw matrices:174–200; all-runtime-byte immutability mutations:202–210; outside-IF01-state TASKS hash:224–230. | Exact header-only transition and exemption integrity prove IF01's frozen context. Preserve, do not execute/rebaseline as current regressions. C02/C03/C04/C13 replace actual header/version/order checks, including GuideProbe's closed parsed content; D remains current. Snapshot safety for today's candidate belongs to the maintained runner, with raw identities, not IF01 hash substitutions. |

Historical entries must explain these limits and replacements in schema3 plans/reports, have
no execution readiness, and reject direct or injected command execution intrinsically. Only
these3known paths may be historical; another catalog path cannot opt out by relabelling.
Genuine missing/unmapped/current failing inputs must still block/fail. These runner rules
are implemented/tested in piece3B; this static inventory alone was not execution evidence.

## Proposed behavior categories and mandatory triggers

### Status and classification rules

**Implemented now:** all17legacy entrypoints are normal integration commands, with existing
extended-risk overlap; host `unit.capabilities` and `unit.enchants` are unit, and
`integration.cooking` is normal integration. Existing runner regression tests are normal
tooling integration. Bounded3B replaces historical command selection with current checks and
separate visible nonexecuted snapshot context. No case classification below changes selection
or reduces legacy/runtime coverage now.

**Proposed later:** U = isolated deterministic unit behavior with minimal fresh fixtures;
N = normal cross-module/lifecycle integration, including focused negative, failure, data-safety
and ownership cases; E = extended exhaustive Cartesian, growth/mileage and instrumented-cost
matrices. E supplements N; it never substitutes for a normal failure/ownership invariant.
Every distinct predicate/fault domain needs a normal representative (often a complete small
unit table), not one happy-path case. No arbitrary sampling of size/throw/action combinations
is approved. A later split needs a case-level replacement map, independent coverage/fault
review, explicit scope and primary acceptance before any move/retirement. Existing private
hooks/source extraction are migration liabilities, not permission to copy that design.

### Startup recovery first

Source: `tests/startup_recovery.lua`. All rows below are existing source behavior, currently
one unchanged normal integration entrypoint. **U/N/E allocation is PROPOSED, none split.**

| Group/source | Proposed U/N behavior and reason | Proposed E remainder and mandatory trigger |
| --- | --- | --- |
| S01 factory/harness:1–351 | N: genuine production identities, rich rendered recovery, saved-root/fresh/options/token immutability and zero collection acquisition; retain one meaningful full path for each distinct native failure behavior. U only for genuine reusable pure predicates if separately scoped production extraction is justified; no new private hooks. | E: paired48/96rich fixtures and debug-hook operation accounting. Mandatory on dashboard recovery/viewport/build ownership and fixture/harness changes; not removable as “setup only.” |
| S02 recovery:352–406 | N: throw/persistent/stale/deferred completed-native failures arm one next-frame recovery, consume once, enter ordinary Refresh/StartBuild, permanently retire native, migrate same widgets, match declined-native legacy output including tooltips/selection/decorations; no repeated automatic retry and no saved-data writes/acquisition. | E: complete4variants×2rich sizes and300hooked idle frames. Mandatory on recovery ticket, native retirement/migration, scheduling, rendering or collector handoff changes. |
| S03 controls:407–425 | N: healthy native and setup-decline must not arm recovery; legacy remains usable and native enabled only when appropriate. Distinguishes nonfailure from completed runtime failure. | E: paired sizes/operation budgets. Mandatory on native setup/admission/retirement and fallback selection changes. |
| S04 fail-closed:432–453 | N: incomplete publication, failed migration and invalid source cannot arm; pending-migration/dirty/unsafe pool remains contained; invalid source is not usable zero observations. Each distinct rejection remains normal. | E: repeated rich permutations, not loss of a distinct rejection condition. Mandatory on pending publication, migration containment, source validation and ticket-arm conditions. |
| S05 unsafe/manual retention/earlier hover:454–504 | N: native failure during ordinary historical retention cannot arm; genuine source-revision rejection is not native capability failure; earlier completed hover permits recovery; an explicit pending ordinary build cancels ticket and receives no duplicate automatic job. Safety and lifecycle distinction are normal requirements. | E: cross-product rich hover/size instrumentation. Mandatory on source safety predicates, hover lifecycle, retention and scheduler changes. |
| S06 cancellations:506–677 | U candidate: full cheap owner/identity invalidation table if accessible through real scoped code. N: production ticket cancellation for Refresh, Retain, StopBuild, DropCompleted, hide, db/fresh/serial/revision, options reference/value/GUID, rows/completed/context, viewport/roster/frame, scroll-request/offset/write-epoch, wrapped Refresh/StartBuild and combat. Assert no old Refresh/Build/wrapper execution and saved state unchanged. Every listed cause stays protected in normal, not just one example. | E: full rich/instrumented expansion of cancellation table. Mandatory on any captured ticket field, lifecycle entrypoint, context/option validation or public method identity changes. |
| S07 source token:679–696 | N: actual source revision/token changes cancel old recovery while preserving deliberate new saved observations/tokens. A reference-only check is insufficient. | E: repeated multi-record/size source mutation combinations. Mandatory on Storage.Apply/Revision/Token, db ownership and ticket validation. |
| S08 consumed failed rebuild/manual recovery:698–763 | N: clock refusal, scheduler throw and legacy-paint throw consume at most once; remain retained/action-gated where required; no retry revival; explicit subsequent safe refresh works. Keep all3fault mechanisms normal. | E: idle300instrumentation and cross-size repeated failures. Mandatory on clocks, build scheduling, paint error paths and manual recovery. |
| S09 admission clock:765–848 | U candidate: complete13-mode table nil/missing/throw/NaN/+Inf/-Inf/negative/fraction/false/string/table/zero/integer. N: one protected admission read, invalid stays retained/gated without Refresh/Build; zero and valid integer enter ordinary source build; no idle retry, manual refresh works. | E: full13×2rich sizes and idle instrumentation. Mandatory on Core numeric/integer checks, controller Now and recovery admission; normal numeric negatives must not move to E. |
| S10 later clock loss:849–879 | N: valid admission followed by lost build clock still produces truthful observed-only cells, no cyan estimate, no renewed automatic ticket; explicit recovery stays safe. Admission and source-build clock policies are distinct. | E: paired sizes and repeated later-clock timing boundaries. Mandatory on clock policy, estimate provenance and build/recovery timing. |
| S11 consume reentry:881–981 | N: ticket consumed **before** external validation callback; stale outer continuation may not refresh or overwrite newer rows/completed/job/presentation/retention/offset/selection/hover. Cover each8callback classes and each6new-owner action plus throw safety at behavior level. | E: exact8boundaries (visibility/combat/Check/Revision/flatEqual/matches/clock callback/clock validation) ×2throw modes×6actions (job/source/paint/retain/hover/input), currently96rich cases. Mandatory on callback order, validation, publication, clock or any owner/version capture. Later review must approve decomposition, not silently sample this matrix. |
| S12 A2 late in-place drift:983–1237 | N: same-reference source content/raw options can invalidate recovery despite unchanged cheap owner; preserve new observations; revoke once without collection/UI acquisition. Separate normal cases for source/options/context-options drift, actual Now source/raw-option mutation, reader replacement and false/number/table/metatable-indexed nonboolean raw options. | E: late drift2sizes×4boundaries×3modes×2throw modes; actual-Now2sizes×2modes×2throw; replaced-reader2×2; raw-option2sizes×6mutations. Mandatory on Storage.Check/Revision, flat equality/matching, option normalization/raw access, Now replacement and post-callback revalidation. |

The S11 body explicitly captures state **after** reentrant newer work and compares the old
continuation against that saved state (`:948–977`). S12 intentionally keeps cheap owner
references/epochs unchanged (`:983–1019`); it is not redundant with S06 reference cancellation.
Thus ownership failure and same-reference drift cannot be collapsed into only a successful
recovery test. The current harness extracts legacy helper source, walks private upvalues and
uses debug call hooks (`:15–67`, `:315–347`); a future fast split may need separately approved
production extraction. No such architectural choice or API addition is made here.

### Other retained behavior families

For each row, U/N/E is a **future proposal**, except the explicitly implemented TR02 host
categories and existing tooling integration. All named legacy suites stay normal in TR03.
Triggers are mandatory when selecting the proposed E coverage in a later split, including
changes to the relevant fixtures/clock helpers themselves and transitive dependents in the
reviewed catalog. They do not weaken today's existing extended-risk map.

| Family and source anchors | Proposed U / N (reason) | Proposed E and mandatory risk trigger |
| --- | --- | --- |
| Saved data, numbers, knowledge, collection and account view: `CraftArmy/SelfTests.lua:397–463,785,1530–1777` and remaining named cases; host `tests/dashboard.lua:1–27`, K6 finite supplement:29 onward | U: finite/integer/copy rejection, traversal/cycle bounds, applicability, graph/currency arithmetic, typed sort/filter and observation distinctions. N: both storage facades, atomic schema migration/retirement/relearn, failed scan preserves old values, exact identities/no actions, view/provenance/commands/hover integration. Keep unknown/zero/N/A, historical/current and estimates distinct. | E: full hostile saved graphs/alias bounds, multi-character growth, all-node graph permutations and instrumented scheduling. Mandatory on Core/Storage/Data/Knowledge/Collectors/ViewModel/Commands and shared fixture changes; current `saved_data`, `view_cache`, `profession_evidence` risks remain. |
| Display cache `tests/display_cache.lua:14–468` | U: complete keys/invalidation, exact-time projections and selection/filter equivalence. N: actual iterator/template reuse, detached return mutation, per-profession invalidation, stale callback owner refusal, failed build never publishes. | E: full48/96growth, LRU/oversize/accounting,128merge operations/Step and debug-instrumented clock/work matrices. Mandatory on ViewModel cache keys/accounting, Storage revisions, iterator ownership or projection timing. |
| Render transactions/diff `tests/render_transactions.lua:75–453`, `tests/render_diff.lua:60–460` | U: method/function/scalar tuple identity, arity/nil/false, aliases, success-only reuse, excluded/unsupported setter behavior. N: real physical-widget positive→unknown/N/A clearing, direct-versus-fast visual/tooltip parity; changed/throwing setter invalidates; stale callback cannot borrow/write owner. | E: rich48/96 cold/warm/recycle permutations, ledger bounds, operation budgets and all publication/reentry boundaries. Mandatory on Dashboard ready permits, write/render epochs, setter ledger, widget recycling or ViewModel source ownership. |
| Native viewport `tests/native_viewport.lua:182–748` | U: row geometry/clamps/destination arithmetic. N: real wheel/drag callbacks, overlap-binding identity, setup failure fallback, runtime retirement migrates same frames, timer/pending observed-only rendering, callback ownership and explicit hover/action safety. | E: all13profession/large-account geometry, cold/warm48/96budgets, every method/readback failure, burst/reentry cross-products. Mandatory on viewport setup/retirement, pool bindings, wheel/drag/timer scheduler or capability gates. |
| Scroll `tests/scroll_performance.lua:103–419` | U: scalar evidence eligibility, rounding/clamping. N: coalesced latest request, wheel cancels drag, same-time direct parity, no estimate/filter/data mutations, pending/failed evidence release, timer/scroll coordination. | E:1000unchanged offsets,48/96size invariance, heavy-copy/duplicate-check fault counts and mileage. Mandatory on ready qualification, row evidence, rendering, scroll scheduling or clock/estimate invalidation. |
| Legacy ready scroll `tests/legacy_ready_scroll.lua:450–749` | U: request/clamp state transitions if genuinely isolated. N: legacy and fallback coalescing, native control unaffected, cancellation/reentry latest owner, unavailable/unsafe handling and direct visual parity. | E: full cold/warm/burst/drag matrices, size invariance and instrumentation. Mandatory on Dashboard legacy/fallback permits, native migration, input epochs, shared scheduler or render changes. |
| Setter allocation `tests/setter_allocation.lua:215–706` | U: whitelist/arity/function identity, nil shadow/aliases/all returns and invalid-tail behavior. N: actual same-paint helper/replacement/reentry, throwing setters, fresh-map ownership and rebuild recovery; native/nonready/direct/timer paths must remain outside helper. | E: constructor budgets by path×size×moves, flat allocation/mileage and all whitelist/alias combinations. Mandatory on helper interning, tuple cache, physical ownership, public method wrapping or allocation strategy. |
| Refresh continuity `tests/refresh_continuity.lua:425–894` | U: continuity/provenance eligibility including zero/full/invalid-rate/future/missing clocks. N: pending dot persistence, retained historical controls, every option/GUID/source rejection, unsafe/combat revocation, no fabricated estimate, successful/failed rebuild and same-reference drift. | E: every callback order/size/reused-widget/context-option matrix. Mandatory on collection events, pending retention, controller/clock/source identity or observed/estimated paint semantics. |
| Collection continuity `tests/collection_continuity.lua:103–323` | U: renewal/provenance field decisions. N: actual queued Scan before/after frame, coalescing, successful observation handoff, failed/unsafe/unscheduled scan grants no record, no acquisition/mutation, replacement frozen through successor. | E: full two-order×multiple scans×rich account and operation-count matrices. Mandatory on Collectors/Commands scheduling, token/freshness handoff, Scan/Expire ordering or shared paint clocks. |
| FontString continuity `tests/fontstring_continuity.lua:21–261` | U: no-text versus intentional-empty type contract. N: actual icon-only/blank Tool/accessory labels, throwing/invalid GetText revokes, nil-return reentry protects newer owner, actual closed-profession Scan/request/success handoffs. | E: mixed46character/gear permutations and bounded-validation/acquisition instrumentation. Mandatory on text getter contract, blank icon paints, retention/reentry or requested scan handoff. |
| Profession expansion `tests/profession_expansion.lua:295–1452` | U: exact immutable registry/capabilities, roster holes, applicability/N/A and typed keys. N: both schemas/facades, secondary API skip, history preserved under N/A, report cancellation/error, source race/async tokens, reused widgets and Shift history. | E: mixed46/100/200growth, all roles/filters/grouping, staged graph/report and pending-tree matrices. Mandatory on Data applicability, Knowledge evidence, Collectors, Storage schema, ViewModel filtering or Details/UI reuse. |
| Profession completion `tests/profession_completion.lua:473–987` | U: seven stat keys, Deftness/category and enchant eligibility, exact N/A capabilities. N: secondary currency calls skipped, both facades/history, reused Moxie widgets clear old gathering paint, stable identity despite swapped names/order, unknown/loading/replaced-item guards. | E: full9gathering colors/palette/category/schema/reused-widget permutations. Mandatory on profession capabilities, stat/enchant identity mapping, source attribution or N/A presentation. |
| Gathering activation `tests/gathering_activation.lua:45–1440` | U: exact catalogues/IDs, graph/rank/currency eligibility and Finesse/Perception tool metadata rejection. N: full native graph projection, both facades and reopen, failed read preserves independent observations, unspent separate from Skill/Knowledge, staged/ambiguous/context safeguards and reused-widget hover truth. | E: complete36path/9tree permutations, every graph/currency failure and mixed46growth/workload matrices. Mandatory on Data/Knowledge/KnowledgeCheck/Details, collection graph/currency reconciliation, Tool attribution or schema/presentation changes. |
| Diagnostics `tests/run.lua:1–15`, `CraftArmy_Diagnostics/SelfTests.lua:135–626` | U candidate: observed/unknown/error, clean/escape/serialize, bounded fields/bytes and primitive filtering. N: last success, per-character/reload storage, own-context/slot/staged guards, exact currency attribution, Warband opt-in, no Auctionator actions/live fallback, late-node visibility and truthful incomplete graphs. Leave module selftests intact under PLAN D13. | E: full72node/four-tab round-robin, late-path and byte/field/path/list/tab exhaustion matrices. Mandatory on Diagnostics Core/Probes/SelfTests/Commands, serializer/privacy whitelist or bounds/traversal. Current `diagnostics_bounds` remains. |
| GuideProbe `tests/guide_probe.lua:1–75`, `CraftArmy_GuideProbe/SelfTests.lua:454–1360,1883,2510–2680,3463–4641` and remaining cases | U candidate: strict grammar, primitive validity/escape/quota arithmetic. N: G01–G11 focused boundaries, prior-success retention, closed/unknown context, secret safety, Warband opt-in, atomic publish/controller/latest-owner/no side effects. Leave development selftests intact. | E: every-yield invalidation, full counter×callback×action and all-page×fault/clock/controller matrices. Mandatory on probe Core/Capture/Commands/SelfTests, schema, candidates, per-frame/bounds/secret/time provider or host fixture. Current `probe_bounds` remains. |
| TR02 migrated host suites `tests/unit/test_profession_capabilities.lua`, `tests/unit/test_item_enchants.lua`, `tests/integration/test_cooking_enchant.lua` | **Implemented:** unit.capabilities/unit.enchants U; integration.cooking N. Exact capability/identity negatives and all12retired Cooking behavior families remain mapped in accepted TR02 report. No Cooking restoration or further retirement. | Existing profession-evidence extended overlap unchanged. Mandatory on Data, Core/Collectors enchant eligibility and integration dependencies. No newly proposed move of these accepted suites. |
| Tooling/current structure `tests/test_validation_runner.py`, `tools/run_validation.py`, new current checker/tests | Existing runner safety N; proposed C01–C13 checker regression N and pure helper tables U where useful. Normal must include additive dependency selection/unmapped blocking, docs/static-only distinction, exact historical3guards, failure/empty/drift/retirement behavior, no-follow/privacy, cleanup/signals and exclusive evidence. | No move of safety tests solely for speed. Stress repetitions/fanout may later be E **in addition** to normal faults. Mandatory on runner/catalog/dispatcher/vendor/config/input policy and shared document/checker policy; current `tooling_safety` remains. |

The existing trigger map is `tests/validation_catalog.json:64–72`. In particular startup is
already required by `display_ownership` and `collection_continuity`; mapped Core/Storage and
ViewModel risks remain required for their existing suites. Proposed finer triggers above
are not a catalog edit or a new executable split. Primary must resolve exact later case
ownership and any genuine production extraction before migration; no test-only API is
authorized by this document.

The large dashboard entrypoint must not hide the following additional subfamilies behind
its filename. This is a **named-case static inventory**, not new execution or case-level
replacement approval; references are to `CraftArmy/SelfTests.lua`. These remain packaged and
normal today, including test-runner/measurement code whose later production separation is
required by D13 but outside TR03.

| Subfamily/source | Proposed U / N and reason | Proposed E and mandatory trigger |
| --- | --- | --- |
| Collection async/freshness and UI base:1822–5662 | U: coherent-field retention, explicit zero/absence/unknown, sort keys and geometry/scale/text escaping. N: same-instance versus replacement, one-request/retry/timeout/context close, event coalescing/no periodic scans, exact controls/confirmation and native tooltip preservation, combat deferral. | E: all malformed incoming-field/identity,16request/event-burst, geometry/quality/stat/enchant/filter permutations. Mandatory on Collectors, Storage/Core validation, item instance identity, ViewModel or Dashboard/Commands/tooltip changes. |
| K1/K2 evidence/native graph:6021–8968 | U: typed arrays/IDs/currency/current-versus-next/free-versus-purchased arithmetic, graph coverage and failure distinctions. N: independent complete topology, exact own-context/staging gates, no secrets/actions, API errors retain coherent observations, atomic projection/storage, private bounded reports and guarded copy window. | E: full35path/64currency, all entry/node/list/alias/rank mutations, graph/byte/line budgets and every callback/source drift. Mandatory on Knowledge/KnowledgeCheck/Core/Collectors/Storage, traversal bounds, projection/policy or report serialization. |
| K3/K3b stepped jobs/commands:9028–10124 | U: exactly one safe unit, whole-case completion, cancellation/caps cannot fabricate PASS. N: overrides restored on error/drift, bounded command output, slow **last** unit is INCOMPLETE, combat stops, independent jobs/formatting retain immutable results and no hidden partial publication. | E: all clock/frame/setup/output faults, full path×capture/format cancellation and cap matrices. Mandatory on job runner, Commands, KnowledgeCheck stepping, callback ownership/clock/provider or fixture cleanup. |
| K4 measurement:10245–10732 | U: inclusive/exclusive/residual partition and nil/arity-preserving wrappers. N: original Scan runs unchanged on missing/backward/invalid clock, success/false/private errors restore all bindings, notes cannot change pass/fail identity or leak secrets. | E:10000probe/depth/overflow and all nested-call/annotation/slow-stop combinations. Mandatory on measurement wrappers, clock arithmetic, scan dispatch, override restoration or annotations. Does not grant native performance acceptance. |
| K5 graph ownership:10917–11495 | U: Copy/check-only parity on nil/false/zero, types/metatables/cycles, aliases expanded per occurrence. N: atomic owned candidate validation, no discarded copy needed, cross-field/source isolation and no rewriting old character aliases. | E: exact50000/50001visits, depth20/21, native nonfinite and alias/graph stress matrices. Mandatory on Core Copy/Open/owned validation, Storage atomicity, limits or alias strategy. |
| U01/U02 truthful hover/names:11613–13663 | U: markup/modifier fallback, independent field ages, label/ID resolution and bounded name lookup. N: native gear/third-party content preserved, concise versus Shift evidence, no fabricated amounts/labels, coherent old names on failed numeric refresh, silent normal cells, no scans/writes from hover. | E: all32stats/64paths, wrapper/markup/name failure and repeat-hover/per-owner combinations. Mandatory on Details/Dashboard/Collectors/Knowledge naming, tooltip formatting, modifier handling or snapshot ownership. |
| U03/U04 Details job/panel and bars:13901–15947 | U: optional typed perk/description bounds, markup and hierarchy/zero/locked state. N: explicit read-only job, coherent old snapshot on errors, cancel/reentry/combat/clock guards, no write/collection from cached offline display, panel fit/navigation/close/reopen, native points and Shift arrays preserved. | E: all API-boundary/clock/step-cap/alias drift and long-description/64hierarchy/reused-widget matrices. Mandatory on Details capture/storage/panel, source clocks/context ownership, Knowledge metadata or bar/hover rendering. |
| E01–E05 profession/currency/enchant:16073–18858 | U: exact independent identities and catalogue mappings, native empty/zero/positive/malformed enchant link parsing, no inferred amounts or ranks. N: guarded profession scans, independent observed currencies/timestamps, first failure unknown, reload/offline no currency calls, same-item failure retention versus replacement rejection. | E: all profession×currency/status and enchant readiness/link/failure combinations. Mandatory on Data identities, Collectors currencies/enchant/item parser, Storage retention and ViewModel attention semantics. |
| K08/K09 all-crafting evidence/activation:19108–21593 | U: exact resolver tuples and typed graph/currency guards. N: explicit command only, context/ANY-event retirement before normal processing, final publication/clock reentry cannot replace prior success, data completeness separate from scheduler completion, actual Scan/Apply/Open/archive/offline parity and coherent partial failure retention. | E:10000callback cap, every capture/format/publication drift and all8complete native-derived snapshots within unchanged graph budget. Mandatory on KnowledgeCheck/Commands, Core/Knowledge/Collectors resolver/projection/bounds, Storage or clock/publication guards. |
| U05 identity/palette/sort/menus/chrome:21697–22776 | U: exact native-ID palette, ASCII class syntax, typed keys/unknown-last/ties and historical marker. N: real optional class scan preserves known token on error; bad stored class never resets data; reused widgets reset font/color, all14headers safely rebind selection, native-menu failure falls back without stale callbacks, combat/chrome/Details ownership safe. | E: all profession/palette/class/color/status/header/filter/menu and toolbar geometry combinations. Mandatory on Data/Core class validation, Collectors class metadata, ViewModel sorting/attention or Dashboard menus/font/palette/chrome. |
| S01 storage/catalogue/growth and batch jobs:22958–26714 | U: catalogue compatibility/ownership, typed personal state/reference rules and iterator/cursor boundaries. N: both schema facades, atomic migration/write failure retains original data, immutable shared definitions with detached personal generations, archive/relearn/reopen and incremental startup/row ownership. No destructive reset, silent truncation or newer-owner clobber. | E:46/100/200character growth, exact traversal/alias/large-value limits and exhaustive cancellation/reentry/frame-budget matrices. Mandatory on Core/Storage, schema/catalogue/copy/write validators, iterator/startup batching, Collectors or ViewModel job ownership. |
| R01 retained redraw/recovery:26715–29750 | U candidate: explicit observed/estimated/retained state eligibility. N: genuine pending source build keeps the coherent prior display but gates unsafe actions; success/failure/cancel and callback replacement preserve latest owner, observations, hover/selection and no acquisition. Distinguish retained safe history from unsafe/actionable freshness. | E: full context/source/options/event-order, rich-account and physical-widget/reentry permutations. Mandatory on Dashboard/Commands refresh/retention/build publication, ViewModel provenance or storage/clock/collector handoff changes. |
| U06/U07 Skill/filter/UI safety:29751–31657 | U: Skill below cap, zero/unknown/invalid caps, scalar progress and filter truth. N: actual both-facade rows/widgets, truthful Skill/progression versus Knowledge/N/A, reused display reset, safe filter/sort interaction and read-only callbacks. | E: complete profession/status/geometry/reused-widget matrices. Mandatory on Collectors skill/cap observations, Data capabilities, ViewModel progress/filter/sort or Dashboard Skill rendering. |

PRIMARY adds these explicit final dashboard families after spot-checking their source markers;
they remain future proposals. U08–U15 refinements are embedded in earlier cases and overlap
the named standalone cache/viewport/continuity families, not an independently removable block.
A later replacement map must lift those embedded predicates too; no disappearance under an
old case title or consolidation into a happy path is authorised here.

## Timing evidence and limits

Saved **PRIMARY L02** receipt, read as data only:
`artifacts/lua-cleanup-l02-2026-12-03-5ao4d1t3/checkpoint5-primary/runtime-results.json`.

| Recorded entry | Historical elapsedSecondsLocalOnly |
| --- | --- |
| suite-17, startup_recovery |2466.3300440810854s (~41.1min) |
| suite-13, dashboard |359.0738754949998s (~6.0min) |
| suite-15, legacy_ready_scroll |351.8598325110506s (~5.9min) |
| suite-03, native_viewport |294.9220910120057s (~4.9min) |

These later local samples are not the earlier25–30min aggregate, fresh benchmarks, isolated
case timings, proof of a cause, current guarantees or native latency acceptance. Startup's
repeated rich48/96construction, debug-hooked verification/300idle frames,96case reentry matrix
and later drift products are **static cost hypotheses**, not profiler results. Do not rerun
legacy suites merely to rediscover the saved evidence or move workload solely for slowness.

D13 targets remain affected units<=10s, all units<=60s, normal full<=5min; overruns require
honest reporting and later measured optimization without lost protection. TR03 retains all
legacy work; even an executable READY full plan will not mean executed full PASS, achievement
of5minutes or final redesign/native acceptance.

## Piece2 checkpoint record — historical attribution

TR03 piece2 writer: static source reading and this inventory only. **0fresh test commands,
0shell/runtime commands,0fresh timings and0new PASS claims**. No source, runner, catalog,
validator/test/history/PLAN change, legacy move/retirement, child, native action or Git mutation.
Baseline identity/protection is attributed to PRIMARY's accepted actual dirty TR02 receipt in
TR03, not freshly recomputed by this writer. Historical validator sources and packets remain
untouched. All current-check negatives and proposed U/N/E splits are unimplemented here.

Normal checkpoint pause, not a technical blocker: PRIMARY must approve the complete predicate
map/current replacements and proposed categories before resuming bounded piece3A. Main
progress remains1/5until that gate. Next authorized implementation would create the current
checker/regressions from this approved map and report real current findings, returning before
3B's runner switch. Findings requiring writes outside the exact10paths stop for PRIMARY; no
suppression, allowlist shrink or historical reclassification to manufacture green.

## Prior bounded3A stop — preserved FAIL attribution

Writer created `tools/check_current_structure.py` and `tests/test_current_structure.py`.
Shared fixed11document policy and read-only Git-visibility/ignore/no-follow directory-name
helpers were added to `tools/run_validation.py`; original runner AST is otherwise unchanged.
No profile/schema/catalog/historical-layer switch, current-check runner wiring, legacy move,
retirement or production edit. All U/N/E case splits remain proposals.

Final code-scoped checks:4/5groups passed (regressions, in-memory Python compile, protection,
whitespace); actual current checker **FAIL**, not PASS. It considered11/11allowlisted sources
and251inline links, retaining198explicit unverified notices for external/excluded/unscoped
content. Only fixed allowlisted Markdown content is read for anchors; other safe visible
targets retain existence/no-follow checks without body certification. Missing nonignored
targets fail rather than being treated as ignored. No recursive immutable-report read.

Exact unresolved C12targets: `self,...` and `self,` in TASKS historical L02 paragraphs
containing `originalFunctions[key](self,...)` and `originalFunctions[key](self, ...)`.
They were already present in accepted baseline TASKS; no history edit is authorized. PRIMARY
must resolve these current-document findings/parser interpretation and any required exact
history-formatting authority before resuming3B. The allowlist/scanner was not weakened to
clear them. Current doc findings are not automatically historical just because the prose
describes an old task. This is a real gate blocker in addition to the bounded checkpoint stop.

Evidence/commands/proofs:
`artifacts/validation-runs/20261204T102410Z-dd26ae124b794aafb72f827a8d30fe01/`.
`writer-3a-commands.json` records exact argv/exits/log hashes and3Python code hashes;
`recovery-proof.json` records resumed source/protection/compile checks; final bookkeeping
proof follows in that packet. Initial24method/207negative and zero-finding checker results
are preserved but superseded: a missing-versus-ignored link correction preceded the final
26method/208negative pass and visible current failure. PRIMARY reported a usage-limit
interruption before durable handoff; recovery was not a permission-denial retry.

Main progress stays2/5 (1Planning,2Documentation).3Aimplementation is written, but current
gate is red and3B–5unstarted. No runner regression/real affected/full/integration/extended,
Diagnostics/legacy/host/historical validator, native or final acceptance execution here.
Exact next: PRIMARY resolve the two C12findings and authorize the next bounded step; SAME
writer then corrects/rechecks only approved scope before any3Bselection/schema transition.

## Prior revision2 bounded3A recheck — preserved attribution

PRIMARY consumed explicit user approval to add ONLY four backticks around the two historical
TASKS call expressions. Writer performed no further history edit. Independent inverse proof
matches the entire original accepted baseline history, not a replacement baseline; all other
historical bytes remain intact. Prior failure packet and raw code/log identities are retained.

One generic fixture regression now distinguishes inline-code call examples from a real
missing Markdown link: one/double-backtick literal examples cause no link findings; a genuine
link appended to the same document still fails C12. It has no TASKS/path-specific exemption.
All original26methods are AST-preserved. Checker and shared runner bytes needed no change.

Fresh scoped3Achecks5/5PASS:27/27methods/209negative fixture outcomes; actual current checker
exit0,0findings,11/11sources,249inline links and198explicit unverified notices;3Python
in-memory compiles, protection/source comparison and10owned-file whitespace. Only the
current-check boundary passes: Diagnostics/runtime/normal-full/native/review/acceptance and
3Bprofile wiring remain unrun. Case-category proposals and17legacy+3host protection unchanged.

Commands/raw hashes/proofs:
`artifacts/validation-runs/20261204T112534Z-e58f8f4ac7f24f57a1eacd7730ae8283/recheck-proof.json`;
final freeze in sibling `final-proof.json`. Main2/5, no technical blocker; normal checkpoint
pause before3B. PRIMARY reports/reviews3A, then resumes SAME writer for the separately bounded
3Bcatalog/runner/schema/current-historical transition. No execution/release authority inferred.

## Current checkpoint — bounded3B implementation and freeze

Schema3 plans now list all3historical_snapshot entries separately, with reason, replacements,
coverage-map pointer, affected-impact reasons and explicit PROHIBITED/nonexecuted status;
they have no command argv. Known paths/lexical aliases and snapshot entries injected into a
command list are intrinsically refused before any child. Other paths cannot adopt this kind
to escape coverage. Current checker/regression owners are in catalogschema2 with genuine
dependencies; retirement and existing risk maps unchanged. Shared11document policy selects
bounded current static checks for docs-only changes, not addon runtime; instructions/unknown
code/missing inputs still block. Current failure propagation, fail-fast/evidence cleanup and
timing protections remain normal tests. All75prior runner methods retained, with5explicit
transitional expectation updates and8new safety methods (83total).

Writer validation6/6required groups passed, including final actual affected52/52checks,
27/27current regression methods/209negative outcomes,83/83runner methods,3migrated hosts
24/24methods with64intended fault variants/restored GREEN, lint/style/42Lua parses and offline
integrity/protection/whitespace. Current check:0findings,11sources,251inline links considered,
198explicit unverified notices. Definitions of the unverified scope have not been shrunk or
promoted to universal link PASS. The first green52check run preceded one added intrinsic
snapshot-injection assertion; a fresh second52check gate passed on the final code.

Plans only: default/full70commands (17legacy+3hosts), integration20 (17legacy+integration
host), unit2hosts, extended21; all retain visible3historical records. Actual affected52has
no legacy/historical runtime and3hosts selected from accepted dirty inputs, including the
retired Cooking path. No new case split/category activation. Full/integration/extended are
READY but NOT executed; unchanged Diagnostics checker was not selected by this affected gate.
All17legacy sources remain unchanged and normal, not retired or moved to extended.

Final affected wall gate18.039852785s, child sum15.675098472s, unit sum0.022957219s are scoped
local observations, not a speedup, native/API evidence or full5minute target achievement.
Evidence and exact full10candidate/protection/history-exception freeze:
`artifacts/validation-runs/20261204T113212Z-1d64d3ef0c184518bfe1a028da68ef98/final-proof.json`;
commands/log hashes in sibling `validation-summary.json`; actual affected results in
`artifacts/validation-runs/20261204T114048Z-8667287787d641f0b11e29a33da84e82/results.json`.
Main3/5; normal checkpoint stop, no technical blocker. PRIMARY dispatches independent review4
before separate acceptance5. No review, final redesign/runtime-target or release acceptance.

<a id="tr04-admission-policy"></a>

## TR04 — Implemented recovery-admission policy coverage

This is additive implementation, **not** activation of the S01–S12 unit/normal/extended split
above. `Dashboard.AdmitStartupRecovery(q, ownerCurrent, flatEqual, matches, combat, collector)`
is a real runtime policy used by the production tick. The ordered admission code and captured
revision/raw-map checks move mechanically; tick capture/arming/cancellation, consumption before
callbacks, captured hover/full owner predicate, entered flag and protected Refresh remain in
place. No new runtime module, optional test path, private-shape compatibility binding or test
instrumentation. Unit evidence cannot prove those retained production ownership mechanisms.

| Policy family | Implemented unit protection | Still-required integration/limits |
| --- | --- | --- |
| Valid admission and callback order | Independent44event oracle;27owner checks/10captured reader calls, callback arguments, final clock validation and no record mutation. | Actual arming/consumption/native retirement/Refresh and full owner identity remain unchanged legacy integration. |
| S09clock domain | Complete13modes; missing/throw/nil/nonfinite/negative/fraction/nonnumber rejected, zero/integer allowed, at most one clock read and original protected Integer semantics. | Later ordinary source-build clock-loss policy (S10) is not extracted or newly proven by unit. |
| Boundary failure/throw/truthiness | Each9callable label, local clock/Integer pcalls versus propagating other errors, strict shown=true versus Lua truthy policy, rejection still follows post-callback current guard. | The unchanged tick outer pcall and real UI/collector lifecycle still need legacy runtime. |
| S06/S07/S11owner/reader | Every27owner position, each callback reentry, all10revision reads/mismatch, owner refusal before opaque replacement-reader execution. | Plain predicates model admission dependencies; they do not recreate/verify Dashboard's full widget/hover/source identity predicate. |
| S12same-reference drift | Source/options/context-options drift across all9boundary labels with references preserved; raw map type/metatable/key/value/count/bidirectional mismatch protection,16/17entries and original primitive-only numeric policy. | No test-only private access or debug instrumentation; full rich size×boundary×throw×action matrices stay in legacy suites. |
| Isolation and fault sensitivity | Lazy support import; fresh mutable namespaces/tickets/callbacks; public/dependency faults for fractional clock, stale owner, revision and context match run ordinary assertion GREEN/expectedRED/restoredGREEN; runtime/wrong-marker/survivor evidence refused. | Intended assertion failures only, not arbitrary loader/runtime faults, establish sensitivity. No client/API acceptance. |

The original `i == 1 and q.options or q.contextOptions` selection deliberately remains literal:
false/nil q.options can fall through to contextOptions during the raw check, then be refused
by the typed flat comparator. Units preserve that callback order and include a bad-comparator
countercase (R05), rather than tightening production semantics or assuming no callback occurs.

Catalog adds support.startup/unit.startup with actual module/support edges. Support is not a
runnable suite but remains parsed/linted. New unit is in unit/full/affected dependency closure
and existing display_ownership/collection_continuity risk suite lists; prior triggers/suites,
all17legacy/old3hosts and exactly the Cooking retirement are retained. Runner schema/profiles/
dispatcher are unchanged. Cheap-check results and current piece2 freeze live in TR04/report;
actual long affected execution is the separate piece3 checkpoint. Historical ~41min startup
sample remains historical, not new profiling, causality or measured full-gate improvement.

## TR05 — Extended-only capability and every-batch execution permission

This implements runner/dispatcher capability, **not** the proposed S01–S12 workload split.
The live schema2 catalog and every existing suite/support source remain byte-identical:
17normal legacy suites,4normal hosts (3units/1integration),44Lua paths,3prohibited historical
records and exactly Cooking retirement. No production extraction, legacy move/sampling/new
repository extended test or extended-only replacement of normal coverage is activated.

Schema4 plans separate normal/extended-only/historical inventories and counts. Full executes
normal only, but validates/lints/parses all maintained files, including new extended paths.
Extended selects every mapped risk suite (including normal overlap); affected adds mandatory
extended-only hosts for impacted triggers/extended owners/helpers/retired replacements.
Extended owners cannot mix normal/static paths or be risk-orphaned. Risks require runnable
suites/nonempty valid triggers; mixed retirements require a normal host plus fully guarded
risk-mapped extended replacements. Missing/unowned/malformed/no-follow/private inputs block
all profiles. Full normalPASS does not certify separately outstanding extended obligations.

EVERY real extended profile (even overlap/unknown timing), or other batch executing an
extended host, requires PRIMARY warning, scope/reasons/comparable attributed duration or
uncertainty/deferral impact, then a NEW affirmative user answer. Selection is not permission.
`--approve-extended TOKEN` binds the entire selected ID/argv manifest, profile and semantic
catalog; missing/wrong/stale/unneeded tokens block before children/outputs. Deterministic
tokens/actors are DECLARED scope metadata, not authenticated/reusable approval or acceptance.
Repeats/corrections require a new answer even when token repeats. Deferral remains NOTRUN/
acceptance pending, not waiver/PASS. No real extended batch is approved by implementation.
Controlled temporary regression fixtures simulate approval; no client/runtime speedup claim.
See [tooling contract](../../tools/README.md#every-extended-batch-approval) and current TASKS.

<a id="tr06-startup-case-map"></a>

## TR06 — PROPOSED startup replacement inventory (static piece2 only)

**PROPOSED, not an executable category move, retirement grant or design acceptance.** All245
canonical groups in the unchanged `tests/startup_recovery.lua` still run normally under its
existing owner. The original S01–S12 proposal/history above is preserved verbatim. Only static
source reading/data expansion is evidence here; no Lua chunk/helper/test, profiler or old
comparison mode ran. Earlier245groupPASS/timings are reported historical evidence, not fresh
behavior or speedup measurements. Every real E batch still needs a NEW user answer; none exists.

Complete immutable [245-row case/predicate proposal](../../artifacts/validation-runs/20261206T042648Z-15934cb7369446b6978d7d1f424f04cf/case-map-final.json),
SHA256 `2fb57b25087055952c4237c3d0f389e37684a6941809621dd927927a80d799cc`.
The ignored JSON is retained explicitly as evidence, not recursively current-link-certified.
It records each exact legacy label, canonical ordinal/domain/source range+hash, predicates,
existing U connections, proposed N/E assertion, incorrect-behavior witness, cost reason and
status PROPOSED. All unresolved predicates are explicit, not treated as covered. Its29named
helper entries and14existing-unit entries are additional inventories, not245extra test groups.
Source hashes/line counts for all10inspected inputs are in that JSON; key originals:

- `tests/startup_recovery.lua`:1239lines, SHA256
  `7380e2087d4c3b3bab96d502fc4b8bd62109e1bc001c9cad144be564217623d7`.
- `tests/unit/test_startup_recovery.lua`:433lines, SHA256
  `c9ab16307e3d5386d5f755e6e08b13372d44e716839cd3924d4ee80edc73fd9a`.
- `CraftArmy/Dashboard.lua`:6002lines, SHA256
  `58b7200110b09d082a12c538f215285d4d12999c273e4a6e051b9c160b0955c3`.
- `tests/setter_allocation.lua`:752lines, SHA256
  `ce441a51c554313e73c992df945de7ee338ad34f9d5d6876a1093adfe4568c13`.

### Complete domain index and concrete proposed normal/extended allocation

N names below refer to proposed assertions in `tests/integration/test_startup_recovery.lua`;
E names to `tests/extended/test_startup_recovery.lua`, both currently absent. U01–U14 refer to
the existing methods indexed below. Row domains preserve original loop order; sizes48/96 are
legacy canonical parameters, not a promise that smaller fixtures are equivalent. No assertion
totals are a coverage certificate. Hypothetical incorrect-code witnesses have NOT been killed.

| Family / original lines / canonical ordinals | Exact domain / count | PROPOSED N/U protection and fault witness | PROPOSED E / cost distinction |
| --- | --- | --- | --- |
| S02:352–406 /1–8 | sizes48,96 × throw,persistent,stale,deferred =8 | N02all4failures at17rows: first failed publication retained/dot0/cyan0; one next-frame admission/ordinary build, native permanently retired, same widgets migrate, ActionsReady, exact declined/manual parity, scroll3/0matched histories, idle300no retry, no writes/acquisition. Persistent trap remains installed and fires once. Witness: broken failure admission/retry or stale physical binding after movement. Exact private/call/cost observations Q2/Q3pending. | E02all8rich cases, paired account/pool growth and post-auto-recovery bounds; not4boolean policy copies. |
| S03:407–425 /9–12 | sizes48,96 × healthy,decline =4 | N03both controls at17: healthy ScrollFrame stays enabled; setup decline Frame has no native instance;1build/no automatic retry300frames. Witness: recover unnecessarily, retire healthy native or advertise nonexistent native capability. | E03all4populated controls. |
| S04:432–453 /13–18 | incomplete,migration,invalid × sizes48,96 =6 | N04all3at17: pre-completion fault cannot arm; failed SetParent migration remains physically contained/gated; invalid db during fault is rejected, not usable zero/empty observation. Witness: unsafe shown orphan pool or auto-build from invalid/incomplete source. Private flags replaced only under Q3review. | E04all6rich containment cases; no rare rejection moved solely E. |
| S05:454–504 /19–21 |3literal labels: retained native error; genuine source rejection; earlier hover + pending-build combined | N05retained/source/hover/pending assertions at17: historical retention cannot arm; revision rejection is not native capability evidence; prior completed hover permits recovery; explicit pending ordinary job cancels old ticket/no duplicate. Witness: conflate these four lifecycle situations. | No new independent size product in original3single48groups; proposed complete behavior stays N, not E-only. Growth already in E02/E03; consolidation needs approval. |
| S06:506–678 /22–45 |24cancellations listed below | N06all24actual changes at17; no old automatic job, no opaque wrapper invocation/bypass, no saved-data/token mutation. U05/U06model owner refusal only, not24UI causes. Witness: accept stale ticket after the named cause; not a claim removing one redundant guard line necessarily fails. | No invented rich Cartesian count; original24single48groups consolidate to complete N17table subject to Q3gate. |
| S07:679–697 /46 |1real same-handle Apply/Token mutation | N07at17: actual valid observed write advances token/revision, snapshot AFTER deliberate update, stale frame cannot refresh/undo it. U07/U10authored revision counters do not replace this. Witness: restore old observation or accept unchanged handle despite advanced source. | N-only proposal for original single48case; growth remains separately E. |
| S08:698–763 /47–49 |clock,scheduler,legacy-paint =3 | N08all3at17: clock refusal0Refresh; scheduler SetScript/legacy SetText failures enter once; consumed/gated/no idle revival; restore fixture fault and explicit manual Refresh ready/native still retired. Witness: auto-retry failed rebuild or lose manual recovery. | All distinct mechanisms normal; original single48construction does not justify a new E-only negative. |
| S09:765–848 /50–75 |13clocks × sizes48,96 =26 | U03complete clock policy plus N09all13actual tick modes at17: missing0queries, others1admission query; invalid retains/gates/no build; zero/integer build, dot1/cyan0or2; idle300no retry, restoreNow/manual recovery. Read-window/original Refresh count distinction Q3. Witness: wrong clock acceptance or renewed clock reads after consumption. | E09full26rich clock product. |
| S10:849–879 /76–77 |2sizes; firstNow200, laterNow nil | N10real build at17: valid admission, reads>1, ordinary observed-only ready/ActionsReady, dot1/cyan0, no renewed ticket/retry; restoreNow/manual recovery. Pure admission unit is not later-build evidence. Witness: falsely gate observed rows or paint unsupported cyan. | E10both rich sizes, distinct from S09admission refusal. |
| S11:881–981 /78–173 |8boundaries × false,true throws ×6actions =96 | Proposed N11decomposition:5public classes ×2×6=60actual17row interactions;3pure classes ×2×6=36UNRESOLVED Q1, NOT36boolean-owner surrogate tests. Preserve state snapshotted AFTER newer work, throw safety and consume-before-callback; exact private hover/call/ticket observation Q3. U04/U06/U09test policy ordering, not newer UI ownership. Witness: old continuation refreshes/clobbers newer owner. | E11retains ALL96rich interactions at original48size; Q1/Q3must be settled before implementation, not silently sampled. |
| S12:983–1237 /174–245 |48late +8actualNow +4reader +12raw =72, below | N12at17retains each mode/boundary/throw distinction using actual public options/context-options/Storage writes. Source same-handle Apply(unspent37at201) advances token; raw maps drift with cheap references unchanged; preserve updated state/no old build/idle retry/acquisition. U10–U12policy does not certify actual owner. Exact private epoch equality Q3. Witness: trust unchanged references or invoke metamethods. | E12retains complete72original paired48/96scenarios; distinct from S06reference/epoch-changing cancellation. |

S06exact24: Refresh, Retain, StopBuild, DropCompleted, hide, source(db), fresh, serial,
revision, options-reference, options-value(sortDescending), GUID(currentPlayerGUID), rows,
completed, context, viewport, roster(widgets), frame, scroll-request(ScrollTo0), offset3,
write-epoch(Render), wrapped-Refresh, wrapped-StartBuild, combat. Each source mutation anchor
and no-wrapper/no-old-build predicate is separately recorded in the JSON.

S09exact13: nil, missing, throw, nan, positive-infinity, negative-infinity, negative, fraction,
false, string, table, zero, integer. Preserve all normal negatives, including query limits.

S11boundaries: visibility, combat, Check, Revision, flatEqual, matches, clock-callback,
clock-validation. Actions: new-job(Refresh), new-source(new Storage handle + Refresh),
new-paint(Render), new-retain, new-hover(actual OnEnter), new-input(ScrollTo0); both normal
return and throw after action. Post-action rows/completed/job/presentation/retained/offset/
selection text/selected identity/hover ownership must survive. Check is a CALL boundary in
the original (tail-forwarded), others return boundaries; Integer only after admission Now.
Do not install a late Refresh/StartBuild counter wrapper: that is deliberate cancellation.

S12exact subproducts (original canonical order):

1. Late drift: sizes48,96 × visibility,combat,clock,integer × options,context-options,source
   × false,true throws =48. Body `lateDrift`:1052–1124; domains:1125–1138.
2. Actual Now mutation: sizes48,96 × options,source × false,true throws =8 (:1139–1147).
   Mutate actual runtime data from Now, not a hook-only imitation.
3. Replaced public Revision identity: sizes48,96 × before,actual-Now =4 (:1148–1189).
   This tests refusal before opaque accessor/idle retry, NOT S11pure-reader callback access.
4. Raw context options at actual Now: sizes48,96 × added,removed,table,metatable,
   false-metatable,oversize(17extra keys) =12 (:1190–1237). __index/__eq traps0, including
   idle; snapshots must use raw access rather than themselves invoking traps.

The proposed explicit rich E allocation has214canonical rows (8+4+6+26+2+96+72).
The other31canonical rows (S05/S06/S07/S08) have complete N proposals, not discarded behavior;
this is a design proposal pending approval, not a mandated replacement group/method count.
All245old groups remain current until later review/retirement gates.

### S01 and named helper predicates — not zero coverage

The JSON H01–H29 inventory preserves these additional assertions, including nested A2 helpers
and source-imported helper contracts. Proposed new support is lazy/explicit actual runtime
modules and independently authored observed records, not copied old helper execution.
Assertion scaffolding `check`/`eq`/`case`/`finish` (`legacy_ready_scroll:16–33`,startup:28–35)
must become ordinary LuaUnit assertion/error propagation under the retained dispatcher,never
silent error success or an assertion-total target. `read`/`between` textual loaders are not
replacement fixture APIs;their historical source boundaries remain evidence only.

| Helper IDs / original anchors | Required predicates and PROPOSED target |
| --- | --- |
| H01 /startup:1–35 | Canonical no-arg execution inventory only. Preserve immutable before-image/history; do not turn --baseline/--pre-f1 or their artifact reads into new cases or aliases. |
| H02–H04 /startup:37–59 | Same native owner/retired-migrated-safe states; ticket armed/consumed/cancelled; actual Refresh/StartBuild/Build call counts and error cleanup. Replace only with reviewed public physical/admission/build observations (Q3), not private upvalue walking/debug hooks. |
| H05–H08 /startup:60–88 | Deterministic actual frame callback, drain bound<20000, manual Refresh,300idleframes with no extra automatic work. Keep error restoration and no synchronous fallback; no sleeps/polling. |
| H09–H10 /startup:89–230 | Eight-pattern real saved payload,per-GUID/profession token identity,gear enchants/expansion/stat metadata; zero Scan/Request/Context acquisition; exact source/fresh graph; correct Show/Hide/SetParent/readback/native fault stages and one initial source build. New explicit payload/model must be independently reviewed (Q3). |
| H11–H14 /startup:231–302 | Each destination row;all14cells/gear/eight tree slots normal+Shift lines/link/shown/owner;observed quantities/max1000,12bars,dot1onlyGUID,cyan2or0;completed/notretained/nojob/notpublishing/ActionsReady/offset0/count;full declined/manual/automatic parity without hidden-dimension normalization. |
| H15–H16 /startup:303–351 | Post-auto-recovery ledger valid/no seen;flat primitive fn/scalar entry shape,exact widget/entry counts<=2048/4096;ScrollTo3then0;actual Render1,Check<=24,widget<=700,Clock1,Estimate<=12,zero Active/Read/heavy Copy/Build/Sort/Create;constructor setting calls<=200. These exact hidden/call budgets are Q2/Q3UNRESOLVED, NOT waived by visual equality. The old flat check is point-in-time shape/count, not a full retained-tuple mutation snapshot. |
| H17–H22 /startup:985–1124,1157–1164,1197–1200 | Unchanged cheap/public owner references AND private epochs;raw snapshots AFTER allowed mutations;source Apply37/token advance;late-boundary/actualNow throws;replaced reader refusal;metamethod traps never invoked. Public-reference checks are feasible;exact private scalar equality remains Q3. |
| H23–H24 /legacy_ready_scroll:34–95,275–302 | Real modules and former eight helper-derived packs;recursive raw edge/alias preservation both directions. Replace pack source extraction/Scan with explicit lazy payloads; may compose accepted cooking support's exported Unchanged/Copy,without editing it. |
| H25–H28 /legacy_ready_scroll:304–397,400–447;native_viewport:11–84,453–503 | Operation budgets/error cleanup;every hidden/visible tree binding and tooltip owner/no stale link;all surface parts/fonts/points/colors/sizes;template-free native callbacks/getters. Write an explicit widget overlay/snapshot reader,not a substring loader;public counters installed before construction avoid changing guarded widget identities. Exact hidden counts Q2/Q3pending. |
| H29 /setter_allocation:75–275 | Retained U21constructor/flat/immutable-map tests stay unchanged;they do NOT currently prove startup-specific post-auto-recovery cost invariants. Connection/gap below,not automatic duplicate credit. |

Proposed N fixture initially17rich rows: pageRows=12 (`Dashboard:90`), native pool=16 (:2631,
4049);17crosses both. Offset3needs at least15rows;17also forces offscreen/reused pool bindings.
Pure policy needs no rich rows. E retains48/96for mapped growth/mileage. A larger original
size is not necessary merely to test one boolean, but17is NOT yet demonstrated sufficient for
all old eight-pack metadata/tree/tooltip states. Specify independently expected templates,
normal/unknown/observed/gear/tree/color content and verify both oracles before claiming parity.
No guessed schema payload or generated expected value from the implementation is approved.

### Existing14unit methods — precise scope, no invented replacement credit

All references below are to `tests/unit/test_startup_recovery.lua`, static source only. U IDs
are mapping IDs, not new method names. Complete actual method names/source ranges live in JSON.

| U / lines | Existing assertion and boundary of credit |
| --- | --- |
| U01:35–61 | Lazy support import/fresh namespace/records;not actual UI/account isolation. |
| U02:62–131 | Independent44events/27owner checks/10reader calls,arguments/no record writes;authored owner predicate,not UI ownerCurrent. |
| U03:132–150 | Complete13clock modes,protected query/Integer semantics;not actual tick/idle/manual build binding. |
| U04:151–167 | Throws at9callable labels with original local/propagated boundaries;not pure closure instrumentation. |
| U05:168–181 | Every27owner check may refuse;not24real lifecycle cancellation causes. |
| U06:182–192 | Dependency reentry revokes modeled owner;not8x2x6real newer UI actions. |
| U07:193–217 | All10reader mismatches;replacement rejection under authored identity predicate;not actual captured runtime accessor wiring. |
| U08:218–256 | Failed providers/strict shown versus truthy predicates;not native API evidence. |
| U09:257–269 | Failed provider still runs post-callback current guard. |
| U10:270–290 |9boundary×3same-reference drift modes with authored sourceRevision;not actual Apply/Token/UI context evidence. |
| U11:291–331 | Raw3maps/types/metatables/hiddenfalse/extra/missing and original false/nil fallback;live context binding still N/E. |
| U12:332–359 | Raw key/value/NaN/numeric policy and0/16/17limits;not account scaling. |
| U13:360–405 | R01–R05intended assertion failures/restoration in source;no fresh fault execution at2. |
| U14:406–431 | Runtime/wrong-marker/survivor evidence refused and clean restoration;not independent product coverage by itself. |

No independent new pure-policy gap is justified by this static review; propose retaining14,
not adding fake Cartesian units sharing a single boolean guard. This is not a declaration
that all integration gaps are covered; PRIMARY must resolve the following before3.

### PRIMARY design/coverage questions — no alternative selected

**Q1 — pure captured-reader/flatEqual/matches boundaries (36S11rows).** Runtime captures
S.Revision at `Dashboard:5801`, identity-checks it at5948; replacing it after arm tests rejection,
not its return callback. flatEqual (:2733) and matches (:527) are private closures; public
Storage.Check call is reachable but is not matches completion. Options for PRIMARY:

- Read-only pass-through observer on genuine existing AdmitStartupRecovery can record original
  q/owner/dependencies without changing them. Delegating flatEqual/matches adapters could then
  apply actual newer UI actions after delegate return, but that is controlled POLICY dependency
  injection, not untouched production callback execution. Classification/equivalence requires
  an explicit gate;never mutate q or substitute a surrogate owner/reader to pass guards.
- Revision delegate installed before Dashboard/ticket capture may expose that boundary but
  changes the captured provider. It is an alternative requiring approval, NOT a writer-selected
  workaround. Post-arm replacement must remain its own refusal test.
- If exact pure-boundary protection cannot be replaced under no-private/no-production scope,
  keep old source/owner current and escalate a separately approved genuine runtime seam scope.
  Do not silently retire36rows or relabel existing boolean-owner units as equivalent.

**Q2 — startup-specific ledger/allocation after recovery.** Old startup flat/budget are at
:303–351. U21count/flat/immutable-map checks are at `setter_allocation:75–275`, but its fixture
uses `legacy_ready_scroll:251–268`: increments collector serial/revision then explicit Refresh.
It does NOT test the next-frame startup recovery path. Source shows both use ordinary
Refresh→StartBuild→publication (`Dashboard:5346–5397,5586–5590,5970–5971`), suggesting a possible
connection;it is not proof all post-startup ledger predicates transfer. Public widget/API/mileage
bounds plus independently reviewed shared-publication argument may be a semantic replacement,
only if PRIMARY and later independent coverage review approve it. Visual parity/stable widget
counts alone cannot prove no seen map/primitive tuples/hidden allocations/2048–4096bounds.
If exact hidden guarantee must remain direct, current scope has no sanctioned observation;
retirement stays blocked pending separately approved design. No debug hook/test-only API.

**Q3 — private state/identity counters and fixture equivalence.** Exact ticket nil, hoverVersion
and build/render/write/scroll epochs and original Refresh/StartBuild call counts cannot be
read by the proposed fixture under current restrictions. Late method wrappers would cancel
the ticket. Review whether read-only facade entry/return windows, bounded nested-frame/no-new-
admission traces, real ViewModel.NewBuildJob counts, public post-action object/selection/tooltip/
input behavior and source call-site review preserve their meaning. These are proposed observable
substitutes,not claims of exact scalar equality. Independently review17row payload/native model
and unnormalized matched histories;increase a fixture only for a demonstrated missing boundary.
If exact private guarantees are demanded,no implementation/retirement under current seams.

Piece2 can finish the DOCUMENTATION inventory while Q1/Q2/Q3remain open. Piece3 is dependency-
blocked on PRIMARY's explicit choice/coverage gate,not authorised merely by a complete index.
No code/fixture/catalog/risk/retirement changes occurred. Required current-doc link retention
and static check receipts are recorded in the appended TR06report/new packet; old-path evidence
will stay immutable after any separately approved retirement. Fixed-scope link checking is
not authority to scan/correct external history or immutable evidence.

### TR06 PRIMARY design selection — Q1/Q3 selected, Q2 user decision pending

After static inspection PRIMARY selects controlled runtime-interface delegation for Q1:
pass-through Storage.Revision installed before capture remains the actual captured provider;
flatEqual/matches adapters passed through the genuine AdmitStartupRecovery facade delegate
the real closure then inject the named newer action/throw at the specified boundary. Preserve
original q/ownerCurrent, return arity/errors and separate actual post-arm replacement refusal.
This is explicitly controlled dependency-injection safety coverage, not untouched native or
original private-function-identity execution. No surrogate owner/q/reader or guard bypass.

For Q3 PRIMARY selects read-only original ownerCurrent at facade entry plus public state,
physical bindings/tooltips and later input/hover/build behavior. Under unchanged source the
owner predicate's true conjunction includes consumed ticket; a nested frame alone is NOT
consumption evidence because updateBusy independently refuses reentry. Actual NewBuildJob
counts and admission traces replace exact original Refresh/StartBuild invocation counts;
private numeric epoch/hover equality is not claimed. Case traces/reached flags/assertions
must be checked OUTSIDE production pcalls to avoid swallowed test failures. The17row fixture
still needs empirical payload/model/oracle qualification before broad suite implementation;
size insufficiency is a PRIMARY gate, not an ad hoc case omission or architecture choice.

These are selected designs only, not implementation/runtime equivalence/retirement PASS.
The original case-map-final.json and earlier alternatives remain immutable historical evidence.
**Q2still blocks code:** no public widget/visual comparison proves exact post-AUTO private
ledger/seen/primitive/2048–4096/<=200constructor guarantees. PRIMARY asks whether to permit a
narrow E-only read-only private observer and short call-count windows in a dedicated
post-recovery budget check. No such exception is yet approved; no normal private/debug
instrumentation, source extraction or production/test-only API change is authorised. If
absolute no-private restriction remains, separately scope a genuine runtime refactor and
keep original normal startup source/owner until coverage can be preserved.

### TR06 revision2 — Q2 exception approved; bounded normal qualification next

User answered “Yes” to the narrow EXTENDED-only read-only observation/call-count exception.
The actual decision is recorded in baseline packet q2-user-design-approval.json. This changes
test instrumentation design within the same12paths, NOT permission to execute any E batch,
retire source or add production/test-only APIs. Original Q1–Q3proposal/history and immutable
case-map-final.json stay intact; this section supersedes only their pending-design status.

Q1controlled actual captured-provider/delegating callback and Q3public-observable choices
remain as selected above. Q2now retains exact startup-specific ledger/cost predicates with
lazy read-only setterLedger/setting lookup in own fixture closure graph and short restored
call-count windows around post-AUTO ScrollTo operations. Read-only Copy-argument classification
may distinguish heavy copies. No private epoch/owner/ticket probe, state mutation, source
extraction or profiling across startup/idle/suite. No debug observation in normal tests.
Original hook/mask/count must be restored on every exit before assertions/reporting. No old
threshold/callback requirement is waived. Independent review and actual E results remain later.

PRIMARY authorised bounded3A: explicit17row normal fixture qualification and a small staged
integration host, additive normal support/owner mapping/regressions/docs. Ehost path stays
absent and the Q2observer implementation/execution is deferred. Qualification must independently
establish rich payload/nonblank14cell/tree-slot coverage, real native→legacy behavior,
matched decline/manual oracles, saved-data/no-acquisition protection, fresh mutable instances
and actual runtime admission observations. Original normal startup source/owner remains.
If17rows fail a required boundary, return to PRIMARY with evidence rather than inventing
equivalence or relaxing a test.3Adoes not implement all245mapped groups or grant retirement.
The exact interim normal qualification manifest and six cheap groups are in TASKS revision2;
return before3Bfull replacement suites/long4. No runtime outcome or speedup is inferred yet.

### TR06 bounded3A first attempt — draft mapping, qualification NOT complete

Writer added only support.startup_dashboard/integration.startup and real module/helper/host
dependencies. Original components, retirement record and startup risk selectors are retained;
the normal integration owner is appended to display_ownership and collection_continuity. This
is qualification-only scaffolding, NOT implementation of the245-row replacement allocation.
Plans derive full76/integration21/unit3/extended23/affected73,46Lua inputs,zeroEhosts.

First actual normal two-host qualification: CookingPASS; startup3/6methodsPASS,3FAIL. Two
failures expect raw401where production bar ratio is0.401; native movement assertion expects
immediate offset3without driving the queued native frame. Auto/oracle/rich-tooltip assertions
beyond these points are NOT REACHED, not certified. The17row schema/input was accepted and
healthy control reached positive overflow/16created row objects/12visible roster checks before
the scroll assertion, but this does not prove the complete physical/tooltip contract. No size
insufficiency or production/API defect is established. No retry or post-failure code change.

Passed qualification families: lazy/fresh namespace/state isolation, QF01binding assertion
rejects intended corruption then restores/clean-reruns, and genuine admission facade delegates
real flat closure before actual newer Retain; original ownerCurrent true at entry, newer public
state preserved, no duplicate job and later manual recovery/input/tooltips work. This is the
selected dependency-injected safety/observable design, not untouched private callbacks or
private epoch/call-count equality. No extension of the Q2E-only observer exists in normal code.
Root lint19new line-length warnings/style on2new files also fail;46parses/integrity pass. Six
check groups4/6PASS,qualification and lint/styleFAIL. Full details/freeze/resume live in current
TASKS and appended testing report;PRIMARY correction continuation is needed before3Breview.

### TR06 bounded3A corrected qualification — normal fixture only

SAME writer final correction/recheck now passes all6cheap groups;previous failures remain
immutable. Explicit input-defined ratio/model quantities,actual queued native frame driving,
lexical default GUID order and normal branch-summary versus Shift path-ID diagnostic
expectations are corrected without changing production,fixture amounts,thresholds or parity
normalisation. Independent profession/gear metadata/knowledge accounting/provenance and
14cell applicability/nonblank facts are asserted,not generated from candidate output.

Fresh scoped normal receipt103936Z-d2c31840ba6e4c60a3e9914bd8608cb9 has Cooking13methodsPASS
and startup6/6methodsPASS.17rows cross12visible/16native-created-row boundaries,positive
overflow,queued3/0native destination binding,healthy/setup-decline controls and completed
native throw→oneautomatic ordinary source job. Exact matching0/3/0histories compare manual/
decline surfaces and all14cells/eight shown+hidden tree slots' normal/Shift tooltips;no hidden
dimension normalisation. Root/fresh/options graphs and tokens stay unchanged,acquisition0.
Lazy/fresh isolation,QF01intended binding assertion with cleanup/rerun and delegated-flat→
actual newer Retain/consume-conjunction/public post-action+liveness checks pass. Public job/
admission counts replace no private scalar identities;dependency-injected safety is labelled.

Plans still76/21/3/23/73,46Lua/zeroEhosts;old startup source/owner/risk/unit/supports stay
current and frozen. This does not implement all245groups or certify the Eledger budgets;
no Efile/observer/execution/retirement exists. Evidence packet103753Z-a61e0a80131f4b7cb6570028d92d1a12
contains exact manifest/reasons,all failed receipt hashes,fixture facts and full12freeze.
Overall2/8;PRIMARY qualification review and explicit3Bcontinuation required before broader code.

### TR06 bounded3B1 — normal S02–S05 implemented, E costs/retirement still pending

SAME writer completed12normal scenarios at17rows;retains all six3Aqualification methods/rich
assertions,now16startup methods. Additive complete status map:
`artifacts/validation-runs/20261206T104831Z-09049dfa060b41f9b07636d07afd8daa/scenario-map-final.json`,
SHA256 `cf19492c50b21d137cf0aedc9eefe2a9548069c724eca07203f3392c5b59d5f8`.
It references the original immutable245map/hash,all21original S02–S05canonical groups,the
exact new methods,seams/reached markers/ordinary assertions and pendingEcost/growth gaps.
All12markersPASS in final105538Z-451b4331e70147a6996e024384639908 startup16/16receipt;no
retirement/equivalence or implemented245group claim. Original source/owner/risk stays normal.

| Family | Exact normal scenarios | Implemented observations, distinct mechanisms | Still pending |
| --- | --- | --- | --- |
| N02 (4) | throw,persistent,stale,deferred | Actual completed-publication throw or zero-range readback;deferred readback restored after refusal,persistent trap remains installed. Retained/no dot-cyan,one next-frame actual admission/ordinary job,permanent physical legacy readiness,matched0/3/0manual+decline full surface/all14cells/eight shown+hidden tree slots/normalShift tooltips;300idle no job/admission/native retry,all saved graph/tokens intact/acquisition0. | Original8paired48/96growth rows,exact post-AUTOhidden ledger/setting/call budgets;normal parity does NOT waive these. |
| N03 (2) | healthy,decline | Reuses qualified native positive-overflow/16created-12visible/queued3/0bindings and setup GetScrollChildabsence→legacy;one initial job/no admission/300idle/data intact. | Original4rich controls. |
| N04 (3) | incomplete,migration,invalid | Before-completion fault differs from completed fault;actual row SetParentrefusal;actual invalid collector handle with no completed/empty rejected view NOT usable zero. All own created rows hidden or hidden-parent and ActionsReady gated for migration/invalid,before+afteridle. No later job/admission,known source preserved. | Original6rich containment rows;exact private flags not claimed. |
| N05 (3) | retained-error,source-reject,hover-pending | Retain+nativeRenderfault outside publication cannot arm;valid-handle collector revision rejection leaves original native capability/later liveness;actual earlier OnEnter/Leave permits recovery while separate explicit pending Refresh survives frame/no duplicate job/admission. Root/fresh/options/tokens/noacquisition checked. | No dedicated E rows invented for original3single48groups;shared post-AUTOcost/private-epoch guarantees are not inferred. |

NF01reversible public ActionsReadyfalse→true fault hits ordinary containment gate assertion;
NF02bounded own-frame callback invokes actual extra Refresh/NewBuildJob,ordinary idle assertion
rejects it. Both restore and clean-rerun;retainedQF01binding sensitivity still passes. These
are controlled public/fixture dependency faults,not source-rewritten production mutants or
client evidence. Reached flags/assertions execute outside runtime pcalls;no private debug path.

One initial15/16startup run had a trace coding error on absent pre-completion ui.rows,not a
meaningful kill. Raw receipt/source retained;now absent rows count remainsnil,notzero,and
stage presence is asserted outside pcall. Final sixgroups/65childrenPASS after all groups
reran;79children across attempts include that retained failure(78PASS/1FAIL). Catalog/probes
unchanged;plans76/21/3/23/73 and46Lua/zeroEhosts. Main2/8,return before3B2/S06–S12/Ecode.

### TR06 bounded3B2 — normal S06–S10 implemented,54cumulative scenarios

Writer normal PASS only,not independent review/retirement/245case equivalence. Additive
immutable map with77original S02–S10canonical groups,all54normal scenario IDs/source anchors/
seams/ordinary assertions/numeric observations/pendingE:
`artifacts/validation-runs/20261206T110442Z-c5bf481af1654ea6a65a4d3db019ee63/scenario-map-complete.json`,
SHA256 `9bc77427e2a55650081d68ecc6cff8de575d226a0e415be60ca3f69172eb7d39`.
Earlier map versions and original245map remain immutable. All prior16methods/12scenarios
rerun;now59startupmethods/54scenario markers PASS,plus all previous rich/sensitivity assertions.

| New family/domain | Actual normal protection | Observation and mutation limits |
| --- | --- | --- |
| N06all24causes as indexed above | Actual completed fault then named lifecycle/reference/value/input change;no successful stale admission/old job,opaque wrappers0. Refresh's intended second job finishes BEFORE oldtick,no further job.300idle no revival and safe manual liveness where applicable. | Rejected facade calls0or1 are NOT admitted policy. Exact input deltas are checked before post-input raw guards;original saved root/fresh graph/tokens still checked. Changed options/fresh/public references preserved,not erased/rebaselined. |
| N07one real saved update | Samehandle Storage.Apply(unspent37at101),real Revision17→18/Token advance,new observation/provenance retained,no old job/admission/reversion. | Post-WRITE whole-root snapshot with pre-write unaffected16character/catalog/fresh/options guards,explicit unaffected references/catalog count and16other tokens. Original global Verify is unchanged;no generic suppression flag. |
| N08clock/scheduler/legacy-paint | Real Now refusal/buildDriver.SetScript/row-label.SetText faults;reached/gated/no idle revival;faults restored then explicit Refresh→ready legacy/input-hover. | Public job totals1/2/2;dependency hits1/3/2,each admission-window query1. These are actual named dependency observations,not inferred exact private Refresh/epoch counts. |
| N09all13clocks | missing0queries;invalid modes1admissionquery/no job or laterreads,retained/gated/dot0cyan0;zero/integer1admission+3laterreads,ready/dot1cyan0or2;300idle no preflight retry,manual recovery. | Facade entry/return window separated from ordinary build reads;actual numeric stdout/JSON retained. No hook/private accessor/surrogate owner. |
| N10later clock loss | FirstNow200admits;all laternil still creates one ordinary job(total2),completed/nonretained/ActionsReady observed-only,dot1cyan0/no retry;restore clock/manual ready. | Actual1admission+3laterqueries,not an estimate or native/API proof. |

CK01reversible public Core.Integerfraction-acceptance fault on a fresh actual runtime
namespace hits intended ordinary `invalid admission clock must not enter ordinary job`
assertion,then restores provider/clock/factory and clean-reruns. Retained QF01/NF01/NF02
still pass. Controlled dependency sensitivity is labelled;runtime/setup errors are not kills.
Final sixgroups/65children PASS;191children across three positive candidates retained. First
two63-child candidates preceded durable numeric logs and explicit unaffected-reference guard
strengthening;all six groups reran on final bytes. No failure,cutoff,coverage or method removal.
Plans/catalog/probes/unit unchanged;S11–S12/Efile/Q2observer and rich Ecost/growth still pending.
Main2/8;return before3B3/long validation,original normal startup remains current.

### TR06 bounded3B3 — all normal S11–S12 domains, E still pending

Writer normal evidence ONLY;no independent review/acceptance/retirement. Immutable additive
`artifacts/validation-runs/20261206T113135Z-09e07e63d7304d0b8f89adac46adb869/scenario-map-complete.json`
SHA256 `1283b3ac6c60d094a7bd802e51fbf5d082d71a2a81d0edc50822f0946c45bbaa` maps **186normal domains
to all245original groups**,with original U policy-only connections/precise normal seams and
pending original rich Etargets. This does NOT mean 245rich-case equivalence or hidden-cost
coverage. Original proposal/245map/prior54domain map stay immutable,not rewritten as executed.

| New family | Actual normal protection and limits |
| --- | --- |
| N11ALL96 | Eight real boundaries ×return/throw×six actual newer actions. Visibility/combat RETURN;Check CALL before genuine delegate;captured pre-capture pass-through Revision RETURN;flatEqual/matches RETURN after original closures;actualNow RETURN;Integer RETURN only after admissionNow. Q1controlled-dependency adapters,NOT untouched-client execution/debug hooks/surrogate predicates. Original q/owner/reader retained. |
| N11owner/action state | Original ownerAtEntrytrue includes consumed ticket conjunction;absence of nested frame alone is not evidence(updateBusy). Actual action THEN selected identity/public snapshot THEN optional throw. Snapshot checks rows/completed/job/presentation/retained/offset/selection/source/options/publicrefs,renderedsurface+physicalrowidentities,actual tooltip style.SetOwner arguments/shown/text/linesref+rawcontents. No old job/admission/clobber/300idle retry;restoredeps→newjob/manual/input/richhover liveness. Empty newsource preserved then explicit valid fixture restoration. No private hover/epoch equality or exact Refresh count claim. |
| N12ALL36 | 24late(4boundaries×3modes×2throws),4inside actualNow(options/source×2throws),2postarm reader replacements(before/insideNow),6raw modes(added/removed/table/metatable/false-metatable/17extras). Every distinction retained;E later retains all72paired richrows. ActualApply37at201/newToken/Revision17→18 in10source rows;not a revision-only simulation. |
| N12input/raw protection | Cheap PUBLIC refs unchanged;independent shallow expected deltas plus post-input raw graphs protect real updated state. Original fresh/catalog/unaffected16character/token guards retained;source writes use explicit post-WRITE guards,not blanket Verifydisable. Opaque replaced readercalls0;ownerAtEntryfalseonly pre-entry replacement,not a captured-reader boundary test. Raw snapshots use next/rawget/rawequal;LuaUnitassertIs uses~=and is unsafe for distinct trapped tables. False-metatable marker remainsfalse(notnil),all17keyschecked,actual traps0includingidle;no deep equality on trapped graphs. |

All prior59methods/54scenarios/rich assertions/four sensitivity probes retained. Now194methods/
186unique scenario markersPASS;method totals are observed,not an assertion-count certificate.
RO01/DR01delegate original public facade unchanged then introduce ACTUAL forbidden Refresh,
not a fake owner/result/reader;intended ordinary no-old-job assertions fail. RT01deliberately
reads missing key INSIDE actualNow after raw mutation;real__indextrap increments/throws and
OUTSIDE ordinary trap0assertion fails. Frozen Kill restores exact dependency and clean-reruns
same case;no swallowed-error/setup/wrong-marker kill. All seven probes expectedRED/restoredGREEN.

Final code6/6groups/65of65childrenPASS;all128checkpointchildrenPASS,0failed/incomplete/unrun.
Final preservation receipts/results in linked packet. Preliminary
63-child positive candidate retained before source-justified tooltip owner guard correction
(frozen Widgets storesstyle.SetOwner,notowner scalar);all sixgroups rerun on finalLua. Startup
194methods90.402s locally/no cutoff;not a rich/E/native/API/performance/whole-suite claim.
Catalog/probes/unit/runner/dispatcher/supports unchanged;Efile/Q2observer absent. Main2/8;
RETURN before Eimplementation/4. All pairedgrowth/ledger/seen/call/setting guarantees PENDING.

### TR06 bounded3C1 — shared lazy case factory, normal17 revalidated

Only source preparation and normal17execution;no actual48/96fixture/case/smoke,Ehost or Q2
observer. Fixture.New accepts explicit fourth rowcount(default17;17/48/96only),payload/native
richstage/known-token loops use authored size. Existing194methods/assertion/scenario bodies
moved into fixture.Suite(lu,size);normalhost returns Suite(lu,17). Each factory call owns fresh
closures/method tables and a fresh mutable fixture facade,whose New captures configuredsize.
New/Boundaries/NewOriginal sensitivity replacements cannot alter another suite/base fixture.
No executable integration/legacy source loading/extraction or production API added.

Normal194names matched EXACTLY before runtime. Token comparison preserves oldcase/helper
bodies except account-size/order changes and extension of existing lazy/fresh qualification;
literal raw17extras/pool16/visible12/cell14/tree8 semantics unchanged. Expected ordering derives
only from authored startup-N GUID strings(current1first,then lexical),not model output;at17
matches prior explicit order exactly. Fresh/lazy/facade qualifier uses a controlled helper-
argument SPY solely to expose its own mutable facades,not a fake target API or sensitivity
result. All seven REALnormal probes still fail intended ordinary assertions/restore/cleanrerun.

Final normal194/194methods,186/186domain markers PASS;96N11+36N12numeric observations identical
3B3. Immutable additive status map with actual moved anchors/U/N/allpendingEconnections:
`artifacts/validation-runs/20261206T222530Z-aa53d9cdb66549678cfa701864280745/scenario-map-complete.json`,
SHA256 `884012a5f0c0b21823e96bbff8148f5b636153dfc7d6fbb0a133652d47f2423a`.
See method-identity-rerun-before.json/source-anchor-moves-final.json/lint-correction-proof.json
in same packet. Old245map/staticproposals/prior executed maps remain immutable;source move
alone is NOT evidence of behavior equivalence. All original pairedgrowth/richE/hidden budgets
remain PENDING;original startup source/owner/risk stays normal/current.

One first-attempt W431lintfailure retained:facadeF shadowed baseF. BASEbinding renamedfixture,
case/facadebodybytes unchanged,no suppression. All sixgroups rerun on finalsource;final6/6groups/
65of65childrenPASS,0failed/incomplete/unrun on finalsource.47later selected first-attempt static
checksNOT_RUN,not converted toPASS;all81spawned80PASS/1retainedFAIL. Finalresults in linked packet.
Startup72.237s locally vsprior90.402s,no cutoff or causal speedup/whole-suite/client claim.
Main2/8,reviewacceptanceNone;RETURN before3C2/Ehost/observer/actual48or96execution/4.

### TR06 bounded3C2 — E authored, ALL actual E remains NOT RUN

New local Ehost registers exact sharedSuite methods for **214rich original rows across212
methods**:E02=8,E03=4(two complete both-control methods,NOTfour runs),E04=6,E09=26,E10=2,
E11=96at48,E12=72paired48/96.31original S05–S08rows stay protected normally. Fresh suite/
facade on every richmethod invocation;missing/duplicate registration fails loudly. Shared
fixture/normalhost/unit remain byte-exact3C1,normal194identities/186domains/sevenprobes intact.

Additive implementation-status map:
`artifacts/validation-runs/20261206T225145Z-db40176ee41442a6a6b980f4a92a6d89/scenario-map-complete.json`,
SHA256 `e7641889e246524dcac2b7b1d18adf553ce07b15df541bc646793b666af7b072`.
E-authoring-inventory.json connects214rows/all245original groups/U/N/seams/sourceanchors,
31N-onlyrows,eightdedicatedbudgetcases andfiveobserver-safetymethods. All225E methods are
STATICexpected registrations,NOTimported/invoked;no48/96runtime orobserver smoke. Canonical
proposal/245map/prior evidence remain immutable;authored connection is NOT Ecoverage.

Eight dedicated post-AUTO budgetcases(4modes×48/96) retain freshactualauto+same-modeexplicit
manual+declineoracles,mappedScroll3then0windows and afterEACHhook richsurface/14cell/eighttree/
normalShiftparity. All data/token/noacquisition/native/job/admission/300idle guards outsidehook.
LocalE-only observer resolves setterLedger/setting descriptors lazily once percase through
boundedfunction-only graph(256functions/4096slots/depth16,nearestcomplete depth),fails missing/
ambiguous/incomplete targets,never privateownership/epoch/tablegraph mutation/extraction.
Re-reads CURRENTledger aftereachpaint. Original constructor/actualpublic/widgetidentity calls,
oneCopyarg1read onlyatCopycall;no wrapper instrumentation. Exact Render1/Check24/widget700/
Clock1/Estimate12/noheavywork0/setting200 andvalid-noseen-primitive-countagreement/2048/4096
predicates preserved,not replaced with pixel parity. Hook/mask/count restored on return/body
throw/failedassertion before reporting;authored3restorationmethods×twoinheritedvariants and
8ledger+13counterordinaryassertion sensitivity faults. ALL these Epredicates/cleanup/kills
are NOT RUN;static/normal success does not certify them.

Catalog adds ONLY extended.startup and two existing risk memberships;old owners/triggers/
risks/Cookingretirement retained. Three newreal-repository Pythonselection/profile/token
probes retain105oldnames(total108). Plans derive77/21/3/24/75,47Lua/oneEhost. Fullincludes E
parse/lint but excludes execution;affected/extended selectingE requirefreshbatch approval.
Python temporary authored E simulations are NOT realrepo Eexecution/human permission.

Freshnormal194methods/186domains/sevenREALprobesPASS,96+36numeric traces unchanged3C1.
Final6/6cheapgroups/66of66childrenPASS,0failed/incomplete/unrun on finalsource;ALLactualE NOTRUN.
Firstmissed defaultdiscovery
count29→30runnerfailure retained,not a semantic fork;allfinalgroups rerun. Futuregate manifests/
tokens/reasons in future-gates.json are displays ONLY. Previous comparableE55.5min PLUSUNKNOWN
newcost is not an approvedduration/estimate. RETURN before4;review/acceptance/retirementpending.
Main3/8complete(Planning,Documentation,Implementation AUTHORING/static-normal ONLY);noactivejob.

### TR06 bounded4S1 — approved two-workload allocation, authored NOT RUN

The user-approved4S separation replaces ONLY the single-workload constructor-budget claim.
The historical225-method runs/217PASS8FAIL/23unruncommands remain exact evidence: their rich
return windows recorded313, not a silently accepted new limit. New inventory is233expected
methods (212matrix/214rich domains+8rich post-AUTO+8canonical budgets+5safety), NOT233executed.
All31N-onlyrows and normal194methods/186domains/sevenprobes retain their case bodies.

| Risk / lineage | New authored owner, scope and wrong-code witness |
| --- | --- |
| H09–H10/H23payload and identity | `NewLegacyBudget` explicit saved projection plus independent E assertions for all8patterns,48/96GUID/token identities, first15lexical order, original four-tab aggregates/colours, gear/skill/amounts/recharge. Wrong profession order, shared Moxie ID, missing recharge relabelled0, digit instead of atlas or wrong aggregate fails ordinary qualification assertions. Default rich payload remains separate and unchanged. |
| H11–H14/S02recovery, surfaces/tooltips/current/cyan/idle | All214rich domains including8E02rows remain;8`testRichPostAuto_MODE_SIZE` preserve rich3→parity3→0→parity0 and every prior safety/parity guard. Canonical8also assert own saved facts/current dots/cyan and independent manual/decline full0parity after identical3→0 histories. Wrong binding, glyph, colour, estimate gain or foreign hidden tree fails authored projection/parity checks. |
| H15–H16post-AUTO operation/ledger/constructor demand |8`testLegacyBudget_MODE_SIZE` use explicit legacy-equivalent inputs and consecutive measured3→0. Render1/Check<=24/widget<=700/Clock1/Estimate<=12; Active/Read/Heavy/Build/Sort/Create0; both ledgers valid/no seen/fn+scalar tuples/exactcounts/<=2048widgets4096entries; unchanged nonnegative integer setting<=200. A201observed count fails constructorBound. No manual-fallback risk transfer, warmup, timed parity or new threshold. |
| Rich varied setter/hidden/newly-shown risk |8rich post-AUTO methods keep first-window bounds, both ledgers, all per-destination parity/data/no-retry/idle. Return constructor evidence remains typed finite nonnegative integer, explicitly informational; invalid evidence fails, but there is NO rich<=200/313or alternative ceiling claim. |
| Observer restoration/validator sensitivity |Five old safety methods retained; same original constructorBound and genuine201fault, all prior intended EC/ELmarkers. Same bounded two-target read-only Q2observer/actual identity windows/Copyarg1only, restored hook/mask/count before assertions/logs; exception now16cost cases only, never normal/import/idle instrumentation. |

For EACH MODE∈{throw,persistent,stale,deferred},SIZE∈{48,96}, old
`TestStartupPostAutoBudgets.testPostAutoBudget_MODE_SIZE` has TWO explicit successors:
`TestStartupRichPostAuto.testRichPostAuto_MODE_SIZE` (original rich workload and rich history,
constructor informational) and `TestStartupLegacyBudgets.testLegacyBudget_MODE_SIZE`
(canonical inherited200 obligation). Neither is a renamed old PASS; all16new cost methods
are NOT RUN. The212matrix method names and five safety method names are unchanged.

Input provenance: the approved4S table in the testing report transcribes
`legacy_ready_scroll.lua:63–95`, `startup_recovery.lua:89–124`, base SelfTests slots/skill/
currencies/gear538–674, Inscription aggregates6878–6913/7093–7099 and K09specs20220–20598.
Moxie IDs are independently transcribed per profession from static `Data.lua:103–124`.
The fixture and E assertions contain separate literal tables; neither loads/extracts those
old helpers nor derives expected order/amounts/colours from production/model output.
Current-first lexical order is authored as1,10…19,2,20,21,22 for the first15rows.

Equivalence is rendering/setter-demand projection, NOT byte-identical scanner output, raw
native acquisition history, full unlock/cost/perk tree topology or every legacy tooltip line.
Four real-ID aggregates retain ordered IDs/purchased/capacity; representative synthetic
single-branch metadata supports ordinary storage/tooltip construction. Omitted full topology/
raw records are outside the focused budget claim; varied topology/binding/provenance safety
stays mapped to unchanged rich cases. No copied executable alias or production API was added.
Root/data/token/no-acquisition guards apply to both workloads with fresh independent fixtures.

Static lineage/provenance/source preservation evidence and actual four changed-Lua check
results are linked from the current TASKS4S1packet/report. No E import for inventory, new normal
runtime, observer smoke or performance acceptance. PRIMARY checkpoint review gates4S2; all
real E still requires new warned user approval. Main3/8;original startup remains normal/current.
4S1check status:0/4PASS,4NOT_RUN;the chosen maintained-wrapper gate refused before any child
because lint/style argv include the Ehost path. No assertion/fixture/observer was executed and
no workaround/retry followed. Authoring/inventory are static evidence only;PRIMARY must resolve
the invocation route and review this checkpoint before4S2.
4S1R update: PRIMARY disposed the wrapper issue with two exact parse-only commands;2/2PASS,
oldfourNOT_RUNunchanged. Zero-purchase activeEntry now selects unlock/rank1,positive spend/rank
unchanged. Independent activeEntry assertions are NOT AUTHORED: the qualifier's post-Storage
projection omits node/activeEntry;PRIMARY must specify an approved pre-compaction observation
route. No new method/count/risk reallocation or runtime/storage-validity acceptance is claimed.

4S1Q update: PRIMARY adopted a required read-only E-owned callback on `NewLegacyBudget`'s
exact authored inputs before unchanged ordinary Storage.Apply. Fresh auto/manual/decline
callbacks independently assert raw identities/four tree aggregates/complete/childrenComplete/
path IDs/totals/unlock-spend IDs/unlock maximum/node purchased rank and actual activeEntry:
zero=>unlock/rank1,positive=>spend/purchased. Post-construction rows/trees/zero/positive guards
require size/4size/10*(size/8)/22*(size/8) per construction. No raw references retained, copied
receipts, normal route, private reads/hooks or new methods. Existing saved/model assertions
remain; saved complete/childrenComplete are Storage-reconstructed, not proof of raw booleans.
Missing assertion authoring is now addressed; assertions remain NOT RUN. Two fresh syntax
checks PASS2/2;originalfourNOT_RUN unchanged;rootlint/style/normal/E/review remain pending.

### TR06 bounded4S2B — code behavior versus retired configuration policy

User-approved behavior-first correction intentionally retires three setup predicates:
the exact vendor-pattern occurrence count in `.luacheckrc`, exact `.styluaignore` bytes and
the prohibition of literal `ignore =`. No replacement config snapshot, parser, pattern
allowlist or equivalent fixed ignore-policy guarantee is claimed. Configuration may evolve.

| Predicate / risk | Authored code-behavior protection and limit |
| --- | --- |
| Pinned dependency identity/refusal | Renamed `CatalogTests.test_pinned_vendor_identity_and_foundation_refuses_changes` retains actual vendor SHA checks and wrong-hash foundation refusal. No configuration body is read by this method. |
| Discovery → ownership → complete static inventory | New `CatalogTests.test_real_discovery_tracks_owned_lua_additions_and_missing_inputs` uses real filesystem discovery in a temporary catalog: four nested addon/support sentinel Lua additions first fail unowned, then owned full/affected plans require all nine independent Lua parse IDs/argv and all four static roots. Additions are not runnable commands. |
| Missing owned input → fail-closed/no execution | Removing the temporary support input while retaining its owner must produce BLOCKED/empty commands/exact missing-input reason. Attempted blocked-plan execution returns2 without output creation or child launch. |
| Configuration-change impact selection | Extended `test_actual_tooling_affected_plan_never_selects_addon_runtime` includes `.stylua.toml`; all three config hints select foundation/lint/style/whitespace and runner regressions, never addon hosts/legacy execution. No config-body expectation. |

These regressions test maintained runner behavior, NOT actual formatter/linter ignore
coverage or frozen formatting options. Ordinary root lint/style remains separate validation
with current protected configs. Existing support/dependency/ownership/pruning/no-follow and
process-failure protections remain unchanged. Wrong discovery roots, stale parse inventory,
ignored unowned additions or missing mapped inputs are intended negative witnesses, not
claimed executed mutation kills. One addition/one rename/one extension expects109methods;
authored count is not a PASS quota. Earlier108tests107PASS/1FAIL remains historical evidence.

4S2B writer results: final109runner methods PASS, including the new real-filesystem composed
regression and renamed/extended methods. These are host regression results, not native/API
evidence or proof of actual formatter ignore coverage. Three retired setup predicates stay
retired; protected configs were not changed. Final root lint/style and47Lua/vendor syntax/
offline checks PASS;normal194methods/186domains/seven intended probes PASS. Final six groups
remain PARTIAL:64/66commandsPASS,one whitespaceFAIL on protected AGENTS.md:14 and one final
current-checkerNOT_RUN. No instruction fix/retry. Two earlier mechanical own-E lint/style
failures and full required reruns remain recorded;all233E/canonical callbacks remain NOT_RUN.

### TR06 startup retirement mapping

PRIMARY accepted independent stage5 full-twelve-path review PASS, then explicitly granted
bounded6A mechanical retirement of ONLY `tests/startup_recovery.lua` and `fixture.startup`.
The absent source maps, in this exact catalog order, to `unit.startup`, `integration.startup`,
`extended.startup`. The last remains mandatory E for affected retirement/shared-risk changes;
ordinary full/integration exclude its execution, while full retains its syntax/lint coverage.
No other owner, dependency, trigger, risk, schema, replacement case or legacy suite is retired.

Immutable original source SHA256:
`7380e2087d4c3b3bab96d502fc4b8bd62109e1bc001c9cad144be564217623d7`.
The [accepted dirty baseline](../../artifacts/validation-runs/20261206T042102Z-43d9a4e0c71c41debbfc866db9f6e67a/tr06-baseline.json)
is SHA256`bf203f4b4136d090ce27e4db9b6718d73b8c3fd3b0ddcf61d66216e262f3d20d`;
its [original startup before-image](../../artifacts/validation-runs/20261206T042102Z-43d9a4e0c71c41debbfc866db9f6e67a/before/tests/startup_recovery.lua)
is evidence only, never a runnable replacement alias or source loader.
The [complete245-group lineage](../../artifacts/validation-runs/20261206T225145Z-db40176ee41442a6a6b980f4a92a6d89/scenario-map-complete.json)
and the earlier S01–S12/H01–H29 maps remain immutable; the following summarizes their current
owners without replacing their detailed assertions/fault witnesses.

| Original group / risk | Replacement protection retained |
| --- | --- |
| S01/H01–H10/H23 setup, identity, observation and read-only invariants | Fresh actual-runtime fixture/normal qualification and canonical independent input assertions; unit admission policy is not a UI substitute. No acquisition/source/token mutation, lazy isolation and independent oracles retained. |
| S02 eight paired native failures | Normal four-mode recovery at17; eight paired E02 rich domains plus eight rich post-AUTO and eight canonical budget cases. |
| S03 four healthy/decline controls | Normal controls and two E methods covering four paired domains; not four E method executions. |
| S04 six fail-closed domains | Normal three mechanisms and paired E six domains, including physical migration and invalid/incomplete refusal. |
| S05 three retention/source/hover-pending distinctions | Normal N05, not dropped or silently moved to E. |
| S06 all24 cancellation causes | Normal N06 with actual named public mutations and stale-continuation refusal. |
| S07 actual saved-token update | Normal N07 preserves authored update and unaffected tokens. |
| S08 three rebuild failure mechanisms | Normal N08 with reached dependencies, idle refusal and restored manual liveness. |
| S09 all26 paired clock domains | Normal13clock domains plus complete paired E26. |
| S10 two later-clock-loss domains | Normal N10 plus paired E2, observed-only semantics retained. |
| S11 all96 reentrant interactions | Normal96 and E96 rich matrix; genuine delegated boundaries/new-owner actions and return/throw distinctions retained. |
| S12 all72 paired drift/Now/reader/raw-option domains | Normal36 and paired E72, including actual Now mutation, replaced-reader refusal and metamethod traps. |
| H11–H16 post-AUTO presentation/cost/ledger/idle | Rich8retain3→parity3→0→parity0 and informational constructors; canonical8retain initial0parity/consecutive measured3→0, unchanged<=200 and both flat/data/no-retry/idle guards. Same bounded Q2 targets; five observer-safety methods/genuine201 fault retained. |

All245 original groups and31normal-only rows remain mapped; normal194methods/186domains/
seven intended probes and E233methods/214rich domains are not reduced. Canonical input fidelity
is the approved rendering/setter-demand projection, not full native topology/acquisition history/
every tooltip sentence. Existing unit policy protection, Q1/Q3 genuine delegation, Q2 E-only
bounded observation and the three explicitly retired setup-freeze predicates retain their
reviewed limits; no new private epoch/native API guarantee or formatter-ignore certificate.

#### Historical6A checkpoint evidence

The following stage5/oldE3/56cheap-check paragraphs preserve the6A checkpoint state; their
then-pending6B/7/8 runtime statements are historical, not the current gate status.

[Stage5 review](../../artifacts/validation-runs/20261212T100443Z-c7f67dcae1624c14938ef617fb39af9c/bounded5-review.json)
was independent read-only PASS for conditional retirement readiness, not fresh runtime tests
or final acceptance. The [pre-retirement E3 receipt](../../artifacts/validation-runs/20261212T052601Z-38ce78e85a6c4620b749a9f7ce506b9c/results.json)
has24commands/233E methods PASS, canonical167<=200 and rich313informational. Those old-candidate
results stay unchanged and are NOT post-retirement PASS.6A runs only its approved cheap checks;
6B actual affected/required-E verification still needs fresh exact-scope/cost warning and user
answer, followed by7review and8fresh primary gates. Original failures/denials and before-images
are preserved; no other retirement, Git/native/install/release authority follows.

6A execution return:56/56approvedcheapcommandsPASS,110runner methods (including actual
retired-startup hint/deletion planning under synthetic Git isolation),30current methods/
216negativefixtures,25unit methods and46Lua parses. Root lint/style/whitespace/offlinePASS.
Actual affected plan remains BLOCKED on preserved AGENTS instruction changes; synthetic
selection regression PASS is not an actual affected runtime/permission claim. E233/normal194
case bodies remain unchanged but post-retirement runtime is NOT RUN;6B/7/8gates still required.

#### Current final post-retirement verification

The independent [final stage7 full-twelve review](../../artifacts/validation-runs/20261212T121407Z-770aafe43453432cab8c8cbb4773f81f/bounded7-review.json)
is COMPLETE/PASS for static readiness, accepted by PRIMARY. Under the user-approved ordering
amendment, remaining6runtime obligations moved to8 and were discharged by PRIMARY's actual
complete profiles—not omitted or recorded as an affected-profile PASS:

| Final PRIMARY gate | Actual receipt / outcome |
| --- | --- |
| Normal full75 | [8A receipt](../../artifacts/validation-runs/20261212T121622Z-060ae5f800844fff889774b6d719a80f/results.json):75/75PASS,0FAIL/INCOMPLETE/NOT_RUN;monotonicgate1592.184s(~26.54min). |
| Freshly approved extended23 | [8B receipt](../../artifacts/validation-runs/20261212T124747Z-dc017c9b175b48ab90652b8420f49e34/results.json):23/23PASS,E233/233PASS,0FAIL/INCOMPLETE/NOT_RUN;monotonicgate1829.642s(~30.49min). |

The8B run recorded32typed windows/16complete summaries:all8canonical constructor returns
167pass unchanged<=200;all8rich313returns are informational, not<=200certified or a new
ceiling.21intended counter/ledger assertion RED markers restored GREEN. Raw callback counts,
ledger fields and hook identities were not dumped; completed233successes plus unchanged
reviewed source establish guard reach/restoration, not invented typed values or native APIs.
The245lineage/normal194-E233domain decomposition, Q1/Q3 delegation, Q2 E-only observation,
approved projection/full-topology limits and retired setup-policy boundaries remain intact.

Fresh8B permission is CONSUMED;no further E batch is authorised. Actual affected stays
BLOCKED/NOT_RUN on preserved AGENTS instruction changes; full/extended complete-profile
coverage under the explicit user amendment is not affected READY/PASS. Current membership
remains16legacy/46Lua/full75/integration20/unit3/extended23.

Historical monolith1754.459s versus final normal77.151s/E216.022s is local different-run/
layer/workload lineage, not a controlled benchmark/native speedup. Full26.54min still exceeds
the5min target; optimization remains OPEN/deferred outsideTR06, with no thresholds raised or
coverage removed. Pre-retirement receipts/failures remain historical and unchanged.
Runtime gates and stage7 review are complete. Current TR06 acceptance
and subsequent review dispositions are maintained in [TASKS](../../TASKS.md) and the
[testing redesign report](testing-redesign.md). This map grants no writer or whole-redesign
acceptance, Git/native/install/release or other retirement authority.
