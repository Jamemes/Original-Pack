-- Run from repository root: texlua tests/vent_spawns_u2.lua
-- Pinned 250.1 source fixtures (f5715bdb) exercise actual spawn/registration entry points.
ModPath="./"
local native_dofile=dofile
dofile=function(path)native_dofile(path)end
local function eq(a,b)assert(a==b,tostring(a).." ~= "..tostring(b))end
local function nop()end
function clone(t)local c={} for k,v in pairs(t)do c[k]=v end return c end
function class(parent)local c={super=parent};c.__index=c;return setmetatable(c,{__index=parent})end
function table.index_of(t,v)for i,x in ipairs(t)do if x==v then return i end end return -1 end
math.mod=math.mod or function(a,b)return a%b end
local idstrings={}
function Idstring(s)
 if type(s)=="table" then return s end
 if not idstrings[s] then idstrings[s]={key=function()return s end} end
 return idstrings[s]
end
callback=function()return nop end
core={import=nop}
local elements={}
local base={
 init=function(self,script,data)self._values=data.values;self._id=data.id end,
 value=function(self,name)return self._values[name]end,
 enabled=function(self)return self._values.enabled end,
 get_mission_element=function(_,id)return elements[id]end,
 get_random_table_value=function(_,value)return value end,
 get_orientation=function()return {} end,
 on_executed=function(self,unit)self.linked=(self.linked or 0)+1;self.instigator=unit end
}
CoreMissionScriptElement={MissionScriptElement=base}
CopActionAct={_act_redirects={civilian_spawn={}}}
CopActionAct._act_redirects.enemy_spawn = {
	"e_sp_ss_dropbag",
	"e_sp_ss_exitcar_right",
	"e_sp_car_exit_to_cbt_front_l",
	"e_sp_car_exit_to_cbt_front_r",
	"e_sp_car_exit_to_cbt_front_l_var2",
	"e_sp_car_exit_to_cbt_front_r_var2",
	"e_sp_car_exit_to_cbt_front_l_var3",
	"e_sp_car_exit_to_cbt_front_r_var3",
	"e_sp_jump_down_heli_cbt_right",
	"e_sp_jump_down_heli_cbt_left",
	"e_sp_climb_up_8m_left",
	"e_sp_climb_up_8m_right",
	"e_sp_hurt_from_truck",
	"e_sp_aim_rifle_crh",
	"e_sp_aim_rifle_std",
	"e_sp_crh_to_std_rifle",
	"e_sp_down_12m",
	"e_sp_down_16m",
	"e_sp_kick_enter",
	"e_sp_down_train_roof_hatch",
	"e_sp_kick",
	"e_sp_kicked",
	"e_sp_sit_sleep_over_desk",
	"e_sp_fwd_5m_down_5m_swing",
	"e_sp_slide_to_dwn_5m",
	"e_sp_slide_to_dwn_10m",
	"e_sp_slide_to_dwn_10m_var2",
	"e_sp_dah_up_climb_one_window",
	"e_sp_dah_up_climb_to_roof",
	"e_sp_dah_up_balcony",
	"e_sp_boat_stairs_var1",
	"e_sp_boat_stairs_var2",
	"e_sp_boat_stairs_var3",
	"e_sp_boat_climb",
	"e_sp_uno_ground",
	"e_sp_uno_wall",
	"e_sp_uno_jump_in",
	"e_sp_fight_winner",
	"e_sp_right_to_roof",
	"e_sp_right_to_floor_4",
	"e_sp_right_to_floor_3",
	"e_sp_right_to_floor_2",
	"e_sp_left_to_roof",
	"e_sp_back_to_roof",
	"e_sp_left_to_floor_4",
	"e_sp_left_to_floor_3",
	"e_sp_left_to_floor_2",
	"e_sp_left_to_floor_1",
	"e_sp_back_to_floor_3",
	"e_sp_back_to_floor_2",
	"e_sp_back_to_floor_1",
	"e_sp_stand_sniper_loop",
	"e_sp_right_to_floor_3_var2",
	"e_sp_right_to_floor_2_var2",
	"e_sp_right_to_floor_4_var2",
	"e_sp_left_to_floor_2_var2",
	"e_sp_left_to_floor_1_3_4_var2",
	"e_sp_fight_looser_r",
	"e_sp_fight_looser_l",
	"e_sp_loop_hands_up",
	"e_sp_loop_aim_shout",
	"e_sp_kick_enter_bulldozer",
	"e_sp_fwd_4m_jump_dwn_4_5m",
	"e_sp_down_17m",
	"e_sp_swing_in_4_2m",
	"e_sp_down_17m_var2",
	"e_sp_run_jump_far",
	"e_sp_up_1_down_9_25m",
	"e_sp_up_1_down_19_5m",
	"e_sp_up_2_75_down_1_25m",
	"e_sp_up_1_down_9m",
	"e_sp_up_1_5_down_9m",
	"e_sp_up_1_down_13m",
	"e_sp_over_2_3m",
	"e_sp_down_8m",
	"e_sp_window_down_4m",
	"e_sp_window_down_8m",
	"e_sp_down_12m_var2",
	"e_sp_down_8m_var2",
	"e_sp_down_4m_var2",
	"e_sp_down_4m_var1",
	"e_sp_down_9_6m",
	"e_sp_repel_into_window",
	"e_sp_roof_run_repel_into_window",
	"e_sp_down_16m_right",
	"e_sp_down_16m_left",
	"e_sp_down_8m_right",
	"e_sp_down_8m_left",
	"e_sp_up_1_down_9m_var2",
	"e_sp_up_1_down_9m_var3",
	"e_sp_down_8m_var3",
	"e_sp_down_8m_var4",
	"e_sp_over_3_35m",
	"e_sp_over_1m_dwn_12m",
	"e_sp_swing_dwn_11m",
	"e_sp_climb_over_4m",
	"e_sp_dwn_22m",
	"e_sp_down_13m",
	"e_sp_down_15m_var1",
	"e_sp_down_15m_var2",
	"e_sp_down_15m_var3",
	"e_sp_dwn_21m",
	"e_sp_down_4_5m",
	"e_sp_up_ 2_75_fwd_2_7_dwn_2_75m",
	"e_sp_over_3m",
	"e_sp_crawl_out_down_1m_var1",
	"e_sp_crawl_out_down_1m_var2",
	"e_sp_crawl_out_down_1m_var3",
	"e_sp_over_3m_fwd_4m",
	"e_sp_over_3m_fwd_2m_roll",
	"e_sp_run_2m_turn_r_10m",
	"e_sp_run_2m_turn_l_10m",
	"e_sp_run_2m_turn_r_14m",
	"e_sp_run_2m_turn_l_14m",
	"e_sp_armored_truck_1st",
	"e_sp_armored_truck_2nd",
	"e_sp_armored_truck_3rd",
	"e_sp_dizzy_stand",
	"e_sp_dizzy_get_up",
	"e_sp_dizzy_walk_left",
	"e_sp_dizzy_walk_right",
	"e_sp_dizzy_fall_get_up",
	"e_sp_dizzy_stand_v2",
	"e_sp_dizzy_walk_inplace",
	"e_sp_dizzy_look_around",
	"e_sp_car_exit_ntrl_front_r",
	"e_sp_car_exit_ntrl_front_l",
	"e_sp_dwn_5m",
	"e_sp_jump_cliff_to_roof",
	"e_sp_down_17m_cliff",
	"e_sp_climb_up_11m_down_0_7m",
	"e_sp_up_0_5_down_10m_swing_in",
	"e_sp_up_1m_down_5_5m_swing_in",
	"e_sp_dwn_10m",
	"e_sp_dwn_11m_var2",
	"e_sp_fwd_5m_dwn_11m",
	"e_sp_down_5_5m",
	"e_sp_window_down_4_5m",
	"e_sp_up_1m_down_8m_swing",
	"e_sp_fwd_1m_dwn_7_5m",
	"e_sp_down_6m",
	"e_sp_down_6m_var2",
	"e_sp_down_7m",
	"e_sp_down_7m_var2",
	"e_sp_dwn_10_25m",
	"e_sp_climb_over_2m",
	"e_sp_climb_up_6m_down_1m",
	"e_sp_over_1m_down_7m",
	"e_sp_climb_up_3m_down_1m",
	"e_sp_over_1_3m_down_8_3_m",
	"e_sp_window_down_7n25m",
	"e_sp_climb_up_bridge_v2",
	"e_sp_dwn_11m",
	"e_sp_swing_dwn_7m_window",
	"e_sp_over_1m_dwn_7m",
	"e_sp_over_1m_swing_dwn_7m_window",
	"e_sp_over_1m_dwn_8m_swing",
	"e_sp_up_ledge",
	"e_sp_down_10m_swing_in",
	"e_sp_down_10m_swing_in_var2",
	"e_sp_down_10m_swing_in_var3",
	"e_sp_stumble_var2",
	"e_sp_stumble_var1",
	"e_sp_clk_3m_dwn_vent",
	"e_sp_clk_exit_vent_1_5m",
	"e_sp_clk_3_5m_dwn_vent",
	"e_sp_clk_3_5m_dwn_vent_var2",
	"e_sp_clk_up_manhole",
	"e_sp_clk_up_water",
	"e_sp_clk_over_2_5m",
	"e_sp_clk_jump_dwn_5m_heli_l",
	"e_sp_barn_door_open_l",
	"e_sp_barn_door_open_r",
	"e_sp_clk_4_5m_dwn_vent",
	"e_sp_unarmed_helicopter_step_out1",
	"e_sp_unarmed_helicopter_step_out2",
	"e_sp_bulldozer_turn_chair",
	"e_sp_up_1m_dwn_4_5m_roll",
	"e_sp_up_1m_dwn_4_5m",
	"e_sp_elevator_escape"
}
core:import("CoreMissionScriptElement")

