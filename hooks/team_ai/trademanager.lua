-- A peer leaving custody at the AI cap must not create a ghost third bot
-- on clients. An AI already registered by the host is a legitimate transfer.
local native_replace = TradeManager.replace_player_with_ai
function TradeManager:replace_player_with_ai(player_criminal, ai_criminal, new_respawn_penalty)
 local cm = managers.criminals
 -- Native peer-leave RPC records still carry the departed player's ID.
 -- Later DLC characters remain valid humans but cannot become legacy bots.
 if not cm:is_u2_original_ai(ai_criminal) then
  self:remove_from_trade(player_criminal)
  return
 end
 local char = ai_criminal and cm:character_by_name(ai_criminal)
 local existing_ai = char and char.taken and char.data and char.data.ai
 if cm:nr_AI_criminals() >= cm.MAX_NR_TEAM_AI and not existing_ai then
  self:remove_from_trade(player_criminal)
  return
 end
 return native_replace(self, player_criminal, ai_criminal, new_respawn_penalty)
end
