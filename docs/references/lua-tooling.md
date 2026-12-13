# Lua tooling

Lua5.1 is the target. Current configuration:

- `.luacheckrc`: addon globals and maintained project lint policy.
- `.stylua.toml` / `.styluaignore`: Lua5.1 formatting and vendor exclusion.
- `.luarc.json`: editor Lua runtime/workspace settings.

Required checks: `luacheck ./` and `stylua --check ./`.
Use the [maintained runner](../../tools/README.md) for affected/full validation.
Pinned third-party LuaUnit is development-only; retain its integrity/provenance/license
without bulk formatting vendor code.

The original L01 setup and L02 cleanup are complete. Their exact setup-pattern counts,
configuration-byte freezes and checkpoint manifests are not current policy. Test real
discovery/ownership/selection/refusal behavior, not an immutable spelling of configuration.
No language-server installation or diagnostics are implied by editor configuration.
Report missing tools rather than installing them without approval.
