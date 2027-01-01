## 0.1.99-dev (test only)
- Disable the test ringtone from 0.1.98 after user confirmed it is not the desired Update 23–24 signal. Native pager call audio is restored until the correct original recording is available.

## 0.1.98-dev (test only)
- Restore the classic pager call tone using the 52 original ringtone streams preserved by [Cash.net] Broxton, all present in the supplied 250.1 asset manifest. Use native DB entries inside Original-Pack to retain the modern SuperBLT streaming/prefetch compatibility path; no operator VO changed.

## 0.1.97-dev (test only)
- Restore the original U2 saw lock-damage multiplier (x4) and blade consumption (5/10/15 + random 1–10 for surfaces/skilled NPCs/unskilled NPCs). Native collision, lock synchronization, damage clamp, statistics and raycast remain intact.

## 0.1.96-dev (test only)
- Complete historical mission asset audit against pinned U2 and 250.1 sources for all original heists, including Pro/bank variants and six escape levels. All 59 original purchase/info definitions match; explicitly restrict historical escapes to their original risk cards.

## 0.1.95-dev (test only)
- Set all thirteen mission/event boss and Captain Winters archetypes to half green Bulldozer HP (625 HP), independent of difficulty/player count, preserving other combat mechanics.
- Ignore vanilla saved difficulty filter for Crime.NET local contract generation and Steam/Epic matchmaking. The vanilla setting is never overwritten; other filters and the Update 2 hosting difficulty cap remain intact.

## 0.1.94-dev (test only)
- Saiga Bulldozers now use the native very_slow movement preset; green Bulldozers retain their existing slow profile. All other Update 13 Saiga stats are unchanged.

## 0.1.93-dev (test only)
- Identify Saiga Bulldozers from the equipped NPC weapon on an existing tank unit and apply the original Update 13 combat values per unit and per weapon. Shared tank data, green Bulldozers and U2 spawn groups remain unchanged.

## 0.1.92-dev (test only)
- Native merge for Nightclub, Mallcrasher, Jewelry Store and Ukrainian Job with 46 additive original geometry entries and 129 original DDS files. Restore four solid ceilings in both jewelry maps, original pole meshes/textures and the Mallcrasher escape van including its original sequence table and animations. Jewelry native world table comparison and in-game validation pending.

## 0.1.91-dev (test only)
- Preliminary native merge for all five historical escape stages, retaining all authored mission links and placement IDs; restore 122 original baked light projections and four domes. Awaiting historical model pairs and game validation.

## 0.1.75-dev (test only)
- Port both Big Oil days using the original U2 geometry, scripts, nav, cover, brush and wires. Restore the original morning first day and historical day 2 lighting. Native renderer and identical portal shapes retained; identical placements use current render flags. Restore 5496 static objects, 2708 mission elements, 2999 brush instances. Optional original Day 1 DDS package restores the relocated projection lamps and correct dome, without risky late native texture registration.

## 0.1.74-dev (test only)
- Fix Watchdogs day 1 fallback reported in-game: map the two retired shield dummy assets to the exact U2 CS_shield native resource if the original is absent. Retain their positions and script links.

## 0.1.73-dev (test only)
- Port both Watchdogs stages using the supplied U2 and native 250.1 data. Restore 6432 original static placements, 150 wires, 2283 brush instances and 1543 mission elements. Preserve native renderer, portal shapes, unchanged projection data and original daytime/night sequence. Use verified native substitutes only when the old pole/wall/light/civilian name is unavailable. Restore 9 starting bags, original doors and paths; later-only warehouse power, high-difficulty geometry, modern collectibles, and alternate day/night geometry are excluded by the restored original scripts/placements. No unrelated maps or audio modified.

## 0.1.72-dev (test only)
- Adapt the classic carry frame to the measured localized loot name. The minimum stays 142x56, the box expands left for longer names and shrinks back for shorter names, preserving the old font, corners, throw prompt and native animation.

## 0.1.71-dev (test only)
- Enable the same historical U2 Bain ingredient voices on Cook Off (rat), which shares the native narr_alex1 package with Rats day 1. Lab Rats (nail), unrelated voices, native mission scripts and mute rules remain untouched.

## 0.1.70-dev (test only)
- Rats day 1: restore the exact six native 250.1 can_not_be_muted flags on the historical ingredient dialogue mission elements. Cooking instructions are audible with Mute Contractor VO enabled; optional dialogue, Lab Rats and other contracts retain native mute behavior.

## 0.1.69-dev (test only)
- Added 28 original Update 2 English Bain cooking recordings from the supplied streams. Six additive Wwise 145 events are selected only on Rats day 1 (alex_1); Lab Rats, Cook Off and all other native dialogue retain original event IDs. No external streamed WEM lookups are required. In-game validation pending.

# Changelog

## 0.1.0-dev - Update_2-250.1-Recreation

- Rebased the working port directly on `Jamemes/Original-Pack` branch `Update_2`.
- Kept its Update 2 UI/gameplay implementation and compatibility-audited source instead of the previous experimental bootstrap architecture.
- Kept progress and backup save slots isolated at slot `99`; standard slot `98` is unchanged.
- Added isolated matchmaking key `payday2_original_pack_update_2` for the base and Steam matchmaking classes.
- Runtime validation remains pending.

- Replaced the overly broad static 266-part list with a startup filter in `WeaponFactoryManager`. The Black Market now keeps only parts used by at least one of the 26 weapons in the existing Update 2 whitelist, matching the card-drop filtering in `lootdropmanager.lua`. Direct DLC, achievement, and event grants of excluded parts are blocked by `BlackMarketManager:add_to_inventory`. Modern factory definitions are preserved internally.

## 0.1.1-dev - DLC verification crash fix

- Fixed the weapon-mod whitelist so it no longer deletes entries from `tweak_data.blackmarket.weapon_mods`. `GenericDLCManager:give_missing_package()` needs those entries to validate DLC rewards; removing them caused a nil `entry` crash during profile load.
- Filtered the actual modification choices returned by `BlackMarketManager:get_dropable_mods_by_weapon_id` instead, while retaining the source tweak data intact.
- Applied the same Update 2 part whitelist to card rewards and direct inventory grants.
- Removed the obsolete `WeaponFactoryManager` hook and file.

## 0.1.2-dev - Update 2 weapon balance and Visibility

- Restored legacy weapon stat tables and numerical attachment stats for all 26 weapons and 265 retained historical factory parts; the missing Saiga magazine definition was not reintroduced.
- Adapted old weapon spread and shotgun damage falloff to the modern weapon base while retaining modern resources and required fields.
- Fixed the legacy deployable inventory bypassing the whitelist, corrected the equip callback, and guarded late equipment acquisition/loadouts/runtime grants without deleting native definitions or mission equipment.
- Reinstated the old Visibility label, gear/armor calculation, lookup, detection multipliers, suspicion skills, camouflage and interaction bonus, including remote player load handling. Kept the modern network protocol.
- Left mask drops and character icons unchanged.
- Added standalone regression checks; actual game and network tests remain pending.

## 0.1.3-dev - Classic detection and contract progression

- Restored the historical camera cone/range, notice interpolation and suspicion timing; NPC notice and suspicion use the original distance curve, occlusion handling and law/gangster thresholds with modern engine interfaces.
- Restored Update 2's two-state observer waypoints and central detection meter timing with existing HUD assets and modern synchronization.
- Restored the old JC/star curve and launch-era contract metadata; added progressive level gates to the complete modern regular contract catalog without deleting any existing job indices, DLC data or mission resources.
- Reactivated the eight original selectable Pro Jobs, appended four missing pro variants, kept modern Big Oil wrappers, enforced native Pro Job failure and restart behavior, and restored additive old day bonuses on the modern XP base.
- Fixed wrapper mission counts, safe higher-JC payout lookups and real XP estimates in the original contract windows.
- Blocked stale or locked self-hosted contract selection/purchase without blocking joining existing lobbies.
- Added standalone detection, HUD, progression, contract access and Pro Job integration checks. Live game validation remains pending.

## 0.1.4-dev - Results wallet and ATM hotfix

- Fix the mission-end wallet crash when the old three-row wallet has no Continental Coins icon/text.
- Make the modern wallet visibility, refresh and blur entry points compatible with missing objects without adding a modern wallet row.
- Disable the ECM ATM interaction on select, use and synchronized completion; keep normal ECM door and saw interactions.
- Add seven mocked wallet and interaction regression checks.

## 0.1.5-dev - Classic experience and enemy balance

- Restore U2 stage/job XP, risk and level penalties, team/skill/failure and day/Pro Job bonuses for the full modern contract catalog. Disable objective XP accumulation and remove modern flat Pro/heat/stealth/Infamy reward additions from the classic award calculation.
- Restore weapon descriptions for all 26 weapons with original localization IDs and fallback descriptions when native localized strings are missing.
- Restore historic combat profiles, NPC weapon balance, aim/fire logic and target priority for classic enemies, with native compatibility paths for modern scripted archetypes.
- Restore U2 ambient enemy group composition, special unit limits, force/pools, assault timings and retreat behavior. Preserve native forced/scripted spawns, modern level/faction assets and dedicated special-mode waves.
- Refresh classic group data and character balance after difficulty reinitialization; guard missing spawn categories/units.
- Add standalone XP, description, combat and wave tests; replace superseded partial XP tests. Live game validation remains pending.

## 0.1.6-dev - Assault spawn objective hotfix

- Fix the reported nil `element` crash when a queued mission special-objective group is reassigned to assault/retire before all its units spawn.
- Regenerate the current native area objective when the old SO element is gone; preserve per-unit mission SO selection and abandon only an unrecoverable queued group.
- Extend spawn regression checks to native and classic queues. All 16 wave checks pass; live game validation remains pending.

## 0.1.7-dev - Classic economy, crew and difficulty selection

