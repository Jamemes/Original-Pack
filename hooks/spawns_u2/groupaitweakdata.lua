-- Original Update 2 assault/recon/reenforce definitions and values, derived from
-- source commit 2090684dc27796d60f023a2ddd7d9ef0c1bb120b.
-- Legacy groups/categories are namespaced: modern mission-scripted group IDs,
-- faction overrides, event bosses and nonstandard game modes remain intact.

local classic_paths = {
	CS_cop_C45_R870 = {"units/payday2/characters/ene_cop_1/ene_cop_1", "units/payday2/characters/ene_cop_2/ene_cop_2", "units/payday2/characters/ene_cop_4/ene_cop_4"},
	CS_swat_MP5 = {"units/payday2/characters/ene_swat_1/ene_swat_1"},
	CS_heavy_M4 = {"units/payday2/characters/ene_swat_heavy_1/ene_swat_heavy_1"},
	CS_cop_stealth_MP5 = {"units/payday2/characters/ene_cop_3/ene_cop_3"},
	CS_swat_R870 = {"units/payday2/characters/ene_swat_2/ene_swat_2"},
	CS_shield = {"units/payday2/characters/ene_shield_2/ene_shield_2"},
	CS_heavy_M4_w = {"units/payday2/characters/ene_swat_heavy_1/ene_swat_heavy_1"},
	CS_tazer = {"units/payday2/characters/ene_tazer_1/ene_tazer_1"},
	FBI_tank = {"units/payday2/characters/ene_bulldozer_1/ene_bulldozer_1"},
	FBI_suit_C45_M4 = {"units/payday2/characters/ene_fbi_1/ene_fbi_1", "units/payday2/characters/ene_fbi_2/ene_fbi_2"},
	FBI_suit_M4_MP5 = {"units/payday2/characters/ene_fbi_2/ene_fbi_2", "units/payday2/characters/ene_fbi_3/ene_fbi_3"},
	FBI_swat_M4 = {"units/payday2/characters/ene_fbi_swat_1/ene_fbi_swat_1"},
	FBI_heavy_G36 = {"units/payday2/characters/ene_fbi_heavy_1/ene_fbi_heavy_1"},
	FBI_suit_stealth_MP5 = {"units/payday2/characters/ene_fbi_3/ene_fbi_3"},
	FBI_swat_R870 = {"units/payday2/characters/ene_fbi_swat_2/ene_fbi_swat_2"},
	FBI_shield = {"units/payday2/characters/ene_shield_1/ene_shield_1"},
	FBI_heavy_G36_w = {"units/payday2/characters/ene_fbi_heavy_1/ene_fbi_heavy_1"}
}

local WALK_ONLY = {
	CS_cop_C45_R870 = true,
	CS_cop_stealth_MP5 = true,
	CS_heavy_M4_w = true,
	CS_shield = true,
	FBI_shield = true,
	FBI_heavy_G36_w = true,
	FBI_tank = true
}

local function install_legacy_categories(self, level)
	for id, paths in pairs(classic_paths) do
		local native = self.unit_categories[id]
		if native then
			local category = deep_clone(native)
			category.access = WALK_ONLY[id] and {walk = true} or {walk = true, acrobatic = true}
			-- These base U2 paths were compared against 250.1's factory references.
			-- Preserve modern non-American faction assets and dynamic mission overrides.
			local classic = {}
			for _, path in ipairs(paths) do
				local unit = Idstring(path)
				local exists = not DB or not DB.has or DB:has(Idstring("unit"), unit)
				if exists then table.insert(classic, unit) end
			end
			local override = level and level.ai_unit_group_overrides and level.ai_unit_group_overrides[id]
			if #classic > 0 and category.unit_types and category.unit_types.america and not (override and override.america) then
				category.unit_types.america = classic
			end
			self.unit_categories["u2_" .. id] = category
		end
	end
end

