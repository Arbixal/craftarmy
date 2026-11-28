# U17b.1 — user feedback, retained-view screenshot and next performance scope

## Status and attribution

User-native observations and a user-supplied screenshot received **2026-11-23**.
PRIMARY inspected the existing source read-only. No addon implementation, runtime
reproduction, new timing, deployment or broader acceptance is recorded here. Current
execution authority remains in [TASKS](../../TASKS.md); this report does not reopen U17b.

The screenshot is Image 1 in the conversation accompanying the user's report about
missing Concentration calculations and the current-character dot. Its visible content
is transcribed below; the original image was not copied into the repository. The user
identified the running delivery as **u17b.1** in the preceding feedback; the screenshot
itself does not display the loaded-code identifier.

## User-reported behavior

- u17b.1 loads correctly and shows existing data after being closed and loaded again.
  Exact UI-close/reopen versus reload/logout procedure was not specified.
- A performance hit remains when scrolling. No new FPS, latency measurement or comparative
  improvement was reported; overall scrolling smoothness remains unaccepted.
- On first load, history/refresh notices replace normal tooltips across characters.
  A refresh involving the current character restores normal tooltips globally.
- Follow-up: **Concentration calculations and the current-character dot also do not
  display until a refresh happens.** This is user evidence about the before/after behavior,
  not a measured projection-accuracy result or proof of refreshed offline observations.
- User requested preservation of this evidence while continuing toward performance
  improvements. No additional captures, repeated accepted checks or gameplay changes requested.

## Screenshot observations — before refresh only

Visible top status:

> Saved storage ready; showing retained snapshots. Open your profession for a normal refresh.

Visible row-hover tooltip:

> Previous saved values pending replacement (or refresh failed).
> Detailed freshness and gear tooltips are temporarily unavailable.

Visible footer:

> Previous saved view / last observed; native viewport unavailable; showing last observed values.
> Requested filters, View and order may not yet match these rows.

- The range indicator shows **Rows 1–12 of 47**, with All/Active selectors visible.
  This is the displayed result count, not proof of 47 characters or a storage cap.
- Saved profession values and observed Concentration bars are visible. Examples include
  71/1000, 522/1000 and full green 1000/1000 cells. No cyan estimated extension or
  approximate `~` total is visible in the shown rows; observed Concentration is not absent.
- No current-character dot is visible in the shown names. The screenshot alone does not
  establish which character is logged in or whether its row belongs in this visible range;
  the missing-dot-until-refresh claim comes from the user report above.
- Lifecycle action buttons are greyed out. No selection/destructive operation is reported.
- This single still image establishes neither scrolling speed nor post-refresh state,
  exact duration, combat state, cause of fallback or loss/corruption of saved data.

## PRIMARY static trace — explanation, not reproduced root cause

Pointers below describe the source inspected on this date; line numbers may move later.

1. `CraftArmy/Dashboard.lua:248–249, 594–655`: retained/publishing presentation uses a
   shared historical hover gate, not an independent per-character scan requirement.
   Its tooltip literal matches the screenshot exactly.
2. `Dashboard.lua:1498–1509, 1618–1623`: `nativeFallback` marks the native path disabled,
   migrates the existing pool toward the legacy viewport and calls `Retain` with the
   default **native viewport unavailable; showing last observed values** message.
   `DisplayStatus` adds the surrounding footer wording seen in the image.
   The message therefore points specifically at the fallback/retained path, rather
   than proving storage initialization or ordinary view building is still running.
3. `Dashboard.lua:2019–2027`: an `apiFailure` capability failure selects native fallback;
   ordinary data rejection has a different message. Multiple native checks share this
   failure marker, so the screenshot cannot identify the failing method/readback.
4. `Dashboard.lua:446–525, 1660–1677, 1743–1763`: retained-view demotion suppresses dot/
   estimated decorations unless qualified continuity owns them. The retained hover state
   and the user-reported missing estimates/dot are consistent with one shared fallback
   episode, not evidence that the underlying observed values have disappeared.
5. `CraftArmy/Commands.lua:434`, `Dashboard.lua:2957–2994`: collector notifications rebuild
   the view; successful publication clears retained state and paints normal interaction.
   This explains how a current-character refresh can restore hovers across saved alt rows
   without scanning those alts or making their observations fresh.
6. `Dashboard.lua:1822–2006, 2377–2386`: `nativeRepair` reconciles disabled native state into
   the **legacy** viewport/pool. It clears physical pending/unsafe flags but does not clear
   `disabled`. The inspected source has one `disabled=true` assignment and no re-enable
   assignment. A successful refresh/repair can therefore leave the dashboard using legacy
   scrolling for that UI instance; restored tooltips do not prove native scrolling resumed.
7. `Dashboard.lua:915–939, 2415–2494`: the legacy movement path reaches `Render`, unlike
   the recycled native movement path. Native-ready performance improvements cannot simply
   be assumed to cover a view that has fallen back. Its actual native/legacy cost shares
   and post-refresh path remain unmeasured in the client.

**Not established:** which client API/readback triggers fallback, whether startup timing,
layout callbacks or another native capability check is responsible, whether every opening
reproduces it, or how much scrolling cost it explains. Do not label a specific API defect
or promise an FPS gain from this trace. The earlier description of a possible generic
startup/rebuild issue is now narrowed by the screenshot, not a completed diagnosis.

## Proposed next performance work — investigation first, not an executable source queue

Performance remains ahead of guides. Preserve the recovery issue alongside it rather than
requiring a separate user testing round before continuing.

1. **Establish the path being optimized.** Trace first saved-data publication through native
   setup/reconciliation/fallback and subsequent refresh. Use isolated fixtures with realistic
   native callback/readback semantics to expose an unsupported assumption if possible.
   Cover genuine capability failure and healthy callbacks separately; do not force a pass
   by removing fallback or treating invalid data as usable. Do not assume refresh restores
   the native path. A mock reproduction is not target-client API proof.
2. **Profile the remaining scrolling paths on current source.** Compare ready native,
   ready legacy/fallback and retained movement, cold entering rows, warm reverse movement,
   wheel coalescing/drag and idle frame work. Separate call counts, CPU and allocations;
   preserve no-op warm movement. Historical pre-U17a/U17b numbers are rationale, not a new
   baseline. No full suite or previously denied check is authorized by this proposal.
3. **Choose the smallest justified optimization.** Candidates are cold widget/style/layout
   rebinding, idle guard/allocation work and fallback full-row rendering. Lazy tooltip
   construction remains a separate build/hover opportunity, not an assumed scrolling fix.
   Resolve whether fallback is masking native improvements before adding more model caches.
4. **Prepare the settled implementation contract, then obtain scope approval.** Specify
   ownership/files, old-test adaptation boundaries, full required local regression/stress
   coverage and operation-count targets; use one implementer only after the queue is
   executable. Independent verification, PRIMARY acceptance and focused ordinary-use native
   feedback remain separate gates. No new installation, diagnostics or repeat accepted
   profession/Cooking/refresh checks follow automatically.

Saved observations, storage/write/destructive-action safety, unknown versus absence/N/A,
current-GUID identity, observed versus estimated Concentration and observed-only attention/
sorting remain strict. Approximate display freshness is not a reason for repeated whole-data
audits around every passive widget property. Do not weaken persistent-data safety, remove
features or add manual garbage collection to obtain a favorable local timing.

References: [current tasks](../../TASKS.md),
[existing phase profile and its limitations](performance-profile-2026-11-21.md),
[U17b contract](performance-u17b-contract.md),
[U17b review](performance-u17b-review.md).
