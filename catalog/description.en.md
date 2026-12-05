# MLR locations (`levels_mlr`)

A location pack for GlobalWar. It replaces the game world with the MLR world: 18 levels, its own `all.spawn`
with the embedded game graph and its own simulation. The pack is a `type = location` addon: its files are
mounted only while the pack is active, the base world stays untouched.

## Levels

`mlr_escape`, `mlr_garbage`, `mlr_rostok`, `mlr_stancia`, `k00_marsh`, `k02_trucks_cemetery`, `l03_agroprom`,
`l04_darkvalley`, `l07_military`, `l08_yantar`, `l11_hospital`, `l11_pripyat`, `l12u_control_monolith`,
`l12u_sarcofag`, `l13_generators`, `predban`, `y04_pole`, `zaton`.

## Installation

The pack installs like any addon: the folder with `addon.ltx` into `GlobalWar\addons\`, or from the catalog
via the launcher.

## Enabling the pack

- Launch key `-level_pack levels_mlr` (or `-slot world=levels_mlr`).
- From the main menu, without a game: console `level_pack_switch levels_mlr`. The choice is saved in `g_level_pack`.
- To return the game world: `slot_select world core`.
- Check: the console `level_pack_list` must show `(active) 'levels_mlr' 0.1.0, save_compat 1`.

## Saves

A new game is required in the pack. A save remembers its own pack: a save of the built-in world loads on the
built-in world, a save of this pack loads on this pack. When `all.spawn` or the levels are rebuilt, `save_compat`
is raised and old saves do not load.