local function install_legacy_groups(self)
	local tactics_CS_cop = {
		"provide_coverfire",
		"provide_support",
		"ranged_fire"
	}
	local tactics_CS_cop_stealth = {
		"flank",
		"provide_coverfire",
		"provide_support"
	}
	local tactics_CS_swat_rifle = {
		"smoke_grenade",
		"charge",
		"provide_coverfire",
		"provide_support",
		"ranged_fire"
	}
	local tactics_CS_swat_shotgun = {
		"smoke_grenade",
		"charge",
		"provide_coverfire",
		"provide_support"
	}
	local tactics_CS_swat_heavy = {
		"smoke_grenade",
		"charge",
		"provide_coverfire",
		"provide_support",
		"shield_cover"
	}
	local tactics_CS_shield = {
		"charge",
		"provide_coverfire",
		"provide_support",
		"shield"
	}
	local tactics_CS_swat_rifle_flank = {
		"flank",
		"flash_grenade",
		"smoke_grenade",
		"charge",
		"provide_coverfire",
		"provide_support"
	}
	local tactics_CS_swat_shotgun_flank = {
		"flank",
		"flash_grenade",
		"smoke_grenade",
		"charge",
		"provide_coverfire",
		"provide_support"
	}
	local tactics_CS_swat_heavy_flank = {
		"flank",
		"flash_grenade",
		"smoke_grenade",
		"charge",
		"provide_coverfire",
		"provide_support",
		"shield_cover"
	}
	local tactics_CS_shield_flank = {
		"flank",
		"charge",
		"flash_grenade",
		"provide_coverfire",
		"provide_support",
		"shield"
	}
	local tactics_CS_tazer = {
		"flank",
		"charge",
		"flash_grenade",
		"provide_coverfire",
		"provide_support"
	}
	local tactics_FBI_suit = {
		"provide_coverfire",
		"provide_support",
		"ranged_fire"
	}
	local tactics_FBI_suit_stealth = {
		"provide_coverfire",
		"provide_support"
	}
	local tactics_FBI_swat_rifle = {
		"smoke_grenade",
		"charge",
		"provide_coverfire",
		"provide_support",
		"ranged_fire"
	}
	local tactics_FBI_swat_shotgun = {
		"smoke_grenade",
		"charge",
		"provide_coverfire",
		"provide_support"
	}
	local tactics_FBI_heavy = {
		"smoke_grenade",
		"charge",
		"provide_coverfire",
		"provide_support",
		"shield_cover"
	}
	local tactics_FBI_shield = {
		"smoke_grenade",
		"charge",
		"provide_coverfire",
		"provide_support",
		"shield"
	}
	local tactics_FBI_swat_rifle_flank = {
		"flank",
		"smoke_grenade",
		"flash_grenade",
		"charge",
		"provide_coverfire",
		"provide_support"
	}
	local tactics_FBI_swat_shotgun_flank = {
		"flank",
		"smoke_grenade",
		"flash_grenade",
		"charge",
		"provide_coverfire",
		"provide_support"
	}
	local tactics_FBI_heavy_flank = {
		"flank",
		"smoke_grenade",
		"flash_grenade",
		"charge",
		"provide_coverfire",
		"provide_support",
		"shield_cover"
	}
	local tactics_FBI_shield_flank = {
		"flank",
		"smoke_grenade",
		"flash_grenade",
		"charge",
		"provide_coverfire",
		"provide_support",
		"shield"
	}
	local tactics_FBI_spooc = {
		"flank",
		"smoke_grenade",
		"flash_grenade",
		"charge",
		"provide_coverfire"
	}
	local tactics_FBI_tank = {
		"charge",
		"provide_coverfire",
		"provide_support"
	}
	self.enemy_spawn_groups.u2_CS_defend_a = {
		amount = {3, 4},
		spawn = {
			{
				unit = "u2_CS_cop_C45_R870",
				freq = 1,
				tactics = tactics_CS_cop,
				rank = 1
			}
		}
	}
	self.enemy_spawn_groups.u2_CS_defend_b = {
		amount = {3, 4},
		spawn = {
			{
				unit = "u2_CS_swat_MP5",
				freq = 1,
				amount_min = 1,
				tactics = tactics_CS_cop,
				rank = 1
			}
		}
	}
	self.enemy_spawn_groups.u2_CS_defend_c = {
		amount = {3, 4},
		spawn = {
			{
				unit = "u2_CS_heavy_M4",
				freq = 1,
				amount_min = 1,
				tactics = tactics_CS_cop,
				rank = 1
			}
		}
	}
	self.enemy_spawn_groups.u2_CS_cops = {
		amount = {3, 4},
		spawn = {
			{
				unit = "u2_CS_cop_C45_R870",
				freq = 1,
				amount_min = 1,
				tactics = tactics_CS_cop,
				rank = 1
			}
		}
	}
	self.enemy_spawn_groups.u2_CS_stealth_a = {
		amount = {2, 3},
		spawn = {
			{
				unit = "u2_CS_cop_stealth_MP5",
				freq = 1,
				amount_min = 1,
				tactics = tactics_CS_cop_stealth,
				rank = 1
			}
		}
	}
	self.enemy_spawn_groups.u2_CS_swats = {
		amount = {3, 4},
		spawn = {
			{
				unit = "u2_CS_swat_MP5",
				freq = 1,
				tactics = tactics_CS_swat_rifle,
				rank = 2
			},
			{
				unit = "u2_CS_swat_R870",
				freq = 0.4,
				amount_max = 2,
				tactics = tactics_CS_swat_shotgun,
				rank = 1
			},
			{
				unit = "u2_CS_swat_MP5",
				freq = 0.2,
				tactics = tactics_CS_swat_rifle_flank,
				rank = 3
			}
		}
	}
	self.enemy_spawn_groups.u2_CS_heavys = {
		amount = {3, 4},
		spawn = {
			{
				unit = "u2_CS_heavy_M4",
				freq = 1,
				tactics = tactics_CS_swat_rifle,
				rank = 1
			},
			{
				unit = "u2_CS_heavy_M4",
				freq = 0.35,
				tactics = tactics_CS_swat_rifle_flank,
				rank = 2
			}
		}
	}
	self.enemy_spawn_groups.u2_CS_shields = {
		amount = {3, 4},
		spawn = {
			{
				unit = "u2_CS_shield",
				freq = 1,
				amount_min = 1,
				amount_max = 1,
				tactics = tactics_CS_shield,
				rank = 3
			},
			{
				unit = "u2_CS_shield",
				freq = 0.1,
				amount_max = 1,
				tactics = tactics_CS_shield,
				rank = 2
			},
			{
				unit = "u2_CS_heavy_M4_w",
				freq = 1,
				amount_min = 1,
				tactics = tactics_CS_swat_heavy,
				rank = 1
			}
		}
	}
	self.enemy_spawn_groups.u2_CS_tazers = {
		amount = {2, 2},
		spawn = {
			{
				unit = "u2_CS_tazer",
				freq = 1,
				amount_min = 2,
				amount_max = 2,
				tactics = tactics_CS_tazer,
				rank = 1
			}
		}
	}
	self.enemy_spawn_groups.u2_CS_tanks = {
		amount = {1, 1},
		spawn = {
			{
				unit = "u2_FBI_tank",
				freq = 1,
				tactics = tactics_FBI_tank,
				rank = 1
			}
		}
	}
	self.enemy_spawn_groups.u2_FBI_defend_a = {
		amount = {3, 4},
		spawn = {
			{
				unit = "u2_FBI_suit_C45_M4",
				freq = 1,
				amount_min = 1,
				tactics = tactics_FBI_suit,
				rank = 2
			},
			{
				unit = "u2_CS_cop_C45_R870",
				freq = 1,
				tactics = tactics_FBI_suit,
				rank = 1
			}
		}
	}
	self.enemy_spawn_groups.u2_FBI_defend_b = {
		amount = {3, 4},
		spawn = {
			{
				unit = "u2_FBI_suit_M4_MP5",
				freq = 1,
				amount_min = 1,
				tactics = tactics_FBI_suit,
				rank = 2
			},
			{
				unit = "u2_FBI_swat_M4",
				freq = 1,
				tactics = tactics_FBI_suit,
				rank = 1
			}
		}
	}
	self.enemy_spawn_groups.u2_FBI_defend_c = {
		amount = {3, 4},
		spawn = {
			{
				unit = "u2_FBI_swat_M4",
				freq = 1,
				tactics = tactics_FBI_suit,
				rank = 1
			}
		}
	}
	self.enemy_spawn_groups.u2_FBI_defend_d = {
		amount = {3, 4},
		spawn = {
			{
				unit = "u2_FBI_heavy_G36",
				freq = 1,
				tactics = tactics_FBI_suit,
				rank = 1
			}
		}
	}
	self.enemy_spawn_groups.u2_FBI_stealth_a = {
		amount = {2, 3},
		spawn = {
			{
				unit = "u2_FBI_suit_stealth_MP5",
				freq = 1,
				amount_min = 1,
				tactics = tactics_FBI_suit_stealth,
				rank = 1
			}
		}
	}
	self.enemy_spawn_groups.u2_FBI_stealth_b = {
		amount = {2, 4},
		spawn = {
			{
				unit = "u2_FBI_suit_stealth_MP5",
				freq = 1,
				amount_min = 1,
				tactics = tactics_FBI_suit_stealth,
				rank = 1
			}
		}
	}
	self.enemy_spawn_groups.u2_FBI_swats = {
		amount = {3, 4},
		spawn = {
			{
				unit = "u2_FBI_swat_M4",
				freq = 1,
				amount_min = 1,
				tactics = tactics_FBI_swat_rifle,
				rank = 2
			},
			{
				unit = "u2_FBI_swat_M4",
				freq = 0.75,
				tactics = tactics_FBI_swat_rifle_flank,
				rank = 3
			},
			{
				unit = "u2_FBI_swat_R870",
				freq = 0.5,
				amount_max = 2,
				tactics = tactics_FBI_swat_shotgun,
				rank = 1
			}
		}
	}
	self.enemy_spawn_groups.u2_FBI_heavys = {
		amount = {3, 4},
		spawn = {
			{
				unit = "u2_FBI_heavy_G36",
				freq = 1,
				tactics = tactics_FBI_swat_rifle,
				rank = 1
			},
			{
				unit = "u2_FBI_heavy_G36",
				freq = 0.5,
				tactics = tactics_FBI_swat_rifle_flank,
				rank = 2
			}
		}
	}
	self.enemy_spawn_groups.u2_FBI_shields = {
		amount = {3, 4},
		spawn = {
			{
				unit = "u2_FBI_shield",
				freq = 0.3,
				amount_min = 1,
				amount_max = 2,
				tactics = tactics_FBI_shield_flank,
				rank = 3
			},
			{
				unit = "u2_FBI_heavy_G36_w",
				freq = 1,
				amount_min = 1,
				tactics = tactics_FBI_heavy_flank,
				rank = 1
			}
		}
	}
	self.enemy_spawn_groups.u2_FBI_spoocs = {
		amount = {2, 2},
		spawn = {
			{
				unit = "u2_FBI_suit_stealth_MP5",
				freq = 1,
				amount_min = 1,
				tactics = tactics_FBI_suit_stealth,
				rank = 1
			}
		}
	}
	self.enemy_spawn_groups.u2_FBI_tanks = {
		amount = {1, 2},
		spawn = {
			{
				unit = "u2_FBI_tank",
				freq = 1,
				tactics = tactics_FBI_tank,
				rank = 1
			}
		}
	}
