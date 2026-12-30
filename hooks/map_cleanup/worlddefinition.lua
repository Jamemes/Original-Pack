-- Filter before spawning, including delayed static/dynamic units. Native
-- WorldDefinition already handles absent/ignored units without constructing
-- invalid mission IDs; only the explicit optional collectible IDs are skipped.
dofile(ModPath .. "hooks/map_cleanup/unit_policy.lua")
local blocked = OriginalPackU2ExcludedCollectible
local native_make_unit = WorldDefinition.make_unit
function WorldDefinition:make_unit(data, offset, ...)
    if data and not Application:editor() and blocked(data.name) then
        return nil
    end
    return native_make_unit(self, data, offset, ...)
end
