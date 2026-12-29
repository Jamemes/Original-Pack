-- Keep modern loadout reservation/serialization, but use U2 crew equipment.
local factories={russian="wpn_fps_ass_akm_npc",american="wpn_fps_ass_akm_npc",german="wpn_fps_smg_mp5_npc",spanish="wpn_fps_ass_m4_npc"}
local function adapt(self,char,loadout)
 if not loadout then return loadout end
 local name=type(char)=="number" and self._characters[char] and self._characters[char].name or char
 local out=deep_clone(loadout)
 out.primary=factories[name] or "wpn_fps_ass_m4_npc"
 out.primary_slot=nil
 out.skill=nil
 out.ability=nil
 return out
end
local native_reserve=CriminalsManager._reserve_loadout_for
function CriminalsManager:_reserve_loadout_for(char)
 return adapt(self,char,native_reserve(self,char))
end
local native_get=CriminalsManager.get_loadout_for
function CriminalsManager:get_loadout_for(char)
 return adapt(self,char,native_get(self,char))
end
function CriminalsManager:get_loadout_string_for(char)
 return managers.blackmarket:henchman_loadout_string_from_loadout(self:get_loadout_for(char))
end

-- U2 supported two AI slots and four total criminals; native fill, loadout and peer replacement read this cap.
CriminalsManager.MAX_NR_TEAM_AI = 2
