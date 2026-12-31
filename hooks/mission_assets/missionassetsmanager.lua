-- Gage grenade purchases are post-U2. Leave the tweak definition available
-- for later map scripts, but never generate a purchasable grenade asset.
local grenade_id = "grenade_crate"
dofile(ModPath .. "hooks/mission_assets/firestarter.lua")
local F = OriginalPackU2Firestarter
local function classic_cards()
    if F and F.current then return F.current() end
end
local function allowed(self,cards,id)
    local row=self._tweak_data and self._tweak_data[id]
    return cards[id] or row and row.risk_lock~=nil
end
local setup = MissionAssetsManager._setup_mission_assets
function MissionAssetsManager:_setup_mission_assets(...)
	local grenade = self._tweak_data and self._tweak_data[grenade_id]
	if grenade then
		grenade.stages = {}
	end
	local cards=classic_cards()
    if not cards then return setup(self, ...) end
    -- Native setup uses the current stage and its full tweak definitions.
    -- Temporarily provide only the authored cards and native skull row.
    local original=self._tweak_data
    local limited={}
    for id,row in pairs(original or {}) do
        if allowed(self,cards,id) and id~=grenade_id then limited[id]=row end
    end
    self._tweak_data=limited
    local ok,err=pcall(setup,self,...)
    self._tweak_data=original
    if not ok then error(err,0) end
end

-- The native direct purchase path charges before checking the asset record,
-- and the server RPC indexes that record. Reject the disabled ID at entry.
for _, name in ipairs({"unlock_asset", "server_unlock_asset", "sync_unlock_asset", "get_asset_can_unlock_by_id"}) do
	local original = MissionAssetsManager[name]
	MissionAssetsManager[name] = function(self, id, ...)
		if id == grenade_id then return false end
        local cards=classic_cards()
        if cards then
            if not cards[id] then return false end
            local asset=self:_get_asset_by_id(id)
            if not asset then return false end
            if name ~= "get_asset_can_unlock_by_id" and asset.unlocked then return false end
            if name=="unlock_asset" and (not self:get_asset_can_unlock_by_id(id)
                or not managers.money:can_afford_mission_asset(id)) then return false end
        end
        return original(self, id, ...)
	end
end

local sync_load = MissionAssetsManager.sync_load
function MissionAssetsManager:sync_load(data, ...)
	-- Filter a stale lobby snapshot before native texture loading.
	local state = data and data.MissionAssetsManager
	local assets = state and state.assets
    local cards=classic_cards()
	if assets then
		for i = #assets, 1, -1 do
			local item=assets[i]
            if item.id == grenade_id then table.remove(assets, i)
            elseif cards and not allowed(self,cards,item.id) then
                -- Preserve index-based legacy relock RPC slots while
                -- excluding unrelated host asset cards from streaming.
                item.show,item.local_only,item.can_unlock,item.unlocked=false,false,false,false
            end
		end
	end
	return sync_load(self, data, ...)
end
