-- Standalone regression. From the Original Pack root:
--   texlua tests/loading_screen_u2.lua
local loaded_scene, loaded_package, threaded = false, false, true
local scene_loads, package_loads, renderer_setup, starts, native_calls, duplicate_calls, stops = 0, 0, 0, 0, 0, 0, 0
local last
cat_print = function() end
Global = {load_level = true, level_data = {level_id = "bank"}, __vr_overlays = {"overlay"}}
IS_PC = true
SystemInfo = {threaded_renderer = function() return threaded end}
RenderSettings = {resolution = {x = 1920, y = 1080}}
LoadingEnvironmentScene = {
    loaded = function() return loaded_scene end,
    load = function(_, path, flag)
        assert(path == "levels/zone" and flag == false)
        loaded_scene, scene_loads = true, scene_loads + 1
    end
}
PackageManager = {
    loaded = function(_, path)
        assert(path == "packages/load_level")
        return loaded_package
    end,
    load = function(_, path)
        assert(path == "packages/load_level")
        loaded_package, package_loads = true, package_loads + 1
    end
}
LoadingEnvironment = {
    start = function(_, scene_setup, scene, data)
        assert(scene == "LoadingEnvironmentScene")
        last = {scene_setup, data}
        starts = starts + 1
    end,
    stop = function()
        stops = stops + 1
    end
}
local safe_rect = {x = 0.032, y = 0.032, width = 0.936, height = 0.936}
local safe_pixels = {x = 61.44, y = 34.56, width = 1797.12, height = 1010.88}
local function forbidden() error("Level loading requested unwanted hint/controller/job background") end
managers = {
    viewport = {
        get_safe_rect = function() return safe_rect end,
        get_safe_rect_pixels = function() return safe_pixels end,
        aspect_ratio = function() return 16 / 9 end
    },
    localization = {text = function(_, id) return "localized " .. id end},
    user = {get_setting = forbidden},
    job = {current_job_data = forbidden}
}
tweak_data = {
    levels = {bank = {
        name_id = "bank_name",
        load_screen = "contract_specific",
        load_data = {image = "old_contract_specific", package = "unused_contract_package"}
    }},
    gui = {LOADING_SCREEN_LAYER = 1000},
    load_level = {},
    menu = {},
    scale = {},
    tips = {get_a_tip = forbidden},
    get_controller_help_coords = forbidden
}
Setup = {
    _setup_loading_environment = function()
        renderer_setup = renderer_setup + 1
    end
}
-- Native 250.1 dispatch boundary is substituted only in the mock. The hook
-- must delegate duplicate-start, nonthreaded, boot and menu paths, not own them.
function Setup:_start_loading_screen(...)
    native_calls = native_calls + 1
    if Global.is_loading then
        duplicate_calls = duplicate_calls + 1
        return
    elseif not SystemInfo:threaded_renderer() then
        Global.is_loading = true
        return
    end
    assert(not Global.load_level, "native level-specific branch should be bypassed")
    local setup = not Global.boot_loading_environment_done and "lib/setups/LightLoadingSetup" or "lib/setups/HeavyLoadingSetup"
    self:_setup_loading_environment()
    LoadingEnvironment:start(setup, "LoadingEnvironmentScene", {res = RenderSettings.resolution})
    Global.is_loading = true
end
function Setup:start_loading_screen()
    self:_start_loading_screen()
end
function Setup:stop_loading_screen()
    if Global.is_loading then
        LoadingEnvironment:stop()
        Global.is_loading = nil
    end
end

dofile("hooks/loading_u2/setup.lua")

local function verify_level()
    local data = last[2]
    local level = data.load_level_data
    assert(last[1] == "lib/setups/LevelLoadingSetup")
    assert(Global.is_loading and data.res == RenderSettings.resolution)
    assert(data.layer == 1000 and data.is_win32 == IS_PC)
    assert(data.vr_overlays == Global.__vr_overlays)
    assert(level.level_data == Global.level_data)
    assert(level.gui_tweak_data == tweak_data.load_level)
    assert(level.menu_tweak_data == tweak_data.menu and level.scale_tweak_data == tweak_data.scale)
    assert(level.gui_data.bg_texture == "guis/textures/loading/loading_bg")
    assert(level.tip == nil and level.tip_id == nil and level.controller_coords == nil)
    assert(level.controller_image == nil and level.controller_shapes == nil)
    local gui = level.gui_data
    assert(gui.safe_rect == safe_rect and gui.safe_rect_pixels == safe_pixels and gui.aspect_ratio == 16 / 9)
    assert(gui.res == RenderSettings.resolution and gui.workspace_size.w == gui.res.x and gui.workspace_size.h == gui.res.y)
    assert(gui.saferect_size.x == safe_rect.x and gui.saferect_size.y == safe_rect.y)
    assert(gui.saferect_size.w == safe_rect.width and gui.saferect_size.h == safe_rect.height)
end

-- Actual threaded contract loading entry; current contract-specific assets are
-- ignored without deleting their tweak records or querying hint settings.
Setup:start_loading_screen()
verify_level()
assert(last[2].load_level_data.level_tweak_data.name == "localized bank_name")
assert(tweak_data.levels.bank.load_screen == "contract_specific")
assert(tweak_data.levels.bank.load_data.image == "old_contract_specific")
assert(starts == 1 and scene_loads == 1 and package_loads == 1 and renderer_setup == 1 and native_calls == 0)

-- Already-started guard must prevent repeated renderer/package/start operations.
Setup:start_loading_screen()
assert(native_calls == 1 and duplicate_calls == 1 and starts == 1 and scene_loads == 1 and package_loads == 1)
Setup:stop_loading_screen()
assert(stops == 1 and not Global.is_loading)

-- Reload and unknown level use the same shared screen; do not reload packages.
Global.level_data = {level_id = "new_contract"}
IS_PC = false
Setup:start_loading_screen()
verify_level()
assert(starts == 2 and scene_loads == 1 and package_loads == 1 and renderer_setup == 2)
assert(last[2].load_level_data.level_tweak_data.name == nil)
Setup:stop_loading_screen()

-- Nonthreaded renderer must stay on the native path, where the main-thread
-- default screen is already used.
threaded = false
Setup:start_loading_screen()
assert(native_calls == 2 and Global.is_loading and starts == 2)
Setup:stop_loading_screen()
threaded = true

-- Boot and menu are left to the original native dispatch.
Global.load_level = false
Global.boot_loading_environment_done = nil
Setup:start_loading_screen()
assert(last[1] == "lib/setups/LightLoadingSetup" and native_calls == 3)
Setup:stop_loading_screen()
Global.boot_loading_environment_done = true
Setup:start_loading_screen()
assert(last[1] == "lib/setups/HeavyLoadingSetup" and native_calls == 4)
Setup:stop_loading_screen()
assert(starts == 4 and not Global.is_loading)
print("PASS classic default loading backdrop, no hints/controller, repeated load, duplicate, nonthreaded, boot and menu dispatch")
