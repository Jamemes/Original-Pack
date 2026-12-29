-- The classic inventory calls on_sell_weapon_part with four arguments to
-- REMOVE a fitted part and return it to inventory, not to sell the part.
-- Native 250.1's two-argument function really sells an inventory item. Preserve
-- both entry points and never route a category string into the sale API.
local original_sell_weapon_part = BlackMarketManager.on_sell_weapon_part
function BlackMarketManager:on_sell_weapon_part(part_or_category, global_value_or_slot, old_global_value, old_part_id, ...)
    if (part_or_category == "primaries" or part_or_category == "secondaries")
        and type(global_value_or_slot) == "number" and old_part_id ~= nil then
        return self:remove_weapon_part(part_or_category, global_value_or_slot, old_global_value, old_part_id)
    end
    return original_sell_weapon_part(self, part_or_category, global_value_or_slot, old_global_value, old_part_id, ...)
end
