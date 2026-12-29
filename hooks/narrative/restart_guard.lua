-- Native 250.1 already hides restart/retry options and ends failed Pro Jobs.
-- Guard the concrete callbacks as well, including a stale previous menu.
local function is_pro_job()
	return managers.job and managers.job:is_current_job_professional()
end

for _, method in ipairs({"restart_game", "restart_level"}) do
	local original = MenuCallbackHandler[method]
	if original then
		MenuCallbackHandler[method] = function(self, ...)
			if is_pro_job() then
				return
			end
			return original(self, ...)
		end
	end
end
