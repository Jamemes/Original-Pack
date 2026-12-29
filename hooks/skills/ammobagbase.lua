-- Update 2's Bulletstorm applies to the bag owner when placed, not on pickup.
-- Do not trust an old serialized or remotely-synchronized later skill level.
local setup=AmmoBagBase.setup
function AmmoBagBase:setup(ammo_upgrade_lvl,bullet_storm_level,...)
 return setup(self,ammo_upgrade_lvl,0,...)
end
local load_bag=AmmoBagBase.load
function AmmoBagBase:load(data,...)
 local result=load_bag(self,data,...)
 self._bullet_storm_level=0
 return result
end
-- Also guard already-existing bags and all custom setup paths.
local take=AmmoBagBase.take_ammo
function AmmoBagBase:take_ammo(unit,...)
 self._bullet_storm_level=0
 local taken=take(self,unit,...)
 return taken,false
end
