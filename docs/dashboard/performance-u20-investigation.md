# U20 investigation — complete local research, proposal only

WRITER, 2026-11-27; **revision1 + PRIMARY Amendment1, COMPLETE**. Review acceptance:
**None — not a review.** No production/test changes or native performance acceptance.
The current completed evidence and recommendation are below; the original interruption
record is retained at the end as history, not an active blocker.

## Completed evidence and command index

All paths here are under `artifacts/u20-comparison/` unless explicitly repository-relative.
Final command/results/hash/identity index: **`writer/run-3/results.json`**. Original baseline
manifest remains SHA256 `302e7173bdf2298200bb49d5f35019485e470380d23a38a2a5ded21c2795b874`.
Dashboard remains `cc4b11bb30bc96a5584101a2fc94df0c217e4aa5a9c4f0df0c01594661faf273`.
This is the actual dirty/new tree, not HEAD. Original interrupted files are A1-pinned.

| WRITER command, after inspection | Outcome and raw data |
| --- | --- |
| `lua5.1 artifacts/u20-comparison/writer/run-1/trace.lua` | exit0,42 count cases; `writer/run-1/trace.json`, matching JSON-lines `trace.log` |
| `lua5.1 artifacts/u20-comparison/writer/profile.lua` | exit0,210 bare CPU +210 bounded stopped-GC heap +60 retention trials; `writer/profile.json`, matching `profile.log` |
| `lua5.1 artifacts/u20-comparison/writer/run-2/profile.lua` | exit0,60 no-movement retention controls +20 native100move bounds trials; `writer/run-2/profile.json`, matching `profile.log` |
| `python3 -B artifacts/u20-comparison/audit-amendment1.py` | resume/final preservation PASS218protected paths/all9accepted U19/HEAD/index/staged diff/original partial evidence |
| `git diff --check -- TASKS.md docs/dashboard/performance-u20-investigation.md` | exit0; untracked report not covered by Git diff |

The three finite Lua commands used shell `timeout:0`, serial foreground execution, no
polling/process left active. No original test suite, validation runner or historical denied
executable verification ran. No source/helper/auditor/manifest/config/README edits, native asks,
installs, dependencies, Git mutations or production function-body substitutions.

JSON/hash aggregation (WRITER, Python standard library only) independently parsed the raw
arrays, compared each to its complete JSON-lines log, checked42unique count cases, all required
phase/case/trial keys and five samples per case, then calculated `min/median/max`. These are
WRITER data checks, not independent review. No failed or inconclusive record was discarded.

## Current methods and state/surface proof

All inspected helper-only slices and the two exact fixture-overhead removals are enumerated
in the retained methods section below. `writer/run-1/trace.lua` loads frozen root trace.lua
in **library mode**, which does not run its interrupted batch or open its outputs; profile
scripts similarly load run-1 in library mode. Only helper definitions/seeding execute.
No old testcase body/list or SelfTests registration executes. No production source is rewritten.

The42cases are3independently qualified paths ×48/96rows ×7actions. Completed/nonretained
READY state, no build/publication, exact viewport kind, ready evidence and native flags are
checked before/after. Genuine legacy has no native object; repaired fallback has16retired
native pool slots, disabled=true and no migration/dirty/unsafe flags; healthy native keeps
16slots and disabled=false. These distinguish modeled paths, not the user's actual path.

Action definitions remain: one3row move;10 and100reversals at0↔3after an untimed0→3pre-move;
100three-row triangle-wave moves across each available range; five wheel notches before one
frame;300zero-elapsed idle callbacks; one move sharing elapsed30with a due timer. Every trial
uses the same eight observation packs, explicit clock200 and rich class/gear/tree content.
Traversal has the same3row move rule but naturally reaches different turnaround points at
48/96rows (limits36/84); this is not identical row content at the same sequence index.

Count hooks preserve actual function identities. Physical widget bodies are classified as
geometry, getters, visibility, and content/control setters, with per-method raw counts.
Attempted draw/nativeCall counts include skipped effects; physical counts do not. Native
Show/Hide forwarding is counted once at the installed identity, not again inside its original
legacy delegate. Receiver→physical-row ownership includes all16native slots, so new entering
rows are not omitted. Per-step maps record shared destination rows, same physical bindings,
rebound widgets and method bodies on overlapping versus newly visible destinations.

