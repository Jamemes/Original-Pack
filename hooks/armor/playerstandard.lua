-- Old U2 movement priority and modifiers; retain the modern ladder state
-- and speed synchronization RPC (both are required in the current executable).
function PlayerStandard:_get_max_walk_speed(t, force_run)
	local speed = self._tweak_data.movement.speed
	local pm = managers.player
	local final
	if self._state_data.in_steelsight then
		final = speed.STEELSIGHT_MAX
	elseif self.on_ladder and self:on_ladder() then
		final = speed.CLIMBING_MAX or speed.STANDARD_MAX
	elseif self._state_data.ducking then
		final = speed.CROUCHING_MAX * pm:upgrade_value("player", "crouch_speed_multiplier", 1)
	elseif self._state_data.in_air then
		final = speed.INAIR_MAX
	else
		local morale = self._ext_movement:morale_boost()
		local running = self._running or force_run
		local state = running and "run" or "walk"
		final = (running and speed.RUNNING_MAX or speed.STANDARD_MAX)
			* pm:movement_speed_multiplier(state, morale and morale.move_speed_bonus)
	end

	-- Scripted modern slowdown/state transitions may require this multiplier;
	-- it is not the modern equipment/armor speed stack.
	if self._slowdown_mul then final = final * self._slowdown_mul end

	if final ~= self._cached_final_speed then
		self._cached_final_speed = final
		self._ext_network:send("action_change_speed", final)
	end
	return final
end
