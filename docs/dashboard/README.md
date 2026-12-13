# CraftArmy dashboard

Retail/Midnight snapshot dashboard for eight crafting professions, Herbalism, Mining,
Skinning, Cooking and Fishing. Dashboard milestone and focused refresh/startup corrections
are accepted. Performance is sufficient for now. Guides remain unbuilt.
Requirements/remaining outcomes: [PLAN](../../PLAN.md); active assignments: [TASKS](../../TASKS.md).

## Commands

| Command | Purpose |
| --- | --- |
| `/ca` | Toggle dashboard using saved observations. |
| `/ca help` | Current command help. |
| `/ca scan` | Scan own ready supported Midnight profession; never an offline alt. |
| `/ca storage status` | Opening/migration state and scheduler. |
| `/ca storage cancel` | Cancel pending initialization, keep original saved root/writes disabled. |
| `/ca storage retry` | Explicit retry when not already running/ready; no automatic retry loop. |
| `/ca knowledgecapture [status\|cancel]` | Explicit bounded read-only specialization evidence; any event retires it before normal processing. |
| `/ca knowledgecheck` | Provisional read-only Inscription evidence, out of combat. |
| `/ca selftest [cancel]` | Frame-stepped injected fixtures, not target-client API/performance proof. |

Selftests still ship today; separating production test-only code is unfinished work under D13.
For development use the [maintained validation runner](../../tools/README.md), not obsolete
whole-task dashboard/probe metadata snapshot scripts.

## Normal use and display

- Open each character's own profession normally to collect; never inspect offline alts live.
  Closed/linked/unready/combat failures retain coherent last-known fields rather than reset.
- Filter Profession, Active/Archived and Attention; sort by headings. Filtering precedes
  current-GUID grouping. Current-player dot/grouping is not name identity or sticky rows.
- One compact row per profession, separate Name/Realm, class color when observed. Skill is
  observed base skill/cap, not equipment/racial modifier. Unknown cap stays `?`.
- Gear order Accessory1→Accessory2→Tool where applicable; Fishing has rod only, its hat is
  ordinary Head equipment. Rarity, reagent quality badge, positive enchant badge and intrinsic
  Tool stat letter are different evidence. Known older-expansion gear is red; unknown is not.
- Normal gear hover preserves native/third-party content; Shift shows diagnostics/provenance.
  Unavailable links clear stale item tooltips. Other hovers remain concise and truthful.
- Observed Concentration blue, approximate gain cyan, observed-full green. Predicted values
  never persist or affect sorting/attention. Default attention is observed≥90%verified cap;
  Moxie strictly>600. No sounds/popups or visible Concentration/Skill/Moxie `!`.
- Cooking/Fishing Moxie/Concentration/Knowledge N/A. Below-cap Skill filter still applies.
  Missing-enchant warns only on eligible Tool confirmed absence (including qualified last
  observation). Cooking/gathering eligible; Fishing pending, warning disabled.
- Native-order Knowledge bars show full tree purchased/capacity, Unspent separate. Full
  names/hierarchy on hover; raw/schema diagnostics on Shift. Zero alone is not locked.
- Profession click opens existing Inscription Details: explicit bounded read-only capture,
  saved offline view, independent timestamp, coherent old report on failure. Descriptions/
  requirements are not learned/usable recipe proof. Broader Details redesign remains deferred.

Browsing/filter/sort/hover does not acquire or write snapshots. Archive/Delete require scoped
selection/confirmation; transient roster absence never auto-unlearns. Relearning starts a
new observed generation, not inherited progress.

## Storage, installation and rollback

Production folder is `CraftArmy`; SavedVariables is **CraftArmyDB**. Diagnostics and GuideProbe
are separate development folders/data boundaries, not production dependencies.
TOC Interface120107, addon version0.2.0-mvp. Actual loaded source/build comes from current
files/status diagnostics, not old documentation delivery markers.

Before a user-approved manual update/migration, exit WoW and back up relevant addon files
and SavedVariables while the client is not writing them. Copy only approved addon folders
into the Retail AddOns directory. Do not delete/reset WTF, other-addon data or existing
CraftArmy observations to recover from a load/validation problem.

Schema2 shares immutable definitions and keeps independently timed personal generations.
Opening/migration is incremental with writes gated until complete. Errors/cancellation retain
the original root; no reset/eviction/forced rescan or fixed character/account-size ceiling.
Older schema1-only addon rollback needs its matching pre-upgrade saved-data backup; never
relabel schema2 as1or allow older code to write unsupported data.

Detailed [schema](schema.md), [storage invariants](storage-s01-contract.md),
[startup recovery](startup-u22-contract.md) and
[runtime safeguards](../references/validation-and-recovery.md).

## Runtime and evidence limits

Read-mostly display caches are bounded independently of account membership. Native scrolling
recycles16rich rows/at most12whole visible rows; warm moves avoid account expansion/sort.
Unsupported/native-failed paths use guarded legacy fallback with physical containment.
Ordinary pending refresh retains qualified coherent dot/estimate presentation without lending
old cyan over new observations. Qualified completed-native startup failure arms one next-frame
saved-view rebuild; native stays retired, no acquisition/write/retry loop. “Automatic” is
not immediate first-paint or measured latency.

Batching permits≤16bounded Steps while observed elapsed<2ms between units; clockless oneStep,
possible indivisible-unit overshoot. Local mocks/counters are not native FPS/serialization/API
proof. Complete historical client fixture suite remains INCOMPLETE87/149; all-rank Knowledge
costs and quantified estimate accuracy remain unverified, not repeat-test prerequisites.
Fishing enchant applicability and authoritative roster absence remain open.

See [evidence summary](evidence.md), [gathering facts](gathering-native-evidence.md) and
[Q03](../questions/Q03.md). Old completed contracts/review/checkpoint narratives live in Git,
not a standing task queue. Installation/gameplay/Git publication need their own approval.
