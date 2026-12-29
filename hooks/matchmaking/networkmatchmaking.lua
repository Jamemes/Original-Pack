-- Keep Original Pack: Update 2 users in their own matchmaking pool.
-- This hook runs after the game's NetworkMatchMaking class has been loaded.
local key = "payday2_original_pack_update_2"

if NetworkMatchMaking then
    NetworkMatchMaking._BUILD_SEARCH_INTEREST_KEY = key
    if Application and Application.debug then
        Application:debug("[Original Pack Update 2] Base matchmaking key: " .. key)
    end
else
    if Application and Application.error then
        Application:error("[Original Pack Update 2] NetworkMatchMaking class was not available after require.")
    end
end

dofile(ModPath .. "hooks/difficulties/matchmaking.lua")
