# Lua cleanup — retained lessons

The L02 lint/format cleanup is complete. Current checks/configuration are described in
[Lua tooling](lua-tooling.md); unfinished test redesign is in [PLAN](../../PLAN.md).

- A formatting cleanup must not silently change numeric, nil/false, callback, vararg or
  table-ownership semantics. Review substantive code independently of cosmetic diffs.
- Minimal fixture setup and focused assertions matter more than assertion totals.
- Passing lint/style is not runtime, native API or performance evidence.
- Intermittent standalone display-cache Lua SIGSEGV occurred against both current and
  previously accepted sources. Cause remains unknown and investigation is explicitly
  deferred; do not retry into green or infer a production addon fix.

No active cleanup queue, source freeze or historical validation-manifest obligation remains.
