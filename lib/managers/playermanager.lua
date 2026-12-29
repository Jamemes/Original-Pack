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

-- Only these five selectable deployables appear in Update 2's Black Market.
-- Keep the native definitions for DLC verification, heist items and network assets.
local UPDATE_2_DEPLOYABLES = {
	ammo_bag = true,
	doctor_bag = true,
	ecm_jammer = true,
	sentry_gun = true,
	trip_mine = true
}

local function is_later_deployable(id, upgrade)
	if not id or UPDATE_2_DEPLOYABLES[id] then
		return false
	end

	local definitions = tweak_data.upgrades and tweak_data.upgrades.definitions or {}
	local catalogue = tweak_data.blackmarket and tweak_data.blackmarket.deployables or {}
	local definition = upgrade or definitions[id]

	-- Cable ties and mission special equipment are not selectable deployables.
	return catalogue[id] ~= nil or type(definition) == "table" and definition.slot == 1
end

local function sanitize_deployable_kit(self)
	local global = self._global
	if not global then
		return
	end

	for id, upgrade in pairs(global.equipment or {}) do
		if is_later_deployable(id, upgrade) then
			global.equipment[id] = nil
		end
	end

	local kit = global.kit
	if not kit or type(kit.equipment_slots) ~= "table" then
		return
	end

	-- Preserve legal selections in their original order; do not leave nil holes.
	local slots = kit.equipment_slots
	local indices = {}
	for index, id in pairs(slots) do
		if type(index) == "number" and UPDATE_2_DEPLOYABLES[id] then
			table.insert(indices, index)
		end
	end
	table.sort(indices)

	local filtered = {}
	for _, index in ipairs(indices) do
		table.insert(filtered, slots[index])
	end
	kit.equipment_slots = filtered
end

local _u2_aquire_equipment = PlayerManager.aquire_equipment
function PlayerManager:aquire_equipment(upgrade, id, ...)
	if is_later_deployable(id, upgrade) then
		return
	end
	return _u2_aquire_equipment(self, upgrade, id, ...)
end

local _u2_has_aquired_equipment = PlayerManager.has_aquired_equipment
function PlayerManager:has_aquired_equipment(id)
	if is_later_deployable(id) then
		return false
	end
	return _u2_has_aquired_equipment(self, id)
end

function PlayerManager:availible_equipment(slot)
	local items = {}
	local definitions = tweak_data.upgrades and tweak_data.upgrades.definitions or {}

	for id in pairs(self._global.equipment or {}) do
		if UPDATE_2_DEPLOYABLES[id] and (not slot or definitions[id] and definitions[id].slot == slot) then
			table.insert(items, id)
		end
	end

	table.sort(items)
	return items
end

local _u2_equipment_slots = PlayerManager.equipment_slots
function PlayerManager:equipment_slots()
	local slots = _u2_equipment_slots(self) or {}
	local result = {}

	for slot, equipment in pairs(slots) do
		if UPDATE_2_DEPLOYABLES[equipment] then
			result[slot] = equipment
		end
	end

	return result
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
		return false
	end
	return _u2_set_equipment_in_slot(self, item, slot)
end

function PlayerManager:can_throw_grenade()
	return false
end

-- Block later deployables at the runtime grant point without blocking heist specials.
local _u2_add_equipment = PlayerManager.add_equipment
function PlayerManager:add_equipment(params)
	local equipment = params and (params.equipment or params.name)

	if is_later_deployable(equipment) then
		return
	end
	return _u2_add_equipment(self, params)
end

local _u2_add_equipment_internal = PlayerManager._add_equipment
if _u2_add_equipment_internal then
	function PlayerManager:_add_equipment(params)
		local equipment = params and (params.equipment or params.name)

		if is_later_deployable(equipment) then
			return
		end
		return _u2_add_equipment_internal(self, params)
	end
end

local _u2_verify_equipment_kit = PlayerManager._verify_equipment_kit
if _u2_verify_equipment_kit then
	function PlayerManager:_verify_equipment_kit(...)
		sanitize_deployable_kit(self)
		return _u2_verify_equipment_kit(self, ...)
	end
end

local _u2_verify_loaded_data = PlayerManager._verify_loaded_data
if _u2_verify_loaded_data then
	function PlayerManager:_verify_loaded_data(...)
		sanitize_deployable_kit(self)
		local result = _u2_verify_loaded_data(self, ...)
		sanitize_deployable_kit(self)
		return result
	end
end