ElementSpawnEnemyDummy = ElementSpawnEnemyDummy or class(CoreMissionScriptElement.MissionScriptElement)
ElementSpawnEnemyDummy._unit_destroy_clbk_key = "ElementSpawnEnemyDummy"
ElementSpawnEnemyDummy.ACCESSIBILITIES = {
	"any",
	"walk",
	"acrobatic"
}

function ElementSpawnEnemyDummy:init(...)
	ElementSpawnEnemyDummy.super.init(self, ...)

	self._enemy_name = self._values.enemy and Idstring(self._values.enemy) or Idstring("units/payday2/characters/ene_swat_1/ene_swat_1")
	self._values.enemy = nil
	self._units = {}
	self._events = {}

	self:_finalize_values()
end

function ElementSpawnEnemyDummy:_finalize_values()
	local values = self._values

	values.spawn_action = self:value("spawn_action")

	local function _save_boolean(name_in)
		values[name_in] = values[name_in] or nil
	end

	local function _nil_if_none(name_in)
		if not values[name_in] or values[name_in] == "none" then
			values[name_in] = nil
		end
	end

	local function _index_or_nil(table_in, name_in)
		local found_index = table.index_of(table_in, values[name_in])

		values[name_in] = found_index ~= -1 and found_index or nil
	end

	_nil_if_none("force_pickup")
	_index_or_nil(CopActionAct._act_redirects.enemy_spawn, "spawn_action")
	_index_or_nil(CopActionAct._act_redirects.civilian_spawn, "state")
	_save_boolean("participate_to_group_ai")
	_index_or_nil(self.ACCESSIBILITIES, "accessibility")

	values.voice = values.voice and values.voice ~= 0 and values.voice or nil

	if values.team == "default" then
		values.team = nil
	end

	self._values = clone(values)
