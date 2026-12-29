-- Match the original host-side Update 2 upgrade behavior without changing
-- the modern outfit string, sync_upgrade RPC, or peer lifecycle.
function HuskPlayerBase:setup_hud_offset()
	if self._suspicion_settings then
		self._suspicion_settings.hud_offset = 0
	end
end

function HuskPlayerBase:update_concealment()
	local session = managers.network and managers.network:session()
	local peer = session and session:peer_by_unit(self._unit)
	-- During a network load the sender's explicit equipment multiplier is
	-- authoritative. The peer outfit may not have arrived yet.
	local concealment = self._concealment_modifier
	if type(concealment) ~= "number" or concealment <= 0 then
		concealment = peer and managers.blackmarket:get_concealment_of_peer(peer)
	end
	if type(concealment) == "number" and concealment > 0 then
		self:set_suspicion_multiplier("equipment", 1 / concealment)
		self:set_detection_multiplier("equipment", concealment)
	end
	self:setup_hud_offset()
end

local u2_set_upgrade = HuskPlayerBase.set_upgrade_value
function HuskPlayerBase:set_upgrade_value(category, upgrade, level)
	-- Ignore the old modern index bonus in migrated outfits. Its definition
	-- is retained for compatibility but never contributes to Update 2 visibility.
	if category == "player" and upgrade == "passive_concealment_modifier" then
		self._upgrades[category] = self._upgrades[category] or {}
		self._upgrade_levels[category] = self._upgrade_levels[category] or {}
		self._upgrades[category][upgrade] = managers.player:upgrade_value_by_level(category, upgrade, level)
		self._upgrade_levels[category][upgrade] = level
		self:update_concealment()
		return
	end
	u2_set_upgrade(self, category, upgrade, level)
	if category == "player" then
		if upgrade == "passive_suspicion_multiplier" then
			self:set_suspicion_multiplier(upgrade, self:upgrade_value(category, upgrade))
		elseif upgrade == "camouflage_bonus" then
			self:set_detection_multiplier(upgrade, self:upgrade_value(category, upgrade))
		end
	end
end

-- The native load clears its temporary concealment value even when no legacy
-- passive-concealment upgrade was sent. Apply the supplied equipment value
-- explicitly so the host sees the correct detection modifiers on drop-in.
Hooks:PostHook(HuskPlayerBase, "load", "Update2.Visibility.RemoteLoad", function(self, data)
	if data and type(data.concealment_modifier) == "number" and data.concealment_modifier > 0 then
		self._concealment_modifier = data.concealment_modifier
		self:update_concealment()
		self._concealment_modifier = nil
	end
end)
