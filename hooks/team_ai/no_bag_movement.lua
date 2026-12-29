-- A late join's native sync_carried_bag_unit RPC calls the movement
-- setter before CarryData:link_to. Reject this separate state write
-- too, leaving all other movement, enemy carrying and bag cleanup native.
if not CopMovement._u2_no_team_bags then
	CopMovement._u2_no_team_bags = true
	local native_set_carrying_bag = CopMovement.set_carrying_bag
	function CopMovement:set_carrying_bag(unit, ...)
		local base = alive(self._unit) and self._unit:base()
		if unit and base and base._is_team_ai then
			return
		end
		return native_set_carrying_bag(self, unit, ...)
	end
end