end

local function install_legacy_tasks(self)
	local is_console = IS_CONSOLE == true
	self.max_nr_simultaneous_boss_types = 0
	self.difficulty_curve_points = {0.5}
	self.optimal_trade_distance = {0, 0}
	self.bain_assault_praise_limits = {1, 3}
	self.besiege.regroup.duration = {
		15,
		15,
		15
	}
	self.besiege.assault.anticipation_duration = {
		{30, 1},
		{30, 1},
		{45, 0.5}
	}
	self.besiege.assault.build_duration = 35
	self.besiege.assault.sustain_duration_min = {
		0,
		80,
		120
	}
	self.besiege.assault.sustain_duration_max = {
		0,
		80,
		120
	}
	self.besiege.assault.sustain_duration_balance_mul = {
		1,
		1.1,
		1.2,
		1.3
	}
	self.besiege.assault.fade_duration = 5
	self.besiege.assault.delay = {
		80,
		70,
		30
	}
	self.besiege.assault.hostage_hesitation_delay = {
		30,
		30,
		30
	}
	if is_console then
		self.besiege.assault.force = {
			0,
			4,
			6
		}
		self.besiege.assault.force_pool = {
			0,
			60,
			100
		}
	else
		self.besiege.assault.force = {
			0,
			5,
			7
		}
		self.besiege.assault.force_pool = {
			0,
			20,
			50
		}
	end
	if is_console then
		self.besiege.assault.force_balance_mul = {
			1,
			1.1,
			1.2,
			1.3
		}
		self.besiege.assault.force_pool_balance_mul = {
			1,
			1.1,
			1.2,
			1.3
		}
	else
		self.besiege.assault.force_balance_mul = {
			1,
			1.5,
			2,
			2.25
		}
		self.besiege.assault.force_pool_balance_mul = {
			1,
			1.5,
			2,
			3
		}
	end
	self.besiege.assault.groups = {
		u2_CS_swats = {
			0,
			1,
			0.7
		},
		u2_CS_heavys = {
			0,
			0,
			0.5
		},
		u2_CS_shields = {
			0,
			0,
			0.1
		}
	}
	self.besiege.reenforce.interval = {
		10,
		20,
		30
	}
	self.besiege.reenforce.groups = {
		u2_CS_defend_a = {
			1,
			0.2,
			0
		},
		u2_CS_defend_b = {
			0,
			1,
			1
		}
	}
	self.besiege.recon.interval = {
		5,
		5,
		5
	}
	self.besiege.recon.force = {
		2,
		4,
		6
	}
	self.besiege.recon.interval_variation = 40
	self.besiege.recon.groups = {
		u2_CS_stealth_a = {
			1,
			1,
			0
		},
		u2_CS_swats = {
			0,
			1,
			1
		}
	}
