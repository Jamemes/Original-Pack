# Original Pack: Update 2 (modern PAYDAY 2 port)

This working branch is based directly on the repository's `Update_2` branch, not on the experimental `PAYDAY2_Update2_Recreation 0.7.x` packages.

## Base

- Base branch: `Update_2`
- Base commit: `c16b8caa39b8d931fd4d4c723053f1ad22b9fa8f`
- Compatibility audit target: PAYDAY 2 LuaJIT Complete `250.1`, commit `f5715bdb25303d18d08fe1d1a5e0f0d8b959fde6`
- Current working branch: `Update_2-250.1-Recreation`

The source branch already contains the Update 2 gameplay/UI port, its own `mod.txt`, the integrated BlackMarket GUI, the old skill tree, Crime.net/contract/briefing interfaces, card-drop mask logic, equipment restrictions, and a compatibility report. Keep these files as the baseline; do not overlay the earlier experimental bootstrap/legacy UI dispatcher.

## Isolated profile and matchmaking

- Progress save slot: `99`
- Backup save slot: `99`
- Standard current-game progress slot: `98` (left unchanged)
- Matchmaking interest key: `payday2_original_pack_update_2`

The separate key is applied to both `NetworkMatchMaking` and `NetworkMatchMakingSTEAM`. It separates lobbies using this mod from unmodified clients; it does not make the modern network protocol compatible with original Update 2 clients.

## Installation

1. Remove older experimental folders named `PAYDAY2_Update2_Recreation` from `PAYDAY 2/mods/`.
2. Download this branch as a ZIP and extract its contents as one folder under `PAYDAY 2/mods/`.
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
