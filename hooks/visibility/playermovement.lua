-- Update 2 local attention semantics. Modern perk weight multipliers and
-- starting HUD risk offsets did not exist in this version.
function PlayerMovement:_apply_attention_setting_modifications(setting)
	setting.detection = self._unit:base():detection_settings()
end

function PlayerMovement:_feed_suspicion_to_hud()
	-- 0 is a freshly initialized accumulator, not a detection event.
	local ratio = self._suspicion_ratio
	if type(ratio) == "number" and ratio <= 0 then ratio = false end
	managers.hud:set_suspicion(ratio)
end
