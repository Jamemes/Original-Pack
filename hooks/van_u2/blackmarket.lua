-- Update 2 did not have a customizable escape van. Ignore saved cosmetic
-- choices and the modern automatic Overkill Pack van selection. The verified
-- native 250.1 default ID is "default" (sequence "mat_normal").
local native_equip_van_skin = BlackMarketManager.equip_van_skin

function BlackMarketManager:equipped_van_skin()
    return "default"
end

function BlackMarketManager:equip_van_skin(skin_id)
    if skin_id ~= "default" then
        return false
    end
    return native_equip_van_skin(self, skin_id)
end
