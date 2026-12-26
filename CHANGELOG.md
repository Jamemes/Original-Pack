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
