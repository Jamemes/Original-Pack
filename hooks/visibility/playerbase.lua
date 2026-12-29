-- Original Update 2 multiplier aggregation, retaining modern network update entry points.
-- In the old code suspicion affects buildup only; detection delay and range
-- both multiply directly. The equipment detection input is reciprocal to its
-- suspicion input. Existing interaction/area multipliers therefore compose too.
function PlayerBase:set_suspicion_multiplier(reason, multiplier)
	local setting = self._suspicion_settings
	if not setting or not setting.multipliers then
		return
	end
	setting.multipliers[reason] = multiplier
	local buildup = setting.init_buildup_mul
	for _, value in pairs(setting.multipliers) do
		buildup = buildup * value
	end
	setting.buildup_mul = buildup
	setting.range_mul = setting.init_range_mul
end

function PlayerBase:set_detection_multiplier(reason, multiplier)
	local setting = self._detection_settings
	if not setting or not setting.multipliers then
		return
	end
	setting.multipliers[reason] = multiplier
	local delay, range = setting.init_delay_mul, setting.init_range_mul
	for _, value in pairs(setting.multipliers) do
		delay = delay * value
		range = range * value
	end
	setting.delay_mul = delay
	setting.range_mul = range
end

function PlayerBase:setup_hud_offset()
	if self._suspicion_settings then
		self._suspicion_settings.hud_offset = 0
	end
end

function PlayerBase:update_concealment()
	-- At mission start the local peer's network outfit can still describe the
	-- default kit or the preceding mission. Read the equipped kit directly;
	-- this is the same historical formula without the stale network snapshot.
	local bm = managers.blackmarket
	local concealment = bm:_get_concealment_from_local_player()
	if type(concealment) ~= "number" or concealment <= 0 then return end
	self:set_suspicion_multiplier("equipment", 1 / concealment)
	self:set_detection_multiplier("equipment", concealment)

	-- Update 2 applies both ordinary and passive suspicion skills.
	for _, upgrade in ipairs({"suspicion_multiplier", "passive_suspicion_multiplier"}) do
		self:set_suspicion_multiplier(upgrade, managers.player:upgrade_value("player", upgrade, 1))
	end
	-- Original PlayerMovement:post_init also gives local camouflage its detection multiplier.
	self:set_detection_multiplier("camouflage_bonus", managers.player:upgrade_value("player", "camouflage_bonus", 1))
	self:setup_hud_offset()
end
