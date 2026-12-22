-- Keep only weapon modifications that fit the Update 2 launch arsenal.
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

			if not used_by_update_2_weapon then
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
