-- Independent old mine quantity upgrades stack rather than replacing each other.
local original=PlayerManager.equiptment_upgrade_value
function PlayerManager:equiptment_upgrade_value(category,upgrade,default)
 if category=="trip_mine" and upgrade=="quantity" then
  return self:upgrade_value(category,"quantity_1",0)+self:upgrade_value(category,"quantity_2",0)+self:upgrade_value(category,"quantity_3",0)
 end
 return original(self,category,upgrade,default)
end
