-- Ordinary drops in a classic loadout use the U2 two-weapon loop.
-- Keep native special drops, fixed grants and unrelated weapon classes.
local function classic_box(clip, selections)
	if clip._projectile_id or clip._weapon_category or clip._ammo_count ~= nil then return false end
	for _, weapon in pairs(selections) do
		local base = weapon.unit:base()
		local data = base.weapon_tweak_data and base:weapon_tweak_data()
		if not data or not data._u2_legacy_weapon_balance then return false end
	end
	return true
end

function AmmoClip:_pickup(unit)
	if self._picked_up then
		return
	end

	local player_manager = managers.player
	local inventory = unit:inventory()

	if not unit:character_damage():dead() and inventory then
		local picked_up = false

		local selections = inventory:available_selections()
		local classic = classic_box(self, selections)
		if classic then
			for _, weapon in pairs(selections) do
				picked_up = weapon.unit:base():add_ammo() or picked_up
			end
		elseif self._projectile_id then
			if managers.blackmarket:equipped_projectile() == self._projectile_id and not player_manager:got_max_grenades() then
				player_manager:add_grenade_amount(self._ammo_count or 1)

				picked_up = true
			end
		else
			local available_selections = {}

			for i, weapon in pairs(selections) do
				if inventory:is_equipped(i) then
					table.insert(available_selections, 1, weapon)
				else
					table.insert(available_selections, weapon)
				end
			end

			local success, add_amount

			for _, weapon in ipairs(available_selections) do
				if not self._weapon_category or self._weapon_category == weapon.unit:base():categories()[1] then
					success, add_amount = weapon.unit:base():add_ammo(1, self._ammo_count)
					picked_up = success or picked_up

					if self._ammo_count then
						self._ammo_count = math.max(math.floor(self._ammo_count - add_amount), 0)
					end

					if picked_up and tweak_data.achievement.pickup_sticks and self._weapon_category == tweak_data.achievement.pickup_sticks.weapon_category then
						managers.achievment:award_progress(tweak_data.achievement.pickup_sticks.stat)
					end
				end
			end
		end

		if picked_up then
			self._picked_up = true

			if not classic and not self._projectile_id and not self._weapon_category then
				self:_chk_loose_ammo_restore_health(unit)
				self:_chk_loose_ammo_give_team()
			elseif self._projectile_id then
				player_manager:register_grenade(managers.network:session():local_peer():id())
				managers.network:session():send_to_peers_synched("sync_unit_event_id_16", self._unit, "pickup", AmmoClip.EVENT_IDS.register_grenade)
			end

			if Network:is_client() then
				managers.network:session():send_to_host("sync_pickup", self._unit)
			end

			unit:sound():play(self._pickup_event or "pickup_ammo", nil, true)
			self:consume()

			if self._ammo_box and not classic then
				player_manager:send_message(Message.OnAmmoPickup, nil, unit)
			end

			return true
		end
	end

	return false
end