- Restore the original Update 2 payout and loot curves, including the original difficulty addends, player level correction, crew bonus, flat stage and final job payments, and cash/offshore split. Keep the already-restored historical XP calculation; objective XP remains disabled.
- Restore original mandatory and additional bag rewards, loose loot and card cash values. Adapt later mission-only bag values to the historical economy without deleting carry types or contracts. Award the original stage before an escape and avoid an extra escape payout. Keep the modern broker available for free, subject to existing contract access rules.
- Restore original purchase, sale, attachment, refund and mask crafting values using the U2 pricing tables, original item values, level unlock prices and skill discounts. Keep loot rarity, mask drops and character icons unchanged. Preserve native fallback for later-only items and expansion slots.
- Route the classic four-argument fitted weapon part removal callback to the native removal operation instead of the modern inventory sale API.
- Restore classic crew health, bleedout, regeneration, hurt, movement, firing and weapon profiles. Use the original default crew loadouts with modern asset references; disable later crew abilities, skills and flashbangs while retaining native networking and save/load interfaces.
- Restrict selectable/hosted/searched/joined difficulties to Normal, Hard, Very Hard and Overkill; leave native difficulty definitions and IDs intact. A single policy table controls availability, including possible future Death Wish support.
- Add standalone economy, crew, shop and difficulty regression checks; retain all previous tests. Live game validation remains pending.

## 0.1.8-dev - Briefing and Crime.NET safety hotfix

- Fix the reported `DescriptionItem:set_description_text` nil access on the modern whisper-mode callback: use the actual nested description scroll panel for replacement and append, recalculate text height and scrollbar borders, and ignore already-destroyed or uninitialized tab panels.
- Enforce the existing difficulty policy at generated, cached, forced, activated and rendered random Crime.NET contracts. Keep active preset indices/timers stable and refresh stale visible markers; reject unsupported server difficulties. Death Wish remains independently configurable for the future.
- Add briefing and random-contract boundary regressions; live game validation pending.

## 0.1.9-dev - Classic in-game HUD, skills, armor and stealth

- Restore the Update 2 teammate HUD geometry, weapon-selection tabs, classic equipment counters, colored callsigns, uppercase names and immediate health/armor rendering. Hide downs, throwable and fire-mode indicators while retaining native callback objects and network handling.
- Disable fire-mode switching for the 26 historical guns, restore their original fixed firing modes even after attachment changes or old saved fire-mode selections, and block input before it interrupts shooting.
- Limit Team AI to two bots while retaining four human slots, native loadout/network handling, mission spawning and valid custody respawns.
- Audit the 84 original skills and 203 upgrade IDs, restore original values, six-tier point/affordability gates and relevant native effect adapters. Restore additive mine quantities, placement-only Bulletstorm, ECM battery/feedback values and disable late pickup/retrigger effects.
- Restore historic movement speed and armor penalties for all seven armor tiers, independent passive/running dodge, original stamina, armor/regen and carry multipliers; maintain native movement synchronization and mission-specific states.
- Restore the shared generic loading-screen background and omit job art, hints and controller hints while preserving the native loading thread and assets.
- Restore three-step stealth domination (hands up, kneel, cuffs) without starting a pager on living surrendered guards. Keep normal corpse pager, loud surrender and final network/hostage registration.
- Pin the original default escape van cosmetic (default, mat_normal) for compatible vans without replacing scripted/custom vehicles or their authored assets.
- Fix the recurring native spawn crash inside the actual per-unit spawn loop; re-read the current objective after the mission spawn callback and after SO selection, preserve scheduling, drop orphan units safely, remove queue entries by identity, and emit a hook-load marker for diagnostics.
- Add standalone HUD, firing mode, crew cap, skills, armor, loading, stealth domination and van checks. Live game validation remains pending.

## 0.1.10-dev - Difficulty policy startup hotfix

- Fix the reported `multichoice.lua:19` nil policy crash during menu initialization when the game loader executes a Lua chunk without forwarding its return value.
- Initialize the shared policy globally and read it explicitly in all seven difficulty hooks; preserve the original difficulty IDs, Overkill cap, preset enforcement, matchmaking and future Death Wish configuration.
- Exercise a cold menu boot and Crime.NET with a mocked void-return `dofile` loader. Live game validation remains pending.

## 0.1.11-dev - Digest-safe economy and Crime.NET rendering

- Fix both reported runtime failures: classic Crime.NET marker creation (`money_job_stars`) and Black Market weapon slot resale (`base_value`) received encoded tweak-data strings instead of numbers.
- Decode monetary scalars at every historical payout, purchase, modification, refund, crafting and sale read boundary. Keep native digested tables and raw pre-digest initialization supported; do not change historical prices or loot probabilities.
- Handle the same native digest representation in the Update 2 XP calculation, including difficulty, level, day, failure and crew values. Objective XP remains disabled.
- Reproduce both exact reported arithmetic failures using the previous code with a simulated opaque digest. Add an end-to-end regression exercising native Crime.NET generation/update and the actual legacy marker GUI for five player levels and three filters; test actual native weapon slot resale and shop transactions. The 70,560 payout and 150,528 XP reference cases and 1,260 Black Market comparisons pass using encoded data. Live game validation remains pending.

## 0.1.12-dev - Original crew, mod menus and combat feedback

- Restore stock SuperBLT Mods, Mod Options and available keybinds in main Options immediately after Clear Progress and a divider; restore Mod Options/keybinds in pause Options and remove duplicate/direct BLT main-menu items without adding the standalone BLT window. Keep native BLT destination nodes and callbacks.
- Treat zero initial NPC/camera notice progress as clear rather than starting a question mark or eye. Already alerted NPCs no longer create blue suspicion indicators. Preserve genuine masked/casing detection, native identification, red alarm and network synchronization.
- Restrict AI selection, stage continuation and replacement to the four original internal character IDs (Dallas, Wolf, Chains and american/Hoxton); keep later characters selectable by humans and the existing two-bot cap. Rename Houston to Hoxton in display strings and switch the addressed-character callout suffix to the original d, preserving current asset and network IDs.
- Restore white names beside the colored callsign dots. Keep native callsign colors/alpha and the existing uppercase teammate layout.
- Prevent tied-hostage move/follow and stay interactions at selection, activation, local and synchronization boundaries, including authoritative brain commands. Preserve tying, domination, custody trade, release and scripted cleanup.
- Restore Update 2 hit feedback, original directional HUD flashes, white-to-red 0.6-second fade and the original LUT hit pulse rather than the modern accessibility hit overlay. Restore classic police flashbang launch/bounce timing, priority, lifetime, original blindness and tinnitus while retaining current assets, RPC/cleanup and explicit accessibility flash color. Compose hit and police-flash LUT values in a single ordered dispatcher.
- Add five new regression suites and extend crew/HUD tests; all 31 standalone Lua harnesses and 154 Lua syntax checks pass. In-game visual/audio, menu and multiplayer verification remain pending.

## 0.1.13-dev - Native ModWorkshop, SuperBLT GUI and detection range

- Restore the actual built-in Update 249+ ModWorkshop browser, distinct from SuperBLT Mods. Move its original game-defined menu item from Main into Options directly after Clear Progress and the divider, retaining its native destination, filters, callbacks and localization.
- Fix the reported blank SuperBLT Mods GUI and `close_blt_mods_gui` nil crash. The old full MenuComponentManager initializer replaced native registrations and could discard SuperBLT's initialization hook. Delegate to the original initializer, changing only the old Skills component. Preserve existing Mods and Mod Options entries and omit the separate BLT notification window in Main. Remove the superseded BLT row normalizer.
- Restore the historical neutral/idle detection profile for classic NPCs when a modern mission objective overrides the idle profile with different range/FOV/delay data. Keep original forced-attention and modern-only mission roles. Preserve actual Update 2 visibility formula, detection accumulation, LOS and FOV.
- Use the actual equipped local kit on mission initialization rather than a potentially stale peer outfit. During remote load, use the synchronized equipment multiplier before a subsequent outfit update. Preserve the original reciprocal detection/suspicion relationship and skills; switch casing to indexed native mask-off attention IDs so modern replication remains valid.
- Add capped diagnostic lines (`[OriginalPack U2 notice]`) for real positive masked guard observations, including observer, distance, effective range, preset, progress and state.
- New and extended tests cover native ModWorkshop placement, actual component initialization and BLT close callbacks, historical calm guard effective range, crouch, angle/LOS, stale outfit startup and native casing indices. All 32 standalone Lua suites and 154 Lua files pass. Live validation remains pending.

## 0.1.14-dev - Classic interface and gameplay corrections

- Close and unregister the native ModWorkshop browser before returning to the classic Options node (which does not declare menu components). Keep nested filters and SuperBLT Mods/Mod Options intact.
- Restore the classic Skills interface by preserving the distinct native skilltree and skilltree_new component lifecycle flags. Neither inactive component can close the active interface after creation.
- Suppress the modern Crime.NET sidebar without changing contract generation, filters or native network flow.
- Restore the Update 2 in-heist TAB statistics screen: side panels, objectives, day and contract details, loot bag rows, risk/stars, player XP ring and original transitions. Preserve native special-mode layouts and modern wrapped-job data.
- Mirror firearm inventory/shop and briefing icons to face right, without changing attachment, mask, armor or equipment icons.
- Restore the classic black pre-mission intro, including the original gold skull row, risk label positioning and host continue prompt. Keep native readiness and multiplayer synchronization; hide modern loading progress/spinner on regular jobs.
- Restore the original 142x56 carried-loot frame and hide the hostage counter during assault until the assault-bar close animation finishes.
- Remove the modern chance of gaining cable ties from loose ammo pickups; preserve ammo, health/team effects, achievements and replication.
- Exclude all six known cloaker variants from later-era AI categories, scripted spawns, dynamic enemy parameters and placed units, substituting ordinary faction SWAT. Keep mission IDs, native spawn callbacks and the authentic U2 FBI suit group.
- Restore the original stage-end HUD: old money counting, the experience bonus sequence, level progress ring, skill-point animation, package unlocks and three summary/crew/personal tabs. Use the already-awarded modern data and historical economy/XP calculations without paying or granting experience again; preserve native continue/card-drop flow and special-mode fallback.
- Validation: 41 standalone Lua regression suites, 178 Lua syntax checks, and 89 unique hook registrations with valid script/dispatcher paths. These tests use source fixtures/mocked game APIs; Windows in-game and multiplayer validation remains pending.

## 0.1.15-dev - In-game interface follow-up

