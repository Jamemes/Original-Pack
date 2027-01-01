-- Keep native type definitions/IDs for old mission data, but block new and
-- stale reservations, including the host RPC and delayed spawn execution.
local grenade_id = "grenade_crate"
dofile(ModPath .. "hooks/mission_assets/firestarter.lua")
dofile(ModPath .. "hooks/mission_assets/framing.lua")
dofile(ModPath .. "hooks/mission_assets/classic.lua")
local H = OriginalPackU2ClassicAssets
local function classic_assets() return H.current() ~= nil end
local function disabled(id)
    return id == grenade_id or id == "sniper_spot" and H.before_sniper()
end
-- Update 2's original contracts use their historical briefing asset cards.
-- Later standalone contracts and native fallback retain planning.
local location=PrePlanningManager._current_location_data
if location then
    function PrePlanningManager:_current_location_data(...)
        if classic_assets() then return nil end
        return location(self,...)
    end
end
local function clean_rebuy(self)
	local assets = self._rebuy_assets and self._rebuy_assets.assets
	if assets then
		for i = #assets, 1, -1 do
			if disabled(assets[i].type) then table.remove(assets, i) end
		end
	end
end

local can_reserve = PrePlanningManager.can_reserve_mission_element
function PrePlanningManager:can_reserve_mission_element(id, ...)
	if disabled(id) or classic_assets() then return false, 3 end
	return can_reserve(self, id, ...)
end

local is_disabled = PrePlanningManager.is_type_disabled
function PrePlanningManager:is_type_disabled(id, ...)
	if disabled(id) or classic_assets() then return true end
	return is_disabled(self, id, ...)
end

for _, name in ipairs({"reserve_mission_element", "_server_reserve_mission_element", "client_reserve_mission_element", "execute"}) do
	local original = PrePlanningManager[name]
	PrePlanningManager[name] = function(self, id, ...)
		if disabled(id) or classic_assets() then return end
		return original(self, id, ...)
	end
end

for _, name in ipairs({"get_can_rebuy_assets", "reserve_rebuy_mission_elements"}) do
	local original = PrePlanningManager[name]
	PrePlanningManager[name] = function(self, ...)
        if classic_assets() then return false end
		clean_rebuy(self)
		return original(self, ...)
	end
end

local sync_load = PrePlanningManager.sync_load
function PrePlanningManager:sync_load(data, ...)
    if classic_assets() then return end
	local state = data and data.PrePlanningManager
	if state then
		for id, entry in pairs(state.reserved_mission_elements or {}) do
			if entry.pack and disabled(entry.pack[1]) then
				state.reserved_mission_elements[id] = nil
			end
		end
		-- The native finished plan is a pair of tables indexed by location.
		-- Remove legacy grenade map markers, preserving every other entry.
		for _, group in ipairs(state.finished_preplan or {}) do
			for location, entries in pairs(group) do
				if type(location) == "number" and type(entries) == "table" then
					for id, asset_type in pairs(entries) do
						if disabled(asset_type) then entries[id] = nil end
					end
				end
			end
		end
	end
	return sync_load(self, data, ...)
end

-- Native code dereferences the location table for votes and execution.
-- Guard those entry points, including delayed execution and host RPC.
for _,name in ipairs({"register_element","unregister_element","execute_reserved_mission_elements",
    "can_vote_on_plan","vote_on_plan","client_vote_on_plan","server_vote_on_plan",
    "_server_vote_on_plan","mass_vote_on_plan","server_mass_vote_on_plan"}) do
    local original=PrePlanningManager[name]
    if original then
        PrePlanningManager[name]=function(self,...)
            if classic_assets() then return false end
            return original(self,...)
        end
    end
end
