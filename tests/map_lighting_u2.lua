-- Exercise 250.1 native WorldDefinition:_create_environment, its inherited
-- grading selector and native controller methods. Engine services are stubs.
local native_dofile = dofile
function dofile(path) native_dofile(path) end
ModPath = ""
local manifest = assert(io.open("mod.txt", "r"))
local manifest_text = manifest:read("*a")
manifest:close()
assert(manifest_text:match('"hook_id"%s*:%s*"lib/utils/dev/editor/worlddefinition"%s*,%s*"script_path"%s*:%s*"hooks/lighting_u2/init_worlddefinition.lua"'))
local strings = {}
function Idstring(s)
    if not strings[s] then strings[s] = {s = s, key = function(self) return self.s end} end
    return strings[s]
end
function alive(value) return value ~= nil end
local editor = false
Application = {editor = function() return editor end}
Global = {game_settings = {}}
tweak_data = {levels = {}}
_G.tweak_data = tweak_data
local applied = {}
local user_grading = "color_user"
local adaptation = true
local viewport = {set_post_processor_effect = function(_, _, id, effect) applied[id.s] = effect.s end}
local ids_LUT_post = Idstring("color_grading_post")
local ids_hdr_post_processor = Idstring("hdr_post_processor")
CoreEnvironmentControllerManager = {}
function CoreEnvironmentControllerManager:set_default_color_grading(color_grading, ignore_user_setting)
	self._default_color_grading = color_grading or self._GAME_DEFAULT_COLOR_GRADING
	self._ignore_user_color_grading = ignore_user_setting or false
end

function CoreEnvironmentControllerManager:refresh_render_settings(vp)
	if not alive(self._vp) then
		return
	end

	local color_grading = self._default_color_grading

	if not self._ignore_user_color_grading then
		color_grading = managers.user:get_setting("video_color_grading") or self._default_color_grading
	end

	self._vp:vp():set_post_processor_effect("World", ids_LUT_post, Idstring(color_grading))
	self._vp:vp():set_post_processor_effect("World", ids_hdr_post_processor, Idstring(managers.user:get_setting("light_adaption") and "default" or "no_light_adaption"))
end

local ctrl = setmetatable({_GAME_DEFAULT_COLOR_GRADING = "color_off", _vp = {vp = function() return viewport end}}, {__index = CoreEnvironmentControllerManager})
local sky_orientation_data_key = 123
local no_op = function() end
Wind = {set_direction = no_op, set_tilt = no_op, set_speed_m_s = no_op, set_enabled = no_op}
managers = {
    environment_controller = ctrl,
    user = {get_setting = function(_, name)
        if name == "video_color_grading" then return user_grading end
        if name == "light_adaption" then return adaptation end
    end},
    viewport = {create_global_environment_modifier = function() return 99 end, preload_environment = no_op, set_default_environment = no_op},
    environment_area = {add_area = no_op}
}
-- Native base implementation inherited by the global overridden project class.
WorldDefinition = {}
function WorldDefinition:_set_default_color_grading(color_grading_name)
	if Global.game_settings.level_id then
		local env_params = _G.tweak_data.levels[Global.game_settings.level_id].env_params

		color_grading_name = env_params and env_params.color_grading or color_grading_name
	end

	managers.environment_controller:set_default_color_grading(color_grading_name)
	managers.environment_controller:refresh_render_settings()
end

function WorldDefinition:_create_environment(data, offset)
	self:_set_environment(data.environment_values.environment)
	self:_set_default_color_grading(data.environment_values.color_grading)

	if not self._environment_modifier_id and not Application:editor() then
		self._environment_modifier_id = managers.viewport:create_global_environment_modifier(sky_orientation_data_key, true, function()
			return self:sky_rotation_modifier()
		end)
	end

	self._environment = {
		sky_rot = data.environment_values.sky_rot
	}

	local wind = data.wind

	Wind:set_direction(wind.angle, wind.angle_var, 5)
	Wind:set_tilt(wind.tile, wind.tilt_var, 5)
	Wind:set_speed_m_s(wind.speed or 6, wind.speed_variation or 1, 5)
	Wind:set_enabled(true)

	if not Application:editor() then
		for _, unit_effect in ipairs(data.effects) do
			local name = Idstring(unit_effect.name)

			if DB:has("effect", name) then
				managers.portal:add_effect({
					effect = name,
					position = unit_effect.position,
					rotation = unit_effect.rotation
				})
			end
		end
	end

	for _, environment_area in ipairs(data.environment_areas) do
		managers.viewport:preload_environment(environment_area.environment)
		managers.environment_area:add_area(environment_area)
	end

	if Application:editor() then
		local units = {}

		for _, gizmo in ipairs(data.cubemap_gizmos) do
			local unit = self:make_unit(gizmo, offset)

			table.insert(units, unit)
		end

		data.units = units
	end

	if data.dome_occ_shapes then
		local shape_data = data.dome_occ_shapes[1]

		if shape_data then
			local corner = shape_data.position
			local size = Vector3(shape_data.depth, shape_data.width, shape_data.height)
			local texture_name = self:world_dir() .. "cube_lights/" .. "dome_occlusion"

			if not DB:has(Idstring("texture"), Idstring(texture_name)) then
				Application:error("Dome occlusion texture doesn't exists, probably needs to be generated", texture_name)
			else
				managers.environment_controller:set_dome_occ_params(corner, size, texture_name)
			end
		end
	end
