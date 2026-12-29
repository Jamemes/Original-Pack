-- Cover explicitly placed and delayed-load cloaker units in modern levels.
-- The native make_unit keeps the editor/mission ID and network synchronization.
dofile(ModPath .. "hooks/no_cloakers/unit_map.lua")
local replace = OriginalPackU2NoCloakerReplace
local native_make_unit = WorldDefinition.make_unit
function WorldDefinition:make_unit(data, offset, ...)
    if data and not Application:editor() then
        local replacement, changed = replace(data.name)
        if changed then
            local copy = {}
            for k, v in pairs(data) do copy[k] = v end
            copy.name = replacement
            -- The new enemy uses its own base materials; a cloaker-specific
            -- mesh/material override may not exist on the regular SWAT.
            copy.mesh_variation = nil
            copy.material_variation = nil
            data = copy
        end
    end
    return native_make_unit(self, data, offset, ...)
end
