-- Both HostStateInLobby and HostStateInGame use this exact allocator.
-- Keep native peer character IDs and protocol; change only the eligible pool.
function BaseNetworkSession:check_peer_preferred_character(preferred_character)
 local free = CriminalsManager.u2_original_character_names()
 local occupied = {}
 for _, peer in pairs(self._peers_all or {}) do
  local name = peer:character()
  if name then occupied[name] = true end
 end
 -- During early lobby creation the host can exist before registration.
 local own = self:local_peer()
 local own_name = own and own:character()
 if own_name then occupied[own_name] = true end

 local available = {}
 local allowed = {}
 for _, name in ipairs(free) do
  if not occupied[name] then
   allowed[name] = true
   available[#available+1] = name
  end
 end
 for name in string.gmatch(type(preferred_character) == "string" and preferred_character or "", "%S+") do
  if allowed[name] then return name end
 end
 -- Do not exclude AI units here: native drop-in is supposed to replace the
 -- relevant bot with the arriving human. Only human peers reserve identities.
 if #available > 0 then return available[math.random(#available)] end
end
