-- Remove just the grenade option from each mission point. A location shared
-- with ammo or doctor bags remains registered, enabled and fully usable.
local init = ElementPrePlanning.init
function ElementPrePlanning:init(...)
	init(self, ...)
	local types = self._values.allowed_types
	if type(types) ~= "table" then return end
	local filtered = {}
	local changed = false
	for _, id in ipairs(types) do
		if id == "grenade_crate" then
			changed = true
		else
			filtered[#filtered + 1] = id
		end
	end
	if changed then self._values.allowed_types = filtered end
end
