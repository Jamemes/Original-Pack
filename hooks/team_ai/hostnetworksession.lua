-- HostState already calls the classic allocator. Revalidate at the actual
-- peer-add boundary, including direct callers and the exhausted-roster case.
local native_add = HostNetworkSession.add_peer
function HostNetworkSession:add_peer(name, rpc, in_lobby, loading, synched, id, character, ...)
 local assigned = self:check_peer_preferred_character(character)
 if not assigned then return end
 if log then log("[OriginalPack U2 roster] Host assigned " .. tostring(assigned)) end
 return native_add(self, name, rpc, in_lobby, loading, synched, id, assigned, ...)
end