- Connect the classic TAB statistics screen to the actual 250.1 `NewHudStatsScreen` require path instead of the obsolete `HUDStatsScreen` file.
- Add an idempotent HUDManagerPD2 fallback and initialize the current ExtendedPanel base for classic TAB. Validate real require dispatch and native manager setup/show/hide/update lifecycle instead of only directly loading the port's class.
- Restore Update 2 carddrop reveal presentation, historic mask/weapon/cash faces, player labels/spacing and quality localization without changing real reward type or RNG, network or selection. Both versions reference the identical card-back atlas and texture rectangle; original binary artwork was not available.
- Update in-heist Edit Game Settings to match the original port's classic rows, using the old tickbox for Drop-in and historical multi-choice geometry. Retain the four classic lobby rows and native numeric matchmaking callbacks.
- Keep the native downed-teammate countdown: the pinned Update 2 and 250.1 implementations use the same condition icon, geometry, countdown font, color and red flash thresholds, and the same `guis/textures/hud_icons` atlas coordinates. Restoring differing binary artwork requires the original Update 2 atlas rather than arbitrary code changes.
- Log `[OriginalPack U2] classic TAB stats screen initialized` once when the classic HUD successfully initializes, to distinguish runtime loading from isolated tests.
- Validation: 43 standalone Lua suites, 183 Lua syntax checks and 91 unique valid source hooks. No live Windows game or original binary texture render verification.

## 0.1.16-dev - Original card back, native skin faces preserved

- Bundle the user-supplied original Update 2 512x512 DXT5 loot card atlas, unchanged, under a distinct texture ID. Use its original 128x180 top-left rectangle only when creating the card back and backing glow.
- Keep the modern loot_cards atlas untouched, including the weapon/armor skin cosmetic face at x=768, y=180. Preserve rewards, actual card categories, other face textures, asynchronous reveal and multiplayer behavior.
- Register the custom texture once, with native card-back fallback and diagnostic log if the asset is unavailable. Extend the native create_peer and reveal regression to verify all twelve backs and cosmetic faces for immediate and delayed rewards.
- Validation: all 43 Lua suites and 183 Lua syntax checks pass; the bundled texture is byte-for-byte identical to the supplied file. In-game texture rendering remains to be confirmed.

## 0.1.17-dev - TAB experience crash and lobby tickbox tint

- Fix the TAB statistics screen crash when `get_xp_dissected` returns both the XP total and its breakdown. Capture only the total before calling `tonumber`, preserving the classic estimated XP and level-up presentation.
- Tint Update 2 lobby Drop-in and Team AI tickboxes blue, with half opacity when unselected and full opacity when highlighted. Preserve native disabled styles, texture rectangles and numeric callbacks; leave unrelated menu toggles unchanged.
- Extend the actual TAB show/hide lifecycle regression with the two-value XP contract, level-up and missing-XP cases, and exercise lobby toggle reload/highlight/fade and disabled states.

## 0.1.18-dev - Classic sprint alerts, team AI bags and enemy entry points

- Restore Update 2's sprint footstep event with its original movement thresholds, 450-unit full-input radius, head-height origin, civilian/enemy access filter and pre-assault gating. Preserve current movement synchronization and the native immediate civilian/guard alert callbacks. Restore the historical wall obstruction check for footsteps without altering other alert types.
- Disable the later team AI bag-catching/pickup behavior on host and clients, including direct and replicated bag links and AI carry state. Keep player bag interactions, enemy loot theft, physics, expiry and cleanup native.
- Block the ten confirmed modern vent, manhole, hatch and crawl-out enemy spawn redirects. Exclude those points from mixed/empty ambient, direct, forced and preferred spawn lists before group scheduling; retain ordinary points and native mission outputs. Keep existing no-Cloaker and guarded group-spawn logic intact.
- Regression tests exercise native movement, alert propagation and civilian/guard response; bag catch and network link entrypoints; and direct, ordered, random, preferred and queued group spawns. Map-specific unlabelled spawn points and live game rendering remain unverified.
- Validation: 46 standalone Lua suites, 191 syntax checks, 95 unique manifest hooks, and valid static dofile references.

## 0.1.19-dev - Classic lobby poses, wallet-safe chat and map grading

- Restore the original four lobby peer-slot idle pose selections through the current native menu character initializer. Remove the later weapon and Infamy-card pose selection and clean up their props while preserving current outfits, mask, armor, cosmetics, deployable, peer updates and positions. Inventory and crew previews remain native. Frame-exact 2013 animation replacement needs the original `anims/shared/special/criminal_idle_1.animation` through `criminal_idle_4.animation` resources.
- Keep the original menu chat bottom offset of 70 safe-rect units. Lift it only enough to clear the visible wallet rows by four units, honoring explicit offsets, resolution changes and all menu context transitions. The in-heist HUD chat remains unchanged.
- Restore the Update 2 authored map color-grading selection rule for 26 original playable stage IDs and their verified world paths. Keep newer maps and alternate modern variants on their native path; do not alter HDR adaptation, persistent video preferences, gameplay flashbang or hit effects. Original map-specific sun/fog/exposure, environment areas, light colors/intensities and renderer/shaders cannot be recovered from Lua alone; exact lighting requires original environment and world/continent resources plus compatible shader assets and in-game verification.
- Change isolated cloud progress and local backup from slot 99 to 90 after auditing 13 public mods' fixed save slots and indexed Lua references. Slot 99 conflicts with Classic Skill Trees Pre-U100; no fixed 90 assignment was found. Keep vanilla 98, old 99, VR 96 and matchmaking key untouched; prevent unrelated VR-beta progress import into the new slot. No automatic migration or deletion. See README for pinned audit sources and safe manual migration.
- Validation: 50 standalone Lua suites, 197 Lua syntax checks, 95 unique valid manifest hooks, and valid static dofile references. Live game verification remains pending.

## 0.1.20-dev - Lobby creation hang and later feature popups

- Fix two reproducible hang paths in the 0.1.19 wallet/chat layout: a self-parenting or cyclic GUI root could make ancestor traversal infinite; re-running the hook could recapture its own position wrapper and recurse. Bound and track traversal, retain native method references, and make wallet/component hooks reload-safe. Keep the original wallet-safe chat placement.
- Avoid restarting lobby idle animations on every asynchronous outfit refresh. Native character setup establishes the classic peer-slot idle; only reset when an existing later weapon/card prop is removed. Guard missing session and local peer during teardown.
- Suppress 23 verified optional modern feature announcements (new career, perk decks, Infamy 2.0, promotions, events, Tango etc.), both automatic new-safehouse invitations and the informational external DLC item-list popup. Normal DLC entitlement/grant paths, mandatory policy/telemetry choices, save/error/invalid-item warnings, native Crime.NET effects and custom mod features remain intact. Do not change announcement counters or assume user consent.
- Validation: 51 standalone Lua suites, 199 Lua syntax checks, 96 unique valid manifest hooks, and valid static dofile references. The earlier hang conditions reproduce under the bounded regression fixtures; live Windows lobby creation remains unverified.

## 0.1.21-dev - Original Update 2 lobby animation resources

- Bundle the four user-supplied original compressed Diesel `criminal_idle_1.animation` through `criminal_idle_4.animation` streams byte-for-byte. Register replacements for the exact `anims/shared/special/criminal_idle_*` IDs through SuperBLT's early Wren asset hook API, before menu packages load. This replaces the actual animations rather than merely selecting the contemporary husk idle parameters.
- Keep the classic lobby pose routing, modern cosmetic/peer handling, and 0.1.20 hang fixes. Use the native animations if the four-file set is incomplete, and log registration/fallback. No other animation IDs are replaced. A full game restart is required.
- Confirm all four supplied sizes, SHA-256 digests, zlib streams, Diesel header/decoded sizes; execute the actual Wren module against a mocked native asset API for four-file registration and missing-file fallback. 250.1 live renderer and 64-bit animation playback still require in-game verification.
- Validation: 51 Lua suites, 199 Lua syntax checks, 96 unique source hooks, Python animation integrity and Wren module smoke tests passed.

## 0.1.22-dev - Convert legacy lobby animations to Diesel 3.0 x64

- Fix the legacy animation container incompatibility responsible for the 0.1.21 package-loading access violation. The supplied streams are zlib-wrapped Diesel 2.x x32 animations with 60-byte headers and 32-bit pointers; Diesel 3.0 x64 requires raw 120-byte headers, 64-bit counts/offsets, aligned motion blocks and raw output. Convert the exact four files using the supported formats documented in Perry's MIT-licensed PD2 x64 Converter (pinned source and license in repo).
- Preserve the four source streams unchanged and load only the converted raw x64 resources under a separate directory. Decode and compare each object's name, duration, flags, events, and position/rotation keyframe payload bytes between both layouts; all match. No animation keyframes or cosmetic logic are changed.
- Add a safe opt-out marker `disable_lobby_animations.txt` in the mod root. When present, or if any converted file is missing, the early asset loader registers no overrides. The old compressed x32 resources are never registered by the new loader.
- Validation: all 51 Lua suites / 199 syntax checks, full conversion and record-preservation test, and Wren four-file/missing-file/disabled-marker tests pass. Live 250.1 package loading and animation playback remain unverified.

## 0.1.23-dev - Remove later map collectibles, SWAT turrets and ATM ECM icon

- Exclude 30 exact asset IDs for the eighth-anniversary statues, the four Enter the Gungeon figures, Arbiter/Tango key and case variants, and Gage packages in all map placements, delayed loading, generic mission spawns and sequence spawns. Keep regular mission keys, loot, equipment and unrelated assets intact.
- Stop Gage assignment generation and pickup progress, including per-heist quantity overrides. Preserve native saved challenge records; no Gage experience multiplier applies.
- Suppress SWAT, ceiling and crate automatic turret modules using the native disable and parent mission callbacks before they can fire; hide their models, including drop-in restoration. Keep ordinary vans, player sentries and dedicated objective AA/manned turrets.
- Disable the ATM-specific ECM interaction's actual activation, contour and HUD prompt as well as its selection and use. Ordinary ATM/saw interactions and ECM security doors remain available.
- Validation: 52 standalone Lua suites, 206 Lua syntax checks and the exact 250.1 ATM activation/contour regression passed. Actual per-map visuals, scripted turret sequences and multiplayer remain to be tested.