end

local function _set_hard(self)
	self.besiege.assault.groups = {
		u2_CS_swats = {
			0,
			1,
			0
		},
		u2_CS_heavys = {
			0,
			0.2,
			1
		},
		u2_CS_shields = {
			0,
			0.02,
			1
		},
		u2_CS_tazers = {
			0,
			0.01,
			0.2
		},
		u2_CS_tanks = {
			0,
			0.01,
			0.1
		}
	}
	self.besiege.reenforce.interval = {
		10,
		20,
		30
	}
	self.besiege.reenforce.groups = {
		u2_CS_defend_a = {
			1,
			0,
			0
		},
		u2_CS_defend_b = {
			2,
			1,
			0
		},
		u2_CS_defend_c = {
			0,
			0,
			1
		}
	}
	self.besiege.assault.delay = {
		45,
		35,
		20
	}
	self.besiege.recon.interval = {
		5,
		5,
		5
	}
	self.besiege.recon.force = {
		2,
		4,
		6
	}
	self.besiege.recon.interval_variation = 40
	self.besiege.recon.groups = {
		u2_CS_stealth_a = {
			1,
			0,
			0
		},
		u2_CS_swats = {
			0,
			1,
			1
		},
		u2_CS_tazers = {
			0,
			0,
			0.2
		},
		u2_FBI_stealth_b = {
			0,
			0,
			0.1
		}
	}
	self.besiege.assault.force_balance_mul = {
		1.5,
		1.6,
		1.7,
		1.8
	}
	self.besiege.assault.force_pool_balance_mul = {
		1.2,
		1.4,
		1.6,
		1.8
	}