end

function ElementSpawnEnemyDummy:enemy_name()
	return self._enemy_name
end

function ElementSpawnEnemyDummy:units()
	return self._units
end

function ElementSpawnEnemyDummy:produce(params)
	if not managers.groupai:state():is_AI_enabled() then
		return
	end

	local unit

	if params and params.name then
		unit = safe_spawn_unit(params.name, self:get_orientation())

		local spawn_ai = self:_create_spawn_AI_parametric(params.stance, params.objective, self._values)

		unit:brain():set_spawn_ai(spawn_ai)
	else
		local enemy_name = self:value("enemy") or self._enemy_name

		unit = safe_spawn_unit(enemy_name, self:get_orientation())

		local objective
		local action = self._create_action_data(CopActionAct._act_redirects.enemy_spawn[self._values.spawn_action])
		local stance = managers.groupai:state():enemy_weapons_hot() and "cbt" or "ntl"

		if action.type == "act" then
			objective = {
				type = "act",
				action = action,
				stance = stance
			}
		end

		local spawn_ai = {
			init_state = "idle",
			objective = objective
		}

		unit:brain():set_spawn_ai(spawn_ai)

		local team_id = params and params.team or self._values.team or tweak_data.levels:get_default_team_ID(unit:base():char_tweak().access == "gangster" and "gangster" or "combatant")

		if self._values.participate_to_group_ai then
			managers.groupai:state():assign_enemy_to_group_ai(unit, team_id)
		else
			managers.groupai:state():set_char_team(unit, team_id)
		end

		if self._values.voice then
			unit:sound():set_voice_prefix(self._values.voice)
		end
	end

	unit:base():hide_and_remove_collisions_for_a_few_frames()
	unit:base():add_destroy_listener(self._unit_destroy_clbk_key, callback(self, self, "clbk_unit_destroyed"))

	unit:unit_data().mission_element = self

	table.insert(self._units, unit)
	self:event("spawn", unit)

	if self._values.force_pickup and self._values.force_pickup ~= "none" then
		local pickup_name = self._values.force_pickup ~= "no_pickup" and self._values.force_pickup or nil

		unit:character_damage():set_pickup(pickup_name)
	end

	return unit
