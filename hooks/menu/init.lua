-- Order matters; Diesel dofile executes side effects without returning a value.
dofile(ModPath .. "menu.lua")
dofile(ModPath .. "hooks/menu/blt_options.lua")