Every completed count and profile/control trial checks exact destination/path and unchanged
saved-root/fresh/prepared-row identity edges. Outside measured intervals it compares the
same physical full surface against strict Render at the same clock, including hidden
properties,14cells/8tree slots/3gear slots, exact tree bindings and complete normal/Shift
cell/tree tooltip content. Nothing is normalized across paths; every case passes.

Bare CPU uses normal enabled Lua GC, no hooks/wrappers; full fixture/build/cache fill,
reversal pre-move, edge-snapshot setup and final oracle are excluded. Setup CPU is separately
logged (roughly1.3–1.4s for48rows,2.6–2.8s for96 in this fixture); it is not movement cost.
Full GC precedes each interval. Snapshots remain as a **fixed fixture graph** during trials,
so its memory/GC scanning and modeled widget operations are not native addon-only costs.
Each result contains scalars/small scalar tables only, streams immediately, then is released;
completed fixture graphs do not survive into later timed trials. Size/path order alternates
and rotates; action order reverses on even trials. This reduces, not eliminates, order bias.

First/last10action CPU blocks are separately sampled for100move and300idle sequences;
the four `os.clock` readings and loop overhead are included. Shorter sequences use two
readings. Five samples are descriptive, not statistical/native speed guarantees.

## Fresh operation results

Genuine legacy and repaired fallback agree at both sizes, except traversal's different
visited row sequence. No Active/Read/heavyCopy/build/iterator/sort/newframes/acquisition occurs
in any measured count case. Qualified legacy paints use one clock/12estimates; native warm
reversals use neither. Two legacy Core.Copy calls/paint copy options, not saved records.

| Action | Legacy/fallback Check / methods | Native Check / methods,48rows (96 if different) |
| --- | ---: | ---: |
| one3 |19 /568|8 /523|
| warm10 |190 /5670|80 /400|
| reverse100 |1900 /56700|800 /4000|
| traverse100 |1900 /56133 (56231at96)|800 /12113 (12591at96)|
| burst5 |51 /576|12 /854|
| idle300 |600 /300|1200 /300|
| dueMove |19 /568|1162 /523|

U19's5585warm10 was rationale, not reused measurement. Its warm offsets differed from this
0↔3sequence, which includes current-character dot painting. Different totals do not establish
a source regression. Legacy/fallback one3breakdown:248geometry,77getters,239content/control
setters,4visibility. Specific physical calls:73ClearAllPoints,62SetPoint,108SetWidth,5SetSize,
73SetValue,72GetStatusBarTexture,137SetText and24SetTextColor. Layout still executes once.
SetValue/SetMinMaxValues are classified as content/control, not geometry.

One legacy paint attempts2040draws; invokes cheapCurrent6650, guard3360, paintCurrent3292,
sameSetting1645, recordSetting1645 and setting1814times. It creates a fresh ledger with
934widget maps plus934seen maps and seals1584entries (sometimes1585due to visited values).
The setting function allocates a tuple before primitive validation; in these valid fixtures
1814constructor calls plus1868per-widget maps imply at least3682table constructions/paint
from those two sites alone, not total allocations or bytes. Two source checks per physical
effect have already been replaced by cheap ownership checks; the cheap calls remain numerous.

Each adjacent3row step shares9/12destination rows. Legacy/fallback rebinds all12widgets,
preserves zero shared rows on the same widget, and the100reversal run performs41400physical
method bodies on overlapping destinations versus13900on newly visible ones (rest nonrow).
Native preserves all9shared physical bindings per step;100warm reversals invoke1800bodies
on overlapping rows and600on newly visible rows, with no nativePaint/setting/estimate work.
Across native traversal,268/288rows repaint rather than1200; stable pool reuse already exists.
Overlap shows avoidable *work candidates*, not guaranteed native savings or authority for a
new legacy pool. Physical geometry can itself affect overlapping rows through parent layout.

