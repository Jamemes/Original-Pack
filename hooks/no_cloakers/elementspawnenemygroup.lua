-- Omit only ventilation/hatch spawn points from native ambient and forced
-- groups. Mixed groups remain selectable; all-blocked groups are empty
-- before create_spawn_group would access spawn_points[1].
dofile(ModPath .. "hooks/no_cloakers/vent_policy.lua")
local filter = OriginalPackU2FilterVentSpawnPoints
local native_spawn_points = ElementSpawnEnemyGroup.spawn_points
local native_check = ElementSpawnEnemyGroup._check_spawn_points

function ElementSpawnEnemyGroup:spawn_points(...)
    return filter(native_spawn_points(self, ...))
end

function ElementSpawnEnemyGroup:_check_spawn_points(...)
    native_check(self, ...)
    local original = self._spawn_points
    local valid = filter(original)
    if valid ~= original then
        self._spawn_points = valid
        -- Random/ordered direct groups index the filtered list, not the
        -- original points; avoid stale indexes after eliminating a hatch.
        self._unused_randoms = {}
        for i = 1, #valid do self._unused_randoms[i] = i end
    end
end
