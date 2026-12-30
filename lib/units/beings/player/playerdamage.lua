-- Update 2 checked actual damage from the previous accepted hit, not the modern
-- raw incoming amount plus a tolerance. Keep the original strict comparison.
function PlayerDamage:_chk_dmg_too_soon(damage)
	local next_allowed_dmg_t = type(self._next_allowed_dmg_t) == "number" and self._next_allowed_dmg_t or Application:digest_value(self._next_allowed_dmg_t, false)
	return damage <= self._last_received_dmg and next_allowed_dmg_t > managers.player:player_timer():time()
end

function PlayerDamage:damage_bullet(attack_data)
	if not self:_chk_can_take_dmg() then
		return
	end
	local damage_info = {
		result = {
			type = "hurt",
			variant = "bullet"
		},
		attacker_unit = attack_data.attacker_unit,
		attack_dir = attack_data.attacker_unit and attack_data.attacker_unit:movement():m_pos() - self._unit:movement():m_pos() or Vector3(1, 0, 0),
		pos = mvector3.copy(self._unit:movement():m_head_pos())
	}

	-- Roll before damage reduction, suppression and the hit interval, as in U2.
	-- A dodge never advances the interval or records an incoming damage amount.
	if managers.player:u2_roll_dodge(self._unit:movement():running()) then
		if 0 < attack_data.damage then
			self:_send_damage_drama(attack_data, attack_data.damage)
		end
		self:_call_listeners(damage_info)
		self:_hit_direction(attack_data.attacker_unit:position(), attack_data.col_ray and attack_data.col_ray.ray or damage_info.attack_dir)
		return
	end
	local pm = managers.player
	local dmg_mul = pm:damage_reduction_skill_multiplier("bullet")

	attack_data.damage = attack_data.damage * dmg_mul
	attack_data.damage = managers.mutators:modify_value("PlayerDamage:TakeDamageBullet", attack_data.damage)
	attack_data.damage = managers.modifiers:modify_value("PlayerDamage:TakeDamageBullet", attack_data.damage, attack_data.attacker_unit:base()._tweak_table)

	if _G.IS_VR then
		local distance = mvector3.distance(self._unit:position(), attack_data.attacker_unit:position())

		if distance > tweak_data.vr.long_range_damage_reduction_distance[1] then
			local step = math.clamp(distance / tweak_data.vr.long_range_damage_reduction_distance[2], 0, 1)
			local mul = 1 - math.step(tweak_data.vr.long_range_damage_reduction[1], tweak_data.vr.long_range_damage_reduction[2], step)

			attack_data.damage = attack_data.damage * mul
		end
	end

	local damage_absorption = pm:damage_absorption()

	if damage_absorption > 0 then
		attack_data.damage = math.max(0, attack_data.damage - damage_absorption)
	end

	self:copr_update_attack_data(attack_data)

	if self._god_mode then
		if attack_data.damage > 0 then
			self:_send_damage_drama(attack_data, attack_data.damage)
		end

		self:_call_listeners(damage_info)

		return
	elseif self._invulnerable or self._mission_damage_blockers.invulnerable then
		self:_call_listeners(damage_info)

		return
	elseif self:incapacitated() then
		return
	elseif self:is_friendly_fire(attack_data.attacker_unit) then
		return
	elseif self:_chk_dmg_too_soon(attack_data.damage) then
		return
	elseif self._unit:movement():current_state().immortal then
		return
	elseif self._revive_miss and math.random() < self._revive_miss then
		self:play_whizby(attack_data.col_ray.position)

		return
	end

	if attack_data.attacker_unit:base()._tweak_table == "tank" then
		managers.achievment:set_script_data("dodge_this_fail", true)
	end

	if self:get_real_armor() > 0 then
		self._unit:sound():play("player_hit")
	else
		self._unit:sound():play("player_hit_permadamage")
	end

	local shake_armor_multiplier = pm:body_armor_value("damage_shake") * pm:upgrade_value("player", "damage_shake_multiplier", 1)
	local gui_shake_number = tweak_data.gui.armor_damage_shake_base / shake_armor_multiplier

	gui_shake_number = gui_shake_number + pm:upgrade_value("player", "damage_shake_addend", 0)
	shake_armor_multiplier = tweak_data.gui.armor_damage_shake_base / gui_shake_number

	local shake_multiplier = math.clamp(attack_data.damage, 0.2, 2) * shake_armor_multiplier

	self._unit:camera():play_shaker("player_bullet_damage", 1 * shake_multiplier)

	if not _G.IS_VR then
		managers.rumble:play("damage_bullet")
	end

	self:_hit_direction(attack_data.attacker_unit:position(), attack_data.col_ray and attack_data.col_ray.ray or damage_info.attack_dir)
	pm:check_damage_carry(attack_data)

	attack_data.damage = managers.player:modify_value("damage_taken", attack_data.damage, attack_data)

	if self._bleed_out then
		self:_bleed_out_damage(attack_data)

		return
	end

	if not attack_data.ignore_suppression and not self:is_suppressed() then
		return
	end

	self:mutator_update_attack_data(attack_data)
	self:_check_chico_heal(attack_data)

	local armor_reduction_multiplier = 0

	if self:get_real_armor() <= 0 then
		armor_reduction_multiplier = 1
	end

	local health_subtracted = self:_calc_armor_damage(attack_data)

	if attack_data.armor_piercing then
		attack_data.damage = attack_data.damage - health_subtracted
	else
		attack_data.damage = attack_data.damage * armor_reduction_multiplier
	end

	health_subtracted = health_subtracted + self:_calc_health_damage(attack_data)

	-- U2 records the actual armor + health loss after the hit is processed.
	-- A suppression-rejected hit does not start a new interval. Bleedout
	-- remains handled by the native _bleed_out_damage, which already does this.
	self._next_allowed_dmg_t = Application:digest_value(pm:player_timer():time() + self._dmg_interval, true)
	self._last_received_dmg = health_subtracted

	if not self._bleed_out and health_subtracted > 0 then
		self:_send_damage_drama(attack_data, health_subtracted)
	elseif self._bleed_out then
		self:chk_queue_taunt_line(attack_data)
	end

	pm:send_message(Message.OnPlayerDamage, nil, attack_data)
	self:_call_listeners(damage_info)
end


-- Adapt the original U2 col_ray-only presentation to the modern
-- _hit_direction(position, direction) signature. No damage logic changes.
local u2_native_hit_direction = PlayerDamage._hit_direction
function PlayerDamage:_hit_direction(position, ray)
    if _G.IS_VR then return u2_native_hit_direction(self, position, ray) end
    local camera = self._unit and self._unit:camera()
    if not camera then return end
    if not ray and position then
        ray = camera:position() - position
    end
    if not ray then return end
    ray = ray:normalized()
    local infront=math.dot(camera:forward(),ray)
    local feedback, indicator
    if infront < -0.9 then
        feedback="front"
    elseif infront > 0.9 then
        feedback,indicator="back","right"
    else
        local polar=camera:forward():to_polar_with_reference(-ray,Vector3(0,0,1))
        local direction=Vector3(polar.spin,polar.pitch,0):normalized()
        if math.abs(direction.x)>math.abs(direction.y) then
            feedback=direction.x<0 and "left" or "right"
        else
            feedback=direction.y<0 and "up" or "down"
        end
        indicator=feedback
    end
    local environment=managers.environment_controller
    environment["hit_feedback_" .. feedback](environment)
    if indicator then managers.hud:on_hit_direction(indicator) end
end
