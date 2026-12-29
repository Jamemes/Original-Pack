-- Older mission graphs may add individual spawn dummies instead of groups.
-- Keep them out of the area map as well, before any police force accounting.
dofile(ModPath .. "hooks/no_cloakers/vent_policy.lua")
local filter = OriginalPackU2FilterVentSpawnPoints
local native_activated = ElementEnemyPreferedAdd.on_script_activated

function ElementEnemyPreferedAdd:on_script_activated(...)
    native_activated(self, ...)
    if self._group_data and self._group_data.spawn_points then
        local original = self._group_data.spawn_points
        local valid = filter(original)
        -- A now-empty individual list must not mask group removal for the
        -- same preference element (native remove checks individual IDs first).
        if valid ~= original and #valid == 0 then
            self._group_data.spawn_points = nil
        else
            self._group_data.spawn_points = valid
        end
    end
end
