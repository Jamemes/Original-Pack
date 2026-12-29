-- Update 2's hit flash was rendered through the HDR/LUT post-process.
-- Update 250.1 moved it to an accessibility overlay (off by default) and
-- stopped feeding the original shader channel; restore that channel only.
local cls = EnvironmentControllerManager
if not cls then return end

local fields = {"right","left","up","down","front","back"}
for _, direction in ipairs(fields) do
    local key = "_hit_" .. direction
    cls["hit_feedback_" .. direction] = function(self)
        local amount = self._hit_amount or 0.3
        self[key] = math.min((self[key] or 0) + amount, 1)
        self._hit_some = math.min((self._hit_some or 0) + amount, 1)
    end
end

-- The modern callback resets the directional accumulators when its separate
-- overlay is disabled. It must not erase the classic shader's current pulse.
local original_color = cls.set_screenflash_color_hit_flash
if original_color then
    function cls:set_screenflash_color_hit_flash(...)
        local some = self._hit_some
        local values = {}
        for _, direction in ipairs(fields) do
            values[direction] = self["_hit_" .. direction]
        end
        original_color(self, ...)
        self._hit_some = some or 0
        for _, direction in ipairs(fields) do
            self["_hit_" .. direction] = values[direction] or 0
        end
    end
end

local native_flash = cls._handle_screenflash
function cls:_handle_screenflash(flashbang_value, hit_flash_value, blurzone_value)
    -- Native composite already calculated the original cubic pulse and
    -- decays all six directions at 1.5/sec, as it did in U2.
    self._u2_hit_lut = math.clamp(hit_flash_value * 2, 0, 1) * 0.25
    -- Do not also draw the modern hit overlay. Flashbang and other overlays
    -- remain under the native accessibility controls.
    return native_flash(self, flashbang_value, 0, blurzone_value)
end

local native_composite = cls.set_post_composite
local lut_b = Idstring("LUT_settings_b")
function cls:set_post_composite(t, dt, ...)
    self._u2_hit_lut = nil
    native_composite(self, t, dt, ...)
    if self._u2_hit_lut ~= nil and alive(self._lut_modifier_material) then
        local last_life = 0
        if self._last_life then
            last_life = math.clamp((1 - self._health_effect_value - 0.5) * 2, 0, 1)
        end
        self._lut_modifier_material:set_variable(lut_b, Vector3(last_life, self._u2_hit_lut + (self._u2_police_flash_lut or 0), 0))
    end
end
