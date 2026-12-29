-- Keep modern API signatures and use original U2 armor and skill behavior.
function PlayerManager:body_armor_movement_penalty(override_level)
	return self:body_armor_value("movement", override_level, 1)
end

function PlayerManager:mod_movement_penalty(movement_penalty)
	return movement_penalty
end

function PlayerManager:movement_speed_multiplier(speed_state, bonus_multiplier, upgrade_level, health_ratio)
	if speed_state == "walk" or speed_state == "run" then
		return self:body_armor_movement_penalty(upgrade_level) * self:upgrade_value("player", speed_state .. "_speed_multiplier", 1) * (bonus_multiplier or 1)
	elseif speed_state == "crouch" then
		return self:upgrade_value("player", "crouch_speed_multiplier", 1)
	end
	-- Old ADS/air movement isn't influenced by armor or skills.
	return 1
end

function PlayerManager:skill_dodge_chance(running, crouching, on_zipline, override_armor, detection_risk)
	local passive = math.clamp(self:upgrade_value("player", "passive_dodge_chance", 0), 0, 1)
	local run = running and math.clamp(self:upgrade_value("player", "run_dodge_chance", 0), 0, 1) or 0
	-- Native callers requesting a single probability receive the union of the
	-- original independent rolls, rather than additive modern dodge.
	return 1 - (1 - passive) * (1 - run)
end

function PlayerManager:u2_roll_dodge(running)
	-- Preserve the exact original roll order/short circuit.
	return self:upgrade_value("player", "passive_dodge_chance", 0) >= math.rand(1)
		or running and self:upgrade_value("player", "run_dodge_chance", 0) >= math.rand(1)
end

function PlayerManager:body_armor_skill_multiplier(override_armor)
	return self:upgrade_value("player", "passive_armor_multiplier", 1) * self:upgrade_value("player", "armor_multiplier", 1)
end

function PlayerManager:body_armor_skill_addend(override_armor)
	return 0
end

function PlayerManager:body_armor_regen_multiplier(moving, health_ratio)
	return self:upgrade_value("player", "armor_regen_timer_multiplier", 1)
		* self:team_upgrade_value("armor", "regen_time_multiplier", 1)
		* self:team_upgrade_value("armor", "passive_regen_time_multiplier", 1)
end

function PlayerManager:stamina_multiplier()
	return self:upgrade_value("player", "stamina_multiplier", 1)
		* self:team_upgrade_value("stamina", "multiplier", 1)
		* self:team_upgrade_value("stamina", "passive_multiplier", 1)
end

function PlayerManager:stamina_addend()
	return 0
end