end

function ElementSpawnEnemyDummy:clbk_unit_destroyed(unit)
	local u_key = unit:key()

	for i, owned_unit in ipairs(self._units) do
		if owned_unit:key() == u_key then
			table.remove(self._units, i)
		end
	end
end

function ElementSpawnEnemyDummy:event(name, unit)
	if self._events[name] then
		for _, callback in ipairs(self._events[name]) do
			callback(unit)
		end
	end
end

function ElementSpawnEnemyDummy:add_event_callback(name, callback)
	self._events[name] = self._events[name] or {}

	table.insert(self._events[name], callback)
end

function ElementSpawnEnemyDummy:on_executed(instigator)
	if not self._values.enabled then
		return
	end

	if not managers.groupai:state():is_AI_enabled() and not Application:editor() then
		return
	end

	local unit = self:produce()

	ElementSpawnEnemyDummy.super.on_executed(self, unit)
end

function ElementSpawnEnemyDummy:_create_spawn_AI_parametric(stance, objective, spawn_properties)
	local entry_action = self._create_action_data(CopActionAct._act_redirects.enemy_spawn[self._values.spawn_action])

	if entry_action.type == "act" then
		local followup_objective = objective

		objective = {
			type = "act",
			action = entry_action,
			followup_objective = followup_objective
		}
	end

	return {
		init_state = "idle",
		stance = stance,
		objective = objective,
		params = {
			scan = true
		}
	}
end

function ElementSpawnEnemyDummy._create_action_data(anim_name)
	if not anim_name or anim_name == "none" then
		return {
			body_part = 1,
			sync = true,
			type = "idle"
		}
	else
		return {
			align_sync = true,
			body_part = 1,
			type = "act",
			variant = anim_name,
			blocks = {
				action = -1,
				heavy_hurt = -1,
				hurt = -1,
				walk = -1
			}
		}
	end
end

function ElementSpawnEnemyDummy:unspawn_all_units()
	for _, unit in ipairs(self._units) do
		if alive(unit) then
			unit:brain():set_active(false)
			unit:base():set_slot(unit, 0)
		end
	end
end

function ElementSpawnEnemyDummy:kill_all_units()
	for _, unit in ipairs(self._units) do
		if alive(unit) then
			unit:character_damage():damage_mission({
				damage = 1000,
				forced = true
			})
		end
	end
end

function ElementSpawnEnemyDummy:execute_on_all_units(func)
	for _, unit in ipairs(self._units) do
		if alive(unit) then
			func(unit)
		end
	end
end

function ElementSpawnEnemyDummy:accessibility()
	return self.ACCESSIBILITIES[self._values.accessibility]
end

core:import("CoreMissionScriptElement")

ElementSpawnEnemyGroup = ElementSpawnEnemyGroup or class(CoreMissionScriptElement.MissionScriptElement)

function ElementSpawnEnemyGroup:init(...)
	ElementSpawnEnemyGroup.super.init(self, ...)

	self._group_data = {}
	self._group_data.amount = self._values.amount
	self._group_data.spawn_type = self._values.spawn_type
	self._group_data.ignore_disabled = self._values.ignore_disabled
	self._group_data.spawn_points = {}
	self._unused_randoms = {}

	self:_finalize_values()
end

function ElementSpawnEnemyGroup:_finalize_values()
	local values = self._values

	if values.team == "default" then
		values.team = nil
	end

	if values.preferred_spawn_groups then
		self:_chk_spawn_group_references(values.preferred_spawn_groups)
	end
end

