-- Gage grenade purchases are post-U2. Leave the tweak definition available
-- for later map scripts, but never generate a purchasable grenade asset.
local grenade_id = "grenade_crate"
local setup = MissionAssetsManager._setup_mission_assets
function MissionAssetsManager:_setup_mission_assets(...)
	local grenade = self._tweak_data and self._tweak_data[grenade_id]
	if grenade then
		grenade.stages = {}
	end
	return setup(self, ...)
end

-- The native direct purchase path charges before checking the asset record,
-- and the server RPC indexes that record. Reject the disabled ID at entry.
for _, name in ipairs({"unlock_asset", "server_unlock_asset", "sync_unlock_asset", "get_asset_can_unlock_by_id"}) do
	local original = MissionAssetsManager[name]
	MissionAssetsManager[name] = function(self, id, ...)
		if id == grenade_id then return false end
		return original(self, id, ...)
	end
end

local sync_load = MissionAssetsManager.sync_load
function MissionAssetsManager:sync_load(data, ...)
	-- Filter a stale lobby snapshot before native texture loading.
	local state = data and data.MissionAssetsManager
	local assets = state and state.assets
	if assets then
		for i = #assets, 1, -1 do
			if assets[i].id == grenade_id then table.remove(assets, i) end
		end
	end
	return sync_load(self, data, ...)
end