Native dueMove shares one transaction/one clock but leaves its passive scroll permit off:
1162Check and3492flatEqual bodies versus8/30for ordinary movement. Its scalar timer skips
full-record reads, but still uses strict boundary certification.300native idle frames call
1200Check/3600flatEqual/300flatOptions; legacy calls600Check. This is distinct from legacy
full repaint/tuple churn, not evidence that the real client is on the native timer path.

## Bare CPU — all42cases

Milliseconds per whole action sequence; each cell is **median [min,max]** of five bare trials.
These are this host's Lua/mocked-widget CPU costs, not FPS, wall latency or exclusive function CPU.

| Action | Native48 | Native96 | Legacy48 | Legacy96 | Fallback48 | Fallback96 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| one3 |3.645[1.910,5.998]|3.839[2.657,4.335]|8.605[7.975,11.318]|8.774[6.799,14.125]|8.145[6.610,10.894]|9.616[7.246,23.452]|
| warm10 |4.155[3.148,6.700]|3.743[2.264,5.746]|63.637[55.414,66.589]|62.738[54.493,92.202]|64.591[58.445,68.563]|71.406[61.831,73.259]|
| reverse100 |19.945[18.685,22.122]|21.312[19.692,21.912]|661.598[608.427,675.341]|678.641[551.534,856.277]|658.703[611.667,718.816]|690.166[649.135,712.834]|
| traverse100 |101.517[85.840,121.063]|110.764[89.675,122.129]|669.892[633.810,719.000]|619.312[600.522,678.683]|706.028[629.255,745.338]|687.133[591.953,720.384]|
| burst5 |6.268[4.354,6.619]|7.339[6.351,9.468]|8.380[6.957,12.512]|12.193[7.054,12.762]|7.380[7.182,10.710]|10.290[7.738,28.689]|
| idle300 |8.111[7.778,9.012]|10.356[7.988,19.961]|3.496[2.316,4.012]|4.921[3.378,8.254]|2.826[2.470,3.744]|2.584[2.459,6.045]|
| dueMove |9.057[8.552,9.961]|10.496[7.895,10.763]|9.174[7.568,10.708]|10.934[9.002,19.318]|8.704[6.875,9.030]|12.933[10.240,18.957]|

First→last10block medians for reverse100: native48 3.128→1.717ms,96 4.426→1.695;
legacy48 67.767→57.886,96 64.307→65.521; fallback48 64.014→55.219,96 71.056→56.955.
Traversal: native48 14.825→8.777,96 14.723→11.407; legacy48 64.499→64.857,
96 64.682→59.775; fallback48 60.928→59.188,96 71.400→58.580. Raw first/last samples
and idle blocks remain in profile.json. There is **no consistent progressive slowdown** in
these finite mocks; sizeable short-case/GC/setup-state variance prevents a client conclusion.
Native warm reusing16slots is much cheaper locally than legacy remapping12rows, but no
production counterfactual was implemented, so this is path comparison, not an isolated speedup.

## Heap and retention — separate from CPU

Five stopped-GC trials/case; GC stops only around at most10moves. Reverse/traverse100sample
their first10moves, not100GC-stopped moves; idle keeps all300callbacks (zero moves). Full
100moves remain covered by normal-GC CPU/count and post-full-GC retention experiments.
Median growth KiB, both sizes unless noted:

| Bounded action | Native | Genuine legacy / repaired fallback |
| --- | ---: | ---: |
| one3 |213–216|828.45|
| warm10 / first10reverse100 |248.88|8274.53 (some medians8277.58)|
| first10traverse100 |1437.99|8260.53|
| burst5 |574.49|851.97–854.86|
| idle300 |1488.51|476.01|
| dueMove |1168.42–1169.10|828.45–831.45|

Most stopped-heap min/max spreads are0–3.7KiB. Full raw before/after counts and five trials
are preserved. Growth includes faithful fixture style/point arrays, callback closures and
Lua VM state; it is not addon-only allocation or the size of native UI objects. It nevertheless
separately corroborates substantial *transient* legacy paint churn, not a leak/GC root cause.

Post-double-full-GC samples at0,10,50,100moves (five trials/path/size/action) show:
- Legacy/fallback reverse100: total increase64.00–64.44KiB; last50increase0–0.141KiB.
  Traversal:54.65–55.09KiB total; last50 −1.101KiB at48 or0–0.141KiB at96. Ledger remains
  934widgets/1584–1585entries, not a mileage history; seen maps are released.
