-- Classic Update 2 aim and firing decisions; preserve modern movement/pathing.
local native = CopLogicAttack._upd_aim
local temp_vec1,temp_vec2=Vector3(),Vector3()
function CopLogicAttack._upd_aim(data, my_data)
 if not data.char_tweak or not data.char_tweak._u2_combat_legacy or not my_data.weapon_range or not my_data.weapon_range.close or not my_data.weapon_range.optimal or not my_data.weapon_range.far or my_data.spooc_attack or (data.attention_obj and (not data.attention_obj.reaction or not data.attention_obj.dis or not data.attention_obj.verified_dis or not data.attention_obj.m_pos or (data.attention_obj.verified_t and not data.attention_obj.verified_pos))) then return native(data,my_data) end
	local shoot, aim, expected_pos
	local focus_enemy = data.attention_obj
	if focus_enemy and focus_enemy.reaction >= AIAttentionObject.REACT_AIM then
		local last_sup_t = data.unit:character_damage():last_suppression_t()
		if focus_enemy.verified or focus_enemy.nearly_visible then
			if data.unit:anim_data().run and focus_enemy.dis > math.lerp(my_data.weapon_range.close, my_data.weapon_range.optimal, 0) then
				local walk_to_pos = data.unit:movement():get_walk_to_pos()
				if walk_to_pos then
					mvector3.direction(temp_vec1, data.m_pos, walk_to_pos)
					mvector3.direction(temp_vec2, data.m_pos, focus_enemy.m_pos)
					local dot = mvector3.dot(temp_vec1, temp_vec2)
					if dot < 0.6 and -0.6 < dot then
						shoot = false
						aim = false
					end
				end
			end
			if aim == nil then
				aim = true
				if focus_enemy.reaction >= AIAttentionObject.REACT_SHOOT then
					if focus_enemy.verified then
						if focus_enemy.aimed_at and (focus_enemy.verified_dis < my_data.weapon_range.close or focus_enemy.verified_dis < data.internal_data.weapon_range.optimal and not data.unit:anim_data().run) then
							shoot = true
						elseif last_sup_t and data.t - last_sup_t < 7 then
							shoot = true
						elseif focus_enemy.reaction == AIAttentionObject.REACT_SHOOT then
							shoot = true
						elseif my_data.attitude == "engage" then
							if focus_enemy.verified_dis < data.internal_data.weapon_range.far then
								shoot = true
							end
						elseif focus_enemy.verified_dis < data.internal_data.weapon_range.close then
							shoot = true
						elseif last_sup_t and data.t - last_sup_t < 20 and focus_enemy.verified_dis < data.internal_data.weapon_range.far then
							shoot = true
						end
					elseif last_sup_t and data.t - last_sup_t < 3 and data.unit:anim_data().still then
						shoot = true
					end
				end
			end
		elseif focus_enemy.verified_t then
			if data.t - focus_enemy.verified_t < (data.name == "travel" and 1.5 or 4) and focus_enemy.verified_dis < data.internal_data.weapon_range.optimal and math.abs(focus_enemy.verified_pos.z - data.m_pos.z) < 250 then
				aim = true
				if focus_enemy.reaction >= AIAttentionObject.REACT_SHOOT and my_data.shooting and 3 > data.t - focus_enemy.verified_t then
					shoot = true
				end
			else
				expected_pos = CopLogicAttack._get_expected_attention_position(data, my_data)
				if expected_pos then
					aim = true
				elseif 20 > data.t - focus_enemy.verified_t or focus_enemy.verified_dis < 1000 then
					aim = true
					if my_data.shooting and my_data.firing and last_sup_t and data.t - last_sup_t < 7 and focus_enemy.reaction >= AIAttentionObject.REACT_SHOOT and my_data.shooting and 3 > data.t - focus_enemy.verified_t then
						shoot = true
					end
				end
			end
		else
			expected_pos = CopLogicAttack._get_expected_attention_position(data, my_data)
			if expected_pos then
				aim = true
			end
		end
	end
	if data.logic.chk_should_turn and data.logic.chk_should_turn(data, my_data) and (expected_pos or focus_enemy and (focus_enemy.m_pos or focus_enemy.verified_pos)) then
		local enemy_pos = expected_pos or (focus_enemy.verified or focus_enemy.nearly_visible) and focus_enemy.m_pos or focus_enemy.verified_pos
		if enemy_pos then CopLogicAttack._chk_request_action_turn_to_enemy(data, my_data, data.m_pos, enemy_pos) end
	end
	if aim or shoot then
		if expected_pos then
			if my_data.attention_unit ~= expected_pos then
				CopLogicBase._set_attention_on_pos(data, mvector3.copy(expected_pos))
				my_data.attention_unit = mvector3.copy(expected_pos)
			end
		elseif focus_enemy and (focus_enemy.verified or focus_enemy.nearly_visible) then
			if my_data.attention_unit ~= focus_enemy.u_key then
				CopLogicBase._set_attention(data, focus_enemy)
				my_data.attention_unit = focus_enemy.u_key
			end
		else
			local look_pos = focus_enemy and (focus_enemy.last_verified_pos or focus_enemy.verified_pos)
            if not look_pos then return native(data,my_data) end
			if my_data.attention_unit ~= look_pos then
				CopLogicBase._set_attention_on_pos(data, mvector3.copy(look_pos))
				my_data.attention_unit = mvector3.copy(look_pos)
			end
		end
		if not my_data.shooting and not data.unit:anim_data().reload and not data.unit:movement():chk_action_forbidden("action") then
			local shoot_action = {type = "shoot", body_part = 3}
			if data.unit:brain():action_request(shoot_action) then
				my_data.shooting = true
			end
		end
	else
		if my_data.shooting then
			local new_action
			if data.unit:anim_data().reload then
				new_action = {type = "reload", body_part = 3}
			else
				new_action = {type = "idle", body_part = 3}
			end
			data.unit:brain():action_request(new_action)
		end
		if my_data.attention_unit then
			CopLogicBase._reset_attention(data)
			my_data.attention_unit = nil
		end
	end
	CopLogicAttack.aim_allow_fire(shoot, aim, data, my_data)
end

