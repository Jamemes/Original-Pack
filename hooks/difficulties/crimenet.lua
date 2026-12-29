local policy = dofile(ModPath .. "hooks/difficulties/policy.lua")
local function remove_unsupported(rows)
	for i=#rows,1,-1 do
		if not policy.allowed(rows[i].difficulty_id or rows[i].difficulty) then table.remove(rows,i) end
	end
	return rows
end
local function normalize_filter()
	local value=managers.user:get_setting("crimenet_filter_difficulty")
	if not policy.valid_filter(value) then
		managers.user:set_setting("crimenet_filter_difficulty",-1)
		if managers.network and managers.network.matchmake and managers.network.matchmake.add_lobby_filter then
			managers.network.matchmake:add_lobby_filter("difficulty",-1,"equal")
		end
	end
end
if CrimeNetManager then
	for _, name in ipairs({"_setup","update_difficulty_filter"}) do
		local original=CrimeNetManager[name]
		if original then CrimeNetManager[name]=function(self,...)
			normalize_filter()
			return original(self,...)
		end end
	end
	local native=CrimeNetManager.get_jobs_by_player_stars
	if native then function CrimeNetManager:get_jobs_by_player_stars(...)
		return remove_unsupported(native(self,...))
	end end
	local jc=CrimeNetManager._get_jobs_by_jc
	if jc then function CrimeNetManager:_get_jobs_by_jc(...)
		local rows=jc(self,...)
		for index,jobs in pairs(rows) do remove_unsupported(jobs); if #jobs==0 then rows[index]=nil end end
		return rows
	end end
end
if CrimeNetGui then
	for _, name in ipairs({"add_server_job","update_server_job"}) do
		local native=CrimeNetGui[name]
		if native then CrimeNetGui[name]=function(self,data,...)
			if not data or not policy.allowed(data.difficulty_id or data.difficulty) then return end
			return native(self,data,...)
		end end
	end
end