- Native reverse100:62.88–63.30KiB total, last50 0–0.141KiB. Native traversal:288.83–290.41KiB
  total; last50 0.001–0.142KiB at48 and1.812–1.953KiB at96. Pool remains16slots; native
  display tuples grow from1720/888widget-maps at cold setup to2314–2320/1184maps after
  traversal; warm reverse stays2149/1110. These are counts across16slots, not account-sized history.

**Attribution control:** identical setup/snapshot/qualification/GC cadence with *no movement*
also increases64.005KiB (native/legacy) or64.018KiB (fallback), identically in all five trials,
then changes0in the last50sample span. The raw64KiB step is therefore reproducible without
scrolling. Likely harness/VM allocation-capacity effects (e.g. proof-generated strings),
not an established addon retained graph; exact allocator attribution remains unmeasured.
No control subtraction, surface normalization or relabeling was used. Native traversal's
additional bounded display fill and row-dependent values remain visible in the raw results.
Small positive last-block values do not prove or disprove a longer/native leak. Fixed setup
is~16–31MiB of Lua fixture/proof heap and depends on path/row size; it is not saved-data growth.

## Ranked leads and smallest proposed next source scope

This is a **work-avoidance priority**, not an exclusive-CPU ranking. Exclusive CPU by function,
native setter cost, actual user path/repetition and GC stalls remain unknown.

1. **Ready legacy tuple/ledger churn:**1814tuple constructor calls +1868widget/seen maps per
   paint,~8.27MiB stopped heap/10reversals, with no sustained ledger mileage. Strongest narrow
   allocation lead. Fresh maps themselves are an ownership/reentry safety mechanism; do not
   silently recycle mutable ledgers across nested/newer owners.
2. **Physical geometry/getters and row rebinding:**248geometry+77getter bodies/paint and
   9/12overlapping destinations mapped to different widgets. This has high operation-avoidance
   potential, but a geometry cache or row-pool policy adds alias/invalidation/hidden-slot/hover
   and memory tradeoffs. Native already reuses overlapping slots; not proof that a new legacy
   frame pool is the smallest safe fix or that native physical work is cheap in WoW.
3. **Owner checks:**6650cheapCurrent bodies/legacy paint and strict native due/idle scans are
   many calls, not exclusive time. Keep reentry/saved-data/destructive-action boundaries strict;
   counts alone do not justify another guard relaxation ahead of allocation work.
4. **Paint math:**12SkillProgress/ConcentrationProgress/Estimate calls per legacy paint versus
   thousands of paint/ledger checks. It remains a lead on entering rows, but new estimate/model
   caching has weaker justification here and complicates time/unknown/observed semantics.

**Recommend PRIMARY settle one allocation-only ready legacy/fallback follow-up first:** compare
the previous setter's method/function/arity/primitive arguments **before allocating a candidate
tuple**, reuse the immutable previous tuple on an exact hit, and allocate only the successfully
executed miss's tuple. Keep the fresh per-paint ledger/maps, existing limits/pruning/aliases,
every guard/epoch/final check, all physical geometry/setter behavior and native path unchanged.
For the one3fixture this targets1645lookup tuple allocations/paint (1814→169constructor
opportunities), not all3682table sites or guaranteed KiB/ms savings. This is a proposal,
not an implementation choice, measured counterfactual, promised speedup or user approval.

PRIMARY must settle exact failure/invalid-primitive/changed-method/arity/alias behavior and
whether previous tuple sharing is acceptable under nested paints/dirty epochs before assigning
source work. Preserve no-public-alias and bounded references: tuple sharing must not keep old
rows/owners/graphs alive. Tests should retain full existing correctness/stress coverage plus
hit/miss/false/throw/arity/texture+visibility aliases, native-body preservation, wrapper/strict
paths, reentry/newer-owner/lifecycle/source-option failures, all surfaces/hovers and actual
allocation-sensitive rejecting cases. New bare CPU/stopped-heap evidence must compare unchanged
semantics, not mock away widget work. Defer shared mutable-ledger recycling, invariant-layout
caching, legacy frame pools and guard changes to separately settled scopes.

