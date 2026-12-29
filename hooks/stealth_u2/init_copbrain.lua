-- Order matters; Diesel dofile executes side effects without returning a value.
dofile(ModPath .. "lib/units/enemies/cop/copbrain.lua")
dofile(ModPath .. "hooks/stealth_u2/cop_hostage_move.lua")
