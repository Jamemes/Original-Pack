-- Steam uses a separate subclass and sets its own search-interest key.
-- Keep it aligned with the base class for modded Update 2 clients.
local key = "payday2_original_pack_update_2"

if NetworkMatchMakingSTEAM then
    NetworkMatchMakingSTEAM._BUILD_SEARCH_INTEREST_KEY = key
    if Application and Application.debug then
        Application:debug("[Original Pack Update 2] Steam matchmaking key: " .. key)
    end
else
    if Application and Application.error then
        Application:error("[Original Pack Update 2] NetworkMatchMakingSTEAM class was not available after require.")
    end
end

dofile(ModPath .. "hooks/difficulties/matchmakingsteam.lua")
