-- Original Pack: Update 2
-- Expose only weapon modifications that are usable by the Update 2 arsenal.
-- Keep modern weapon factory definitions intact for compatibility with modern
-- assets and existing blueprints; only the Black Market weapon_mods catalogue
-- is filtered.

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

local function update_2_filter_weapon_mods(self)
	local blackmarket_data = tweak_data and tweak_data.blackmarket
	local weapon_mods = blackmarket_data and blackmarket_data.weapon_mods
	local part_used_by_weapons = self._part_used_by_weapons

	if type(weapon_mods) ~= "table" then
		if Application and Application.error then
			Application:error("[Original Pack Update 2] Black Market weapon_mods table is unavailable.")
		end
		return
	end

	if type(part_used_by_weapons) ~= "table" then
		if Application and Application.error then
			Application:error("[Original Pack Update 2] WeaponFactoryManager part usage map is unavailable.")
		end
		return
	end

	local allowed_parts = {}

	for part_id, factory_ids in pairs(part_used_by_weapons) do
		for _, factory_id in ipairs(factory_ids) do
			local weapon_id = self:get_weapon_id_by_factory_id(factory_id)

			if UPDATE_2_WEAPONS[weapon_id] then
				allowed_parts[part_id] = true
				break
			end
		end
	end

	local kept = 0
	local removed = 0

	for part_id in pairs(weapon_mods) do
		if allowed_parts[part_id] then
			kept = kept + 1
		else
			weapon_mods[part_id] = nil
			removed = removed + 1
		end
	end

	if Application and Application.debug then
		Application:debug("[Original Pack Update 2] Weapon modifications restricted to Update 2 weapons. Kept: " .. tostring(kept) .. ", removed: " .. tostring(removed))
	end
end

if WeaponFactoryManager then
	Hooks:PostHook(WeaponFactoryManager, "init_finalize", "OriginalPackUpdate2WeaponMods", update_2_filter_weapon_mods)
else
	if Application and Application.error then
		Application:error("[Original Pack Update 2] WeaponFactoryManager class was unavailable when the hook was loaded.")
	end
end
