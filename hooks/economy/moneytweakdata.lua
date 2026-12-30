-- Update 2 monetary curves from the exact historical snapshot.
local function create_value_table(min, max, table_size, round, curve)
	local t = {}
	for i = 1, table_size do
		local v = math.lerp(min, max, math.pow((i - 1) / (table_size - 1), curve and curve or 1))
		if 999 < v then
			v = v * 0.001
			v = round and math.ceil(v) or v
			v = v * 1000
		elseif 99 < v then
			v = v * 0.01
			v = round and math.ceil(v) or v
			v = v * 100
		elseif 9 < v then
			v = v * 0.1
			v = round and math.ceil(v) or v
			v = v * 10
		else
			v = round and math.ceil(v) or v
		end
		table.insert(t, v)
	end
	return t
end

local function legacy_values()
	local self = {_create_value_table = create_value_table}
	self.biggest_score = 5040000
	self.biggest_cashout = 250000
	self.offshore_rate = self.biggest_cashout / self.biggest_score
	self.alive_players_max = 1.3
	self.cashout_without_player_alive = self.biggest_cashout / self.alive_players_max
	self.cut_difficulty = 8
	self.max_mission_bags = 6
	self.cut_lootbag_bonus = self.cashout_without_player_alive * 0.3
	self.cut_lootbag_bonus = self.cut_lootbag_bonus / self.max_mission_bags / self.cut_difficulty
	self.max_days = 3
	self.cut_stage_complete = self.cashout_without_player_alive * 0.55
	self.cut_stage_complete = self.cut_stage_complete / self.cut_difficulty * 0.7
	self.cut_job_complete = self.cashout_without_player_alive * 0.15
	self.cut_job_complete = self.cut_job_complete / self.cut_difficulty
	self.bag_values = {}
	self.bag_values.default = 150
	self.bag_values.money = 450
	self.bag_values.gold = 600
	self.bag_values.diamonds = 125
	self.bag_values.coke = 500
	self.bag_values.meth = 600
	self.bag_values.weapons = 700
	self.bag_value_multiplier = self._create_value_table(self.cut_lootbag_bonus / 5 / self.offshore_rate / self.bag_values.default, self.cut_lootbag_bonus / self.offshore_rate / self.bag_values.default, 7, true, 0.85)
	self.stage_completion = self._create_value_table(self.cut_stage_complete / 7 / self.offshore_rate, self.cut_stage_complete / self.offshore_rate, 7, true, 1)
	self.job_completion = self._create_value_table(self.cut_job_complete / 7 / self.offshore_rate, self.cut_job_complete / self.offshore_rate, 7, true, 1)
	self.flat_stage_completion = math.round(2500 / self.offshore_rate)
	self.flat_job_completion = 0
	self.level_limit = {}
	self.level_limit.low_cap_level = -1
	self.level_limit.low_cap_multiplier = 0.75
	self.level_limit.pc_difference_multipliers = {
		1,
		0.9,
		0.8,
		0.7,
		0.6,
		0.5,
		0.4,
		0.3,
		0.2,
		0.1
	}
	self.stage_failed_multiplier = 0.1
	self.difficulty_multiplier = self._create_value_table(2.5, self.cut_difficulty, 3, false, 1)
	self.small_loot_difficulty_multiplier = self._create_value_table(0, 0, 3, false, 1)
	self.alive_humans_multiplier = self._create_value_table(1, self.alive_players_max, 4, false, 1)
	self.sell_weapon_multiplier = 0.25
	self.sell_mask_multiplier = 0.25
	self.killing_civilian_deduction = self._create_value_table(2000, 20000, 10, true, 2)
	self.global_value_multipliers = {}
	self.global_value_multipliers.normal = 1
	self.global_value_multipliers.superior = 1
	self.global_value_multipliers.exceptional = 1
	self.global_value_multipliers.infamous = 5
	self.global_value_multipliers.preorder = 1
	self.global_value_multipliers.overkill = 0.01
	self.global_value_bonus_multiplier = {}
	self.global_value_bonus_multiplier.normal = 0
	self.global_value_bonus_multiplier.superior = 0.1
	self.global_value_bonus_multiplier.exceptional = 0.2
	self.global_value_bonus_multiplier.infamous = 1
	self.global_value_bonus_multiplier.preorder = 0
	self.global_value_bonus_multiplier.overkill = 20
	local smallest_cashout = (self.stage_completion[1] + self.job_completion[1]) * self.offshore_rate
	local biggest_mask_cost = self.biggest_cashout * 100
	local biggest_mask_cost_deinfamous = math.round(biggest_mask_cost / self.global_value_multipliers.infamous)
	local biggest_mask_part_cost = math.round(smallest_cashout * 46)
	local smallest_mask_part_cost = math.round(smallest_cashout * 3.9)
	local biggest_weapon_cost = math.round(self.biggest_cashout * 2.5)
	local smallest_weapon_cost = math.round(smallest_cashout * 6)
	local biggest_weapon_mod_cost = math.round(self.biggest_cashout * 1.3)
	local smallest_weapon_mod_cost = math.round(smallest_cashout * 7)
	self.weapon_cost = self._create_value_table(smallest_weapon_cost, biggest_weapon_cost, 40, true, 1.1)
	self.modify_weapon_cost = self._create_value_table(smallest_weapon_mod_cost, biggest_weapon_mod_cost, 10, true, 1.2)
	self.remove_weapon_mod_cost_multiplier = self._create_value_table(1, 1, 10, true, 1)
	self.masks = {}
	self.masks.mask_value = self._create_value_table(smallest_mask_part_cost, smallest_mask_part_cost * 3, 10, true, 2)
	self.masks.material_value = self._create_value_table(smallest_mask_part_cost * 0.9, biggest_mask_part_cost, 10, true, 1.2)
	self.masks.pattern_value = self._create_value_table(smallest_mask_part_cost * 0.8, biggest_mask_part_cost, 10, true, 1.1)
	self.masks.color_value = self._create_value_table(smallest_mask_part_cost * 0.7, biggest_mask_part_cost, 10, true, 1)
	self.mission_asset_cost_by_pc = self._create_value_table(1, 1, 10, true, 1)
	self.mission_asset_cost_multiplier_by_pc = {
		0,
		0,
		0,
		0,
		0,
		0,
		1
	}
	self.mission_asset_cost_multiplier_by_risk = {
		0.5,
		1,
		2
	}
	self.mission_asset_cost_small = self._create_value_table(2500, 15000, 10, true, 1)
	self.mission_asset_cost_medium = self._create_value_table(10000, 45000, 10, true, 1)
	self.mission_asset_cost_large = self._create_value_table(55000, 400000, 10, true, 1)
	self.small_loot_value_multiplier = {
		100,
		100,
		100,
		100,
		100,
		100,
		100,
		100,
		100,
		100
	}
	self.small_loot = {}
	self.small_loot.money_bundle = 10
	self.small_loot.diamondheist_vault_bust = 12
	self.small_loot.diamondheist_vault_diamond = 15
	self.small_loot.diamondheist_big_diamond = 15
	self.small_loot.value_gold = 30
	self.small_loot.gen_atm = 220
	self.small_loot.special_deposit_box = 35
	self.small_loot.vault_loot_gold = 100
	self.small_loot.vault_loot_cash = 50
	self.small_loot.vault_loot_coins = 35
	self.small_loot.vault_loot_ring = 15
	self.small_loot.vault_loot_jewels = 25
	self.small_loot.vault_loot_macka = 0.01
	self.skilltree = {}
	self.skilltree.respec = {}
	self.skilltree.respec.base_cost = 200
	self.skilltree.respec.profile_cost_increaser_multiplier = {
		1,
		1,
		1,
		1,
		1,
		1,
		1,
		1,
		1,
		1
	}
	self.skilltree.respec.tier_cost = {}
	self.skilltree.respec.tier_cost[1] = 1500
	self.skilltree.respec.tier_cost[2] = 2000
	self.skilltree.respec.tier_cost[3] = 10000
	self.skilltree.respec.tier_cost[4] = 40000
	self.skilltree.respec.tier_cost[5] = 100000
	self.skilltree.respec.tier_cost[6] = 400000
	self.skilltree.respec.base_point_cost = 500
	self.skilltree.respec.point_tier_cost = self._create_value_table(4000, self.biggest_cashout * 0.45, 6, true, 1.1)
	self.skilltree.respec.respec_refund_multiplier = 0.5
	self.skilltree.respec.point_cost = 0
	self.skilltree.respec.point_multiplier_cost = 1
	local loot_drop_value = 1500
	self.loot_drop_cash = {}
	self.loot_drop_cash.cash10 = loot_drop_value * 2
	self.loot_drop_cash.cash20 = loot_drop_value * 4
	self.loot_drop_cash.cash30 = loot_drop_value * 6
	self.loot_drop_cash.cash40 = loot_drop_value * 8
	self.loot_drop_cash.cash50 = loot_drop_value * 9
	self.loot_drop_cash.cash60 = loot_drop_value * 10
	self.loot_drop_cash.cash70 = loot_drop_value * 11
	self.loot_drop_cash.cash80 = loot_drop_value * 12
	self.loot_drop_cash.cash90 = loot_drop_value * 13
	self.loot_drop_cash.cash100 = loot_drop_value * 14
	self.loot_drop_cash.cash_preorder = self.biggest_cashout / 10
	return self
