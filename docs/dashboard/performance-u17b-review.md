# U17b — Independent review and primary gates

## First full independent STATIC review2026-11-22

Verifier `ses_dfecb9b18ffe7sH3n2mR75sxOs`: **COMPLETE / CHANGES REQUIRED — F1–F4 block
acceptance**. Complete nine-target79897byte diff, full new runner and relevant source/contract/
amendment context reviewed. SHA2560759a3caa0ccd8afe77213a86c055bebe69959617e8d8398ddb5132559585114,
identities at ignored artifacts/u17b-comparison/review-target-hashes.json. Actual183path prewriter
tree, NOTHEAD-only; PRIMARYfreeze184inventory/9preimages/172untouched+2primaryamended protected/
HEAD06ee43e emptyindex. Independent review uses these as attributed PRIMARYevidence, not hashes
executed by reviewer. No writer/check job active at findings handoff.

Initial review dispatch hit a service usage limit before results. User said Continue; same
reviewer resumed read-only and completed. This was a capacity interruption, not permission
denial bypass. Independent execution/reproduction/hash/comparison/Git remain **NOT RUN** after
prior role denial; no retry/bypass/reattribution. Reviewer dedicated reads only, no edits.

### F1 — Medium: Row callback aliases poison retained expansion

ViewModel prepare passes retained `g` into Row then retains it as candidate.expanded. V.Row
returns references through row.skill/concentrationValue/gear.tool.value. Wrapper retaining Row
result/input can mutate source-payload aliases; later-time preparation consumes them without
source miss and changes observed display/sort/attention/provenance despite unchanged Storage.
Current callback test edits only text. Fix isolate callback-facing expanded graphs from private
retained expansion; reject input/returned payload mutations across changed-time prep/hot reuse.

### F2 — Medium: unavoidable metadata defeats near-budget admission

candidate.cost <=budget test ignores1024fixed reserve. Candidate in(budget-1024,budget] enters
eviction; after final entry removed it still cannot fit, remove(1) dereferences missing entry,
failing entire build. Fix eligibility includes unavoidable reserve or safely bypass impossible
admission. Empty/populated caches exactfit/justover tests; every row still renders.

### F3 — Medium: final selection accounting resumes over newer owner

completeSelection displayCost(selection.key) may reenter under existing tested accounting-
callback model. No alive check afterward before assigning selection/units. Newer build may
complete, then old continuation overwrites newerselection/doublecharges accounting; later
alive rejection is too late. Fix post-accounting owner/db/revision validation immediately before
mutation; phase-targeted regression asserts newer selection identity/units/next actualhot hit.

### F4 — Medium: build clock reentry invalidates newer pending job

Dashboard calls collector:Now inline as NewBuildJob argument before checking owner again.
Clock starts newer Refresh leaving replacement pending; retiredouter still constructs cachedjob,
rotates shared cacheepoch and invalidates replacement. Cancelling old does not restore epoch.
Capture time separately, verify preparation ownership/context before constructor. Regression
must leave replacement PENDING then prove it completes and next hot rebuild works.

## Policy / unaffected evidence

Approved read-mostly passive policy honored; findings do not require restored per-property
audits. Exact old-test adaptations/onecase fakeclock appear within contract. Writerall17PASS
not independent execution or PRIMARYacceptance. Platform review N/A purelocalLuaUI/tests/docs.
No native FPS/install/Git/publication acceptance. Prior first-stage native performance failure
retained; U17a functionalfeedback accepted, overall smoothness unmet. All new work localuncommitted.

## Correction gate

PRIMARY persists findings before samewriter pieces7–9: actualREDs, exactscopefixes, all17/
reprofile/proofs/ninehashfreeze, FULLindependent re-review then PRIMARYvalidation/acceptance.
No PRIMARYruntime/test edits. First candidate hashes/diff/commands/profiles remain history,
not final candidate evidence after fixes.

## Second FULLindependent STATIC review2026-11-22

