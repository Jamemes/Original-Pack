-- Update 2's black pre-mission intro. Keep the modern panel layer, fade
-- callbacks and streaming/peer readiness gating; only restore its presentation.
local native_init = HUDBlackScreen.init
local native_job_data = HUDBlackScreen._set_job_data
local native_loading = HUDBlackScreen.set_loading_text_status
-- The U2 source references this same texture as 250.1, but the texture
-- asset itself can be different. Do not substitute arbitrary skull art.
-- The original extracted U2 DDS/.texture may be supplied under assets
-- at the unique path below; never override the current global DB entry.
local native_risk_texture = "guis/textures/pd2/risklevel_blackscreen"
local classic_risk_texture = "guis/textures/pd2/originalpack_u2_blackscreen_risk"
local classic_risk_file = ModPath and ModPath .. "assets/" .. classic_risk_texture .. ".texture"
local classic_risk_registered = false
local classic_risk_warned = false

local function risk_texture()
    if classic_risk_registered then
        return classic_risk_texture
    end
    if not classic_risk_file or not DB or not DB.create_entry or not Idstring then
        return native_risk_texture
    end
    local texture_type, texture_id = Idstring("texture"), Idstring(classic_risk_texture)
    local ok, available = pcall(function()
        if not DB:has(texture_type, texture_id) then
            local file = io.open(classic_risk_file, "rb")
            if not file then return false end
            file:close()
            DB:create_entry(texture_type, texture_id, classic_risk_file)
        end
        if not DB:has(texture_type, texture_id) then return false end
        if TextureCache and TextureCache.retrieve then
            if TextureCache:retrieve(texture_id, "NORMAL") == false then return false end
        end
        return true
    end)
    classic_risk_registered = ok and available == true
    if classic_risk_registered then
        if log then log("[OriginalPack U2] original blackscreen risk texture loaded") end
        return classic_risk_texture
    end
    if log and not classic_risk_warned then
        classic_risk_warned = true
        log("[OriginalPack U2] original blackscreen risk texture not installed; using native art")
    end
    return native_risk_texture
end
local function classic()
    return not _G.IS_VR and not (managers.crime_spree and managers.crime_spree:is_active())
end

function HUDBlackScreen:init(hud)
    native_init(self, hud)
    if classic() then
        self._blackscreen_panel:child("skip_text"):set_text(utf8.to_upper(managers.localization:text("hud_skip_blackscreen", {
            BTN_ACCEPT = managers.localization:btn_macro("continue")
        })))
    end
end

function HUDBlackScreen:_set_job_data()
    if not classic() then
        return native_job_data(self)
    end
    local parent = self._blackscreen_panel
    local previous = parent:child("job_panel")
    if previous then
        parent:remove(previous)
    end
    if not managers.job:has_active_job() then
        return
    end
    local job_panel = parent:panel({
        visible = true, name = "job_panel", y = 0,
        valign = "grow", halign = "grow", layer = 1
    })
    local risk_panel = job_panel:panel({})
    local last_risk_level
    local stars = managers.job:current_difficulty_stars()
    local texture = stars > 0 and risk_texture() or native_risk_texture
    for i = 1, stars do
        -- The same U2 gold skull for each risk star when original art is installed.
        last_risk_level = risk_panel:bitmap({
            texture = texture,
            color = tweak_data.screen_colors.risk
        })
        last_risk_level:move((i - 1) * last_risk_level:w(), 0)
    end
    -- In U2 Normal displayed no risk label and no skull placeholder.
    if last_risk_level then
        risk_panel:set_size(last_risk_level:right(), last_risk_level:bottom())
        risk_panel:set_center(job_panel:w() / 2, job_panel:h() / 2)
        risk_panel:set_position(math.round(risk_panel:x()), math.round(risk_panel:y()))
        local risk_text = job_panel:text({
            text = managers.localization:to_upper_text(tweak_data.difficulty_name_id),
            font = tweak_data.menu.pd2_large_font,
            font_size = tweak_data.menu.pd2_small_large_size,
            align = "center", vertical = "bottom",
            color = tweak_data.screen_colors.risk
        })
        risk_text:set_bottom(risk_panel:top())
        risk_text:set_center_x(risk_panel:center_x())
    end
end

function HUDBlackScreen:set_loading_text_status(status)
    if not classic() then
        return native_loading(self, status)
    end
    -- Suppress late-era loading percentages/peer names on this old screen.
    -- Keep the host's continue prompt gated on native streaming readiness.
    self._blackscreen_panel:child("loading_text"):set_visible(false)
    self._blackscreen_panel:child("skip_text"):set_visible(Network:is_server() and (not status or status == "allow_skip"))
end