## 0.1.24-dev - TEST ONLY: ATM model icon

- Hide the exact ATM jammer child unit's `g_icon` and `g_icon_lod1` geometry independently from the native interaction contour (which was insufficient on its own). Keep the parent ATM, saw icon, ordinary interactions and the mission unit/sequence links intact.
- Reapply the geometry hide at interaction initialization, activation, tweak-data changes and contour refresh. Add regression cases for both LODs, missing objects and unrelated doors.
- The development build has no automatic-update entry and must not be promoted until explicitly approved. The public release remains pinned to 0.1.22-dev.
- Validation: 52 standalone Lua test suites, including 12 wallet/ATM regressions; actual ATM model rendering must be checked in-game.

## 0.1.25-dev - TEST ONLY: optional original blackscreen skull texture

- Compare Update 2 and 250.1's call timing scripts. The civilian alert delay, call attempt/retry timing, police action delay, lost-visibility threshold and post-call loud transition are unchanged. Both versions delegate the actual call completion to an animation event. Leave gameplay timing unchanged rather than guessing a value without the original animation/state-machine assets or measured game logs.
- Add an optional dedicated texture ID for the original U2 blackscreen skull artwork, with native fallback if the texture is absent or registration fails. Only the black mission introduction uses it; other difficulty icons remain native. The original texture file still needs to be supplied.
- Extend the blackscreen regression for absent, failed and successfully registered original texture data. Test build only; published auto-updates are unchanged.

## 0.1.26-dev - TEST ONLY: classic player dodge and bullet hit intervals

- Verify U2's independent passive (5%/15%) and sprint (25%) dodge rolls and retain the armor-independent behavior already present in the mod. Dodge is evaluated before hit interval filtering and does not update the interval.
- Restore the U2 0.35-second player damage interval (250.1 defaults to 0.45), strict comparison against the previous damage, and recording of actual armor plus health lost only after damage is applied. Suppression-rejected hits no longer start an interval; native bleedout processing already records actual loss.
- Preserve the modern engine's damage eligibility, mission invulnerability, networking and explicit armor-piercing/suppression-bypass compatibility. No artificial dodge multiplier or guaranteed dodge streak is added.
- Add entry-point regression tests for rapid bullet sequences, dodge roll order, interval boundaries, armor breaks, suppression and bleedout. Live game validation remains pending.
- Remove the Gage grenade case from all normal mission asset purchases and preplanning locations. Prevent direct/client/server reservations and stale rebuy/sync entries, retaining the native definitions, shared placement points, other purchased assets, and mission-scripted equipment.

## 0.1.27-dev - TEST ONLY: preplanning in the classic mission briefing

- Add a localized PREPLANNING tab to the classic briefing only for missions with native planning data. Keep DESCRIPTION, ASSETS, LOADOUT and TEAM LOADOUT intact, along with their original tab indices.
- Use the existing native planning menu/map, peer reservation, budget, voting and return flow; preload map textures, release them when the briefing closes and unready the player before opening.
- Support mouse click, confirm and the native controller planning shortcut. Prevent a loading click from toggling Ready. Fit localized captions using the classic compact tab layout.
- Retain the 0.1.26-dev grenade case purchase restriction.

## 0.1.28-dev - TEST ONLY: original character assignment in multiplayer

- Fix the lobby and drop-in host character allocator, which previously selected later characters (including Ethan) when an original preference was occupied. Both player and bot assignment now use Dallas, Wolf, Chains and original Hoxton only.
- Honor the joining player's free original preferences, then choose among the remaining original identities without duplicating an existing human. Preserve AI-to-human replacement on drop-in and reject an exhausted roster at the host peer-add boundary.
- Prevent automatic AI selection from using a pending human's already-reserved identity. Keep the two-bot cap and explicit native custody/peer-replacement paths.
- Filter older saved preferences, equipped character flags, and character cycling to the original crew without changing native character definitions, IDs, masks or the network protocol.
- Add mocked host lobby/drop-in, old save and pending-player regression checks. Live multiplayer validation remains pending.

## 0.1.29-dev - TEST ONLY: original blackscreen skull artwork

- Bundle the supplied original Update 2 risk skull texture, unchanged (64×64 DXT5 DDS), under the dedicated blackscreen texture ID. Retain the existing classic gold tint, layout, and native fallback.
- Verify the included DDS header and actual asset path in the blackscreen regression. Other difficulty icons and the public updater remain unchanged.
- Live Diesel 3 rendering remains to be verified.

## 0.1.30-dev - TEST ONLY: original four playable characters, including clients

- Restrict the native playable-character enumeration and automatic free-character selection to Dallas, Wolf, Chains and launch-era Hoxton. Keep native registry/asset definitions for compatibility with modern heists.
- Advertise all four original IDs in the client's join preference string, preserving the user's actual saved preferences first. Older hosts no longer fall back to a later character when the preferred original is occupied.
- Validate host-authoritative client join replies and subsequent peer handshakes; reject assignments outside the four-character roster or duplicate human identities using native failure/disconnect handling. Reject later-character unit synchronization from an incompatible host. Never locally rename a network character.
- Add host allocation logs and regressions for older hosts, occupied Dallas, lobby/drop-in join replies, later or duplicate characters, and native unit synchronization.
- Use this build on both host and clients for a consistent roster. The public release and updater are unchanged. Live multiplayer validation remains pending.

## 0.1.31-dev - TEST ONLY: later-heist economy review

- Replace the blanket 30% modern-price conversion for later loot with explicit Update 2-scale bag values. All original bag values stay unchanged. Half meth is worth 300 versus 600 for full meth; alternate cash, gold and cocaine bags use the original values. Rare unique loot, vehicles and staged server rewards retain a moderate premium rather than dominating the entire payout.
- Rebalance later loose-loot pickups (including casino slot payouts and cash buckets) to fixed, comparable original gross pickup values. Original pickups and explicit mission multipliers remain intact.
- Audit 61 bag-value keys and all 124 native carry definitions, plus 70 indexed later regular contracts at the four supported difficulties. Preserve classic job-class curves, player-level and crew bonuses, stage/final-job pay and no bag-count restriction. Fix direct contract estimates for variation wrappers with multi-day chains; retain modern job IDs, progression and mission objectives.
- Add the full `ECONOMY_AUDIT.md` and regression coverage for 280 later-contract difficulty quotes, bag balance, level limits and final-day loot. Live heist loot quantities and completion-time balance still require in-game validation.
- Test only; published auto-updates are unchanged.

## 0.1.32-dev - TEST ONLY: rejoining active heists and card rendering

- Fix the erroneous "Not available in VR" rejection on joining/rejoining an existing lobby. Native Steam matchmaking reads NarrativeTweakData:is_job_locked and maps lock code 5 to the heist-locked dialog. Scope the added Update 2 progression check to hosting and contract selection, not remote lobby validation or remote contract confirmation.
- Preserve genuine native/VR lock checks, host reputation limits, public/private permission, drop-in state, supported difficulties, the networking protocol and original-character roster. Restore the scoped bypass even if a native check raises an error. Handle both native numeric-array and structured matchmaking attributes.
- Fix blank card backs by eliminating the late Lua DB registration and texture-cache request. Merge only the old 128×180 DXT5 card-back blocks into the supplied modern 1024×512 atlas and register the existing native texture ID through the early SuperBLT Wren hook. All other atlas bytes, including the modern cosmetic skin card, remain identical; native card animation/rewards and classic face-category presentation remain.
- Keep the original 512×512 atlas as the reproducible merge source; missing/disabled merged art falls back to the game's native atlas. Create disable_classic_cardback.txt in the mod root and restart to test the native fallback.
- Add regressions for remote versus hosting locks, original native join error codes, both matchmaking attribute shapes, scoped cleanup, DDS block preservation and five Wren registration scenarios.
- Live multiplayer rejoin and rendering still need testing. The public release and updater are unchanged.

## 0.1.33-dev - TEST ONLY: classic teammate HUD and disabled later challenges

- Hide the grenade panel whenever the native HUDManager restores gear after mask-on, respawn or drop-in. Keep native weapon/deployable/cable-tie visibility and grenade synchronization; hide the separate throwable widget in the waiting-for-player HUD.
- Restore Update 2's floating human name label format NAME [LEVEL], with no Infamy icon; retain native action, interaction, bag and cheater labels. The original briefing/card-drop level parentheses remain unchanged.
- Disable post-Update 2 challenge, daily/trophy, Tango/Arbiter, generic DLC Side Jobs and community event progress, reward claims and challenge-specific notifications. Keep ordinary platform achievements, existing saved claims, mission-state queries, safehouse coin income and normal heist rewards.
- Restore the U2 suspicious-reaction branch for non-cool gangsters during casing on Rats day 2, in host-side whisper mode only. Accept the corresponding valid observer suspicion progress in the native local/husk synchronization path; retain all other reaction, verified-target and HUD restrictions.
- Document the original Rats/Big Oil world and mission resource directories required for authentic map geometry, van placement and environmental lighting. Those serialized assets are not in the supplied Lua sources; do not attempt an unverified 32-bit to 64-bit resource overwrite.
- All changes are test-only. Actual multiplayer HUD, NPC reactions, and map assets still need in-game verification.

## 0.1.34-dev - TEST ONLY: original in-game chat

- Restore Update 2's small shadow font for the SAY caption and received messages, and small no-shadow font for typed input, using the original scaled 14px menu size rather than the modern 20px PD2 chat font.
- Restore the left-aligned 300px chat output, measured message heights, 10-row display and original gradient; remove later scroll decorations and badges. Keep native chat history scrolling, peer colors, fading, input/IME, channel registration, and networking.
- Menu ChatGui already uses the original Update 2 20px PD2 font and layout, including wallet clearance. Leave it unchanged.
- Add a regression for native input/message entrypoints, typography, line stacking, color ranges and repeat hook loading. Test build only; public metadata unchanged.

## 0.1.35-dev - TEST ONLY: classic non-seasonal menu scene

- Skip modern perpetual-event menu decoration creation, including Christmas tree, snow, gifts, confetti and other event-only scene units/effects. Retain native cleanup on every menu refresh and keep the normal background, character previews and event gameplay managers untouched.
- Addresses the reported white Christmas tree immediately before a menu crash; the exact crash cause and native launch remain unverified pending the crash log.

