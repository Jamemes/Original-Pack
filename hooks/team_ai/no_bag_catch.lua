-- Update 2 has enemy loot theft, but no teammate bag catching.
-- Keep all native CarryData updates (teleport, expiry, collision, theft).
if not CarryData._u2_no_team_bags then
	CarryData._u2_no_team_bags = true

	local function team_ai(unit)
		local base = alive(unit) and unit:base()
		return base and base._is_team_ai
	end

	-- The server normally searches all_AI_criminals in this function
	-- and catches bags within one second of a throw/spawn.
	function CarryData:_update_throw_link(unit, t, dt)
		return false
	end

	-- Also reject any direct or replicated link to a team AI unit.
	-- Both native TeamAIBase and HuskTeamAIBase expose _is_team_ai.
	local native_link_to = CarryData.link_to
	function CarryData:link_to(parent_unit, ...)
		if team_ai(parent_unit) then
			return
		end
		return native_link_to(self, parent_unit, ...)
	end

	-- Enemy special objectives must still be allowed to steal loot,
	-- but never assign one to a teammate, even if its tweak permits it.
	local native_verify = CarryData.clbk_pickup_SO_verification
	function CarryData:clbk_pickup_SO_verification(candidate_unit, ...)
		if team_ai(candidate_unit) then
			return false
		end
		return native_verify(self, candidate_unit, ...)
	end
end
