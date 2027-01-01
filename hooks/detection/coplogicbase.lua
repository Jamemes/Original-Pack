-- PAYDAY 2 Update 2 NPC notice and suspicion (historical baseline 2090684dc27796d60f023a2ddd7d9ef0c1bb120b).
-- Keep modern detected-object layout, peer latency safeguards, teams, cuffed state, objectives and transitions.
local tmp_vec1 = Vector3()
local mvec3_set = mvector3.set
local mvec3_sub = mvector3.subtract
local mvec3_set_z = mvector3.set_z

local function u2_is_gangster_mask_off(data, settings)
    return data.team and data.team.id == tweak_data.levels:get_default_team_ID("gangster")
        and (settings.id == "pl_mask_off_foe_combatant" or settings.op_u2_apartment == true)
end

-- Rats day 2: U2's idle logic handled suspicious reactions even when the
-- gangster was not cool. Keep this exception local to casing attention on
-- alex_2; do not change masks, forced attention, or other maps' reactions.
function CopLogicBase.u2_is_rats2_casing_suspicion(data, target)
    local level_id = Global and Global.game_settings and Global.game_settings.level_id
    local att = data and data.attention_obj
    return level_id == "alex_2" and Network:is_server()
        and managers.groupai:state():whisper_mode()
        and att and not data.cool and not att.forced
        and att.settings and u2_is_gangster_mask_off(data, att.settings)
        and att.reaction == AIAttentionObject.REACT_SUSPICIOUS
        and (att.is_local_player or att.is_husk_player) and alive(att.unit)
        and (not target or att.unit == target)
end

local function u2_uncover_range(data, settings)
    return u2_is_gangster_mask_off(data, settings) and 90 or settings.uncover_range
end

local function u2_suspicion_duration(data, settings)
    return u2_is_gangster_mask_off(data, settings) and 5.5 or settings.suspicion_duration or 4
end

-- Rate-limited mission diagnosis for genuine positive masked notice only.
-- Useful to distinguish a real LOS/range acquisition from an erroneous HUD icon.
local function u2_log_masked_notice(data, profile, info, observer_pos)
    if type(log)~="function" or not info or not info.settings then return end
    local id=info.settings.id or ""
    if type(id)~="string" then return end
    local masked=id:find("^pl_mask_on_") or id:find("^pl_foe_.*_cbt_")
        or id=="pl_enemy_cbt" or id=="pl_enemy_sneak" or id=="pl_enemy_cbt_crh"
        or id=="pl_civ_cbt" or id=="pl_civ_sneak"
    if not masked then return end
    local state=managers.groupai:state()
    if not data.cool or not state:whisper_mode() then return end
    local diagnostics=state._u2_masked_notice_diagnostics
    if not diagnostics then diagnostics={count=0}; state._u2_masked_notice_diagnostics=diagnostics end
    local key=tostring(data.key) .. ":" .. tostring(info.u_key or info.unit:key())
    if diagnostics.count>=8 or diagnostics[key] then return end
    diagnostics[key]=true; diagnostics.count=diagnostics.count+1
    local base=data.unit:base()
    local distance=mvector3.distance(observer_pos,info.handler:get_detection_m_pos())
    local mul=info.settings.detection and info.settings.detection.range_mul or 1
    local delay=info.settings.detection and info.settings.detection.delay_mul or 1
    local range=math.min(profile.dis_max,info.settings.max_range or profile.dis_max)*mul
    log(string.format("[OriginalPack U2 notice] observer=%s/%s target=%s preset=%s distance=%.1f effective_range=%.1f profile_range=%s multiplier=%s delay=%s progress=%.3f cool=%s whisper=%s",
        tostring(data.key),tostring(base and base._tweak_table),tostring(info.u_key or info.unit:key()),id,distance,range,
        tostring(profile.dis_max),tostring(mul),tostring(delay),info.notice_progress,tostring(data.cool),tostring(state:whisper_mode())))
end

