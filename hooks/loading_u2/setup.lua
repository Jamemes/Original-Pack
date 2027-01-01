-- Register a native model entry before any level package loads.
dofile((ModPath or "") .. "hooks/maps_u2/bank_ceiling_entry.lua")
dofile((ModPath or "") .. "hooks/maps_u2/bigoil_asset_entry.lua")
dofile((ModPath or "") .. "hooks/maps_u2/watchdogs_container_entry.lua")
dofile((ModPath or "") .. "hooks/maps_u2/watchdogs2_wall_entry.lua")
dofile((ModPath or "") .. "hooks/maps_u2/four_stores_ceiling_entry.lua")
dofile((ModPath or "") .. "hooks/maps_u2/vlad_geometry_entry.lua")
dofile((ModPath or "") .. "hooks/maps_u2/gallery_light_entry.lua")
dofile((ModPath or "") .. "hooks/mission_assets/framing_texture_entry.lua")

-- Classic U2 generic level loading screen. The original level GUI has no tip
-- panel and uses loading_bg when there is no level-specific image.
-- Keep the modern threaded loading setup/VR protocol; the loading thread
-- receives only generic backdrop data and no hint/controller payload.
local native_start_loading_screen = Setup._start_loading_screen

function Setup:_start_loading_screen(...)
    -- Preserve the native duplicate-start guard, nonthreaded path and
    -- boot/menu LightLoadingSetup/HeavyLoadingSetup behavior.
    if Global.is_loading or not Global.load_level or not SystemInfo:threaded_renderer() then
        return native_start_loading_screen(self, ...)
    end

    cat_print("loading_environment", "[LoadingEnvironment] Start.")
    if not LoadingEnvironmentScene:loaded() then
        LoadingEnvironmentScene:load("levels/zone", false)
    end
    if not PackageManager:loaded("packages/load_level") then
        PackageManager:load("packages/load_level")
    end

    local level_data = Global.level_data
    local level_tweak_data = tweak_data.levels[level_data.level_id] or {}
    level_tweak_data.name = level_tweak_data.name_id and managers.localization:text(level_tweak_data.name_id)

    local safe_rect_pixels = managers.viewport:get_safe_rect_pixels()
    local safe_rect = managers.viewport:get_safe_rect()
    local aspect_ratio = managers.viewport:aspect_ratio()
    local res = RenderSettings.resolution
    local load_level_data = {
        level_data = level_data,
        level_tweak_data = level_tweak_data,
        gui_tweak_data = tweak_data.load_level,
        menu_tweak_data = tweak_data.menu,
        scale_tweak_data = tweak_data.scale,
        gui_data = {
            safe_rect_pixels = safe_rect_pixels,
            safe_rect = safe_rect,
            aspect_ratio = aspect_ratio,
            res = res,
            workspace_size = {x = 0, y = 0, w = res.x, h = res.y},
            saferect_size = {
                x = safe_rect.x,
                y = safe_rect.y,
                w = safe_rect.width,
                h = safe_rect.height
            },
            -- Never read the job, level-specific image or a loading hint.
            -- This texture is the native 250.1 fallback as well as U2's
            -- shared loading backdrop, so no additional asset is required.
            bg_texture = "guis/textures/loading/loading_bg"
        }
    }

    self:_setup_loading_environment()
    LoadingEnvironment:start("lib/setups/LevelLoadingSetup", "LoadingEnvironmentScene", {
        res = res,
        layer = tweak_data.gui.LOADING_SCREEN_LAYER,
        load_level_data = load_level_data,
        is_win32 = IS_PC,
        vr_overlays = Global.__vr_overlays
    })
    Global.is_loading = true
end
