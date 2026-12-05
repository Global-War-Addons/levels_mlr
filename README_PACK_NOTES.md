# Пак MLR: заметки о сборке

Дата: 2026-12-05. Пак `levels_mlr` 0.1.0, `save_compat = 1`. Источник мира — JSGME-пак
`GlobalWar_addons\MLR_pack_levels` (`Инструкция.txt`: Global War 0.5.2 + патч от 05.04.2026).

## 1. Что сделано

- Пак оформлен как аддон `type = location`: `addon.ltx` (`id = levels_mlr`, `game = Global-War-Dev`),
  карточка `catalog\`, README, `README.EN.md`, workflows каталога.
- Строки названия и описания пака:
  `gamedata\configs\text\rus\st_level_pack_levels_mlr.xml`, `...\eng\st_level_pack_levels_mlr.xml`.
- Git-структура: по репозиторию на каждый уровень и на `textures` в группе
  `gitlab.com:great-war/level_packs/mlr_pack_levels`, в каждом `.gitattributes` с LFS-правилами.

## 2. Состав мира

18 уровней: `mlr_escape`, `mlr_garbage`, `mlr_rostok`, `mlr_stancia` (собственно MLR) и 14 классических
(`k00_marsh`, `k02_trucks_cemetery`, `l03_agroprom`, `l04_darkvalley`, `l07_military`, `l08_yantar`,
`l11_hospital`, `l11_pripyat`, `l12u_control_monolith`, `l12u_sarcofag`, `l13_generators`, `predban`,
`y04_pole`, `zaton`).

В `gamedata\`: `spawns\all.spawn`, `levels\`, `meshes\`, `textures\`, `configs\` (520 файлов),
`scripts\` (5 файлов).

## 3. Что осталось (контракт `gw-site\src\content\docs\wiki\addons\location_packs.md`)

Обязательные файлы, которых в паке нет:

| Файл | Что делать |
|---|---|
| `configs\misc\simulations\default_custom.ltx` | положить пустым с комментарием (данные редактора фракций) |
| `configs\misc\simulation_objects_props_custom.ltx` | то же |
| `configs\creatures\game_relations_custom.ltx` | то же |
| `configs\misc\level_pack\level_links.ltx` | связи уровней из графа `all.spawn` |
| `scripts\gw_location_pack_data.script` | таблицы уровней пака (шаблон — скрипт базы) |
| `configs\plugins\new_game_start_locations\*` | сейчас 2 файла из 46, нужен набор имён базы |

Желательные: `configs\misc\smart_names.ltx`, `configs\settings\allowed_respawn.ltx`,
`configs\plugins\faction_quick_travel.ltx`, `configs\misc\task_manager.ltx`, `game_story_ids.ltx`,
`game_spawn_story_ids.ltx`.

Дрейф относительно базы (пак заменяет файлы целиком, поэтому пропавшие строки базы не видны в игре):
в `st_sim_script_to_text.xml` потеряно 31 строка, в `st_smart_names_gar.xml` — 23, в `st_land_names.xml` — 22,
в `st_smart_names_aes2.xml` и `st_levels.xml` — по 14, плюс мелкие пропуски в остальных XML.
Нужно вернуть строки базы, которые не относятся к уровням, отсутствующим в мире MLR.

## 4. Проверка в игре

```bat
xrEngine.exe -addon_dir "E:\games\stalker\stalker_utils\GlobalWar_addons\addons_level_packs_gwd" -level_pack levels_mlr
```

1. `level_pack_list` → `(active) 'levels_mlr' 0.1.0, save_compat 1`;
2. в логе нет `~ [level_pack] 'levels_mlr' does not ship ...`;
3. новая игра, выбор группировки, загрузка уровня без `Can't create entity`;
4. ПДА: глобальная карта, названия уровней и смартов;
5. сейв, смена пака на `core`, загрузка сейва пака.
