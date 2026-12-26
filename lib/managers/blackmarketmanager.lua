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
	if category == "weapon_mods" then
		local weapon_mods = tweak_data.blackmarket and tweak_data.blackmarket.weapon_mods

		if not weapon_mods or not weapon_mods[id] then
			return
		end
	end

	return _u2_add_to_inventory(self, global_value, category, id, not_new)
end
