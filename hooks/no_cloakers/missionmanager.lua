-- Some authored mission elements use the generic CoreElementSpawnUnit
-- instead of ElementSpawnEnemyDummy. Filter only the listed enemy unit paths
-- before native network checks and spawn/sequence execution. Keep all IDs,
-- counters, links and other authored mission properties.
dofile(ModPath .. "hooks/no_cloakers/unit_map.lua")
local replace = OriginalPackU2NoCloakerReplace
if not CoreElementSpawnUnit and core then
    pcall(function() core:import("CoreElementSpawnUnit") end)
end
local cls = CoreElementSpawnUnit and CoreElementSpawnUnit.ElementSpawnUnit
if cls and not cls._u2_no_cloakers then
    local native_init = cls.init
    cls._u2_no_cloakers = true
    function cls:init(...)
        native_init(self, ...)
        local replacement, changed = replace(self._values.unit_name)
        if changed then
            self._values.unit_name = replacement
        end
    end
end

-- The generic native "none" spawn path keeps enabled flags and all authored
-- downstream links, while completely suppressing only these optional pickups.
dofile(ModPath .. "hooks/map_cleanup/unit_policy.lua")
local blocked = OriginalPackU2ExcludedCollectible
if cls and not cls._u2_no_collectibles then
    cls._u2_no_collectibles = true
    local native_init = cls.init
    function cls:init(...)
        native_init(self, ...)
        if not (Application and Application:editor()) and blocked(self._values.unit_name) then
            self._values.unit_name = "none"
        end
    end
end
