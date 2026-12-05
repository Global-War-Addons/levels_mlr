# Локации MLR (`levels_mlr`)

Пак локаций для GlobalWar. Он заменяет мир игры на мир MLR: 18 уровней, свой `all.spawn` со встроенным
графом и своя симуляция. Пак — аддон `type = location`: его файлы подключаются, только пока пак выбран,
мир базы остаётся нетронутым.

## Уровни

`mlr_escape`, `mlr_garbage`, `mlr_rostok`, `mlr_stancia`, `k00_marsh`, `k02_trucks_cemetery`, `l03_agroprom`,
`l04_darkvalley`, `l07_military`, `l08_yantar`, `l11_hospital`, `l11_pripyat`, `l12u_control_monolith`,
`l12u_sarcofag`, `l13_generators`, `predban`, `y04_pole`, `zaton`.

## Установка

Пак ставится как обычный аддон: папка с `addon.ltx` в `GlobalWar\addons\`, либо установка из каталога
через лаунчер.

## Как включить пак

- Ключ запуска `-level_pack levels_mlr` (или `-slot world=levels_mlr`).
- В главном меню без игры — консоль `level_pack_switch levels_mlr`. Выбор сохраняется в `g_level_pack`.
- Вернуть мир игры: `slot_select world core`.
- Проверка: консоль `level_pack_list` должна показать `(active) 'levels_mlr' 0.1.0, save_compat 1`.

## Сейвы

В паке нужна новая игра. Сейв помнит свой пак: сейв встроенного мира загрузится на встроенном мире, сейв
этого пака — на этом паке. При пересборке `all.spawn` или уровней `save_compat` поднимается, старые сейвы
не загрузятся.
