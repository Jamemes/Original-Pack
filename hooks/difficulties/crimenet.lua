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
local function permitted(row)
	return row and policy.allowed(row.difficulty_id or row.difficulty)
		and (not row.difficulty or policy.allowed(row.difficulty))
end
local function remove_unsupported(rows)
	for i=#rows,1,-1 do
		if not permitted(rows[i]) then table.remove(rows,i) end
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
-- Presets can be cached, changed by filters, or inserted by scripts after
-- the normal generator. Enforce the policy at the final game/UI boundaries.
-- Keep the numeric preset IDs stable: active timers and GUI jobs use them.
local function normalize_preset(row)
	if not row then return false end
	local before_id,before_name=row.difficulty_id,row.difficulty
	local rank=policy.selection(before_id or before_name)
	local name=tweak_data:index_to_difficulty(rank)
	row.difficulty_id,row.difficulty=rank,name
	return before_id~=rank or before_name~=name
end
local function normalize_cached_row(self,id,row)
	if not normalize_preset(row) then return end
	local active=self._active_jobs and self._active_jobs[id]
	if active and active.added then
		local mc=managers.menu_component
		if mc and mc.remove_crimenet_gui_job then mc:remove_crimenet_gui_job(id) end
		active.added=false
	end
end
local function normalize_cached(self,only_active)
	local presets=self._presets or {}
	if only_active then
		for id in pairs(self._active_jobs or {}) do normalize_cached_row(self,id,presets[id]) end
	else
		for id,row in ipairs(presets) do normalize_cached_row(self,id,row) end
	end
end
if CrimeNetManager then
	for _, name in ipairs({"_setup","update_difficulty_filter"}) do
		local original=CrimeNetManager[name]
		if original then CrimeNetManager[name]=function(self,...)
			normalize_filter()
			local result=original(self,...)
			normalize_cached(self)
			return result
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
	local activate=CrimeNetManager.activate_job
	if activate then function CrimeNetManager:activate_job(...)
		normalize_cached(self)
		if not self._presets or #self._presets==0 then return end
		return activate(self,...)
	end end
	local spawn=CrimeNetManager.spawn_job
	if spawn then function CrimeNetManager:spawn_job(name,difficulty,...)
		if difficulty and not policy.allowed(difficulty) then return false end
		normalize_cached(self)
		if not self._presets then return false end
		return spawn(self,name,difficulty,...)
	end end
	local preset=CrimeNetManager.preset
	if preset then function CrimeNetManager:preset(id,...)
		local row=preset(self,id,...)
		normalize_preset(row)
		return row
	end end
	local update=CrimeNetManager.update
	if update then function CrimeNetManager:update(...)
		if self._active then normalize_cached(self,true) end
		return update(self,...)
	end end
end
if CrimeNetGui then
	for _, name in ipairs({"add_server_job","update_server_job"}) do
		local native=CrimeNetGui[name]
		if native then CrimeNetGui[name]=function(self,data,...)
			if not permitted(data) then return end
			return native(self,data,...)
		end end
	end
	local create=CrimeNetGui._create_job_gui
	if create then function CrimeNetGui:_create_job_gui(data,kind,...)
		if kind=="preset" then normalize_preset(data) end
		return create(self,data,kind,...)
	end end
end
