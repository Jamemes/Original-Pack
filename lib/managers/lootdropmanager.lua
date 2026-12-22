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

function LootDropManager:droppable_items(item_pc, infamous_success, skip_types)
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

			if #used_by > 0 and not used_by_update_2_weapon then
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
