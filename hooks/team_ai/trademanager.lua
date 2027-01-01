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

-- The native regular trade path can already have a delayed callback or a
-- negotiation voice event pending when the last human enters custody.
-- Disable the bot-only selection before that race can convert the pending
-- manual trade into an instant AI release. Human candidate semantics
-- (including native disabled/non-dead participants) are unchanged.
local function has_human_trader()
 local state = managers.groupai and managers.groupai:state()
 if not state or not state.all_player_criminals then return false end
 for _, rec in pairs(state:all_player_criminals()) do
  if rec.status ~= "dead" then return true end
 end
 return false
end

local native_allowed = TradeManager.is_trade_allowed
if native_allowed then
 function TradeManager:is_trade_allowed(...)
  return native_allowed(self, ...) and has_human_trader()
 end
end

local native_candidates = TradeManager.get_possible_criminals
if native_candidates then
 function TradeManager:get_possible_criminals(...)
  local candidates, instant = native_candidates(self, ...)
  if instant then return {}, false end
  return candidates, instant
 end
end

local function guard_pending_trade(native)
 return function(self, ...)
  if Network:is_server() and not has_human_trader() then
   -- Native callbacks clear this ID on entry; it may already have been
   -- removed from EnemyManager's delayed queue when this function runs.
   self._hostage_trade_clbk = nil
   self:cancel_trade()
   return
  end
  return native(self, ...)
 end
end
if TradeManager.clbk_begin_hostage_trade_dialog then
 TradeManager.clbk_begin_hostage_trade_dialog = guard_pending_trade(TradeManager.clbk_begin_hostage_trade_dialog)
end
if TradeManager.clbk_begin_hostage_trade then
 TradeManager.clbk_begin_hostage_trade = guard_pending_trade(TradeManager.clbk_begin_hostage_trade)
end
