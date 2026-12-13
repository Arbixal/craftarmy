# Test categorisation and current validation coverage

Policy: [PLAN D13](../../PLAN.md#d13--meaningful-efficient-tests-through-one-maintained-runner-).
Executable ownership/dependencies/risks: `tests/validation_catalog.json`.
Commands and safety: [runner guide](../../tools/README.md).

## Current coverage

TR01–TR06 are complete. Three unit hosts, two migrated normal integration hosts and sixteen
legacy standalone Lua suites remain. Startup has additional required extended-only coverage.
Normal full validates extended source syntax/lint without executing it. Extended execution
always requires fresh batch approval, including when selected by affected dependencies.
No further split, retirement or coverage reduction is authorized by this reference.

### Current structural contracts

`tools/check_current_structure.py` and its focused regressions replace obsolete task-context
checks. `tools/check_diagnostics.py` remains maintained.

| ID | Maintained protection |
| --- | --- |
| C01 | Required source, host, checker and documentation paths exist as safe regular files. Presence does not certify historical document contents. |
| C02 | All three TOCs have exactly one first `Interface: 120107` header and valid content/newlines. |
| C03 | Metadata well-formed/nonduplicated; explicit accepted versions, titles and closed GuideProbe metadata. |
| C04 | Exact Lua load order, no duplicate/missing/unsafe entries or file/ancestor symlinks. |
| C05 | Production sole DB `CraftArmyDB`, Diagnostics sole DB `CraftArmyDiagnosticsDB`; no unexpected dependency/loading/persistence directives or placeholders. GuideProbe has no DB/dependencies. |
| C06 | Production DB naming consistency excludes fixture sentinels. This naming scan is not a complete data-flow/write audit. |
| C07 | Maintained probe files/TASKS hygiene, and private-path disclosure checks on named probe files. Cosmetic Markdown whitespace is advisory; unsafe/unreadable operational guidance remains substantive. No blanket secret scan. |
| C08 | Single GuideProbe report `probeVersion = "0.1.2-dev"` matches explicit provenance contract. |
| C09 | Production TOCs do not reference either development addon; source isolation is not release-archive inspection. |
| C10 | GuideProbe directory is exactly TOC + Core/Capture/SelfTests/Commands; runtime sources contain no production/Diagnostics DB or host loader/filesystem imports. |
| C11 | Probe operational guide retains development-only/release/native/installation/UNVERIFIED warnings; unsafe/missing/unreadable guidance fails. Warning presence is not action permission or packaging proof. |
| C12 | Bounded current-document local link/anchor/containment checks; cosmetic link findings advisory. External, ignored/private and historical/unscoped contents remain unverified, not recursively certified. |
| C13 | Current Interface/version/order predicates replace exact inverse-header/whole-task hash comparisons. Harmless allowed comments are not arbitrary-byte failures; GuideProbe keeps its closed parsed manifest. |

Current load order:

- CraftArmy `0.2.0-mvp`: Core, Storage, Data, Knowledge, Collectors, KnowledgeCheck,
  Details, ViewModel, Dashboard, SelfTests, Commands.
- Diagnostics `0.1.1-diagnostic`: Core, Probes, SelfTests, Commands.
- GuideProbe `0.1.2-dev`: Core, Capture, SelfTests, Commands.

All entries have `.lua` suffixes. SelfTests is still packaged in CraftArmy: its eventual
separation requires implementation, not a documentation-only manifest change.
The shared runner owns the maintained Markdown allowlist; new Markdown is not automatically
link-certified. Instruction edits produce notices rather than blocking unrelated validation.

### GuideProbe behavior behind structural declarations

Retained `tests/guide_probe.lua` protection includes exact/over field-byte-frame limits,
actual per-frame read/local-work/counter accounting, all eight fixed candidate pages and
independent29-ID oracle, truthful processed/coverage metadata, nullable raw fields, strict
grammar, current export provenance, load-time forbidden-call traps and no automatic page
continuation. Slow/backward/unavailable clocks, detach/combat/callback latency and reentrant
replacement preserve the previous capture and newer owner. Fakes do not certify client API
shapes, hardware permissions, native timing or arbitrary dynamic data flow.

## Frozen context proofs kept historical

Exactly `tools/check_dashboard.py`, `tools/check_guide_probe.py` and
`tests/interface_metadata.py` remain execution-prohibited `historical_snapshot` catalog
records. Do not run/rebaseline them to recover their obsolete task/checkpoint layout.

| Former proof | Current treatment |
| --- | --- |
| H01 diagnostic packet reconstruction/hash normalization | Old candidate evidence, not current Diagnostics correctness; current metadata/naming/manifest checks remain. |
| H02 GP01/IF01 contracts, HEAD/index, protected-file and TASKS marker hashes | Completed task-context proofs, not standing file freezes or permission to inspect old/private inputs. |
| H03 historical ownership/run-state privacy slice/report hygiene | Current required-path and scoped probe hygiene remain; no new whole-TASKS privacy claim. |
| H04 exact414/reviewed766 fixture reconstruction | Old byte identity is not a behavioral oracle; complete meaningful GuideProbe fixtures remain. |
| H05 exact inverse Interface transition/arbitrary-byte immutability | Current header/version/order/isolation checks replace old transition snapshots. |

The runner intrinsically refuses direct/injected execution of those records. No other
missing/unmapped/failing current check may opt out by being relabelled historical. Historical
checks stay in the tree; documentation migration does not rewrite their source or revive them.

<a id="tr04-admission-policy"></a>
## Recovery-admission policy units

`Dashboard.AdmitStartupRecovery` is a real runtime-used helper, not a test-only API.
Units cover the independent44-event oracle,27owner checks/10captured reader calls, complete
13clock modes, callback error/truthiness boundaries, every refusal/reentry position, raw-map
types/metatables/keys/values/counts,0/16/17entry limits and same-reference drift.
They preserve original false/nil options fallback/callback order and use fresh minimal
records, no widgets/account graph/private access. Fault probes require intended assertion
failure and clean restoration; loader/runtime failures are not kills.

These units do not prove real arming/consumption, full widget/hover/source ownership,
ordinary later-clock-loss builds or native behavior. Actual lifecycle integration remains.

## TR06 startup retirement mapping

The retired `tests/startup_recovery.lua` maps, in catalog order, to `unit.startup`,
`integration.startup`, `extended.startup`. Shared-risk/helper/retired-path impact selects the
mandatory extended replacement. Missing/empty/failing replacements never become success.
Original source and earlier versions are in Git, not generated before-image dependencies.

| Original family | Current retained protection |
| --- | --- |
| S01/H setup/identity/read-only invariants | Fresh genuine-runtime normal fixture and independent canonical input assertions; no acquisition/source/token mutation. |
| S02 native failures | Four normal failure modes at17rows; all eight paired rich recovery domains, eight rich post-AUTO cases and eight canonical budget cases in extended. |
| S03 healthy/decline controls | Both normal controls and all four paired rich domains. |
| S04 incomplete/migration/invalid refusal | All three normal mechanisms and six paired rich domains, including physical containment. |
| S05 retention/source/earlier-hover/pending distinctions | Normal integration, not dropped or E-only. |
| S06 cancellations | All24real public lifecycle/reference/value/context/wrapper/combat causes normal. |
| S07 token update | Real Storage.Apply revision/token change; deliberate update/unaffected tokens survive. |
| S08 failed rebuild/manual recovery | Clock/scheduler/paint faults, one consumption, no idle retry and restored manual liveness normal. |
| S09 admission clock | All13normal modes and26paired rich domains. Missing/invalid are not zero; one protected read. |
| S10 later clock loss | Normal plus both rich sizes: observed-only ready, no unsupported cyan or renewed ticket. |
| S11 reentry | All96normal and96rich boundary×throw×new-owner interactions, preserving newer state. |
| S12 same-reference drift | All36normal and72paired rich drift/actual-Now/replaced-reader/raw-option domains, including zero metamethod trap calls. |
| H presentation/ledger/cost | Rich8keep3→parity3→0→parity0; canonical8keep initial0parity then consecutive measured3→0, unchanged constructor≤200, flat ledger/data/idle safety and both matched oracles. |

Normal coverage has194methods/186domains/seven intended probes. Extended has233methods
including214rich domains, both eight-case budget workloads and five observer-safety methods.
Counts describe reviewed decomposition, not acceptance quotas.

### Observation and equivalence limits

- **Q1:** captured Storage.Revision plus delegated genuine flatEqual/matches callbacks inject
  named newer actions after real delegate return. This is controlled dependency-injected
  safety coverage, not untouched private-function identity or a surrogate owner/reader.
- **Q3:** genuine ownerCurrent at entry, public physical bindings/tooltips/later input and
  actual NewBuildJob/admission traces replace exact private epoch/call-count equality.
  Assertions/reached flags are checked outside production pcalls.
- **Q2:** only dedicated extended budget checks may use the narrowly approved read-only
  setterLedger/setting lookup and short restored call-count windows. No source extraction,
  private state mutation, owner/ticket/epoch probe, normal debug hook or production test API.
  Original hook/mask/count are restored on every exit.
- Canonical48/96inputs independently reproduce the legacy rendering/setter-demand projection:
  eight-pattern order, four real-ID tree aggregates/palette, constant skill/currency values,
  slot metadata and Inscription-only recharge. They do not recreate full native topology,
  acquisition history or every legacy tooltip sentence. Rich varied topology remains covered.
- Final canonical constructor counts167met≤200; rich313counts were informational, never
  certified against200or made a new ceiling. No threshold was raised.
- Exactly three setup-freeze predicates were intentionally retired: literal vendor-pattern
  count, exact `.styluaignore` bytes and prohibition of literal `ignore =`. Real discovery,
  ownership/static inventory, missing-input refusal, affected config selection and pinned
  dependency identity remain. These do not certify arbitrary formatter/linter ignore rules.

TR06 review and final normal/approved-extended runtime gates completed. Full still exceeds
the five-minute target. No further extended permission or whole-redesign acceptance follows.

## Remaining family migrations — proposals, not active assignments

U = minimal deterministic policy; N = representative module/lifecycle/failure integration;
E = mapped exhaustive growth/Cartesian/instrumented stress. A distinct failure/ownership
invariant cannot move solely to E. Include real helper dependencies and meaningful fault review.

| Family | Retain in U/N; possible E remainder and triggers |
| --- | --- |
| Saved data/Knowledge/collection/account view | Numbers/types/graph/currency, unknown/zero/N/A, atomic both-schema lifecycle/migration, same-instance retention versus replacement; hostile graphs/aliases/growth E. Core/Storage/Data/Knowledge/Collectors/ViewModel/Commands. |
| Display cache | Keys/invalidation/detached ownership, callback and publication safety;48/96growth/LRU/oversize/accounting E. ViewModel/Storage/cache helpers. |
| Render transactions/diff/setter allocation | Tuple/function/arity/alias/success rules, physical clearing/parity, throwing/reentrant stale-owner refusal and rebuild; rich recycling/allocation/mileage E. Dashboard permits/epochs/ledger/widgets. |
| Native/legacy viewport and scrolling | Geometry/coalescing/latest input, setup/runtime fallback/containment, physical binding/hover/action safety, same-time parity; rich size/burst/method-failure matrices E. Viewport/migration/input/timer/clock/fixture changes. |
| Refresh/collection/FontString continuity | Provenance, dot/estimate renewal, actual scan handoffs, nil-as-blank contract, throws/source rejection/unsafe reentry; all callback×context×size matrices E. Collectors/Commands/Dashboard/clock/source ownership. |
| Profession expansion/completion/gathering | Exact identities/capabilities/N/A, currency/stat/enchant attribution, both-schema history/reopen/UI reuse, staged/ambiguous graph rejection; full graphs/growth/palette matrices E. Data/Knowledge/Storage/Collectors/Details/UI. |
| Diagnostics/GuideProbe | Primitive/privacy/serialization boundaries, own-context/source guards, prior success, quotas/controller/no side effects; full every-yield/page/clock/callback stress E. Their modules, hosts, schemas/providers/helpers. Leave development selftests intact. |
| Tooling/current structure | Real discovery/selection/unmapped refusal, historical guards, no-follow/privacy, process failures/drift/cleanup/signals, extended approval and output ownership stay normal. Stress fanout may additionally be E, never replacement of safety negatives. |
| Embedded Knowledge K1–K3/K08/K09 | Complete typed native graphs/reconciliation, bounded explicit capture/reporting, callback/context retirement and final publication; full path/rank/currency/byte/step matrices E. |
| Embedded K4/K5 | Measurement partition/arity/restoration/no change to real Scan; owned Copy/check parity, alias/type/traversal/atomicity. Deep/large/instrumented matrices E. Separate test-only measurement from genuine runtime safety. |
| Embedded tooltip/Details/Skill/chrome | Native/third-party and Shift split, meaningful ages/names/unknowns, explicit bounded Details capture/panel, correct base Skill/filter and menu/reused-widget ownership; hierarchy/description/geometry/permutation stress E. |
| Embedded storage/batch/retained redraw | Catalogue ownership even for new characters, historical fields without latest-index cap, atomic migration/publication, bounded units/16Steps-under2ms batches, stale callback refusal; large-account and full reentry/budget matrices E. |

Later migrations must lift embedded refinements too; an old case title is not grounds to
discard its predicates. Use the live catalog for exact risks/selectors and current source
for assertions, not historical line numbers or generated packet availability.
