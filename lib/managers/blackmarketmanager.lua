function BlackMarketManager:unlock_all_akimbo_weapons()
	return managers.player:has_category_upgrade("player", "unlock_all_akimbo_weapons"), "bm_menu_skill_locked_jowi"
end

function BlackMarketManager:start_customize_mask(slot)
	print("start_customize_mask", slot)
	local mask = managers.blackmarket:get_crafted_category("masks")[slot]
	self._customize_mask = {}
	self._customize_mask.slot = slot
	self._customize_mask.mask_id = mask.mask_id
	self._customize_mask.global_value = mask.global_value
	self._customize_mask.textures = {
		id = "no_color_full_material",
		global_value = "normal"
	}
	self:view_mask(slot)
end

function BlackMarketManager:can_modify_mask(slot)
	local mask = managers.blackmarket:get_crafted_category("masks")[slot]
	if not mask or mask.modded then
		return false
	end
	local materials = managers.blackmarket:get_inventory_category("materials")
	local textures = managers.blackmarket:get_inventory_category("textures")
	local colors = managers.blackmarket:get_inventory_category("colors")
	return true
end

function BlackMarketManager:customize_mask_category_default(category)
	if category == "colors" then
	elseif category == "textures" then
		return {
			id = "no_color_full_material",
			global_value = "normal"
		}
	elseif category == "materials" then
		return {id = "plastic", global_value = "normal"}
	end
end

function BlackMarketManager:info_customize_mask()
	local got_material = self._customize_mask.materials
	local got_pattern = self._customize_mask.textures
	local got_color = self._customize_mask.colors
	local status = {}
	table.insert(status, {
		name = "materials",
		text = got_material and tweak_data.blackmarket.materials[self._customize_mask.materials.id].name_id or "bm_menu_materials",
		color = got_material and tweak_data.screen_colors.text or tweak_data.screen_colors.important_1,
		id = got_material and self._customize_mask.materials.id,
		is_good = got_material and true or false
	})
	table.insert(status, {
		name = "textures",
		text = got_pattern and tweak_data.blackmarket.textures[self._customize_mask.textures.id].name_id or "bm_menu_textures",
		color = got_pattern and tweak_data.screen_colors.text or tweak_data.screen_colors.important_1,
		id = got_pattern and self._customize_mask.textures.id,
		is_good = got_pattern and true or false
	})
	table.insert(status, {
		name = "colors",
		text = got_color and tweak_data.blackmarket.colors[self._customize_mask.colors.id].name_id or "bm_menu_colors",
		color = got_color and tweak_data.screen_colors.text or tweak_data.screen_colors.important_1,
		id = got_color and self._customize_mask.colors.id,
		is_good = got_color and true or false
	})
	if got_material then
		status[1].price = managers.money:get_mask_part_price_modified("materials", self._customize_mask.materials.id, self._customize_mask.materials.global_value)
	end
	if got_pattern then
		status[2].price = managers.money:get_mask_part_price_modified("textures", self._customize_mask.textures.id, self._customize_mask.textures.global_value)
	end
	if got_color then
		status[3].price = managers.money:get_mask_part_price_modified("colors", self._customize_mask.colors.id, self._customize_mask.colors.global_value)
	end
	if status[2].is_good and Idstring(self._customize_mask.textures.id) == Idstring("no_color_full_material") then
		status[2].override = "colors"
		status[3].overwritten = true
	end
	if status[2].is_good and Idstring(self._customize_mask.textures.id) == Idstring("solidfirst") then
		status[2].override = "materials"
		status[1].overwritten = true
	end
	if status[2].is_good and Idstring(self._customize_mask.textures.id) == Idstring("solidsecond") then
		status[2].override = "materials"
		status[1].overwritten = true
	end
	return status
end

function BlackMarketManager:can_view_customized_mask_with_mod(category, id, global_value)
	if not self._customize_mask then
		return false
	end
	local modded = deep_clone(self._customize_mask)
	modded[category] = {id = id, global_value = global_value}
	if not modded.textures then
		return false
	end
	if not modded.materials and Idstring(modded.textures.id) ~= Idstring("solidfirst") and Idstring(modded.textures.id) ~= Idstring("solidsecond") then
		return false
	end
	if not modded.colors and Idstring(modded.textures.id) ~= Idstring("no_color_full_material") then
		return false
	end
	return true
