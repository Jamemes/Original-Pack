-- U2: at most two AI, never displace a live human or spawn a second unit
-- for the same occupied character. Keep the native custody respawn path.
local native_spawn = GroupAIStateBase.spawn_one_teamAI
function GroupAIStateBase:spawn_one_teamAI(is_drop_in, char_name, pos, rotation, start)
 local cm = managers.criminals
 local character = char_name and cm:character_by_name(char_name)
 local existing_ai = character and character.taken and character.data and character.data.ai
 -- An explicit non-original identity must never reach the native AI spawn.
 -- In particular, drop-in/continuation paths may supply a later character.
 if char_name and (not cm:is_u2_original_ai(char_name) or not character) then
  -- Explicit names belong to native peer replacement/custody paths. Do
  -- not silently substitute another identity: the caller's trade record
  -- would still name the departed character.
  return
 end
 if not char_name then
  char_name = cm:u2_free_ai_character()
  if not char_name then return end
  character = cm:character_by_name(char_name)
  existing_ai = character and character.taken and character.data and character.data.ai
 elseif not existing_ai and cm:is_character_as_AI_level_blocked(char_name) then
  return
 end
 if character and character.taken then
  -- Only a previously reserved AI slot without a live unit can be respawned.
  if not existing_ai or alive(character.unit) then return end
 elseif cm:nr_AI_criminals() >= cm.MAX_NR_TEAM_AI or cm:nr_taken_criminals() >= cm.MAX_NR_CRIMINALS then
  return
 end
 return native_spawn(self, is_drop_in, char_name, pos, rotation, start)
end

-- U2 immediately starts the normal game-over check when the last human
-- enters custody. The current engine's sole exception is AI hostage trade.
-- Its predicate also controls automatic assault countdowns, negotiation
-- HUD, and bots' hostage-guard objectives. Leave all other AI logic native.
function GroupAIStateBase:is_ai_trade_possible()
 return false
end