## 0.1.36-dev - TEST ONLY: native asset startup isolation

- Default to native lobby animation data and native card atlas. Do not register either Wren plain-file override on normal startup, because SuperBLT's BLTAbstractDataStore aborts if the engine requests an asynchronous completion callback.
- Keep the converted animation files, merged atlas, classic pose-selection and card UI scripts. Independent opt-in markers remain for controlled diagnosis only; a disable marker always takes precedence.
- No map resources were replaced. Seasonal menu decorations remain disabled; exact failing asset is not identified by the provided log and runtime verification is pending.

## 0.1.37-dev - TEST ONLY: Preplanning-only briefing assets

- On modern Preplanning-only stages with no visible legacy MissionAssets entries, show the actual enabled Preplanning types and an entry button in the classic ASSETS tab. Use native map reservation/voting instead of manufacturing incompatible legacy purchase IDs.
- Share map texture loading, readiness, mouse/confirm input and cleanup with the existing PREPLANNING tab. Keep standard mission assets and purchases unchanged on maps with them.
- Respect disabled types, including grenade crate, and retain native planning prices and placement restrictions.

## 0.1.38-dev - TEST ONLY: original police hostage limit

- Restore Update 2's team-wide `police_hostage_count() < 1` gate through the modern GroupAIStateBase admission predicate. Domination skill ownership does not increase the cap, and civilian hostages and converted cops do not occupy it.
- Preserve native surrender, release, conversion and network bookkeeping. Modern code counts surrendered cops from the start of intimidation rather than only after cuffs; this prevents multiple concurrent police captures.

## 0.1.39-dev - Classic maps, equipment checks and spawn fixes, private test

- Integrate 24 supplied U2 worlds with 69,367 placed objects, 23,359 brush placements and 27,174 mission elements. Use native 250.1 packages and navigation conversion.
- Restore the gallery painting counter, dockworker police call branch, guard inspection at the three vault locations, Rats van and apartment volumes, Big Oil layout and Four Stores ATM transforms.
- Scope the map switch by world path and level ID. Log active stage, fallback reason and unsupported brush counts. Keep both experimental Wren file hooks off by default.
- Include conversion sources, script checks and an optional lighting package. See MAP_RESTORATION_ASSETS.md for compatibility details and live test cases.
- Apply both Four Stores ATM transforms even when the game uses the modern continent. Keep placement IDs and existing mission triggers.
- Replace scripted and group medics with regular SWAT and medic dozers with ordinary dozers. Enforce a zero medic limit when difficulty changes.
- Validate mask and weapon definitions, package grants, materials, patterns, parts and skins against local entitlements before awards, purchase and equipment changes. Recheck equipped items when loading and assembling the outfit. Preserve locked builds and use stock equipment if all slots are occupied.
- Convert legacy colour pairs to valid material channels. Add local reason logs for native anticheat events. Keep the game's verification and kick decisions intact.
- Restore the seasonal menu tree. Draw intro skulls using the supplied U2 alpha mask with native atlas fallback. Use the multilingual medium font at compact size for Cyrillic chat.
- Assign lobby clips 3, 2, 3 and 4 by slot to avoid crossed arms. Includes four converted x64 assets.
- Align U2 magazine size, reserve, loose ammo, visibility curve, recoil, damage, aim speed, fire rate and reload multipliers. Isolate nested tables shared by modern weapons.
- Add WEAPONS_U2.csv and tests/weapons_reference_u2.lua for the 26 historical player weapons, 266 historical part rows, 26 stock blueprints, 104 stat configurations and 31,512 pickup comparisons. The old Saiga 20-round magazine is missing from the modern factory.

## 0.1.40-dev - Classic Cyrillic chat typography, private test

- Match the Cyrillic-capable font size to the native U2 Latin font using the same sample glyph metrics at the current UI scale.
- Add a soft black outline behind Cyrillic and mixed-script chat lines; preserve native Latin-only font, name/message colors, UTF-8, input selection, wrapping, scrolling and fading.
- Keep all 0.1.39 map data, seasonal menu and other fixes. No new asset overrides or public updater changes.

## 0.1.41-dev - Reference lobby poses and native override installation, private test

- Decode the original supplied U2 bone transforms: idle 2 is hands clasped low, idle 1 folded at chest height, idle 3 arms lowered.
- Assign idle 2 to the local foreground player by a one-to-one peer-slot swap; preserve all four distinct original clips, native cosmetics, network identity and scene positioning.
- Provide native x64 animation override package and an explicit installer for GitHub archive users; leave the Wren loader opt-in. Log exact on-disk override matches and selected clip without claiming runtime playback.

## 0.1.42-dev - Native Cyrillic chat font, private test

- Use the vanilla 250.1 HUD chat multifont for Cyrillic and mixed text at 95% of its native nominal size, scaled with U2 UI (19 units at the 14-unit Latin setting). Remove font probing and the undersized medium-font fallback.
- Preserve the classic Latin font and soft border, peer colors, scrolling, wrapping, UTF-8 and input selection. No custom font or texture files are necessary.

## 0.1.43-dev - Restore the first working x64 lobby implementation, private test

- Restore the original 0.1.22-dev lobby outfit and peer-slot idle selection exactly; remove the later forced pose remapping and restart behavior.
- Restore the original Wren animation registration by default, using the same four byte-identical x64 assets and all-four fallback/disable marker. Keep the later card atlas opt-in to avoid reintroducing unrelated startup changes.
- Remove the separate native override installer; move its previous override folder out before upgrading. Preserve all later non-lobby fixes, including the maps and chat.

## 0.1.44-dev - Rebuild Firestarter on clean 0.1.43-dev (test only)

- Recompile all three U2 map streams from the original supplied archive and compare byte-for-byte. Correct modern loading of original active layer packages and resolved unit dependencies, including first-day world-level wires, client unit metadata, brush and three isolated environment objects. Guard absent scenery and retain mandatory-resource fallback before committing map data.
- Restore Firestarter-specific classic assets and interaction values; disable the later preplanning entry without modifying standalone bank planning. Preserve native protocol, difficulty skulls, DLC checks, and 0.1.43 animation loader. No dofile-return assumptions or new Wren overrides.
- Package 446 source DDS projection and occlusion textures as verified split archive for optional native installation. Include source audit plus host/client world and mission/asset regressions. Actual game startup, visuals and playback still require a real game test.

## 0.1.45-dev - Firestarter missing decorative unit fallback fix (test only)

- Reproduce the actual 0.1.44 runtime failure: the legacy bush_thickleaves_02 (static ID 100132) is missing from the installed modern database. Do not abandon the whole Firestarter map for a non-mission-referenced source plant. Retain all available units and the original 1333 first-day mission elements, wires and cover. Classify only unreferenced static vegetation, baked navigation helpers and specified scenery, not structural/interactive units; any mission-linked instance makes its resource mandatory.
- Collect all missing mandatory resources before placing the map. Return explicit reasons instead of caught FATAL assertions with a nil error; print SELECT, ACTIVE and WORLD_READY evidence. Native fallback remains for truly indispensable missing data.
- Reproduce the reported missing bush, multiple optional gaps, multi-resource mandatory failure, and mission-linked day-three vegetation against the native world creation fixture. No animation, assets archive, updater or other gameplay change.

## 0.1.46-dev - Firestarter absent ceiling fixture (test only)

- The live 0.1.45 preflight log identified exactly one remaining required resource: air_prop_terminal_lamp_ceiling, removed from the modern database. Audit the two original static records (100637, 101633); neither has serialized light settings, interaction, mission references or sequences. Mark only those two non-essential placements optional when the original is unavailable, preserving every other authored placement and all original source data. Restore the fixture automatically if its original unit becomes available; do not invent a different lamp.
- Reproduce all five unavailable resource types from the user's log at once (four bush variants and the ceiling fixture). Validate the remaining 4112 static records, 16 wires, 1144 brush records, 1333 mission elements, 467 cover positions and all three original env objects through the actual modern world-creation Lua entry point with SuperBLT semantics. No change to public updater, cue/animation data or lighting archive. Live engine still requires confirmation.

## 0.1.47-dev - Firestarter bank visibility compatibility (test only)

- User confirmed all three U2 stages load, but third-day screenshots show missing exterior facades and a ceiling hole. Source audit found structural members in old escape_long/back_yard_cars visibility groups; six bank ceiling panels are outside those groups. Preserve source placement and mission data, exclude only placed architecture from historical portal groups and use the native counted OcclusionManager to bypass their model occlusion, restoring it on unload. No forced set_visible, collision or script visibility overrides. Scoped to Firestarter_3 (not standalone bank).
- Add independent opt-out/portal-only/occlusion-only markers and BANK_RENDER geometry/ceiling diagnostics. Verify group filtering, old data unchanged, native occlusion lifecycle, mission-hidden visibility retained and all previous map-loader failures. Actual model presence in the rendered scene must be checked on Windows.

## 0.1.48-dev - Native unoutlined Cyrillic HUD chat with measured sizing (test only)

- Use the unmodified current pd2_small_font for the entire mixed/Cyrillic message, label and entered text; eliminate four custom shadow/outline copies, their layout and retained GUI state. Latin-only rows retain classic fonts and 14-unit scaling.
- Compare independent native text boxes for visually equivalent Latin/Cyrillic capital glyphs at each font's nominal size, validate relative width/height metrics, cache plausible height calibration and fall back to scaled native 20-unit size on invalid measurements. Preserve peer colors, original UTF-8 content, row stacking and input selection. Log font metrics, not chat content.
- Tests cover matching mocked rendered boxes, scale handling, invalid metrics, mixed text, wrapping, and zero trailing outline/probe objects. Actual on-screen visual match still needs confirmation. No public release changes.

## 0.1.49-dev - Confirmed historical ceiling and street visibility follow-up (test only)

