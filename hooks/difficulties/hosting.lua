local policy = dofile(ModPath .. "hooks/difficulties/policy.lua")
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