end

local function _set_overkill(self)
	self.besiege.assault.groups = {
		u2_FBI_swats = {
			0,
			1,
			0.25
		},
		u2_FBI_heavys = {
			0,
			0.2,
			1
		},
		u2_FBI_shields = {
			0,
			0.2,
			1
		},
		u2_FBI_tanks = {
			0,
			0.01,
			0.05
		},
		u2_CS_tazers = {
			0,
			0.1,
			0.2
		}
	}
	self.besiege.reenforce.interval = {
		10,
		20,
		30
	}
	self.besiege.reenforce.groups = {
		u2_CS_defend_a = {
			1,
			0,
			0
		},
		u2_CS_defend_b = {
			2,
			1,
			0
		},
		u2_CS_defend_c = {
			0,
			0,
			1
		},
		u2_FBI_defend_a = {
			0,
			1,
			0
		},
		u2_FBI_defend_b = {
			0,
			0,
			1
		}
	}
	self.besiege.assault.delay = {
		40,
		30,
		20
	}
	self.besiege.recon.interval = {
		5,
		5,
		5
	}
	self.besiege.recon.force = {
		2,
		4,
		6
	}
	self.besiege.recon.interval_variation = 40
	self.besiege.recon.groups = {
		u2_FBI_stealth_a = {
			1,
			1,
			0
		},
		u2_FBI_stealth_b = {
			0,
			0,
			1
		}
	}
	self.besiege.assault.force_balance_mul = {
		1.8,
		1.9,
		2,
		2.1
	}
	self.besiege.assault.force_pool_balance_mul = {
		1.6,
		1.8,
		2,
		2.2
	}
end