end

function WorldDefinition:_set_environment(name) self.received_environment = name end
function WorldDefinition:world_dir() return self._world_dir end
function WorldDefinition:make_unit(data) return data.name end
local native_base = WorldDefinition
WorldDefinition = setmetatable({}, {__index = native_base})
WorldDefinition.__index = WorldDefinition
dofile("hooks/lighting_u2/init_worlddefinition.lua")
local world_definition = setmetatable({}, WorldDefinition)

local function load_map(id, path, authored, env_params)
    Global.game_settings.level_id = id
    if id then tweak_data.levels[id] = {world_name = path, env_params = env_params} end
    world_definition._world_dir = "levels/" .. path .. "/"
    world_definition:_create_environment({
        environment_values = {environment = "environments/current", color_grading = authored, sky_rot = 37},
        wind = {}, effects = {}, environment_areas = {}, cubemap_gizmos = {}
    })
    assert(world_definition.received_environment == "environments/current")
    assert(world_definition._environment.sky_rot == 37)
end

local original = {
    {"framing_frame_1", "narratives/e_framing_frame/stage_1"},
    {"framing_frame_2", "narratives/e_framing_frame/stage_2"},
    {"framing_frame_3", "narratives/e_framing_frame/stage_3"},
    {"alex_1", "narratives/h_alex_must_die/stage_1"},
    {"alex_2", "narratives/h_alex_must_die/stage_2"},
    {"alex_3", "narratives/h_alex_must_die/stage_3"},
    {"watchdogs_1", "narratives/h_watchdogs/stage_1"},
    {"watchdogs_2", "narratives/h_watchdogs/stage_2"},
    {"firestarter_1", "narratives/h_firestarter/stage_1"},
    {"firestarter_2", "narratives/h_firestarter/stage_2"},
    {"welcome_to_the_jungle_1", "narratives/e_welcome_to_the_jungle/stage_1"},
    {"welcome_to_the_jungle_2", "narratives/e_welcome_to_the_jungle/stage_2"},
    {"ukrainian_job", "narratives/vlad/ukrainian_job"},
    {"four_stores", "narratives/vlad/four_stores"},
    {"jewelry_store", "narratives/vlad/jewelry_store"},
    {"mallcrasher", "narratives/vlad/mallcrasher"},
    {"nightclub", "narratives/vlad/nightclub"},
    {"branchbank", "narratives/h_firestarter/stage_3"},
    {"escape_cafe", "narratives/escapes/escape_cafe"},
    {"escape_park", "narratives/escapes/escape_park"},
    {"escape_street", "narratives/escapes/escape_street"},
    {"escape_overpass", "narratives/escapes/escape_overpass"},
    {"escape_garage", "narratives/escapes/escape_garage"},
    {"safehouse", "narratives/safehouse"},
    {"escape_overpass_night", "narratives/escapes/escape_overpass"},
}
for _, stage in ipairs(original) do
    load_map(stage[1], stage[2], "color_map")
    assert(applied.color_grading_post == "color_map", stage[1])
    assert(ctrl._ignore_user_color_grading == true)
end
load_map("branchbank", "narratives/h_firestarter/stage_3", nil)
assert(applied.color_grading_post == "color_off")
load_map("watchdogs_1", "narratives/h_watchdogs/stage_1", "color_map", {color_grading = "color_override"})
assert(applied.color_grading_post == "color_override")
-- HDR adaptation remains native and the player's persisted preference is untouched.
adaptation = false
ctrl:refresh_render_settings()
assert(applied.hdr_post_processor == "no_light_adaption")
assert(user_grading == "color_user")
-- Original world does not imply original variant, and a new world may
-- reuse an id. Normal loading must reset the old grading policy.
load_map("watchdogs_1_night", "narratives/h_watchdogs/stage_1", "color_night")
assert(applied.color_grading_post == user_grading and ctrl._ignore_user_color_grading == false)
load_map("firestarter_3", "narratives/h_firestarter/stage_3", "color_map")
assert(applied.color_grading_post == user_grading and ctrl._ignore_user_color_grading == false)
load_map("branchbank", "custom/branchbank", "color_map")
assert(applied.color_grading_post == user_grading)
load_map("election_day_1", "narratives/e_election_day/stage_1", "color_new")
assert(applied.color_grading_post == user_grading)
load_map(nil, "menu", "color_menu")
assert(applied.color_grading_post == user_grading)
-- Explicit native forced grading for the menu still wins.
ctrl:set_default_color_grading("color_menu", true)
ctrl:refresh_render_settings()
assert(applied.color_grading_post == "color_menu")
editor = true
load_map("branchbank", "narratives/h_firestarter/stage_3", "color_map")
assert(applied.color_grading_post == user_grading and ctrl._ignore_user_color_grading == false)
editor = false
assert(world_definition:make_unit({name = "units/payday2/characters/ene_spook_1/ene_spook_1"}) == "units/payday2/characters/ene_swat_1/ene_swat_1")
print("PASS classic world grading selection, native environment and HDR, 25 original stage ids, later maps, editor, menu and no-cloaker hook")
