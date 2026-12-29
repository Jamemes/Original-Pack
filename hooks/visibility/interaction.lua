-- Restore the Update 2 interaction detection multiplier while leaving
-- modern interaction lifecycle, UI, and synchronized animation intact.
Hooks:PostHook(PlayerStandard, "_start_action_interact", "Update2.Visibility.InteractStart", function(self)
	if self._interact_expire_t then
		self._unit:base():set_detection_multiplier("interact", 0.5)
	end
end)
Hooks:PostHook(PlayerStandard, "_interupt_action_interact", "Update2.Visibility.InteractCancel", function(self)
	self._unit:base():set_detection_multiplier("interact", nil)
end)
Hooks:PostHook(PlayerStandard, "_end_action_interact", "Update2.Visibility.InteractEnd", function(self)
	self._unit:base():set_detection_multiplier("interact", nil)
end)


-- U2 did not bind an action to select a weapon fire mode. Ignore the
-- modern input before vanilla can stop shooting or play any switch sound.
function PlayerStandard:_check_action_weapon_firemode(t, input)
    return false
end