function CopLogicBase._upd_attention_obj_detection(data, min_reaction, max_reaction)
	local t = data.t
	local detected_obj = data.detected_attention_objects
	local my_data = data.internal_data
	local detection_profile = my_data.detection
	-- U2 idle logic did not accept a mission objective's modern detection
	-- override. Restore its stance-based profile for the original archetypes;
	-- modern/missionspecific characters and explicit forced attention remain native.
	local legacy = data.char_tweak and data.char_tweak._u2_combat_legacy
	local objective = data.objective
	if legacy and data.name == "idle" and objective and objective.detection
		and objective.detection == detection_profile and not objective.force_attention
		and data.char_tweak.detection then
		detection_profile = data.char_tweak.detection[data.cool and "ntl" or "idle"] or detection_profile
	end
	local my_key = data.key
	local my_pos = data.unit:movement():m_head_pos()
	local my_access = data.SO_access
	local ai_state = managers.groupai:state()
	if OriginalPackU2RatsUpdateAttention then
		OriginalPackU2RatsUpdateAttention(ai_state)
	end
	local all_attention_objects = ai_state:get_AI_attention_objects_by_filter(data.SO_access_str, data.team)
	local my_head_fwd
	local my_tracker = data.unit:movement():nav_tracker()
	local chk_vis_func = my_tracker.check_visibility
	local is_detection_persistent = managers.groupai:state():is_detection_persistent()
	local delay = 1
	local player_importance_wgt = data.unit:in_slot(managers.slot:get_mask("enemies")) and {}

	local function _angle_chk(attention_pos, dis, strictness)
		mvector3.direction(tmp_vec1, my_pos, attention_pos)

		my_head_fwd = my_head_fwd or data.unit:movement():m_head_rot():z()

		local angle = mvector3.angle(my_head_fwd, tmp_vec1)
		local angle_max = math.lerp(180, detection_profile.angle_max, math.clamp((dis - 150) / 700, 0, 1))

		if angle_max > angle * strictness then
			return true
		end
	end

	local function _angle_and_dis_chk(handler, settings, attention_pos)
		attention_pos = attention_pos or handler:get_detection_m_pos()

		local dis = mvector3.direction(tmp_vec1, my_pos, attention_pos)
		local dis_multiplier, angle_multiplier
		local max_dis = math.min(detection_profile.dis_max, settings.max_range or detection_profile.dis_max)

		if settings.detection and settings.detection.range_mul then
			max_dis = max_dis * settings.detection.range_mul
		end

		dis_multiplier = dis / max_dis

		local uncover_range = u2_uncover_range(data, settings)
		if uncover_range and detection_profile.use_uncover_range and dis < uncover_range then
			return -1, 0
		end

		if dis_multiplier < 1 then
			if settings.notice_requires_FOV then
				my_head_fwd = my_head_fwd or data.unit:movement():m_head_rot():z()

				local angle = mvector3.angle(my_head_fwd, tmp_vec1)

				local angle_max = math.lerp(180, detection_profile.angle_max, math.clamp((dis - 150) / 700, 0, 1))

				angle_multiplier = angle / angle_max

				if angle_multiplier < 1 then
					return angle, dis_multiplier
				end
			else
				return 0, dis_multiplier
			end
		end
	end

	local function _nearly_visible_chk(attention_info, detect_pos)
		local near_pos = tmp_vec1
		local MAX_DISTANCE = 2000

		if MAX_DISTANCE > attention_info.verified_dis and math.abs(detect_pos.z - my_pos.z) < 300 then
			mvec3_set(near_pos, detect_pos)

			local height_over_target = 100

			mvec3_set_z(near_pos, near_pos.z + height_over_target)

			local near_vis_ray = World:raycast("ray", my_pos, near_pos, "slot_mask", data.visibility_slotmask, "ray_type", "ai_vision", "report")

			if near_vis_ray then
				local side_vec = tmp_vec1

				mvec3_set(side_vec, detect_pos)
				mvec3_sub(side_vec, my_pos)
				mvector3.cross(side_vec, side_vec, math.UP)
				mvector3.set_length(side_vec, 150)
				mvector3.set(near_pos, detect_pos)
				mvector3.add(near_pos, side_vec)

				local near_vis_ray = World:raycast("ray", my_pos, near_pos, "slot_mask", data.visibility_slotmask, "ray_type", "ai_vision", "report")

				if near_vis_ray then
					mvector3.multiply(side_vec, -2)
					mvector3.add(near_pos, side_vec)

					near_vis_ray = World:raycast("ray", my_pos, near_pos, "slot_mask", data.visibility_slotmask, "ray_type", "ai_vision", "report")
				end
			end

			if not near_vis_ray then
				attention_info.nearly_visible = true
				attention_info.last_verified_pos = mvector3.copy(near_pos)
			end
		end
	end

	local function _chk_record_acquired_attention_importance_wgt(attention_info)
		if not player_importance_wgt or not attention_info.is_human_player then
			return
		end

		local weight = mvector3.direction(tmp_vec1, attention_info.m_head_pos, my_pos)
		local e_fwd = attention_info.unit:movement():detect_look_dir()
		local dot = mvector3.dot(e_fwd, tmp_vec1)

		weight = weight * weight * (1 - dot)

		table.insert(player_importance_wgt, attention_info.u_key)
		table.insert(player_importance_wgt, weight)
	end

	local function _chk_record_attention_obj_importance_wgt(u_key, attention_info)
		if not player_importance_wgt then
			return
		end

		local is_human_player, is_local_player, is_husk_player

		if attention_info.unit:base() then
			is_local_player = attention_info.unit:base().is_local_player
			is_husk_player = not is_local_player and attention_info.unit:base().is_husk_player
			is_human_player = is_local_player or is_husk_player
		end

		if not is_human_player then
			return
		end

		local weight = mvector3.direction(tmp_vec1, attention_info.handler:get_detection_m_pos(), my_pos)
		local e_fwd = attention_info.unit:movement():detect_look_dir()
		local dot = mvector3.dot(e_fwd, tmp_vec1)

		weight = weight * weight * (1 - dot)

		table.insert(player_importance_wgt, u_key)
		table.insert(player_importance_wgt, weight)
	end

	for u_key, attention_info in pairs(all_attention_objects) do
		if u_key ~= my_key and not detected_obj[u_key] and (not attention_info.nav_tracker or chk_vis_func(my_tracker, attention_info.nav_tracker)) then
			local settings = attention_info.handler:get_attention(my_access, min_reaction, max_reaction, data.team)

			if settings then
				local acquired
				local attention_pos = attention_info.handler:get_detection_m_pos()

				if _angle_and_dis_chk(attention_info.handler, settings, attention_pos) then
					local vis_ray = World:raycast("ray", my_pos, attention_pos, "slot_mask", data.visibility_slotmask, "ray_type", "ai_vision")

					if not vis_ray or vis_ray.unit:key() == u_key then
						acquired = true
						detected_obj[u_key] = CopLogicBase._create_detected_attention_object_data(data.t, data.unit, u_key, attention_info, settings)
					end
				end

				if not acquired then
					_chk_record_attention_obj_importance_wgt(u_key, attention_info)
				end
			end
		end
	end

	for u_key, attention_info in pairs(detected_obj) do
		if not data.important and t < attention_info.next_verify_t then
			delay = math.min(attention_info.next_verify_t - t, delay)
		else
			attention_info.next_verify_t = t + (attention_info.identified and attention_info.verified and attention_info.settings.verification_interval or attention_info.settings.notice_interval or attention_info.settings.verification_interval)
			delay = math.min(delay, attention_info.settings.verification_interval)

			if not attention_info.identified then
				local noticable
				local angle, dis_multiplier = _angle_and_dis_chk(attention_info.handler, attention_info.settings)

				if angle then
					local attention_pos = attention_info.handler:get_detection_m_pos()
					local vis_ray = World:raycast("ray", my_pos, attention_pos, "slot_mask", data.visibility_slotmask, "ray_type", "ai_vision")

					if not vis_ray or vis_ray.unit:key() == u_key then
						noticable = true
					end
				end

				local delta_prog
				local dt = t - attention_info.prev_notice_chk_t

				if noticable then
					if angle == -1 then
						if attention_info.is_husk_player then
							local peer = managers.network:session():peer_by_unit(attention_info.unit)
							local latency = peer and Network:qos(peer:rpc()).ping or nil

							if latency then
								delta_prog = dt / (latency / 1000) + 0.02
							else
								delta_prog = 0
							end
						else
							delta_prog = 1
						end
					else
						local min_delay = detection_profile.delay[1]
						local max_delay = detection_profile.delay[2]
						local angle_mul_mod = 0.25 * math.min(angle / detection_profile.angle_max, 1)
						local dis_mul_mod = 0.75 * dis_multiplier
						local notice_delay_mul = attention_info.settings.notice_delay_mul or 1

						if attention_info.settings.detection and attention_info.settings.detection.delay_mul then
							notice_delay_mul = notice_delay_mul * attention_info.settings.detection.delay_mul
						end

						local notice_delay_modified = math.lerp(min_delay, max_delay, dis_mul_mod + angle_mul_mod) * notice_delay_mul

						if attention_info.is_husk_player then
							local peer = managers.network:session():peer_by_unit(attention_info.unit)
							local latency = peer and Network:qos(peer:rpc()).ping or nil

							if latency then
								notice_delay_modified = notice_delay_modified + latency / 1000 + 0.02
							else
								delta_prog = 0
							end
						end

						delta_prog = delta_prog or notice_delay_modified > 0 and dt / notice_delay_modified or 1
					end
				else
					delta_prog = dt * -0.125
				end

				attention_info.notice_progress = attention_info.notice_progress + delta_prog
				if delta_prog > 0 then
					u2_log_masked_notice(data, detection_profile, attention_info, my_pos)
				end

				if attention_info.notice_progress > 1 then
					attention_info.notice_progress = nil
					attention_info.prev_notice_chk_t = nil
					attention_info.identified = true
					attention_info.release_t = t + attention_info.settings.release_delay
					attention_info.identified_t = t
					noticable = true

					data.logic.on_attention_obj_identified(data, u_key, attention_info)
				elseif attention_info.notice_progress < 0 then
					CopLogicBase._destroy_detected_attention_object_data(data, attention_info)

					noticable = false
				else
					noticable = attention_info.notice_progress
					attention_info.prev_notice_chk_t = t

					if attention_info.settings.reaction >= AIAttentionObject.REACT_SCARED then
						-- A freshly acquired 250.1 object can be verified in the
						-- same update with dt=0. Do not present a question mark
						-- until real positive notice progress from a calm observer.
						-- Keep the actual accumulator and notice callback intact.
						local visible_progress = data.cool and noticable > 0 and noticable or false
						managers.groupai:state():on_criminal_suspicion_progress(attention_info.unit, data.unit, visible_progress)
					end
				end

				if noticable ~= false and attention_info.settings.notice_clbk then
					attention_info.settings.notice_clbk(data.unit, noticable)
				end
			end

			if attention_info.identified then
				delay = math.min(delay, attention_info.settings.verification_interval)
				attention_info.nearly_visible = nil

				local verified, vis_ray
				local attention_pos = attention_info.handler:get_detection_m_pos()
				local dis = mvector3.distance(data.m_pos, attention_info.m_pos)

				if dis < detection_profile.dis_max * 1.2 and (not attention_info.settings.max_range or dis < attention_info.settings.max_range * 1.2) then
					local detect_pos

					if attention_info.is_husk_player and attention_info.unit:anim_data().crouch then
						detect_pos = tmp_vec1

						mvector3.set(detect_pos, attention_info.m_pos)
						mvector3.add(detect_pos, tweak_data.player.stances.default.crouched.head.translation)
					else
						detect_pos = attention_pos
					end

					local in_FOV = not attention_info.settings.notice_requires_FOV or data.enemy_slotmask and attention_info.unit:in_slot(data.enemy_slotmask) or _angle_chk(attention_pos, dis, 0.8)

					if in_FOV then
						vis_ray = World:raycast("ray", my_pos, detect_pos, "slot_mask", data.visibility_slotmask, "ray_type", "ai_vision")

						if not vis_ray or vis_ray.unit:key() == u_key then
							verified = true
						end
					end

					attention_info.verified = verified
				end

				attention_info.dis = dis
				attention_info.vis_ray = vis_ray and vis_ray.dis or nil

				local is_ignored = false

				if attention_info.unit:movement() and attention_info.unit:movement().is_cuffed then
					is_ignored = attention_info.unit:movement():is_cuffed()
				end

				if is_ignored then
					CopLogicBase._destroy_detected_attention_object_data(data, attention_info)
				elseif verified then
					attention_info.release_t = nil
					attention_info.verified_t = t

					mvector3.set(attention_info.verified_pos, attention_pos)

					attention_info.last_verified_pos = mvector3.copy(attention_pos)
					attention_info.verified_dis = dis
				elseif data.enemy_slotmask and attention_info.unit:in_slot(data.enemy_slotmask) then
					if attention_info.criminal_record and attention_info.settings.reaction >= AIAttentionObject.REACT_COMBAT then
						if not is_detection_persistent and mvector3.distance(attention_pos, attention_info.criminal_record.pos) > 700 then
							CopLogicBase._destroy_detected_attention_object_data(data, attention_info)
						else
							delay = math.min(0.2, delay)
							attention_info.verified_pos = mvector3.copy(attention_info.criminal_record.pos)
							attention_info.verified_dis = dis

							if vis_ray and data.logic._chk_nearly_visible_chk_needed(data, attention_info, u_key) then
								_nearly_visible_chk(attention_info, attention_pos)
							end
						end
					elseif attention_info.release_t and t > attention_info.release_t then
						CopLogicBase._destroy_detected_attention_object_data(data, attention_info)
					else
						attention_info.release_t = attention_info.release_t or t + attention_info.settings.release_delay
					end
				elseif attention_info.release_t and t > attention_info.release_t then
					CopLogicBase._destroy_detected_attention_object_data(data, attention_info)
				else
					attention_info.release_t = attention_info.release_t or t + attention_info.settings.release_delay
				end
			end
		end

		_chk_record_acquired_attention_importance_wgt(attention_info)
	end

	if player_importance_wgt then
		managers.groupai:state():set_importance_weight(data.key, player_importance_wgt)
	end

	return delay
