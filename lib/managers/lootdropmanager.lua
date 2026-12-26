-- Keep only weapon modifications that fit the Update 2 launch arsenal.
local UPDATE_2_WEAPON_MODS = {
	["wpn_fps_upg_ns_ass_smg_large"] = true,
	["wpn_fps_upg_ns_ass_smg_medium"] = true,
	["wpn_fps_upg_ns_ass_smg_small"] = true,
	["wpn_fps_upg_ns_pis_large"] = true,
	["wpn_fps_upg_ns_pis_medium"] = true,
	["wpn_fps_upg_ns_pis_small"] = true,
	["wpn_fps_upg_ns_shot_thick"] = true,
	["wpn_fps_upg_ns_ass_smg_firepig"] = true,
	["wpn_fps_upg_ns_ass_smg_stubby"] = true,
	["wpn_fps_upg_ns_ass_smg_tank"] = true,
	["wpn_fps_upg_ns_shot_shark"] = true,
	["wpn_fps_addon_ris"] = true,
	["wpn_fps_upg_fl_ass_smg_sho_surefire"] = true,
	["wpn_fps_upg_fl_ass_smg_sho_peqbox"] = true,
	["wpn_fps_upg_fl_pis_laser"] = true,
	["wpn_fps_upg_fl_pis_tlr1"] = true,
	["wpn_fps_upg_vg_ass_smg_verticalgrip"] = true,
	["wpn_fps_upg_vg_ass_smg_stubby"] = true,
	["wpn_fps_upg_vg_ass_smg_afg"] = true,
	["wpn_fps_upg_vg_ass_smg_verticalgrip_vanilla"] = true,
	["wpn_fps_upg_o_specter"] = true,
	["wpn_fps_upg_o_aimpoint"] = true,
	["wpn_fps_upg_o_aimpoint_2"] = true,
	["wpn_fps_upg_o_docter"] = true,
	["wpn_fps_upg_o_eotech"] = true,
	["wpn_fps_upg_o_t1micro"] = true,
	["wpn_upg_o_marksmansight_rear"] = true,
	["wpn_upg_o_marksmansight_front"] = true,
	["wpn_upg_o_marksmansight_rear_vanilla"] = true,
	["wpn_upg_o_marksmansight_front_vanilla"] = true,
	["wpn_fps_m4_lower_reciever"] = true,
	["wpn_fps_m4_upper_reciever_edge"] = true,
	["wpn_fps_m4_upper_reciever_round"] = true,
	["wpn_fps_m4_uupg_b_long"] = true,
	["wpn_fps_m4_uupg_b_short"] = true,
	["wpn_fps_m4_uupg_b_medium"] = true,
	["wpn_fps_m4_uupg_b_sd"] = true,
	["wpn_fps_m4_uupg_fg_lr300"] = true,
	["wpn_fps_m4_uupg_fg_rail"] = true,
	["wpn_fps_m4_uupg_m_std"] = true,
	["wpn_fps_m4_uupg_s_fold"] = true,
	["wpn_fps_m4_uupg_o_flipup"] = true,
	["wpn_fps_m4_uupg_draghandle"] = true,
	["wpn_fps_m4_uupg_fg_rail_ext"] = true,
	["wpn_fps_upg_m4_g_standard"] = true,
	["wpn_fps_upg_m4_g_ergo"] = true,
	["wpn_fps_upg_m4_g_sniper"] = true,
	["wpn_fps_upg_m4_m_drum"] = true,
	["wpn_fps_upg_m4_m_pmag"] = true,
	["wpn_fps_upg_m4_m_straight"] = true,
	["wpn_fps_upg_m4_s_standard"] = true,
	["wpn_fps_upg_m4_s_pts"] = true,
	["wpn_fps_upg_m4_s_adapter"] = true,
	["wpn_fps_m4_upper_reciever_round_vanilla"] = true,
	["wpn_fps_m4_uupg_draghandle_vanilla"] = true,
	["wpn_fps_m4_uupg_m_std_vanilla"] = true,
	["wpn_fps_upg_m4_m_straight_vanilla"] = true,
	["wpn_fps_upg_m4_s_standard_vanilla"] = true,
	["wpn_fps_upg_m4_g_standard_vanilla"] = true,
	["wpn_fps_m4_uupg_b_medium_vanilla"] = true,
	["wpn_fps_m4_uupg_b_short_vanilla"] = true,
	["wpn_fps_pis_g18c_body_frame"] = true,
	["wpn_fps_pis_g18c_b_standard"] = true,
	["wpn_fps_pis_g18c_co_1"] = true,
	["wpn_fps_pis_g18c_co_comp_2"] = true,
	["wpn_fps_pis_g18c_m_mag_33rnd"] = true,
	["wpn_fps_pis_g18c_m_mag_17rnd"] = true,
	["wpn_fps_pis_g18c_s_stock"] = true,
	["wpn_fps_pis_g18c_g_ergo"] = true,
	["wpn_fps_amcar_uupg_body_upperreciever"] = true,
	["wpn_fps_amcar_uupg_fg_amcar"] = true,
	["wpn_fps_m16_fg_railed"] = true,
	["wpn_fps_m16_fg_standard"] = true,
	["wpn_fps_m16_fg_vietnam"] = true,
	["wpn_fps_m16_s_solid"] = true,
	["wpn_fps_ass_m16_o_handle_sight"] = true,
	["wpn_fps_ass_m16_os_frontsight"] = true,
	["wpn_fps_m16_s_solid_vanilla"] = true,
	["wpn_fps_smg_olympic_fg_railed"] = true,
	["wpn_fps_smg_olympic_fg_olympic"] = true,
	["wpn_fps_smg_olympic_s_short"] = true,
	["wpn_fps_smg_olympic_s_adjust"] = true,
	["wpn_upg_ak_fg_combo1"] = true,
	["wpn_upg_ak_fg_combo2"] = true,
	["wpn_upg_ak_fg_combo3"] = true,
	["wpn_upg_ak_fg_combo4"] = true,
	["wpn_upg_ak_fg_standard"] = true,
	["wpn_upg_ak_g_standard"] = true,
	["wpn_upg_ak_m_akm"] = true,
	["wpn_upg_ak_m_drum"] = true,
	["wpn_upg_ak_s_adapter"] = true,
	["wpn_upg_ak_s_folding"] = true,
	["wpn_upg_ak_s_psl"] = true,
	["wpn_upg_ak_s_skfoldable"] = true,
	["wpn_fps_ak_extra_ris"] = true,
	["wpn_upg_ak_s_folding_vanilla"] = true,
	["wpn_upg_ak_s_skfoldable_vanilla"] = true,
	["wpn_fps_ass_akm_body_upperreceiver"] = true,
	["wpn_fps_ass_ak_body_lowerreceiver"] = true,
	["wpn_fps_ass_akm_b_standard"] = true,
	["wpn_fps_ass_akm_body_upperreceiver_vanilla"] = true,
	["wpn_fps_ass_74_b_standard"] = true,
	["wpn_fps_ass_74_body_upperreceiver"] = true,
	["wpn_fps_ass_74_m_standard"] = true,
	["wpn_fps_smg_akmsu_b_standard"] = true,
	["wpn_fps_smg_akmsu_body_lowerreceiver"] = true,
	["wpn_fps_smg_akmsu_fg_rail"] = true,
	["wpn_fps_smg_akmsu_fg_standard"] = true,
	["wpn_fps_shot_saiga_b_standard"] = true,
	["wpn_fps_shot_saiga_m_5rnd"] = true,
	["wpn_upg_saiga_fg_standard"] = true,
	["wpn_upg_saiga_fg_lowerrail"] = true,
	["wpn_upg_saiga_m_20rnd"] = true,
	["wpn_fps_ass_ak5_b_std"] = true,
	["wpn_fps_ass_ak5_body_ak5"] = true,
	["wpn_fps_ass_ak5_body_rail"] = true,
	["wpn_fps_ass_ak5_fg_ak5a"] = true,
	["wpn_fps_ass_ak5_fg_ak5c"] = true,
	["wpn_fps_ass_ak5_fg_fnc"] = true,
	["wpn_fps_ass_ak5_s_ak5a"] = true,
	["wpn_fps_ass_ak5_s_ak5b"] = true,
	["wpn_fps_ass_ak5_s_ak5c"] = true,
	["wpn_fps_aug_b_long"] = true,
	["wpn_fps_aug_b_medium"] = true,
	["wpn_fps_aug_b_short"] = true,
	["wpn_fps_aug_m_pmag"] = true,
	["wpn_fps_aug_body_aug"] = true,
	["wpn_fps_aug_fg_a3"] = true,
	["wpn_fps_aug_ris_special"] = true,
	["wpn_fps_ass_g36_body_sl8"] = true,
	["wpn_fps_ass_g36_body_standard"] = true,
	["wpn_fps_ass_g36_g_standard"] = true,
	["wpn_fps_ass_g36_m_standard"] = true,
	["wpn_fps_ass_g36_b_long"] = true,
	["wpn_fps_ass_g36_b_short"] = true,
	["wpn_fps_ass_g36_fg_c"] = true,
	["wpn_fps_ass_g36_fg_k"] = true,
	["wpn_fps_ass_g36_fg_ksk"] = true,
	["wpn_fps_ass_g36_s_kv"] = true,
	["wpn_fps_ass_g36_s_sl8"] = true,
	["wpn_fps_ass_g36_s_standard"] = true,
	["wpn_fps_smg_p90_b_long"] = true,
	["wpn_fps_smg_p90_b_short"] = true,
	["wpn_fps_smg_p90_body_p90"] = true,
	["wpn_fps_smg_p90_m_std"] = true,
	["wpn_fps_ass_m14_b_standard"] = true,
	["wpn_fps_ass_m14_body_dmr"] = true,
	["wpn_fps_ass_m14_body_ebr"] = true,
	["wpn_fps_ass_m14_body_jae"] = true,
	["wpn_fps_ass_m14_body_lower"] = true,
	["wpn_fps_ass_m14_body_upper"] = true,
	["wpn_fps_ass_m14_m_standard"] = true,
	["wpn_fps_smg_mp9_body_mp9"] = true,
	["wpn_fps_smg_mp9_m_extended"] = true,
	["wpn_fps_smg_mp9_m_short"] = true,
	["wpn_fps_smg_mp9_s_fold"] = true,
	["wpn_fps_smg_mp9_s_skel"] = true,
	["wpn_fps_smg_mp9_b_dummy"] = true,
	["wpn_fps_pis_deagle_body_standard"] = true,
	["wpn_fps_pis_deagle_b_long"] = true,
	["wpn_fps_pis_deagle_b_standard"] = true,
	["wpn_fps_pis_deagle_co_long"] = true,
	["wpn_fps_pis_deagle_co_short"] = true,
	["wpn_fps_pis_deagle_fg_rail"] = true,
	["wpn_fps_pis_deagle_g_bling"] = true,
	["wpn_fps_pis_deagle_g_ergo"] = true,
	["wpn_fps_pis_deagle_g_standard"] = true,
	["wpn_fps_pis_deagle_m_extended"] = true,
	["wpn_fps_pis_deagle_m_standard"] = true,
	["wpn_fps_pis_deagle_o_standard_rear"] = true,
	["wpn_fps_pis_deagle_o_standard_front"] = true,
	["wpn_fps_pis_deagle_o_standard_front_long"] = true,
	["wpn_fps_smg_mp5_b_m5k"] = true,
	["wpn_fps_smg_mp5_b_mp5a4"] = true,
	["wpn_fps_smg_mp5_b_mp5a5"] = true,
	["wpn_fps_smg_mp5_b_mp5sd"] = true,
	["wpn_fps_smg_mp5_body_mp5"] = true,
	["wpn_fps_smg_mp5_body_rail"] = true,
	["wpn_fps_smg_mp5_fg_mp5a4"] = true,
	["wpn_fps_smg_mp5_fg_m5k"] = true,
	["wpn_fps_smg_mp5_fg_mp5a5"] = true,
	["wpn_fps_smg_mp5_fg_mp5sd"] = true,
	["wpn_fps_smg_mp5_m_drum"] = true,
	["wpn_fps_smg_mp5_m_std"] = true,
	["wpn_fps_smg_mp5_s_adjust"] = true,
	["wpn_fps_smg_mp5_s_ring"] = true,
	["wpn_fps_smg_mp5_s_solid"] = true,
	["wpn_fps_pis_1911_b_long"] = true,
	["wpn_fps_pis_1911_b_standard"] = true,
	["wpn_fps_pis_1911_b_vented"] = true,
	["wpn_fps_pis_1911_body_standard"] = true,
	["wpn_fps_pis_1911_co_1"] = true,
	["wpn_fps_pis_1911_co_2"] = true,
	["wpn_fps_pis_1911_g_bling"] = true,
	["wpn_fps_pis_1911_g_ergo"] = true,
	["wpn_fps_pis_1911_g_standard"] = true,
	["wpn_fps_pis_1911_m_extended"] = true,
	["wpn_fps_pis_1911_m_standard"] = true,
	["wpn_fps_pis_1911_o_long"] = true,
	["wpn_fps_pis_1911_o_standard"] = true,
	["wpn_fps_smg_mac10_b_dummy"] = true,
	["wpn_fps_smg_mac10_body_mac10"] = true,
	["wpn_fps_smg_mac10_body_ris"] = true,
	["wpn_fps_smg_mac10_body_ris_special"] = true,
	["wpn_fps_smg_mac10_m_extended"] = true,
	["wpn_fps_smg_mac10_m_short"] = true,
	["wpn_fps_smg_mac10_ris_dummy"] = true,
	["wpn_fps_smg_mac10_s_fold"] = true,
	["wpn_fps_smg_mac10_s_skel"] = true,
	["wpn_fps_shot_r870_b_long"] = true,
	["wpn_fps_shot_r870_body_rack"] = true,
	["wpn_fps_shot_r870_body_standard"] = true,
	["wpn_fps_shot_r870_fg_big"] = true,
	["wpn_fps_shot_r870_fg_railed"] = true,
	["wpn_fps_shot_r870_fg_small"] = true,
	["wpn_fps_shot_r870_fg_wood"] = true,
	["wpn_fps_shot_r870_m_extended"] = true,
	["wpn_fps_shot_r870_s_folding"] = true,
	["wpn_fps_shot_r870_s_m4"] = true,
	["wpn_fps_shot_r870_s_solid"] = true,
	["wpn_fps_shot_r870_s_nostock_big"] = true,
	["wpn_fps_shot_r870_s_nostock_single"] = true,
	["wpn_fps_shot_r870_s_nostock"] = true,
	["wpn_fps_shot_r870_s_solid_big"] = true,
	["wpn_fps_shot_r870_s_solid_single"] = true,
	["wpn_fps_shot_r870_gadget_rail"] = true,
	["wpn_fps_shot_r870_ris_special"] = true,
	["wpn_fps_shot_r870_s_nostock_vanilla"] = true,
	["wpn_fps_shot_r870_s_solid_vanilla"] = true,
	["wpn_fps_shot_r870_fg_railed_vanilla"] = true,
	["wpn_fps_shot_shorty_m_extended_short"] = true,
	["wpn_fps_shot_r870_b_short"] = true,
	["wpn_fps_shot_shorty_s_nostock_short"] = true,
	["wpn_fps_shot_shorty_s_solid_short"] = true,
	["wpn_fps_pis_g17_b_standard"] = true,
	["wpn_fps_pis_g17_body_standard"] = true,
	["wpn_fps_pis_g17_m_standard"] = true,
	["wpn_fps_pis_beretta_b_std"] = true,
	["wpn_fps_pis_beretta_body_beretta"] = true,
	["wpn_fps_pis_beretta_body_rail"] = true,
	["wpn_fps_pis_beretta_co_co1"] = true,
	["wpn_fps_pis_beretta_co_co2"] = true,
	["wpn_fps_pis_beretta_g_ergo"] = true,
	["wpn_fps_pis_beretta_g_std"] = true,
	["wpn_fps_pis_beretta_m_extended"] = true,
	["wpn_fps_pis_beretta_m_std"] = true,
	["wpn_fps_pis_beretta_o_std"] = true,
	["wpn_fps_pis_beretta_sl_brigadier"] = true,
	["wpn_fps_pis_beretta_sl_std"] = true,
	["wpn_fps_shot_huntsman_b_long"] = true,
	["wpn_fps_shot_huntsman_b_short"] = true,
	["wpn_fps_shot_huntsman_body_standard"] = true,
	["wpn_fps_shot_huntsman_s_long"] = true,
	["wpn_fps_shot_huntsman_s_short"] = true,
	["wpn_fps_pis_rage_b_comp1"] = true,
	["wpn_fps_pis_rage_b_comp2"] = true,
	["wpn_fps_pis_rage_b_long"] = true,
	["wpn_fps_pis_rage_b_short"] = true,
	["wpn_fps_pis_rage_b_standard"] = true,
	["wpn_fps_pis_rage_body_smooth"] = true,
	["wpn_fps_pis_rage_body_standard"] = true,
	["wpn_fps_pis_rage_g_ergo"] = true,
	["wpn_fps_pis_rage_g_standard"] = true,
	["wpn_fps_saw_b_normal"] = true,
	["wpn_fps_saw_body_standard"] = true,
	["wpn_fps_saw_m_blade"] = true,
}

