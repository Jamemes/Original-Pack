-- The existing inventory compatibility layer remains active.
dofile(ModPath .. "lib/managers/blackmarketmanager.lua")
dofile(ModPath .. "hooks/van_u2/blackmarket.lua")

-- Original roster preferences and native outfit consistency.
dofile(ModPath .. "hooks/team_ai/blackmarket_characters.lua")
dofile(ModPath .. "hooks/ownership_u2/blackmarket.lua")
