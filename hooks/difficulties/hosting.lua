-- PAYDAY 2's engine/BLT dofile may execute the chunk without forwarding
-- its return value. Read the shared global after loading, not dofile's result.
if not _G.OriginalPackUpdate2DifficultyPolicy then
	dofile(ModPath .. "hooks/difficulties/policy.lua")
end
local policy = _G.OriginalPackUpdate2DifficultyPolicy
if not policy then
	if log then log("[Original Pack U2] difficulty policy was not initialized; keeping native hook entry point") end
	return
end
if MenuCallbackHandler then
	for _, method in ipairs({"start_job", "start_single_player_job"}) do
		local native = MenuCallbackHandler[method]
		if native then
			MenuCallbackHandler[method] = function(self, job_data, ...)
				if not job_data then return end
				policy.normalize(job_data)
				return native(self, job_data, ...)
			end
		end
	end
end

if MenuCallbackHandler and MenuCallbackHandler.get_matchmake_attributes then
	local native=MenuCallbackHandler.get_matchmake_attributes
	function MenuCallbackHandler:get_matchmake_attributes(...)
		local settings=Global.game_settings
		if settings and not policy.allowed(settings.difficulty) then settings.difficulty=tweak_data:index_to_difficulty(policy.selection(settings.difficulty)) end
		return native(self,...)
	end
end