function ElementSpawnEnemyGroup:_chk_spawn_group_references(preferred_groups)
	local ref_chk
	local t_ins = table.insert

	for group_id, group_data in pairs(tweak_data.group_ai.enemy_spawn_groups) do
		ref_chk = group_data.spawn_point_chk_ref

		if ref_chk then
			for _, group_type in ipairs(preferred_groups) do
				if ref_chk[group_type] then
					t_ins(preferred_groups, group_id)

					break
				end
			end
		end
	end
end

function ElementSpawnEnemyGroup:on_script_activated()
	for i, id in ipairs(self._values.elements) do
		local element = self:get_mission_element(id)

		table.insert(self._unused_randoms, i)
		table.insert(self._group_data.spawn_points, element)
	end
end

function ElementSpawnEnemyGroup:add_event_callback(name, callback)
	for _, id in ipairs(self._values.elements) do
		local element = self:get_mission_element(id)

		element:add_event_callback(name, callback)
	end
end

function ElementSpawnEnemyGroup:_check_spawn_points()
	self._spawn_points = {}

	if not self._group_data.ignore_disabled then
		self._spawn_points = self._group_data.spawn_points

		return
	end

	self._unused_randoms = {}

	local i = 1

	for _, element in pairs(self._group_data.spawn_points) do
		if element:enabled() then
			table.insert(self._unused_randoms, i)
			table.insert(self._spawn_points, element)

			i = i + 1
		end
	end
end

function ElementSpawnEnemyGroup:on_executed(instigator)
	if not self._values.enabled then
		return
	end

	self:_check_spawn_points()

	if #self._spawn_points > 0 then
		if self._group_data.spawn_type == "group" then
			local spawn_group_data = managers.groupai:state():create_spawn_group(self._id, self, self._spawn_points)

			managers.groupai:state():force_spawn_group(spawn_group_data, self._values.preferred_spawn_groups)
		elseif self._group_data.spawn_type == "group_guaranteed" then
			local spawn_group_data = managers.groupai:state():create_spawn_group(self._id, self, self._spawn_points)

			managers.groupai:state():force_spawn_group(spawn_group_data, self._values.preferred_spawn_groups, true)

			local spawn_task = managers.groupai:state()._spawning_groups[1]

			if spawn_task then
				managers.groupai:state():_perform_group_spawning(spawn_task, true)
			end
		else
			for i = 1, self:get_random_table_value(self._group_data.amount) do
				local element = self._spawn_points[self:_get_spawn_point(i)]

				element:produce({
					team = self._values.team
				})
			end
		end
	end

	ElementSpawnEnemyGroup.super.on_executed(self, instigator)
end

