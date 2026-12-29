-- Update 2 bag penalty stacks with the skill and actual legacy movement;
-- no post-U2 armor carry bonus, mutator bonus or perk nullifier.
function PlayerCarry:_get_max_walk_speed(...)
	local multiplier = tweak_data.carry.types[self._tweak_data_name].move_speed_modifier
	multiplier = math.clamp(multiplier * managers.player:upgrade_value("carry", "movement_speed_multiplier", 1), 0, 1)
	return PlayerCarry.super._get_max_walk_speed(self, ...) * multiplier
end
