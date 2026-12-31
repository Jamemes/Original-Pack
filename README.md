# Original Pack: Update 2 (modern PAYDAY 2 port)

This working branch is based directly on the repository's `Update_2` branch, not on the experimental `PAYDAY2_Update2_Recreation 0.7.x` packages.

## 0.1.39-dev | Тестовая сборка

Установка и проверка карт описаны в MAP_RESTORATION_ASSETS.md. Распакуй готовый установочный архив в корень игры. В нём две папки, mods и assets. Если скачан архив коммита GitHub, установи корневую папку как mods/Original-Pack и запусти Install_Lobby_Animations.bat при закрытой игре. Закрой игру перед обновлением и сначала перенеси старую папку мода из mods. При откате убери также assets/mod_overrides/Original-Pack-U2-Lobby и дополнительный Original-Pack-U2-Lighting, если ставил его.

- В лобби позы закреплены за слотами. Слоты 1 и 3 используют третий клип с опущенными руками. Для слотов 2 и 4 оставлены их собственные клипы. Смена хоста и статуса готовности не должна возвращать позу со скрещёнными руками. В папке Original-Pack-U2-Lobby находятся четыре конвертированных файла x64. Если игра игнорирует этот тип ресурсов, выбор поз в Lua сохранится, а движения будут штатными. Не включай экспериментальный загрузчик Wren.
- Ёлкой управляет штатное сезонное событие. На чёрном экране перед ограблением проверь повторный запуск на Hard, Very Hard и Overkill. Должны появляться 1, 2 и 3 черепа соответственно. На Normal их нет по правилам U2.
- Для кириллицы в чате используется pd2_medium_font в компактном размере U2. Проверь имена, ввод и вставку текста с Ё и ё.
- На «Мастерской Санты» проверяй волны на стороне хоста. Для проверки DLC после загрузки профиля осмотри маску, её материалы и установленные обвесы. Если античит сработает снова, сохрани строки лога SuperBLT с [Original Pack U2] Anticheat reason= и [Original Pack U2] Outfit. Эти записи не содержат имён или идентификаторов игроков.
- В Four Stores в логе должны появиться записи Four Stores ATM с поворотами 90 и −90. На карте с современной расстановкой проверяется ещё и близость банкомата к позиции U2, если изменился его ID.
- В WEAPONS_U2.csv указаны базовый магазин, общий запас с магазином, интервал выстрела в секундах, урон во внутренних единицах, разброс, отдача, подавление и число лучей. Диапазоны pickup даны до округления. Колонки с суффиксом skill учитывают множитель 1,75. Для каждого неполного оружия игра отдельно округляет случайное значение до ближайшего целого, затем ограничивает его свободным местом. У пилы оба предела равны нулю. Как и в U2, коробка может потратиться при нулевой прибавке. Специальные выдачи фиксированного количества остаются штатными.
- Для повторения сверки запусти из каталога мода `luajit tests/weapons_reference_u2.lua /path/to/U2/lua /path/to/250.1`. Обе папки должны содержать lib. Проверка использует исходные инициализаторы и функции Lua с заменой вызовов движка тестовыми функциями. Проверка запуска, отрисовки, физики и сетевой игры проводится в PAYDAY 2 отдельно.

## Base

- Base branch: `Update_2`
- Base commit: `c16b8caa39b8d931fd4d4c723053f1ad22b9fa8f`
- Compatibility audit target: PAYDAY 2 LuaJIT Complete `250.1`, commit `f5715bdb25303d18d08fe1d1a5e0f0d8b959fde6`
- Release branch: `Update_2`
- Development/testing branch: `Update_2-250.1-Recreation`
- Public auto-update metadata: `legacy_meta/meta.json`

**Release policy:** Changes remain in the development branch until James explicitly approves publication. The test manifest has no automatic updater. For each approved release restore the update identifier `og_pack_update_2` and publish the tested version to `Update_2`; set the public metadata download URL and patchnotes URL to the exact approved commit SHA, never an unpinned branch archive. The legacy entry is independent and must remain unchanged.

