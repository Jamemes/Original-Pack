Hooks:PostHook(MenuSceneManager, "_setup_bg", "Update_2.MenuSceneManager._setup_bg.PostHook", function(self)
	self._menu_logo:set_visible(false)
	self._menu_logo = World:spawn_unit(Idstring("units/menu/menu_scene/menu_logo"), Vector3(200, 0, -200), Rotation(180, 0, 0))
end)

-- Update 2 predates the perpetual-event menu decorations. The modern
-- first-menu/event-refresh entry point spawns the seasonal tree, snow,
-- gifts and effects (and can disable the default money effect). Keep the
-- native cleanup path, but do not create any of those later assets.
if type(MenuSceneManager.setup_event_units) == "function" then
	function MenuSceneManager:setup_event_units()
		self:remove_event_units()
	end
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
	local mask_blueprint = managers.blackmarket:mask_blueprint_from_outfit_string(outfit_string)

	self:set_character_mask_by_id(outfit.mask.mask_id, outfit.mask.blueprint, unit, i)
	self:set_character_armor(outfit.armor, unit)
	self:set_character_deployable(outfit.deployable, unit, i)
	self:set_character_armor_skin(outfit.armor_skin or managers.blackmarket:equipped_armor_skin(), unit)
	self:set_character_player_style(outfit.player_style or managers.blackmarket:equipped_player_style(), outfit.suit_variation or managers.blackmarket:get_suit_variation(), unit)
	self:set_character_gloves(outfit.glove_id or managers.blackmarket:equipped_glove_id(), unit)
	-- The native setup/change_lobby_character path sets husk1..4 once.
	-- Don't restart idle_menu for every asynchronous outfit update.
	-- Only clear the later weapon/card pose when an existing prop is
	-- actually being removed (e.g. a scene reused by a conflicting mod).
	local weapons = self._weapon_units[unit:key()]
	local had_prop = weapons and (weapons.primary or weapons.secondary)
		or self._card_units and self._card_units[unit:key()]
	self:_delete_character_weapon(unit, "all")
	if had_prop then
		self:_init_character(unit, i)
	end

	local is_me = i == local_peer:id()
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
