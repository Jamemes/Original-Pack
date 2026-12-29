-- Update 2 local attention semantics. Modern perk weight multipliers and
-- starting HUD risk offsets did not exist in this version.
function PlayerMovement:_apply_attention_setting_modifications(setting)
	setting.detection = self._unit:base():detection_settings()
end

function PlayerMovement:_feed_suspicion_to_hud()
	managers.hud:set_suspicion(self._suspicion_ratio)
end
