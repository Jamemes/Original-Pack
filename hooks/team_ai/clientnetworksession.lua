-- The host owns character assignment and the spawned unit. Never substitute
-- a different identity on the client alone: that desynchronizes masks,
-- animation, custody and the network unit. Refuse incompatible assignments.
local function original(name)
 return CriminalsManager.u2_is_original_character(name)
end

local native_reply = ClientNetworkSession.on_join_request_reply
function ClientNetworkSession:on_join_request_reply(reply, my_peer_id, my_character, level_index, difficulty_index, one_down, state_index, server_character, user_id, mission, job_id_index, job_stage, alternative_job_stage, interupt_job_stage_level_index, xuid, sender)
 if reply == HostNetworkSession.JOIN_REPLY.OK
   and (not original(my_character) or not original(server_character) or my_character == server_character) then
  if log then log("[OriginalPack U2 roster] Rejected incompatible join: local=" .. tostring(my_character) .. " host=" .. tostring(server_character)) end
  -- Run native sender verification and failure cleanup; never accept or
  -- change server-assigned names independently.
  reply = HostNetworkSession.JOIN_REPLY.FAILED_CONNECT
 elseif reply == HostNetworkSession.JOIN_REPLY.OK and log then
  log("[OriginalPack U2 roster] Join assignment: local=" .. tostring(my_character) .. " host=" .. tostring(server_character))
 end
 return native_reply(self, reply, my_peer_id, my_character, level_index, difficulty_index, one_down, state_index, server_character, user_id, mission, job_id_index, job_stage, alternative_job_stage, interupt_job_stage_level_index, xuid, sender)
end

function ClientNetworkSession:u2_reject_roster(reason)
 if self._closing or self._u2_roster_rejected then return end
 local host = self:server_peer()
 if not host then return end
 self._u2_roster_rejected = true
 if log then log("[OriginalPack U2 roster] Leaving incompatible lobby: " .. tostring(reason)) end
 -- Use the native client disconnect, lobby cleanup and game-state flow.
 self:on_peer_lost(host, 1)
end

local native_handshake = ClientNetworkSession.peer_handshake
function ClientNetworkSession:peer_handshake(name, peer_id, peer_user_id, peer_account_type_str, peer_account_id, in_lobby, loading, synched, character, ...)
 if not original(character) then
  self:u2_reject_roster("peer character " .. tostring(character))
  return
 end
 for id, peer in pairs(self:all_peers() or {}) do
  if id ~= peer_id and peer:character() == character then
   self:u2_reject_roster("duplicate peer character " .. character)
   return
  end
 end
 return native_handshake(self, name, peer_id, peer_user_id, peer_account_type_str, peer_account_id, in_lobby, loading, synched, character, ...)
end
