# Локации MLR (пак локаций `levels_mlr`)

Пак локаций для GlobalWar. Он заменяет мир игры миром MLR: 18 уровней, свой `all.spawn` со встроенным
графом и своя симуляция. Пак — аддон `type = location`, провайдер слота `world`: его `gamedata\`
накладывается, только пока пак активен. Мир базы остаётся нетронутым.

## Уровни

- MLR-версии: `mlr_escape`, `mlr_garbage`, `mlr_rostok`, `mlr_stancia`;
- классические: `k00_marsh`, `k02_trucks_cemetery`, `l03_agroprom`, `l04_darkvalley`, `l07_military`,
  `l08_yantar`, `l11_hospital`, `l11_pripyat`, `l12u_control_monolith`, `l12u_sarcofag`, `l13_generators`,
  `predban`, `y04_pole`, `zaton`.

## Установка

Пак ставится как обычный аддон: папка с `addon.ltx` в `GlobalWar\addons\`. Для разработки папку можно
подключить с места ключом `-addon_dir` (движок ищет аддоны на один уровень вглубь):

```bat
xrEngine.exe -addon_dir "E:\games\stalker\stalker_utils\GlobalWar_addons\addons_level_packs_gwd" -level_pack levels_mlr
```

## Как включить пак

- Ключ запуска `-level_pack levels_mlr` (или `-slot world=levels_mlr`).
- В главном меню без игры — консоль `level_pack_switch levels_mlr`. Выбор сохраняется в `g_level_pack`
  (`appdata\user.ltx`).
- Вернуть мир игры: `slot_select world core`.
- Проверка: консоль `level_pack_list` должна показать `(active) 'levels_mlr' 0.1.0, save_compat 1`.

В паке нужна новая игра. Сейв помнит свой пак: сейв встроенного мира загрузится на встроенном мире,
сейв этого пака — на этом паке.

## Раскладка

```
MLR_pack_levels_Dev\
  addon.ltx                   манифест: [addon] + [location] (save_compat, name, description)
  README.md                   этот файл
  README.EN.md                English version
  README_PACK_NOTES.md        заметки о сборке пака
  catalog\                    карточка в каталоге аддонов (в пакет игрока не входит)
  .github\, bump.sh           публикация релизов (workflow каталога)
  gamedata\                   весь мир пака; накладывается, только пока пак активен
    spawns\all.spawn          спавн мира MLR со встроенным графом (18 уровней)
    levels\<уровень>\         уровни (git-сабмодули)
    configs\...               конфиги мира пака
    textures\, meshes\        текстуры и модели (textures - git-сабмодуль)
```

`gamedata\` — git-репозиторий с сабмодулями (`gitlab.com:great-war/level_packs/mlr_pack_levels`).
Служебные `.git` движок не монтирует: у них атрибут «скрытый».

## Сейвы

`save_compat = 1`. Если пересобрать `all.spawn` или уровни так, что старые сейвы ломаются, поднимите
`save_compat` в `addon.ltx`.

## Публикация коммитов

Пак — это несколько репозиториев: уровни и `textures` (`gamedata\levels\*`, `gamedata\textures`, GitLab
`great-war/level_packs/mlr_pack_levels`), `gamedata` (GitLab) и корень пака (`addon.ltx`, `catalog\`, `.github\`,
GitHub `Global-War-Addons/levels_mlr`). Отправка коммитов по всем сразу (Windows: Git Bash):

```bash
bash .github/push.sh           # сабмодули -> gamedata -> корень (корень уходит без сабмодулей)
bash .github/push.sh --check   # только проверить, что уже отправлено и что осталось
```
