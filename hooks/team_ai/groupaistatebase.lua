-- U2: at most two AI, never displace a live human or spawn a second unit
-- for the same occupied character. Keep the native custody respawn path.
local native_spawn = GroupAIStateBase.spawn_one_teamAI
function GroupAIStateBase:spawn_one_teamAI(is_drop_in, char_name, pos, rotation, start)
 local cm = managers.criminals
 local character = char_name and cm:character_by_name(char_name)
 local existing_ai = character and character.taken and character.data and character.data.ai
 if character and character.taken then
  -- Only a previously reserved AI slot without a live unit can be respawned.
  if not existing_ai or alive(character.unit) then return end
 elseif cm:nr_AI_criminals() >= cm.MAX_NR_TEAM_AI or cm:nr_taken_criminals() >= cm.MAX_NR_CRIMINALS then
  return
 end
 return native_spawn(self, is_drop_in, char_name, pos, rotation, start)
end