- Include the user-tested U2 ceiling render mesh in Diesel 3 DODB format as an optional native model override. Restore the original 806 triangles, vertex positions, material assignments, and draw ranges of the ceiling graphics; retain current collision/decal sections and native material references. The historical camera-ray check hits the original and restored surface at the same distance, but misses the modern cutout. The user confirmed the ventilation holes are fixed in-game. Install with `Install_Firestarter_Bank_Ceiling.cmd` (no action needed if the identical test override is already installed). This shared model also affects ordinary bank variants while installed; collision geometry remains modern.
- Address a distinct distance-rendering issue: the runtime report showed occluded street road/sidewalk units, a category omitted from the earlier visibility compatibility path. Extend the scoped native occlusion skip to the 191 authored street statics; reassert the existing counted skip's model flags once after world occlusion setup and mission activation. Do not force unit/model visibility, modify mission state, or increment the count twice. Report sample street IDs and raw occlusion separately from the native manager skip. Actual street rendering remains subject to live verification.
- Preserve all source maps, legacy lobby poses, chat changes, save slot, public updater and other gameplay. Regression tests exercise the actual native Lua world lifecycle, road IDs, late flag reset, hidden mission units and unload balance for host and client.

## 0.1.50-dev - Firestarter native spatial-culling rebuild (test only)

- Runtime report confirmed 1445 static geometry IDs and all 191 street IDs receive the native occlusion skip, yet streets/interiors still disappear at runtime. Restore the native legacy WorldHolder culling-octree rebuild after the reconstructed third-day static/world creation, immediately before the existing native occluder merge. This is a separate, spatial-index hypothesis based on the 250.1 engine's own legacy loading code, not another change to model visibility or a global graphics setting. Limit to Firestarter day 3, once per world, and exclude editor/slave runs; log completion and allow opt-out with `disable_firestarter_bank_octree_rebuild.txt`.
- Verify native Lua world creation order, host/client lifecycle and scope. Live renderer validation is pending. Ceiling override is unchanged from 0.1.49 and must remain installed in assets/mod_overrides; the standalone installation contains the already visually verified model.

## 0.1.51-dev - Restore vanilla Firestarter day 3 (test only)

- At the user's request, remove Firestarter_3 from historical world, mission, projection, color-grading, loot-filter, stage asset and level-tweak routing. Preserve native current world, maps, navigation, cover, mission, preplanning and level settings while retaining the global recreation gameplay/UI. Remove the third-day-only portal/occlusion/octree compatibility and the optional converted ceiling asset and its installer. Earlier U2 day 1 and 2 placements, mission logic, and gameplay changes are unchanged. Keep the shared U2 data stream only for the existing separately selected standalone branchbank level.
- Remove 57 third-day DDS overrides from the optional lighting installer; preserve all 389 day 1/2 files byte-for-byte and verify the ZIP manifest and SHA-256. Provide a reversible cleanup command to move old third-day native overrides and probe out of the game directories; a plain overlay update cannot remove previously installed external assets. No unrelated mods or files are removed.
- Test native day-three world/mission/cover/navigation/planning/lighting selection, original days 1/2 host/client loading and resource preflight. Test branch only.

## 0.1.52-dev - Firestarter day three native-structure restart (test only)

- Compare the supplied 250.1 bank data against the original Update 2 map: 3320 placements match by ID/type/transform; 175 historical IDs changed or were reused, 23 historical IDs are absent and 241 modern IDs are new. Most importantly, the native `occluder_branchbank` moved from old ID 104496 at (-2798,-11,-347) to current ID 104326 at (-3200,2800,-350). It is not referenced by either mission graph or portal groups. The former reconstruction placed the current occluder model at the outdated transform, a concrete explanation for the distance visibility failures. The new path does not spawn it at the old position.
- Merge the old authored placements into the current native layers and world structure, retaining the exact current occluder record, native layer ordering/metadata, portal shapes/polygons and original group memberships. No visibility bypass or culling-tree experiment. Keep modern massunit loading and environment/projection flags for unchanged placements; skip stale projections for relocated old projectors. Keep original 2132-element mission graph, historical navigation/cover and U2 cards/interaction rules. Require a verified native layout fingerprint before applying; otherwise keep vanilla via normal fallback.
- Include the independently visually confirmed U2 ceiling render model as optional native override (current collision mesh unchanged). The first test intentionally preserves native brush and lighting to isolate the occluder correction; those are not claimed to be fully historical. No change to standalone-bank selection, first/second day data or public updater.
- Add source-comparison audit and native fixture test tooling. Actual 250.1 source fixture passes host/client loading with 3518 placements, native occluder/massunit/environment, old mission and nav; real renderer/mission completion still needs a game test.

## 0.1.53-dev - Chronological SWAT turret spawning and U2 durability (test only)

- Disable SWAT/automatic ceiling/crate turret appearance on explicitly classified levels published before Meltdown (Update 67), including Firestarter and standalone bank, without spawning and immediately destroying or hiding the gun. Zero the authored turret chance, preserve the failed-roll path, prevent chance operators increasing it, and block only the exact enemy turret sequence/static/spawn resources at their entry points. Remove the old post-spawn visibility/damage-load override. Native ordinary vehicles, player sentries and dedicated AA/manned objectives are preserved.
- Meltdown and later maps keep their native spawn routes, probabilities and locations; the mod adds no turrets to heists lacking them. Scale enemy automatic-module body/shield HP for U2 weapon damage; on Normal the SWAT van uses 700/22 and on Overkill 1600/55, with lower values for ceiling/crate modules. Keep native weak-spot, repair, shield-damage and attack behavior. Actual time-to-destroy requires a live gameplay test.
- Test early/late contracts, chance operators and exact spawn paths, unchanged native source tables, difficulty updates, player/AA preservation and real 250.1 bank chance (60 -> 0). Preserve the 0.1.52 native bank merge, public metadata and unrelated gameplay.

## 0.1.54-dev - Internal bank ceiling model (test only)

- User confirmed the new Firestarter bank rendering works. Register the already visually verified 58,830-byte DODB v1 ceiling model directly from Original-Pack through the native game database before packages load. Do not use the Wren plain-file asset hook (its abstract datastore lacks asynchronous completion support). The original model binary, collision/decal sections and other map logic are unchanged; no external mod_overrides installation is required.
- Remove the optional ceiling installer, update installation instructions, permit opt-out with disable_bank_ceiling_override.txt and retain the native model on missing/invalid asset or missing native database API. Remove conflicting old bank-ceiling mod_overrides before testing. The shared bank model has the same scope as the previous native override.
- Add a mock registration regression covering early package order, idempotence, a missing model and late database availability. Native integration still requires game testing. Public auto-update unchanged.

## 0.1.55-dev - Extend confirmed bank rendering fix to standalone Bank Heist (test only)

- User reported the same missing architecture on ordinary Bank Heist variants. These variants all use level ID branchbank and the same stage_3 world. The previous branchbank route still replaced the entire world and placed the current occluder at the old U2 transform. Select the already visually confirmed native bank merge for branchbank, retaining the current occluder 104326, native environment/massunit, portal shapes and projection flags; preserve the standalone mission script, preplanning and the existing general U2 gameplay. Do not apply Firestarter-only interaction/asset filters to branchbank.
- Extend the native source fixture to both level IDs and host/client, verify vanilla fallback with incompatible native definitions, and keep generic graph tests scoped to the other 23 worlds. No new renderer bypass, asset override or public metadata change. Runtime validation pending.

## 0.1.56-dev - Firestarter recording pickup softlock (local test archive)

- The exact supplied modern mission and placement data show that recording pickup moved from the old camera prop (100785) to a separate current interaction unit (105651, stn_int_take_camera). Retain that native unit in the Firestarter third-day merge, initially in its authored interaction_disable state. Add it to required resource preflight. Restore the current interaction_enable sequence in takeRecording element 102146 and listen to the helper's interact sequence in tookRecording element 102149. Preserve the original historical 90-second delay, objective flow, waypoint and escape links. The visual camera prop and native rendering are unchanged.
- Apply only to firestarter_3, not standalone bank; its existing standalone script and 3518 placements are untouched. On incompatible current unit/mission data, use the native fallback before mutating the world. Test actual U2/250.1 source fixtures for both bank IDs on host/client (3519 placements on Firestarter, 3518 on ordinary bank). Real game completion remains to be checked.
- Distributed as a local test archive only per user's instruction; no GitHub branch or public auto-updater change.

## 0.1.57-dev - Rats Update 2 location merge (local test archive)

- Compare all three user-supplied PAYDAY 2 250.1 Rats stages with the authored Update 2 source. Restore the historical placed objects, original wires, brush instances, mission scripts, navigation and cover data through the modern WorldDefinition entry point. Keep native environment/dome-occlusion/camera/sound data and portal shapes, with the old unit memberships. Preserve current render flags and light data for matching placements. Avoid applying modern projection textures to moved historical lights. No old engine binary map override or forced visibility.
- Day 1: restore original player van 101474 at (-1392.010, -2549.560, 982.171) with the original open rear doors instead of the new scripted van. Restore original police cars, building layout, lights and old mission graph. Use the ten spatially matched modern hanging_lightbulb2 units with their original U2 IDs and transforms to retain original switch and break-sequence compatibility; removed lamp names may use the verified contemporary equivalent only if the original resource is unavailable. Do not replace required geometry with guessed assets.
- Day 2: restore the 3,442 historical placements, ceiling panels, mission and apartment suspicion elements. Preserve all five native portal group shapes (including expanded corr_04 and far_apartment), using historical membership.
- Day 3: restore the original bridge scenery/roads/sidewalks and surroundings, original mission and navigation. Retain the modern renderer and original U2 massunit brush positions. Cook Off and the previously fixed Firestarter/Bank paths remain separate.
- Native source fixture tests pass all three days as host and client: 6,436 static placements, 62 world wires, 3,519 brush instances and 3,033 mission elements in total; original van, bulb chains, resource preflight/fallback, portal and mission load checks. Core modern mission constructors and activation pass 25,042 non-bank historical elements on host and client, including Rats. Full visual rendering, actual resource DB and mission completion still require in-game testing. No commit or public auto-update.

## 0.1.58-dev - Rats day 1 obsolete resource compatibility (local test archive)

