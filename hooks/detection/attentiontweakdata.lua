-- Historical attention data applied to the actual descriptor IDs used by 250.1.
-- Old names are still in the port, but modern player states send the modern
-- preset indices across the modern network. Keep those IDs, team relations
-- and filters, replacing only the historic detection behavior fields.
local legacy = {
	pl_team_cur_peaceful = {
		reaction = "REACT_IDLE",
		filter = "criminal",
		max_range = 1000,
		notice_delay_mul = 1,
		verification_interval = 4,
		release_delay = 3,
		duration = {2, 5},
		pause = {15, 25},
		notice_requires_FOV = false
	},
	pl_team_idle_std = {
		reaction = "REACT_IDLE",
		filter = "criminal",
		max_range = 1000,
		notice_delay_mul = 0,
		verification_interval = 4,
		release_delay = 3,
		duration = {1.7, 2.5},
		pause = {45, 90},
		notice_requires_FOV = false
	},
	pl_law_susp_peaceful = {
		reaction = "REACT_SUSPICIOUS",
		filter = "law_enforcer",
		max_range = 600,
		suspicion_range = 500,
		suspicion_duration = 4,
		turn_around_range = 250,
		uncover_range = 150,
		notice_delay_mul = 0.3,
		verification_interval = 0.02,
		release_delay = 2,
		notice_requires_FOV = true
	},
	pl_civ_idle_peaceful = {
		reaction = "REACT_IDLE",
		filter = "civilian",
		max_range = 600,
		notice_delay_mul = 0,
		notice_interval = 0.5,
		attract_chance = 0.5,
		verification_interval = 2,
		release_delay = 3,
		duration = {2, 15},
		pause = {10, 60},
		notice_requires_FOV = true
	},
	pl_enemy_cbt = {
		reaction = "REACT_COMBAT",
		filter = "all_enemy",
		verification_interval = 1,
		notice_interval = 0.1,
		uncover_range = 550,
		release_delay = 1,
		notice_clbk = "clbk_attention_notice_sneak",
		notice_requires_FOV = true
	},
	pl_enemy_cbt_crh = {
		reaction = "REACT_COMBAT",
		filter = "all_enemy",
		verification_interval = 0.1,
		uncover_range = 350,
		release_delay = 1,
		notice_delay_mul = 2,
		notice_requires_FOV = true
	},
	pl_enemy_sneak = {
		reaction = "REACT_COMBAT",
		filter = "all_enemy",
		verification_interval = 0.1,
		uncover_range = 350,
		release_delay = 1,
		notice_delay_mul = 2,
		max_range = 1500,
		notice_clbk = "clbk_attention_notice_sneak",
		notice_requires_FOV = true
	},
	pl_civ_sneak = {
		reaction = "REACT_COMBAT",
		filter = "civilian",
		verification_interval = 0.1,
		uncover_range = 200,
		release_delay = 1,
		notice_delay_mul = 3,
		max_range = 1500,
		notice_clbk = "clbk_attention_notice_sneak",
		notice_requires_FOV = true
	},
	pl_civ_cbt = {
		reaction = "REACT_COMBAT",
		filter = "civilian",
		verification_interval = 0.1,
		uncover_range = 550,
		release_delay = 1,
		notice_delay_mul = 1.5,
		notice_clbk = "clbk_attention_notice_sneak",
		notice_requires_FOV = true
	},
	civ_enemy_cbt = {
		reaction = "REACT_SCARED",
		filter = "all_enemy",
		max_range = 8000,
		uncover_range = 300,
		notice_delay_mul = 0.6,
		verification_interval = 0.1,
		release_delay = 6,
		duration = {3, 6},
		notice_clbk = "clbk_attention_notice_corpse",
		notice_requires_FOV = true
	},
	civ_enemy_corpse_sneak = {
		reaction = "REACT_SCARED",
		filter = "civilians_enemies",
		max_range = 2500,
		uncover_range = 300,
		notice_delay_mul = 0.05,
		verification_interval = 0.1,
		release_delay = 6,
		notice_requires_FOV = true
	},
	civ_civ_cbt = {
		reaction = "REACT_SCARED",
		filter = "civilian",
		uncover_range = 300,
		notice_delay_mul = 0.05,
		verification_interval = 0.1,
		release_delay = 6,
		duration = {3, 6},
		notice_requires_FOV = true
	},
	enemy_enemy_cbt = {
		reaction = "REACT_SCARED",
		filter = "all_enemy",
		max_range = 8000,
		uncover_range = 300,
		notice_delay_mul = 0.5,
		verification_interval = 0.5,
		release_delay = 1,
		notice_requires_FOV = true
	},
	enemy_civ_cbt = {
		reaction = "REACT_SCARED",
		filter = "civilian",
		max_range = 8000,
		uncover_range = 300,
		notice_delay_mul = 0.2,
		verification_interval = 0.5,
		release_delay = 6,
		duration = {1.5, 3},
		notice_requires_FOV = true
	},
	enemy_law_corpse_cbt = {
		reaction = "REACT_CURIOUS",
		filter = "law_enforcer",
		max_range = 800,
		notice_delay_mul = 0.1,
		verification_interval = 1.5,
		release_delay = 1,
		duration = {2, 3},
		pause = {30, 120},
		notice_requires_FOV = true
	},
}

