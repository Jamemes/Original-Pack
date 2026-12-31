Hooks:PostHook(MenuSceneManager, "_setup_bg", "Update_2.MenuSceneManager._setup_bg.PostHook", function(self)
	self._menu_logo:set_visible(false)
	self._menu_logo = World:spawn_unit(Idstring("units/menu/menu_scene/menu_logo"), Vector3(200, 0, -200), Rotation(180, 0, 0))
end)

-- Use the supplied U2 files, not a guessed native pose. Decoding their
-- original bone transforms identifies idle 2 as hands clasped in front,
-- idle 1 as folded at chest height, and idle 3 as both arms lowered.
-- The historical four distinct clips stay in use. On each client the local
-- front character gets idle 2, swapping with peer slot 2 (not duplicating
-- a clip or changing any network identity or lobby position).
local mod_path = ModPath or ""
local function report_lobby_asset_install(self)
	if self._u2_lobby_assets_reported or not log then return end
	self._u2_lobby_assets_reported = true
	local function bytes(path)
		local f = io.open(path, "rb")
		if not f then return nil end
		local b = f:read("*a")
		f:close()
		return b
	end
	local count = 0
	for i = 1, 4 do
		local name = "anims/shared/special/criminal_idle_" .. i .. ".animation"
		local converted = bytes(mod_path .. "assets/x64/" .. name)
		local installed = bytes("assets/mod_overrides/Original-Pack-U2-Lobby/" .. name)
		if converted and installed == converted then count = count + 1 end
	end
	log("[Original Pack 0.1.41] native lobby override files " .. count .. "/4 match on disk (not a playback check)")
end

-- Classic lobby presentation (Update 2, 2090684d).
-- Keep the native 250.1 outfit/character replication, cosmetics, positioning
-- and asset cleanup. Replace only the later prop/pose selection; the main
-- character preview and Henchmen poses use their own native paths.
function MenuSceneManager:set_lobby_character_out_fit(i, outfit_string, rank)
	local session = managers.network:session()
	local peer = session and session:peer(i)
	local local_peer = session and session:local_peer()
	if not peer or not local_peer then
		return
	end

	local outfit = managers.blackmarket:unpack_outfit_from_string(outfit_string)
	self:change_lobby_character(i, peer:character_id())

	local unit = self._lobby_characters[i]

	self:set_character_mask_by_id(outfit.mask.mask_id, outfit.mask.blueprint, unit, i)
	self:set_character_armor(outfit.armor, unit)
	self:set_character_deployable(outfit.deployable, unit, i)
	self:set_character_armor_skin(outfit.armor_skin or managers.blackmarket:equipped_armor_skin(), unit)
	self:set_character_player_style(outfit.player_style or managers.blackmarket:equipped_player_style(), outfit.suit_variation or managers.blackmarket:get_suit_variation(), unit)
	self:set_character_gloves(outfit.glove_id or managers.blackmarket:equipped_glove_id(), unit)
	-- Reference screenshot: local character in foreground with hands
	-- clasped low, other player with folded arms. Choose the actual U2
	-- clip 2 for the foreground and use a one-to-one swap for the rest.
	local local_id = local_peer:id()
	local is_me = i == local_id
	local pose = is_me and 2 or (i == 2 and local_id or i)
	report_lobby_asset_install(self)
	self._u2_lobby_pose = self._u2_lobby_pose or {}
	local cached = self._u2_lobby_pose[i]
	local weapons = self._weapon_units[unit:key()]
	local had_prop = weapons and (weapons.primary or weapons.secondary)
		or self._card_units and self._card_units[unit:key()]
	self:_delete_character_weapon(unit, "all")
	if had_prop or not cached or cached.unit ~= unit or cached.pose ~= pose or cached.session ~= session then
		local state = unit:play_redirect(Idstring("idle_menu"))
		if state and state ~= Idstring("") then
			local machine = unit:anim_state_machine()
			for slot = 1, 4 do
				if slot ~= pose then machine:set_parameter(state, "husk" .. slot, 0) end
			end
			machine:set_parameter(state, "husk" .. pose, 1)
			if log then log("[Original Pack 0.1.41] lobby slot="..i.." idle="..pose) end
			self._u2_lobby_pose[i] = {unit = unit, pose = pose, session = session}
		end
	end

	local mvec = Vector3()
	local math_up = math.UP
	local pos = Vector3()
	local rot = Rotation()

	mrotation.set_yaw_pitch_roll(rot, self._characters_rotation[(is_me and 4 or 0) + i], 0, 0)
	mvector3.set(pos, self._characters_offset)

	if is_me then
		mvector3.set_y(pos, mvector3.y(pos) + 100)
	end

	mvector3.rotate_with(pos, rot)
	mvector3.set(mvec, pos)
	mvector3.negate(mvec)
	mvector3.set_z(mvec, 0)
	mrotation.set_look_at(rot, mvec, math_up)
	unit:set_position(pos)
	unit:set_rotation(rot)
	self:set_lobby_character_visible(i, true)
end
