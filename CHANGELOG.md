# Changelog

## 0.1.0-dev - Update_2-250.1-Recreation

- Rebased the working port directly on `Jamemes/Original-Pack` branch `Update_2`.
- Kept its Update 2 UI/gameplay implementation and compatibility-audited source instead of the previous experimental bootstrap architecture.
- Kept progress and backup save slots isolated at slot `99`; standard slot `98` is unchanged.
- Added isolated matchmaking key `payday2_original_pack_update_2` for the base and Steam matchmaking classes.
- Runtime validation remains pending.

- Restricted the Black Market weapon-modification list to the 266 weapon factory parts present in the Update 2 source baseline. Modern factory definitions are preserved internally for compatibility with retained assets and blueprints.
