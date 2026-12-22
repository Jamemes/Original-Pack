# Compatibility audit: Update_2 vs PAYDAY 2 250.1

Дата сверки: 2026-12-22.

## Источники

- Исходная база мода: ветка [`Update_2`](https://github.com/Jamemes/Original-Pack/tree/Update_2), дерево Git `5ca69c6b302998af9a1717e8a07fa0f765829398`.
- Эталон кода игры: [`steam-test1/Payday-2-LuaJIT-Complete`](https://github.com/steam-test1/Payday-2-LuaJIT-Complete), commit [`f5715bdb25303d18d08fe1d1a5e0f0d8b959fde6`](https://github.com/steam-test1/Payday-2-LuaJIT-Complete/commit/f5715bdb25303d18d08fe1d1a5e0f0d8b959fde6), сообщение коммита `250.1`, дата коммита 2026-12-19.

## Метод сравнения

Проверены все 35 Lua-файлов, находящихся в ветке `Update_2`, включая файлы, которые не подключены в `mod.txt`.

Сравнение выполнялось по именованным объявлениям вида `function Class:method(...)` или `function Class.method(...)`:
- совпадение засчитывается только при одинаковом классе/имени метода, одинаковом списке параметров и одинаковой последовательности Lua-токенов тела функции;
- пробелы, переводы строк и комментарии не учитываются;
- строки, идентификаторы, операторы и порядок выражений сохраняются;
- если метод с таким именем есть в игре, но его параметры или тело отличаются, он отмечен как изменённый;
- если метода с тем же именем нет в соответствующем файле игры, он отмечен как «не найден». Это не доказывает, что функциональность удалена: её могли перенести в другой класс или файл.

Сравнение — статическое, по декомпилированному Lua-коду. Запуск игры и runtime-тестирование не выполнялись.

## Общий результат

**Внимание:** цифры и списки в разделах ниже фиксируют исходное состояние ветки на момент аудита, до удаления дублирующих методов и переноса Black Market GUI. Текущие изменения после аудита перечислены в последнем разделе.

| Результат | Количество |
|---|---:|
| Lua-файлов в исходной ветке | 35 |
| Хуков в `mod.txt` | 31 |
| Объявлений именованных методов в этих Lua-файлах | 501 |
| Полностью идентичных методов | 171 |
| Методов с тем же именем, но изменённой сигнатурой и/или телом | 324 |
| Методов, не найденных под тем же именем в соответствующем файле игры | 6 |

Число 501 — количество объявлений, а не уникальных имён: повторное объявление метода считается отдельно.

## Функции, полностью совпадающие с игрой

Ниже перечислены только методы, у которых совпадают класс, имя, аргументы и тело.

### `lib/managers/blackmarketmanager.lua`

- `BlackMarketManager:got_new_drop`

### `lib/managers/chatmanager.lua`

- `ChatManager:init`
- `ChatManager:register_receiver`
- `ChatManager:unregister_receiver`
- `ChatManager:send_message`
- `ChatGui:set_leftbottom`
- `ChatGui:enabled`
- `ChatGui:set_enabled`
- `ChatGui:show`
- `ChatGui:set_channel_id`
- `ChatGui:esc_key_callback`
- `ChatGui:_layout_input_panel`
- `ChatGui:moved_scroll_bar`
- `ChatGui:mouse_released`
- `ChatGui:check_grab_scroll_panel`
- `ChatGui:check_grab_scroll_bar`
- `ChatGui:release_scroll_bar`
- `ChatGui:close_page`
- `ChatGui:blink`
- `ChatGui:set_blinking`
- `ChatGui:_animate_show_input`
- `ChatGui:_animate_hide_input`
- `ChatGui:_animate_input_bg`
- `ChatGui:set_output_alpha`

### `lib/managers/crimenetmanager.lua`

Класс `CrimeNetGui`:

- `make_fine_text`
- `make_color_text`
- `set_players_online`
- `_create_locations`
- `_add_location`
- `_get_contact_locations`
- `_get_random_location`
- `add_server_job`
- `_update_job_variable`
- `feed_server_timer`
- `mouse_button_click`
- `button_wheel_scroll_up`
- `button_wheel_scroll_down`
- `_get_pan_panel_border`
- `goto_lobby`
- `goto_bain`
- `_goto_map_position`
- `ps3_invites_callback`
- `enable_crimenet`
- `disable_crimenet`

### `lib/managers/hud/hudmissionbriefing.lua`

Класс `HUDMissionBriefing`:

- `hide`
- `set_kit_selection`
- `set_slot_voice`
- `update_layout`
- `reload`

### `lib/managers/menu/blackmarketgui1.lua`

Этот файл не подключён в `mod.txt`. Для сравнения класс `BlackMarketGui` сопоставлен с реализацией игры в `lib/managers/menu/blackmarketgui.lua`.

Класс `BlackMarketGuiItem`:

- `init`
- `inside`
- `select`
- `deselect`
- `set_highlight`
- `mouse_pressed`

Класс `BlackMarketGuiTabItem`:

- `destroy`
- `set_tab_text`
- `set_tab_position`
- `selected_slot_center`
- `slots`

Класс `BlackMarketGuiSlotItem`:

- `destroy`

Класс `BlackMarketGuiButtonItem`:

- `hide`
- `show`
- `visible`
- `set_order`
- `set_text_btn_prefix`
- `btn_text`

Класс `BlackMarketGui`:

- `set_layer`
- `make_fine_text`
- `_round_everything`
- `_rec_round_object`
- `flash`
- `visible`
- `populate_primaries`
- `populate_secondaries`
- `set_equipped_comparision`
- `set_preferred_character_callback`
- `equip_mask_callback`
- `_open_preview_node`
- `_preview_weapon`
- `preview_weapon_callback`
- `_preview_mask`
- `preview_mask_callback`
- `sell_item_callback`
- `_sell_weapon_callback`
- `_sell_mask_callback`
- `choose_mask_mod_callback`
- `preview_customized_mask_with_mod_callback`
- `_warn_abort_customized_mask_callback`
- `_abort_customized_mask_callback`
- `preview_buy_weapon_callback`
- `preview_buy_mask_callback`
- `update_mod_mask`
- `_dialog_yes`
- `_dialog_no`
- `_post_reload`

### `lib/managers/menu/contractboxgui.lua`

Класс `ContractBoxGui`:

- `update_character_menu_state`
- `check_minimize`
- `check_grab_scroll_bar`
- `release_scroll_bar`
- `close`

### `lib/managers/menu/crimenetcontractgui.lua`

Класс `CrimeNetContractGui`:

- `_rec_round_object`
- `set_time`
- `start_sound`
- `start_count_payday`
- `count_payday`
- `end_count_payday`
- `toggle_post_event`
- `update`
- `make_fine_text`

### `lib/managers/menu/ingamecontractgui.lua`

Класс `IngameContractGui`:

- `_rec_round_object`
- `set_layer`
- `get_text`
- `_make_fine_text`
- `close`

### `lib/managers/menu/menucomponentmanager.lua`

Класс `MenuComponentManager`:

- `_create_blackmarket_gui`
- `set_blackmarket_tab_positions`
- `close_blackmarket_gui`

### `lib/managers/menu/missionbriefinggui.lua`

Класс `MissionBriefingTabItem`:

- `show`
- `hide`
- `panel`
- `index`
- `deselect`
- `mouse_pressed`
- `something_selected`
- `destroy`
- `animate_deselect`

Класс `DescriptionItem`:

- `set_title_text`
- `move_up`
- `move_down`
- `select`
- `deselect`
- `mouse_pressed`

Класс `AssetsItem`:

- `post_init`
- `select`
- `deselect`
- `get_asset_id`
- `unlock_asset_by_id`
- `move_assets_left`
- `confirm_pressed`
- `something_selected`

Класс `LoadoutItem`:

- `select`
- `deselect`
- `confirm_pressed`
- `mouse_pressed`
- `populate_primaries`
- `populate_secondaries`
- `animate_select`
- `animate_deselect`

Класс `MissionBriefingGui`:

- `ready_text`
- `unlock_asset`
- `zoom_asset`
- `next_tab`
- `prev_tab`
- `set_tab`
- `set_description_text_id`
- `add_description_text`
- `set_description_text`
- `set_slot_outfit`
- `accept_input`
- `reload`

### `lib/managers/menu/playerprofileguiobject.lua`

Класс `PlayerProfileGuiObject`:

- `get_text`
- `_make_fine_text`
- `close`

### `lib/managers/menu/walletguiobject.lua`

Класс `WalletGuiObject`:

- `init`
- `make_fine_text`
- `set_layer`
- `move_wallet`
- `remove_wallet`
- `close_wallet`

### `lib/managers/skilltreemanager.lua`

Класс `SkillTreeManager`:

- `total_points_spent`

## Методы, не найденные в соответствующем файле игры

Эти шесть имён не обнаружены в соответствующем классе/файле эталона 250.1:

- `BlackMarketManager:unlock_all_akimbo_weapons`
- `BlackMarketGui:get_weapon_ammo_info`
- `BlackMarketGui:show_comparision`
- `MenuComponentManager:on_skill_unlocked`
- `SkillTreeManager:_on_tier_unlocked`
- `SkillTreeManager:_unlock`

Остальные 324 объявления имеют соответствующий метод с тем же именем, но сигнатура и/или реализация отличается от кода 250.1.

## Сводка по файлам

Колонки: методы в старом файле / полностью идентичные / изменённые / не найденные в том же классе и файле игры.

| Файл | Всего | Идентичны | Изменены | Не найдены |
|---|---:|---:|---:|---:|
| `lib/managers/blackmarketmanager.lua` | 13 | 1 | 11 | 1 |
| `lib/managers/chatmanager.lua` | 63 | 23 | 40 | 0 |
| `lib/managers/crimenetmanager.lua` | 46 | 20 | 26 | 0 |
| `lib/managers/gameplaycentralmanager.lua` | 1 | 0 | 1 | 0 |
| `lib/managers/hud/hudmissionbriefing.lua` | 13 | 5 | 8 | 0 |
| `lib/managers/menu/blackmarketgui.lua` | 1 | 0 | 1 | 0 |
| `lib/managers/menu/blackmarketgui1.lua` | 145 | 47 | 96 | 2 |
| `lib/managers/menu/contractboxgui.lua` | 23 | 5 | 18 | 0 |
| `lib/managers/menu/crimenetcontractgui.lua` | 18 | 9 | 9 | 0 |
| `lib/managers/menu/ingamecontractgui.lua` | 6 | 5 | 1 | 0 |
| `lib/managers/menu/menucomponentmanager.lua` | 7 | 3 | 3 | 1 |
| `lib/managers/menu/menuscenemanager.lua` | 0 | 0 | 0 | 0 |
| `lib/managers/menu/missionbriefinggui.lua` | 110 | 43 | 67 | 0 |
| `lib/managers/menu/playerprofileguiobject.lua` | 4 | 3 | 1 | 0 |
| `lib/managers/menu/skilltreegui.lua` | 7 | 0 | 7 | 0 |
| `lib/managers/menu/walletguiobject.lua` | 9 | 6 | 3 | 0 |
| `lib/managers/menumanagerdialogs.lua` | 1 | 0 | 1 | 0 |
| `lib/managers/playermanager.lua` | 2 | 0 | 2 | 0 |
| `lib/managers/savefilemanager.lua` | 0 | 0 | 0 | 0 |
| `lib/managers/skilltreemanager.lua` | 17 | 1 | 14 | 2 |
| `lib/tweak_data/tweakdata.lua` | 0 | 0 | 0 | 0 |
| `lib/units/beings/player/playerdamage.lua` | 1 | 0 | 1 | 0 |
| `lib/units/beings/player/states/playerarrested.lua` | 1 | 0 | 1 | 0 |
| `lib/units/beings/player/states/playerbleedout.lua` | 1 | 0 | 1 | 0 |
| `lib/units/beings/player/states/playercarry.lua` | 1 | 0 | 1 | 0 |
| `lib/units/beings/player/states/playerclean.lua` | 1 | 0 | 1 | 0 |
| `lib/units/beings/player/states/playerfatal.lua` | 1 | 0 | 1 | 0 |
| `lib/units/beings/player/states/playerincapacitated.lua` | 1 | 0 | 1 | 0 |
| `lib/units/beings/player/states/playermaskoff.lua` | 0 | 0 | 0 | 0 |
| `lib/units/beings/player/states/playerstandard.lua` | 1 | 0 | 1 | 0 |
| `lib/units/beings/player/states/playertased.lua` | 1 | 0 | 1 | 0 |
| `lib/units/enemies/cop/copbrain.lua` | 1 | 0 | 1 | 0 |
| `lib/units/maskext.lua` | 1 | 0 | 1 | 0 |
| `lib/units/weapons/trip_mine/tripminebase.lua` | 1 | 0 | 1 | 0 |
| `menu.lua` (сопоставлен с `lib/managers/menumanager.lua`) | 3 | 0 | 3 | 0 |

## Файлы, не подключённые через mod.txt

Следующие четыре Lua-файла присутствуют в дереве `Update_2`, но их нет в списке `hooks` файла `mod.txt`:

- `lib/units/beings/player/states/playerarrested.lua`
- `lib/units/beings/player/states/playerstandard.lua`
- `lib/units/beings/player/states/playertased.lua`

Большой `blackmarketgui1.lua` содержит 145 объявлений методов, из которых 47 совпадают с игрой 250.1; однако отсутствие его в `mod.txt` означает, что сам этот файл не подключается этим манифестом.

## Файлы без именованных методов

- `lib/managers/menu/menuscenemanager.lua` — содержит `Hooks:PostHook` к `MenuSceneManager:_setup_bg`, а не объявление метода класса. Целевой метод есть в игре 250.1.
- `lib/units/beings/player/states/playermaskoff.lua` — содержит `Hooks:PostHook` к `PlayerMaskOff:init`, а не объявление метода класса.
- `lib/tweak_data/tweakdata.lua` — в основном изменяет данные `tweak_data` и содержит локальные/анонимные функции; именованных объявлений методов классов нет.
- `lib/managers/savefilemanager.lua` — содержит только присваивания констант слотов сохранений.

## Последующие изменения в Update_2 после аудита

В той же ветке `Update_2` после создания исходного отчёта выполнены следующие изменения:

1. Удалены **171 метод**, у которых полностью совпадали класс, имя, аргументы и тело с кодом 250.1. Это удаление дубликатов, а не удаление всех одноимённых функций.
2. Большой `blackmarketgui1.lua` перенесён в основной `lib/managers/menu/blackmarketgui.lua`. Старый отдельный файл удалён. В активный список страниц главного Black Market включена вкладка масок.
3. В описании оружия инвентаря добавлен fallback: если `desc_id` отсутствует, используется `description_id`.
4. Список доступного оружия ограничен базовым арсеналом PAYDAY 2 на релизе: AMCAR, AK, CAR-4, UAR, AK.762, JP36, M308, AK5, AMR-16, Reinfeld 880, IZHMA 12G, Mosconi 12G, OVE9000 Saw, а также стартовые и прокачиваемые пистолеты/SMG базовой игры. Список применяется к покупке, crafted inventory и карточным weapon-mod дропам.
5. Для снаряжения оставлены базовые deployables: ammo bag, doctor bag, ECM jammer, sentry gun и trip mine. Поздние deployables и throwables скрыты; бросок гранат отключён. В melee оставлены только fists/default weapon.
6. В пул карточек включены все доступные маски, у которых ранее не было PC-классов. В эталонном наборе масок 250.1 найдено 568 записей с моделью и без флага `inaccessible`: у 122 уже были PC-классы, у 446 PC-классы добавлены автоматически. DLC-проверка у масок сохраняется, включая значения DLC, которые определяются через `global_value`. Прямое добавление предметов категории `masks` в инвентарь запрещено. Исключение включается только внутри фактического award-метода `LootDropManager` для карточного дропа; списки DLC при этом не мутируются, поэтому DLC-маски остаются в card-drop пуле.
7. У оружия в Black Market инвентаре теперь используется `desc_id`, а если он отсутствует — `description_id`.
8. Список player deployables ограничен пятью предметами Update 2. Поздние deployables блокируются при выдаче, удаляются из разблокировок и сохранённых слотов после проверки сохранения; индексы слотов не сдвигаются. Квестовое special equipment (отдельный путь `add_special`) не блокируется.
9. Старые значения брони в исходном `tweakdata.lua` сохранены без замены современными: dodge-модификатор всех семи уровней равен нулю; движение — `1.00, 0.96, 0.92, 0.88, 0.84, 0.80, 0.76`; concealment — `30, 27, 21, 18, 15, 12, 6`. Множители stamina и damage shake остаются `1.0` для всех уровней.

### Технические границы проверки

Изменения проверены статически по исходникам и структуре ветки. Запуск PAYDAY 2, реальное выпадение карточек, сохранение профиля и сетевой multiplayer-тест в этой среде не выполнялись. Уже имеющиеся в сохранении маски не удаляются: формат инвентаря не хранит происхождение конкретной маски, поэтому безопасно отличить старую прямую DLC-выдачу от маски, ранее полученной карточкой, невозможно. Новые прямые выдачи блокируются; карточные маски остаются разрешены. Реальный запуск игры и проверка сохранения всё ещё необходимы.
