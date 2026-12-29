-- Order matters; Diesel dofile executes side effects without returning a value.
dofile(ModPath .. "hooks/flashbang_u2/environmentcontrollermanager.lua")
dofile(ModPath .. "hooks/hit_u2/environmentcontrollermanager.lua")
