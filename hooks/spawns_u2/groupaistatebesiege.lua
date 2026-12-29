-- Bridge old U2 group templates into modern mission spawn-group point IDs.
-- Keep mission-authored forced spawns and other game modes on the native path.
local native_choose = GroupAIStateBesiege._choose_best_groups
local native_choose_group = GroupAIStateBesiege._choose_best_group
local native_force = GroupAIStateBesiege.force_spawn_group
local native_get_force = GroupAIStateBesiege.get_force_spawn_group
local native_balance = GroupAIStateBesiege._get_balancing_multiplier
local native_spawn = GroupAIStateBesiege._spawn_in_group
local native_assault = GroupAIStateBesiege._upd_assault_task
local native_phalanx = GroupAIStateBesiege._check_spawn_phalanx
local native_timed = GroupAIStateBesiege._check_spawn_timed_groups
local mvec3_dist_sq = mvector3.distance_sq

local function is_legacy(group_type)
	return type(group_type) == "string" and group_type:sub(1, 3) == "u2_"
end

local function legacy_waves(self)
	return self._tweak_data and self._tweak_data._u2_legacy_waves
end

local function role(group_type)
	if group_type == "tac_swat_rifle" or group_type == "tac_swat_rifle_flank"
		or group_type == "tac_swat_shotgun_rush" or group_type == "tac_swat_shotgun_flank" then
		return "regular"
	elseif group_type == "tac_shield_wall" or group_type == "tac_shield_wall_ranged" or group_type == "tac_shield_wall_charge" then
		return "shield"
	elseif group_type == "tac_tazer_flanking" or group_type == "tac_tazer_charge" then
		return "taser"
	elseif group_type == "tac_bull_rush" then
		return "tank"
	end
end

local function legacy_role(group_type)
	if group_type == "u2_CS_shields" or group_type == "u2_FBI_shields" then return "shield" end
	if group_type == "u2_CS_tazers" then return "taser" end
	if group_type == "u2_CS_tanks" or group_type == "u2_FBI_tanks" then return "tank" end
	return "regular"
end

local function native_candidates(self, best_groups, group, group_types, allowed_groups, weight)
	local valid = {}
	local defs = self._groupai_tweak_data.enemy_spawn_groups
	for _, id in ipairs(group_types or {}) do
		if defs[id] and not is_legacy(id) then table.insert(valid, id) end
	end
	return native_choose(self, best_groups, group, valid, allowed_groups or {}, weight)
end

function GroupAIStateBesiege:_choose_best_groups(best_groups, group, group_types, allowed_groups, weight)
	local ai = self._groupai_tweak_data
	local archived = ai._u2_wave_groups and ai._u2_wave_groups[allowed_groups]
	if not archived then
		return native_choose(self, best_groups, group, group_types, allowed_groups, weight)
	end
	if self._u2_forced_spawn then
		return native_candidates(self, best_groups, group, group_types, archived, weight)
	end

	local roles, explicit = {}, {}
	for _, id in ipairs(group_types or {}) do
		local r = role(id)
		if r then roles[r] = true end
		if is_legacy(id) then explicit[id] = true
		elseif ai.enemy_spawn_groups["u2_" .. id] and (id:match("^CS_") or id:match("^FBI_")) then explicit["u2_" .. id] = true end
	end

	-- A modern mission can have a bespoke spawn point with no legacy
	-- tactical counterpart. Preserve native data for these authored points.
	if not next(roles) and not next(explicit) then
		return native_candidates(self, best_groups, group, group_types, archived, weight)
	end

	local total = 0
	for id, probabilities in pairs(allowed_groups) do
		local definition = ai.enemy_spawn_groups[id]
		if definition and is_legacy(id) and (explicit[id] or roles[legacy_role(id)]) then
			local cat_weight = self:_get_difficulty_dependent_value(probabilities)
			-- Do not bias U2 groups merely because a map lists multiple modern
			-- spawn tags for the same role. Each eligible category is counted once.
			if cat_weight > 0 then
				local mod_weight = weight * cat_weight
				table.insert(best_groups, {group = group, group_type = id, wght = mod_weight, cat_weight = cat_weight, dis_weight = weight})
				total = total + mod_weight
			end
		end
	end
	return total