All research pieces are complete; no coding/native/source queue follows. Next: PRIMARY freezes
and dispatches these exact bytes for independent **read-only STATIC** review, then performs
separately attributed data/identity review/acceptance. No native API/FPS/smoothness/estimate
accuracy, first-load fallback trigger, memory-leak or exclusive-CPU claim is made.

---

## Historical partial return — superseded by the complete A1 evidence above

The following is the original WRITER interruption record,2026-11-27, revision1. Its PARTIAL,
NOT RUN and prerequisite labels describe that earlier stop only; Amendment1 resolved them.

## Identity and preservation

Actual dirty/new comparison: `artifacts/u20-comparison/manifest.json`, SHA256
`302e7173bdf2298200bb49d5f35019485e470380d23a38a2a5ded21c2795b874`, not HEAD.
Dashboard SHA256:
`cc4b11bb30bc96a5584101a2fc94df0c217e4aa5a9c4f0df0c01594661faf273`.
WRITER preflight and post-interruption audits exit0:218protected paths/all9accepted
U19 targets, TASKS execution-only, HEAD/index/staged diff unchanged. PRIMARY's prior
preflight is separately attributed; this report does not borrow PRIMARY acceptance.

Commands, exits, output identities and recovery are frozen in
`artifacts/u20-comparison/writer/results.json`. Raw count records:
`writer/trace.log` under that same comparison directory. `writer/trace.json` is an
**unfinished JSON array**, not a complete dataset; preserve it byte-for-byte.

## Interruption and exact resume prerequisite

After inspecting the script and every compiled helper slice, WRITER ran exactly
`lua5.1 artifacts/u20-comparison/writer/trace.lua` with the shell tool's120000ms
timeout. The tool terminated execution at that limit (no successful process exit
reported).35complete case records streamed to trace.log; no42-case completion marker.
The six-config order was48native,96legacy,48fallback,96native,48legacy,96fallback;
the first five configs completed all seven actions. No96fallback case completed.
This is a **harness execution interruption**, not an addon failure or performance
measurement. Instrumented count-run duration is NOT bare CPU evidence.

The original script refuses overwrite. U20 explicitly permits NEW `run-N/` artifacts,
but the exact command list names only the original writer paths. WRITER stopped rather
than assume authorization to execute a substituted correction path or overwrite evidence.
PRIMARY must explicitly authorize the correction-path command, e.g.
`lua5.1 artifacts/u20-comparison/writer/run-1/trace.lua`, with no execution timeout,
and clarify the corresponding profile correction-path command if needed. Then create a
NEW trace script targeting run-1 outputs, inspect it, run full42counts, and only then
write/inspect/run the separately timed profile. Existing35records are provisional,
not a substitute for completing the missing configuration. No denied operation retried.

## Methods inspected and exercised

- Unchanged production modules load through helper-only `modules`/seeding/newview/
  unchanged-edge helpers from `tests/legacy_ready_scroll.lua:20–135`. M1 all-tree binding
  and normal/Shift hover helper is lines171–207. No old case body/list/registration,
  SelfTests module registration or full suite executes.
- Compiled subordinate slices inspected: refresh_continuity widgets31–79;
  native_viewport widget adapter8–78 and surface/equivalent436–482; SelfTests
  fixtureAPI287–378, k2Fixture3608–3692, specs/fixture9841–10150. Helper scans build
  eight rich observation packs; these are local synthetic fixtures, not API evidence.
- Exactly two fixture-only statements are removed with unique literal matching before
  compilation: `w.calls[#w.calls+1]={key,...}` and
  `control.calls=(control.calls or 0)+1`, including their indentation/newline. Widget
  state setters, assertions, points/style storage, errors, hooks, native callback
  forwarding and range/readback semantics remain. No production-body transform or
  guard-off control. U19's test assertion counter is not imported; assertions remain.
- Path qualification checks completed/nonretained/nonpublishing/no-build READY state,
  viewport kind and ready evidence; native has16pool slots and is not disabled;
  fallback injects a publication failure then repairs via real Refresh while still
  disabled/clean; genuine legacy lacks the ScrollFrame adapter. No user path inferred.