Same verifier `ses_dfecb9b18ffe7sH3n2mR75sxOs`: **COMPLETE / PASS — FULLSTATIC, no remaining
findings**. Entire corrected NINEtarget88231byte diff/full76case corpus/relevant source and
contract reviewed, NOTfourhunks-only. Actual original183path base+SelfTests amendment; new
identities at artifacts/u17b-comparison/correction1/review-target-hashes.json. Full diff
SHA2560c4491db1d64468c01373bc348911a667694ae9ba2e61dc9dcdfb4ea06806fa9. PRIMARY attributed
185inventory/ninepreimages/heademptyindex freeze. Reviewer no commands/hash/Git verification.

F1 callback-facing expanded/metadata inputs isolated per preparation; F2fixedreserve eligibility
and empty-safe admission; F3owner revalidation afterfinalselection accounting; F4separate clock/
owner/context beforeconstructor: all statically resolved. New regression sequences address
actual flaws. Bounds/iterator/detachedoutputs/qualifiedtimer/strictaction/oldmanifest comply;
docs distinguish local measurements/primingcost from native FPS. No remaining static blockers.

Independent executable/repro/hash/comparison/Git **NOT RUN**; no retry/bypass/reattribution.
Writer17PASS/profiling remains writer evidence. Platform N/A. No native performance/install/
publication acceptance. Next PRIMARY separate17serial/proofs/actualsourceprofile/post-review
freeze and local acceptance decision. No source changes after this review expected.

## PRIMARY checks and local acceptance2026-11-22

**LOCALLY ACCEPTED — build0.2.0-mvp+u17b.1.** PRIMARYinspected newrunner IO/entrypoints and
ran exact17commands serially after fullstaticPASS on exact nine reviewed hashes. New76groups/
4325624assertions, allold38/106/29/25/Cooking/R04/R03/61/P03/P02/P01,512/all19/744K6/565K7,
23/Python/whitespace PASS. Independent execution remainsNOTRUN, not reattributed from primary.
Full logs/commands at artifacts/u17b-comparison/primary-final/results.json.

PRIMARYall185hashes before/after17+profile exact; nineimmutablepreimages, full88231diff and
reviewed9identities exact. WholeStorage additive, wholeViewModel cacheblock+signature/dispatch,
wholeDashboard FIVEscopedregions reversals PASS; strict existing APIs/guards/painter/actions/
continuity/refresh/handoff/R04 preserved. Entireoldtest reconstruction exact via ONEcaseclockline,
THREEtimerpredicates/TWOmarkers only. READMEhistory/scopedreversal/TASKS ALLU17aolder PASS.
Proof at primary-final/preservation.json; no primarysource/testfixes/Gitmutations.

PRIMARYseparate actual-source vs originalpreimage180barepaired timings/10GCstoppedallocations/
2evictionsamples, no instrumentation or experimentalcontrols in timedbody. Full reproducible
program/data/ranges in primary-final/profile.lua/profile-results.json. Sixsavedroot/revision/
token graphs and allfreshness inputs unchanged. Local96medianms old→new:prime289→384,
hot289→44,changed289→118,reopen371→137,Refresh416→163,timer66→36. Prime allocated≈39974→
59311KiB;hot39975→3445;changed39974→17315;timer4008→214. Negative retaineddeltas maycollect
setupgarbage; deterministicaccounting notexactheap/globalcap. NativeGPU/widget/clientFPS NOT
measured; cold/warmwheelranges overlap, no systematic wheelgain claimed. Firstfill costhigher.

Qualified timers now0Active/Read/sourcecopies, hotviews0expansion/Row, ordinarymovement performs
nocachework and retains same widgetcounts/budgets. Additional inputclones ONLYpreparation.
Fullrefresh/handoff/direct/repair audits, latersecondageprep, coldwidget/idleguards remain.
No writer/checkjob. Nativeordinaryuse/performancefeedback pending; no repeatacceptedchecks/
marker/dump/installcopy/Git/guides. Localfallback06ee43enotpushed/newworkuncommitted unchanged.

Finalinventory check initially stopped because unrelated unassigned proposal note
`docs/references/agent-skill-efficiency-review.md` appeared alongside the185baseline paths.
PRIMARY read it, left it untouched and recorded it separately; no activequeue/gates/source
change inferred. Finalinventory186, with all185baseline hashes protected exceptfour explicitly
owned PRIMARYacceptancedocs and nine reviewed targets unchanged. This is not a U17b source
finding or authorization for document/agent maintenance.