end

local function force_call(self, method, ...)
	local old = self._u2_forced_spawn
	self._u2_forced_spawn = true
	local ok, a, b = pcall(method, self, ...)
	self._u2_forced_spawn = old
	if not ok then error(a, 0) end
	return a, b
end

function GroupAIStateBesiege:force_spawn_group(...)
	return force_call(self, native_force, ...)
end

function GroupAIStateBesiege:get_force_spawn_group(...)
	return force_call(self, native_get_force, ...)
end

function GroupAIStateBesiege:_choose_best_group(best_groups, total_weight)
	local group, group_type = native_choose_group(self, best_groups, total_weight)
	if group and is_legacy(group_type) and self._spawn_group_timers then
		-- U2 did not have the modern extra drama-dependent spawn-group cooldown.
		-- Retain the level-authored interval and native graph/path checks.
		self._spawn_group_timers[group.mission_element:id()] = nil
	end
	return group, group_type
end

function GroupAIStateBesiege:_get_balancing_multiplier(values)
	local assault = legacy_waves(self) and self._tweak_data.assault
	if assault and (values == assault.force_balance_mul or values == assault.force_pool_balance_mul or values == assault.sustain_duration_balance_mul) then
		local players = 0
		for _, data in pairs(self:all_player_criminals()) do
			if not data.status then players = players + 1 end
		end
		return values[math.clamp(players, 1, #values)]
	end
	return native_balance(self, values)
end

function GroupAIStateBesiege:_spawn_in_group(spawn_group, group_type, objective, task)
	if not is_legacy(group_type) then return native_spawn(self, spawn_group, group_type, objective, task) end
	local ai = self._groupai_tweak_data
	local original_limits = ai.special_unit_spawn_limits
	local limits = deep_clone(original_limits or {})
	for type_id, cap in pairs(ai._u2_special_limits or {}) do limits[type_id] = cap end
	-- The modern group builder reads JobManager's native global limit table.
	-- Override it only for this legacy ambient group, not other scripted units.
	ai.special_unit_spawn_limits = limits
	local old_delays = {}
	for _, data in ipairs(spawn_group.spawn_pts or {}) do old_delays[data] = data.delay_t end
	local ok, result = pcall(native_spawn, self, spawn_group, group_type, objective, task)
	ai.special_unit_spawn_limits = original_limits
	for data, delay in pairs(old_delays) do data.delay_t = delay end
	if not ok then error(result, 0) end
	return result
end

function GroupAIStateBesiege:_check_spawn_phalanx(...)
	if not legacy_waves(self) then return native_phalanx(self, ...) end
end

function GroupAIStateBesiege:_check_spawn_timed_groups(...)
	if not legacy_waves(self) then return native_timed(self, ...) end
end

function GroupAIStateBesiege:_upd_assault_task()
	if not legacy_waves(self) then return native_assault(self) end
	local task_data = self._task_data.assault

	if not task_data.active then
		return
	end

	local t = self._t

	self:_assign_recon_groups_to_retire()

	local force_pool = self:_get_difficulty_dependent_value(self._tweak_data.assault.force_pool) * self:_get_balancing_multiplier(self._tweak_data.assault.force_pool_balance_mul)
	local task_spawn_allowance = force_pool - (self._hunt_mode and 0 or task_data.force_spawned)

	if task_data.phase == "anticipation" then
		if task_spawn_allowance <= 0 then
			print("spawn_pool empty: -----------FADE-------------")

			task_data.phase = "fade"
			task_data.phase_end_t = t + self._tweak_data.assault.fade_duration
		elseif t > task_data.phase_end_t or self._drama_data.zone == "high" then
			self._assault_number = self._assault_number + 1

			managers.mission:call_global_event("start_assault")
			managers.hud:start_assault(self._assault_number)
			managers.groupai:dispatch_event("start_assault", self._assault_number)
			self:_set_rescue_state(false)

			task_data.phase = "build"
			task_data.phase_end_t = self._t + self._tweak_data.assault.build_duration
			task_data.is_hesitating = nil

			self:set_assault_mode(true)
			managers.trade:set_trade_countdown(false)
		else
			managers.hud:check_anticipation_voice(task_data.phase_end_t - t)
			managers.hud:check_start_anticipation_music(task_data.phase_end_t - t)

			if task_data.is_hesitating and self._t > task_data.voice_delay then
				if self._hostage_headcount > 0 then
					local best_group

					for _, group in pairs(self._groups) do
						if not best_group or group.objective.type == "reenforce_area" then
							best_group = group
						elseif best_group.objective.type ~= "reenforce_area" and group.objective.type ~= "retire" then
							best_group = group
						end
					end

					if best_group and self:_voice_delay_assault(best_group) then
						task_data.is_hesitating = nil
					end
				else
					task_data.is_hesitating = nil
				end
			end
		end
	elseif task_data.phase == "build" then
		if task_spawn_allowance <= 0 then
			task_data.phase = "fade"
			task_data.phase_end_t = t + self._tweak_data.assault.fade_duration
		elseif t > task_data.phase_end_t or self._drama_data.zone == "high" then
			local sustain_duration = math.lerp(self:_get_difficulty_dependent_value(self._tweak_data.assault.sustain_duration_min), self:_get_difficulty_dependent_value(self._tweak_data.assault.sustain_duration_max), math.random()) * self:_get_balancing_multiplier(self._tweak_data.assault.sustain_duration_balance_mul)

			managers.modifiers:run_func("OnEnterSustainPhase", sustain_duration)

			task_data.phase = "sustain"
			task_data.phase_end_t = t + sustain_duration
		end
	elseif task_data.phase == "sustain" then
		local end_t = self:assault_phase_end_time()

		task_spawn_allowance = managers.modifiers:modify_value("GroupAIStateBesiege:SustainSpawnAllowance", task_spawn_allowance, force_pool)

		if task_spawn_allowance <= 0 then
			task_data.phase = "fade"
			task_data.phase_end_t = t + self._tweak_data.assault.fade_duration
		elseif end_t < t and not self._hunt_mode then
			task_data.phase = "fade"
			task_data.phase_end_t = t + self._tweak_data.assault.fade_duration
		end
	else
		local end_assault = false
		local enemies_left = self:_count_police_force("assault")

		if not self._hunt_mode then
			-- Original U2 fade: retreat below seven enemies, or after 350s,
			-- and finish only when drama is low and at most three enemies are engaged.
			if enemies_left < 7 or t > task_data.phase_end_t + 350 then
				if t > task_data.phase_end_t - 8 and not task_data.said_retreat then
					if self._drama_data.amount < tweak_data.drama.assault_fade_end then
						task_data.said_retreat = true
						self:_police_announce_retreat()
					end
				elseif t > task_data.phase_end_t and self._drama_data.amount < tweak_data.drama.assault_fade_end and self:_count_criminals_engaged_force(4) <= 3 then
					end_assault = true
				end
			end

			if task_data.force_end or end_assault then
				print("assault task clear")

				task_data.active = nil
				task_data.phase = nil
				task_data.said_retreat = nil
				task_data.force_end = nil

				local force_regroup = task_data.force_regroup

				task_data.force_regroup = nil

				if self._draw_drama then
					self._draw_drama.assault_hist[#self._draw_drama.assault_hist][2] = t
				end

				managers.mission:call_global_event("end_assault")
				self:_begin_regroup_task(force_regroup)

				return
			end
		end
	end

	if self._drama_data.amount <= tweak_data.drama.low then
		for criminal_key, criminal_data in pairs(self._player_criminals) do
			self:criminal_spotted(criminal_data.unit)

			for group_id, group in pairs(self._groups) do
				if group.objective.charge then
					for u_key, u_data in pairs(group.units) do
						u_data.unit:brain():clbk_group_member_attention_identified(nil, criminal_key)
					end
				end
			end
		end
	end

	local primary_target_area = task_data.target_areas[1]

	if self:is_area_safe_assault(primary_target_area) then
		local target_pos = primary_target_area.pos
		local nearest_area, nearest_dis

		for criminal_key, criminal_data in pairs(self._player_criminals) do
			if not criminal_data.status then
				local dis = mvec3_dist_sq(target_pos, criminal_data.m_pos)

				if not nearest_dis or dis < nearest_dis then
					nearest_dis = dis
					nearest_area = self:get_area_from_nav_seg_id(criminal_data.tracker:nav_segment())
				end
			end
		end

		if nearest_area then
			primary_target_area = nearest_area
			task_data.target_areas[1] = nearest_area
		end
	end

	local nr_wanted = task_data.force - self:_count_police_force("assault")

	if task_data.phase == "anticipation" then
		nr_wanted = nr_wanted - 5
	end

	if nr_wanted > 0 and task_data.phase ~= "fade" then
		local used_event

		if task_data.use_spawn_event and task_data.phase ~= "anticipation" then
			task_data.use_spawn_event = false

			if self:_try_use_task_spawn_event(t, primary_target_area, "assault") then
				used_event = true
			end
		end

		if used_event or next(self._spawning_groups) then
			-- Nothing
		else
			local spawn_group, spawn_group_type = self:_find_spawn_group_near_area(primary_target_area, self._tweak_data.assault.groups, nil, nil, nil)

			if spawn_group then
				local grp_objective = {
					attitude = "avoid",
					pose = "crouch",
					stance = "hos",
					type = "assault_area",
					area = spawn_group.area,
					coarse_path = {
						{
							spawn_group.area.pos_nav_seg,
							spawn_group.area.pos
						}
					}
				}

				self:_spawn_in_group(spawn_group, spawn_group_type, grp_objective, task_data)
			end
		end
	end

	if task_data.phase ~= "anticipation" then
		if t > task_data.use_smoke_timer then
			task_data.use_smoke = true
		end

		self:detonate_queued_smoke_grenades()
	end

	self:_assign_enemy_groups_to_assault(task_data.phase)
end

-- Resolve against the LIVE objective after mission_element:produce(), which
-- can synchronously run mission callbacks and retire/reassign the group.
-- A one-time queue preflight cannot protect the native per-unit dereference.
local function area_objective(self, grp)
	if not grp or grp.element or not grp.area or not (grp.nav_seg or grp.area.pos_nav_seg) then return end
	local objective = self._create_objective_from_group_objective(grp)
	if objective and objective.type and objective.area then return objective end
end

local function unit_objective(self, task, unit)
	local group = task.group
	local grp = group and group.objective
	-- SO selection can also execute callbacks. If it replaced the group
	-- objective, resolve the replacement instead of assigning a stale SO.
	for attempt = 1, 3 do
		if not grp then return end
		local element = grp.element
		if element then
			if not element.get_random_SO then return end
			local objective = element:get_random_SO(unit)
			local current = group.objective
			if current == grp and current.element == element then
				if objective then objective.grp_objective = grp end
				return objective
			end
			grp = current
		else
			local objective = area_objective(self, grp)
			if objective then return self.clone_objective(objective) end
			return
		end
	end
end

local function finish_spawn_task(self, task)
	local group = task.group
	if group then
		group.has_spawned = true
		if group.size <= 0 then self._groups[group.id] = nil end
	end
	-- Mission callbacks may insert another task or remove this one; remove
	-- by identity, never by the pre-callback first/last queue position.
	for i, pending in ipairs(self._spawning_groups) do
		if pending == task then
			table.remove(self._spawning_groups, i)
			break
		end
	end
end

local function valid_pending_objective(task)
	local group = task.group
	local grp = group and group.objective
	return grp and ((grp.element and grp.element.get_random_SO)
		or (not grp.element and grp.area and (grp.nav_seg or grp.area.pos_nav_seg)))
end

function GroupAIStateBesiege:_perform_group_spawning(spawn_task, force, use_last)
	if not valid_pending_objective(spawn_task) then
		for _, spawn_info in pairs(spawn_task.units_remaining or {}) do spawn_info.amount = 0 end
		finish_spawn_task(self, spawn_task)
		return
	end
	local legacy = is_legacy(spawn_task.spawn_group_type)
	local nr_units_spawned = 0
	local produce_data = {
		name = true,
		spawn_ai = {}
	}
	local group_ai_tweak = self._groupai_tweak_data
	local spawn_points = spawn_task.spawn_group.spawn_pts

	local function _try_spawn_unit(u_type_name, spawn_entry)
		if nr_units_spawned >= GroupAIStateBesiege._MAX_SIMULTANEOUS_SPAWNS and not force then
			return
		end

		local hopeless = true
		local current_unit_type = tweak_data.levels:get_ai_group_type()
		local category = group_ai_tweak.unit_categories[u_type_name]
		if not category or not category.access or not category.unit_types then
			return true
		end
		local units = category.unit_types[current_unit_type] or (legacy and category.unit_types.america)
		if type(units) ~= "table" or #units == 0 then
			return true
		end

		for _, sp_data in ipairs(spawn_points) do
			if (sp_data.accessibility == "any" or category.access[sp_data.accessibility]) and (not sp_data.amount or sp_data.amount > 0) and sp_data.mission_element and sp_data.mission_element:enabled() then
				hopeless = false

				if self._t > (sp_data.delay_t or 0) then
					produce_data.name = units[math.random(#units)]
					produce_data.name = managers.modifiers:modify_value("GroupAIStateBesiege:SpawningUnit", produce_data.name)

					local spawned_unit = sp_data.mission_element:produce(produce_data)
					if not alive(spawned_unit) then return true end
					local u_key = spawned_unit:key()
					local objective = unit_objective(self, spawn_task, spawned_unit)
					if not objective or not alive(spawned_unit) then
						if alive(spawned_unit) then spawned_unit:set_slot(0) end
						return true
					end

					local u_data = self._police[u_key]
					if not u_data then
						spawned_unit:set_slot(0)
						return true
					end

					self:set_enemy_assigned(objective.area, u_key)

					if spawn_entry.tactics then
						u_data.tactics = spawn_entry.tactics
						u_data.tactics_map = {}

						for _, tactic_name in ipairs(u_data.tactics) do
							u_data.tactics_map[tactic_name] = true
						end
					end

					local brain_ext = spawned_unit:brain()

					brain_ext:set_spawn_entry(spawn_entry, u_data.tactics_map)

					u_data.rank = spawn_entry.rank

					self:_add_group_member(spawn_task.group, u_key)

					if brain_ext:is_available_for_assignment(objective) then
						if objective.element and objective.element.clbk_objective_administered then
							objective.element:clbk_objective_administered(spawned_unit)
						end

						brain_ext:set_objective(objective)
					else
						brain_ext:set_followup_objective(objective)
					end

					nr_units_spawned = nr_units_spawned + 1

					if spawn_task.ai_task then
						spawn_task.ai_task.force_spawned = spawn_task.ai_task.force_spawned + 1

						brain_ext:set_spawned_in_phase(spawn_task.ai_task.phase)
					end

					sp_data.delay_t = self._t + sp_data.interval

					if sp_data.amount then
						sp_data.amount = sp_data.amount - 1
					end

					return true
				end
			end
		end

		if hopeless then
			return true
		end
	end

	-- Preserve native 250.1 scheduling for mission-authored spawn pools
	-- (one attempt per type per pass); only the U2 groups refill repeatedly.
	local function try_type(u_type_name, spawn_info)
		while spawn_info.amount > 0 do
			if not _try_spawn_unit(u_type_name, spawn_info.spawn_entry) then break end
			spawn_info.amount = spawn_info.amount - 1
			if not legacy then break end
		end
	end
	for u_type_name, spawn_info in pairs(spawn_task.units_remaining) do
		local category = group_ai_tweak.unit_categories[u_type_name]
		if not category or not category.access or not category.access.acrobatic then
			try_type(u_type_name, spawn_info)
		end
	end
	for u_type_name, spawn_info in pairs(spawn_task.units_remaining) do
		try_type(u_type_name, spawn_info)
	end

	for _, spawn_info in pairs(spawn_task.units_remaining) do
		if spawn_info.amount > 0 then return end
	end
	finish_spawn_task(self, spawn_task)
end

if log then log("[Original Pack U2] guarded per-unit group spawning loaded") end
