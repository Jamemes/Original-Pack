-- Apply no crew ability/skill even when a loadout arrives over the network.
-- Keep native crew_active bookkeeping and serialized loadout interface.
local native=TeamAIBase.set_loadout
function TeamAIBase:set_loadout(loadout)
 if not loadout then return native(self,loadout) end
 local classic=deep_clone(loadout)
 classic.ability=nil
 classic.skill=nil
 return native(self,classic)
end