local aliases = {
	pl_mask_off_friend_combatant = "pl_team_cur_peaceful",
	pl_mask_off_foe_combatant = "pl_law_susp_peaceful",
	pl_mask_off_foe_non_combatant = "pl_civ_idle_peaceful",
	pl_mask_off_friend_non_combatant = "pl_civ_idle_peaceful",
	pl_mask_on_friend_combatant_whisper_mode = "pl_team_idle_std",
	pl_friend_combatant_cbt = "pl_team_idle_std",
	pl_mask_on_foe_combatant_whisper_mode_stand = "pl_enemy_cbt",
	pl_foe_combatant_cbt_stand = "pl_enemy_cbt",
	pl_mask_on_foe_combatant_whisper_mode_crouch = "pl_enemy_sneak",
	pl_foe_combatant_cbt_crouch = "pl_enemy_cbt_crh",
	pl_mask_on_foe_non_combatant_whisper_mode_stand = "pl_civ_cbt",
	pl_foe_non_combatant_cbt_stand = "pl_civ_cbt",
	pl_mask_on_foe_non_combatant_whisper_mode_crouch = "pl_civ_sneak",
	pl_foe_non_combatant_cbt_crouch = "pl_civ_sneak",
	civ_enemy_cbt = "civ_enemy_cbt",
	civ_enemy_corpse_sneak = "civ_enemy_corpse_sneak",
	enemy_law_corpse_sneak = "civ_enemy_corpse_sneak",
	enemy_team_corpse_sneak = "civ_enemy_corpse_sneak",
	civ_civ_cbt = "civ_civ_cbt",
	enemy_enemy_cbt = "enemy_enemy_cbt",
	enemy_civ_cbt = "enemy_civ_cbt",
	enemy_combatant_corpse_cbt = "enemy_law_corpse_cbt",
}

local behavior_fields = {
    "reaction", "max_range", "suspicion_range", "suspicion_duration",
    "turn_around_range", "uncover_range", "notice_delay_mul", "notice_interval",
    "verification_interval", "release_delay", "notice_requires_FOV",
    "notice_clbk", "duration", "pause", "attract_chance", "weight_mul"
}

Hooks:PostHook(AttentionTweakData, "init", "OriginalPack_Update2LegacyAttentionDescriptors", function(self)
    for id, legacy_id in pairs(aliases) do
        local original = self.settings[id]
        local old = legacy[legacy_id]
        if original and old then
            -- Some engine descriptors alias a single table. Clone before
            -- adapting so a masked player's changes do not affect unmasked.
            local setting = deep_clone(original)
            for _, field in ipairs(behavior_fields) do
                local value = old[field]
                setting[field] = type(value) == "table" and deep_clone(value) or value
            end
            -- The old law and gangster casing descriptors are represented by
            -- one indexed modern foe-combatant descriptor. Limit the filter
            -- to enemies (law + gangs), retaining its native foe relation;
            -- CopLogicBase restores the distinct gangster uncover/duration.
            if id == "pl_mask_off_foe_combatant" then setting.filter = "all_enemy" end
            self.settings[id] = setting
        end
    end
end)