end

function CopLogicBase._upd_suspicion(data, my_data, attention_obj)
	if not attention_obj.verified then
		if my_data.last_suspicion_t then
			my_data.last_suspicion_t = data.t
			attention_obj.last_suspicion_t = data.t
		end
		return
	end
	
	local function _exit_func()
		attention_obj.unit:movement():on_uncovered(data.unit)
		local reaction, state_name
		if attention_obj.dis < 2000 and attention_obj.verified and not data.char_tweak.no_arrest and not attention_obj.forced then
			reaction = AIAttentionObject.REACT_ARREST
			state_name = "arrest"
		else
			reaction = AIAttentionObject.REACT_COMBAT
			state_name = "attack"
		end
		attention_obj.reaction = reaction
		local allow_trans, obj_failed = CopLogicBase.is_obstructed(data, data.objective, nil, attention_obj)
		if allow_trans then
			if obj_failed then
				data.objective_failed_clbk(data.unit, data.objective)
				if my_data ~= data.internal_data then
					return true
				end
			end
			CopLogicBase._exit(data.unit, state_name)
			return true
		end
	end
	
	local dis = attention_obj.dis
	local susp_settings = attention_obj.unit:base():suspicion_settings()
	local uncover_range = u2_uncover_range(data, attention_obj.settings)
	local suspicion_duration = u2_suspicion_duration(data, attention_obj.settings)
	local max_range = attention_obj.settings.max_range or math.huge
	if uncover_range and dis < math.min(max_range, uncover_range * susp_settings.range_mul) then
		attention_obj.unit:movement():on_suspicion(data.unit, true)
		managers.groupai:state():on_criminal_suspicion_progress(attention_obj.unit, data.unit, true)
		managers.groupai:state():criminal_spotted(attention_obj.unit)
		return _exit_func()
	elseif attention_obj.settings.suspicion_range and dis < math.min(max_range, attention_obj.settings.suspicion_range * susp_settings.range_mul) then
		if my_data.last_suspicion_t and my_data.last_suspicion_u_key ~= attention_obj.u_key then
			my_data.last_suspicion_t = nil
		end
		if my_data.last_suspicion_t then
			local dt = data.t - my_data.last_suspicion_t
			local range_max = (attention_obj.settings.suspicion_range - (uncover_range or 0)) * susp_settings.range_mul
			local range_min = (uncover_range or 0) * susp_settings.range_mul
			local mul = 1 - (dis - range_min) / range_max
			local progress = dt * mul * susp_settings.buildup_mul / suspicion_duration
			attention_obj.uncover_progress = (attention_obj.uncover_progress or 0) + progress
			if 1 > attention_obj.uncover_progress then
				attention_obj.unit:movement():on_suspicion(data.unit, attention_obj.uncover_progress)
				managers.groupai:state():on_criminal_suspicion_progress(attention_obj.unit, data.unit, attention_obj.uncover_progress)
			else
				attention_obj.unit:movement():on_suspicion(data.unit, true)
				managers.groupai:state():on_criminal_suspicion_progress(attention_obj.unit, data.unit, true)
				managers.groupai:state():criminal_spotted(attention_obj.unit)
				return _exit_func()
			end
		else
			my_data.last_suspicion_u_key = attention_obj.u_key
			attention_obj.uncover_progress = 0
		end
		my_data.last_suspicion_t = data.t
		attention_obj.last_suspicion_t = data.t
	elseif attention_obj.uncover_progress then
		if my_data.last_suspicion_t then
			local dt = data.t - my_data.last_suspicion_t
			attention_obj.uncover_progress = attention_obj.uncover_progress - dt
			if 0 >= attention_obj.uncover_progress then
				attention_obj.uncover_progress = nil
				attention_obj.last_suspicion_t = nil
				my_data.last_suspicion_t = nil
				attention_obj.unit:movement():on_suspicion(data.unit, false)
			else
				attention_obj.unit:movement():on_suspicion(data.unit, attention_obj.uncover_progress)
			end
		else
			my_data.last_suspicion_t = data.t
		end
	end
end

-- U2 pauses current-target suspicion on occlusion. It did not run the later
-- unconditional per-target decay loop while the observer was cool.
local native_suspicion_decay = CopLogicBase.upd_suspicion_decay
function CopLogicBase.upd_suspicion_decay(data)
    if not data.cool then
        return native_suspicion_decay(data)
    end
end


-- U2 footstep alerts are blocked by walls. The 250.1 decompiled branch
-- references an unavailable 'data' local in this static method; it was
-- never exercised while the modern player stopped emitting footstep alerts.
-- Use the original World raycast only for the restored alert type.
local native_alert_obstructed = CopLogicBase._chk_alert_obstructed
function CopLogicBase._chk_alert_obstructed(my_listen_pos, alert_data)
	if alert_data[1] ~= "footstep" then
		return native_alert_obstructed(my_listen_pos, alert_data)
	end
	if not alert_data[2] or not alert_data[3] then
		return false
	end
	local ray = World:raycast("ray", my_listen_pos, alert_data[2], "slot_mask",
		managers.slot:get_mask("AI_visibility"), "ray_type", "ai_vision", "report")
	return ray and true or false
end
