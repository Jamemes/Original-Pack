-- Remove excluded purchase types, retaining shared points and hired snipers.
dofile((ModPath or "") .. "hooks/mission_assets/classic.lua")
local H=OriginalPackU2ClassicAssets
local init = ElementPrePlanning.init
function ElementPrePlanning:init(...)
	init(self, ...)
	local types = self._values.allowed_types
	if type(types) ~= "table" then return end
	local filtered = {}
	local changed = false
	for _, id in ipairs(types) do
		if id == "grenade_crate" or id == "sniper_spot" and H.before_sniper() then
			changed = true
		else
			filtered[#filtered + 1] = id
		end
	end
	if changed then self._values.allowed_types = filtered end
end
