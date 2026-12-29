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


-- Update 2 emitted a footstep alert from its old position-update block
-- (2090684dc27796d60f023a2ddd7d9ef0c1bb120b). The modern movement packet
-- runs more frequently, so maintain a separate legacy distance/time anchor.
-- Keep modern movement RPCs, speed, and client-to-host alert propagation intact.
local native_enter = PlayerStandard.enter
function PlayerStandard:enter(state_data, enter_data)
	native_enter(self, state_data, enter_data)
	self._u2_footstep_pos = mvector3.copy(self._last_sent_pos)
	self._u2_footstep_t = self._last_sent_pos_t
	self._u2_footstep_moving = nil
end

local native_update_network_position = PlayerStandard._update_network_position
function PlayerStandard:_update_network_position(t, dt, cur_pos, pos_new)
	-- Capture the old position before native code advances its own anchor.
	if not self._u2_footstep_pos then
		self._u2_footstep_pos = mvector3.copy(self._last_sent_pos or cur_pos)
		self._u2_footstep_t = self._last_sent_pos_t or t
	end
	native_update_network_position(self, t, dt, cur_pos, pos_new)

	if self._moving and not self._u2_footstep_moving then
		self._u2_footstep_t = t
	end
	self._u2_footstep_moving = self._moving
	local move_dis = mvector3.distance_sq(cur_pos, self._u2_footstep_pos)
	if move_dis <= 22500 and not (move_dis > 400 and (t - self._u2_footstep_t > 1.5 or not pos_new)) then
		return
	end
	mvector3.set(self._u2_footstep_pos, cur_pos)
	self._u2_footstep_t = t
	if self._move_dir and self._running and not self._state_data.ducking then
		local groupai = managers.groupai:state()
		if not groupai:enemy_weapons_hot() then
			local epicenter = mvector3.copy(cur_pos)
			mvector3.set_z(epicenter, epicenter.z + 150)
			groupai:propagate_alert({
				"footstep",
				epicenter,
				450 * mvector3.length(self._move_dir),
				groupai:get_unit_type_filter("civilians_enemies"),
				self._unit
			})
		end
	end
end
