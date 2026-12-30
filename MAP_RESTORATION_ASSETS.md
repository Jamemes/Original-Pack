# Original Update 2 map assets needed

The historical and 250.1 Lua sources use identical world/package names for these stages:

| Stage | World resource directory | Package |
| --- | --- | --- |
| Rats, day 1 | `levels/narratives/h_alex_must_die/stage_1/` | `packages/narr_alex1` |
| Rats, day 2 | `levels/narratives/h_alex_must_die/stage_2/` | `packages/narr_alex2` |
| Big Oil, day 1 | `levels/narratives/e_welcome_to_the_jungle/stage_1/` | `packages/narr_jungle1` |

Extract the **entire original Update 2 resource directories**, not just decompiled Lua: world, mission, continent, instance and navigation data, and the referenced unit assets and dependencies (objects, models, materials, textures, sequences). Also extract the original `environments/`, `core/environments/` and `cube_lights/` directories for map lighting. Corresponding 250.1 assets are useful for auditing changed resource layouts.

The Rats day 1 extraction includes the van placement/mission sequence. Cook Off reuses the same world, so any restored Rats-specific behavior must not inadvertently change that separate contract. Rats day 2's original area triggers and Big Oil day 1's old physical layout also reside in world/mission data rather than Lua. Restoring the old gangster suspicion branch in code does not itself reconstruct these original triggers.

The current game's package loading, navigation compatibility, resource format and network mission element IDs should be verified before importing old serialized map data. Do not simply overwrite modern Diesel 3 resources with unverified 32-bit resources.