end

function BlackMarketManager:view_customized_mask_with_mod(category, id)
	if not self._customize_mask then
		return
	end
	local blueprint = {}
	local modded = deep_clone(self._customize_mask)
	modded[category] = {id = id, global_value = "normal"}
	local slot = modded.slot
	blueprint.color = modded.colors
	blueprint.pattern = modded.textures
	blueprint.material = modded.materials
	if not blueprint.color then
		blueprint.pattern = self:customize_mask_category_default("textures")
		blueprint.color = {id = "nothing", global_value = "normal"}
	end
	self:view_mask_with_blueprint(slot, blueprint)
end

function BlackMarketManager:get_customized_mask_blueprint()
	local blueprint = {}
	blueprint.color = self._customize_mask.colors
	blueprint.pattern = self._customize_mask.textures
	blueprint.material = self._customize_mask.materials
	if not blueprint.color then
		blueprint.color = {id = "nothing", global_value = "normal"}
	end
	if Idstring(blueprint.pattern.id) == Idstring("no_color_full_material") then
		blueprint.color = {id = "nothing", global_value = "normal"}
	end
	if Idstring(blueprint.pattern.id) == Idstring("solidfirst") then
		blueprint.material = {id = "plastic", global_value = "normal"}
	end
	if Idstring(blueprint.pattern.id) == Idstring("solidsecond") then
		blueprint.material = {id = "plastic", global_value = "normal"}
	end
	return blueprint
end

function BlackMarketManager:can_finish_customize_mask(check_money)
	if not self._customize_mask then
		return false
	end
	if not self._customize_mask.textures then
		return false
	end
	if not self._customize_mask.materials and Idstring(self._customize_mask.textures.id) ~= Idstring("solidfirst") and Idstring(self._customize_mask.textures.id) ~= Idstring("solidsecond") then
		return false
	end
	if not self._customize_mask.colors and Idstring(self._customize_mask.textures.id) ~= Idstring("no_color_full_material") then
		return false
	end
	if check_money and not managers.money:can_afford_mask_crafting(self._customize_mask.mask_id, self._customize_mask.global_value, self:get_customized_mask_blueprint()) then
		return false
	end
	return true
end

function BlackMarketManager:finish_customize_mask()
	print("finish_customize_mask", inspect(self._customize_mask))
	local blueprint = self:get_customized_mask_blueprint()
	local slot = self._customize_mask.slot
	managers.money:on_buy_mask(self._customize_mask.mask_id, self._customize_mask.global_value, blueprint)
	self._customize_mask.textures = self._customize_mask.textures or {
		id = "no_color_full_material",
		global_value = "normal"
	}
	self._customize_mask.materials = self._customize_mask.materials or {id = "plastic", global_value = "normal"}
	if Idstring(blueprint.pattern.id) ~= Idstring("no_color_full_material") then
		self:remove_item(blueprint.color.global_value, "colors", blueprint.color.id)
		self:alter_global_value_item(blueprint.color.global_value, "colors", slot, blueprint.color.id, INV_TO_CRAFT)
		self:remove_item(blueprint.pattern.global_value, "textures", blueprint.pattern.id)
		self:alter_global_value_item(blueprint.pattern.global_value, "textures", slot, blueprint.pattern.id, INV_TO_CRAFT)
	else
		blueprint.color = {id = "nothing", global_value = "normal"}
	end
	if Idstring(blueprint.pattern.id) ~= Idstring("solidfirst") and Idstring(blueprint.pattern.id) ~= Idstring("solidsecond") then
		self:remove_item(blueprint.material.global_value, "materials", blueprint.material.id)
		self:alter_global_value_item(blueprint.material.global_value, "materials", slot, blueprint.material.id, INV_TO_CRAFT)
	else
		blueprint.material = {id = "plastic", global_value = "normal"}
	end
	self._customize_mask = nil
	self:set_mask_blueprint(slot, blueprint)
	local modified_slot = managers.blackmarket:get_crafted_category("masks")[slot]
	if modified_slot then
		modified_slot.modded = true
		if modified_slot.equipped then
			self:equip_mask(slot)
		end
	end
	managers.achievment:award("masked_villain")
