Hooks:PostHook(PlayerMaskOff, "init", "Update_2.PlayerMaskOff.init", function(self, ...)
	self._mask_off_attention_settings = {
		"pl_mask_off_friend_combatant",
		"pl_mask_off_friend_non_combatant",
		"pl_mask_off_foe_combatant",
		"pl_mask_off_foe_non_combatant"
	}
end)