- Fix the exact runtime preflight failure reported in 0.1.57. The original and modern Rats mission both retain the legacy sniper placeholder at elements 100891 and 100892; if that resource does not exist, replace those two spawn-unit values with the verified native 250.1 sniper unit (ene_sniper_1), retaining original spawn actions and mission links. The replacement remains required.
- Treat only the isolated removed decorative can at original placement 300005 (interior_01) as optional, provided it has no references/triggers/lights. No structural or mission unit is treated as optional. Preserve original can when available.
- Reproduce both missing resources simultaneously with the real modern stage fixture: 2,245 historic static placements, all 981 mission elements, original van, 42 wires and 2,036 brush objects remain active. No public or test branch commit.

## 0.1.59-dev - Rats projected-light placeholder correction (local test archive)

- User confirmed day 1 now loads and reported missing-texture lettering projected on the environment. The prior merge cleared every projection on relocated lights; ten explicit 2D spot gobo textures were mistakenly dropped along with the positional baked data. Keep each source-authored reusable spot texture (including the round, square, wall, ceiling and flashlight patterns) on historical placements. Continue to omit stale positional cubemap metadata on relocated lights.
- Verify texture availability before invoking native projection setup. If an active Rats spot projection has no available baked/named texture, use the confirmed native round pattern; report missing baked omni textures without assigning a 2D pattern to an omni light. Do not alter non-Rats render paths. Actual source tests cover all ten spot records and missing stage-1 cube_lights/100962. Real visual verification still required.

## 0.1.60-dev - Native-style Cyrillic HUD chat atlas (local test archive)

- Extend the supplied original DINEngschrift LT 256x256 shadow/no-shadow DXT5 atlases. All 185 original glyph records and old texture blocks are preserved exactly. Add the 66 Russian letters (including Ё/ё), using 21 exact visual homographs and 45 glyphs composed from the supplied Latin stems, bowls, diagonals and accents. Fit the original directional shadow from the paired source textures. Use the original 14px scaled chat size for mixed Cyrillic/Latin, with the same advances and original Latin kerning (plus corresponding visual homograph pairs).
- Convert the legacy supplied 32-bit .font table to the verified Diesel 3 64-bit section layout: 168-byte header, 12-byte glyphs, 251 codepoints and 106 kerning pairs. Keep original atlas blocks bit-for-bit. Use unique font/texture/merged_font paths through native DB:create_entry and synchronous package loading, only for the HUD chat row/input containing Cyrillic. Original Latin-only chat and unrelated UI still use the stock font. No BeardLib or Wren plain-file hooks. If custom resources cannot be registered/loaded, retain the previous native Cyrillic fallback. Disable the new font with disable_chat_font_override.txt.
- Visual preview generated directly from the encoded DDS. Native-style mocked registration, load ordering, chat output, size, UTF-8/name colors, input selection and fallback tests pass. Actual Diesel 3 game rendering remains to be tested. This font-only patch is independent of Rats day-two gameplay changes.

## 0.1.61-dev - Rats day 2 initial neutral attention (local test archive)

- User reported instant detection and alarm on day two despite successfully loading the original stage. Compare the source U2 standing/crouch attention-overrides (104059/104060), applied after an initial area poll, with the modern version's startup neutral-team relation. Install the two historical masked-player attention overrides synchronously before the first host AI attention query, so the game does not begin with full hostile awareness. Preserve the original curious outdoor/suspicious apartment semantics, authored restricted/hostile elements 104066/104067 and global betrayal trigger 104058. Clear overrides once the native hostile branch or loud state begins, and handle late joiners/state changes without touching other heists.
- Regression tests using the actual stage-two mission/native fixture and current mission classes cover initial attention before area polling, restricted/apartment transitions, legitimate betrayal, loud cleanup and late join. Full historical map suite (25,042 elements) and the seven independent casing/attention checks pass. Requires real gameplay verification.
- Includes the 0.1.60 Cyrillic font, 0.1.59 projector correction and all earlier test fixes; no Git publication.

## 0.1.62-dev - Remove unsafe dynamic font loading (local test archive)

- User confirmed the 0.1.59 projected-light correction works. The independent 0.1.60 Cyrillic test crashed in native PackageManager:load_temp_resource. Remove all custom font DB registration and dynamic loading from the mod. Preserve the prior safe native Cyrillic size fallback by default. Use classic font names and exact classic size only when the separate, explicitly installed stock-name font test override is present; an opt-out flag remains available.
- Isolate the converted x64 font payload through the ordinary asset override startup path as a separate reversible test. This verifies font-file compatibility without the unsafe on-demand loader. No claim of in-game success until verified. Includes the Rats day-two 0.1.61 attention change. No Git publication.

## 0.1.63-dev - Fix delayed chat helper path (local test archive)

- Load the Cyrillic font helper once during Original-Pack’s HUDChat hook, while SuperBLT’s ModPath still points to Original-Pack, instead of doing so in a later input or receive callback. Verify the helper exists before calling dofile; a partial install uses the native fallback without a BLT fatal. Regression reproduces TimeSpeed changing ModPath before the first Cyrillic input. The optional bitmap override remains isolated from dynamic native loading. The user confirmed its complete in-game visual success after installing the chat hotfix.
- Restore the verified native 250.1 startup ordering for Rats day 2. Historical mission area trigger 101133 spawned the gangsters before enabling whisper state 102187. U2 CopMovement kept them cool until weapons hot, but native 250.1 uncools them when whisper is false during post-init, reports alerted and shows red suspicion. Execute the exact historical whisper-on element at mission startup (same ordering as 250.1) and remove its duplicate later link. Keep the original no-meth objective path, betrayal, suspicion and whisper-off graph. Only active historical alex_2 changes. Native fixture and historical graph tests pass; in-game stealth verification pending.

## 0.1.64-dev - Rats day 3 orphaned tower effect and load audit (local test archive)

- User confirmed all three Rats days now load and the second-day instant alarm is fixed. The supplied 0.1.63 log confirms day three is ACTIVE, 299/299 brush objects and 60/60 scenery records; the required-resource preflight accepted. Three unavailable baked projection textures belong to the original dock crane units 100418, 100176 and 100179. No fatal or fallback from Original-Pack appears in the supplied log. The Beyond Cheats missing disable_skills_check file is unrelated.
- The removed later sniper-pack tower at 16800,23050 still had an independently registered ambient chimney effect at 16600,22759,2981.88. Remove exactly native environment effect_004 (scene_apartm_mid_chimney), absent from U2, before calling native _create_environment. Preserve the three historical ambient effects, mission bus/fire/money effects, native sky/dome/portal/lighting and other maps. Native fixture confirms no chimney is registered on host/client.
- Add read-only RATS_STATIC_AUDIT counts for editor exclusions, delayed and network-filtered static records and unexplained omissions (first twelve IDs/resources). The existing WORLD_READY count is not visual validation and cannot prove all mission triggers executed. Tests simulate each exclusion independently through native init_done.

## 0.1.68-dev - Roll back unnecessary Rats day 3 experiments (local test archive)

- User reproduced the bus-gangster behavior on the fully vanilla third day and confirmed that it is unrelated to Original-Pack. Restore the verified 0.1.64 historical map, mission, navigation, cover and exact tower-smoke fix; remove all subsequent bus defense, native-rebuild, team-relation and temporary vanilla-switch changes. Remove the read-only bus probes and their tests. Preserve the useful static placement audit. The prior vanilla comparison confirmed 784 native placements and 857 native mission elements without the historical port.
- Preserve the unrelated, separately requested 0.1.65 custody correction: bots cannot automatically release the final human player from custody; native game-over occurs and ordinary human trades remain available. Do not undo the working font, first/second Rats days, or other fixes.
- No Git history or public metadata change. Tests use the original native fixture path for the restored 0.1.64 map and the actual native custody entry points.

## 0.1.76-dev (test only) — Big Oil Day 1 resource restoration

- Restore five deleted U2 units using the supplied original models, materials and texture dependencies. Convert to Diesel 3 DODB models and BC5 normal maps; preserve exact original placement, meshes and named collision nodes.
- Use the standard empty cooked_physics placeholder for custom units, allowing native collision cooking instead of loading legacy unverified PhysX cache files. Runtime collision verification remains necessary.
- Register all dependency files before the unit, using native DB:create_entry. Gate the historical world on successful registration; retain the vanilla fallback if a required native material/mask is missing.
- No changes to Big Oil Day 2 or other map logic.

## 0.1.77-dev (test only) — Big Oil Day 1 environment crash fix

- The runtime crash stack identified environment preload, despite the legacy morning environment being present in the asset database. Use the stage-native morning_02 environment rather than the unprepared legacy morning; original sky rotation, historical map, lights and all restored units remain.
- Emit CLASSIC_ENV before preloading. Test both day-1 variant IDs with an environment stub that rejects the legacy path.

## 0.1.78-dev (test only) — Big Oil Day 1 safe intel progression

- Restore compatibility of the exact U2 pickup listeners with 250.1 loot events: 101007 objectiveDone special_event_c → pku_folder; 102058 pickedUpBag special_event_e → pku_weapons. Preserve the original escape, dialogue, waypoint removal and bag objective links; do not auto-complete the objective. Day 2 untouched.
- Native ElementGlobalEventTrigger host/client listener and RPC tests verify the five original downstream links.
- Day 2: remove the unnecessary dependency on a missing Italian robe NPC from a precisely identified unreachable legacy interrogation branch, present but unused in both the original and native missions. Preserve the disconnected IDs and actual scientists/civilians; disable only the five unavailable spawns and their five orphan roots.

## 0.1.79-dev (test only) — historical bag movement and Big Oil engine weights

- Audit all 24 original carry IDs and six weight classes against Update 2 and native 250.1. Twelve engines were reassigned from mega_heavy to heavy in modern PAYDAY 2; restore 25% walking/jump speed, no sprint, and 12.5% throw distance (rather than 50%). All other original bag classes already match. Retain all later bags and native data.
- Restore U2 sprint and jump restrictions consistently with the existing U2 carry speed formula, without the later movement-penalty-nullifier perk. Transporter remains the original 1.5 multiplier, capped at normal speed.


## 0.1.80-dev (test only) — Framing Frame compatibility

- Registered 34 original Update 2 gallery baked projection maps and one original dome occlusion texture under a level-specific namespace. Four missing original masks are not replaced by incompatible modern masks. Authored light positions, colors and shared spot textures remain unchanged.
- Restored historical Framing Frame briefing asset definitions, pictures and stage-specific asset/preplanning behavior.
- Framing Frame day 2 now recognizes the renamed industrial wall (including the native trailing space) and electric pole resources. The four unreferenced background stair placements outside the playable navigation bounds remain optional until their original model becomes available. Native-present originals are retained.
- Extended Framing Frame world load audit. Native standalone Art Gallery remains unchanged.