end

function BlackMarketManager:on_sell_mask(slot)
	local category = "masks"
	if not self._global.crafted_items[category] or not self._global.crafted_items[category][slot] then
		return
	end
	local mask = self._global.crafted_items[category][slot]
	managers.money:on_sell_mask(mask.mask_id, mask.global_value, mask.blueprint)
	if slot == self:equipped_mask_slot() then
		self:equip_mask(1)
	end
	local blueprint = mask.blueprint or {}
	for category, part in pairs(blueprint) do
		local converted_category = category == "color" and "colors" or category == "material" and "materials" or category == "pattern" and "textures" or category
		Application:debug(part.global_value, converted_category, slot, part.id, CRAFT_REMOVE)
		self:alter_global_value_item(part.global_value, converted_category, slot, part.id, CRAFT_REMOVE)
	end
	self:alter_global_value_item(mask.global_value, "masks", slot, mask.mask_id, CRAFT_REMOVE)
	self._global.crafted_items[category][slot] = nil
	self:_verfify_equipped_category(category)
end

function BlackMarketManager:_separate_mask_colors()
end


-- PAYDAY 2 Update 2 inventory restrictions.
-- Keep the original launch arsenal; content introduced by later DLC/updates
-- is not selectable through the classic inventory.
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

local UPDATE_2_DEPLOYABLES = {
	ammo_bag = true,
	doctor_bag = true,
	ecm_jammer = true,
	sentry_gun = true,
	trip_mine = true
}

local _u2_get_weapon_category = BlackMarketManager.get_weapon_category
function BlackMarketManager:get_weapon_category(category)
	local items = _u2_get_weapon_category(self, category) or {}

	for i = #items, 1, -1 do
		if not UPDATE_2_WEAPONS[items[i].weapon_id] then
			table.remove(items, i)
		end
	end

	return items
end

local _u2_get_dropable_mods_by_weapon_id = BlackMarketManager.get_dropable_mods_by_weapon_id
if _u2_get_dropable_mods_by_weapon_id then
	function BlackMarketManager:get_dropable_mods_by_weapon_id(weapon_id, weapon_data)
		local mods = _u2_get_dropable_mods_by_weapon_id(self, weapon_id, weapon_data) or {}

		for mod_type, items in pairs(mods) do
			for i = #items, 1, -1 do
				local part_id = items[i] and items[i][1]

				if not UPDATE_2_WEAPON_MODS[part_id] then
					table.remove(items, i)
				end
			end

			if #items == 0 then
				mods[mod_type] = nil
			end
		end

		return mods
	end
end

local _u2_get_crafted_category = BlackMarketManager.get_crafted_category
function BlackMarketManager:get_crafted_category(category)
	local items = _u2_get_crafted_category(self, category)

	if category ~= "primaries" and category ~= "secondaries" or not items then
		return items
	end

	local needs_fallback = false
	local fallback_id = category == "primaries" and "amcar" or "glock_17"

	for slot, crafted in pairs(items) do
		local weapon_id = crafted.weapon_id

		if not weapon_id and crafted.factory_id then
			weapon_id = managers.weapon_factory:get_weapon_id_by_factory_id(crafted.factory_id)
		end

		if not weapon_id or not UPDATE_2_WEAPONS[weapon_id] then
			needs_fallback = needs_fallback or crafted.equipped
			items[slot] = nil
		end
	end

	if needs_fallback then
		for slot, crafted in pairs(items) do
			if crafted.weapon_id == fallback_id then
				self:equip_weapon(category, slot)
				break
			end
		end
	end

	return items
end

local _u2_get_sorted_deployables = BlackMarketManager.get_sorted_deployables
function BlackMarketManager:get_sorted_deployables(hide_locked)
	local items = _u2_get_sorted_deployables(self, hide_locked) or {}

	for i = #items, 1, -1 do
		if not UPDATE_2_DEPLOYABLES[items[i][1]] then
			table.remove(items, i)
		end
	end

	return items