function ElementSpawnEnemyGroup:_get_spawn_point(i)
	if self._group_data.spawn_type == "ordered" then
		return 1 + math.mod(i, #self._spawn_points)
	end

	if #self._unused_randoms == 0 then
		for i = 1, #self._spawn_points do
			table.insert(self._unused_randoms, i)
		end
	end

	local rand = math.random(#self._unused_randoms)

	return table.remove(self._unused_randoms, rand)
end

function ElementSpawnEnemyGroup:units()
	local all_units = {}

	for _, element in ipairs(self._group_data.spawn_points) do
		local element_units = element:units()

		for _, unit in ipairs(element_units) do
			table.insert(all_units, unit)
		end
	end

	return all_units
end

function ElementSpawnEnemyGroup:unspawn_all_units()
	for _, element in ipairs(self._group_data.spawn_points) do
		element:unspawn_all_units()
	end
end

function ElementSpawnEnemyGroup:kill_all_units()
	for _, element in ipairs(self._group_data.spawn_points) do
		element:kill_all_units()
	end
end

function ElementSpawnEnemyGroup:execute_on_all_units(func)
	for _, element in ipairs(self._group_data.spawn_points) do
		element:execute_on_all_units(func)
	end
end

function ElementSpawnEnemyGroup:spawn_points()
	return self._group_data.spawn_points
end

function ElementSpawnEnemyGroup:spawn_groups()
	return self._values.preferred_spawn_groups
end

core:import("CoreMissionScriptElement")

ElementEnemyPreferedAdd = ElementEnemyPreferedAdd or class(CoreMissionScriptElement.MissionScriptElement)

function ElementEnemyPreferedAdd:init(...)
	ElementEnemyPreferedAdd.super.init(self, ...)
end

function ElementEnemyPreferedAdd:on_script_activated()
	self._values.spawn_points = self._values.spawn_points or self._values.elements

	if not self._values.spawn_points and not self._values.spawn_groups then
		return
	end

	self._group_data = {}

	if self._values.spawn_points then
		self._group_data.spawn_points = {}

		for _, id in ipairs(self._values.spawn_points) do
			local element = self:get_mission_element(id)

			table.insert(self._group_data.spawn_points, element)
		end
	end

	if self._values.spawn_groups then
		self._group_data.spawn_groups = {}

		for _, id in ipairs(self._values.spawn_groups) do
			local element = self:get_mission_element(id)

			table.insert(self._group_data.spawn_groups, element)
		end
	end
end

function ElementEnemyPreferedAdd:add()
	if not self._group_data then
		return
	end

	if self._group_data.spawn_points then
		managers.groupai:state():add_preferred_spawn_points(self._id, self._group_data.spawn_points)
	end

	if self._group_data.spawn_groups then
		managers.groupai:state():add_preferred_spawn_groups(self._id, self._group_data.spawn_groups)
	end
end

function ElementEnemyPreferedAdd:remove()
	managers.groupai:state():remove_preferred_spawn_points(self._id)
end

function ElementEnemyPreferedAdd:on_executed(instigator)
	if not self._values.enabled then
		return
	end

	self:add()
	ElementEnemyPreferedAdd.super.on_executed(self, instigator)
end

ElementEnemyPreferedRemove = ElementEnemyPreferedRemove or class(CoreMissionScriptElement.MissionScriptElement)

function ElementEnemyPreferedRemove:init(...)
	ElementEnemyPreferedRemove.super.init(self, ...)
end

function ElementEnemyPreferedRemove:on_executed(instigator)
	if not self._values.enabled then
		return
	end

	for _, id in ipairs(self._values.elements) do
		local element = self:get_mission_element(id)

		if element then
			element:remove()
		end
	end

	ElementEnemyPreferedRemove.super.on_executed(self, instigator)
end

GroupAIStateBase={}
function GroupAIStateBase:_map_spawn_groups_to_respective_areas(id, spawn_groups)
	for _, spawn_grp_element in ipairs(spawn_groups) do
		local spawn_points = spawn_grp_element:spawn_points()
		local spawn_group_names = spawn_grp_element:spawn_groups()

		if spawn_points and next(spawn_points) and spawn_group_names and next(spawn_group_names) then
			local new_spawn_group_data, area = self:create_spawn_group(id, spawn_grp_element, spawn_points)
			local area_spawn_groups = area.spawn_groups

			if area_spawn_groups then
				table.insert(area_spawn_groups, new_spawn_group_data)
			else
				area_spawn_groups = {
					new_spawn_group_data
				}
				area.spawn_groups = area_spawn_groups
			end
		end
	end
end

local spawn_count=0
local last_unit
local unit_base={hide_and_remove_collisions_for_a_few_frames=nop,add_destroy_listener=nop,char_tweak=function()return{access="swat"}end}
function safe_spawn_unit(name)
 spawn_count=spawn_count+1
 local state,ud={},{}
 local brain={set_spawn_ai=function(_,a)state.ai=a end}
 last_unit={name=name,spawn=state,brain=function()return brain end,base=function()return unit_base end,
  unit_data=function()return ud end}
 return last_unit
end
local ai={_spawning_groups={},force_count=0,
 is_AI_enabled=function()return true end,enemy_weapons_hot=function()return true end,
 assign_enemy_to_group_ai=nop,set_char_team=nop,
 create_spawn_group=function(self,id,element,points)
   assert(#points>0)
   self.created=points
   for _,p in ipairs(points)do assert(not OriginalPackU2IsVentSpawn(p))end
   return {points=points}, self.area
 end,
 force_spawn_group=function(self,group,_,guarantee)self.force_count=self.force_count+1;self.forced=group;self.guarantee=guarantee end,
 add_preferred_spawn_points=function(self,id,points)self.preferred=points end}
ai._map_spawn_groups_to_respective_areas=GroupAIStateBase._map_spawn_groups_to_respective_areas
ai.area={}
managers={groupai={state=function()return ai end}}
Application={editor=function()return false end}
tweak_data={levels={get_default_team_ID=function()return "law1" end}}
dofile("hooks/no_cloakers/elementspawnenemydummy.lua")
dofile("hooks/no_cloakers/elementspawnenemygroup.lua")
dofile("hooks/no_cloakers/elementenemyprefered.lua")
local function spawn(id,action,enemy)
 local elem=setmetatable({},ElementSpawnEnemyDummy)
 elem:init(nil,{id=id,values={enabled=true,spawn_action=action,enemy=enemy or "units/payday2/characters/ene_swat_1/ene_swat_1",accessibility="any"}})
 elements[id]=elem
 return elem
end
local function group(id,ids,spawn_type,ignore_disabled)
 local elem=setmetatable({},ElementSpawnEnemyGroup)
 elem:init(nil,{id=id,values={enabled=true,elements=ids,amount=1,spawn_type=spawn_type,ignore_disabled=ignore_disabled}})
 -- Bypass only native reference expansion; the selected group list is supplied by the map.
 elem._values.preferred_spawn_groups={"tac_swat_rifle"}
 elem:on_script_activated()
 elements[id]=elem
 return elem
end
local blocked={
 "e_sp_down_train_roof_hatch","e_sp_clk_3m_dwn_vent","e_sp_clk_exit_vent_1_5m",
 "e_sp_clk_3_5m_dwn_vent","e_sp_clk_3_5m_dwn_vent_var2","e_sp_clk_up_manhole",
 "e_sp_clk_4_5m_dwn_vent","e_sp_crawl_out_down_1m_var1","e_sp_crawl_out_down_1m_var2","e_sp_crawl_out_down_1m_var3"
}
for i,name in ipairs(blocked)do
 local point=spawn(i,name)
 assert(type(point._values.spawn_action)=="number")
 assert(OriginalPackU2IsVentSpawn(point))
 eq(point:enabled(),false)
 eq(point:produce(),nil)
 eq(point:produce({name="cop"}),nil)
 point:on_executed(nil)
 eq(point.linked,1);eq(point.instigator,nil)
 assert(point._values.enabled) -- mission's saved enabled flag is not altered
end
eq(spawn_count,0)
assert(OriginalPackU2IsVentSpawn({_values={spawn_action="e_sp_clk_up_manhole"}}))
local normal=spawn(11,"e_sp_repel_into_window")
local idle=spawn(12,"none")
normal._editor_name="vent_maintenance" -- descriptive names must not cause false positives.
assert(normal:enabled() and idle:enabled())
normal:on_executed(nil);eq(normal.linked,1);eq(normal.instigator,last_unit);eq(last_unit.spawn.ai.objective.action.variant,"e_sp_repel_into_window")
local u=idle:produce({name="cop"});eq(u.name,"cop");eq(spawn_count,2)
local mixed=group(20,{1,11,2,12},"group",false)
local empty=group(21,{1,2},"group_guaranteed",false)
local direct=group(22,{1,11,2},"ordered",false)
local rand=group(23,{1,12,2},"random",false)
local disabled=group(24,{1,11,2},"random",true)
local ordinary=group(25,{11,12},"group",false)
eq(ordinary:spawn_points(),ordinary._group_data.spawn_points)
eq(#mixed:spawn_points(),2);eq(mixed:spawn_points()[1],normal);eq(mixed:spawn_points()[2],idle)
eq(#mixed._group_data.spawn_points,4);eq(#empty:spawn_points(),0)
ai:_map_spawn_groups_to_respective_areas(99,{empty,mixed})
eq(#ai.area.spawn_groups,1);eq(#ai.area.spawn_groups[1].points,2)
mixed:on_executed(nil);eq(ai.force_count,1);eq(#ai.forced.points,2)
empty:on_executed(nil);eq(ai.force_count,1);eq(empty.linked,1)
direct:on_executed(nil);eq(spawn_count,3);eq(#direct._unused_randoms,1)
rand:on_executed(nil);eq(spawn_count,4);eq(last_unit.spawn.ai.objective,nil)
normal._values.enabled=false
disabled:on_executed(nil);eq(spawn_count,4)
normal._values.enabled=true
disabled:on_executed(nil);eq(spawn_count,5)
local pref=setmetatable({},ElementEnemyPreferedAdd)
pref:init(nil,{id=26,values={enabled=true,spawn_points={1,11,2,12}}})
pref:on_script_activated();pref:on_executed()
eq(#ai.preferred,2);eq(ai.preferred[1],normal);eq(ai.preferred[2],idle)
print("PASS U2 vent/hatch spawn filtering: ten actual native redirects, direct/parametric execution, mixed/empty ambient groups, forced/ordered/random groups, preferred individual points and ordinary spawns")
