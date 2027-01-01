-- Update 2 used the world-authored grading instead of the user's
-- later video_color_grading override. This restores selector behavior only;
-- sun, fog, exposure, environment areas and unit lights are serialized
-- world/environment assets, not recoverable from the Lua sources.
-- Both the level id and world path must match an original playable stage.
local classic_world_names = {
    framing_frame_1 = "narratives/e_framing_frame/stage_1",
    framing_frame_2 = "narratives/e_framing_frame/stage_2",
    framing_frame_3 = "narratives/e_framing_frame/stage_3",
    alex_1 = "narratives/h_alex_must_die/stage_1",
    alex_2 = "narratives/h_alex_must_die/stage_2",
    alex_3 = "narratives/h_alex_must_die/stage_3",
    watchdogs_1 = "narratives/h_watchdogs/stage_1",
    watchdogs_2 = "narratives/h_watchdogs/stage_2",
    firestarter_1 = "narratives/h_firestarter/stage_1",
    firestarter_2 = "narratives/h_firestarter/stage_2",
    -- Firestarter day 3 deliberately uses the native current world.
    welcome_to_the_jungle_1 = "narratives/e_welcome_to_the_jungle/stage_1",
    welcome_to_the_jungle_2 = "narratives/e_welcome_to_the_jungle/stage_2",
    ukrainian_job = "narratives/vlad/ukrainian_job",
    four_stores = "narratives/vlad/four_stores",
    jewelry_store = "narratives/vlad/jewelry_store",
    mallcrasher = "narratives/vlad/mallcrasher",
    nightclub = "narratives/vlad/nightclub",
    branchbank = "narratives/h_firestarter/stage_3",
    escape_cafe = "narratives/escapes/escape_cafe",
    escape_park = "narratives/escapes/escape_park",
    escape_street = "narratives/escapes/escape_street",
    escape_overpass = "narratives/escapes/escape_overpass",
    escape_garage = "narratives/escapes/escape_garage",
    safehouse = "narratives/safehouse",
    escape_overpass_night = "narratives/escapes/escape_overpass",
}

if WorldDefinition and not WorldDefinition._u2_classic_map_grading_installed then
    local native = WorldDefinition._set_default_color_grading
    if native then
        WorldDefinition._u2_classic_map_grading_installed = true
        function WorldDefinition:_set_default_color_grading(color_grading_name)
            local level_id = Global.game_settings and Global.game_settings.level_id
            local world_name = classic_world_names[level_id]
            local level = _G.tweak_data and _G.tweak_data.levels and _G.tweak_data.levels[level_id]
            if world_name and level and level.world_name == world_name
                and not Application:editor()
                and self:world_dir() == "levels/" .. world_name .. "/" then
                local env_params = level.env_params
                color_grading_name = env_params and env_params.color_grading or color_grading_name
                -- Native modern setter already provides this world-specific policy.
                -- The next native world/scene setter resets or selects its own policy.
                managers.environment_controller:set_default_color_grading(color_grading_name, true)
                managers.environment_controller:refresh_render_settings()
                return
            end
            return native(self, color_grading_name)
        end
    end
end