local UPDATE_2_WEAPONS = {
	amcar = true,
	ak74 = true,
	new_m4 = true,
	aug = true,
	akm = true,
	g36 = true,
	new_m14 = true,
	ak5 = true,
	m16 = true,
	r870 = true,
	saiga = true,
	huntsman = true,
	glock_17 = true,
	colt_1911 = true,
	b92fs = true,
	new_raging_bull = true,
	glock_18c = true,
	deagle = true,
	mac10 = true,
	new_mp5 = true,
	mp9 = true,
	olympic = true,
	akmsu = true,
	p90 = true,
	serbu = true,
	saw = true
}

local _u2_original_droppable_items = LootDropManager.droppable_items
local _u2_mask_dlc_links_prepared = false

local function update_2_prepare_mask_dlc_links()
	if _u2_mask_dlc_links_prepared or not managers.dlc then
		return
	end

	_u2_mask_dlc_links_prepared = true

	local masks = tweak_data.blackmarket and tweak_data.blackmarket.masks or {}
	local global_values = tweak_data.lootdrop and tweak_data.lootdrop.global_values or {}

	for mask_id, mask_data in pairs(masks) do
		local global_value = mask_data.global_value
		local global_value_data = global_value and global_values[global_value]

		if not mask_data.dlc and global_value_data and global_value_data.dlc then
			local dlc = managers.dlc:global_value_to_dlc(global_value)

			if dlc then
				mask_data.dlc = dlc
			end
		end
	end
