# Changelog

## 0.1.0-dev - Update_2-250.1-Recreation

- Rebased the working port directly on `Jamemes/Original-Pack` branch `Update_2`.
- Kept its Update 2 UI/gameplay implementation and compatibility-audited source instead of the previous experimental bootstrap architecture.
- Kept progress and backup save slots isolated at slot `99`; standard slot `98` is unchanged.
- Added isolated matchmaking key `payday2_original_pack_update_2` for the base and Steam matchmaking classes.
- Runtime validation remains pending.

- Replaced the overly broad static 266-part list with a startup filter in `WeaponFactoryManager`. The Black Market now keeps only parts used by at least one of the 26 weapons in the existing Update 2 whitelist, matching the card-drop filtering in `lootdropmanager.lua`. Direct DLC, achievement, and event grants of excluded parts are blocked by `BlackMarketManager:add_to_inventory`. Modern factory definitions are preserved internally.
