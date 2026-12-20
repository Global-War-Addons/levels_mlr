# MLR locations (location pack `levels_mlr`)

A location pack for GlobalWar. It replaces the game world with the MLR world: 18 levels, its own `all.spawn`
with the embedded game graph and its own simulation. The pack is a `type = location` addon, a provider of the
`world` slot: its `gamedata\` is mounted only while the pack is active. The base world stays untouched.

## Levels

- MLR versions: `mlr_escape`, `mlr_garbage`, `mlr_rostok`, `mlr_stancia`;
- classic: `k00_marsh`, `k02_trucks_cemetery`, `l03_agroprom`, `l04_darkvalley`, `l07_military`, `l08_yantar`,
  `l11_hospital`, `l11_pripyat`, `l12u_control_monolith`, `l12u_sarcofag`, `l13_generators`, `predban`,
  `y04_pole`, `zaton`.

## Installation

The pack installs like any addon: the folder with `addon.ltx` into `GlobalWar\addons\`. For development the
folder can be attached in place with the `-addon_dir` key (the engine looks for addons one level deep):

```bat
xrEngine.exe -addon_dir "E:\games\stalker\stalker_utils\GlobalWar_addons\addons_level_packs_gwd" -level_pack levels_mlr
```

## Enabling the pack

- Launch key `-level_pack levels_mlr` (or `-slot world=levels_mlr`).
- From the main menu, without a game: console `level_pack_switch levels_mlr`. The choice is saved in
  `g_level_pack` (`appdata\user.ltx`).
- To return the game world: `slot_select world core`.
- Check: the console `level_pack_list` must show `(active) 'levels_mlr' 0.1.0, save_compat 1`.

A new game is required in the pack. A save remembers its own pack: a save of the built-in world loads on the
built-in world, a save of this pack loads on this pack.

## Layout

```
MLR_pack_levels_Dev\
  addon.ltx                   manifest: [addon] + [location] (save_compat, name, description)
  README.md                   this file in Russian
  README.EN.md                this file
  README_PACK_NOTES.md        notes about building the pack
  catalog\                    the card in the addon catalog (not a part of the game package)
  .github\, bump.sh           release publishing (the catalog workflows)
  gamedata\                   the whole world of the pack; mounted only while the pack is active
    spawns\all.spawn          the MLR world spawn with the embedded graph (18 levels)
    levels\<level>\           the levels (git submodules)
    configs\...               the world configs of the pack
    textures\, meshes\        textures and models (textures is a git submodule)
```

`gamedata\` is a git repository with submodules (`gitlab.com:great-war/level_packs/mlr_pack_levels`).
The engine does not mount the `.git` service files: they have the "hidden" attribute.

## Saves

`save_compat = 1`. If `all.spawn` or the levels are rebuilt so that old saves break, raise `save_compat`
in `addon.ltx`.

## Publishing the commits

The pack is several repositories: the levels and `textures` (`gamedata\levels\*`, `gamedata\textures`, GitLab
`great-war/level_packs/mlr_pack_levels`), `gamedata` (GitLab) and the root of the pack (`addon.ltx`, `catalog\`,
`.github\`, GitHub `Global-War-Addons/levels_mlr`). Sending the commits of all of them at once (Windows: Git Bash):

```bash
bash .github/push.sh           # submodules -> gamedata -> root (the root goes without submodules)
bash .github/push.sh --check   # only check what is already pushed and what is left
```
