# CraftArmy

A World of Warcraft **Retail** addon for managing crafting alts and their profession
progress in one dashboard.

Source repository: [Arbixal/craftarmy](https://github.com/Arbixal/craftarmy).

## Features

- Saved character and profession snapshots, with no fixed character cap.
- Profession skill, equipment, enchantment status, Moxie, Knowledge and Concentration
  where applicable.
- Profession, active/archive and attention filters, sortable columns, current-character
  priority and scrollbar navigation.
- Distinct observed and estimated Concentration portions. Estimates are approximate;
  sorting and attention filters use observed values, not predictions.
- Native item tooltips, with additional diagnostics available on Shift-hover.
- Saved offline-alt views and an Inscription profession Details view.

### Supported professions

The dashboard covers Midnight's **Alchemy, Blacksmithing, Enchanting, Engineering,
Inscription, Jewelcrafting, Leatherworking and Tailoring**, plus **Herbalism, Mining,
Skinning, Cooking and Fishing**. Available fields vary by profession; genuinely
nonapplicable cells show `—`, while unknown data remains distinct from zero or absence.

## Installation and use

1. With WoW closed, back up existing CraftArmy SavedVariables before updating.
2. Copy `CraftArmy/` into `World of Warcraft/_retail_/Interface/AddOns/`.
3. Optionally install `CraftArmy_Diagnostics/` alongside it for the separate diagnostic
   harness. It is not a dependency of the main addon.
4. Open the dashboard with `/ca`; `/ca help` lists commands. Open your own supported
   profession normally to collect its data; `/ca scan` requests a guarded refresh.

See the [dashboard guide](docs/dashboard/README.md) for detailed behavior, commands and
update/recovery notes. Do not reset SavedVariables to refresh data.

## Limitations

- Retail only; Classic, older-expansion tracking and Archaeology are not supported.
- Offline characters show saved observations, not live inspection. Failed reads retain
  existing snapshots; missing information is not treated as confirmed absence.
- Concentration projections depend on saved observations and recharge metadata, and
  are not guaranteed forecasts. Dashboard scrolling performance is still being improved.
- Field coverage varies. Cooking and Fishing have no Moxie or Knowledge; Fishing is
  rod-only, and its permanent-enchant applicability is not yet established.
- Detailed specialization inspection is currently Inscription-only. Profession guides,
  shopping calculations and Auctionator export are planned, not implemented; Inscription
  is the intended first guide. CraftArmy does not automatically purchase or craft items.

## Development

The [validation runner guide](tools/README.md) explains side-effect-free check planning,
local prerequisites and isolated tooling regressions. Full-batch execution requires
explicit approval of its commands; local checks do not establish native client behavior
or performance.

Contributor references:

- [Project requirements](PLAN.md) and [current work](TASKS.md).
- [Contributor and agent instructions](AGENTS.md).
- [Dashboard documentation](docs/dashboard/README.md) and
  [diagnostic-addon documentation](docs/diagnostics/README.md).
- [Design proposals](docs/design.md) and [asset manifest](CraftArmy/Media/Icons/README.md).

## Project layout

| Path | Purpose |
| --- | --- |
| `CraftArmy/` | Main addon |
| `CraftArmy_Diagnostics/` | Independent diagnostic addon |
| `tests/`, `tools/` | Local fixtures, validation tooling and structural checks |
| `media/` | Preserved original branding assets |
| `docs/` | Module documentation, design and development records |