local function _set_overkill_145(self)
	self.besiege.assault.groups = {
		u2_FBI_swats = {
			0,
			1,
			0
		},
		u2_FBI_heavys = {
			0,
			1,
			1
		},
		u2_FBI_shields = {
			0,
			0.5,
			1
		},
		u2_FBI_tanks = {
			0,
			0.1,
			0.1
		},
		u2_CS_tazers = {
			0,
			0.1,
			0.2
		}
	}
	self.besiege.reenforce.interval = {
		10,
		20,
		30
	}
	self.besiege.reenforce.groups = {
		u2_CS_defend_a = {
			0.1,
			0,
			0
		},
		u2_FBI_defend_b = {
			1,
			1,
			0
		},
		u2_FBI_defend_c = {
			0,
			1,
			0
		},
		u2_FBI_defend_d = {
			0,
			0,
			1
		}
	}
	self.besiege.assault.delay = {
		30,
		20,
		15
	}
	self.besiege.recon.interval = {
		5,
		5,
		5
	}
	self.besiege.recon.force = {
		2,
		4,
		6
	}
	self.besiege.recon.interval_variation = 40
	self.besiege.recon.groups = {
		u2_FBI_stealth_a = {
			1,
			0.5,
			0
		},
		u2_FBI_stealth_b = {
			0,
			1,
			1
		}
	}
	self.besiege.assault.force_balance_mul = {
		1.8,
		1.9,
		2,
		2.1
	}
	self.besiege.assault.force_pool_balance_mul = {
		2,
		2.2,
		2.4,
		2.6
	}
end

local function difficulty_index(tweak)
	local difficulty = Global.game_settings and Global.game_settings.difficulty or "normal"
	return tweak:difficulty_to_index(difficulty) or 2
end

local function install(self, tweak)
	-- TweakData:set_difficulty calls init again on the same GroupAITweakData.
	-- Native init has rebuilt the task and category tables, so never retain a stale
	-- map from a previous difficulty/level (including transitions to Holdout).
	self._u2_wave_groups = nil
	self._u2_special_limits = nil

	local level_id = Global.game_settings and Global.game_settings.level_id
		or Global.level_data and Global.level_data.level_id
	local level = level_id and tweak.levels and tweak.levels[level_id]
	-- Holdout/Skirmish and Safehouse-specific waves did not exist in U2.
	if level and (level.group_ai_state == "skirmish" or level.group_ai_state == "safehouse") then
		return
	end

	local native_groups = {}
	local task_names = {"assault", "recon", "reenforce"}
	for _, state_id in ipairs({"besiege", "street"}) do
		local state = self[state_id]
		if state then
			native_groups[state_id] = {}
			for _, task_name in ipairs(task_names) do
				local data = state[task_name]
				if data then native_groups[state_id][task_name] = data.groups end
			end
		end
	end

	install_legacy_categories(self, level)
	install_legacy_groups(self)
	install_legacy_tasks(self)
	local index = difficulty_index(tweak)
	if index == 3 then
		_set_hard(self)
	elseif index == 4 then
		_set_overkill(self)
	elseif index >= 5 then
		_set_overkill_145(self)
	end

	-- Only the classic ambient pools and wave values are changed. Native
	-- forced-spawn tables are retained for authored mission group events.
	self._u2_wave_groups = {}
	self._u2_special_limits = {tank = 2, shield = 4, taser = 3}
	local fields = {
		assault = {"anticipation_duration", "build_duration", "sustain_duration_min", "sustain_duration_max", "sustain_duration_balance_mul", "fade_duration", "delay", "hostage_hesitation_delay", "force", "force_pool", "force_balance_mul", "force_pool_balance_mul", "groups"},
		recon = {"interval", "force", "interval_variation", "groups"},
		reenforce = {"interval", "groups"},
		regroup = {"duration"}
	}
	local street = self.street
	if street then
		for task_name, keys in pairs(fields) do
			if street[task_name] and self.besiege[task_name] then
				for _, key in ipairs(keys) do
					local value = self.besiege[task_name][key]
					street[task_name][key] = type(value) == "table" and deep_clone(value) or value
				end
			end
		end
	end

	for _, state_id in ipairs({"besiege", "street"}) do
		local state = self[state_id]
		if state then
			state._u2_legacy_waves = true
			for _, task_name in ipairs(task_names) do
				local data = state[task_name]
				if data and data.groups then
					self._u2_wave_groups[data.groups] = native_groups[state_id] and native_groups[state_id][task_name] or {}
				end
			end
		end
	end
end

Hooks:PostHook(GroupAITweakData, "init", "OriginalPack_U2_EnemySpawns", install)
