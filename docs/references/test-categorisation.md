# Test categorisation and current validation coverage

Policy: [PLAN D13](../../PLAN.md#d13--meaningful-efficient-tests-through-one-maintained-runner-).
Executable ownership/dependencies/risks: `tests/validation_catalog.json`.
Commands and safety: [runner guide](../../tools/README.md).

## Current coverage

Seven unit hosts, fourteen normal integration hosts (including shared viewport fixture contracts)
and sixteen legacy standalone Lua suites remain. Startup and Core alias limits have required
extended-only owners; oversized-data safety adds a third. All three executed in the latest
freshly approved TR14 affected batch, before the public-instrumentation rewrite.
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

## TR07 focused viewport and scrolling

Normal owners: `integration.viewport_fixtures` and `integration.ready_scrolling`.
These replace fixture acquisition and nine selected case blocks, not any entire legacy
owner. No behavior moved to extended-only execution and no limit or domain was reduced.

`viewport_widgets`, `viewport_accounts` and `viewport_surface` are explicit lazy host
factories, not extracted test-source snippets or production selftest registrations.
Rich accounts retain all 228 paths: 35 Inscription and 193 across the other seven professions,
with independently asserted topology/currency/rank/gear expectations. `ready_scroll`
preserves distinct plain-scroll, native and decorated legacy/fallback recipes. The latter
reaches a genuine publication capability failure before refreshing to a completed legacy view.

| Replaced blocks | Normal replacement protection |
| --- | --- |
| Scroll slider burst/coincident timer | Both 0/30 elapsed modes, 100 callbacks, one paint, next-frame idle, graph/token immutability and complete ready-work bounds. |
| Scroll wheel/drag and direct-request reentry | Queue 20 → wheel 3; older direct 9 cannot overwrite reentrant 17; exact work bounds and unchanged saved/session/row ownership. |
| Native setup fallback | All four creation/missing-method/fractional-offset/NaN-range modes; completed legacy view, 12 widgets, destination 3 and no native retry. |
| Native runtime fallback | All five identity/overrange/fractional/infinite/throw modes; 12 widgets, at least eight observable frames reused and no later native allocation. |
| Legacy qualification/precommit | Both legacy/fallback paths; all five numeric/visibility/source/rounding/combat boundaries; visibility-throw drag revocation and direct/dequeued old-offset supersession. |
| Four native F2 input-ownership blocks | Old 3 then newer 9; qualification reentry; all serial/fresh/GUID incompatibilities; drag/direct/wheel earliest-numeric reentry. |

The scroll observation windows preserve public delegation targets and original ceilings:
one Render/clock per paint, zero Active/Read/heavy-copy/build/iterator/row/sort/identity work,
options copies ≤3, estimates ≤12 and Checks ≤2×widget calls+256 per paint. Safety reads remain
outside those windows; delegates restore on setup/body failure.

The queue-loss sensitivity probe suppresses only the newer public `QueueScroll(9)` call,
requires the ordinary destination 9 assertion to fail with the intended marker, then proves
restoration and clean reuse. The 14 ready-scrolling methods include 11 behavior methods plus
recipe, restoration and sensitivity contracts; eight other methods protect shared fixtures.
Counts describe this decomposition, not acceptance quotas or native-client certification.

Unrelated rich/burst/instrumented matrices, full surfaces/hover/binding and M1 sensitivity,
publication/repair, ACK/F3/LAST-input, lifecycle and collector-handoff coverage remain in old
normal owners. Their extraction boundaries still exist for cache/render/setter consumers.
Catalog dependencies and the display-ownership risk include the new normal host; prior
startup extended obligations and retirement records are unchanged.

## TR08 Core validation and copy ownership

Completed bounded migration; scoped independent static review, approved 83-command affected
extended execution and final post-deletion 89-command normal full validation passed.
The final legacy-alias case and its unused helpers are removed, with focused deletion
review PASS. Owners are `unit.core_validation`,
`integration.core_validation` and `extended.core_validation`, using a fresh explicit
`core_validation` host factory. No Core/Storage behavior, Commands, TOC or whole-dashboard
retirement change is included. Eleven selected K5 cases and the complete standalone K6
supplement have been replaced. The large repeated-alias case was removed only after the
reviewed extended replacement passed approved execution.

| Selected original cases | Required replacement protection |
| --- | --- |
| K5 Copy scalar/alias, graph guards and actual nonfinite inputs | Normal units preserve nil/false/zero, type/key/string/metatable/cycle rules, independently expanded aliases and bidirectional isolation. Integration preserves matching check-only Open behavior and nonfinite Open/Apply rejection without mutation. Accepted `__metatable=false` behavior is unchanged. |
| K5 visit count, repeated-alias count and depth | Exact 50,000/50,001 visits and depth20/21 remain normal through Copy/Open, with small accepted aliases and expanded-overbudget refusal. Extended retains the original shared12,000 plus padding25,994/25,995 layout, independently counted per occurrence, and output ownership. The old large-alias case and its now-unused frozen copier/fill helper are removed. |
| K5 Open, clone counts, whole-character and cross-field ownership | Normal integration preserves no discarded Copy in Open, graph/typed/archive damage rejection, all four 1/6fields × new/existing-character clone domains, and two-way character/archive/other-profession/cross-input/cross-field/retained-field isolation. |
| K5 Archive copy/relearn | Normal integration preserves exactly one actual-generation copy, archive/relearn isolation and fresh generation2 with empty fields. |
| Complete standalone K6 supplement | All native-result/library/type domains, authoritative native true, raw lookup, dynamic replacement/removal, exact key→zero→value calls, sanitized value/key/lower exceptions, cleared pending classification, both nested-walk outcomes, three Apply stages × false/throw and mirror key/lower throws stay normal. |
| Additional schema2 bridge | Normal integration proves input/result/read isolation, rejected-write revision/token stability and successful-write liveness. Core's committed generation and Storage's detached read view are different contracts. |

TR09 below replaces the remaining K5 scalar-status, gear, malformed-input and native-scope
cases. Earlier R4/K2 workloads are not retired. TR10 below replaces the K7 oversized-data
supplement and its frozen oracle. New tests
must use authored expected values/counts, not copied production walkers or source extraction.
Nested K6 checks establish Copy/Open walk-state isolation, not unrestricted reentrant Apply.

The new owners declare actual Core/Storage/helper dependencies and required `saved_data`
risk selection. The 26 normal methods (15 unit/11 integration) include fourteen intended
ordinary-assertion fault kills with restored clean reuse; independent review was
static, not a separate runtime execution. Primary executed the normal and freshly approved
affected extended gates. Counts describe this decomposition, not acceptance quotas.
Latest validation/timings are in the [testing strategy](testing-redesign.md#latest-full-run-bottlenecks).
The five-minute normal gate target remains unmet. Consumed batch approvals grant no
permission for another extended execution.

## TR09 remaining K5 merge and atomicity

Selected owners are the existing `unit.core_validation` and
`integration.core_validation`; no new extended workload or whole-suite retirement is
included. Independent static coverage re-review passed after nested ownership checks
were strengthened. The four originals and their block-local oracle helpers are removed;
focused independent deletion review passed. Primary normal full and freshly approved
affected execution including Core/startup extended passed with stable inputs. Latest
timings are in the [testing strategy](testing-redesign.md#latest-full-run-bottlenecks).
No runtime implementation, Commands or TOC changed.

| Selected embedded registration | Required normal protection |
| --- | --- |
| Scalar status/zero/nil/stale and generic false | Independent authored public Merge expectations; all 24 six-status × zero/nil × prior/no-prior Apply domains, with honest attempt/success timestamps and detached retention. Generic false remains independent of typed unspent rules. |
| Equipment status/instance | All four keys × six statuses × six instance modes × prior/no-prior public MergeEquipment combinations; representative genuine Apply paths for every key, including same-instance stale retention, changed/unidentifiable/removed/nil refusal to borrow metadata, successful clearing and observed-nil rejection. |
| Malformed owned input/database | All twenty original mutations remain real Apply refusals, preserving graph identities/values and valid-database write liveness. Includes graph/type/identity/build/time and stored-generation/typed-value damage. |
| Native candidate scope | Individually valid raw Knowledge payload positive control, followed by exact `Invalid candidate generation/scope` refusal with unchanged database and inputs. |

Expected records must not borrow production Merge as their oracle or copy the old gear
algorithm. Restored ordinary-assertion fault probes cover timestamp promotion, foreign
instance metadata inheritance, alias ownership, malformed acceptance/mutation and scope
acceptance. Equipment ownership includes representative bidirectional nested enchant/stats
mutation checks, not only outer-table inequality, with five restored nested-alias fault probes.
The Core hosts now have 20 unit and 19 integration methods; counts describe coverage,
not acceptance quotas.
Existing shared fixtures, K09/extraction boundaries, later metadata refinements
and K7 workloads remain unchanged. Affected selection retains existing Core/startup
extended obligations. Latest completed results replace the earlier interrupted/blocked
attempts; no further extended batch is approved. Broader production selftest separation,
earlier Core-related cases remain outside this migration; TR10 below covers K7 oversized-data safety.

## TR10 K7 oversized-data safety

Selected scope is only the standalone supplement in `tests/dashboard.lua`, not the
dashboard runner or production behavior. Owners are `unit.core_oversized`,
`integration.core_oversized` and `extended.core_oversized`, backed by lazy
`core_oversized` host fixtures and existing isolated Core support. Independent static
coverage/restoration review passed. Primary freshly approved affected execution passed
all90 commands with stable inputs in1,705.99s (28m26s), including seven unit, four
integration and four extended oversized-data methods. Original supplement/copied walker
and its unused dashboard fixture dependency are removed; the dashboard runner/owner stays.
Focused independent deletion review and primary final normal full95/95 passed with stable
inputs in1,703.77s (28m24s). All five unit hosts took2.193s; the new unit/integration hosts
took0.647s/0.130s. No further extended batch is approved. These host measurements are not a
controlled speedup comparison or native performance evidence; the five-minute target is unmet.

| Original family | Required replacement protection |
| --- | --- |
| Dense size and search depth | Normal units accept 49,999 children (50,000 visits), reject 50,000 and original 50,001 children, preserve exactly 50,000 confirmed own keys/zero native calls/one outer protected call for proofs, depth4 proof and depth5 fallback with zero hinted probes/eight raw calls (four entries plus four terminal nil reads). |
| Sparse high-length hints | Extended keeps original 50,000-slot minus first 32,000 layout (18,000 actual entries): root acceptance 18,257 hinted calls; two depth4 containers accepted at 36,002; triple fallback/rejection 50,001 candidate/50,007 total raw calls; triple sparse aliases 18,001 hinted calls but full occurrence rejection. |
| Discovery/table search exhaustion | Normal units retain valid and invalid fallback cases: 300 entries/discovery256, 70 child tables/search64, valid-table case exactly127 raw calls. Search exhaustion never accepts otherwise-invalid input. |
| Aliases and ancestor cycles | Normal small aliases expand independently with two-way input/sibling ownership; original ancestor cycle rejects unchanged with no partial output. Extended retains two occurrences of the original shared25,000-element array. Existing normal alias-overbudget coverage stays. |
| Metatables and native failures | Normal original large locked/false-locked and plain metatable cases: search0raw calls, zero length/pairs/index traps, false-lock full-walker limit unchanged. Unproven native throw has one numeric-key native attempt, invalid-key refusal and sanitization. |
| Proven multiply-invalid priority | Normal original50,000 function/cyclic children and original50,001 before throwing native reject by traversal proof with zero native calls; do not impose historical error/native parity after a successful proof. |
| Valid Apply/Open ownership | Normal genuine Apply/Open, owned character/identity/nested moxie and representative two-way mutations. Core returns the committed generation, not a detached Storage read. |
| Oversized incoming Apply | Normal full original50,001-element observation, exact `Invalid scan data` refusal, existing DB validation before incoming proof, incoming proof atdepth4/zero native calls, unchanged map/character/active identities and all input entries/metatables. |
| Database refusal priority/Open | Normal malformed schema and saved-data native failure precede incoming inspection; exact sanitized/no-reset errors, oversized Open rejection and unchanged input graphs remain. |
| Isolation and sensitivity | Fresh isolated environments/counters, host math/native unchanged and guaranteed cleanup. Intended assertion RED then restored GREEN for trace/order/bounds, alias borrowing, false-lock search, proof leakage and Apply acceptance/mutation/priority faults. |

Expected values/native sequences must be authored from explicit fixture recipes and host
sibling order, not a relocated/translated walker. Numeric edges retain key→zero→value
order; the budget-rejected edge has no value call. Large native expectations stream
without duplicate huge argument arrays. Exact native streams retain149,997 calls for
the accepted dense boundary,149,994 for depth5 fallback and149,999 for false-locked
50,000 children. Injected observers record mismatches for assertions
outside production protected calls. No source extraction/private-binding lookup or new
production test API is included.

Fault cleanup is checked by restored binding identities and clean reuse on the same RED
Core/environment; a fresh instance is not restoration evidence. A missing-cleanup
regression verifies that the restoration assertion itself fails as intended.

The saved-data risk includes the replacements and their support. Shared actual Core/support
changes select all three hosts through dependencies; each host change selects itself plus
mandatory extended suites. A dashboard-only change selects its retained legacy owner and
mandatory saved-data extended suites, not unrelated normal replacements. Normal full runs
both normal hosts; extended selects the mapped risk-suite union. Dashboard is not a retired
path alias. No runner change, invented dependency, whole-file retirement or weakening of
existing Core/startup extended selection is included.

## TR11 finite-number and integer policy

Selected scope is exactly two adjacent embedded registrations: **R4 finite native
dispatch strict failures and capability-aware portable branch** and **R4 actual nonfinite
copy keys and pre-arithmetic integer rejection**. Replacements extend
`unit.core_validation`; existing normal Core integration retains actual nonfinite
Open/Apply refusal and input immutability. Independent static coverage/restoration review
passed; primary's freshly approved affected batch passed90/90 with stable inputs in29m50s.
The Core unit host passed25/25 in1.487s, including intended fault RED and same-instance
restored GREEN. The two original registrations (104 lines) are removed after qualification;
independent bounded-deletion review passed. Final normal full passed95/95 with stable
inputs in1,856.13s (30m56s); all five unit hosts took2.261s, including Core25/25 in1.560s.
No qualified replacement/support changed during deletion; no further extended run is approved.

| Original family | Required normal replacement protection |
| --- | --- |
| Public Finite dispatch | Type gate before native invocation; exact single-argument/single-call dispatch; authoritative boolean true, false/throw/malformed-result refusal without fallback; present nonfunction and invalid-library refusal. Raw absence accepts finite controls, ignores inherited predicates, and works with isolated native-present/absent default libraries. |
| Actual runtime nonfinite values | Unconditional arithmetic NaN and positive/negative infinity samples reject through actual-host default Finite, Integer value/lower bound, primitive Copy and table-value Copy. Expected rejection never derives from the predicate under test or NaN self-equality. Explicit empty-library nonfinite checks apply only when the real host raw native entry is absent. |
| Integer and numeric keys | Finite scalar controls, zero, explicit negative minimum, default nonnegative minimum, fraction/string/type rejection before arithmetic; legitimate zero key, fractional-key refusal, and every runtime-permitted nonfinite key rejected. A VM-refused insertion must leave its table empty. Input graphs remain unchanged. |
| Fault sensitivity and restoration | Ordinary assertion bodies detect representative dispatch/type/result, integer-bound/fraction and nonfinite Copy/key faults. Intended assertion RED, restored binding identities and same-instance GREEN; failure-path cleanup and unchanged real math/native binding are required. Callback observations are asserted outside production protected calls. |

No new production behavior, test-only API, host, fixture, catalogue edge or extended
workload is introduced. Existing saved-data and startup extended obligations remain:
a SelfTests-only change selects the live dashboard owner and mandatory mapped extended
hosts, without an artificial dependency selecting the normal replacements. The dashboard
is not retired. Shared `nonfiniteSamples`, schema/sanitization and later R4 collector/UI
cases, Commands and packaging remain outside this slice.

## TR12 typed nonfinite payload rejection

Selected scope: the single embedded **R4 typed active archive and incoming nonfinite
payloads reject without mutation or attention** registration. Independent coverage/fault
review passed; the freshly approved affected batch passed90/90 in1,814.061s (30m14s), stable
inputs. The replacement normal host passed25/25 in0.222s, including23 intended TR12 fault
RED/restored GREEN probes. The94-line original/exclusive-helper slice is deleted after
qualification; independent deletion review passes. Final normal full passed95/95 in1,562.391s
(26m02s), stable inputs. Core integration passed25/25 in0.216s; all five unit hosts took2.163s.
No qualified replacement/support/catalog changed during retirement. No further extended
execution is approved.

Owner: existing normal `integration.core_validation`, with local fresh fixtures and actual
Data/ViewModel catalog dependencies. No new host, shared support change or extended workload.
Keep all eight typed leaves × actual NaN/positive infinity/negative infinity × active/
archive/incoming combinations normal. Do not load production SelfTests or extract source.

| Boundary | Required replacement protection |
| --- | --- |
| Typed leaves | Exact skill modifier, Moxie quantity, Concentration maximum, scalar Unspent, tool Multicraft stat, first knowledge-index ID, raw path72 current rank and tree path1 purchased value. Valid finite controls must pass. |
| Persisted active/archive | Real Archive/Open lifecycle; typed refusal, identical character/generation/field/last/attempt references and full poisoned-graph preservation. Independently assert NaN/sign of infinity remains; restore only the injected scalar, then confirm original graph and valid Open. |
| View safety | Real Build emits no rows with writes-disabled explanation for every invalid persisted case; direct Row never emits Moxie attention for nonfinite quantity. Valid active/archive rows and finite active Moxie >600 supply positive controls. |
| Incoming atomicity | Every malformed leaf rejects with a nonempty reason beside a different valid changing observation; preserve DB, character, identity and nested observation graphs/identities. Correct the scalar and prove a valid write still succeeds. |
| Fault/restoration | Ordinary workers detect per-field validator acceptance, active/archive Open acceptance, equal-content field replacement, changed NaN/infinity, Apply acceptance/reason/DB/input faults, invalid Build rows/missing explanation and false Moxie attention. Intended assertion RED, binding restoration and same-instance GREEN; setup errors are not fault kills. |

Implementation changes are restricted to the existing integration host and its real catalog
edges, plus their dependency-selection regression. A user-approved deterministic UTC fixture
correction preserves timestamp wiring assertions without changing production runner/clock.
The deletion covers the qualified77-line registration and its two exclusively used local
helpers (17 lines, newly unused after retirement), not adjacent cases/shared helpers,
Commands, production behavior or the dashboard runner. Existing mapped extended
obligations remain; each real batch still needs fresh user approval.

## Public display-cache instrumentation

This bounded test-only replacement is complete with independent static review and focused
runtime qualification. It is **not** categorisation/migration of the whole display-cache
family: `tests/display_cache.lua` still owns its76 legacy integration groups and retains all
41 fine diagnostic checkpoint pairs. Production catalogue/ownership/content validation is
unchanged; other private injections and legacy fixture extraction remain outside this slice.

Both the legacy host and `tests/unit/test_model_counts_lifetime.lua` load
`tests/fixtures/display_counts.lua` directly. The unit's existing path/catalog owner remains,
but its current purpose is public forwarding, counts, fault sensitivity and scoped cleanup,
not private-upvalue lifetime investigation. Its dependency is `support.display_counts`,
not the rich legacy fixture. The helper no longer reads or replaces private upvalues.

The user explicitly chose **public-boundary zero work**, replacing exact attempted-private
generation/catalogue-call counts. Constructor, display record-request, iterator Step and
Row/Active/Read attempts are independently counted before delegation; records/catalogues
work-counter deltas are supplementary completed-work evidence, not attempted audit counts.
Audits newly moved outside these public boundaries are not claimed detectable by the counters.

| Existing normal-integration scenario | Retained/new observation |
| --- | --- |
| Exact hot selection,48/96 rows | Zero constructors, record requests, expansions and Row preparation; retain row-count/immutability checks. |
| Changed time, forward/backward/nil | Directory traversal allowed; zero strict constructors/record requests/expansions, expected Row count, operation bound and complete strict parity. |
| No-match filter | Empty rows, zero requests/expansions/Row calls. |
| One-profession commit | Exactly one request/expanded record/Row; complete strict parity. |
| Locale change | Zero requests/expansions,48 Row calls. |
| Due timer | Zero Active/Read calls. |
| Cold cached and strict controls | Observe real constructors/Steps/records/Row work; compare expanded tree metadata/path values to known pre-storage fixture input at a public Row boundary, with a referenced nonempty catalogue. |
| Corruption/catalogue drift | Cached and strict builds reject with no published rows; retain Active refusal and existing corruption cases. |

Focused LuaUnit coverage preserves every forwarded argument/self and complete return arity,
including nil/false; counts refused/throwing attempts; distinguishes work deltas from requests
and outputs; restores public bindings and retained iterator methods after success, body/setup/
delegated failure; and verifies caught-error continuation within one scope plus clean reuse.
Forbidden constructor/request/expansion/Row faults must fail the ordinary zero-work assertion
with the intended marker, including a refused request with zero work metrics.

Qualification: LuaUnit8/8; legacy76/76 with4,412,648 assertions in92.184s and all41 checkpoint
pairs complete; five focused catalog regressions pass. No full/affected/extended gate was
rerun for this slice. The observed native crash mechanism was removed from these counters;
its original invalidating write/free remains unexplained. Further family migration remains
a proposal below, not completed work.

<a id="remaining-family-migrations--proposals-not-active-assignments"></a>
## Remaining migration inventory

Source boundary: the live working tree on **2026-12-16**, including uncommitted TR07–TR14
and public-instrumentation work, not just HEAD. This is a bounded current roadmap, not a
source snapshot, runtime result, assertion-by-assertion equivalence proof or executable queue.
The later G01 widget/factory adoption (through2026-12-17) moves helpers and lifts/formats
case strings into owner-local workers, shifting host line references below. Registration
membership is retained; ranges are pre-adoption navigation aids, not current
copy/delete boundaries; use live symbols for the selected chunk.
All listed remaining chunks are **categorised/proposed, not migrated** unless marked retained
or explicitly replaced below.
No current owner is awaiting initial group-level categorisation; each selected chunk still
needs its detailed behavior/fixture contract and independent coverage review before migration.

### Accounting, priorities and completion

The accounting unit below is a **static registration template**: a source `case(...)`,
`innerCase(...)` or development-addon `test(...)` call site, counted once even inside a loop.
Ranges select the **registration start**, not a slice to copy or delete. The whole case body,
enclosing parameter domains, relevant helpers and later refinements belong to that chunk.
Dynamic case counts, assertions and timings are not inferred from template totals.
Line references are navigation aids for this inventory, not permanent source-position gates.
Chunk IDs are local to this inventory, not PLAN decision IDs or parking-lot IDs.

- **P1:** highest leverage: remove fixture/source coupling, decompose the three dominant
  dashboard/viewport hosts, then cache/render/allocation. Independent slices may be selected
  within this band; do not wait for an entire large family to finish.
- **P2:** remaining continuity/profession slices and optimization of slow migrated hosts.
- **P3:** lower-cost development-host organization if worthwhile; development selftests remain.
- **U:** minimal deterministic policy through real supported seams; **N:** normal integration;
  **E\*:** candidate exhaustive growth/Cartesian/mileage remainder, subject to coverage review
  and actual risk mapping. These are proposed targets, not current catalog layers or approval
  to move all negatives to extended. Where no real unit seam exists, keep N rather than
  inventing a production test API.

Every migration chunk is complete only after authored independent expectations, fresh minimal
fixtures, meaningful ordinary-assertion fault sensitivity/restoration, real dependency/risk
edges, independent coverage/deletion review and applicable normal/approved extended
qualification. Preserve each distinct rejection, ownership, physical clearing, provenance and
publication invariant in normal coverage; E supplements it. Fixed limits and exact boundary
cases are not negotiable performance shortcuts. Only retire a host/helper after all its
case chunks **and source consumers** have replacements. Fresh approval is needed for every
real extended batch. This inventory authorizes no implementation, deletion or execution.

Source/fixture dependencies apply to every row in the corresponding family: viewport/render/
setter uses real Dashboard/ViewModel/Storage and its Core/Data inputs; refresh/collection/
FontString additionally uses actual Collectors/Commands; cache uses ViewModel/Storage/Data
and the shared public observer, with Collectors/Commands for producer cases; profession
slices use Data/Knowledge/Core/Storage/Collectors plus Dashboard/Commands for UI/schedulers.
Embedded dependencies follow the named Core/Knowledge/capture/Details/UI/runner behavior.
Development groups use only their own addon components/host wrappers. The live catalog's
actual consumer→dependency graph and eight risk mappings remain authoritative; these
roadmap groupings are not invented executable edges. A selected chunk must enumerate its
used helper exports and preserve every affected consumer before retirement.

### Owner reconciliation and intentionally retained coverage

Catalog: `tests/validation_catalog.json`; discovery: `tools/run_validation.py`.
Plan-only discovery is READY: **63 normal owners = 8 unit + 38 integration + 13 legacy Lua
+ 2 Python regression + 2 structural checkers**, plus **3 extended-only** and **3 historical**
owners. The dispatcher is infrastructure, not a legacy suite.
Current plans: full174 / integration53 / unit8 / extended61;107 Lua syntax inputs.
Plan-only inspection does not execute commands; latest real qualification is recorded
under [native owner retirement](#native-viewport-owner-retirement).

| Current owners / source | Status and remaining action |
| --- | --- |
| `unit.capabilities` / `tests/unit/test_profession_capabilities.lua`; `unit.enchants` / `tests/unit/test_item_enchants.lua` | Retain migrated policy/parser units and fault contracts (5/6 authored methods); no legacy work hidden here. |
| `unit.startup` / `tests/unit/test_startup_recovery.lua` | Retain admission policy,13 clocks/raw maps/owner callbacks and restoration (14 authored methods). |
| `unit.core_validation`, `integration.core_validation` / `tests/{unit,integration}/test_core_validation.lua` | Retain TR08/09/11–14,25 unit and41 integration methods; typed/sanitized/atomicity/ownership negatives remain normal. Remaining embedded cases are separate chunks below. |
| `integration.storage_ownership` / `tests/integration/test_storage_ownership.lua` | B32 replacement COMPLETE: five corruption modes and15 ordinary-assertion fault probes through real Storage;6/6 in normal full108/108 and approved affected92/92, independent source/actual-deletion reviews PASS. Reuses Core/cooking supports, not rich G01/G02 acquisition. All three mapped extended hosts qualified; see [B32](#b32-storage-ownership-migration). |
| `integration.storage_migration` / `tests/integration/test_storage_migration.lua` | B29 COMPLETE: source/coverage and actual deletion-source reviews PASS; only six mapped registrations (531 lines) removed. Normal full123/123 and approved affected107/107 qualify38/38 with17 probes. See [B29](#b29-storage-migration-replacement). |
| `integration.storage_reentry` / `tests/integration/test_storage_reentry.lua` | B34 COMPLETE: source/coverage and actual deletion-source reviews PASS; six originals, three exclusive helpers and empty PIECE8/9 scaffolding removed (552 lines). Full123/123 and approved affected107/107 qualify37/37 with8 probes; see [B34](#b34-storage-reentry-replacement). |
| `integration.dashboard_scroll_queue`, `integration.dashboard_native_ui`, `integration.dashboard_cleanup` | B36 COMPLETE: independently reviewed U14/U13/lifecycle replacements; only two registrations (1,569 lines) removed. Full133/133 and approved/notified affected111/111 qualify16/10/4 methods and43 probes, with stable inputs. See [B36](#b36-dashboard-interaction-replacement). |
| `integration.legacy_scroll_{budgets,surfaces,admission,ownership}` / `tests/integration/test_legacy_scroll_*.lua` | L01–L04 COMPLETE: separate source/coverage/exception and whole 1,244-line owner-deletion reviews PASS; full141/141 and freshly approved affected101/101 qualify all185 methods/80 behavioral probes. Inspector negatives are separate; all domains remain normal. See [L mapping](#l01l04-legacy-scroll-replacement). |
| `integration.scroll_{budgets,surfaces,revocation,ownership,handoff}` / `tests/integration/test_scroll_*.lua` | COMPLETE and qualified: source/coverage, complete-family/source-consumer, final actual-deletion and approved tooling reviews PASS; full150/150 and freshly approved affected115/115, stable inputs. All23 original templates remain normal in69 methods with unchanged faults. See [S retirement mapping](#s01s05-scroll-performance-retirement). |
| `integration.native_publication`, `integration.native_repair`, `integration.native_input` / `tests/integration/test_native_{publication,repair,input}.lua` | N08/N09/N10 COMPLETE: normal replacements with composed `viewport_repair` support pass source/coverage and actual-deletion source review. Exactly19 original templates/exclusive helpers (961 lines) and the unused Core alias removed. Full123/123 and approved affected107/107 qualify20/29/18 methods and19 probes. See [native mapping](#n08n09n10-native-replacements). |
| `integration.native_{movement,scheduling,qualification,surfaces,lifecycle,containment,tool_letters,collection}` | N01–N07/N11 COMPLETE: source/coverage/deletion reviews PASS; normal full174/174 and approved affected129/129 qualify all170 methods/26 probes. See [retirement map](#native-viewport-owner-retirement). |
| `unit.frame_batch`, `integration.storage_batch` / `tests/unit/test_frame_batch.lua`, `tests/integration/test_storage_batch.lua` | B33 COMPLETE, independently source/coverage/deletion-reviewed and qualified;5/5 and12/12 with24 fault/restoration probes PASS in normal full112/112 and freshly approved affected96/96 (all three extended hosts). All growth sizes remain normal; see [B33](#b33-batching-migration). |
| `unit.core_oversized`, `integration.core_oversized`, `extended.core_oversized` / `tests/{unit,integration,extended}/test_core_oversized.lua` | Retain TR10 normal exact thresholds and original mapped sparse/alias extended workloads (7/4/4 methods). |
| `unit.model_counts_lifetime` / `tests/unit/test_model_counts_lifetime.lua` | Retain8 public observer/forwarding/cleanup methods, not the superseded private-upvalue diagnostic. Cache43 templates below remain unmigrated. |
| `integration.cooking` / `tests/integration/test_cooking_enchant.lua` | Retain13 full-pipeline methods and both-schema/N/A/history/UI safety. Cooking/Fishing legacy retirement is complete. |
| `integration.viewport_fixtures` / `tests/integration/test_viewport_fixtures.lua` | Retain8 fixture topology/freshness/widget/surface/restoration methods plus5 G01 legacy-viewport methods,4 shared-widget ordering/fault methods and2 G02 full path-oracle methods. Current19/19 PASS in full/affected; independent review and qualification complete. |
| `integration.viewport_runtime` / `tests/integration/test_viewport_runtime.lua` | Eight normal methods protect runtime/harness/refresh/rich/native and G02 profession/collector contracts, live packs/installers, ownership, clocks/surfaces and fault restoration. Current8/8 PASS in focused/full/affected; independent closure review and qualification complete. This does not migrate remaining host cases. |
| `integration.ready_scrolling` / `tests/integration/test_ready_scrolling.lua` | Retain14 methods replacing nine TR07 blocks. **O02/P2:** optimize repeated `Ready.Scroll/Native/Legacy` setup in methods46–508 without losing11 behavior methods or sensitivity/cleanup contracts; latest full61.20s. Depends on fresh shared-fixture contracts, not legacy retirement. |
| `integration.startup`, `extended.startup` / `tests/{integration,extended}/test_startup_recovery.lua` | Migration complete, optimization unfinished. **O01/P2:** normal wrapper delegates to `tests/fixtures/startup_dashboard.lua:955–2509`:22 literal methods plus cancellation24, clocks13, failed rebuild3, reentry96 and drift/reader/raw36 =194 methods. Optimize fixture/loading/assertion work; retain every distinct normal safety domain. Extended retains rich/post-AUTO/budget/observer families (233 methods) and its narrow Q2 exception; no new hook permission. Latest normal74.03s, approved extended235.09s. |
| `extended.core_validation` / `tests/extended/test_core_validation.lua` | Retain the original repeated-alias50,000/50,001 workload; no migration backlog here. |
| `tests/test_validation_runner.py` | Retain normal tests covering selection/retirement, no-follow/privacy, drift, process/signal/output ownership, approval and host failure semantics, including G01/G02 detachment, B29/B32–B36, N08–N10, L01–L04 and all-five S01–S05 dependency/risk/retired-hint and missing/empty-replacement obligations. Not candidates for safety-negative removal or an E-only move. |
| `tests/test_current_structure.py`; `tools/check_current_structure.py`; `tools/check_diagnostics.py` | Retain33 normal structural regressions and both current static checkers/C01–C13. Current bounded checks replace historical context freezes, not runtime/client proof. |
| `tools/check_dashboard.py`, `tools/check_guide_probe.py`, `tests/interface_metadata.py` | Intentionally historical/execution-prohibited, not uncategorised or awaiting migration/rebaselining. |

The twenty-one `tests/fixtures/*.lua` supports are non-runnable dependencies: cooking_enchant,
core_validation, core_oversized, display_counts, startup_recovery, startup_dashboard,
viewport_widgets, viewport_accounts, viewport_surface, ready_scroll, legacy_viewport,
viewport_runtime, viewport_scroll, viewport_native, profession_expansion and
collection_continuity, viewport_repair, dashboard_redraw, dashboard_interaction, legacy_scroll
and legacy_scroll_observer. Retain their current
isolation contracts; adopt them where suitable, not by aliasing old source text. The pinned
LuaUnit vendor, `tests/run_profile.lua`, runner/catalog and static configuration are retained
infrastructure with the tooling coverage above. No source/vendor/runtime rewrite follows
from classification.

### Fixture and production closure chunks

| Chunk | Priority / bounded scope | Dependencies and acceptance beyond the common criteria |
| --- | --- | --- |
| G01 | COMPLETE — explicit lazy factories replace all foreign refresh/scroll/native/legacy owner-source acquisition. Setter, shared widgets and runtime/rich/native adoption are source-reviewed and qualified by corrected affected99/99 and normal full104/104. See [G01 closure](#g01-implementation-closure). | Distinct clocks, recipes, live bindings, surfaces, case/reporting domains, exact budgets and diagnostics remain. Local helpers serving an owner's own cases and genuine G02 acquisition may remain. No host retirement, semantic case-family migration or production separation follows. |
| G02 | COMPLETE — independent static/source review, normal full106/106 and freshly approved affected101/101 PASS, including all three mapped extended hosts. Lazy profession/collection supports replace foreign helper-source acquisition, nine-module runtime omits incidental SelfTests/Commands, and shared-schema1 K09 scans replace embedded rich seed execution. See [G02 closure](#g02-implementation-preparation). | Independent authored topology/currency/stat/gear oracle covers both pack producers; both profession storage facades remain. Genuine Commands and dashboard SelfTests.Run ownership remain. No semantic case migration, dashboard retirement or production separation. |
| G03 | P1, blocked by relevant replacements/consumer detachment — remove production-only test fixtures/runner/measurement from `CraftArmy/SelfTests.lua`, `CraftArmy/Commands.lua` and `CraftArmy/CraftArmy.toc`; retire `tests/dashboard.lua:1–27` only after its whole embedded inventory is replaced. | Separate pure runner/K3 and measurement/K4 tests from genuine Scan, scheduling, cancellation, Knowledge capture and saved-data safety. Preserve actual KnowledgeCheck commands. Update real catalog/TOC/current structural expectations; no fake dependencies or forwarding test stubs. Optional client-only addon only if justified, explicit and never autorun. Diagnostics/GuideProbe selftests excluded. |
| G04 | P2, after each family — retire obsolete legacy owner/helper edges and qualify runtime targets. | All registration chunks and extraction consumers must be covered before owner retirement; map retired hints to every replacement/risk. Re-measure normal gate, unit targets and actual remaining hotspots. Include O01/O02, not just legacy files; no promise that framework changes alone meet5min. |

### G01 setter fixture adoption

The first bounded G01 implementation replaces only setter's evaluated legacy helper prefix
with explicit `tests/fixtures/legacy_viewport.lua`. Import is inert; `New` owns private fresh
seed packs and each `newview` owns a new runtime namespace, database, widgets and collector.
It composes the existing viewport widgets/accounts/surface exports without equating the
legacy/native/fallback clock and physical-binding contracts to another ready recipe.

Setter cases, assertion order, allocation instrumentation and exact ceilings remain.
The fixed optional baseline route still selects only Dashboard in both seed/runtime
namespaces; tests use synthetic routing, never acquire/read the historical preimage.
The legacy suite, its helper prefix, production code, existing risks and retirements remain
unchanged. Catalog dependencies now connect setter and the existing fixture-contract host
to the explicit producer rather than setter to the legacy owner.

Five added normal contract methods cover recipes/identity/decoration/order, graph/session
isolation, scoped baseline routing, fallback-injection failure cleanup and same-fixture
fault/restoration of tree binding, hidden hover, surfaces and work bounds. Independent source/equivalence review PASS;
reviewer could not inspect Git, so scope/diff checks are primary-attributed. The originally
untracked integration host has no saved preimage for independent Git comparison.
Latest consolidated G01 qualification is recorded under [closure](#g01-implementation-closure),
including setter25/25 with5,603,806 assertions and unchanged441/3294/0 controls.
This fixture adoption is not semantic setter migration, owner retirement, a measured
speedup or a native crash fix. All gate approvals are consumed.

### G01 shared widget consumers

The second bounded G01 implementation adopts the unchanged explicit
`viewport_widgets.Legacy/Native` exports in refresh, scroll, native, render-diff,
render-transactions, FontString, collection and display-cache. Refresh's duplicate Legacy
implementation and native's duplicate Native implementation are removed. Widget-only
source extraction is replaced by authored direct-import installers in each evaluated
collector scope, using that scope's assertions before collector setup is defined.

Native still updates the installer captured by `rich`; transaction instrumentation still
installs before Dashboard construction/publication. Cases, assertion order, clock/collector
tuples, budgets, Dashboard sensitivity patches, surfaces and cache checkpoint pairs remain.
The shared widget implementation, production and earlier setter adoption are unchanged.
The final G01 closure below also detaches the broader G01 helper/native surface roots;
genuine G02 collector/profession acquisition remains. This is not semantic host migration
or owner retirement.

All eight hosts now declare direct widget-support dependencies. Only collection's obsolete
refresh dependency is removed; its profession fixture and all other genuine host/risk edges
remain. Mock-clean-Git regressions preserve the actual widget consumers, refresh/collection/
native reverse dependencies and production-triggered extended obligations.

Four added normal contract methods independently cover Legacy call/log/hook/mutation
ordering, blank/invalid FontString values, layout/style/parent and texture identity,
repeated slider callbacks, menu/tooltip distinctions and Native delegation/failure order.
Ordinary-assertion fault probes restore exact methods/hooks and rerun GREEN in the same
environment. Independent source/assembly/dependency review PASS; Git scope checks remain
primary-attributed, and previously dirty/untracked files have no saved preimage.

All eight hosts and the17-method fixture contract host pass the consolidated G01
qualification below. The user-selected cadence deferred full gates until G01 source
closure; those gates are now complete, not waived. No further batch/retry is authorized.

### G01 implementation closure

The2026-12-17 completion replaces the remaining G01 source assembly with three inert-import,
lazy supports: `viewport_runtime` (fresh eleven-module namespace, counted harness and
refresh bindings), `viewport_scroll` (explicit retained K09 acquisition and rich/observer
bindings) and `viewport_native` (native/legacy recipe, immediate private lookup, fixed
native-letter sensitivity probe and shared physical surface).

Refresh, scroll, native, render-diff, render-transactions, display-cache and FontString now
bind these exports explicitly. Cases and footers remain owner-local workers; imports do
not register cases. Live pack and widget-installer cells preserve later rebinding and
transaction pre-publication wrappers. Rich and Native clocks remain distinct. Native's
own cases are neither imported into downstream hosts nor silently dropped. Existing
setter/legacy fixtures, collection/profession hosts and production remain unchanged in
this final adoption.

Cache keeps its independent workers/harnesses, summed results, public observer and
ordered flushed phase/case/fine diagnostics. Its retained `compile` phase label now
explicitly measures worker preparation, not `loadstring` compilation; prior phase timings
are not directly equivalent.

Source searches by primary and independent reviewer found no references to
`refresh_continuity.lua`, `scroll_performance.lua`, `native_viewport.lua` or
`legacy_ready_scroll.lua` in Lua test sources. Review found no hidden support extractor
or actionable closure/assembly/dependency defect. Git scope checks are primary-attributed;
previously dirty/untracked files have no independent pre-change snapshot proof.

G02 remains concrete: `SeedFromEmbeddedK09` invokes the same named embedded registration,
preserving successful input capture/assertion accounting and exact binding restoration;
it is not replaced with a different account-pack oracle. Real profession-expansion/
collection-helper assemblies and original SelfTests/Commands loading also remain visible
in the dependency graph. Those are not residual G01 owner-source acquisition.

Catalog edges now target the real runtime/scroll/native supports and remaining G02
inputs rather than the detached G01 owners. The new normal integration contract host is
mapped into display ownership without removing existing extended obligations.

Independent implementation-closure and bounded separator-fix source reviews PASS.
The initial affected attempt failed on a retained G02 helper join: Lua's stripped
long-string newline produced `endreturn`. Its reviewed explicit-newline correction is an
assembly fix, not a SIGSEGV fix; the earlier attempt remains FAIL, not relabelled as PASS.

Freshly approved corrected affected99/99 PASS in2,007.412s (33m27s), including all three
mapped extended hosts; subsequent normal full104/104 PASS in1,797.693s (29m58s).
Both inputs stable. Latest full: runtime4/4 in1.091s, fixtures17/17 in23.407s,
runner125 in7.638s; native100, diff29, transactions38, cache76, refresh61, scroll23,
collection31, FontString9 and setter25 groups all PASS. Cache retains4,412,648 assertions,
all41 fine/50 phase pairs balanced and empty stderr in both batches.
Repository lint/style, syntax/JSON and whitespace pass. Results:
`artifacts/validation/latest-full/` and `artifacts/validation/latest-affected/`.

G01 is complete and qualified within this fixture/source-adoption scope. Six full-profile
unit hosts total2.251s, but the five-minute normal-gate target remains unmet. No controlled
speedup, native API certification, crash fix, baseline execution, host retirement or G02
implementation is claimed. Approvals are consumed; no new batch/retry is authorized.

<a id="g02-implementation-preparation"></a>
### G02 implementation closure

The current source uses inert `profession_expansion` and `collection_continuity` supports.
Profession bindings retain the five-result scan contract across real schema1 accounts and
schema2 Storage handles. Collector sessions use genuine Commands and a private P01 harness,
with an explicit pre-construction widget installer and the twelve-result setup contract.
All seven collector consumers, including scroll/diff case-local acquisitions and cache's
diagnostic worker, bind the support directly rather than reading standalone owner source.

Pure viewport runtime/native namespaces load nine modules, Core through Dashboard.
Profession completion/gathering retain their distinct fixtures but no longer load incidental
SelfTests/Commands. Expansion opts into genuine Commands for its evidence scheduler case.
Collector sessions likewise load genuine Commands without inventing a SelfTests stub.
The actual Commands-to-SelfTests catalog edge remains: transitive affected selection through
that real dependency is not a fixture-closure defect.

`Accounts.K09Packs` reuses the maintained API/topology builders, scanning eight professions
in original order into one shared schema1 database. It observes successful genuine Core.Apply
inputs, copies complete five-part tuples, and restores the exact incoming Apply binding on
success or failure. Rich seed acquisition invokes no embedded registration, ViewModel build
or dashboard. `Accounts.Packs` and the distinct Native/Rich clocks and live host bindings
are unchanged. Dashboard's genuine SelfTests.Run owner is untouched.

Prepared regression coverage extends the existing runtime/fixture hosts and Python runner
tests: inert imports, fresh identities/graphs, both storage facades, private harness counts,
both widget installers, queue/handoff, forwarding/failure cleanup/reuse, the independent
228-path raw/numeric/gear oracle for both producers, and real affected/source closure.
The path oracle uses authored root-relative domains, ordered branch offsets, rank/max
defaults and explicit deviations, and per-path current-cost currency exceptions. It checks
every path's identity, ordered children, raw ranks and current costs, not just path counts
and selected samples. Prepared ordinary-assertion RED markers alter previously unselected
child order, cost ID and raw rank for each producer; finally-style restoration rechecks the
original graph and clean same-namespace producer reuse. Fixture/path contracts19/19 and
runtime contracts8/8 pass in the latest complete normal full.
Catalog edges name actual producers rather than standalone helper owners; all eight risk
mappings and existing extended obligations remain. Cases, budgets, output domains and cache's
flushed phase/case/fine diagnostics remain in their owners.

Independent static/source review PASS after strengthening the path oracle. Git scope is
primary-attributed; the pre-existing dirty/untracked tree has no independent immediate
pre-G02 snapshot. Plan-only full/affected are READY, not executed qualification.
Latest freshly approved normal full106/106 PASS in1,809.261s (30m09s), stable inputs.
Runtime8/8, fixtures19/19, runner126/126 and every legacy owner pass; six units total2.216s.
Cache76/76 retains4,412,648 assertions, all41 fine/50 phase pairs balanced and empty stderr.
Repository lint/style, all69 Lua syntax inputs, structure and whitespace pass.
Earlier interrupted/failed lint/style, contract-expectation and stale manifest-count attempts
remain failures, not relabelled PASS. Corrected identity labels/current physical widget
bindings passed independent narrow re-review; exact manifest guards remain intact.
Freshly approved affected101/101 PASS in1,944.873s (32m25s), stable inputs, including
oversized-data4/4, Core repeated-alias1/1 and startup233/233 extended methods.
Runtime8/8, fixtures19/19 and runner126/126 pass again; cache76/76 retains the same
assertions, all41 fine/50 phase pairs and empty stderr. Latest output:
`artifacts/validation/latest-affected/`. All batch approvals are consumed.
No native crash fix, semantic migration/retirement or five-minute target acceptance follows.

### Embedded dashboard chunks

Registration source: `CraftArmy/SelfTests.lua`; normal owner:
`tests/dashboard.lua:1–27`. The wrapper delegates to `SelfTests.Run()` and has no remaining
K6/K7 supplement. Membership ranges below retain historical inventory offsets, while counts
select live registration starts. Supports in those ranges may serve several chunks and are
not owned exclusively by the first row containing their definition.

Live counts after B27/B29/B32–B36 registration removal: **294 direct `case` + 48 `innerCase` + 1 U07 `registerGroup`
=343 named registration templates**. B27 retains a local unregistered seed producer.
Three historical E04 calls inside long comments are
excluded. U07 additionally has **9 collected `innerCase2` scenario templates**, expanded by
closed loops into19 scenarios and scheduled in four groups, not76 scenarios. The single
`register` forwarding call21724 is infrastructure, not another independent test. This
distinguishes registration templates, collected scenarios and runtime scheduling.

Every listed family includes its **embedded refinements**, even when a surviving old title
describes only the original case. In particular, the live source still contains substantial
U08–U15 amendments inside earlier registrations; neither migrated Core titles nor commented
old profession expectations justify discarding those refinements.

| Chunk | Priority; source span; named templates | Bounded protection / proposed target and dependency |
| --- | --- | --- |
| B01 | P1;1–784;4 | Original Knowledge accounting: mixed unlock/spend/free/invalid evidence, cycles/shared paths/limits, four tabs35paths/shared currency once. U authored accounting policy, N complete evaluation + E\* graph permutations. Registration/runner/measurement/fixtureAPI definitions here are shared supports, not reasons to load the whole file in units. |
| B02 | P1;785–1578;3 | Observation zero/false/nil/error/time/GUID; schema/sanitization no-reset; archive/relearn/scoped cancel. U policy, N lifecycle + E\* malformed metadata combinations. Preserve substantial U10 equipment/U11 decorated-link/label refinements and both schemas inside the first registration. Uses B01 fixtures. |
| B03 | P1;1579–1887;11 | Gear empty/unloaded/rarity/rank/enchant/role, real guarded Scan, per-field errors/nonfinite metadata, R1 same-instance retention versus replacement/removal, context and late callbacks. U interpretation, N real acquisition/history + E\* field/failure matrix. Shares `assertMissingFresh` with B04. |
| B04 | P1;1888–2147;7 | Async one-request/retry/timeout/close, both R2 failed-freshness regressions, duplicate/late/mismatched completions,16requests/coalescing, Knowledge limits/missing API/no cross-tree rank borrowing. N + E\* bursts/trees; B01/B03 fixture contracts. |
| B05 | P1;2148–2551;7 | Strict Moxie>600/Concentration boundaries, history/attention, R6 fourteen-column/stat attribution, sort/filter/unknown-last and Commands/render no gameplay/real-DB effects. U policy including U09 estimate arithmetic/immutability and U13 Moxie; N presentation + E\* sort/stat combinations. |
| B06 | P2 behavior, P1 fixture extraction;2552–4735;8 | Injected reusable widgets, combat, confirmation/paging/filter reachability, R5 screen/status/markup/native-tooltip truth. U safe markup/layout; N real widget/command paths + E\* geometry/recycling. Extract widget factory first, then compact/combat, geometry/paging/screen, status/tooltip slices; preserve U08–U15 geometry/category/scroll/read-canary amendments. B01/B05 and G01/G02 contracts. |
| B07 | P2;4736–5302;4 | R6 independent identities/ages, quality/rarity and atlas fallbacks/reused-cell clearing, enchant states and native radio filters. U interpretations; N widgets/menu/no acquisition + E\* metadata permutations. B06 widget export. |
| B08 | P1;5303–6137;12 | K1 typed graph/current costs/shared currency, entry/rank/staging/dense-list guards, private capture/immutable runtime, context/source/config/revision/serial and API/nonfinite refusals. U policy, N capture + E\* full graph/list matrix. Own `knowledgeFixture`/trap exports; no copied production oracle. |
| B09 | P1;6138–6365;4 | K1 reserved report byte/line summary, real knowledgecheck bypasses Login/DB/dashboard, immutable copy window/Escape/UI faults and combat doing no deferred work. U format; N genuine runtime evidence command + E\* formatting sizes. Uses B08/`steppedJob`; not disposable selftest functionality. |
| B10 | P1;6366–7156;7 | K2 native35/18unlock/17opened accounting, balances/caps/node/entry/current/next costs,64currencies/policy/graph safeguards. U independent expectations; N real projection + E\* graph/rank/currency matrix. Extract authored `k2Fixture`, retaining staged/unsupported/duplicate/shared/cycle refusals normal. |
| B11 | P1;7157–7621;7 | K2 bounded projection/omitted malformed fields, typed raw metadata, protected missing/nil/throw, actual nonfinite Apply, wrong-scope active/archive Open and schema1 compatibility/immutability. U projection rules, N write/reopen + E\* list/shape matrix. B10 fixture contracts. |
| B12 | P2;7622–8026;7 | K2 real zero native Scan/Unspent/history/hover, coherent all-tree failure retention, reentrant attribution, source absence versus observed empty and budget. N + E\* repeated full scans. Measurement calls7678–7682 must decouple with B17, not disappear with production measurement removal. |
| B13 | P1;8027–8503;9 | K2 corrections: near-cap next31 versus MAX, invalid next evidence, first-unknown/all-prior-tree retention, candidate atomicity, exact-fit/overbudget and root/nested/multiple/old-character aliases. U numeric policy; N real ownership/atomicity + E\* large cumulative graphs. B10/B11. |
| B14 | P1, closure-dependent;8504–8773;7 | K3 pure runner counts/one-Step/snapshot/cancel/malformed512cases/10,000steps/unsafe yield/function drift. Move applicable runner safety into host tooling or explicitly map retirement when replacing that test-only runner; never keep a production API solely for tests. Shared definitions in B01; coordinates G03. |
| B15 | P1, closure-dependent;8774–9173;8 | K3 selftest-only command start/status/cancel/restart, clocks/frames/combat/setup, last slow unit/progress/cleanup. Host developer-driver protection or explicit test-only feature retirement with G03; distinct from genuine K1/K08 capture scheduling. E\* repeated progress/callback variants only if retained. |
| B16 | P1;9174–9664;12 | K3b real capture/format jobs: bounded units, hidden partials, cancel/idempotence/options/caps/reserved summary, completeness distinction, synchronous parity/private errors/between-slice drift/no yielding under overrides. U unit policy, N jobs + E\* full graph/format permutations. B08/B09; production capture stays. |
| B17 | P1, closure-dependent;9665–10286;11 | K4 test-only measurement partition/arity/clock/probe/depth/report/annotations, exactly one unchanged real Scan and restored bindings after success/error. U observer policy, N delegated Scan/runner + E\* instrumentation stress. Move definitions23–217; coordinate B12/B14/B15/G03. Commands has no direct MeasureScan call. |
| B18 | P2;10287–11591;15 | U01 value/age/unknown/zero/enchant/tree summaries, actual normal/Shift/native/third-party hovers, modifier failure/immutability/no collection. U summaries, N handlers + E\*32stats/hierarchy. Preserve U09 estimate and U15 concise/native-only/moved-channel amendments. B06 widgets. |
| B19 | P2;11592–12486;17 | U02 exact entry/definition/spell labels/sanitization/bounds, protected optional calls, Copy/Evaluate/Apply/Open/archive ownership and retained labels, full branches/five silent normal cells versus Shift. U label policy, N storage/hover + E\*64paths/API matrix. B10/B18. |
| B20 | P1;12487–13457;17 | U03 typed optional Details/rank0/multiline/ownership/list-text limits and unknown/empty; actual job phases/arguments/coherent retention/context/cancel/reentry/lazy panel; ordinary Scan never captures Details. U validation, N jobs/panel + E\* yield/panel combinations. Export local Details fixtures used later. |
| B21 | P1;13458–14320;16 | U03 amendments: exact64paths/512perks/32,768bytes, compact verification/no per-node Context/DB walk, final-gap point drift, integer/backward clock/failed-attempt/locked-unearned rules, source/offline/archive/combat ownership. U boundaries, N capture + E\* repeated full-size callbacks. B20/`multiFixture`/`boundedReport`. |
| B22 | P2;14321–14743;6 | U04 zero/full/unknown bars; actual1/4/8tree geometry/reuse, root/child/grandchild/sibling/UTF/duplicate names, stale/missing/archive and full Shift evidence. U ratios; N render/hover + E\*64-depth repetitions. B06/B10/B18. |
| B23 | P2;14744–15823;18 | E01/E02 exact Enchanting identity/catalogue/provenance, currency3258 versus Inscription3261, Moxie and no invented mapping, guarded/conflicting/coexisting/failed/unknown/scope/offline paths. U identities; N real Scan/history + E\* context/failure repetition. Eleven E01 + seven E02 templates. |
| B24 | P2;15824–16491;8 | E03 six exact identity/currency tuples, localized labels not identity, real Scan/ownership, roster/parent/family/Knowledge relabel refusal and independent/reopened history. U registry; N acquisition + E\* family/field/context matrix. B23/collector fixtures. |
| B25 | P2;16492–17701;19 | E04/E05 exact six enchant categories/current D/F/P keys/provenance and empty/zero/malformed/overflow/conflict/readiness grammar; real Engineering7977/history/no migration/clearing/retention-versus-replacement. U parsing; N Scan + E\* link/failure matrix. Eight live E04 + eleven E05, including amendment17533/U13 counters; excludes three commented old E04 registrations. |
| B26 | P1;17702–18972;25 | K08 real knowledgecapture admission/completeness, zero slash-stack traversal, one capture/format unit/frame, final gap/cancel/event/source/clock/cleanup/retained success. U policy, N driver + E\* graph/clock/callback matrix. Keep100ms accepted/>100ms refusal, full-callback timing and10,000cap normal. Only selftest mutual exclusion detaches with G03. |
| B27 | COMPLETE, source/coverage/consumer/deletion-reviewed and full159/159/approved-affected130/130 qualified;14 templates/50 expanded cases removed | [Normal native Knowledge replacements](#b27-native-knowledge-replacements): all matrices/budgets remain normal. Retained embedded S01 seed uses a local unregistered rich producer, independently source-reviewed and covered by a normal host. No dashboard-owner retirement. |
| B28 | P2;20378–21718;25 | U05 native-ID palette/class syntax/typed sorting/ties/weighted Knowledge; real class reads/error/Apply/Open/ColorMixin/recycling,14headers/menu invalidation/chrome/Details/combat. U policy; N widgets + E\* sort/filter/palette. Preserve U08 chrome/title amendments; heading fixture is a B31 dependency. |
| B29 | COMPLETE, source/coverage/deletion-reviewed and full/approved-affected qualified; six mapped registrations removed | [B29 mapping](#b29-storage-migration-replacement) preserves schema1 facade, real eight-pack schema2 migration, U13 independent GUID permutations, times/detached ownership/cancellation/atomic writes/catalogue conflicts and all30 reload corruptions in normal integration. Replacement acquisition uses explicit G02 packs; shared S01 `oldCase`/`seed` remain for B30/B35 and other consumers. |
| B30 | P1;22381–23338;12 | S01 archive/delete/relearn/tokens/startup/view/iterator/Details and raw/structural rejection; historical9then17trees, independent times,≤1actual catalogue definition validated perStep. N + E\*12→13/46×2/100×2/200×2growth. B29; named Details sample acquisition22539/22917 must detach via B20 support. |
| B31 | P1;23339–24341;19 | S01 definition/allocation/aggregate policy, touched corruption/atomic preflight/counter overflow/no account copying, late iterator/build/item/Details faults, detached nested/sparse archive and nested Apply/Archive/Delete refusal. U limits; N ownership + E\* reentry/corruption/growth. B29/B30/K2/Details; heading acquisition24243 uses B28, not an independent fixture today. |
| B32 | COMPLETE; original24342–24430;2 templates replaced; source/deletion-reviewed and normal/extended-qualified | S01 review: new owners cannot reuse replaced/equal-content-aliased catalogues; Details dependency/nested clone corruption rejects without new owners/token/revision/counter mutation, with successful reuse/touched-read controls. [B32 replacement](#b32-storage-ownership-migration): normal real-Storage integration reuses existing Core/cooking supports and authors only tiny local inputs; no separate unit/extended suite. |
| B33 | COMPLETE, source/coverage/deletion-reviewed and normal/extended-qualified; original24431–24941;6 | S01 batch clocks/max16Steps/exact2ms/overshoot/seconds/selected-clock failure/no switching, guards and clock/job reentry, real startup terminal/publication cleanup. [B33 replacement](#b33-batching-migration) uses public batch units, tiny startup inputs and explicit G02 packs only for rich growth; B29 is not a prerequisite. All three growth sizes remain normal. |
| B34 | COMPLETE, source/coverage/deletion-reviewed and full/approved-affected qualified; six originals/exclusive helpers removed | [B34 mapping](#b34-storage-reentry-replacement) preserves PIECE8/9 terminal-clock, revision, source, setup return/throw/failure, cancel/entry and work/finish/failure cleanup reentry. All35 behavior domains remain normal with tiny fresh inputs, not B29 rich seed acquisition. |
| B35 | COMPLETE; source/coverage/deletion-reviewed and full/approved-affected qualified; 15 registrations removed | [B35 mapping](#b35-dashboard-redraw-replacement): normal integration including all action/reentry matrices, public request/selection behavior and U14 creation/failure. Shared helpers remain for B36–B39. |
| B36 | COMPLETE, three independent slice coverage reviews and actual-deletion review PASS; full/approved-notified affected qualified;2 originals removed | [B36 mapping](#b36-dashboard-interaction-replacement): U14 scroll/ownership, U13 estimates/native UI and lifecycle/cleanup;30 methods and43 assertion probes. All5000-row/burst/fault/reentry/creation matrices remain normal. Shared B37–B39 support remains. |
| B37 | P1;28106–28511;7 | R01 round1 obsolete hover/new hover, persistent early Name/layout and later-marker isolation, label/partial publication faults, replacement-safe sweep and exact row/tree pointers. N + E\* boundary/throw matrix. B35/round1 helpers. |
| B38 | P1;28512–29818;10 | U06 Skill ratios/colors/caps and U09 Concentration scalar policy; actual geometry/pass-through/clearing/history/actions/fault/reentrant draw/hover. U scalar, N widgets + E\* operation/replacement/throw matrix. Preserve U09/U10 icon-border-atlas-font-badge/U13 Concentration UI/U15 native-only moved-detail amendments. B35/B37. |
| B39 | P2;29819–30430;1 | U07 base Skill-only level<cap, no modifier/cap inference/malformed projection; both schemas/history/other priorities/sorts/menu/fallback/stale callbacks/retained bars/combat recovery. U membership, N real view/menu + E\* level/Knowledge/freshness. B29/B35/B38. Also owns9scenario-template sites/19scenarios/four-group harness and final Tests.Run; not an extra76-case workload. |

B36 completed child contracts, sharing two parent registration templates rather than double-counting
them:

- **B36-U14/P1**,26539–27205: DISPATCH, COUNTS, OWNERS, NO_ACQUISITION, SAME_OWNER,
  STALE_TIMER, DRIFT, WHEEL_FAULT. Preserve latest queued scroll and replacement ownership.
- **B36-U13/P1**,27206–28010: MOXIE_RETAIN, ESTIMATE_TIMER, ESTIMATE_NATIVE, SLIDER_NATIVE,
  GUID_UI, GUID_BOUNDS, MARKER_NATIVE, CREATION_NATIVE, VISIBLE_BOUNDS. Preserve truthful
  current-player dots, estimation, creation failures and bounded work, not just final pixels.
- **B36-L/P1**,28011–28104: original lifecycle assertions and the second post-cleanup
  visibility/combat reentry registration. Parent retires only when all three children qualify.

Remaining embedded reconciliation: original/unprefixed/R families44; K1 16/K2 30/K3 15/K3b12/K4 11;
U01 15/U02 17/U03 33/U04 6/U05 25; E01 11/E02 7/E03 8/E04 8/E05 11; K08 25
=294 direct. S01 31 + R01 7 + U06 10 =48 adapted. B39's one grouping template yields343
named templates overall; its nine collected scenario templates are accounted separately.
Named acquisition is not another test registration: retained embedded S01 seed uses a
local unregistered rich producer instead of B27's removed combined case. G02 already detached
host-side eight-pack consumers; B20→B30 sample Details and B28→B31 headings remain future
fixture contracts.

G03 also covers the non-registration production closure: `Commands.lua:19–264` selftest
driver/state, constructor `runnerFactory` at4, capture mutual exclusion393–396, mixed startup
guards724/740/821–825/847, selftest parsing/help893–894/980–994/1037 and combat cleanup1048–1050.
Remove only test-only operands/state, preserving real safety/capture/batching/ordinary
commands and event driver1083–1098. `SelfTests.lua:23–217` measurement and runner definitions
need B12/B14/B15/B17 disposition; TOC15/catalog/current load-order changes follow qualified
replacements, never a documentation-only removal of SelfTests from packaging.

### B29 storage migration replacement

Owner: `integration.storage_migration`, a normal integration fixture. No behavior moves
to extended-only execution. Independent source/coverage review passed (source review only,
not verifier execution). The six complete registrations formerly21850–22380 are removed:
531 lines, zero shared helpers or neighboring cases. Actual deletion-source review passed;
normal full123/123 and freshly approved affected107/107 qualification PASS.
Review evidence is source-only, not reviewer execution.

| Original S01 registration (live start before this replacement) | Replacement behavior |
| --- | --- |
| 21850 private handle / schema1 facade | `test_private_handle_and_schema1_facade`: private handle versus raw root, empty Open and genuine schema1 Check/Apply/Active/Archive/Read/Delete reference compatibility. |
| 21869 full eight-pack migration, including U13 GUID_MODEL | `test_eight_pack_semantic_migration`: genuine Core.Apply of all eight explicit native-derived G02 packs,32 catalogues, complete compact raw/tree projections, every field attempt/success/build/generation/scan time, detached identity/character/field views, eight rows/four trees and compact tooltip distinctions. `test_guid_model_all_recipes_and_headings`: three GUIDs×two professions, archive/relearn, original ten recipes plus UTF/exact-GUID filters,14 headings×both directions, active/archive and current-player grouping, all six invalid GUID inputs. Membership/permutations are authored from the six-row recipe; real schema parity is supplementary. |
| 22040 cancellation / invalid legacy / structural extensions | Cancel after actual Step, no partial result/root, later Step inert; all six extension locations (root,character,profession,generation,field,attempt), malformed character and schema999 reject unchanged. |
| 22102 atomic writes / revisions / failed attempts / gear ownership | Rejected Apply preserves graph/token/revision and caller inputs; unknown attempt retains zero and time; only affected generation/token changes with shared revision advancement; same-instance gear retains metadata while changed instance clears it; nested caller ownership. |
| 22184 catalogue conflicts / independent times / immutability | Reuse, label revision, build/locale scope, independent old-tree/new-raw times, child-order revision, previous catalogue bindings/content and previous read immutability, genuine reload. |
| 22251 schema2 corruption / limits | Thirty individually named normal reload methods preserve every original mutation, including21-link depth,50,000 added values,4097-byte strings, cycles, metatables, aliases, counters and root extension. Positive reload precedes rejection; poisoned graphs remain unchanged with no partial result/root. |

Fixtures import `cooking_enchant`, `core_validation` and `viewport_accounts` explicitly;
`H.PipelineNamespace(false)` genuinely loads Core/Storage/Data/Knowledge/Collectors/
ViewModel, without SelfTests, Commands or B27 execution. The replacement's schema1 root
is built through genuine Core.Apply of the returned eight packs. This detaches only its
own acquisition: retain shared S01 `oldCase`, `seed`, `finish`, `opened`, `applyPack`,
`visits`, `count`, `frozen` and `build` for surviving consumers. No whole-seed retirement,
production API/behavior/packaging change or B30/B35 migration is included.

Open work retains `maxEdges <= 128`, `maxUnits <= 1`; build retains
`maxOperations <= 128`. Delegated public-path fault probes use ordinary assertion
markers and `H.Kill` restoration/clean-GREEN semantics, not loader/setup errors or
changed expectations. The saved-data risk includes this owner as trigger and suite;
actual Core/Storage/cooking/accounts/ViewModel dependency fanout and absence of invented
SelfTests/Commands/Details/Dashboard edges have a dedicated runner regression.

Whole U13 GUID_MODEL assertion audit: original row counts/membership/order, key, current
flag, name, cells, sort values, priority, invalid-GUID behavior and graph immutability are
retained. Both real schemas now check full authored six-row presentation records in grouped
and ungrouped runs; neither production baseline nor schema parity supplies expected content.
Graph immutability is checked after each build pair as well as at completion.
Two legacy flag-only and two name-only probes preserve other genuine row content/order.
Two further probes apply identical grouped cells/priority drift to both schema delegates,
which independent content assertions reject despite matching schema parity.

Latest post-deletion focused validation: normal host38/38 in61.235s, including17 intended
ordinary assertion RED/restored GREEN probes. Earlier failed
implementation runs were repaired explicitly, not relabelled as passes. These are host
fixtures, not native-client integration evidence.

All five selected migrations are complete: normal full123/123 PASS in1,847.914s and freshly
approved affected107/107 PASS in1,660.011s, both inputs stable. B29 passes38/38 and17 probes
in both gates; affected includes all three mapped extended hosts. Approval is consumed.

### B35 dashboard redraw replacement

Normal `integration.dashboard_redraw` uses lazy `support.dashboard_redraw`: real eight-pack
K09 scans, schema1 `Core.Apply`, Commands login and bounded startup/redraw drivers.
Direct dashboard fixtures exercise plain and transition-aware synthetic widgets; these
are not client observations. The support loads Commands explicitly, not SelfTests.
Independent replacement source/coverage review passed. Only the fifteen `innerCase`
registrations at `CraftArmy/SelfTests.lua:23840–24870` (1,031 lines at `259400a`) were
removed. Shared `redrawPump`/`redrawFixture` at 23812–23839 and all B36–B39 consumers
remain. No unit or extended split or whole-owner retirement. Independent actual-deletion
source review also passed; Git scope and execution are primary/implementer-attributed.
Post-deletion focused16/16 passes in185.378s with17 intended RED/restored GREEN probes.
Primary full normal126/126 passes in2,373.627s with stable inputs, including B35 16/16
and17 probes, dashboard453/453, runner132/132 and all statics. Freshly approved affected112/112
also passes in2,056.042s with stable inputs, including all three mapped extended hosts
(4/1/233 methods), B35 16/16 and17 probes. B35 is complete and qualified; approval is consumed.
Line numbers below refer to `259400a`.

| Start | Normal `test_` method | Retained behavior |
| --- | --- | --- |
| 23840 | `close` | Trade close retains eight rows by identity, both heights, eight visible widgets and historical status until publication; unchanged saved graph. |
| 23860 | `coalescing_and_supersession` | Incrementing clock, one tick and four identical requests preserve job/steps/rows. Serial, revision, fresh, character, profession, attention, sort, direction and archived View each cancel and supersede; stale callbacks inert and graph checked each time. Empty publication, empty refresh and reset to eight. |
| 23941 | `saved_revision` | Real Apply at 900 supersedes, retains through stale callback and publishes eight new rows only on pump; post-write graph unchanged. |
| 23965 | `historical_hover` | Fresh Skill sentinel turns gray, tooltip/confirmation dismissed, every bound cell/tree in both Shift states historical single-line without native link; historical status, normal Name after publication; frozen rows/root/fresh. Positive hyperlink, Hide retention and ClearLines controls. |
| 24015 | `stale_actions` | Pending, failed Step, serial, revision, fresh, Apply at 901 and options drift reject old confirmation, character deletion, direct Confirm, all clicks, Details and new scope without writes. |
| 24065 | `retained_failures` | Factory, Step, frame, batch, throwing clock, SetScript, Show and label SetText faults; retained nonactionable eight, historical reason and prior identity (completed identity for rendering), graph and restored retry. |
| 24147 | `hidden_and_combat` | Combat/unknown stalls, Hide cancellation, inert stale callback and hidden Refresh; retained values, one reopen factory and plain Show Toggle builds eight. |
| 24206 | `source_retirement` | Nil/pending, different handle, invalid root and schema1 retire completion/selection/confirmation; stale callbacks inert, hidden empty widgets vs one unspent-7 row; different handle completes empty. |
| 24247 | `page_and_generation` | Sixteen genuine additions, 24 rows, twelve reused widgets, offset 12, temporary deselection and visible-key restore, off-page refusal, filtering/clamp/reset; archive 1000 and reapply 1001 block generation restore. |
| 24302 | `lifecycle` | Retire, generation and character delete immediately clear completion/rows/restore key; failed replacement cannot resurrect, reopen seven without old key. Separate cancellation and failed generation 99999 preserve rows. |
| 24348 | `setup_reentry` | Factory, batch factory, frame, installing SetScript, Show, status, before Render and after publishing cell × Refresh/Hide/source (24). Successor job/rows/reason through stale callback where available, detached empty vs retained nonactionable eight (original identity except cell); final Hide eight, others zero. |
| 24487 | `cleanup_reentry` | Sort cancellation, completion and failed Step × Cancel/clearing SetScript/Hide × same three actions (27). Successor job/rows/reason, nil selection/confirmation, stale callbacks before and after publication, same final counts. |
| 24582 | `final_cleanup_without_refresh` | Final Hide changes nil/different/invalid/combat/unknown without Refresh. No job/actions/selection/confirmation; detached clears, unsafe retains eight. |
| 24633 | `initial_and_thumb` | U14 WHITE8X8 via captured `.texture`, RGBA (.45,.50,.58,1); delegated color throw and StopBuild/replacement both fail Create, frozen graph and successor rows/frame/job identity. Empty success vs initial factory/frame/nil clock failures: completion/actions/reason, no retention, retry. |
| 24756 | `hover_and_confirmation_reentry` | Shift/owner/hyperlink/append/show/confirmation text/Hide/combat trigger revision and Refresh once. Presentation-only item:19019, no obsolete link, hidden or historical tooltip, cleared/refused confirmation, retained nonactionable values and unchanged graph before/after pump. |

`test_fault_sensitivity` separately injects 17 worker faults through `Kill`: retained
identity, coalescing, premature publication, native-link leak, false delete confirmation,
stale action, raw graph edge replacement, false retry completion, retry loss,
generation restore, lifecycle resurrection, setup and
cleanup successor loss, unsafe actions, thumb asset, alpha and replacement loss. Each
requires the intended LuaUnit failure marker and restored clean run. The normal owner
triggers saved-data, display-ownership and collection-continuity extended obligations;
focused execution does not qualify those gates.

### B36 dashboard interaction replacement

B36's three normal integration slices have independent source/coverage review PASS.
The actual-deletion source review also passes. Primary full normal133/133 passes in
2,069.698s (34m30s), and approved/notified affected111/111 passes in1,252.242s (20m52s),
both with stable inputs. B36 is complete and qualified.
Source coordinates here refer to `0c78135`, not the pre-adoption inventory ranges.

| Slice / source | Normal replacement | Coverage contract |
| --- | --- | --- |
| U14,23843–24509 | `tests/integration/test_dashboard_scroll_queue.lua` | DISPATCH, COUNTS, OWNERS, NO_ACQUISITION, SAME_OWNER, STALE_TIMER, DRIFT, WHEEL_FAULT. Counts0/1/12/13/37/5000;14 invalidators;28 native owner cells;10 same-owner return/throw cells;16 drift cells. Exact paint/clock/GUID/acquisition bounds, saved/raw ownership and queue retirement remain normal. Independent source/coverage review PASS; focused16/16 with14 assertion probes independently confirmed. |
| U13,24510–25314 | `tests/integration/test_dashboard_native_ui.lua` | MOXIE_RETAIN, ESTIMATE_TIMER, ESTIMATE_NATIVE, SLIDER_NATIVE, GUID_UI, GUID_BOUNDS, MARKER_NATIVE, CREATION_NATIVE, VISIBLE_BOUNDS; all original boundary/fault/reentry matrices, including29 creation sites × fault/reentry, remain normal. Independent source/coverage review PASS;10 methods with11 assertion probes. |
| Lifecycle,25315–25408 | `tests/integration/test_dashboard_cleanup.lua` | Footer enable/coalescing/no collection, retained source loss, and visibility/combat reentry only after old-job cleanup. Preserve successor rows/job through stale callbacks. Independent source/coverage review PASS;4 methods with18 assertion probes. |

`support.dashboard_interaction` authors small real Storage/Collectors/Dashboard fixtures
through B35's mechanical helpers, not its rich eight-pack seed or Commands startup.
Legacy-capability synthetic widgets are not Retail/native verification. Raw-slot cleanup,
acquisition/GUID accounting and saved-graph identity checks apply to each slice.
Both gates pass all30 methods and43 intended ordinary-assertion RED/restored GREEN probes
(U14 16/14, U13 10/11, lifecycle4/18). Full host times are21.275s/15.406s/14.728s;
affected19.973s/12.920s/11.430s. Runner135/135, all84 syntax inputs and lint/style pass.
Affected also qualifies all three mandatory extended hosts (4/1/233 methods). The user
approved affected-selected extended tests after notification; primary displayed exact
scope, reasons, duration uncertainty/comparator and deferral impact before execution.
U14 focused execution is reviewer-confirmed; U13/lifecycle and gates are primary/
implementer-attributed because those source reviewers could not execute shell checks.

After all three coverage reviews passed, the two complete registrations
`R01 lifecycle native enable state recovers and retained renders coalescence collect nothing`
and `R01 post-cleanup visibility and combat callbacks cannot publish across replacement reentry`
were removed: exactly1,569 lines (23840–25408), with no other SelfTests change. Primary
verified that exact comparison; the deletion reviewer inspected source only because Git
access was denied. Shared `redrawPump`/`redrawFixture`, native widgets and B37–B39 consumers
remain; no whole-owner retirement or production test-only separation follows.

### B34 storage reentry replacement

Owner: normal `integration.storage_reentry`. Independent source/coverage review passed
(source-only). Only the six PIECE8/9 registrations below, exclusive `pumpDashboard`,
`startupFixture`, `completeReplacement` and empty enclosing PIECE8/9 scaffolding are removed:
552 lines total. Actual deletion-source review passed (source-only). These are not B35 R01 redraw
cases. The original bodies and helpers were audited, not just the registration titles.

| Original registration start before B29 deletion | Normal replacement domains and retained predicates |
| --- | --- |
| 24360 batched dashboard terminal clock cleanup | Seven render modes: optionsClock/contextClock/clockError/hiddenClock/writeClock/retryCleanup/combatCleanup. No unsafe rows or handle/root replacement; real persisted write, sanitized failure, successor job/batch/driver/status ownership, old callbacks inert pending/complete, explicit post-combat recovery, frame/step accounting and≤16Steps per callback. |
| 24514 combined terminal clock error / cleanup retry | Actual selected terminal clock throws, Hide starts genuine retry, old failure cannot overwrite pending root/job/frame/batch/collector or visible status; successor completes and real writes remain live. |
| 24559 source drift | beforeBatch/terminalClock/finishHide/noRetry/setupShow. Original and replacement input graphs remain unchanged; current invocation explains source drift without original-root ownership, with writes disabled and visible/raw explanation. Retry cases retain the new pending owner; noRetry callback remains inert. |
| 24660 setup return/throw/failure cleanup | createReturn/createThrow/setReturn/setThrow/showReturn/showThrow/failureHide/failureSet. Genuine creation/setup delegates reenter; assertions outside protected calls require actual replacement, pending ownership, inert earlier callbacks and successful successor publication. |
| 24753 explicit cancel/entry cleanup | Both actions×jobCancel/setScript/hide. Exact outer cleanup prefix cancel→SetScript(nil)→Hide stops at reentry; nested replacement cleanup is distinct, and obsolete cleanup cannot continue after successor installation. |
| 24818 thrown work/finish/batch failure | workError/finish/batchFailure×three cleanup boundaries except original finish/jobCancel exclusion (eight domains). Failure uses cancellation; successful finish starts at SetScript(nil). Replacement root/status and liveness remain protected. |

Fresh fixtures use `Runtime.Modules()`, genuine Commands and explicit Native/Legacy widgets,
plus a tiny independently authored `F.DB` startup record. Rendering uses one genuine schema2
record with real Collectors/Dashboard. No rich pack/seed, SelfTests loading, private binding,
source extraction or production API/behavior/packaging change is introduced.
All shared S01 helpers and B35 `redrawPump`/`redrawFixture` remain.

There are35 behavioral domains, one fault method and one three-error cleanup method.
Temporary public bindings restore after setup/delegate/body failures. Cleanup observations
verify order and pre-publication state, without requiring obsolete cleanup after reentry.
Eight public-delegate fault probes cover stale root/job/visible status, stale callback work,
surviving armed successor driver, lost source-drift explanation and private startup/render
error leakage, each requiring ordinary intended assertion RED and exact restoration/GREEN.

Catalog dependencies are the actual host, Core/cooking/runtime/widgets supports and Commands;
the catalog retains Commands' genuine SelfTests source dependency without loading SelfTests.
Direct-host changes and real support/Commands/SelfTests fanout select saved_data,
display_ownership and collection_continuity obligations, including all three existing
extended hosts. No new extended suite or invented accounts/seed dependency is added.
Post-deletion focused normal host37/37 passed in0.931s, including eight intended ordinary assertion
RED/restored GREEN probes. Final full123/123 and freshly approved affected107/107 PASS
include B34 37/37, eight probes and runner131/131. All mapped extended hosts pass; approval
is consumed. This completes B34, not whole-dashboard retirement or G03 separation.

### B32 storage ownership migration

B32 is complete: implemented, independently source/deletion-reviewed and normal/extended-qualified.
Its two original embedded templates
are replaced by five normal corruption scenarios: catalogue replacement/identity-subtree alias and Details
catalogue replacement/tree-identity alias/definition clone. Existing TR Core tests protect
ordinary copy/alias/ownership semantics; G01/G02 protect detached rich fixture producers.
Neither replaces B32's registered-catalogue audit on new-owner reuse or corrupt Details
touched reads.

The bounded replacement is `tests/integration/test_storage_ownership.lua`, normal-only
through real public Storage APIs. Reuse `core_validation.Namespace(true)`, identity/character
inputs and cooking fixture Copy/Unchanged/Kill assertions. Two tiny numeric trees and one
literal Details value are local authored inputs; do not repeat eight-profession topology,
source-extract embedded fixtures or introduce a production test API. B29/B30 fixture exports
remain proposed work, not prerequisites for this independently authored minimal contract.

Each corruption retains a successful cross-owner reuse control, unchanged catalogue
allocation, readable expected values, rejected new-owner absence and unchanged revision,
both captured tokens, counter, caller inputs and identity-aware whole root. Details also
retains corrupt-dependency touched-read refusal; its complete authored value oracle includes
rank0/state2, booleans, ordered multiline descriptions, config/source time and the separate
field observation/build/generation envelope. Public-call faults must fail those ordinary
assertions, restore exact bindings and rerun the same body green.

The new owner's real dependencies are validation.host, support.core_validation and
support.cooking, with saved-data risk trigger/suite membership. No whole-host retirement
entry or production dependency is invented. Focused6/6 and independent source coverage/
deletion-scope review pass; primary also ran runner127/127. Exactly72 registration lines
are removed, with independent actual-deletion source review PASS. Final normal full108/108
PASS in1,790.729s (29m51s), inputs stable; B32 host6/6, runner127/127 and repository statics
PASS. Freshly approved affected92/92 PASS in1,386.848s (23m07s), inputs stable, includes all
three mapped extended hosts (Core oversized4/4, Core validation1/1, startup233/233).
B32 host6/6 with15 fault probes, runner127/127, dashboard488/488 and cache76/76 with
4,412,648 assertions PASS. Results: `artifacts/validation/latest-affected/results.json`,
run `20261217T105154Z-bd5c2424da7f49eca8fef801e0986685`. Approval is consumed; no automatic
repeat is authorized. The later B33 migration replaces its batching registrations and exclusive
helpers; B34 and shared embedded consumers remain. Reviewer shell/Git
access was denied; scope/execution evidence is primary-attributed, not independently run.
Active status/results live in TASKS.

### B33 batching migration

Replacements and independent source/coverage/actual-deletion review are complete; normal
full112/112 and freshly approved affected96/96 PASS. Six replaced embedded registration
templates include three expanded growth cases. Match titles, not original line ranges.

| Embedded title suffix | Required replacement |
| --- | --- |
| frame batch zero clock max16 terminal work counts and clockless fallback | Public `Storage.NewFrameBatch`:33 units as16/16/1, exact counters/statuses, profile priority and clockless one-Step behavior. |
| frame batch two ms boundary seconds conversion and one unit overshoot | Both clock units stop at exactly2ms;7ms indivisible overshoot completes once; a pre-unit2ms observation performs zero work. |
| frame batch selected clock nil nonfinite throw backward overflow no switch fail closed | All nine existing invalid-clock domains, cross-frame backward time, sanitized absorbing failure and no alternate-clock switching. |
| frame batch guard pauses errors and reentry from clock guard job stop additional work | Initial/post-unit guard refusal and resume; clock/guard/job reentry and guard/job throws. Assert nested results outside production protected calls. |
| actual batched startup dashboard growth…callbacks versus steps | Genuine migration, growth, schema2 reopen and Dashboard publication at46/100/200 characters×two professions, exact accounting/caps and at most one distinct catalogue definition per individual Step. |
| batched startup terminal clock cleanup pause supersession and stale publication guards | All seven terminal modes: replaced root, clock failure, combat/selftest pause, clock/cleanup supersession and combat introduced during cleanup; real saved-root/handle publication, cleanup and inert stale callbacks. |

The replacement owners are `tests/unit/test_frame_batch.lua` and
`tests/integration/test_storage_batch.lua`. Units reuse Core/Storage supports and authored
jobs/clocks; integration uses real Commands with minimal schema1 startup inputs. Only rich
growth acquires explicit G02 K09 packs. No production test API, new shared fixture or
extended-only growth split is planned. Fault probes must fail ordinary assertions, restore
exact public bindings and prove clean reuse without presenting a new batch as recovery of
an absorbing failed instance.

Retained B34's distinct **batched dashboard terminal clock cleanup supersession safety and
store revision guards** registration, `pumpDashboard`, the enclosing scope and all shared
consumers. Exactly510 lines containing the six mapped registrations and newly exclusive
`batchJob`, `pumpStartup` and `observeUnitCatalogues` are removed. Both coverage and actual
deletion passed independent source review; reviewer shell access was denied, so Git scope and
execution checks are primary/implementer-attributed. Primary focused5/5 unit,12/12 integration
and128/128 runner checks PASS, with24 intended assertion RED/restored GREEN probes.
Normal full112/112 PASS in2,067.933s (34m28s), stable inputs: B33 hosts5/5 and12/12,
runner128/128, dashboard480/480 and cache76/76 with4,412,648 assertions PASS. All seven unit
hosts total2.264s; B33 integration host31.873s. Lint/style, all72 syntax inputs, structure
and whitespace PASS. Freshly approved affected96/96 PASS in1,214.186s (20m14s), stable
inputs, includes all three existing extended hosts (Core oversized4/4, Core validation1/1,
startup233/233), both B33 hosts with24 probes, runner128/128, dashboard480/480 and cache76/76
with4,412,648 assertions. Affected's unit host took0.008s and integration host28.948s.
Results: `artifacts/validation/latest-full/` and `artifacts/validation/latest-affected/`,
affected run `20261217T132922Z-15594fcdea8944da8b2427d7795537c4`.
B33 qualification is complete; batch approval is consumed, with no further execution/retry authorized.
No whole-dashboard retirement, G03 separation or native crash fix follows.
Current assignment and validation status live in TASKS; every affected extended batch still
requires fresh approval.

### Viewport and continuity chunks

All ranges below refer to `tests/<owner>.lua`. Each table partitions its owner's live
templates once. Complete surfaces, M1 sensitivity and all F/R/V refinements are part of the
membership, not redundant title variants. Current targets remain normal; E\* may separate
only reviewed exhaustive size/burst/callback cross-products while retaining distinct normal
safety representatives. Fixture dependencies are G01/G02 as actually consumed; setter
allocation also consumes the legacy helper root and must detach before that root retires.

| Chunk | Owner; registration-start range; templates | Bounded protection / proposed target |
| --- | --- | --- |
| L01/P1 | COMPLETE; original413–635;6 | Normal budgets/scheduling host; reviews and full/approved-affected qualification PASS. All legacy/fallback48/96/native, cold/warm/drag, input sizes, rounding/clamps/cancel and timer/postcommit domains retained. [Mapping](#l01l04-legacy-scroll-replacement). |
| L02/P1 | COMPLETE; original636–815;3 | Normal complete surface/hover/binding host; reviews and full/approved-affected qualification PASS. All nine-mode/five-clock parity and M1 pixel-blind sensitivity retained. [Mapping](#l01l04-legacy-scroll-replacement). |
| L03/P1 | COMPLETE; original816–988;3 | Normal exact audit/wrapped-nested/refusal host; reviews and full/approved-affected qualification PASS. All eleven final drifts and three entry refusals retained. [Mapping](#l01l04-legacy-scroll-replacement). |
| L04/P1 | COMPLETE; original989–1244;4 | Normal return/throw/newer-owner/lifecycle/guard/tuple/mileage host; reviews and full/approved-affected qualification PASS. All 60 interactions and exact ledger bounds retained. [Mapping](#l01l04-legacy-scroll-replacement). |
| H01/P2 | `refresh_continuity`;425–635;5 | Frozen refresh/coalescing; provenance, generation, GUID and every option refusal; unchanged roots/tokens. N. |
| H02/P2 | `refresh_continuity`;636–870;7 | Retain/cancel/hide/drop, combat/source corruption, historical actions/hover, ticker/scroll, zero/full/unknown/N/A and archive exception. N. |
| H03/P2 | `refresh_continuity`;871–1203;9 | Eligibility/Active/Token/Revision/native/build faults and reentry, early demotion, row/status/hover/scroll ownership, retry refusal. N + E\* callback cross-products. |
| H04/P2 | `refresh_continuity`;1204–1305;3 | Bounded no-account-walk preparation, stale warning truth, visibility/combat/clock/source-query faults. N. |
| H05/P2 | `refresh_continuity`;1306–1499;6 | Build/cancel reentry, no old dispatch after new paint, mutation revocation, partial/completed-cache failure, identity/generation and frozen cyan. N. |
| H06/P2 | `refresh_continuity`;1500–1746;7 | F1 backward clock, F2 same-build ownership, self-only Refresh/timer/Render wrappers, exact public signatures and one-shot permission nonleakage. N. |
| H07/P2 | `refresh_continuity`;1747–2065;9 | F3 pre/post-entry throws, newer replacements, wrapper-independent/private cleanup, native reentry, widget faults and cancellation ownership. N + E\* exhaustive wrapper matrix. |
| H08/P2 | `refresh_continuity`;2066–2159;2 | V01 exact loaded identifier only on Shift, retained/ready contexts, missing/throwing/nontrue Shift fallback. N. |
| Q01/P2 | `collection_continuity`;103–295;13 | Actual request/event/Scan/frame order; bounded no-eager handoff; coherent repeated successful provenance, zero/full/invalid clock and item retry/timeout. N + E\* order/provenance matrix. |
| Q02/P2 | `collection_continuity`;296–405;5 | Missing/malformed/stale/wrong-scope signals, source/GUID/options/generation drift, changed-again refusal, ≤12active reads/no account copy. N. |
| Q03/P2 | `collection_continuity`;406–550;5 | Signal/Active/Token/clock/widget faults, native/model reentry and unsignalled mutation preserve newer paint/status/hover/scroll. N + E\* callback matrix. |
| Q04/P2 | `collection_continuity`;551–676;8 | One-shot/throwing wrappers, historical actions/hover, unknown/N/A, lifecycle/backward-clock revocation, no preliminary cyan demotion and same/new-build ownership. N. |
| F01/P2 | `fontstring_continuity`;21–129;4 | Native nil/no-text versus intentional blank; pending icon-only/hidden gear, both own professions and mixed46 historical controls. N + E\* positions/labels. |
| F02/P2 | `fontstring_continuity`;130–174;2 | GetText throws/invalid types revoke; valid nil reentry cannot touch newer owner/status/hover/scroll. N. |
| F03/P2 | `fontstring_continuity`;211–313;3 | Actual closed/requested/successful Scan with blank labels, both frame orders, bounded handoff/no UI acquisition. N. |
| S01/P1 | COMPLETE; source/coverage/deletion reviewed and full/approved-affected qualified;8 originals removed | All domains stay normal in `integration.scroll_budgets`; [complete membership and public observer limits](#s01-scroll-performance-budgets). No unit/extended split. |
| S02/P1 | COMPLETE; source/coverage/deletion reviewed and full/approved-affected qualified;5 originals removed | Normal `integration.scroll_surfaces`; [complete membership and observer limits](#s02-scroll-performance-surfaces): same-clock full surface/hover parity, authored estimate truth, nested permission refusal, refresh audits and unchanged-token corruption. |
| S03/P1 | COMPLETE; source/coverage/deletion reviewed and full/approved-affected qualified;5 originals removed | Normal `integration.scroll_revocation`; [complete membership and observer limits](#s03-scroll-performance-revocation): native-versus-clock queues, all13 drifts, four throws and four token/evidence modes. |
| S04/P1 | COMPLETE; source/coverage/deletion reviewed and full/approved-affected qualified;4 originals removed | Normal `integration.scroll_ownership`; [complete membership and observer limits](#s04-scroll-performance-ownership): full4×5 successor matrix, both pre-entry throws, eight refusal modes, native nil-label/frozen-cyan continuity. |
| S05/P1 | COMPLETE; source/coverage/family/deletion reviewed and full/approved-affected qualified; whole owner retired | Normal `integration.scroll_handoff`; [complete membership and observer limits](#s05-scroll-performance-handoff): genuine collector whole-cell handoff after optimized paint. Requires Q fixture contract, not Q-family retirement. |
| N01/P1 | COMPLETE; reviewed/full/approved-affected qualified;4 originals retired | Normal movement/overlap/geometry/cold-warm bounds; [retirement map](#native-viewport-owner-retirement). Historical pre-adoption range182–293. |
| N02/P1 | COMPLETE; reviewed/full/approved-affected qualified;7 originals retired | Normal scheduling/hover/timers/pending/recovery/clocks; [retirement map](#native-viewport-owner-retirement). Historical pre-adoption range294–475. |
| N03/P1 | COMPLETE; reviewed/full/approved-affected qualified;6 originals retired | Normal complete profession surfaces/options/capabilities/ACK/data/corruption; [retirement map](#native-viewport-owner-retirement). Historical pre-adoption range476–599. |
| N04/P1 | COMPLETE; reviewed/full/approved-affected qualified;7 originals retired | Normal text/ownership/surfaces/hover/mileage/inheritance; [retirement map](#native-viewport-owner-retirement). Historical pre-adoption range600–745. |
| N05/P1 | COMPLETE; reviewed/full/approved-affected qualified;6 originals retired | Normal setup/lifecycle/tooltip/ACK/readback; [retirement map](#native-viewport-owner-retirement). Historical pre-adoption range746–840. |
| N06/P1 | COMPLETE; reviewed/full/approved-affected qualified;4 originals retired | Normal complete physical containment/last resort/newer ownership; [retirement map](#native-viewport-owner-retirement). Historical pre-adoption range841–938. |
| N07/P1 | COMPLETE; reviewed/full/approved-affected qualified;3 originals retired | Normal intrinsic Tool letters/omission/physical clearing; [retirement map](#native-viewport-owner-retirement). Historical pre-adoption range939–967. |
| N08/P1 | COMPLETE; source/coverage/deletion reviews and full/approved-affected qualification PASS;8 originals removed | [N08 mapping](#n08n09n10-native-replacements): latest compatible/incompatible publication, resumed Hide/combat/current repair/throw, unavailable recovery and explicit Hide; all19 behavior domains normal. |
| N09/P1 | COMPLETE; source/coverage/deletion reviews and full/approved-affected qualification PASS;6 originals removed | [N09 mapping](#n08n09n10-native-replacements): full layout/control repair, guarded Layout wrappers, every physical binding/no offscreen lender, unsafe-row refusal and exactly24audits/zero builds; all28 behavior domains normal. |
| N10/P1 | COMPLETE; source/coverage/deletion reviews and full/approved-affected qualification PASS;5 originals removed | [N10 mapping](#n08n09n10-native-replacements): LASTnative/LASTrepair old-offset input, operation-entry ownership, TRUEidle zero work and incompatible/new publication refusal; all16 behavior domains normal. |
| N11/P1 | COMPLETE; reviewed/full/approved-affected qualified;9 originals retired | Normal neutral/actual-collector provenance and physical handoffs; [retirement map](#native-viewport-owner-retirement). Historical pre-adoption range1464–1585. |

Viewport/continuity reconciliation: **88 remaining templates = refresh48 + collection31
+ FontString9**. All23 scroll and46 native templates have normal replacements below.
Ordinary and extracted string-host cases both count;
helper definitions, instrumentation and source-string boundary searches do not. Legacy/native
loops and all48/96/path/before-after/throw variants travel with their listed template.
The sixteen legacy-scroll, eight S01, five S02, five S03 and four S04 templates are now replaced and accounted
for separately below. All S source/coverage, family/source-consumer and actual-deletion
source reviews PASS. User-authorized whole-owner retirement is qualified by full150/150
and freshly approved/notified affected115/115, both with stable inputs.

### B27 native Knowledge replacements

Independent replacement coverage, retained-producer/consumer and actual-deletion reviews
PASS SOURCE ONLY; normal full159/159 and freshly approved affected130/130 qualify B27.
Both reports declare PRIMARY and stable inputs; reviewer runtime was not executed.
G02 detached host consumers, not embedded
S01 acquisition. The latter now uses a local unregistered rich producer rather than the
removed combined K09 registration; its required original fixture inputs are retained.
`knowledge_native` is an inert, fresh, host-only input factory: eight
named tuples (Inscription first), a minimal four-tab/six-path native graph and corresponding
public collector APIs. It produces no expected totals and loads no addon. Unit loads
Core/Data/Knowledge only; both integration hosts load the genuine nine-module runtime,
not Commands/SelfTests. Schema1 roots are explicit, never schema2 handles.

U=`tests/unit/test_knowledge_native.lua`,
L=`tests/integration/test_knowledge_lifecycle.lua`,
S=`tests/integration/test_knowledge_storage.lua`.
The seven loops are Enchanting/Alchemy/Blacksmithing/Jewelcrafting/Engineering/
Leatherworking/Tailoring, not Inscription. All14 templates expand to50 original cases.

| Original registration start (original line) | Normal replacement |
| --- | --- |
| Full native evaluation19511 (7) | U `testEvaluationAndTotalsOrderUnlockFaults`: typed raw/all trees, ordered children, purchased `{2,2,1,0}`/capacity `{9,2,1,5}`, shared5 and unlock subtraction. S `testEightRichProducerVectorsAndCombinedSchema1Budget`: all8 rich producer raws, independent per-tree vectors/counts35/27/22/30/35/21/32/26. Existing G02 `test_viewport_fixtures` keeps the independent228-path topology oracle, JC1-point/Engineering fourth-child35-point cases and both producer faults. |
| Scan/Apply/Open/archive/offline/hover19554 (7) | L `testSevenScanReopenOfflineHoverStaleArchive`: localized identity/unspent0, schema1 reopen/copy, every path/indent and Shift warning/time, full Details scope, offline immutable rendering with acquisition forbidden, unknown105 retaining100, stale and archive110/reopen hover cues. |
| Coherent config/order/rank/cap/balance19641 (7) | L `testSevenCoherentLocalizedVariants`: config+777/source37/unspent11, rank decrease/cap+2, localized labels, first/fourth exchange, currency reorder, shared7 vs auxiliary3. Tailoring explicitly uses unlocked-zero/no paid decrement. |
| Combined eight-snapshot budget19704 | S `testEightRichProducerVectorsAndCombinedSchema1Budget`: genuine `Accounts.K09Packs` five-part tuples replayed through Core.Apply, rich228 paths, occurrence budget≤50000, detached copy/Open, eight offline ViewModel/actual Dashboard rows, four trees/not fresh. |
| Resolver/immutable registry19781 | U `testResolverMatrixAndOveracceptanceFault`: all8 exact/localized tuples;288 malformed fields,16 locked metatables,7 listed bad roots/tuples plus nil, identity/edge unchanged registry. |
| Arbitrary Inscription70002 currency19843 | U `testArbitraryCurrencyAndOveracceptanceFaults` and S `testArbitraryCurrencyAtomicApplyAndSensitivity`: individually valid native paths, no evaluated numeric totals, invalid typed raw, atomic Apply refusal/unchanged input and DB. |
| Evaluator currencies19870 (7) | U `testCurrencyMatricesAndPartialDistinctionFaults`: coherent wrong-profession3902 including partial typed refusal;35 missing/conflictingSpent/conflictingQuantity/duplicate/missingPathSpend inputs, typed-partial/no numeric distinction, positive auxiliary19/999/1000 excluded from shared5/quantity0. |
| Previous/first-failure/recovery19931 (7) | L `test175HistoryFirstFailureRecoverySequences`: exact25 modes×7, baseline100→failed120/generic skill61→fresh-DB first failure→genuine recovery130. Preserve index/all tree values/times and old generation graph, unknown attempts/stale/not-fresh, no invented numeric first values/caps, wrong-currency raw history/bounded reason. Sparse tabs and graph-global refusal remain. Limits8/64/16/64/16 grow locally; fourth late child is actually read. `testEngineeringFourChildren35PointControlAndLateRead` adds a genuine four-child/35-capacity control. |
| Acquisition drift20123 (7) | L `test35RealAcquisitionDriftSequences`: five source/config/context/serial/revision changes during genuine GetNodeCost, false Scan, entire DB/active identity/scannedAt100 unchanged, empty fresh, offline not fresh, genuine recovery130. |
| Cross-owner20168 | S `testOwnerIncomingEmptyActiveArchiveMatrices`: seven cyclic pairs×3 kinds=21 incoming,14 empty tree-only,42 active/archive Open refusals and7 own tree-only controls; standalone trees typed-valid before attribution; refused graphs unchanged. |
| Independent partial raw/tree times20235 | S `testIndependentTimesAndAlignmentSensitivity`: Enchanting partial raw140, tree130/quantity8, other trees100, no forced reconciliation; authored legacy nonnative raw/tree pair still reopens. |
| Payload/assembled DB budgets20269 | S `testPayloadBudgetGenericCommitFirstFailureRecoverySensitivity`: Engineering Knowledge result with50000 padding children, history retained/unknown numeric while skill77 commits, no first numeric, restore/recover130. `testExactly50000AssembledDatabaseBudgetSensitivity`: exactly50000 occurrence DB opens; adding shared maxQuantity makes genuine next Scan fail atomically without replacing active/scannedAt100 or fresh. No copier mocks/raised limits/truncation. |
| Unsupported identity20329 | L `testUnsupportedAndFabricationSensitivity`: only skillLineID99999 changed after genuine Context, generic commit, unsupported/no-value raw, no numeric tree last, reopen. |
| Legacy generic markers20354 | S `testBothGenericMarkersAndRejectionSensitivity`: both policy/accountingPolicy native-looking skill extensions stay typed-valid, applicable and reopenable. |

`testExactNativeCaptureLimitControls` also accepts each exact8-tab/64-path/16-child/
64-currency capture boundary independently. Sixteen costs are captured completely but,
correctly, cannot establish single-unit-spend numeric accounting;17 costs refuse.

Default/variant normal workers independently assert actual node purchased/current/active
ranks, active/next entry ranks and native/spend caps, including paid partial next ranks
4 (default) and3 (variant), Tailoring unlocked-zero next1 and full nodes without next entries.

Behavioral faults use ordinary workers: genuine GREEN, named ordinary assertion RED,
finally-style exact edge/scalar/reference and raw/resolved public binding cleanup, then
the same assertion against the same actual fixture/output graph before propagating RED.
Output-only substitutions use journaled result slots preserving original nil/false/table
bindings; restored output graphs are independently checked for identity/edge changes.
Each probe also reruns its whole worker in the same namespace. Three exception-cleanup
regressions reject non-assertion/setup failures while proving exact input/saved-graph/
reference restoration and subsequent clean use. All34 behavioral probes retain their domains.
U covers resolver overacceptance,
totals/tab/child order/unlock accounting, arbitrary/wrong/shared currency acceptance and
partial-vs-invalid typing. L covers history value/time destruction, dropped generic update,
first unknown→zero, false recovery freshness, drift reported success, fabricated unsupported
raw, missing stale/archive hover and forbidden acquisition (caught then failed by the
ordinary acquisition-count assertion, not a sentinel crash). S covers owner Apply and
active/archive Open overacceptance, timestamp alignment, budget accepted/whole-scan
aborted instead of generic commit, arbitrary Apply and generic-marker rejection.
Wrong RED markers, survivors and setup exceptions fail.

Catalog: the inert support has no dependencies; three hosts have direct native/core-validation
edges, integrations runtime/widgets, storage additionally accounts. All three participate
in profession_evidence; integrations saved_data; lifecycle also continuity/display ownership.
Direct U hints select U/no extended execution; L selects L+all3 existing extended hosts;
S selects S+extended Core validation/oversized; shared support selects all3 normal+all3
extended. Runner regressions assert exact edges/profiles/argv/parse, affected sets/reasons/
approval and genuine reverse fanout while retaining Commands↔SelfTests/dashboard ownership.
These selection tests use plans/mocks, not execution of extended or full runtime batches.

`integration.embedded_native_seed` exercises the actual retained lifecycle entry through
existing SelfTests runner interfaces. It verifies eight same-schema1-account genuine scans,
independent rich shape/totals/currencies/gear/time/budget, supplementary Accounts equality,
cached reuse and third-scan refusal/restoration followed by complete retry without partial
cache publication. Its real SelfTests/runtime/accounts/core-validation dependencies and
saved_data/profession_evidence risk edges are separately protected; U/L/S stay detached.
The local496-line producer preserves seven original input records/193 paths; K2 adds35.
Primary confirmed original-input equality minus21 evaluator-only fields and source scope:
1,404 original K09 lines plus one redundant blank removed,496 producer lines retained,
and only the S01 call replaced (net909 fewer addon lines). No test registration restored,
host-only addon import, new public API, gameplay behavior change or whole-owner retirement.
Latest full/affected U/L/S/embedded6/11/9/2 PASS in both gates; runner160 PASS, dashboard401
PASS, syntax/lint/style/whitespace/current structure and33 structural regressions PASS.
Full2,026.188032s; affected1,265.507855s, including all three mapped extended hosts4/1/233.
Exact latest report IDs/timings are in TASKS and the testing strategy; approvals consumed.
These are not client proof, independent runtime reruns, a crash fix or a controlled speedup.

<a id="s01s05-scroll-performance-retirement"></a>
### S01–S05 scroll-performance retirement

All **23 original templates =8+5+5+4+1** retain their settled normal domains, thresholds,
clocks, Cartesian members, physical/data safety and behavioral fault/restoration checks.
All five source/coverage reviews PASS; complete-family/source-consumer review PASS
(source-only, ses_d65581b4cffepj9QxhbvtX47SA). Earlier four scoped actual-deletion reviews
PASS. The user separately approved whole-owner retirement after these reviews.

| Original registration starts at0ab9e430 | Normal replacement owner / maintained detailed map |
| --- | --- |
| 38,95,105,116,131,211,250,306 (8) | `integration.scroll_budgets` — [S01 budgets](#s01-scroll-performance-budgets) |
| 401,441,474,508,540 (5) | `integration.scroll_surfaces` — [S02 surfaces](#s02-scroll-performance-surfaces) |
| 601,621,643,699,730 (5) | `integration.scroll_revocation` — [S03 revocation](#s03-scroll-performance-revocation) |
| 781,832,865,904 (4) | `integration.scroll_ownership` — [S04 ownership](#s04-scroll-performance-ownership) |
| 947 (1) | `integration.scroll_handoff` — [S05 handoff](#s05-scroll-performance-handoff) |

Deleted the remaining74-line `tests/scroll_performance.lua`: owner-local setup/imports1–10,
sole S05 registration11–59 (baseline947–995), and reporting/footer60–74. No zero-case owner
remains. Relative to the orchestration baseline this retires the entire1,010-line host.
Removed only `fixture.scroll` from current components and its display_ownership suite
membership; it had no risk trigger or other risk membership. The catalog maps its exact
retired path to all five normal owners above and this combined evidence anchor.
Actual whole-owner deletion review PASS (source-only). The user-approved retirement
validator exception also passes independent source/correctness review: complete
multi-component SCCs must consist entirely of correctly classified addon Lua code owners;
self-dependencies, all other cycles, retirement chains and historical blockers remain
rejected. This admits the genuine Commands/SelfTests cycle without removing real S05 edges.
Primary normal full **150/150 PASS** in2,603.431904s (43m23s), and freshly
approved/notified affected **115/115 PASS** in1,228.961129s (20m29s), both inputs stable.
All69 methods (20/12/14/17/6), behavioral fault/restoration checks, runner158/158,
structure regressions33/33,94 syntax inputs and lint/style/current structure/whitespace
PASS in both gates. Only mapped startup extended executes in affected:233/233 in257.674708s.
Core extended hosts are parsed, not executed or newly qualified. The five normal S hosts
total220.939860s in full and198.039s in affected. Source reviews are independent; Git scope
and gate execution are primary-attributed, not independent runtime re-execution.

Lua/Python/JSON consumer search finds no live source import of the retired owner; remaining
references are catalog retirement metadata and runner selection/refusal assertions.
`support.scroll_performance` remains the S01–S04 composition dependency; S05 keeps its
actual collection/widgets/runtime imports. Shared viewport_runtime/scroll/widgets/accounts,
collection_continuity and profession supports remain for render/native/cache/transaction/
runtime/collection consumers. All five replacements, their faults and production are unchanged.
All five remain in display_ownership triggers/suites; only S05 also joins collection_continuity,
and none gains saved_data membership. Retired hint/deleted inventories select exactly all
five plus mandatory extended startup via both display/collection risks. Common-scroll edits
still select S01–S04, not S05; collector support/Commands still select S05, not its siblings.
Wider runtime/widgets/Dashboard/Collectors ancestry retains all three existing extended hosts.
Runner regressions cover these edges, unrelated-owner isolation, missing replacements,
empty mapping refusal and empty/failing controlled replacement hosts. No retired source is
opened, parsed or executed. Full includes all five normal replacements but no extended
execution; affected retains mandatory extended approval. Latest results are in
`artifacts/validation/latest-full/` and `artifacts/validation/latest-affected/`.
The batch approval is consumed; plan-only selection never approves another execution.

<a id="s01-scroll-performance-budgets"></a>
### S01 scroll-performance budgets

Independent source/coverage review **PASS** (source-only). PRIMARY authorized removal of
exactly the eight reviewed bodies below: original lines38–334 (297 lines), plus the now-unused
owner-local identity/specs bindings. **Actual-deletion source review PASS; combined gates
remain deferred.** The same independent verifier reviewed the actual deletion source without
reviewer commands. Primary confirmed the actual diff against0ab9e430: only these eight
bodies and unused destructuring were removed; the remaining15 cases/suffix are unchanged.
Executions remain primary/implementer-attributed. S01 preserved all15 S02–S05 registrations;
the subsequent scoped S02 removal below left all10 S03–S05 registrations and their used
helpers/imports. The later authorized whole-owner retirement is recorded in the combined
[S01–S05 map](#s01s05-scroll-performance-retirement).
Coordinates below identify registration starts before this scoped removal, not live line
numbers or standalone deletion ranges.
All domains remain normal integration; S02–S05 are not implemented by this slice.

| Original start / registration | Replacement method / retained oracle |
| --- | --- |
| 38 — rich48/96 five actual wheel paints reject old expansion and duplicate checks | `testRich48And96FivePaintsExactSizeInvariant`: both full sizes, five real wheel callbacks and frame paints, each paint and aggregate bounds, destination15, every counter identical across sizes, same12 physical widgets with destination row bindings; root/fresh/rows/completed/tokens unchanged. |
| 95 — actual wheel rejects heavy generation copies independently | `testIndependentFivePaintHeavyCopyGuard`: separate five-paint heavy-copy assertion, with unchanged data and physical reuse checks. |
| 105 — actual wheel rejects duplicate check workload independently | `testIndependentFivePaintDuplicateCheckGuard`: independent five-paint Check≤24000 and Check≤2×widget+1280 assertions. |
| 116 — unchanged1000 offsets no paints or expansion | `testExactly1000UnchangedOffsets`: exactly1000 public unchanged-offset calls; zero Render/Active/Read/heavy/Clock and unchanged data/identity. |
| 131 — scalar row evidence bounded detached and built only for included rows | `testCompletedAndCharacterFilteredCompactEvidence`: completed job owns published48 rows; evidence map keys are actual row references, exact explicit fixture character/profession/family/generation/eligibility and public token identity, only8 allowed keys, ≤13 allowed scalar provenance fields and≤32 leaves (token identity excepted). Entry/provenance tables are detached from every saved/row graph table. Character filter includes only `scroll-rich-1`/2913, evidence count equals the single included row (<48). |
| 211 — evidence archive and N/A explicit eligibility with cancelled failed release | `testActiveArchiveNAAndCancelInterveningApplyRelease`: genuine mixed46 recipe and Archive;45 active vs1 archived row, separate active/archive eligibility and2906/2913-only concentration capability. Cancel and genuine intervening Apply/failed Step both release rows/evidence. |
| 250 — metadata uses existing one-row units without extra expansion or preparation phase | `testEveryBuildStepUsesExistingSingleRowUnit`: only freshness/rows/sort/verify-freshness, each genuine Step≤1 Row/Token and Token delta≤Row delta, exactly48 each, zero Read/Active, maxOperations≤128. |
| 306 — ready qualification touches only twelve destination metadata entries without priming | `testCold96MetadataOnlyDestination4Through15`: cold96 map trap records all lookups, only destination rows4–15 allowed and exactly36 lookups for ScrollTo(3); full ready bounds, unchanged data/tokens and physical reuse/bindings. No ready warmup primes the trap. |

`support.scroll_performance.Bind({check,eq})` composes fresh Runtime/Scroll/Widgets
bindings per constructor. Rich fixtures lazily acquire genuine K09 eight-profession
packs and Storage.Apply at48/96; plain fixtures keep the mixed46 recipe without rich seed.
The support contains composition and scoped `AtPaint` only, not scenarios or old-case replay.
AtPaint delegates with complete nil-hole return arity and self/arguments, injects once only
inside public Render after the selected real delegate returns, and restores raw bindings.

Observation reuses `viewport_scroll.observe/uiProof/wheel/assertReadyStats`. It wraps
public boundaries and widget metatable methods: **not** exact private setter counts,
Retail/native evidence, latency, or an extension of the L/N private-observer exception.
For every ready paint: Render=paints, Active/Read/heavy/build/identity=0, Copy≤3×paints,
Clock=paints, Estimate≤12×paints, Check≤2×widget+256×paints. Physical/data checks occur
outside measured windows. Setup and body/delegation now share one protected observer
envelope; installed bindings restore in reverse order, preserving inherited raw absence.

Ordinary assertion RED/restored GREEN trials invoke real forbidden Active, Read,
generation Copy, NewBuildJob, UnitGUID and extra Now work; a separate24001-Check
workload fails the independent five-paint ceiling. Additional trials reject bad evidence
shape, aliased provenance, retained cancelled evidence, paint-time offscreen metadata
access and omitted inherited-binding cleanup. Each requires its intended assertion marker
and explicit reached boundary. Same-fixture observer trials cover partial setup (after
table.sort installation), body and delegated errors, inherited Render and selected SetText
cleanup, plus clean reuse. AtPaint checks forwarding/arity and setup/body/delegate cleanup.
If the body catches a Render throw, subsequent outside-Render public delegates remain
disarmed; the original throw stays visible and the same fixture settles/reuses cleanly.

The catalog declares actual Runtime/Scroll/Widgets support imports and validation.host.
The owner joins display_ownership triggers **and** suites, not saved_data or
collection_continuity merely for fixture Apply usage. Direct host/common-support edits
select this normal host plus mandatory `extended.startup`; viewport/production ancestry
retains its genuine wider fanout, while collection-support/Commands/unrelated-owner edits
do not invent an S01 dependency. Runner regressions retain the mapped retired path, exact discovery
and existing consumer-selection expectations, full-without-extended and mandatory affected
extended selection. Focused passes are not a full/extended qualification; current results
and review/next-action status live in TASKS.

<a id="s02-scroll-performance-surfaces"></a>
### S02 scroll-performance surfaces

Independent source/coverage review **PASS** (source-only, verifier
ses_d672ab4cfffeNKibQ9uMe5BxrY). PRIMARY authorized removal of exactly the five reviewed
bodies below and proven-unused owner-local helpers/bindings. **Actual-deletion source review
PASS** (independent reviewer ran no commands); combined full/approved-affected gates PASS. `tests/integration/test_scroll_surfaces.lua` /
`integration.scroll_surfaces` returns12 normal LuaUnit methods and is unchanged.
Removed bodies: pre-removal103–279 (177 lines), baseline401–577; local equal37–55
and surface56–102 (66 lines total), baseline335–400. Only unused observation/wheel
destructuring was also removed. After S02 removal, all10 S03–S05 bodies and the atPaint-through-footer suffix
remained byte-identical by implementer in-memory checksum comparison. No shared helper,
replacement, support, catalog or whole-owner retirement accompanied this removal.
Coordinates below are settled pre-S01-removal registration starts, with pre-S02-removal
starts in parentheses, not live line numbers or further deletion authority.

| Original start / registration | Replacement methods / retained oracle |
| --- | --- |
| 401 (103) — rich visuals and normal/Shift Tool hovers match direct Render | `testRichCompleteSurfaceAndToolHoversAllSixClocks`: genuine eight-profession K09/Storage.Apply rich48 and12 actual widgets, all `{200,0,99,100,1000000,false}` clocks; full fast/direct projection plus detached complete style maps for all13 original cell parts and every tree bar/label. Retains shown/text/size/value/texture/atlas/font/styles, physical bindings and normal+Shift hover lines/link. A genuine class metadata Apply and authored C_ClassColor input also assert exact `{0.2,0.4,0.9}` output. Fast paint has full ready bounds; direct Render has exactly12 Active,1 Clock,≤12 estimates. Root/fresh/rows/completed/tokens are unchanged during comparison. |
| 441 (143) — zero/full/unknown/no-rate/backward and explicit N/A | `testAllFiveObservedModesAndEveryNAProfession`: original mixed46 plain fixture, every mode, full fast/direct parity and unchanged data/tokens; all five IDs2908/2911/2912/2916/2917 must actually be reached and show em dash/no cyan. `testAuthoredEstimatedObservedUnknownAndClassColorTruth` adds independent expected quantities/cyan/class color for all six clocks and all five modes, plus a genuine Archive/new unknown generation with no preceding success. An unknown attempt over an existing successful500 observation correctly retains that observation/estimate; a never-observed generation is `?`/no cyan. |
| 474 (176) — transparent self-only Render and nested public Render | `testTransparentWrapperAndNestedPublicRenderPermission`: a transparent self-only wrapper retains ready bounds; nested public Render at actual Skill.SetText reaches2 Render/12 Active, does not inherit ready permission and is not retained. Full graph/token proof remains. |
| 508 (210) — warm cache still audits then coalesces | `testWarmRefreshAuditsAndThreeCoalescedRefreshes`: warm3→0, exactly12 real Active audits on Refresh, retained job; exactly three repeated Refresh calls preserve job, steps, read count and current dot; pending ordinary frame adds zero audits, then genuine driver settles. Root/fresh/old rows remain unchanged. |
| 540 (242) — unchanged-token compact-record/referenced-catalogue corruption | `testUnchangedTokenRecordAndReferencedCatalogueCorruption`: separately poison selected skillLevel and a genuinely referenced tree catalogue capacity; public token stays identical, genuine full audit reads>0 and≤12, every shown physical row is demoted (dot and cyan), poisoned graph/token remain unchanged. Restore the input and rebuild/reuse the same namespace/environment/UI. |

The S02-only adapter supplements `viewport_surface.Surface/Equivalent` locally; the shared
API and `scroll_performance` composition support are unchanged. Public
`viewport_scroll.observe/uiProof/wheel/assertReadyStats` observations remain wrapped host
boundaries, not private setter counts, Retail/native evidence or an expanded L/N observer
exception. Every ready paint asserts Render=paints, Active/Read/heavy/build/identity=0,
Copy≤3×paints, Clock=paints, Estimate≤12×paints and Check≤2×widget+256×paints.
Physical surfaces, bindings and graph checks stay outside measured windows.

Ordinary assertion workers exercise GREEN/intentional named RED/restored GREEN for:
complete-style physical divergence; extra normal and Shift hover output after genuine
delegation; a wrong quantity returned by the shared real estimate delegate (both paths
still agree, independent truth rejects it); skipped nested unowned audit; omitted refresh
audit; and false acceptance of each corrupted source via stale valid public Active results.
Each requires its intended marker and a reached boundary outside production protection.
These eight behavioral faults reuse the same fixture after restoration. A ninth cleanup
probe proves that an omitted inherited SetText raw-binding cleanup fails even when its
resolved method is identical. Separate setup/body/delegated-failure restoration trials
cover Render, inherited SetText, table.sort, widget metatable SetText, Active and Now,
then repeat ordinary parity on the same namespace/environment/UI.

The actual catalog owner imports validation.host, support.scroll_performance and
support.viewport_surface. It joins display_ownership triggers **and** suites, not saved_data
or collection_continuity. Runner regressions update exact discovery/manifests, current
common-support consumers and viewport fanout. Direct S02/common/viewport_surface edits
require mandatory extended startup; genuine broader production/viewport ancestry keeps
all three mapped extended hosts. Collection-support/Commands/other-host edits do not
invent a dependency. Full/integration plans discover S02 without executing extended;
these are plan regressions, not batch execution. Latest focused results and next action
live in TASKS; combined full/approved-affected qualification is complete under the family map.

<a id="s03-scroll-performance-revocation"></a>
### S03 scroll-performance revocation

Implemented in `tests/integration/test_scroll_revocation.lua` /
`integration.scroll_revocation`; independent source/coverage review **PASS** (source-only,
verifier ses_d671c82e1ffeG7xRyXxi322H3n). PRIMARY authorized exactly the five reviewed
registrations and proven-unused local bindings. **Actual-deletion source review PASS;
combined full/approved-affected gates PASS.** Removed pre-removal56–235 (180 body lines), baseline601–780.
Only unused rich/uiProof/assertReadyStats destructuring was simplified to the still-used
observe binding (pre-removal31–32). At the S03 deletion handoff, atPaint and the entire
S04/S05-through-footer suffix were byte-identical to baseline by implementer in-memory
comparison, with five registrations at55/106/139/178/221. The subsequent S04 scoped removal
is below; owner/catalog and shared supports remain. Replacements are unchanged.
No production change or whole-owner retirement.
Coordinates below are baseline registration starts at0ab9e430, with pre-S03-removal
starts in parentheses, not further deletion authority.

| Original start / registration | Replacement methods / retained oracle |
| --- | --- |
| 601 (56) — SAME_OWNER native queue then throw | `testSameOwnerNativeSetTextAndProtectedClockDistinctQueues`, native member: the genuine rowRange.SetText delegates, queues12 then17 and throws inside actual Render. ScrollTo protects it; old values retain/demote at offset1, next ordinary frame has exactly0 Render and stays1. Full saved/fresh/rows/completed/token proof remains. |
| 621 (76) — SAME_OWNER protected clock queue then throw | Same method's distinct clock member: genuine Now delegates then queues12→17 and throws. Destination row2 completes, not retained and no cyan; next ordinary frame paints offset17 with all ready bounds. Data/token proof remains. |
| 643 (98) — source/options/context/rows drift | `testAllThirteenPaintTimeDriftsIncludingGenuineApply`: all `{detach,replace-source,root-directory,options,options-ref,GUID,fresh,serial,collector-revision,storage-revision,rows,completed,context}` after genuine Check inside Render. Storage revision uses real `Storage.Apply` through the existing write helper and requires changed public token. All visible dot/cyan demote and no reusable ready evidence survives; replaced rows are never restored. Test-owned inputs restore after assertions, then the same UI/namespace/environment rebuilds normally. |
| 699 (154) — four throwing boundaries | `testAllFourThrowBoundariesThenSafeRefresh`: actual `{Check,Token,Clock,Widget}` delegates followed by a throw inside Render, with reached boundary and protected ScrollTo. Clock completes observed row2/no cyan/not retained; others retain/demote. Refresh cannot borrow failed evidence, genuine build settles, saved root is unchanged and the same UI subsequently paints with ready bounds. |
| 730 (185) — four token/evidence modes | `testAllFourTokenAndDestinationEvidenceModes`: genuine rich48/K09/Apply/twelve-widget build and job evidence, substitutions precisely at armed Token reads1/2 retain/demote followed by safe Refresh. Both mismatched generation and missing destination-row evidence use exactly12 genuine Active calls, not ready permission. Root/fresh/rows/completed/tokens are unchanged. Genuine subsequent jobs are tracked only through public NewBuildJob. |

Fourteen normal LuaUnit methods include nine behavioral intended-marker RED/restored GREEN
probes and a separate cleanup sensitivity assertion. Queue probes use genuine wrong latest
queue or erroneous queued work after native failure; the cyan and accepted-drift probes
perturb physical estimate output after real Render; obsolete rollback restores the wrong
old rows after real Render. Token probes replay the genuine token over an actually reached
substitution. Evidence probes temporarily present valid evidence only during real Render,
demonstrating rejection of false fast acceptance with an ordinary12-Active assertion.
Markers: `S03 failed-paint queue cleared`, `S03 protected-clock latest queue survives`,
`S03 failed clock no cyan`, `S03 drift demotion options-ref`,
`S03 obsolete rows never restored`, `S03 changed token retained` (both reads), and
`S03 evidence genuine ordinary twelve Active` (both evidence modes).
Each probe requires reach outside production protection and clean same-fixture reuse;
callback exceptions exercising production failure handling are separate, not fault kills.

Scoped wrappers preserve exact resolved methods **and raw binding presence**. A separate
ordinary cleanup oracle detects an omitted inherited SetText shadow. AtPaint trials cover
success, setup, partial setup after setter installation, body and delegated failure, with
clean reuse of the same namespace/environment/UI and inherited Render/SetText. Snapshots
also cover Storage Check/Token/Active/Read, Now, queues, scroll, table.sort and all widget
metatable methods; no private observers, upvalue access or source rewriting.
Ready observations use existing public `viewport_scroll.observe/uiProof/assertReadyStats`:
Render=paints; Active/Read/heavy/build/identity=0; Copy≤3×paints; Clock=paints;
Estimate≤12×paints; Check≤2×widget+256×paints. Physical/data assertions stay outside
the measured windows. These are synthetic wrapped public boundaries, not private setter
counts, client/native evidence or an expanded L/N observer exception.

Catalog dependencies are exactly validation.host and support.scroll_performance; common
support retains its actual Runtime/Scroll/Widgets edges. S03 joins display_ownership
triggers and suites, not saved_data/collection_continuity. Runner regressions update exact
discovery/manifests/current consumers and viewport fanout. Direct/common support edits
require extended startup; broader production ancestry keeps all three existing extended
hosts. Collection support/Commands/viewport_surface/other-host edits remain isolated.
Full/integration discovery excludes extended execution; affected plans retain mandatory
extended approval. These are selection regressions, not execution of those batches.
Latest qualification and next action live in TASKS; full/approved-affected qualification is complete.

<a id="s04-scroll-performance-ownership"></a>
### S04 scroll-performance ownership

Implemented in `tests/integration/test_scroll_ownership.lua` /
`integration.scroll_ownership`; **independent source/coverage review PASS** (source-only,
ses_d6711d1c2ffedUxa93bgJT7RYg). PRIMARY authorized exactly the four reviewed registrations
and proven-unused owner-local setup/helper/bindings. **Actual-deletion source review PASS
(reported by primary in the S05 dispatch);
combined full/approved-affected gates PASS.** Removed pre-removal55–220 (166 body lines), baseline781–946;
the unused atPaint/comment block32–54 (23 lines); Scroll import5; and unused portions of
setup/bindings10–31 (C/S/pending/fixture/write/fallen/indicators/frozenCalls,
Widgets/widgets, packs/scrollBindings/observe). V and unchanged/withHook remain with
Runtime/NS/harness/BindRefresh, all used by S05. Net210 lines removed; owner now74 lines.
Exactly one case remains at11 (pre-removal221, baseline947): its complete case-through-footer
suffix is byte-identical to0ab9e430 by implementer in-memory raw comparison.
Shared supports, replacements, production and old-owner catalog were unchanged by S04.
Later whole-owner retirement has separate authorization; see the combined map above.
Coordinates below identify the removed complete
registrations using their pre-removal starts.

| Baseline start at0ab9e430 / pre-removal start | Replacement methods / retained normal oracle |
| --- | --- |
| 781 /55 — newer owner reentry | `testFourBoundariesByFiveSuccessors`: all20 `{Check,Token,Clock,Widget}` × `{refresh,paint,queue,hide,source}` members, injected once after the genuine delegate inside real Render. Exact successor buildJob/rows/completed/presentation identities survive old cleanup. Direct offset9 and queued17 survive; direct/queue are not retained; hide remains hidden/demoted; both replacement builds genuinely settle. Source replacement uses Storage.New and real Refresh. |
| 832 /106 — throwing public wrapper | `testBothPreEntryWrapperThrowModes`: without/with reentrant Refresh, exact intentional wrapper error remains visible. Old owner alone retains/demotes; newer job/rows/completed/presentation survive and settle. Next unowned real Render performs positive Active work, denying leaked ready permission. |
| 865 /139 — permission refusal | `testAllEightRefusalModesExactActiveAndDemotion`: all `{stop,retain,drop,hide,pending,combat,timer,selection}`. Stop/timer/selection require exactly12 Active; all others exactly0, with demotion (combat after Refresh). Timer uses30; selection is the actual Name-cell LeftButton callback. |
| 904 /178 — nil icon label and pending freeze | `testObservedIconOnlyNilAndFrozenPendingWholeCell`: genuine observed tool item123/link/icon metadata via Apply at201, native-compatible Tool.GetText()==nil, ready3→0, current dot/cyan continuity through Refresh and every still-pending real driver step. Frozen-call assertions forbid dot Hide/IsShown/ClearAllPoints/SetPoint/SetText/false SetShown, estimate Hide/ClearAllPoints/SetPoint/SetSize/false SetShown and label SetText; label remains stable at time300. Positive still-pending-step control, final pending indicators, unchanged saved/fresh/old rows. |

Seventeen normal LuaUnit methods include twelve behavioral intended-marker
RED/restored GREEN probes: successor job/rows/completed/presentation clobber after genuine
Render, wrong actual queue12/direct8, erroneously reshown hidden frame, both unowned
Render routes through a genuine permitted ScrollTo, and prohibited pending dot geometry/
estimate geometry/label setter work after genuine Refresh. They use the same ordinary
workers and require reached action/paint or wrapper/refresh boundaries outside production
pcalls. No stats edits or synthetic expected values. Markers are `S04 successor job`,
`S04 successor rows`, `S04 successor completed`, `S04 successor presentation`,
`S04 successor queue17`, `S04 successor direct9`, `S04 successor stays hidden`,
`S04 unowned Render Active` (both throw modes), `no dot demotion/reset/query`,
`no estimate demotion/reset`, and `no approximate label reset`.
The production-failure wrapper throws are separate from these assertion-sensitivity kills.

Every probe restores exact raw bindings and reuses the same namespace/environment/UI
for restored GREEN. Dedicated inherited Render/SetText cleanup trials cover success, setup,
partial setup, body and delegated failure, plus an ordinary `S04 raw cleanup SetText`
assertion detecting omitted inherited-method cleanup. Snapshots also cover Refresh/Render/
ScrollTo/QueueScroll, Storage Check/Token/Active/Read, Now, table.sort and widget metatable
methods. Test-owned selection/source inputs restore without rolling back obsolete rows.

The only import is the existing small composition support (`NewPlain`/`AtPaint`), which
remains unchanged. Counters are public `viewport_scroll.observe` wrappers; refusal exact
counts and unowned positive work are not private operation-cost or native/client evidence.
No L/N observer exception, debug/upvalue observation or source rewriting is used.
All domains remain normal; no threshold, boundary, clock or Cartesian member moves to extended.
Catalog edges are exactly validation.host + support.scroll_performance, with S04 in both
display_ownership triggers/suites, not saved_data or collection_continuity. Runner regressions
update exact inventories/current consumers/viewport fanout, direct/common support selections,
broader Dashboard/Collectors ancestry, Commands/collector/surface/unrelated-owner isolation,
and full-without-extended versus affected mandatory-extended selection. These are mocked
selection regressions, not execution of those batches. Current focused results/next action
live in TASKS; combined full/approved-affected qualification is complete.

<a id="s05-scroll-performance-handoff"></a>
### S05 scroll-performance handoff

Implemented in `tests/integration/test_scroll_handoff.lua` /
`integration.scroll_handoff`; independent S05 and complete-family/source-consumer review
PASS (source-only, ses_d65581b4cffepj9QxhbvtX47SA).
The sole original registration, previously at `tests/scroll_performance.lua`11,
baseline0ab9e430 lines947–995, is removed with the remaining owner/setup/footer under separate
user authorization; see the [combined retirement map](#s01s05-scroll-performance-retirement).
Actual whole-owner deletion review PASS (source-only); shared supports are retained.

| Complete original membership | Replacement / retained normal oracle |
| --- | --- |
| 947 — optimized paint then actual collector whole-cell handoff | `testRealCollectorWholeCellHandoffAndEveryOrdinaryFrame`: directly composes Collection.New with Widgets.Legacy, real setup/renew, actual Runtime.BindRefresh and the genuine46-row collector/Commands session. Ready3→0 has exactly0 Active. Public Storage.Active calls are attributed separately inside every real StartBuild invocation versus outside preparation (collector work); every handoff audit≤12 and at least one positive, with positive collector-own work. quantity150 is scanned at210, handed off at220: actual PRIVATE-GUID/profession2913 visible binding has current dot/cyan and `~160/1000`. At300, every ordinary frame before the separate genuine build-driver step preserves the physical widget/row, full concentration-cell presentation and current indicator. Frozen-call guards prohibit dot/estimate resets and label setters. More than one pending frame is exercised. Genuine publication completes/not retained, rediscovery finds the currently assigned scoped widget, and dot/cyan/`~240/1000` are required. The entire saved graph is unchanged from handoff through publication. |

Six LuaUnit methods remain normal. Four behavioral ordinary-worker GREEN/intended-marker
RED/restored GREEN probes require reached real renewal/StartBuild and fault boundaries:
genuine StartBuild misrouted through hidden-frame refusal (missing audit), stale old label
with cyan over the new observation, missing cyan, and stale final physical label after
genuine publication. Markers: `S05 positive handoff audit`, `S05 new observation label`,
`S05 current cyan`, `S05 final publication label`. Physical perturbations and public
delegates are used, not edited statistics, source rewriting, private observers or upvalues.
The intentional delegate errors used for cleanup are separate from behavioral kills.

Every fault restores exact raw binding presence and reuses the same namespace/environment/
collector/UI for restored GREEN, including ordinary renewal/publication to reset state.
Dedicated inherited StartBuild trials cover success, setup, partial setup, body and delegated
failure, with real table.sort/widget-metatable delegate wrappers; renewal also exercises a
genuine StartLoads delegate-then-throw. Cleanup checks cover UI methods, Storage APIs,
collector Scan/StartLoads/Now, table.sort, widget metatable and physical cell method bindings.
An omitted inherited StartBuild cleanup is detected at `S05 raw cleanup StartBuild`.
The local renewal envelope repairs raw absence after the existing helper's resolved-method
restoration without modifying that shared helper.

The host imports exactly collection_continuity, viewport_widgets and viewport_runtime;
catalog dependencies are those supports plus validation.host. It joins both triggers and
suites of display_ownership and collection_continuity, not saved_data. Runner tests update
exact normal/parse/manifest and current support-consumer expectations; they cover direct host
selection, common-scroll isolation, actual collection/profession/runtime/widget fanout,
Dashboard/Collectors/Commands ancestry, unrelated owners and viewport account/surface/native
isolation. Direct/collector support changes require only extended startup; shared production
ancestry retains all three mandatory extended hosts. Full/integration discovery includes the
new host without the retired original or extended execution. These are mocked graph-selection
regressions, not executed batches. Public-boundary counts and synthetic physical widgets
are not native/client latency or exact private-work evidence. Current focused results and
next action live in TASKS; actual-deletion review and combined gates remain outstanding.

<a id="l01l04-legacy-scroll-replacement"></a>
### L01–L04 legacy scroll replacement

Complete and qualified coordinated batch. Four separately reviewed
normal integration hosts cover budgets/scheduling (L01), complete surfaces/hover/binding
(L02), strict admission/audits/refusal (L03), and newer-owner/lifecycle/tuple/mileage (L04).
All sixteen original registration templates and their thirty-five expanded groups remain
normal; no size, repetition, exact threshold or distinct safety predicate moves to extended.
All four replacements passed independent source/coverage/exception review. Whole-owner
retirement readiness is reviewed; primary authorized the bounded owner/catalog/selection
retirement. Actual-deletion source review PASS; the whole 1,244-line owner is absent.
Combined normal qualification PASS: 141/141 in 2,395.282s (39m55s), stable inputs;
all 185 methods and 80 behavioral intended assertion probes pass, with inspector negatives
separately identified. L hosts total 541.444s; no controlled speedup is claimed.
Freshly approved/notified affected qualification PASS: 101/101 in 827.906s (13m48s),
stable inputs, including only mapped extended startup (233/233 methods in271.346s).
All 185 L methods and 80 behavioral probes pass in both gates. The approval is consumed.
Reviewer execution tools were denied: source reviews are independent, while focused
runtime is implementer-attributed and both final gates are primary-attributed.

| Slice | Replacement / current state |
| --- | --- |
| L01 | `tests/integration/test_legacy_scroll_budgets.lua`: 27/27 methods and 12 intended assertion probes PASS in both gates; foundation and all six template families independently reviewed. |
| L02 | `tests/integration/test_legacy_scroll_surfaces.lua`: 28/28 methods and 10 probes PASS in both gates, including all270 surface/hover combinations,24 admitted windows, pixel-blind binding and shared-render sensitivity. |
| L03 | `tests/integration/test_legacy_scroll_admission.lua`: 38/38 methods and34 probes PASS in both gates, including both clock outcomes, wrapper/nested refusal, all11 final drifts and three entry mismatches. |
| L04 | `tests/integration/test_legacy_scroll_ownership.lua`: 92/92 methods and24 behavioral probes PASS in both gates; two inspector negatives separate. All60 successor interactions,12 cancellations,six guards,tuple rules,100extra effects and120-move workloads remain normal. |

Reviewed original-to-replacement membership (`tests/legacy_ready_scroll.lua` starts):

| Slice | Original registration starts | Expanded groups |
| --- | --- | --- |
| L01 | 413, 430, 443, 469, 514, 562 | 15 |
| L02 | 636, 703, 755 | 6 |
| L03 | 816, 863, 902 | 6 |
| L04 | 989, 1082, 1117, 1165 | 8 |
| Total | 16 templates, including all loops and later refinements | 35 |

All four hosts remain normal; original exact budget/private-proof thresholds are retained
under the bounded observer below. The retired-path mapping must select every replacement
`integration.legacy_scroll_{budgets,surfaces,admission,ownership}` and required risks, not
the old command. Preserve the detached legacy viewport support and its live consumers.

The user approved a narrowly bounded exception because public observers alone cannot prove
the original internal metrics. Scope is only `tests/fixtures/legacy_scroll_observer.lua`,
consumed by `tests/integration/test_legacy_scroll_{budgets,surfaces,admission,ownership}.lua`:

- Resolve only six named **direct** upvalues of captured original Render:
  `productionRender`, `sameOptions`, `flatEqual`, `readyScroll`, `setterLedger`, `writeEpoch`.
  At most 100 slots with a terminating missing slot; unique names, expected types,
  original Render identity and index/name revalidation. No recursion, alternate lookup
  path, private binding replacement, `debug.setupvalue`, source extraction or production edit.
  Missing/ambiguous witnesses block migration, not authorize broader discovery.
- Temporary, non-nested current-thread call hooks (`"c"`, count 0; process only call events)
  preserve the original work metric and L03 audit ordering without wrapping Render.
  Work identities are original Render, current clock, original public Storage/Core/ViewModel
  counters, sort/CreateFrame, and the original fixture-widget/UIParent function registry.
  Preserve identity deduplication/category semantics; reject cross-category ambiguity.
  Read only function identity, plus argument 1 of matched Core.Copy calls for the original
  `argument ~= ui.options` heavy-copy classification. No other stack/local inspection.
  Audit mode filters clock/Token/Check/sameOptions/flatEqual: exactly 24 Token entries,
  no filtered scan after clock before all 24, and combined final certifications at least 3.
- Prepare cleanup before installing a hook; reject and preserve any pre-existing hook.
  Restore the complete hook/mask/count tuple on every exit; unexpected replacement fails
  after cleanup. No yields, coroutine traversal, construction-time/whole-host profiling
  or unrestricted event logs. Assertions/serialization stay outside original measured windows.
- Ledger reads are purpose-specific: nil/opaque identity; current ledger epoch versus
  current writeEpoch; `valid`, absent `seen`, `entries <= 4096`, `widgets <= 2048`;
  bounded settings entries with function `fn` and arity `n <= 4`, and tuple-specific
  method/argument slots 1–4 only. Use raw access and bounded `next`; reject malformed
  containers and fail at a 2049th widget or 4097th entry, never truncate into success.
  No widget/closure traversal, arbitrary ledger reads or ledger mutations.
- The sole private fault is
  `captured Render -> readyScroll -> evidence[ui.rows[4]] -> generation = 999`,
  at the original first delegated Token boundary after painting. Validate the expected
  destination/shape and differing value, register cleanup before writing, and restore
  the exact captured entry's raw field on every exit, even after scope retirement.
  No replacement of scope/map/row, token modification or additional private mutation.

Observer acceptance includes inert import/fresh fixtures, exact raw-slot and hook restoration,
empty-window neutrality, observed/unobserved same-sequence surface/binding/ownership parity,
known counter classification/deduplication/Copy-versus-heavy calls, synthetic malformed
witness/ledger refusals, and evidence cleanup on success/assertion/callback error.
Fault probes must fail the intended ordinary assertion, restore, then pass; synthetic
inspector sensitivity is not production mutation evidence. Hooks prove entry metrics,
not elapsed-time neutrality, heap allocation, a cache-crash fix or absence of runtime defects.

Whole-owner retirement passed all four mappings, independent coverage review, explicit
scoped deletion authorization, actual-deletion review and both qualification gates. Preserve
`tests/fixtures/legacy_viewport.lua` and its setter/fixture-contract consumers; they are
already detached from this owner. Real extended execution still requires fresh approval.

<a id="n08n09n10-native-replacements"></a>
### N08/N09/N10 native replacements

All three replacements remain normal integration and pass independent source/coverage
and actual-deletion source review (not reviewer execution). Exactly19 original templates
and exclusive `deferredRepair`, `dashboardSurface`, `transitions`, `atLastR5` helpers are
removed:961 lines, plus the newly unused Core alias. Shared helpers and N11's later
actual-collector R3 string-host cases remain. There are46 remaining native templates:
38 main-run and8 actual-string sites. Focused remaining-owner validation passed51 groups,
1,631,696 synthetic assertions in191.311s. Normal full123/123 PASS includes all three new
hosts20/29/18 with19 probes and remaining native51 groups. Freshly approved affected107/107
also passes, including all three extended hosts. All five replacements total44 probes in
each gate; both inputs stable. No native crash fix or controlled speedup is claimed.
The following map uses pre-removal registration starts, not current source positions.

| Slice / original start and behavior | Normal replacement domain |
| --- | --- |
| N08 1398 LAST compatible publication | Real final range-write→IsShown→one final Check; callback3 then9, never recursive drain. |
| N08 1431 resumed Hide | canvas/viewport/slot/alternative×return/throw (eight domains). New rows/completed/context/selection/raw and visible status/presentation reference survive; no false readiness, zero rebuilds, all16 originals contained/reused, actual hover/selection work after next queued9. |
| N08 1545 incompatible publication | serial/fresh/GUID/new publication: queued9 never inherits; newer publication references survive. |
| N08 1621 combat deferral | Two refused callbacks preserve exact source/selection/status/queue; later9 needs one fallback ancestor and reuses all16 rows/ancestor. |
| N08 1661 repair LAST input | Actual third final Check after range/IsShown; callback9 then12, visible ownership restored. |
| N08 1709 CURRENTrepair | Both return/throw after successor publication: pending successor references/status survive, remains unavailable until next bounded12 repair. |
| N08 1768 recovery fault | Explicitly unavailable, source/context/selection/status retained, every original effectively hidden; restored public method permits recovery9. |
| N08 1795 explicit Hide | Older resumed effect cannot reopen newer Dashboard Hide or advertise readiness. |
| N09 1903 complete transitions | Seven authored grow/shrink/empty/single/twelve/thirteen/sort transitions×return/throw, constrained1000×560 screen; independent geometry/control boundaries as well as complete dashboard/hidden geometry and row surfaces against matching legacy histories. |
| N09 1954 visible certificate | Exact database/rows/completed/widget/row references and GUID/ID/generation for every visible binding; no offscreen lender. |
| N09 1974 unsafe certificate | Archive/N/A/unknown/clock99/detached provenance cases; explicit fixture witnesses outside protected callbacks and no unsafe estimate (or archived dot). |
| N09 2033 audit limit | Exactly24 selected Active audits, zero builds, unchanged saved/session/row graphs. |
| N09 2067 self-only Layout | Exactly one wrapper call with genuine receiver; adapter publishes the exact fallback target captured through public CreateFrame (no extra private lookup), with matching-history full dashboard/row surfaces. |
| N09 2088 Layout reentry | pre-entry/after-entry/screen-query×return/throw: successor references/status/queued12 survive, no false certificate, next callback repairs geometry/sort arrow. All12 certificate entries bind exact current widget/successor row/widget.row/GUID/ID/generation with no offscreen lenders in every variant. |
| N10 2201 native old offset | Direct/drag/wheel submit0 at LAST; callback3 then0, later idle0, unchanged saved/session/rows. |
| N10 2224 repair old offset | Drag0 at repair LAST: callback9 then0, no recursive drain. |
| N10 2239 before operation entry | Both dequeued-source and pretransaction-visibility reached witnesses outside protected calls; no entered operation yet, callback3 then0. |
| N10 2276 true idle | Idle and queued-cancellation×100 repetitions: zero widget/native-control, Check/Token/Active/Read/Copy/clock/estimate/progress/palette/render/build/create/sort work; request clears and later callback stays0. |
| N10 2309 incompatible old input | Both native/repair×serial/fresh/GUID/new publication: FIRST callback rejects entered destination and retains exact submitted request after real operation retirement, with one observed public dispatch. Target0 (or new-publication6) waits for the explicit NEXT callback; final successor-only6 and unavailable/retained source predicates remain. |

Owners are `integration.native_publication` (19 behavior methods plus fault method),
`integration.native_repair` (28 plus fault method) and `integration.native_input`
(16 plus fault method and three-error scope restoration method). Fault probes total19:
six publication, seven repair and six input. They use real delegated work and intended
ordinary assertion RED/restored GREEN, not loader/setup errors or invented certificates.
They cover lost requests, false readiness, physical containment, successor selection/status,
explicit Hide, binding/certificate/layout/audit faults, dropped old offsets, recursive drain,
idle work and incompatible publication inheritance.

Whole original N09/N10 assertion-set audits retain unsafe certificate exclusions,
exact24 selected audits/zero builds and saved/session/row ownership, all Layout outcomes
and complete surfaces, LAST native/repair old-offset sequencing, actual pre-entry
witnesses, both100-repetition zero-work idle cases and all eight incompatible domains.
Additional review corrections close shared-oracle and first-callback blind spots:

- Authored geometry examples use the existing preferred1184/1138 frame/content widths,
  28px rows, one-row empty reservation/twelve-row page,194px chrome and30px screen reserve.
  Cases0/1/6/12/13/48 explicitly expect viewport28/168/336, frame222/362/530, correct
  visible bindings, range, slider max0/1/36, thumb28/168/336/84 or12/13 of336, and sort arrow.
  Width-constrained scale uses970 available pixels; both dimensions retain the screen
  reserve. A shared native+legacy SetScale fault survives full parity and fails the
  independent predicate.
- A wrong successor roster still has12 entries and12 widgets; the ordinary per-entry
  identity assertion rejects its public-facade reorder after genuine repair, without
  modifying a private certificate.
- First offset0 is deliberately not the only N10 evidence. Native early dispatch
  consumes the exact queued request; repair early dispatch can reject with request
  and offset unchanged, so the independent public callback count detects it. Both
  genuine early-dispatch probes fail the new ordinary assertions, not final-offset
  assertions. Read-only request/operation witnesses are captured at actual LAST and
  checked outside protected callbacks; no invented private flags are used.

`support.viewport_repair` composes only explicit Runtime/Scroll/Native/Widgets/Surface
supports. Import is inert; seed packs are lazy per binding, while every New has fresh
runtime namespace, storage, collector, state, controls and widgets. Capture the physical
roster at widget installation and identify16 nativeSlot rows, without private pool lookup.
Installation observers and temporary facade/widget hooks restore on all exits. Deferred
requires genuine resumed Hide/new publication/capability failure and exact pending9.
Only read-only lastPaint/request/operation witnesses use the bounded debug lookup exception;
no private state/binding mutation, source extraction or old host evaluation is introduced.

Dashboard/row comparisons include hidden geometry using the existing leaf-wise surface
comparator, so failures remain bounded without dropping fields. Ordering and transitions
use authored counts/targets; legacy surfaces are supplementary presentation oracles.
Public work windows include nativeControl.calls. All original fixed limits remain normal.

Catalog support dependencies reflect all five genuine composed imports; each owner also
declares host/Core/cooking support imports. All three are display_ownership triggers and
suites, with real direct-host/support/source fanout and mandatory extended-selection
regressions. N08's prior publication20/20 in53.705s (six probes) and runner131/131 in10.718s
predate the N09/N10 corrections; no catalog or shared support changed in this correction.
Primary's combined normal smoke was INTERRUPTED at120s/SIGTERM143 before a terminal
summary, not PASS or SIGSEGV; it was not automatically retried. Corrected-host validation
is separate, using individual maintained host commands with300-second timeouts.
Corrected repair29/29 in89.201s (seven probes) and input18/18 in53.777s (six probes) pass;
repository lint/style, changed-host syntax and current structure/whitespace checks pass.
Earlier self-only surface fixture/history failures were explicitly
repaired and rerun, not relabelled as passes. Final full123/123 and freshly approved
affected107/107 pass; the latter includes all three mapped extended hosts. No retry is approved.
That earlier N08–N10 slice retained N01–N07/N11, including the later actual-collector
R3 registrations (historical2398/2406/2416) and their string-host dependencies. Their
later replacements and completed whole-owner qualification are mapped in the
[native retirement](#native-viewport-owner-retirement).

### Cache, rendering and profession chunks

All sources are `tests/<owner>.lua`; ranges have the same registration-start meaning.
Cache/render/setter work is P1 because those four hosts consumed328.33s in the latest full.
Their registration templates are not units merely because they use injected widgets.
Completed G01/G02 exports are dependencies as actually consumed; individual
semantic chunks need only their used fixture exports, not completion of both global families.
For profiled hosts the cost of each proposed chunk is UNKNOWN; host timings are not per-case
estimates. All late actual-producer runners after the first embedded runner are included.

| Chunk | Owner; registration-start range; templates | Bounded protection / proposed target |
| --- | --- | --- |
| C01/P1 | `display_cache`;67–249;6 | Zero-clock completion, hot expansion/preparation, due timer, strict parity, detached outputs/session changes, profession/locale invalidation. N + E\*48/96/time/filter/sort matrix. Retain the completed public observer contract. |
| C02/P1 | `display_cache`;265–385;7 | Older callback refusal, incremental selection bounds, cross-profession identity, accounting/final reentry, returned-row ownership, pin release and archive/delete/relearn/rebind. N + E\* full callback/lifecycle matrix. |
| C03/P1 | `display_cache`;405–533;10 | Complete-view LRU/oversize bypass, churn, malformed projection/handle/Row identity, freshness, opaque tokens, metadata accounting and raw/catalogue corruption. N exact limits/refusal + E\* repeated large churn. |
| C04/P1 | `display_cache`;576–761;11 | Full known/positive/unknown/N/A/stale surfaces and hovers, seven Tool categories, timer/locale qualification, strict confirmation, movement purity and display iterator lifetime. N + E\* state/category/clock matrix. |
| C05/P1 | `display_cache`;778–1021;9 | F1 callback aliases/clone reentry before Row, F2 usable budget, F3 final accounting, F4 build-clock newer owner; actual Commands/event/collector/retry/timeout/unknown producers. N + E\* alias/order/outcome cross-products. Preserve41 diagnostic pairs and actual failures; not a native crash fix. |
| D01/P1 | `render_diff`;60–220;8 | Warmed ceilings, whitelist/exclusions, exact function/scalar/arity/alias/return rules, unsupported tuples and bounded flat ledger. U pure tuple policy if supported; N actual elision + E\* mileage. |
| D02/P1 | `render_diff`;239–345;5 | Cold/direct/timer/selection/wrapped paths cannot elide; full surfaces/tooltips, N/A/class/gear restoration and source/options/token/lifecycle revocation. N + E\* full drift/surface matrix. |
| D03/P1 | `render_diff`;359–509;6 | Native faults, resumed writes/opaque wrappers, F1 stale forwarded dispatch, physical epoch restoration and unchanged-token record/catalogue audits. N + E\* boundary/action/throw matrix. |
| D04/P1 | `render_diff`;529–616;4 | Nil FontString success, frozen pending/coalescing/drag/no-op budgets, actual collector handoff and F2 direct DropCompleted continuation. N + E\* repeat/queue/throw workload. |
| D05/P1 | `render_diff`;664–759;6 | F2 Retain/Render-error/StopBuild continuation, opaque lifecycle wrappers, exact self/args/return arity/error identity and newer pending owner. N + E\* method/throw matrix. Both664/665 registrations count. |
| T01/P1 | `render_transactions`;75–100;3 | Cold/five-move/overlap/warm/jump/burst/drag/no-op operation bounds. N + E\*48/96/full workload. |
| T02/P1 | `render_transactions`;128–206;4 | Genuine native/legacy surfaces, positive Tool clearing, exact physical tuples/retention and failed/changed setter retry. U pure tuple policy only; N physical integration + E\* recycling/mileage. |
| T03/P1 | `render_transactions`;228–314;5 | Full paths exclude fast permit, entry/final source validation, LAST input, aliases/retries and no expensive ready-effect proofs without final drift refusal. N + E\* full-path/source matrix. |
| T04/P1 | `render_transactions`;335–400;5 | Old return/throw permit retirement, physical restoration, capability fallback/strict confirmation, no action scope, decorations and unchanged-token corruption. N + E\* fault/source variants. |
| T05/P1 | `render_transactions`;439–474;2 | Actual frozen/requested/renewed collector handoff; failed/unknown/closed honesty. N + E\* frame/scan/build order and observation outcomes. |
| A01/P1 | `setter_allocation`;215–259;2 | Constructor/literal budgets, immutable exact-hit identity, fresh mutable maps. N + E\* legacy/fallback×48/96×1/10moves. Keep the independent literal call/return-hook check120–153; do not create a new baseline source snapshot. |
| A02/P1 | `setter_allocation`;307–430;3 | Whitelist/scalar arities, aliases/return admission, pure domain parity, fresh maps and immutable same/cross-paint tuples. U supported matching policy; N actual Render-local use + E\* full method/domain matrix. |
| A03/P1 | `setter_allocation`;499–571;2 | Invalid tails/arity/nonfunctions/throws, rebuild recovery, flat mileage and unchanged observations/surfaces/hover. N + E\* invalid-type matrix/repeated moves. |
| A04/P1 | `setter_allocation`;590–752;3 | Hit/native-call reentry, source/options/epoch/final revocation, excluded native/direct/nonready/wrapped/timer/publication paths. N + E\* path/hit/throw controls. |
| P01/P2 | `profession_expansion`;295–587;4 | Exact immutable capabilities, roster/context guards, both-schema collection, N/A skips/history/presentation and typed sort. U registry policy; N collection/storage/view + E\* spec/schema/guard matrix. |
| P02/P2 | `profession_expansion`;645–762;3 | Read-only gathering evidence/privacy/completeness, malformed/staged/cancel safety, mixed46/100/200 grouping/filtering. N + E\* graph/account growth. |
| P03/P2 | `profession_expansion`;807–969;3 | Secondary roles/slot predicates, absent specialization APIs, excluded slots, source/async races and independent tree timestamps. U payload policy; N races/history + E\* schema/spec/metadata matrix. |
| P04/P2 | `profession_expansion`;1268–1393;2 | Actual reused N/A widgets, native versus Shift history, mixed scrolling/filter/current grouping, read-only UI. N + E\* full role/column/mixed UI sequence. |
| P05/P2 | `profession_expansion`;1452–1766;4 | Optional API/list failures, context/reentry/disposal, deferred bounded knowledgecapture Commands, full graph/format clipping honesty. N + E\* context/spec/path matrix. |
| P06/P2 | `profession_completion`;473–516;5 | Secondary Moxie N/A, nine gathering colors, Deftness/category/enchant applicability, exact immutable capabilities/recognized keys. U independent registry/palette/payload expectations. |
| P07/P2 | `profession_completion`;571–677;3 | Both-schema secondary API skips/N/A, archived history/context failures, real Moxie clearing/Shift history. N + E\* schema/profession/read/history matrix. |
| P08/P2 | `profession_completion`;747–893;4 | Palette fallback, swapped-order/identical-name bars, raw-versus-neutral Deftness/old red border, optional failure and changed instances. U palette only; N attribution/widgets + E\* spec/order/failure matrix. |
| P09/P2 | `profession_completion`;987–1263;3 | Enchant absence/freshness/archive, mixed46 UI, schema2 reopen/reuse/independent history. N + E\* profession/schema/enchant/balance matrix. Cooking enabled/Fishing pending remain current expectations. |
| P10/P2 | `gathering_activation`;45–508;3 | Active catalogue/identity/Tool policy and normalized36-path/nine-tree projection/payloads. U catalogue/category predicates; N graph reconciliation + E\* all three graphs. Not raw-report/all-rank evidence. |
| P11/P2 | `gathering_activation`;535–584;2 | Both-schema scan/reopen/view equivalence; graph/rank/currency and auxiliary-token rejection. N + E\* full mutation/spec matrix. |
| P12/P2 | `gathering_activation`;810–1056;5 | Independent failed-read history, zero/600/601/max semantics, Unspent versus auxiliary currency, five-profession Skill/slot guards and Tool source/instance attribution. N + E\* schema/spec/failure matrix. |
| P13/P2 | `gathering_activation`;1388–1498;2 | Actual gathering→secondary widget reuse/native hover and mixed46 active-field read-only sort/filter workload. N + E\* full Tool-letter/secondary/account sequence. |

Reconciliation: **144 templates = cache43 + diff29 + transactions19 + setter10 + expansion16
+ completion15 + gathering12**. Together with viewport/continuity this is **278 remaining
standalone-host templates**, excluding dashboard's delegated registry and the intentionally
retained development-addon registries below. Commented historical profession expectations are
not registrations or oracles; migrate the current active predicates and later refinements.

### Development-addon registries — intentionally retained

These are **retained normal coverage**, not production-selftest-removal backlog. P3 identifies
optional host organization/isolation slices only; do not remove or relocate the shared
Diagnostics/GuideProbe functionality/selftests under G03. Any future U/N/E decomposition
needs its own scope preserving the explicitly invoked in-client shared runner. Exhaustive
every-yield/page/quota domains remain current normal coverage until reviewed replacements
and mapped extended obligations exist.

`tests/run.lua:1–15` loads Diagnostics and checks shared totals; `tests/guide_probe.lua:1–75`
also owns load-time forbidden-call traps, conditional slash registration, restoration and
shared-runner completion/failure. Keep those wrapper checks as well as all templates below.
GuideProbe's actual EOF is4766: A1/R2/B1/C1/C1-R1 after2079 are not omitted.

| Group / optional P3 slice | Registration source; starts; templates | Retained protection and dependency |
| --- | --- | --- |
| X01 | `CraftArmy_Diagnostics/SelfTests.lua`;135–214;8 | Zero/nil, optional API/history/reload/character isolation, field/byte/string bounds, escaping/type filtering/export whitelist. Shared sample/ownContext/pathFixture helpers18–134. |
| X02 | `CraftArmy_Diagnostics/SelfTests.lua`;225–344;6 | Empty/unloaded gear, rarity/rank, stats/enchant attribution, unsafe context, committed/staged Knowledge and nullable cap. Depends on X01 helpers, not its completion. |
| X03 | `CraftArmy_Diagnostics/SelfTests.lua`;387–453;4 | Inventory/Warband flags, Auctionator presence/no calls, currency not promoted, no live fallback/saved/addon writes/actions. |
| X04 | `CraftArmy_Diagnostics/SelfTests.lua`;486–682;5 | R1 late invested paths/round robin, reserved exhaustion coverage, failed/cyclic graphs and list/path/tab limits. Retain `/cad selftest` and host use of the same runner. |
| J01 | `CraftArmy_GuideProbe/SelfTests.lua`;454–929;23 | Base capture/schema/quality/presence/inventory/orders/privacy, guards/unsafe/count/malformed tables, limits and copied five-success history. |
| J02 | `CraftArmy_GuideProbe/SelfTests.lua`;948–1369;25 | Read-bracket/token/busy/invalidation/clock/secret safety, encoding quotas, pure invalid requests, one-API units, every-yield cancellation/drift and optional/enum guards. Base fixtures22–452 and shared guard tables. |
| J03 | `CraftArmy_GuideProbe/SelfTests.lua`;1409–2052;39 | Strict parser/manual controller, Warband/events/export/read-only/retirement/UI/reentry, shared async selftest, registration/timing/envelope/config/final observer/edit guards. Preserve all loop domains; optional host work can split parser versus controller, never drop late refinements. |
| J04 | `CraftArmy_GuideProbe/SelfTests.lua`;2077–2297;5 | A1 final notified/context/secret/clock/replacement closing envelope; no provider callback after final secret/local commit. Includes closing getter2126–2160. |
| J05 | `CraftArmy_GuideProbe/SelfTests.lua`;2322–2375;3 | R2 retained/initial failed preflight exports the new incomplete request, never relabels/cancels replacement owner. |
| J06 | `CraftArmy_GuideProbe/SelfTests.lua`;2490–2799;8 | B1 complete model/quantum/single resume, frame/API/local quotas,512-frame and reserved500/501 boundaries, intra-batch/secret/progress ownership. Helpers2399–2481. |
| J07 | `CraftArmy_GuideProbe/SelfTests.lua`;2858–3402;13 | B1 provenance/copied diagnostics/failure/retirement/status/progress, exact field/byte/depth envelopes and B1-R1 pre-read context-secret timing. Helpers2868–2930 also serve catalogue. |
| J08 | `CraftArmy_GuideProbe/SelfTests.lua`;3570–3890;12 | C1 all eight fixed pages/independent29-ID oracle, invalid pages, observation distinctions, optional/info/API/structure/context guards and truthful page quantum. Catalogue fixtures3463–3568 reuse base unsafe tables. |
| J09 | `CraftArmy_GuideProbe/SelfTests.lua`;3938–4086;6 | C1 read-bracket/every-yield drift, prior-kind/five-success copied history, final projection/encoding/publication and shared quota edges. Drift helper3905–3925. |
| J10 | `CraftArmy_GuideProbe/SelfTests.lua`;4173–4290;6 | C1 integer endpoints/nonboolean membership, all-excluded/unknown terminal pages, atomic last-row failure, inherited A1 final and B1 pre-read safety. |
| J11 | `CraftArmy_GuideProbe/SelfTests.lua`;4354–4545;6 | C1 strict slash/manual page/window/events/retirement/UI replacement/final progress, no read/replacement on rejected command. Depends on base controller and catalogue helpers. |
| J12 | `CraftArmy_GuideProbe/SelfTests.lua`;4587–4766;2 | C1-R1 slow combat/detach/preflight boundaries and newer-work replacement, both timers/catalogue/inventory/selftest domains. Keep shared runner4732–4766, fixtureViolation, copied failures and incremental completion. |

Retained development reconciliation: **171 templates = Diagnostics23 + GuideProbe148**.
GuideProbe148 = base87 + A1 5 + R2 3 + B1/B1-R1 21 + C1 30 + C1-R1 2.
The13 legacy owners are therefore eleven migration owners (dashboard + ten other
hosts) and two deliberately retained development launchers; there is no unclassified legacy
owner. Shared helper bodies outside registration ranges remain dependencies, not unowned
tests or automatic deletion candidates.

### Recommended sequence and completion boundary

After the scoped native-owner retirement, the roadmap contains **79 remaining legacy migration groups** (32 embedded + viewport/continuity15 +
cache/render/profession32), plus B27/B29/B32/B33/B34/B35/B36/L01–L04/S01–S05/N01–N11's implemented replacements,
with bounded child work for dense embedded registrations,
**four shared/production closure chunks G01–G04** (G01/G02 complete), and **two migrated-host
optimization chunks O01/O02**, plus measured optimization of the migrated L/S hosts.
X01–X04/J01–J12 are16 retained development groups, not another mandatory
migration queue. Remaining legacy membership is **575 named templates =343 embedded
+232 host**, plus the separately accounted nine U07 collected scenario templates. This is
source accounting, never an executed-case or assertion quota.

1. **Current fixture gate:** G01/G02 are implemented, independently source-reviewed and
   qualified by normal full and freshly approved mapped extended execution. No semantic
   host retirement or production test-only separation follows from that closure.
   For remaining embedded semantic decomposition, the highest-leverage seam
   is detaching B30's Details and B31's heading acquisition, then the remaining B37–B39
   consumers of embedded redraw support. B27 is qualified and retains the still-consumed
   embedded S01 rich seed producer. Adopt explicit TR07 exports before inventing another rich fixture.
   A producer migration does not authorize deleting its still-consumed helper prefix.
2. **Independent P1 choices:** B27/B29/B32/B33/B34/B35/B36/L01–L04/S01–S05/N08–N10 are complete and qualified, with
   replacements, source/deletion reviews and applicable approved gates PASS.
   Continue remaining bounded embedded slices, N movement and C/D/T/A cache/render/setter slices.
   Use whole-host timings only to rank families, not claim a speedup for any individual row.
3. **Finish semantic P1/P2 groups:** remaining B families, H/Q/F continuity and P profession
   slices, preserving the embedded refinements and actual collector/Commands boundaries.
   Independently authored minimal fixtures can unblock a slice without waiting for all G01/G02.
4. **Close infrastructure and packaging:** B12/B14/B15/B17 plus G03 production test-only
   separation, then G04 owner/helper retirement with real replacement/risk routing. A
   dashboard retirement needs all B groups and all fixture consumers, not just a fast new host.
5. **Measured acceptance:** O01/O02, migrated L/S-host optimization and remaining normal costs must fit the≤5min gate;
   top-three-only work cannot meet it. Qualify affected/unit/full and required freshly approved
   extended coverage. Static inventory completion is not implementation/redesign acceptance,
   resolution of the native crash, native API certification or approval for a new batch.

No discovered owner or live registration group remains without a disposition. What remains
to settle is each selected chunk's detailed authored fixture/oracle/target-layer contract,
not another open-ended discovery pass. Static membership checks reconciled every listed
registration once, including comment-aware embedded parsing and all late string-host runners.
Latest actual S01–S05 runtime qualification is recorded above. Routine reporting-only changes
retain bounded structure/link, repository lint/style and whitespace checks; they do not
require rerunning runtime suites or imply another extended-batch approval.

## TR13 malformed typed payload rejection

Independent static coverage/fault review passed. Primary's freshly approved affected batch
passed90/90 in1,677.436s with stable inputs, including all three mapped extended hosts;
Core integration passed32/32 in0.506s. The qualified bounded deletion and independent static
deletion review are complete. Earlier full attempts failed at display-cache SIGSEGV; user
directed independent migration to continue with diagnostics retained. The later explicitly
requested post-retirement normal replay passed95/95 in1,805.497s, stable inputs, including
Core integration41/41 in0.754s. Latest results are in `artifacts/validation/latest-full/`;
the last failing execution is preserved at
`/tmp/opencode/craftarmy-cache-prior-failure-578vgvon.log`. Its earlier failure is not
relabelled as PASS and the passing replay does not establish a crash fix.

The two removed SelfTests registrations are **R1 typed active and archived payload validation
rejects every consumed malformed shape untouched** (pre-deletion lines3218–3245) and **R1
malformed incoming production scans rejected atomically including dynamic keys**
(3246–3273), together56 lines. The exclusive `invalidPayloads()` helper occupied3030–3217
(188 lines): exactly244 lines deleted. These are review locators, not source-position
assertions. `payloadFixtures()` still ends at3029. The adjacent identity-label registration
was preserved by TR13 and subsequently replaced separately by TR14 below; shared helpers
and production behavior are unchanged.

Owner remains normal `integration.core_validation` in
`tests/integration/test_core_validation.lua`. All39 corruptions × active/archive/incoming
(117 combinations), plus five invalid incoming keys, remain normal. Local lazy helpers
reuse the existing typed namespace/values/generation helpers and host graph/identity
assertions, actual Core/Storage/Data/ViewModel and real Archive. TR12 workers/faults,
shared fixtures and catalog/risk obligations are unchanged.

| Payload | Exact retained corruptions |
| --- | --- |
| Skill (2) | Boolean payload; string `"100"` maximum with otherwise numeric zero skill/modifier. |
| Moxie (1) | Literal false payload, handled directly rather than Lua's false-losing and/or idiom. |
| Concentration (2) | Boolean quantity; negative maximum. |
| Unspent (2) | Literal false; negative one. |
| Tool (10) | Boolean stats; string rarity; rank6; string exists; numeric link; itemID90021 mismatching item90020 link; boolean quality icon; false enchant-line entry; string enchant present; boolean enchant category. |
| Slot33 (1) | Slot34 mismatch against legitimate `{ slot=33, exists=false, metadataReady=false }`. |
| Slots (1) | False index entry. |
| Knowledge index (4) | False payload; boolean name; string root; boolean entry. |
| Tree11 (8) | Boolean name; false path entry; boolean node; boolean child; missing child99999; child pointing to own root; incomplete children; string captured coverage. |
| Raw Knowledge (7) | Boolean payload; false tabs; boolean tab name; boolean path72 node; boolean path72 unlock; false path72 child; boolean currency entry. |
| Environment (1) | Boolean version. |
| Invalid dynamic keys (5) | `slot0`, `slotx`, `tree:0`, `tree:bad`, `unregistered`. |

| Boundary | Required ordinary-worker predicates |
| --- | --- |
| Persisted active/archive | Fresh valid DB, real Archive for archived cases, successful Open and one visible lifecycle-correct row before injection. ValidPayload rejects each shape; Open returns nil with literal `writes disabled`; Build returns zero rows with the same explanation substring. Full poisoned graph and characters/character/generation/field/last/attempt identities stay unchanged after Open and Build. Restore only the injected entry, assert the original graph, successful Open and visible row again. |
| Incoming shape atomicity | Every malformed shape rejects beside a different valid changing companion: Unspent7, except malformed Unspent uses Moxie quantity7. Apply returns nil with the original literal `payload` reason predicate, not merely any nonempty reason. DB plus character/identity/nested observation inputs and their references stay unchanged. Repair only the injected scalar/entry; both corrected observation and companion commit, inputs stay unchanged, and reopen succeeds. |
| Dynamic keys and positive controls | ValidPayload rejects every invalid key; Apply refuses without changing DB/inputs beside changing Moxie. Replace the invalid key with Unspent0 and prove both corrected observation and Moxie commit/reopen. Legitimate Slot33 and Tree11 payloads validate and display in active/archive positive controls. |
| Fault sensitivity/restoration | Same ordinary workers kill acceptance of the first listed corruption for each of11 payload keys and each of five invalid dynamic keys; active/archive poisoned Open acceptance and equal-content field replacement while refusing; malformed Apply acceptance, loss of `payload` reason, DB mutation and nested input mutation; invalid Build row emission and loss of writes-disabled explanation. All26 probes gate faulty behavior away from valid setup, require intended assertion RED, restore facade identity, and rerun GREEN on the same namespace via K.Kill. Existing TR12 probes remain. |

The qualified replacement tests, shared fixtures, catalog and dashboard runner were not
changed during deletion. Commands and unrelated SelfTests cases remain unchanged.
Post-retirement normal qualification is complete, not native-client certification.
Existing affected/extended obligations remain,
and no further extended execution is approved. No new host, runner, fixture, catalog edge
or extended workload is introduced.

## TR14 identity-label refusal and zero/false preservation

Independent bounded static coverage/fault review passed. Primary's freshly approved affected
batch passed90/90 in1,823.869s with stable inputs, including all three mapped extended hosts
and impacted normal/static checks, including display-cache; Core integration passed41/41
in0.780s. The qualified bounded deletion and independent static deletion review are complete.
The later explicitly requested normal replay passed95/95 in1,805.497s, stable inputs, with
Core integration41/41 in0.754s; the earlier recurring crash remains an unresolved risk.

The complete54-line **R1 invalid identity labels fail load and incoming writes; zero false values remain
typed** registration is removed from pre-deletion SelfTests lines3030–3083. The surviving
`payloadFixtures()` ends at3029; **injected UI compact reusable rows; unknown fill hidden;
scoped confirm cancel** now starts3030 (formerly3084). Shared
`payloadFixtures`/`deepEqual`/`scan`/`path`/`treeValue`/`dbWith` helpers and adjacent cases
are unchanged; no helper retirement is justified.

Owner is existing normal `integration.core_validation`. All ten malformed-label domains,
label-presence/type semantics, exact zero/false leaves and real Commands startup boundaries
remain normal, using fresh local fixtures and existing F/K public factories.

| Boundary | Required replacement protection |
| --- | --- |
| Ten malformed-label domains | Profession identity `name=true` and `expansionName=true`, each persisted active/archive and incoming (six); character `name=true` and `realm=true`, each persisted active and incoming (four). |
| Persisted refusal and recovery | Prevalid Open/visible row; real Archive where applicable; inject only one label. Open nil and real Build zero rows both require literal `writes disabled`. Preserve full poisoned graph and named characters-map/character/professions-map/profession/generation/identity-table references. Restore only the label, verify original graph, Open and visible lifecycle-correct row. |
| Incoming atomicity and recovery | Each of four incoming label domains refuses Apply with nonempty reason beside changing Unspent7. Preserve full DB and character/identity/observation graphs, nested metadata and references. Repair only the label; Unspent7 commits with caller inputs untouched and successful reopen. |
| Accepted versus required labels | Ordinary named labels and empty strings accepted; optional profession `name`/`expansionName` may be nil. Character `name`/`realm` must be strings (including empty); missing labels reject incoming Apply and persisted Open. No general string-length matrix added. |
| Exact typed positive leaves | Local `typedValues` plus legitimate absent Slot33: Unspent numeric0, tool enchant present booleanfalse, Slot33 exists booleanfalse, raw Knowledge stagedStart booleanfalse. Assert Lua type and exact value after successful Apply, then successful Open/visible row and unchanged read graph. |
| Real Commands malformed-Skill boundary | Lazy eight-module namespace: Core/Storage/Data/Knowledge/Collectors/ViewModel/Dashboard/Commands, without SelfTests/KnowledgeCheck/Details. Injected widgets only, deterministic clock/player GUID/combat/chat; absent roster APIs exercise supported incomplete-roster behavior. From valid schema1 Skill-only DB, poison Skill value with true; real Commands.New/Run keeps saved-root identity/full graph, yields failed (not pending) storage job, nil collector DB, zero dashboard rows, literal writes-disabled reason text and shown dashboard. |
| Real Commands valid startup | Separate valid Skill-only control drives actual storage-frame OnUpdate in a bounded loop to complete, publishes a real Storage handle, settles actual Dashboard and displays one saved row; schema1 input graph remains untouched. No collector/dashboard/failure scheduler stubs. |
| Fault/restoration sensitivity |22 probes rerun ordinary workers: poisoned profession/character Open acceptance; equal-content identity/character replacement while refusing; acceptance of all four incoming label domains; refusing Apply DB/nested-metadata mutations; invalid-label Build row/reason faults; successful Apply corrupting each of four zero/false leaves; Commands saved-root replacement, graph mutation, exposed collector DB/rows, missing reason and hidden dashboard. Commands faults wrap public New and delegate real constructor/Run before perturbing failed outcome. K.Kill requires intended LuaUnit assertion RED, restored facade identity and same-namespace GREEN, not setup/runtime failures. |

The catalog retains prior integration dependencies and adds genuine direct
`ca.knowledge`, `ca.collectors`, `ca.dashboard`, `ca.commands` dependencies. Commands
already depends on SelfTests, so a SelfTests-only change now transitively selects this
integration host; no artificial direct SelfTests-to-replacement edge is added. Isolated
actual-catalog regressions cover Data/ViewModel and all four new source hints, normal
full/integration inclusion, unrelated Core-unit exclusion and mandatory extended approval.
Risk mappings and runner behavior remain unchanged.

Qualified replacement tests/faults, catalog/selection regressions, shared fixtures and
display-cache diagnostics were not changed during deletion. The earlier post-TR14 full
failed after14 PASS at display-cache SIGSEGV; its last flushed marker identifies the96-row
comparison case at `tests/display_cache.lua:145`. Missing buffered bounds output does not
isolate an operation. That failure remains preserved at
`/tmp/opencode/craftarmy-cache-prior-failure-578vgvon.log`.
Subsequent separately reviewed diagnostic work added41 fine operation checkpoints to that
case only. The explicitly requested same full-normal sequence then passed95/95, including
display-cache76/76 with all41 fine pairs complete and empty stderr; latest results/logs are
in `artifacts/validation/latest-full/`. This completes normal qualification without fixing
or relabelling the earlier crash. No further batch or automatic retry is approved; ASan
remains cancelled.

### N07 native Tool-letter replacement

`integration.native_tool_letters` / `tests/integration/test_native_tool_letters.lua`
authors six normal LuaUnit methods using inert `viewport_repair` composition, the complete
`viewport_surface` oracle and the existing assertion-fault helper. Implementation and
independent source/coverage review PASS; [whole-owner retirement](#native-viewport-owner-retirement)
has passed actual-deletion review and final normal/approved-affected qualification.

| Historical `tests/native_viewport.lua` registration/domain | Normal replacement |
| --- | --- |
| N07 1351 positive crafting AND gathering | Independent Resourcefulness→R and Finesse→F source/display expectations, physically visible letters/backings, and complete same-epoch native/legacy surfaces, including Cooking/Fishing without intrinsic letters. |
| N07 1357 native-only omission sensitivity | Public native Tool `SetText` omission during real Refresh repaint; the ordinary letter assertion must fail, exact raw-slot (including inherited nil) and resolved-method restoration precedes same-instance GREEN, and the legacy surface stays unchanged. A focused real-widget assertion-failure cleanup regression also reruns GREEN. No source mutation or private observer. |
| N07 1366 positive physical Tool recycling | Three methods retain unknown, empty and explicit not_applicable. Each starts positive, witnesses the identical slot/cell and advancing generation after real scrolling, asserts the actual destination state, and checks empty text plus hidden letter/backing. |

Catalog edges reflect direct imports. `display_ownership` retains this owner in both
triggers and suites, including mandatory mapped `extended.startup` selection; runner
regressions cover normal membership, exact affected selection/fanout and missing/empty/
failing host refusal. Final normal full174/174 and freshly approved affected129/129
qualify this host6/6 with both fault/restoration probes.

### N01–N06/N11 source-reviewed native replacements

These seven normal LuaUnit hosts are authored replacements, not source extraction or
legacy closure replay. Independent source/coverage and actual-deletion reviews PASS.
Final normal full174/174 and freshly approved affected129/129 pass with stable inputs,
including mapped extended startup233/233. These seven hosts pass164 methods/24 probes;
N07 adds6 methods/two probes. Existing N08–N10 remain separate normal hosts; native retirement
accounts for all eleven normal owners.

For N03's original nested-options case only, the user approved a host-local, bounded
direct lookup of Render's named `native` upvalue solely to read `capabilityRetired` and
assert the original not-truthy condition. The witness fails explicitly if absent and runs
after genuine nested decline (Frame, twelve widgets, unflattened options and explicit
legacy result). It neither exports the owner/pool nor reads other private fields, mutates
private state, uses generic private helpers or expands shared observers. Public behavior
cannot distinguish flag-only retirement, and restored supported options do not re-enable
native; no such recovery assertion or fabricated private sensitivity fixture is substituted.

| Slice / normal host | Historical registration starts in retired `tests/native_viewport.lua` | Retained normal contracts |
| --- | --- | --- |
| N01 `integration.native_movement` | 53,74,92,249 | Original rich **native** wheel/drag avoids Render and retains nine exact overlapping physical rows. The install closure is late-bound to Native-over-Legacy, not a genuine-Legacy zero-Render contract. Geometry at0/1/12/13/16/48/96/240, exact child heights/clipping/row references/clamps and initial/destination rosters restricted to exact distinct installation-original slots≤16. Measured cold and warm-forward use actual wheel callbacks; reverse uses ScrollTo(0). Cold exactly3 and both warm directions0 changed generations at48/96, all original public work bounds/counter equalities, immutable root/fresh/rows. |
| N02 `integration.native_scheduling` | 283,302,359,401,425,471,499 | Cached hover/action exclusion; burst5/drag100, wheel cancellation and next-callback reentry with original account-independent counters/bounds. Due/coincident timer single clock,12 progress paints, bounded estimates/tokens, exact3 bindings and no catch-up. Pending indicator call-history freeze/observed-only movement, return/throw and old-lifecycle successor recovery, zero/negative/NaN clocks without dot dependence. |
| N03 `integration.native_qualification` | 514,561,604,623,645,699 | All13 professions,14 cells,8 tree slots and3 gear surfaces, complete leafwise parity at epoch200 and actual move1 against destination-matching fresh legacy history; Cooking/Fishing filters. Schema1/nested/metatable/17-option legacy guards, all6 method identities, delayed current ACK and four invalid/unowned offsets. All10 source drifts classified through native status diagnostics, viewport identity and restored-source recovery; record/catalogue/raw corruption with unchanged tokens refuses unsafe dot/prediction without saved-graph mutation. |
| N04 `integration.native_surfaces` | 734,773,806,864,913,945,985 | All5 GetText outcomes; combat/reparent/all16-original painter safety. Full5-boundary×before/after×paint/build/queue/source/Hide matrix. Complete selected/stale/archived same-history surfaces, GUID archive marker without active-generation dot lending, normal/Shift item/tree/status hovers and source immutability.1000 no-ops and50 mileage moves at each48/96 with original slots, clipping/row references/tokens/no allocations. Inherited capability replacement falls back. |
| N05 `integration.native_lifecycle` | 1000,1022,1064,1090,1120,1137 | Six setup boundaries×before/after failure choose completed legacy. Self-only opaque Render return/throw retains transparent public errors and successor references/queue/physical repair; old tooltip Hide preserves newer hover. Delayed ACKs across both geometries and retired range preserve references/status; real offset/range/fractional/NaN drift refuses plausible payloads. Owned intermediate42 accepted before committed84 and whole-row clipping. |
| N06 `integration.native_containment` | 1173,1222,1263,1291 | Canvas/viewport/slot×before/after Hide failures attempt every one of16 originals, including partly reparented rows, and require effective ancestry containment plus unavailable/not-ready state. Failed fallback ancestor reaches actual Dashboard Hide with nonempty12-row roster. Retired containment retains successor references/status/queued9; newer explicit Hide remains authoritative. |
| N11 `integration.native_collection` | 1397,1436,1444,1454,1463,1472,1486,1495,1504 | Neutral genuinely unknown full parity plus all8 actual-collector domains. Fresh Collection.New/setup per body, genuine Collectors/Commands/events/queue/frame/build drivers, public canvas/viewport recovery and scanned PRIVATE-GUID/2913 reacquisition. Immediate recovered Refresh freezes physical dot/cyan/approximate label and call histories; frame/scan/build handoffs, unknown/backward-clock nonrevival, legitimate renewed~110, coherent observed~160, both pending movement provenance outcomes, closed profession and genuine nil Tool label. Original root/fresh/rows/token integrity checks retained. |

`support.native_observer` imports no production or fixture modules and creates no mutable
test state at import. Bound observations count genuine public facade/widget/native-control
calls, snapshot all sixteen **distinct** installation-original widgets and exact public
slot objects/generations (including hidden/offscreen slots), and restore raw inherited absence,
resolved methods, metatable hooks and `table.sort` on assertion/runtime exits. Normal
cleanup regressions cover those exits and same-instance GREEN.

All seven hosts have intended ordinary LuaUnit assertion RED/restored GREEN probes:
N01 work/overlap/clipping/cold-and-warm generations, excess wheel-request work and a
nonaliasing substituted destination slot; N02 queued target/timer work/pending
prediction; N03 hidden surface/source refusal/corrupt-source dot; N04 text refusal/newer
Hide/hidden surface; N05 opaque queue/newer hover/partial commit; N06 physical escape/
lost successor target; N11 transient reset/incoherent label/failed-provenance cyan.
Protected callback effects are checked after returning to ordinary assertion bodies.
Catalog edges record direct imports; all seven trigger and belong to `display_ownership`,
and N11 additionally triggers/belongs to `collection_continuity` through genuine collection
support. Runner regressions retain exact normal membership, affected dependency/risk fanout,
mandatory mapped extended selections and missing/empty/failing exact-host refusal.

### Native viewport owner retirement

`tests/native_viewport.lua` is removed after independent source/coverage review PASS for
all remaining46 registration templates in N01–N07/N11. Actual-deletion/consumer/routing
review **PASS SOURCE ONLY**; primary owns actual Git comparison and runtime qualification.
Final normal full174/174 and freshly approved affected129/129 **PASS**, inputs stable.
All170 new methods/26 intended assertion RED/restored GREEN probes pass in both gates,
as do existing N08–N10's20/29/18 methods. Mapped extended startup233/233 passes in affected;
Core extended hosts and the explicit extended profile were not newly executed.
Reports are `artifacts/validation/latest-full/results.json`
(`20261224T071345Z-f51a277702264c3eb01a11c19586a7c8`,2,303.300844s) and
`artifacts/validation/latest-affected/results.json`
(`20261224T080043Z-fde42320286e4bc5885fb8f234701791`,888.674706s).
No independent reviewer runtime, controlled speedup or native crash fix is claimed.
The batch approval is consumed; every future extended batch requires fresh exact approval.

The retired-path catalog maps all eleven normal owners, never just the new eight:
`integration.native_movement`, `integration.native_scheduling`,
`integration.native_qualification`, `integration.native_surfaces`,
`integration.native_lifecycle`, `integration.native_containment`,
`integration.native_tool_letters`, `integration.native_collection`,
`integration.native_publication`, `integration.native_repair`, `integration.native_input`.
The detailed [N07](#n07-native-tool-letter-replacement),
[N01–N06/N11](#n01n06n11-source-reviewed-native-replacements) and
[N08–N10](#n08n09n10-native-replacements) maps retain behavioral domains and exceptions.
Every source offset in these maps is historical navigation, not a live extraction boundary.

Only the retired owner and its sole-enabled N07 `omitNativeLetters` source-reading/mutation
branch were removed. `viewport_native` still loads ordinary modules and retains its generic
private helper/export for genuine `render_transactions`, `display_cache` and
`test_viewport_runtime` consumers; `viewport_repair` retains its rejection guard. No shared
fixture was retired; production modules and runner semantics are unchanged. `fixture.native`
has no remaining catalog owner/dependency/risk entry. Retired hints seed all eleven
normal replacements with mandatory `extended.startup` for display/collection risk;
genuine source/support changes retain their broader real dependency/risk fanout.
Missing, empty or failing replacements must not turn retirement into PASS.
