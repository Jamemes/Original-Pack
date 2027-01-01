-- Load the existing recreation hook before the independent Update 2 overlays.
dofile(ModPath .. "lib/tweak_data/tweakdata.lua")
dofile(ModPath .. "hooks/skills/tweakdata.lua")
dofile(ModPath .. "hooks/armor/tweak_values.lua")
dofile(ModPath .. "hooks/armor/carry_types.lua")

-- U2 Firestarter used the bank cubemap and had no later stealth XP bonus.
-- Keep modern max_bags / networking / DLC compatibility fields.
for _,id in ipairs({"firestarter_1","firestarter_2","firestarter_3"}) do
    local level=tweak_data.levels and tweak_data.levels[id]
    if level then level.cube="cube_apply_heist_bank"; level.ghost_bonus=0 end
end