Current approved download: [0.1.22-dev](https://github.com/Jamemes/Original-Pack/archive/1b4694dc32b7ca0ce9cd27896fe88561d9f339b1.zip).
- [Player-facing changelog](RELEASE_NOTES.md)

The source branch already contains the Update 2 gameplay/UI port, its own `mod.txt`, the integrated BlackMarket GUI, the old skill tree, Crime.net/contract/briefing interfaces, card-drop mask logic, equipment restrictions, and a compatibility report. Keep these files as the baseline; do not overlay the earlier experimental bootstrap/legacy UI dispatcher.

## Isolated profile and matchmaking

- Progress save slot: `90`
- Backup save slot: `90`
- Standard current-game progress slot: `98` (left unchanged)
- Matchmaking interest key: `payday2_original_pack_update_2`

The separate key is applied to both `NetworkMatchMaking` and `NetworkMatchMakingSTEAM`. It separates lobbies using this mod from unmodified clients; it does not make the modern network protocol compatible with original Update 2 clients.

### Slot allocation / migration

Slot 90 is within the native PC range (0–99); settings, autosave, and vanilla progress slots remain unchanged. The mod now uses `save090.sav` for both progress and the native local backup. Earlier versions used `save099.sav`, also used by Classic Skill Trees. This release does **not** copy, delete, rename, merge, or automatically import the old slot. Before launching the mod, check both save locations for an existing `save090.sav`; back it up and verify its provenance before loading. If you intend to transfer this mod's own previous save, close the game, back up both save locations, verify the old slot's provenance, and copy only when slot 90 is absent; do not overwrite an existing slot 90. Automatic native VR-beta migration is disabled for this isolated mod so an unrelated slot 96 profile is not offered for import.

Public source audit (29 December 2026; progress / backup):

| Project | Fixed slots | Source |
| --- | --- | --- |
| Restoration Mod (gold/dev/dev-legacy) | Windows 77/77; other 76/78 | [Lua](https://github.com/payday-restoration/restoration-mod/blob/0a22f65385ef3ad2ec227490cc13802f91fdfd1d/lua/sc/managers/savefilemanager.lua) |
| Eclipse | 21 | [Lua](https://github.com/nikitawastaken/Eclipse-Difficulty/blob/288973ef3932d3b7351066f348841ccc8b05bc13/lua/savefilemanager.lua) |
| Total Crackdown | Windows 66 | [Lua](https://github.com/Crackdown-PD2/crackdown-overhaul/blob/1c19eff71184381e345a9acd15985ba4cafce24f/lua/lib/managers/savefilemanager.lua) |
| Classic Heisting Reborn | 26; True-ish U24 mode 38 | [Lua](https://github.com/gorgbus/Classic-Heisting-Reborn/blob/cc4b1fbbd0b3ddc2fbfa7e7b89457f3f23c87328/Classic%20Heisting/managers/savefilemanager.lua), [mode](https://github.com/gorgbus/Classic-Heisting-Reborn/blob/cc4b1fbbd0b3ddc2fbfa7e7b89457f3f23c87328/Classic%20Heisting/managers/menumanager.lua) |
| Original Pack legacy | 24 / alternate 69 | [Lua](https://github.com/Jamemes/Original-Pack/blob/e1af4dcae23bb1a5db1eca8548f4864447d30439/lua/core/savefilemanager.lua), [alternate](https://github.com/Jamemes/Original-Pack/blob/e1af4dcae23bb1a5db1eca8548f4864447d30439/lua/core/localizationmanager.lua) |
| Classic Skill Trees Pre-U100 | 99 | [Lua](https://github.com/Jamemes/Classic-Skill-Trees-Pre-U100/blob/4eeb37b30b7c9bd314738fd7585102a8f2009f2d/savefilemanager.lua) |
| NQR | 50 | [Lua](https://github.com/DR01D-Qs/NRI_NQR/blob/afb4a36592f861adb8e01d829c72f0a1c811d6e2/lua/nqr_savefilemanager.lua) |
| Criminal Dawn | 41 | [Lua](https://github.com/CATEM1NAL/PD2-Criminal-Dawn/blob/b80ba3e7b03f00c6ab0759636c375a6c86520b82/Criminal%20Dawn/lua/overrides/savefile.lua) |
| Thievenfall | 44 | [Lua](https://github.com/CATEM1NAL/PD2-Thievenfall/blob/eaf74668eff284e8e1d368fbc58794895595d77c/Thievenfall/lua/managers/savefile.lua) |
| PD2HEAT | Windows 40; other 41/42 | [Lua](https://github.com/species-nova/PD2HEAT/blob/0bcc59c025ac64ed6bf0f97c706ac7b2966385d2/lua/sc/managers/savefilemanager.lua) |
| PAYDAY Roguelike | 29 | [Lua](https://github.com/0lafe/payday_roguelike/blob/226e7a9d139993ed35a4d4735024663074a67449/lua/managers/savefilemanager.lua) |
| MarcusPy's 2013 Update 2 Overhaul | Progress 2 | [Lua](https://github.com/MarcusPy/PAYDAY-2-2013-Update-2-Overhaul/blob/e7043840ce0531b6e59b84e9d1bfb62e6cecd80c/required%20mods/%5Bu2%5D%20Overhaul/Savefile_Fix.lua) |
| Tactical Inventory (P2TI) | Windows 86 | [Lua](https://github.com/uadbvsrh/P2TI/blob/695c8a6ee4a3330b7d470782dc69f41682510eaa/lua/save_slot.lua) |

No fixed slot 90 allocation was found in the indexed public Lua source audit. There is no authoritative global registry guaranteeing an unused slot for all mods; private, unindexed, newer or user-configurable mods are not covered. E.g. [SaveFileManager](https://github.com/D11D0-z/pd2-mods/blob/9c5dd65807ab5aa0da75e52eb6b11e5fd845331e/SaveFileManager/mod.lua) allows users to choose their own slots. Avoid running multiple save-routing mods together and back up existing saves before installation.


## Installation

1. Remove older experimental folders named `PAYDAY2_Update2_Recreation` from `PAYDAY 2/mods/`.
2. For normal play download the pinned approved release above. Use a commit-pinned test archive only when explicitly testing. Extract its contents as one folder under `PAYDAY 2/mods/`.
3. Confirm that the extracted folder contains `mod.txt` at its root.
4. Start the game and check `mods/logs` / `mods/log.txt` for the matchmaking-key diagnostics.

Do not merge this branch on top of the old 0.7.x package. Use this branch as the single active Update 2 mod.

## Validation status

The manifest JSON and file paths are checked. The compatibility report is static source comparison only; this branch has not yet been runtime-tested in the user's PAYDAY 2 installation. Menu callbacks, contract flows, card rewards, save read/write, and online lobby discovery still require in-game validation.

## Weapon modifications

The weapon-part whitelist contains the 266 part IDs declared by the Update 2 source baseline `steam-test1/Payday-2-Pre-Update-153` at commit `2090684dc27796d60f023a2ddd7d9ef0c1bb120b`. `BlackMarketManager:get_dropable_mods_by_weapon_id` filters the modification choices, `BlackMarketManager:add_to_inventory` blocks acquisition of excluded parts, and `lootdropmanager.lua` filters card rewards against both this list and the permitted Update 2 arsenal. Crucially, the mod does **not** delete entries from `tweak_data.blackmarket.weapon_mods`: the full table remains available to `GenericDLCManager`, preventing DLC verification from encountering a missing `entry`.

## Weapon balance, deployables and Visibility (0.1.2-dev)

- Overlay the original Update 2 data from source commit `2090684dc27796d60f023a2ddd7d9ef0c1bb120b` on the modern weapon/factory definitions: 26 weapons, legacy stat lookup curves, base ammo, pickup, fire-rate, spread and shotgun falloff, and numerical deltas for the 265 historical parts still defined in 250.1. The old `wpn_upg_saiga_m_20rnd` is absent from the 250.1 source factory and is not fabricated. Existing asset references and required modern fields remain intact.
- Route the old inventory deployable grid through the filtered manager catalogue. Only ammo bag, doctor bag, ECM jammer, sentry gun and trip mine are selectable; later deployables are blocked in acquisition, saved loadout and runtime grants. Mission special equipment and cable ties remain available. The equip callback uses the 250.1 manager signature.
- Restore Update 2's Visibility calculation (primary weapon + parts, secondary weapon + parts, armor, and the original offset), old suspicion/detection lookup and ordinary/passive suspicion skills, local and remote camouflage, interaction detection multiplier and HUD behavior. Keep the present-day network outfit format. No changes to mask drops or character portraits.

Validation: syntax checks of all new/changed Lua files; mocked regression tests for weapon overlays, deployable menu and selection, old visibility formula/TweakData, skills, and local/remote detection. Run `texlua tests/deployables.lua` and `texlua tests/visibility.lua` from the mod root. The actual 250.1 engine, AI detection, loaded assets and multiplayer require live validation. This is still a development build; the mocked checks do not prove complete in-game parity.

## Detection, contract progression and Pro Jobs (0.1.3-dev)

- The historical camera cone/range and notice interpolation, camera suspicion accumulation, NPC notice multipliers, law/gangster suspicion thresholds, occlusion behavior and active attention settings are restored using U2 source commit `2090684dc27796d60f023a2ddd7d9ef0c1bb120b`. The modern team filters, moving-camera and tape-loop behavior, network format and mission-defined range settings are retained as compatibility requirements.
- The old blue suspicion / red detection waypoint states, directional rendering and central HUD animation use the verified matching texture keys already available in the current game. A detected observer persists for five seconds; the central detected state lasts four seconds. Later telephone-hazard overlays are not displayed.
- The original JC and region values and contract star curve apply to the launch-era jobs. Every existing modern job index and its mission resources/DLC remain. Later normal contracts have an explicit adapted level progression (0, 10, 20, 30, 40, 50, 60, 70, 80, 90), based on release-era/complexity tiers; those newer thresholds are a recreation choice, not historical data. For example: basic early heists at 0, Armored Transport at 10 (Train Heist at 40), Hoxton Breakout at 30, Golden Grin at 40, and the final added contracts at 90. Special modes retain native requirements.
- Locked contracts are excluded from self-hosted Crime.NET presets and blocked in contract selection and purchase. Existing online lobbies remain joinable as in Update 2. Wrapper variants preserve their actual mission chains; their representative chain is used by the legacy contract displays.
- Restores the eight active U2 Pro Job variants: Big Oil, Framing Frame, Watchdogs, Rats, Firestarter, Ukrainian Job, Bank Heist: Gold, and Bank Heist: Random. Four missing pro IDs are appended after all native indexes; existing Big Oil day/night wrappers are retained. Native hard-minimum difficulty, no-retry failure routing and menu warning apply; restart callbacks are guarded. The day XP bonus uses original U2 arrays and additive calculation on the modern contract XP base, replacing the later flat Pro Job bonus. New Pro Job payouts/fees adapt the old relative JC to modern payout arrays. Normal and Pro day rewards are reflected in the native contract preview. The legacy contract windows show real mission XP and avoid invalid zero divisions or wrong wrapper chain counts.
- Tests: `texlua tests/detection.lua`, `texlua tests/detection_hud.lua`, `texlua tests/narrative_progression.lua`, and `texlua tests/pro_jobs.lua` from the project root. Actual in-game detection, map-specific camera behavior, visuals and multiplayer contracts still require a live 250.1 test.

## Results screen and ATM ECM hotfix (0.1.4-dev)

- The U2 wallet has only money, level and skill point rows. Modern endscreen code can hide/show a Continental Coins row which was never created. The wallet compatibility methods now ignore missing/omitted rows, preserve the stacked U2 wallet and recalculate its blur safely. This addresses the reported `walletguiobject.lua:159 coins_icon nil` at contract completion; the subsequent state-machine errors followed that first failure.
- ECM placement on ATMs is disabled at selection, interaction and synchronized completion, without removing the underlying modern interaction definition. ECM security doors, sawing and other ATM loot interactions are unchanged.
- `texlua tests/wallet_atm.lua`: seven mocked regressions passed. Live mission completion and ATM interactions still require a game test.

## Classic experience, weapon descriptions and enemy waves (0.1.5-dev)

- XP is earned by the original U2 stage and final-job tables, risk multiplier, player level-gap correction, crew and skills, failure penalty, and the original day/Pro bonuses. Modern objective XP is discarded even if stale progression counters are loaded; mission objectives still execute. Card-drop XP and native level/save logic remain. For the modern-only JC stars above seven, difficulty stars above three and days beyond seven, use the last historical XP value (not a fabricated later table). Contract previews use the original base and risk calculation.
- All 26 original weapon description keys are supported. The game's real localized text is preserved when present; where it is missing, newly written English/Russian fallback descriptions are provided rather than claiming access to the old localization assets.
- Historical combat data for the classic archetypes and NPC weapons is reapplied after initialization and every difficulty switch. Old weapon-specific damage, accuracy and range/falloff profiles, health, movement and hurt rules, aim/fire decisions and target priorities are adapted to the modern interfaces. Modern-only scripted enemy types and engine-required fields are retained; current navigation/cover/pathing and reaction/network validation remain.
- Ordinary ambient assaults/recon/reinforcement use the original U2 group templates, special limits, force and pool values, timing, fade and retreat behavior with classic units on ordinary US maps. Existing native mission-scripted group IDs, level-specific assets and other faction unit pools are preserved, as are dedicated game modes. Modern automatic marshal/captain groups are excluded from the classic ambient waves. Difficulty changes regenerate the classic pools.
- Validation: `texlua tests/experience_u2.lua` (150,528 legacy XP comparisons), `texlua tests/weapon_descriptions.lua`, `texlua tests/combat_u2.lua`, and `texlua tests/spawns_u2.lua`. Also retains the wallet/ATM, Pro Job, detection/HUD and previous development regression tests. The live 250.1 engine, mission scripts, AI behavior and multiplayer still require in-game testing; static or mock results do not prove exact runtime parity.

## Assault spawn crash hotfix (0.1.6-dev)

Queued special-objective groups can lose their mission element when reassigned to regular assault/retire duties before the queue finishes. The shared spawn entry now reconstructs a valid current area objective or discards only an irrecoverable queue, without removing scripted groups. The four new regression cases pass alongside the previous twelve; runtime testing remains pending.

## Classic economy, crew and difficulty selection (0.1.7-dev)

- The original Update 2 stage and final-job money algorithm is used instead of modern per-contract static payouts, with its money difficulty addends (Normal 0, Hard 2.5, Very Hard 5.25, Overkill 8), crew/level corrections and cash-to-offshore ratio. The original XP addends (0, 2, 4, 8) and objective-XP suppression from 0.1.5 remain. Both money and experience use the native mission award/save interfaces. The modern contract broker remains accessible but has no additional purchasing fee because Update 2 had no equivalent.
- All secured mandatory and bonus bags count, with old bag values and multipliers, loose loot and card cash. Later bag types have no historical value: they retain their IDs and are scaled by the old/new money-bag ratio. Modern contracts remain available. Escape stages do not grant a second payout.
- The historical weapon, modification and resale prices; mask/base/material/pattern/combined color crafting prices; and global-value and skill multipliers are used for the actual Black Market transactions. Later-only inventory items use compatible native fallback pricing, and modern expansion slots retain their native pricing (the first nine positions were free in U2). The classic attachment removal action returns mounted parts to inventory using the current manager. Mask drop mechanics and character icons are unchanged.
- Team AI uses the U2 crew health (75), bleedout health (10), damage interval, difficulty-dependent regeneration, aim/falloff, movement and weapon damage/ammo/rate. Original crew weapon choices use equivalent modern resources. Modern crew skill/ability loadouts and flashbangs do not take effect. Native damage, RPC and loot/mission handling remain.
- Only Normal, Hard, Very Hard and Overkill (native IDs 2–5) are offered in regular difficulty selection and matchmaking. No native difficulty definitions or IDs are removed; `hooks/difficulties/policy.lua` is the single availability list. Death Wish is ID 7 and remains available in code for future bonus-difficulty development. Its own final bonus economics/balance can be configured separately later.

Validation: `texlua tests/economy_u2.lua`, `texlua tests/shop_u2.lua`, `texlua tests/team_ai_u2.lua`, and `texlua tests/difficulties_u2.lua` alongside the earlier regression suites. Tests use mocked game interfaces and historical source-derived fixtures; an actual 250.1 game session is still required to verify runtime UI, AI and payout flow.

## Briefing and random Crime.NET contract hotfix (0.1.8-dev)

The modern whisper-mode listener refreshes the classic briefing text inside its scroll panel. Replacement and append now target that object, with safe scroll reflow and closed-panel handling. Preplanning is not required. Random Crime.NET difficulties are also checked at cached preset, activation, explicit spawn and GUI display boundaries so stale rows cannot exceed the configured policy. Active marker IDs and timers are preserved. Tests: `texlua tests/briefing_u2.lua`, `texlua tests/crimenet_presets_u2.lua`.

## Classic in-game interface and skills (0.1.9-dev)

- The local/remote teammate HUD uses the old weapon and equipment geometry, callsigns, counters and radial displays; modern downs, throwable and fire-mode indicators stay hidden, including during native state updates. The 26 historical guns have their actual U2 fixed modes with no toggle action, including after saved mode or attachment changes. Native firing/replication still runs.
- The native Team AI cap is two, with four human slots retained and guards on direct spawning and custody replacement. The classic bot balance from 0.1.7 is retained.
- All 84 original skills and their 203 upgrade IDs were audited, and the historical data and skill cost/tier checks are restored. Special compatibility adapters include cumulative mine amounts, Bulletstorm at ammo-bag placement (not pickup), and classic ECM battery/feedback behavior. Some old effect signatures require adaptation to 250.1 (e.g. taser malfunction, saw mode); actual game-side callbacks and localized skill descriptions still need testing.
- Armor movement multipliers are 1 / 0.96 / 0.92 / 0.88 / 0.84 / 0.80 / 0.76; armor itself provides no dodge penalty. Running and walking use the old movement penalty; crouching, ADS and airborne movement use the original rules. Passive and running dodge rolls are independent, and stamina, regen and carry multipliers follow Update 2. Modern speed synchronization is retained.
- All level-loading screens request the original generic `guis/textures/loading/loading_bg` fallback with no job-specific art or loading/controller hints. Boot/menu/non-threaded paths and native loading lifecycle remain intact.
- In whisper mode domination is hands up, kneel, then cuffs; no pager on a living surrendered cop. Corpse pager and loud behavior stay native. The default escape van skin ID is `default` (sequence `mat_normal`); compatible vanilla vans use this instead of modern cosmetics. Scripted vehicles with no default material retain their authored sequence. Color/visual appearance remains to be verified in-engine.

Validation: `texlua tests/ingame_hud.lua`, `texlua tests/update2_firemode.lua`, `texlua tests/team_ai_limit.lua`, `texlua tests/skills_u2.lua`, `texlua tests/armor_u2.lua`, `texlua tests/loading_screen_u2.lua`, `texlua tests/stealth_domination_u2.lua`, `texlua tests/van_u2.lua`. These are source-derived mocked Lua checks, not a finished in-game visual or multiplayer certification.

The recurring `element` nil assault crash could also happen during a synchronous mission producer or SO-selection callback, after the original 0.1.6 preflight. The unified per-unit loop now resolves the live objective at each callback boundary for both native and legacy pools, preserving native two-pass scheduling and classic refill. Four new regression cases reproduce and protect the actual crash. The startup log includes `[Original Pack U2] guarded per-unit group spawning loaded` to confirm the hook loaded.

## Difficulty policy startup hotfix (0.1.10-dev)

The game/BLT Lua loader may execute `dofile` without returning the chunk's values. All seven difficulty consumers now initialize the global policy by side effect and read the shared table explicitly. The tests simulate a cold menu boot and a loader that returns nil, preserving the Normal–Overkill cap and future Death Wish policy. The later native manager initialization errors in the supplied log followed the initial menu exception.

## Digest-safe money, XP and Crime.NET rendering (0.1.11-dev)

250.1's TweakData:digest_tweak_data encodes the money_manager and experience_manager numeric leaves as strings at initialization/difficulty changes. All custom historical money, shop and XP getters now decode each scalar using Application:digest_value(value, false) without modifying the original table. Native price/payout transactions and actual legacy Crime.NET marker arithmetic receive numbers again. The previous version reproduces both reported errors under the same mock digest. `texlua tests/crimenet_render_u2.lua` executes the 250.1 native preset generation/update and actual classic marker creation using mocked panel and manager services at five representative levels and three filters. The original reward and shop tests also run on opaque encoded leaves. Actual game rendering/network execution remain unverified.

## Original crew, BLT menus and combat feedback (0.1.12-dev)

- Stock loader Mods and Mod Options are normalized below Clear Progress and a divider in the main Options node; available keybinds follow. Pause Options retains the native Mod Options and keybinds nodes. No new standalone main-menu BLT window is added.
- Zero detection progress no longer starts a suspicion waypoint or the central eye on mission initialization. Real positive detection in and out of casing, detection completion and camera alarms still execute normally.
- Only the four original character IDs may spawn as AI (Dallas, Wolf, Chains and american/Hoxton). Humans retain the current character selection; the two-AI cap and modern network identity are unchanged. Houston's display and callout suffix use Hoxton.
- Teammate names are white; only the callsign dot uses the peer color. Hostage move/stay commands are unavailable, while tying, original three-step cop domination, trade, release and native cleanup are preserved.
- Classic hit feedback uses the old LUT pulse and HUD directional fade. Police flashbangs use the original launch/bounce/detonation sequence and blindness/tinnitus, while native networked unit lifecycle and accessibility flash-color selection are retained. The hit and flashbang adapters share a single ordered environment-controller hook.
- Validation: all 31 standalone Lua suites and 154 Lua files pass. New tests: `tests/blt_options.lua`, `tests/masked_suspicion_u2.lua`, `tests/hostage_no_move_u2.lua`, `tests/update2_hit_feedback.lua`, `tests/flashbang_u2.lua`. Crew and HUD regressions were extended. This is source-based and mocked verification only; live 250.1 engine rendering, actual audio events, menu interaction and multiplayer remain to be tested.

## Native ModWorkshop, BLT GUI and detection range (0.1.13-dev)

- The separate in-game ModWorkshop browser introduced in Update 249 is available in Options after Clear Progress and the existing divider. Stock SuperBLT Mods and Mod Options keep their original positions. The original 250.1 MenuComponentManager initializer and BLT registration wrapper are preserved, fixing the missing Mods GUI create/close lifecycle; the standalone BLT main-menu notification window is omitted.
- Ordinary classic idle NPCs use the actual historical calm/alert profiles even if a modern mission objective provides a larger detection override. Forced attention and modern-only mission-specific archetypes remain native. Neutral guards use the old base 4,000-unit detection profile, multiplied by the original gear range multiplier (for example 4,000/1.15). Crouched stealth attention has the old 1,500-unit descriptor cap before gear modifiers. Real, visible in-range contacts still accumulate detection; no blanket masked invulnerability or HUD-only workaround.
- Local mission initialization calculates visibility from actual equipped gear, and remote load prioritizes its explicit synchronized multiplier. Casing attention uses native indexed IDs with the historical law/gangster behavior.
- If the startup issue persists, find lines beginning `[OriginalPack U2 notice]` in the BLT log and note the contract/map. At most eight genuine positive masked stealth observations per mission are logged with actual distance and effective range, so a real observation can be distinguished from a stray icon.
- Validation: all 32 standalone Lua suites and 154 Lua syntax checks pass, including `tests/modworkshop_menu.lua`, `tests/u2_notice_range.lua` and the expanded `tests/visibility.lua`. The superseded BLT normalizer/test from 0.1.12 has been removed. An actual 250.1 game session is still required.

## Original lobby animation assets (0.1.41-dev, test)

The four supplied original Update 2 animation streams were decoded to inspect their actual bone transforms. Clip 2 is the low clasped-hands stance in the reference screenshot; clip 1 is folded at chest height; clip 3 hangs both arms down. The local foreground player uses clip 2 on host and clients by exchanging its assignment with peer slot 2, so all four original clips remain distinct. This affects only local lobby presentation.

Install the four raw x64 files using the native `assets/mod_overrides/Original-Pack-U2-Lobby/anims/shared/special` path. The ready-to-extract test package includes this folder. If installing a GitHub commit archive, copy the directory manually or run `Install_Lobby_Animations.bat` from the installed mod folder with the game closed. The native override is independent of the optional Wren loader, which remains disabled by default; do not enable both. To roll back, move the single override folder out of `mod_overrides`.

The log `[Original Pack 0.1.41] native lobby override files 4/4 match on disk` confirms installation bytes, and `lobby slot=... idle=...` reports the selection. These diagnostics do not prove native playback; if the reference stance still does not appear, report those lines and whether the override is enabled in the game's mod list. No replacement resources are needed from the user.

## Map cleanup (0.1.23-dev)

The exact collectible unit IDs are sourced from the 250.1 Gage assignment definitions and [PAYDAY 2 Hashlist](https://github.com/Luffyyy/PAYDAY-2-Hashlist/tree/b3323d56ed5cc399687f05bfcf5f4741ea589c40): eight anniversary statues (including their shared asset), four Gungeon figures, twelve Tango key/case names and five Gage packages. No broad substring filter is used. Static/delayed map units and dynamic mission and sequence spawns are covered. Gage packages and pickup bonuses are disabled without altering saved progression. The SWAT, ceiling and crate automatic turret modules use native destruction/disable callbacks with no player kill credit; special AA/manned objective turrets, ordinary vans, and player sentries are unaffected. Native ATM ECM icon/prompt activation is blocked only for the ATM-specific interaction. Live map and multiplayer testing remain pending.

## Call timing and blackscreen artwork

Comparison of Update 2 (`2090684dc27796d60f023a2ddd7d9ef0c1bb120b`) against 250.1 (`f5715bdb25303d18d08fe1d1a5e0f0d8b959fde6`):
- CivilianLogicIdle assigns a 20–30 second earliest-call time in the delayed-alert callback. CivilianLogicFlee schedules the first call attempt at the later of that time or 1–10 seconds after entering flee, and repeats attempts after 15–20 seconds.
- CopLogicArrest uses the same 2–2.5 second next-action delay, and CopLogicBase checks a 6-second loss-of-verification threshold.
- Both call animations (`arrest_call`, `cmf_so_call_police`) invoke `CopMovement:anim_clbk_police_called` at an animation-authored event; successful calls schedule the weapons-hot transition after 2 seconds, unless the heist raises the alarm by another path. Newer level-specific eligibility and HUD status are kept. No confirmed numeric call duration difference is present in the Lua sources. Actual callback timing needs either the original animation/state machine data or host-side timing logs.
- The black intro reads the supplied 64×64 skull alpha mask once and uses GUI polygons on each new panel. If decoding or polygon creation fails, it uses the native atlas. Check the intro skulls log for U2 or atlas.

## Classic player dodge and hit interval (0.1.26-dev, test)

Compared the original Update 2 PlayerDamage / PlayerTweakData / UpgradesTweakData at `2090684dc27796d60f023a2ddd7d9ef0c1bb120b` with 250.1 at `f5715bdb25303d18d08fe1d1a5e0f0d8b959fde6`. The existing independent dodge rolls are correct: 5% or 15% passive and a separate 25% sprint roll, for 28.75% or 36.25% combined while sprinting. Armor contributes no penalty. Unlike modern dodge, a successful dodge does not modify the damage interval. The remaining modern interval behavior has been replaced by the U2 0.35-second interval, strict previous-damage comparison, and bookkeeping based on the actual armor and health lost. The interval starts only after an accepted hit; a suppression-rejected hit does not start it. This is a historical behavior port, not a guarantee of increased survivability. Modern mission safety checks and explicit special-attack compatibility remain. Run `tests/player_dodge_u2.lua` for mocked entry-point regressions; in-game validation remains pending.

## Grenade crate purchase removal (0.1.26-dev, test)

The exact modern mission asset and preplanning type is `grenade_crate`. Its stage list is emptied before mission assets are generated; the direct and synchronized purchase paths reject that ID. Preplanning points remove only that allowed type before registration, keeping other types (including shared ammo/doctor bag points), all native definitions and mission elements intact. Stale reservations and retry purchases are filtered. Other mission-scripted equipment is not removed.

## Preplanning in the classic briefing (0.1.27-dev, test)

On contracts with a native preplanning map, an additional PREPLANNING tab appears alongside the existing classic tabs. Select it and click the localized open-planning button (or confirm with a controller); the native planning interface opens after its textures are ready. The player is marked not ready before opening, and the briefing releases its texture references on close. Returning uses the native menu stack and retains the existing classic loadout and asset tabs. The grenade crate remains excluded. Normal contracts without planning data retain their original tab layout.

## Original multiplayer roster (0.1.28-dev, test)

The original AI-only roster restriction did not cover the native host join allocator. Both native lobby and in-progress join states call `BaseNetworkSession:check_peer_preferred_character`; this now filters preferences and fallback selection to the original four internal names (`russian`, `german`, `spanish`, `american`). Human peer reservations are excluded even before their units spawn; bots remain available for native drop-in replacement. At the host peer-add boundary no fifth or duplicate human identity can be assigned. Later saved character preferences and character cycling are filtered while all native definitions, assets, protocol fields and mask inventory remain intact. The modern tutorial's scripted Dallas assignment is preserved.

## Strict original playable roster (0.1.30-dev, test)

The standard character enumeration now returns only Dallas, Wolf, Chains and Hoxton, while modern character and mask definitions remain available for map scripting. Native join requests advertise every original name after the user's saved priorities, so a legacy host using the native preference allocator picks another original rather than a random later character if Dallas is occupied. Host-assigned characters are checked at client join, handshake and unit synchronization. If a host sends non-original characters, the client refuses the join or disconnects using the native path; it does not locally remap a networked unit. Install the same test build on every participant and restart the game. If a join fails, the `[OriginalPack U2 roster]` BLT lines on host and client identify the assigned characters and incompatible reply. No matchmaking-key, save-slot or protocol change.

## Later-heist economy (0.1.31-dev, test)

Later loot categories have explicit prices comparable to historical Update 2 bags, replacing the previous blanket 30% multiplier on later native prices. Later loose cash and valuables also use fixed U2-scale values rather than modern difficulty jackpots. The 70 later standard contracts continue to use classic JC-based stage and job rewards, with wrapper-aware day counts; no new cap on secured loot, mission objective changes, or late-game progression changes. See [ECONOMY_AUDIT.md](ECONOMY_AUDIT.md) for each bag base value and all later-contract quotes. Values for post-U2 content are balance choices, not historical prices; live map loot quantities and runtime testing remain pending.

## Remote rejoin and native card atlas (0.1.32-dev, test)

The added U2 hosting unlock mistakenly reached native Steam `is_server_ok`, whose error code 5 shows the heist-locked/VR dialog. Native remote lobby and join confirmation checks now temporarily ignore only the U2 hosting unlock, while preserving genuine native locks, the host's reputation limit, permissions, drop-in policy and supported difficulty checks. Crime.NET's locally hosted contracts still unlock by level. A real multiplayer rejoin should be tested with the same build on all machines.

The earlier distinct custom card-back texture depended on late Lua DB registration. The supplied modern 1024×512 DXT5 atlas now contains the original 128×180 back copied directly at the compressed block level. Other bytes (including the cosmetic face at x=768, y=180) are unchanged. The early Wren loader overrides the existing `guis/textures/pd2/lootscreen/loot_cards` identity; the native loot-screen code uses it without creating a late texture ID. Check the startup log for `[OriginalPack U2] Registered merged native loot card atlas`. As of 0.1.36-dev native card art is the default; see native asset startup isolation below. The previous explicit-disable marker continues to take precedence. The lobby animation disable marker is independent. Reproduce the merge using `tools/merge_classic_card_back.py` and the original and modern DDS inputs.

## Teammate HUD and modern challenges (0.1.33-dev, test)

The native gear-show function explicitly re-enabled grenade widgets after mask-on or drop-in, so the classic HUD now hides them again after native state/equipment updates. The waiting-for-player throwable widget is also hidden. Floating human player labels use the exact original NAME [LEVEL] format and omit the later Infamy badge; briefing and card-drop labels retain their historical round parentheses. Challenge, daily/trophy and side-job progress and rewards are disabled at their managers, as are challenge-specific popups. Ordinary Steam achievements, saved data and mission rewards remain intact.

On Rats day 2, the original suspicious reaction no longer requires a cool gangster for a verified mask-off player, while retaining native orientation, state changes and network suspicion synchronization. Build 0.1.37 integrates the supplied Update 2 world data. See [MAP_RESTORATION_ASSETS.md](MAP_RESTORATION_ASSETS.md) for installation, validation and remaining differences.

## Original in-game chat (0.1.42-dev, test)

HUDChat retains the compact U2 layout and original Latin font pair. Cyrillic and mixed-script lines use the actual unmodified 250.1 HUD chat font (`pd2_small_font`), at 19 units when the old Latin font is 14 (scaled proportionally with UI). This avoids the undersized font caused by the old measurement-based fallback. UTF-8, peer colors, line wrapping, the subtle black outline and scrolling remain intact. The input field switches to the same native Cyrillic font while retaining the no-outline input style and selection. No additional fonts, textures or resource hooks are required. In-game visual size still needs confirmation.

## Seasonal menu (0.1.39-dev)

The menu again uses native event setup and cleanup, including the Christmas tree when the event is active.

## Native asset startup isolation (0.1.36-dev, test)

For the reported `BLTAbstractDataStore::set_asynchronous_completion_callback called - async unimplemented!` error, use the default native resource path. Neither Wren plain-file override is registered without its explicit enable marker. The older disable markers still take precedence. The old animation and card texture data remain in the mod as sources; ordinary classic Lua functionality is retained. Do not enable the experimental file hooks until native startup is confirmed. The log does not identify which asset caused the native abort.

## Preplanning-only assets in the classic briefing (0.1.37-dev, test)

Some modern stages have no entries in MissionAssetsManager because their assets are registered as mission elements in PrePlanningManager. The ASSETS tab now shows a compact preview of those registered enabled types and opens the native planning screen using its existing shared texture lifecycle. The map remains responsible for purchase cost, budget, player votes and position choice. Ordinary assets continue to use the classic asset list and purchase system; no map resources are changed.

## Classic police hostage cap (0.1.38-dev, test)

Update 2's CopLogicIdle.on_intimidated gates new police surrender on `police_hostage_count() < 1` before checking the aggressor's skill. The recreation restores that exact police-only, team-wide cap at the native GroupAIStateBase predicate. The modern surrender state accounts for a hostage immediately, so its slot is reserved while the animation proceeds and released through normal death, escape, trade or conversion. Civilians and existing converted cops do not consume the slot. Native network synchronization and skill checks are unchanged.

## Local checks for 0.1.39-dev

Run `luajit tests/santa_reference.lua /path/to/250.1` and `luajit tests/ownership_reference.lua /path/to/250.1` from the mod folder. The former uses native AI table initialization with the Santa's Workshop level settings. The latter uses 250.1 mask and package definitions and simulated entitlements. Use `texlua tests/four_stores_atm.lua` for both placement records. These tests cannot confirm game rendering, physical spawns or live platform ownership responses.