Native rendering, actual asset purchases and completion of the heists still require game testing. The four gallery wall `open` mesh variants require the original resource family for exact restoration.


## 0.1.81-dev (test only) — Framing Frame train trade and historical bag reach

- Fixed the original train-helicopter painting handoff's one-shot re-arm race: the stock two-second on-enter poll could mark later bags as inside while disabled, so they never traded. The historical trigger uses the native while-inside check at 0.1 s, with the original box, one painting per activation, unchanged 0.5 s rearm and money/objective chain. Money and other loot cannot consume this painting trigger.
- Restored Update 2 through-obstruction selection specifically for dropped bag and painting CarryInteractionExt pickups. Retains native interaction distance, facing, cooldown/state, carry eligibility, multiplayer validation and VR ray checks; no other interactions are altered.
- Compared supplied original and modern interior wall models: all 896 triangles exactly match in position and node transforms; unit/object/cooked physics match. Neither source has an open sequence. Treat the four original inert open flags as known compatibility metadata, without replacing walls or collision models.
- Includes previous 0.1.80-dev gallery lighting and briefing patch. Still requires in-game testing; four distant background stairs await original resource.


## 0.1.82-dev (test only) — original Framing Frame shadows for all three days

- Added 16 original day-two baked light projections and one dome occlusion map, and all 41 original day-three baked projections plus its dome occlusion map. All textures are matched by original authored placement ID and copied byte-for-byte from supplied U2 data.
- Use unique original aliases per stage: 35/17/42 registered textures, total 94. The one missing day-two original and four missing day-one originals never reuse unrelated vanilla masks. Existing shared spot projection names are preserved where available.
- No geometry, gameplay, mission-link, progression, or standalone Art Gallery changes. Native fallback keeps native maps untouched.
- Native visual validation is still needed.


## 0.1.83-dev (test only) — Framing Frame day 2 casing bots

- Original U2 and 250.1 team AI initialization both require active whisper mode to start unmasked. Modern bots spawn before the historical player's area-trigger update; the original whisper enable element 102989 now runs once at mission activation, before team AI spawn.
- Kept the historical area link in place, but it cannot re-enable stealth after an alarm. Original ambush, police-called and whisper-off elements remain intact and the native bot mask-up and weapon transition are unchanged.
- Applied only to the active historical Framing Frame day 2 mission script; vanilla fallback, other maps and player/network protocols are unchanged.
- Regression test with authentic 250.1 mission, group AI and team AI methods reproduces the premature mask-up and verifies the corrected casing-to-combat state transition on host and client. Native game validation is outstanding.


## 0.1.84-dev (test only) — historical baked shadows for all ported heists

- Integrated 407 exact original DDS textures across 13 distinct Update 2 stages, including 394 authored baked light projections and all 13 dome-occlusion maps. The 24 unavailable original masks are not replaced with unrelated vanilla masks.
- Counts (including dome): Firestarter 43/54/27; Rats 12/70/13; Watchdogs 9/20; Big Oil 12/53; Framing Frame 35/17/42. Bank Heist variants share Firestarter day 3's original set; shared stage variants use the correct namespaced set.
- Original metadata is captured before each native world merge clears or copies projection fields. Match original ID, model and placement; verify DDS cube/spot compatibility and native light object before applying a mask. Shared authored spot patterns retain matching texture paths if available. Native-only and mismatched placements preserve existing guarded behavior.
- Preserve corrected bank occluder, portal shapes, world geometry, native environment/sky, all mission links, and existing runtime light state. The original dome uses its original shape and unique DDS alias; no renderer bypass. No changes to non-ported maps or native fallback.
- All source DDS verified byte-for-byte. Actual native bank fixture restores 26 original masks (including five relocated projectors) and skips four unavailable masks; both Firestarter and regular Bank Heist retain their corrected occluder, and Firestarter retains its camera helper. Native visual testing is still required.

## 0.1.85-dev (test only) — historical mission asset availability

- Remove Gage Courier Packages from every mission briefing, including stale lobby snapshots. Package spawning and rewards remain disabled.
- Remove the post-release Vantage Point asset from Jewelry Store, Ukrainian Job, Election Day 1/2, Rats 1/3 and Firestarter 1. Preserve the same asset on the later standalone Cook Off and other later native assets, including original hired sniper cards.
- Guard host/client purchases and synchronization for excluded cards without removing native tweak definitions.
- Restore all 59 authored, released-U2 contract cards across 19 original stages and three compatible native variants, with the exact historic costs, art paths, skill locks and Big Oil job-state locks. Original hired snipers remain available. Restore the four old risk cards; no invented cards for Jewelry Store or Rats day 2 (their U2 lists are empty).
- Restore the five original Bank Heist assets with four bundled exact-named DDS fallback images. Retain all original mission links, including bank ammo, medical and camera triggers, and remove modern preplanning from active historical contract stages. If a level cannot use its original map, retain native assets/planning (except the globally or chronologically excluded cards).
- Disable the equivalent preplanning sniper_spot type for pre-2014-05-08 levels; preserve hired sniper and later native options, including Cook Off and Biker Heist. Static source and mission-graph tests pass; native rendering and in-game completion remain to be confirmed.

## 0.1.86-dev (test only) — Watchdogs day 2 containers and wall probe

- Integrate the previously supplied U2 container geometry, five color variants, old textures, collisions and door sequences into Original-Pack. The 3 additive unit aliases are registered before packages load; 155 ordinary and 30 backdrop placements on Watchdogs day 2 and its daytime variant use them, preserving structure, original transforms, mesh variations and mission links. Never replace the shared native unit/model/object entries. If registration or loading fails, keep native container visuals instead of falling back to an entirely vanilla level.
- Audit of actual original and modern Watchdogs day 2 data identifies wall 100822 at (2750,550,0) beside the breaker, with adjacent door and window 100821/100825. Placements and flags are identical across versions and survive the merge; no proven placement error. Add a targeted read-only WATCHDOGS_WALL diagnostic; actual wall model resources or visual/runtime evidence are required before changing geometry.
- Static tests validate 22 DB entries, 185 placements, scope/fallback and host/client world creation on both days and variants. In-game rendering and collision remain unverified.

## 0.1.87-dev (test only) — restore original non-instanced Watchdogs wall

- Comparing the user-supplied wall assets revealed that the modern 4x1 indoor wall object was converted to ind_instanced and world_tm rendering for both graphics objects. The position/UV/triangle/collision structure remains the same, with only four half-float signed-zero UV bytes differing after conversion. Restore the original non-instanced U2 object and converted model via an additive native unit alias, using the still-native ind material.
- Replace precisely the nine matching historic 4x1 wall placements only on Watchdogs day 2 and its daytime variant, including breaker wall 100822. Preserve IDs, transforms, collision and portal links; other units and contracts remain untouched. If registration or loading fails retain the native wall, without forcing global visibility/occlusion.
- Retain read-only diagnostics and the 0.1.86 container integration. Exact source comparison, four native DB entries, nine placements and actual-level host/client mock tests pass. The game itself still needs visual verification.

## 0.1.88-dev (test only) — Windows XML preflight repair

- Reproduce the five reported Big Oil asset rejections by converting the exact original XML files from LF to CRLF. The old raw byte count preflight rejected them although their content was unchanged.
- Canonicalize line endings for the 28 Big Oil and Watchdogs XML resource validations, checking exact normalized length, header and Adler-32 checksum; binary model, texture, sequence and physics checks remain byte-size/magic strict. Reject actual altered XML, including same-length changes. Preserve resource bytes on future Git checkouts with scoped .gitattributes.
- Bundle all 36 Big Oil resources again in the cumulative patch so it can replace damaged or converted local files. No map geometry, objective, gameplay or earlier Watchdogs fixes changed. Mocked 36/36 native registrations and five rejected-path reproduction pass; game test still required.

## 0.1.89-dev (test only) — Four Stores Update 2

- Port Four Stores from the actual historical U2 placement and mission data onto the extracted native 250.1 world. Restore all 2243 static placements, 1239 mission elements, 984 links, 502 brush records, 8 wires, original navigation/cover, sidewalk construction, cameras, fence and ATM transforms. Remove later-only vents, manholes, blockers, collectibles and the modern SWAT van from the historical world; retain the matching native occluder 100477 and renderer/portal/sky.
- Repair the original safe-money pickup trigger 102082 using the exact 250.1 pku_money event while preserving the original downstream links and enable state. Five old special enemy spawn records use the corresponding existing U2 role resources only if their prototype IDs are missing. The original briefing asset remains.
- Integrate all 30 authored Four Stores baked masks plus its original dome; eight unreferenced/editor-only source DDS are not used. Native DB registration and exact geometry/mission comparisons plus host/client world mock tests pass; actual visual and completion tests required. Missing essential geometry causes a safe fallback, not a partial map.

## 0.1.90-dev (test only) — authentic Four Stores vent-hole repair

- Audit the four post-U2 ceiling vents at IDs 103504–103507 against their actual modern interior g_g meshes. All four have cutout openings. Original store 2/3/4/5 meshes cover those positions completely; both original and converted geometry pass all 324 sampled ceiling intersections (25 cm grid in a 2 m square around each opening).
- Restore the full original models and cooked collision meshes of lcm_store_2–5 under four independent aliases, retaining the original placement IDs and transforms, native unit type, identical object definitions and matching native material configuration. The source and native cooked streams both use NXS MESH v9 with the same per-family flags; every cooked vertex matches the associated original/native collision geometry within 0.02 mm. No synthetic filler planes, modern vents or global replacements.
- Add 16 native DB entries and a map-scoped dynamic loader that keeps vanilla interiors if any entry cannot load. Verify host/client mocked world creation, all original mission links, registration and failure cases. Extend the DODB model converter for paired verified 3/4-atom meshes. In-game rendering and collisions still need validation.
- Add a reusable pre-port audit for later ventilation props, hatches and manholes, plus exact mesh-grounded Four Stores audit and checklist.