end

-- Throwable weapons and selectable melee weapons were not part of the
-- Update 2 inventory. Keep fists as the sole melee fallback.
function BlackMarketManager:get_sorted_grenades(hide_locked)
	return {}
end

local _u2_get_sorted_melee_weapons = BlackMarketManager.get_sorted_melee_weapons
function BlackMarketManager:get_sorted_melee_weapons(hide_locked, id_list_only)
	if id_list_only then
		local weapon_ids = _u2_get_sorted_melee_weapons(self, hide_locked, true) or {}

		for i = #weapon_ids, 1, -1 do
			if weapon_ids[i] ~= "weapon" then
				table.remove(weapon_ids, i)
			end
		end

		return weapon_ids
	end

	local sorted_categories, item_categories, override_slots = _u2_get_sorted_melee_weapons(self, hide_locked, false)

	for page, items in pairs(item_categories or {}) do
		for i = #items, 1, -1 do
			if items[i][1] ~= "weapon" then
				table.remove(items, i)
			end
		end

		if #items == 0 then
			item_categories[page] = nil
		end
	end

	for i = #sorted_categories, 1, -1 do
		if not item_categories[sorted_categories[i]] then
			table.remove(sorted_categories, i)
		end
	end

	return sorted_categories, item_categories, override_slots
end


-- Never allow later melee weapons to remain active in a migrated save.
function BlackMarketManager:equipped_melee_weapon()
	return "weapon"
end

-- When the inventory finishes loading, purge unsupported crafted firearms
-- and let get_crafted_category equip the original default weapon if needed.
local _u2_verify_dlc_items = BlackMarketManager.verify_dlc_items
if _u2_verify_dlc_items then
	function BlackMarketManager:verify_dlc_items(...)
		local result = _u2_verify_dlc_items(self, ...)
		self:get_crafted_category("primaries")
		self:get_crafted_category("secondaries")
		return result
	end
end

-- Masks may enter the inventory only when LootDropManager is awarding a card drop.
-- This blocks direct DLC/achievement/event grants while preserving card-drop masks.
local _u2_add_to_inventory = BlackMarketManager.add_to_inventory
function BlackMarketManager:add_to_inventory(global_value, category, id, not_new)
	if category == "masks" and not self._update_2_card_mask_drop then
		return
	end

	-- Reject later weapon parts from direct DLC, achievement, event, or other grants.
	-- The factory definition remains available internally; only the Update 2
	-- Black Market catalogue is considered obtainable.
	if category == "weapon_mods" and not UPDATE_2_WEAPON_MODS[id] then
		return
	end

	return _u2_add_to_inventory(self, global_value, category, id, not_new)
end

-- Update 2 visibility: legacy source 2090684dc27796d60f023a2ddd7d9ef0c1bb120b.
-- Lower old weapon/armor concealment means greater visibility. Modern callers
-- of _get_concealment still receive a reciprocal multiplier + concealment index;
-- the old UI uses the raw, increasing visibility index instead.
local U2_VISIBILITY_MULTIPLIERS = {
	0.5, 0.5, 0.75, 0.75, 0.75, 0.75, 0.75, 0.75, 0.75,
	1.15, 1.15, 1.15, 1.15, 1.15, 1.15, 1.15, 1.15, 1.15, 1.15, 1.15,
	1.35, 1.35, 1.35, 1.35, 1.35, 1.35, 1.35, 1.35, 1.5, 1.5
}
local U2_ARMOR_CONCEALMENT = {30, 27, 21, 18, 15, 12, 6}

