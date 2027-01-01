-- Classic Update 2 priority slots; retain scripted/forced attention and modern reaction validation.
local native = CopLogicIdle._get_priority_attention
function CopLogicIdle._get_priority_attention(data, attention_objects, reaction_func)
 local range=data.internal_data and data.internal_data.weapon_range
 local state=managers.groupai:state()
 if not data.char_tweak or not data.char_tweak._u2_combat_legacy or not range or not range.close or not range.optimal or IS_VR or (state.force_attention_data and state:force_attention_data(data.unit)) then return native(data,attention_objects,reaction_func) end
	for _,obj in pairs(attention_objects) do
  if obj.identified and (not obj.settings or not obj.dis or not obj.m_pos or not alive(obj.unit)) then return native(data,attention_objects,reaction_func) end
 end
 reaction_func = reaction_func or CopLogicIdle._chk_reaction_to_attention_object
	local best_target, best_target_priority_slot, best_target_priority, best_target_reaction
	local near_threshold = data.internal_data.weapon_range.optimal
	local too_close_threshold = data.internal_data.weapon_range.close
	for u_key, attention_data in pairs(attention_objects) do
		local att_unit = attention_data.unit
		local crim_record = attention_data.criminal_record
		if not attention_data.identified then
		elseif attention_data.pause_expire_t then
			if data.t > attention_data.pause_expire_t then
				if not attention_data.settings.attract_chance or math.random() < attention_data.settings.attract_chance then
					attention_data.pause_expire_t = nil
				else

					attention_data.pause_expire_t = data.t + math.lerp(attention_data.settings.pause[1], attention_data.settings.pause[2], math.random())
				end
			end
		elseif attention_data.stare_expire_t and data.t > attention_data.stare_expire_t then
			if attention_data.settings.pause then
				attention_data.stare_expire_t = nil
				attention_data.pause_expire_t = data.t + math.lerp(attention_data.settings.pause[1], attention_data.settings.pause[2], math.random())
			end
		else
			local distance = attention_data.dis
			local reaction = reaction_func(data, attention_data, not CopLogicAttack._can_move(data))
			if data.cool and reaction and reaction >= AIAttentionObject.REACT_SCARED then
				data.unit:movement():set_cool(false, managers.groupai:state().analyse_giveaway(data.unit:base()._tweak_table, att_unit))
			end
			local reaction_too_mild
			if not reaction or best_target_reaction and best_target_reaction > reaction then
				reaction_too_mild = true
			elseif distance < 150 and reaction == AIAttentionObject.REACT_IDLE then
				reaction_too_mild = true
			end
			if not reaction_too_mild then
				local aimed_at = CopLogicIdle.chk_am_i_aimed_at(data, attention_data, attention_data.aimed_at and 0.95 or 0.985)
				attention_data.aimed_at = aimed_at
				local alert_dt = attention_data.alert_t and data.t - attention_data.alert_t or 10000
				local dmg_dt = attention_data.dmg_t and data.t - attention_data.dmg_t or 10000
				local status = crim_record and crim_record.status
				local nr_enemies = crim_record and crim_record.engaged_force
				local old_enemy = false
				if data.attention_obj and data.attention_obj.u_key == u_key and attention_data.acquire_t and data.t - attention_data.acquire_t < 4 then
					old_enemy = true
				end
				if attention_data.settings.weight_mul and attention_data.settings.weight_mul > 0 then
					local weight_mul = 1 / attention_data.settings.weight_mul
					alert_dt = alert_dt and alert_dt * weight_mul
					dmg_dt = dmg_dt and dmg_dt * weight_mul
					distance = distance * weight_mul
				end
				local assault_reaction = reaction == AIAttentionObject.REACT_SPECIAL_ATTACK
				local visible = attention_data.verified
				local near = near_threshold > distance
				local too_near = too_close_threshold > distance and math.abs(attention_data.m_pos.z - data.m_pos.z) < 250
				local free_status = status == nil
				local has_alerted = alert_dt < 3.5
				local has_damaged = dmg_dt < 5
				local reviving
				if attention_data.is_local_player then
					local iparams = att_unit:movement():current_state()._interact_params
					if iparams and managers.criminals:character_name_by_unit(iparams.object) ~= nil then
						reviving = true
					end
				else
					reviving = att_unit:anim_data() and att_unit:anim_data().revive
				end
				local target_priority = distance
				local target_priority_slot = 0
				if visible and not reviving then
					if distance < 500 then
						target_priority_slot = 2
					elseif distance < 1500 then
						target_priority_slot = 4
					else
						target_priority_slot = 6
					end
					if has_damaged then
						target_priority_slot = target_priority_slot - 2
					elseif has_alerted then
						target_priority_slot = target_priority_slot - 1
					elseif free_status and assault_reaction then
						target_priority_slot = 5
					end
					if old_enemy then
						target_priority_slot = target_priority_slot - 3
					end
					target_priority_slot = math.clamp(target_priority_slot, 1, 10)
				elseif free_status then
					target_priority_slot = 7
				end
				if reaction < AIAttentionObject.REACT_COMBAT then
					target_priority_slot = 10 + target_priority_slot + math.max(0, AIAttentionObject.REACT_COMBAT - reaction)
				end
				if target_priority_slot ~= 0 then
					local best = false
					if not best_target then
						best = true
					elseif best_target_priority_slot > target_priority_slot then
						best = true
					elseif target_priority_slot == best_target_priority_slot and best_target_priority > target_priority then
						best = true
					end
					if best then
						best_target = attention_data
						best_target_reaction = reaction
						best_target_priority_slot = target_priority_slot
						best_target_priority = target_priority
					end
				end
			end
		end
	end
	return best_target, best_target_priority_slot, best_target_reaction
end


-- Keep native attention/turning behavior and only restore the missing U2
-- suspicious-reaction branch for Rats day 2's non-cool gangsters.
local native_curious_reaction = CopLogicIdle._upd_curious_reaction
function CopLogicIdle._upd_curious_reaction(data)
    local attention_obj, my_data = data.attention_obj, data.internal_data
    local restore = CopLogicBase.u2_is_rats2_casing_suspicion
        and CopLogicBase.u2_is_rats2_casing_suspicion(data)
    local result = native_curious_reaction(data)
    if not result and restore and attention_obj == data.attention_obj
        and my_data == data.internal_data
        and CopLogicBase.u2_is_rats2_casing_suspicion(data) then
        return CopLogicBase._upd_suspicion(data, my_data, attention_obj)
    end
    return result
end
