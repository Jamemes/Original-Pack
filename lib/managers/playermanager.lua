local data = PlayerManager.on_killshot
function PlayerManager:on_killshot(killed_unit, variant, headshot, weapon_id)
	data(self, killed_unit, variant, headshot, weapon_id)
	
	local player_damage = self:player_unit():character_damage()
	local weapon_pistol = weapon_id and tweak_data.weapon and tweak_data.weapon[weapon_id] and tweak_data.weapon[weapon_id].categories and table.contains(tweak_data.weapon[weapon_id].categories, "pistol")
	if weapon_pistol and managers.player:has_category_upgrade("player", "pistol_revive_from_bleed_out") and player_damage:bleed_out() and player_damage:consume_messiah_charge() then
		player_damage:revive(true)
	end
end

local data = PlayerManager.update_deployable_equipment_amount_to_peers
function PlayerManager:update_deployable_equipment_amount_to_peers(equipment, amount)
	local equipments_available = self._global.equipment or {}
	if managers.player:has_category_upgrade("player", "carry_sentry_and_trip") and equipments_available.sentry_gun and equipments_available.trip_mine and amount == 0 then
		if equipment == "trip_mine" and not self:has_equipment("sentry_gun") then
			self:add_equipment({equipment = "sentry_gun"})
			self:select_next_item()
			return
		elseif equipment == "sentry_gun" and not self:has_equipment("trip_mine") then
			self:add_equipment({equipment = "trip_mine"})
			self:select_next_item()
			return
		end
	end
	
	data(self, equipment, amount)
end

-- Update 2 has no throwable grenade slot and no post-launch deployables.
local UPDATE_2_DEPLOYABLES = {
	ammo_bag = true,
	doctor_bag = true,
	ecm_jammer = true,
	sentry_gun = true,
	trip_mine = true
}

local _u2_available_equipment = PlayerManager.availible_equipment
function PlayerManager:availible_equipment(slot)
	local items = _u2_available_equipment(self, slot) or {}

	for i = #items, 1, -1 do
		if not UPDATE_2_DEPLOYABLES[items[i]] then
			table.remove(items, i)
		end
	end

	return items
end

local _u2_equipment_slots = PlayerManager.equipment_slots
function PlayerManager:equipment_slots()
	local slots = _u2_equipment_slots(self) or {}

	for slot, equipment in pairs(slots) do
		if equipment and not UPDATE_2_DEPLOYABLES[equipment] then
			slots[slot] = nil
		end
	end

	return slots
end

local _u2_equipment_in_slot = PlayerManager.equipment_in_slot
function PlayerManager:equipment_in_slot(slot)
	local equipment = _u2_equipment_in_slot(self, slot)

	if equipment and not UPDATE_2_DEPLOYABLES[equipment] then
		return nil
	end

	return equipment
end

local _u2_set_equipment_in_slot = PlayerManager.set_equipment_in_slot
function PlayerManager:set_equipment_in_slot(item, slot)
	if item and not UPDATE_2_DEPLOYABLES[item] then
		item = nil
	end

	return _u2_set_equipment_in_slot(self, item, slot)
end

function PlayerManager:can_throw_grenade()
	return false
end

-- Reject later deployables at the grant point as well as in the Black Market list.
-- Mission special equipment uses add_special() and is intentionally unaffected.
local _u2_add_equipment = PlayerManager.add_equipment
function PlayerManager:add_equipment(params)
	local equipment = params and (params.equipment or params.name)

	if equipment and tweak_data.equipments and tweak_data.equipments[equipment] and not UPDATE_2_DEPLOYABLES[equipment] then
		return
	end

	return _u2_add_equipment(self, params)
end

-- Remove post-Update-2 deployables persisted by a newer save from both the kit
-- and the deployable-unlock table after the game's own save validation.
local _u2_verify_loaded_data = PlayerManager._verify_loaded_data
if _u2_verify_loaded_data then
	function PlayerManager:_verify_loaded_data(...)
		local result = _u2_verify_loaded_data(self, ...)
		local available_equipment = self._global and self._global.equipment or {}
		local equipment_slots = self._global and self._global.kit and self._global.kit.equipment_slots or {}

		for equipment in pairs(available_equipment) do
			if not UPDATE_2_DEPLOYABLES[equipment] then
				available_equipment[equipment] = nil
			end
		end

		for slot, equipment in pairs(equipment_slots) do
			if equipment and not UPDATE_2_DEPLOYABLES[equipment] then
				equipment_slots[slot] = nil
			end
		end

		return result
	end
end
