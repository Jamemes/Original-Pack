-- Old bulletstorm starts when the owner places the ammo bag; 5/10 seconds.
local original=PlayerEquipment.use_ammo_bag
function PlayerEquipment:use_ammo_bag(...)
 local placed=original(self,...)
 if placed and managers.player:has_category_upgrade("temporary","no_ammo_cost") then
  managers.player:activate_temporary_upgrade("temporary","no_ammo_cost")
  local duration=managers.player:upgrade_level("temporary","no_ammo_cost",0)==2 and 10 or 5
  managers.player:activate_temporary_property("bullet_storm",duration,true)
 end
 return placed
end
