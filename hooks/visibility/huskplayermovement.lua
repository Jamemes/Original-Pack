-- Update 2's remote camouflage skill additionally lengthens notice delay
-- and halves uncover range. Keep the modern descriptor reference to the
-- actual detection settings because modern AI reads it for remote players.
function HuskPlayerMovement:_apply_attention_setting_modifications(setting)
	local base = self._unit:base()
	setting.detection = base:detection_settings()
	local mul = base:upgrade_value("player", "camouflage_bonus")
	if mul then
		setting.notice_delay_mul = (setting.notice_delay_mul or 1) * mul
		if setting.uncover_range then
			setting.uncover_range = setting.uncover_range * 0.5
		end
	end
end

-- Resolve the current PlayerMovement callback lazily, so the scoped
-- suspicion fix applies to remote peers regardless of Lua hook load order.
function HuskPlayerMovement:on_suspicion(observer, status)
    return PlayerMovement.on_suspicion(self, observer, status)
end
