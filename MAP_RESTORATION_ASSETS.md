# Update 2 map port | 0.1.43-dev

## Установка

1. Закрой игру. Перенеси предыдущую папку Original-Pack за пределы mods, сохрани её для отката.
2. Установи корневую папку ZIP как `mods/Original-Pack`. Проверь путь `mods/Original-Pack/mod.txt`. При обновлении с 0.1.41/42 перенеси старую папку `assets/mod_overrides/Original-Pack-U2-Lobby` за пределы mod_overrides. Четыре конвертированные анимации x64 загружаются автоматически через SuperBLT Wren, как в 0.1.22-dev. Если вылет повторится, создай пустой `disable_lobby_animations.txt` в корне мода и перезапусти игру. Нужен SuperBLT для современной игры. Старые файлы .world и .mission вручную копировать не нужно.
3. Для первого запуска оставь дополнительные текстуры выключенными. Запусти контракт офлайн. В логе SuperBLT строка `[Original Pack U2 maps] ACTIVE framing_frame_1` подтверждает выбор данных U2. Строка `FALLBACK` сообщает, что при подготовке возникла ошибка, и показывает причину. В этом случае игра продолжает загружать современную карту со своим сценарием. Если нет обеих строк, проверь, что загрузился мод версии 0.1.43-dev и выбран поддерживаемый уровень.
4. Для старых текстур освещения распакуй архив Lighting в папку PAYDAY 2. Путь должен быть `assets/mod_overrides/Original-Pack-U2-Lighting/levels`. Подмена действует и вне мода везде, где игра использует эти пути. Для отключения перемести папку Original-Pack-U2-Lighting за пределы mod_overrides. В основном архиве остаются настройки света и окружения самих карт.
5. Для совместной проверки используй закрытое лобби и одинаковую сборку у всех игроков. Ключ матчмейкинга и слот сохранения остались прежними. Старые версии мода могут увидеть лобби, хотя идентификаторы объектов и миссий отличаются. При FALLBACK у одного из игроков не продолжай сетевой контракт.

## Что проверять в игре

- Framing Frame, день 1. Считай помеченные картины до кражи. Проверь несколько перезапусков, сигнализацию, лазеры и погрузку в фургон.
- День 2. Сравни тихую сделку и ситуацию с убежавшим рабочим. У гражданского должна быть возможность позвонить. Сценарий засады остаётся отдельной веткой.
- День 3. Проверь три положения книжного шкафа. Открытие включает зону осмотра. Охранник получает задание дойти до предхранилища. Завершение осмотра вызывает полицию. Саму дверь и шкаф исключили из визуальных целей охраны. Игрок, тело или добыча по-прежнему могут выдать команду.
- Rats, день 1. Проверь фургон у старта, варку и отъезд. На втором дне сравни поведение гангстеров снаружи и внутри квартир до предательства, в том числе для второго игрока.
- Big Oil, день 1. Проверь планировку, ограждения, подсказки и проходимость для ИИ. В Four Stores проверь оба банкомата и взаимодействия с ними.
- Для отчёта об ошибке полезны название и день контракта, режим хоста или клиента, строки Original Pack U2 maps из лога и crash.txt при вылете.

## Scope and limitations

The source is the user-supplied U2 levels archive. All 24 worlds are packaged separately under assets/maps_u2. The level ID and world path must both match. The native Bank Heist standalone and Firestarter day 3 scripts share one world. Since 0.1.55-dev both Firestarter day 3 and standalone branchbank use the native-layer placement merge, retaining the modern occluder and native massunit/environment while selecting their respective historical mission scripts. Modern Watchdogs and Big Oil time variants use their U2 counterpart. The Cook Off and Art Gallery level IDs remain outside the map routing table.

The loader waits for the native 250.1 packages, replaces placements before instance creation, and supplies matching U2 mission files, portals, lighting settings, sound areas, cameras, cover data and navigation. Native navigation converts v5 to v6. The archive contains no complete historical unit library or environment presets. Models, collision shapes, materials, animations, audio, named sky presets and unit sequences resolve against the installed game. Brush placements require engine support for the corresponding resource. The Brush log reports skipped placements. The optional texture archive contains 1,433 DDS files from the supplied archive. No new SuperBLT plain-file hooks are used.

Only continents listed in the old index are activated. Seven links in Rats day 1 referenced absent IDs 100783, 101009 and 100778. The native dispatcher skips missing targets. The converter drops those same links. The Mallcrasher roof AC reused door ID 100076 and receives unused ID 990076. The gallery's legacy custom_gallery_painting attention node has an empty source sequence in the supplied graph. No new alarm was attached to it.

Rats apartment suspicion uses the four old trigger volumes and the historical gangster descriptor as a compatibility adaptation for masked players. The Framing Frame day 3 guard-completion debug node now calls the native police event. The existing 100318 listener handles the alarm. This preserves the inspection branch without a second direct execution of the listener.

## Rebuild and verification

Use an extracted copy of the supplied archive and the PAYDAY-2-Hashlist file from Luffyyy revision b3323d5. The local names tool matches public asset names to Diesel resource IDs. Run the following commands from the mod directory on Linux.

```sh
cc -O2 tools/u2_maps/names.c -o /tmp/u2names
/tmp/u2names < /path/to/hashlist > /tmp/u2assets.index
python3 tools/u2_maps/build.py /path/to/extracted-root /tmp/u2assets.index .
luajit tests/maps_u2.lua /path/to/250.1 graph
luajit tests/maps_u2.lua /path/to/250.1 host
luajit tests/maps_u2.lua /path/to/250.1 client
```

The verification uses scripts from steam-test1/Payday-2-LuaJIT-Complete revision f5715bd with engine services stubbed. It checks script construction and activation, map selection, native v5 conversion, mission links, painting randomization, selected triggers, placements and fallback. It does not simulate a full heist, pathfinding in Diesel or live peer synchronization. See tools/u2_maps/stages.csv for counts by world.