end
-- Monetary fields are restored before CarryTweakData and LootDropTweakData init.
-- Preserve post-U2 keys, IDs, assets and any newer shop systems.
local function merge(dst, src)
 for k,v in pairs(src) do
  if type(v) == "table" and type(dst[k]) == "table" and v[1] == nil then merge(dst[k],v)
  else dst[k] = v end
 end
end
Hooks:PostHook(MoneyTweakData, "init", "U2EconomyMoneyTweakData", function(self)
 local old = legacy_values()
 -- Native 250.1 stores money difficulty addends at risk + 1.
 local difficulty = self.difficulty_multiplier
 local payout = self.difficulty_multiplier_payout
 local old_bags = old.bag_values
 -- Later heists have no historical prices. Use explicit U2-scale values
 -- for each 250.1 loot category, not a percentage of inflated modern prices.
 -- The original categories below are untouched. The unique loot premium
 -- is intentionally modest: repeatable bags remain at or below weapon value.
 local later_bags = {
  coke_pure=old_bags.weapons, meth_half=old_bags.meth/2,
  samurai_suit=600, artifact_statue=600, mus_artifact_bag=150,
  shells=350, turret=700, sandwich=150, cro_loot=600,
  hope_diamond=1400, evidence_bag=150, vehicle_falcogini=1000,
  warhead=700, unknown=450, safe=600, prototype=700,
  faberge_egg=600, treasure=600, counterfeit_money=350,
  box_unknown=450, black_tablet=600, masterpiece_painting=600,
  master_server=700, lost_artifact=700, present=150,
  mad_master_server_value_1=250, mad_master_server_value_2=500,
  mad_master_server_value_3=750, mad_master_server_value_4=1000,
  weapon_glock=350, weapon_scar=450, drk_bomb_part=700,
  drone_control_helmet=700, toothbrush=150,
  cloaker_gold=old_bags.gold, cloaker_money=old_bags.money, cloaker_cocaine=old_bags.coke,
  diamond_necklace=300, vr_headset=300, women_shoes=150,
  expensive_vine=450, ordinary_wine=150, robot_toy=150,
  rubies=250, red_diamond=900, old_wine=300, garden_gnome=3,
  ranc_weapon=old_bags.weapons, turret_part=350, corp_papers=150, corp_prototype=700
 }
 for id,value in pairs(later_bags) do
  if self.bag_values[id] ~= nil then old_bags[id] = value end
 end
 -- Painting/circuit had no explicit bag value in U2 (used default).
 old_bags.weapon = old_bags.weapons
 old_bags.painting = old_bags.default
 old_bags.circuit = old_bags.default
 -- Native small-loot stores final gross value instead of U2 raw value x100.
 for id,value in pairs(old.small_loot) do old.small_loot[id] = value * 100 end
 -- Remove the difficulty-scaled modern loose-loot jackpots on later maps;
 -- use comparable original pickup values (one bundle, a jewelry item,
 -- a deposit box, or a larger ATM-sized reward). Keep mission multipliers.
 local later_small = {
  money_bundle_value=10000, ring_band=1500, mus_small_artifact=1500,
  slot_machine_payout=22000, vault_loot_chest=5000,
  vault_loot_diamond_chest=5000, vault_loot_banknotes=5000,
  vault_loot_silver=3500, vault_loot_diamond_collection=2500,
  vault_loot_trophy=2500, money_wrap_single_bundle_vscaled=1000,
  spawn_bucket_of_money=10000, federali_medal=1500
 }
 for id,value in pairs(later_small) do
  if self.small_loot[id] ~= nil then old.small_loot[id] = value end
 end
 old.difficulty_multiplier = nil
 merge(self, old)
 self.difficulty_multiplier = difficulty
 self.difficulty_multiplier[1] = 0
 self.difficulty_multiplier[2] = 2.5
 self.difficulty_multiplier[3] = 5.25
 self.difficulty_multiplier[4] = 8
 self.difficulty_multiplier_payout = payout
 for i=1,4 do self.difficulty_multiplier_payout[i] = 1 + self.difficulty_multiplier[i] end
 self.alive_humans_multiplier[0] = 1
 -- Modern CarryTweakData references this array directly for loot display.
 for i=8,10 do self.bag_value_multiplier[i] = self.bag_value_multiplier[7] end
 -- U2 has no small-loot cap: retain native number type without truncating stage loot.
 self.max_small_loot_value = 1000000000000
end)
