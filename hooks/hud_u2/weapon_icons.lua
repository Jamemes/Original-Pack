-- The original U2 firearm icon was facing right. Keep existing model
-- textures and flip only the full weapon image horizontally.
local function u2_flip_weapon_icon(bitmap, texture)
    if type(texture) ~= "string" or not texture:find("/blackmarket/icons/weapons/", 1, true) then
        return
    end
    if not alive(bitmap) then return end
    local width, height = bitmap:texture_width(), bitmap:texture_height()
    if width > 0 and height > 0 then
        -- Absolute UV rect: repeated loading/equipment updates cannot double-flip.
        bitmap:set_texture_rect(width, 0, -width, height)
    end
end

local native_texture_loaded = BlackMarketGuiSlotItem.texture_loaded_clbk
function BlackMarketGuiSlotItem:texture_loaded_clbk(...)
    local result = native_texture_loaded(self, ...)
    if self._data and not self._loading_texture then
        u2_flip_weapon_icon(self._bitmap, self._data.bitmap_texture)
    end
    return result
end