- Seven prescribed actions: one3row wheel/frame; warm10 and100reversals after an
  untimed0→3pre-move;100triangle-wave3row traversal/backtrack moves across the whole
  available range; five-notches-before-one-frame burst;300zero-elapsed idle callbacks;
  one3row move with elapsed30due timer. Clock stays200, identical observations; full
  fixture/build/cache fill and reversal pre-move are outside count intervals.
- Identity-preserving call hooks count actual current widget method bodies and selected
  production bodies without replacing Render/setters/guards. `draw` counts attempted
  effects, not physical setters; `setting` counts tuple-constructor calls, not exclusive
  CPU or total allocator bytes. Shared native Show/Hide adapter bodies count once at
  the installed method identity, not also their delegated original legacy body.
- Completed cases check destination offset, READY path, same-physical same-clock full
  strict-Render surface equality (hidden properties included), exact all-tree bindings
  and complete normal/Shift tree tooltip equality, and unchanged root/fresh/prepared-row
  identity edges. No surface normalization. These checks occur outside count intervals.
  Cell hovers were not separately probed by this partial harness.

## Provisional leads — not final ranking or a client diagnosis

For48rows, genuine legacy and repaired fallback agree on the completed cases:

| Action | Render | Check | Actual method bodies | setting calls |
| --- | ---: | ---: | ---: | ---: |
| one3 |1|19|568|1814|
| warm10,0↔3 |10|190|5670|18125|
| reverse100,0↔3 |100|1900|56700|181250|

These are fresh counts, not U19's5585warm10 rationale. U19 warmed a different offset
pair; this harness reverses through the current-character dot at0↔3. Do not equate
different action histories or infer a regression from the different totals.

One legacy move attempts2040draw effects, calls cheapCurrent6650times, guard3360times,
paintCurrent3292times, sameSetting/recordSetting1645times each. It still calls Layout;
physical method bodies include73ClearAllPoints,62SetPoint,108SetWidth,5SetSize,
73SetValue and72GetStatusBarTexture, alongside137SetText/24SetTextColor. Layout and
geometry/getters remain plausible work-avoidance leads, not measured exclusive costs.
The new ledger is sealed at1584entries/934widgets; burst ends1585entries. This does
not establish post-GC retention or exact native memory bounds.

For one3move,9of12destination rows overlap the prior visible window, but legacy
rebinds all12physical rows and preserves zero overlapping rows on the same widget.
Native preserves all9overlapping physical bindings and adds3newvisible rows. Native
warm10/reverse100 performs400/4000method bodies with no setting/estimate/paint calls,
whereas native one3performs523method bodies and441setting calls. That distinguishes
overlap/rebinding opportunities; it does not select a new frame-pool architecture.
Start/end overlap snapshots are not a per-step rebinding history across100moves.

Native dueMove still invokes1162Check bodies versus8for ordinary one3; legacy both
invoke19. Native timer-only/idle and strict guard work are separate leads. Body counts
are not exclusive CPU attribution and must not be ranked by multiplicative call counts
alone. No new source optimization follows from this incomplete evidence.

## Remaining work and limits

Piece1 incomplete: finish42cases and per-move overlap/rebind accounting/classification.
Piece2 NOT RUN: no profile.lua exists; zero bare CPU trials, no variance/first-last CPU
blocks, no bounded GC-stopped10move heap trials or100move post-full-GC retention trials.
Piece3 incomplete: a defensible evidence-ranked minimal next production proposal must
wait for1/2. Tentative candidate scopes are unchanged-layout/geometry suppression and
less tuple/ledger churn on qualified ready legacy painting; overlapping-row preservation
is a more architectural alternative requiring primary settlement of semantics, tests,
memory/ownership and fallback tradeoffs. No implementation is proposed as approved.

No FPS, client latency, actual repetition pattern/path, fallback trigger, GC bottleneck,
leak or native smoothness acceptance is established. Post-GC retention when measured
will still not be exact native memory/leak proof. Old denied independent executable
verification stays NOT RUN. No native checks/asks, dependencies, Git mutations, installs,
source changes or architecture implementation occurred. Next gate after future complete
freeze remains independent STATIC review, then PRIMARY data/identity review/acceptance.
