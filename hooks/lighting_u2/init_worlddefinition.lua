-- Preserve the existing placed-unit no-cloaker hook alongside map grading.
dofile(ModPath .. "hooks/no_cloakers/worlddefinition.lua")
dofile(ModPath .. "hooks/lighting_u2/worlddefinition.lua")
dofile(ModPath .. "hooks/map_cleanup/worlddefinition.lua")
if WorldDefinition and WorldDefinition._insert_instances then
    dofile(ModPath .. "hooks/maps_u2/world.lua")
end
dofile(ModPath .. "hooks/maps_u2/four_stores.lua")