function BlackMarketManager:calculate_weapon_visibility(weapon)
	if type(weapon) == "string" then
		weapon = weapon == "primaries" and self:equipped_primary()
			or weapon == "secondaries" and self:equipped_secondary()
	end

	if type(weapon) ~= "table" then
		return 0
	end

	local factory_id = weapon.factory_id
	local weapon_factory = managers.weapon_factory
	local weapon_id = weapon.weapon_id or factory_id and weapon_factory:get_weapon_id_by_factory_id(factory_id)
	local data = weapon_id and tweak_data.weapon[weapon_id]
	local base_stats = data and data.stats

	if not base_stats or type(base_stats.concealment) ~= "number" then
		return 0
	end

	local parts_stats = factory_id and weapon.blueprint and weapon_factory:get_stats(factory_id, weapon.blueprint) or {}
	-- Update 2 has no cosmetic/stat-modifier concealment bonus.
	return math.max(#U2_VISIBILITY_MULTIPLIERS - (base_stats.concealment + (parts_stats.concealment or 0)), 0)
end

function BlackMarketManager:calculate_armor_visibility(armor)
	armor = armor or self:equipped_armor(true)
	local data = armor and tweak_data.blackmarket.armors[armor]
	local concealment = data and U2_ARMOR_CONCEALMENT[data.upgrade_level] or 30
	return math.max(#U2_VISIBILITY_MULTIPLIERS - concealment, 0)
end

function BlackMarketManager:visibility_modifiers()
	-- Original Update 2's concealment_modifiers() returns 0. Old suspicion
	-- skills multiply buildup/detection rather than adjusting this index.
	return 0
end

function BlackMarketManager:get_real_visibility_index_from_custom_data(data)
	data = data or {}
	return self:calculate_weapon_visibility(data.primaries or "primaries")
		+ self:calculate_weapon_visibility(data.secondaries or "secondaries")
		+ self:calculate_armor_visibility(data.armors)
		+ 3
end

function BlackMarketManager:get_real_visibility_index_of_local_player()
	return self:get_real_visibility_index_from_custom_data({})
end

function BlackMarketManager:_get_concealment(primary, secondary, armor, melee_weapon, modifier)
	-- Melee weapons, weapon cosmetics and modern perk/crew concealment
	-- do not contribute to the historic Update 2 calculation.
	local visibility = self:calculate_weapon_visibility(primary)
		+ self:calculate_weapon_visibility(secondary)
		+ self:calculate_armor_visibility(armor)
		+ 3
	local index = math.clamp(math.floor(visibility + 0.5), 1, #U2_VISIBILITY_MULTIPLIERS)
	return 1 / U2_VISIBILITY_MULTIPLIERS[index], #U2_VISIBILITY_MULTIPLIERS + 1 - index
end

function BlackMarketManager:_get_concealment_from_outfit_string(outfit)
	return self:_get_concealment(outfit.primary, outfit.secondary, outfit.armor)
end

function BlackMarketManager:_get_concealment_from_peer(peer)
	-- Modern peer outfit schema is left untouched.
	local outfit = peer and peer:blackmarket_outfit()
	if outfit then
		return self:_get_concealment_from_outfit_string(outfit)
	end
	return self:_get_concealment_from_local_player()
end

function BlackMarketManager:_get_concealment_from_local_player()
	return self:_get_concealment(self:equipped_primary(), self:equipped_secondary(), self:equipped_armor(true))
end

function BlackMarketManager:_calculate_suspicion_offset(index, lerp)
	-- Compatibility for modern menus requiring a normalized risk indicator.
	-- The original HUD did not add a starting offset to suspicion progress.
	local visibility = math.clamp(math.floor(#U2_VISIBILITY_MULTIPLIERS + 1 - index + 0.5), 1, #U2_VISIBILITY_MULTIPLIERS)
	local low, high = U2_VISIBILITY_MULTIPLIERS[1], U2_VISIBILITY_MULTIPLIERS[#U2_VISIBILITY_MULTIPLIERS]
	return math.lerp(0, lerp or 1, (U2_VISIBILITY_MULTIPLIERS[visibility] - low) / (high - low))
end

function BlackMarketManager:get_suspicion_offset_from_custom_data(data, lerp)
	local visibility = math.clamp(math.floor(self:get_real_visibility_index_from_custom_data(data) + 0.5), 1, #U2_VISIBILITY_MULTIPLIERS)
	local index = #U2_VISIBILITY_MULTIPLIERS + 1 - visibility
	return self:_calculate_suspicion_offset(index, lerp or 1), index == 1, index == #U2_VISIBILITY_MULTIPLIERS - 1
end

-- Route the legacy four-argument part removal UI into the current manager.
dofile(ModPath .. "hooks/economy/shop_blackmarket.lua")
