# U16b — Independent review and acceptance evidence

## Initial full review —2026-11-20

Verifier `ses_e0d090be5ffebV7zMDwmGouoeY`: **CHANGES REQUIRED**, finding U16b-F2 below.
Full eight-section contract/F1 clarification and chronology, complete863-line actual diff,
all578newrunner lines and surrounding runtime inspected. Independent commands/hash/Git/
reconstruction/end-freeze remain NOT RUN after prior denial; no retry/bypass/reattribution.
No edits/children. Platform/.NET/React/deployment N/A.

Base is accepted uncommitted U16a, four immutable preimages, not HEAD or initial21group U16b.
Initial F1 delivery:51417bytes SHA256
`38f11aa3d9907ea8f9a6491674efae67b46bf1a55e8ed3429d61199f35cd34ff`, under ignored
`artifacts/u16b-comparison/delivery.diff`; supplied identities not independently recomputed.
Dashboard `863e913839e16a8110e5344a3959ee36d8898f5c0b8dd967778f01c55909164d`.
Scope Dashboard, README, dashboard README prefix, two refresh marker literals and new
tests/render_diff.lua. Checkpointcfb72b5 already pushed; this work remains local/uncommitted.

F1 correction correctly precedes ledger mutation with entry ownership checks. Bounds,
tuple/function identity, aliases and normal/wrapped fallback conform; no functional legacy
test weakening. Smaller mock assertion totals agree with fewer actual SetText calls.

## U16b-F2 — medium — lifecycle continuation can stale a newer ledger

Static locations at initial F1 delivery: Dashboard.lua395–405,491–515,1552–1565.
DropCompleted clears old ledger, invokes row.Hide; that callback can finish a new refresh/
publication with a newer successful ledger, then older Hide resumes and physically hides
the row. No lifecycle-return epoch invalidation follows. The next ready scroll may elide
Show using the newer still-matching ledger, leaving the row hidden. Equivalent retention/
demotion and post-Render-body error cleanup boundaries exist. Existing continuation tests
covered Render bodies/wrappers, not these lifecycle completions.

Reviewer reproduction was NOT EXECUTED. Recommendation: owner-preserving epoch invalidation
around lifecycle/error-cleanup native continuations, not clearing newer ledger objects;
new rejecting regressions must demonstrate next-scroll restoration. F2 blocks acceptance.

Writer14commands/primary initial comparisons were separately reported PASS, not independent
execution and not evidence invalidating this finding. Native smoothness remains unaccepted.
PRIMARY reproduction, scoped correction and subsequent review/checks are recorded in TASKS.

PRIMARY read-only reproduction CONFIRMED: newer ledger object survives DropCompleted, but
old Hide leaves row hidden and the following actual ScrollTo(1) still fails to show it.
Scoped lifecycle/opaque-dispatch epoch correction and new rejecting coverage authorized in
contract; no primary code edits. Independent static acceptance remains blocked pending fix/
full re-review. Reviewer execution is still NOT RUN; primary repro not reattributed.

## Full F2 re-review —2026-11-20

Same verifier re-read the entire amended contract/chronology, complete1050-line current
delivery diff, all732newrunner lines and surrounding runtime, not merely the correction.
**STATIC PASS — F1/F2 resolved, no remaining confirmed findings.** Overall acceptance
remains INCOMPLETE solely for unavailable independent execution/comparison after denial.

Current packet `artifacts/u16b-comparison/delivery-f2.diff`:61859bytes, SHA256
`1f23091dea9cab763c72002104d33981c90353de85433e53d581387463658fff`.
Five identities in `delivery-f2-hashes.json`; Dashboard
`32fbbe4ebfd5a9ee8facb8071892923692c36baee2ef4958722abde03cdfc6ea`, runner
`69d6d3442190c9dde4795d0f0b27adcac0876381e14e670c906e1b90591b6d64`.
Reported identities not independently recomputed. Older F1 packet remains preserved history.

F1 ownership check precedes entry mutations. F2 private lifecycle wrappers advance epoch
after normal/error returns without clearing newer ledger objects; production cleanup captures
wrapped functions, non-Render dispatch bookkeeping covers opaque bypasses. Argument/result
arity and error identity are preserved. New tests assert actual hidden physical state and
next production scroll restoration for lifecycle/demotion/error/scheduler/opaque continuations,
including newer queues/pending jobs. Aliases/bounds/failed writes/fallback/full refresh safety
remain intact; no legacy functional coverage weakening found.

Independent commands/reproduction/hash/protected/Git/ending freeze are NOT RUN, no retry or
bypass. PRIMARY original reproduction and comparisons/writer14PASS are separately attributed.
PRIMARY final14execution/profile/ending freeze pending at this review persistence. Native
smoothness and complete prepared-render objective remain unaccepted; no Git/install authority.

## Separately attributed PRIMARY acceptance —2026-11-20

All14final serial commands PASS on five reviewed F2 hashes: new29/3184956 plus U16a25,
Cooking12,R04nine,R03thirty-one,refresh61,P01–P03,legacy512/all19/K6=744/K7=565,diagnostics23,
bothPython102Markdown/571links/8diagnostic hashes and whitespace. Full stdout/results retained
in ignored `artifacts/u16b-comparison/primary-final-*`. Aggregate widget-mock assertions vary
with actual setter calls; old functional tests/cases/workloads are unchanged.

Original benchmark byte-unchanged, serial same-host private subprocesses: U16a baseline loads
only Dashboard from approved preimage; no disk source swaps. Unwrapped48row five-wheel CPU
69.150→42.952ms;96row74.650→43.158ms. Native-method instrumentation in new tests (without
wrapping Render) shows10223→2685widgetcalls and20721→5645checks, still0ActiveRead. Original
TRACE does wrap Render and intentionally bypasses setter elision, so is not an optimized
operation count. Savedroot/fresh/row/token/wrapper proofs PASS. Timing is single-run host/
mocks only, not native latency or a stable distribution. Protocol/full logs/hashes in
`primary-profile-results.json`. Post-doc frozen-target/protected/Git proof recorded in TASKS.

Scoped local acceptance granted; independent executable verification remains NOT RUN and
native U16b smoothness unverified. Next only ordinary wheel/drag feedback. No new Git,
installation, native diagnostic procedures or accepted refresh/profession/Cooking retests.
