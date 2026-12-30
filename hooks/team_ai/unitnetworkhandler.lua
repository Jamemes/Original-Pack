-- A legacy/mismatched host must not inject a later character after a
-- successful join (including synchronized AI on drop-in).
local native_set_unit = UnitNetworkHandler.set_unit
function UnitNetworkHandler:set_unit(unit, character_name, outfit_string, outfit_version, peer_id, team_id, visual_seed)
 if alive(unit) and self._verify_gamestate(self._gamestate_filter.any_ingame) then
  local session = managers.network:session()
  if session and session:is_client() and session.u2_reject_roster
    and (peer_id == 0 or session:peer(peer_id))
    and not CriminalsManager.u2_is_original_character(character_name) then
   session:u2_reject_roster("spawn character " .. tostring(character_name))
   return
  end
 end
 return native_set_unit(self, unit, character_name, outfit_string, outfit_version, peer_id, team_id, visual_seed)
end
