-- The old flash accumulation/decay and LOS are otherwise still present in
-- 250.1. Police flash only: no difficulty duration scaling or player exclamation.
-- Modern accessibility colors/tinnitus remain respected.
local cls = EnvironmentControllerManager
local original_set = cls.set_flashbang
local native_composite = cls.set_post_composite
local native_screenflash = cls._handle_screenflash

function cls:u2_set_police_flashbang(position)
    local flash = self:test_line_of_sight(position + Vector3(0, 0, 150), 200, 1000, 3000)
    self._flashbang_duration = 1
    if flash > 0 then
        self._current_flashbang = math.min(self._current_flashbang + flash, 1.5)
        self._current_flashbang_flash = math.min(self._current_flashbang_flash + flash, 1.5)
        self._u2_police_flash_active = true
    end
    World:effect_manager():spawn({
        effect = Idstring("effects/particles/explosions/explosion_grenade"),
        position = position,
        normal = Vector3(0, 0, 1)
    })
end

-- Do not change unrelated scripted flashbangs or modern concussions.
function cls:set_flashbang(...)
    self._u2_police_flash_active = nil
    return original_set(self, ...)
end

function cls:set_post_composite(...)
    self._u2_police_flash_lut = nil
    return native_composite(self, ...)
end

function cls:_handle_screenflash(flash, hit, blur)
    if self._u2_police_flash_active and self._current_flashbang <= 0 and self._current_flashbang_flash <= 0 then
        self._u2_police_flash_active = nil
    end
    if self._u2_police_flash_active and managers.user:get_setting("accessibility_screenflash_color") == "default" then
        -- Combined LUT writer in hooks/hit_u2/environmentcontrollermanager.lua
        -- adds this exact U2 flash contribution to its classic hit contribution.
        self._u2_police_flash_lut = flash
        flash = 0
    end
    return native_screenflash(self, flash, hit, blur)
end
