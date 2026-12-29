-- Order matters; Diesel dofile executes side effects without returning a value.
dofile(ModPath .. "hooks/interactions/disable_atm_ecm.lua")
dofile(ModPath .. "hooks/stealth_u2/hostage_interactions.lua")
