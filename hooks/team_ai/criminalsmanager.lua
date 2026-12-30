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

-- Update 2's four original characters. Keep their modern internal IDs,
-- assets and network identities. Host joins and AI use the same four IDs.
local u2_ai_names = {"russian", "german", "spanish", "american"}
local u2_ai_allowed = {russian=true, german=true, spanish=true, american=true}

function CriminalsManager.u2_original_character_names()
 local names = {}
 for i, name in ipairs(u2_ai_names) do names[i] = name end
 return names
end

-- This is the native playable selection API used by the Black Market,
-- lobby allocator, peer-index helpers and menu-scene character previews.
-- Keep tweak_data and the full internal registry for modern map references.
function CriminalsManager.character_names()
 return CriminalsManager.u2_original_character_names()
end

function CriminalsManager.get_num_characters()
 return #u2_ai_names
end

function CriminalsManager.u2_is_original_character(name)
 return u2_ai_allowed[name] == true
end

function CriminalsManager:is_u2_original_ai(name)
 return CriminalsManager.u2_is_original_character(name)
end

-- A joining human's identity is already reserved in the peer roster even
-- before CriminalsManager has registered a unit for that character.
local function u2_reserved_for_peer(name)
 local session = managers.network and managers.network:session()
 if not session then return false end
 for _, peer in pairs(session:all_peers() or {}) do
  if peer:character() == name then return true end
 end
 local local_peer = session:local_peer()
 return local_peer and local_peer:character() == name or false
end

local function u2_available_ai(self, name)
 if not u2_ai_allowed[name] or u2_reserved_for_peer(name) then return false end
 local char = self:character_by_name(name)
 return char and not char.taken and not self:is_character_as_AI_level_blocked(name)
end

function CriminalsManager:u2_free_ai_character()
 local preferred = managers.blackmarket:preferred_henchmen() or {}
 for _, name in ipairs(preferred) do
  if u2_available_ai(self, name) then return name end
 end
 local available = {}
 for _, name in ipairs(u2_ai_names) do
  if u2_available_ai(self, name) then available[#available+1] = name end
 end
 if #available > 0 then return available[math.random(#available)] end
end

-- Also cover native callers that bypass get_team_ai_character.
function CriminalsManager:get_free_character_name()
 return self:u2_free_ai_character()
end

-- Native get_team_ai_character also reads previous-stage Global.team_ai
-- entries, which may refer to a later character or a departed human.
-- Filter those before reserving a bot, including pending human joins.
function CriminalsManager:get_team_ai_character(index)
 Global.team_ai = Global.team_ai or {}
 index = index or 1
 local new_stage = managers.job and managers.job:on_first_stage() and not managers.job:interupt_stage()
 local name
 if not new_stage then
  for i = index, math.max(index, self.MAX_NR_TEAM_AI) do
   local saved = Global.team_ai[i]
   if u2_available_ai(self, saved) then
    name = saved
    if i ~= index then Global.team_ai[i] = nil end
    break
   end
  end
 end
 name = name or self:u2_free_ai_character()
 Global.team_ai[index] = name
 return name
end

-- Original U2 american (Hoxton) used callout suffix d; the modern Houston
-- identity uses l. PlayerStandard selects f21<ssuffix>_sin when calling a
-- teammate. Keep rb2 and all asset/mask/network IDs unchanged.
Hooks:PostHook(CriminalsManager, "_create_characters", "Update2.OriginalHoxtonCallouts", function(self)
 for _, char in ipairs(self._characters or {}) do
  if char.name == "american" and char.static_data then
   char.static_data.ssuffix = "d"
  end
 end
end)