end

function LootDropManager:droppable_items(item_pc, infamous_success, skip_types)
	update_2_prepare_mask_dlc_links()

	local droppable_items, maxed_inventory_items = _u2_original_droppable_items(self, item_pc, infamous_success, skip_types)

	local function filter_weapon_mods(items)
		local mods = items and items.weapon_mods

		if not mods then
			return
		end

		for i = #mods, 1, -1 do
			local part_id = mods[i].entry
			local used_by = managers.weapon_factory:get_weapons_uses_part(part_id) or {}
			local used_by_update_2_weapon = false

			for _, factory_id in ipairs(used_by) do
				local weapon_id = managers.weapon_factory:get_weapon_id_by_factory_id(factory_id)

				if UPDATE_2_WEAPONS[weapon_id] then
					used_by_update_2_weapon = true

					break
				end
			end

			if not UPDATE_2_WEAPON_MODS[part_id] or not used_by_update_2_weapon then
				table.remove(mods, i)
			end
		end

		if #mods == 0 then
			items.weapon_mods = nil
		end
	end

	filter_weapon_mods(droppable_items)
	filter_weapon_mods(maxed_inventory_items)

	return droppable_items, maxed_inventory_items
end

-- Only card-drop code may add masks to the inventory.
-- Keep this permission scoped to the two card award implementations used by the game.
local function update_2_wrap_card_mask_award(method_name)
	local original = LootDropManager[method_name]

	if not original then
		return
	end

	LootDropManager[method_name] = function(self, debug, add_to_inventory, ...)
		if not add_to_inventory or not managers.blackmarket then
			return original(self, debug, add_to_inventory, ...)
		end

		local blackmarket = managers.blackmarket
		local previous_permission = blackmarket._update_2_card_mask_drop
		blackmarket._update_2_card_mask_drop = true

		local args = {...}
		local results
		local success, error_message = pcall(function()
			results = {original(self, debug, add_to_inventory, unpack(args))}
		end)

		blackmarket._update_2_card_mask_drop = previous_permission

		if not success then
			error(error_message)
		end

		return unpack(results or {})
	end
end

update_2_wrap_card_mask_award("_new_make_drop")
update_2_wrap_card_mask_award("_make_drop")
