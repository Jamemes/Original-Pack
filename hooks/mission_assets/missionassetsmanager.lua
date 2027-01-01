-- Retain native definitions for mission scripts/RPC compatibility.
-- Gage Courier and grenade purchases never appear. Vantage Point was
-- introduced in Gage Sniper Pack (2014-05-08): remove its retrofit from
-- the seven affected older stages, not from newer standalone Cook Off.
local disabled_assets = {grenade_crate=true, gage_assignment=true}
dofile(ModPath .. "hooks/mission_assets/firestarter.lua")
dofile(ModPath .. "hooks/mission_assets/framing.lua")
dofile(ModPath .. "hooks/mission_assets/classic.lua")
local H = OriginalPackU2ClassicAssets
local stage_id = H.level
local function is_vantage(row)
    return row and row.name_id == "menu_asset_sniper_spot"
end
local function blocked(self,id,level)
    return disabled_assets[id] or
        (H.before_sniper(level) and is_vantage(self._tweak_data and self._tweak_data[id]))
end
local function filter_stages(self)
    for id,row in pairs(self._tweak_data or {}) do
        if disabled_assets[id] then
            row.stages = {}
        elseif is_vantage(row) and type(row.stages) == "table" then
            -- The Rats row is shared by later Cook Off; leave its stages,
            -- price, DLC requirements and mission trigger references intact.
            local stages = {}
            for _,level in ipairs(row.stages) do
                if not H.before_sniper(level) then stages[#stages+1] = level end
            end
            row.stages = stages
        end
    end
end
local function classic_cards() return H.current() end
local function allowed(self,cards,id)
    local row = self._tweak_data and self._tweak_data[id]
    return not blocked(self,id,stage_id()) and
        ((cards[id] and H.available(id,row)) or H.risk[id] ~= nil)
end
local function note(msg)
    if type(log) == "function" then log("[Original Pack U2 classic assets] " .. msg) end
end
local missing_logged = {}
local setup = MissionAssetsManager._setup_mission_assets
function MissionAssetsManager:_setup_mission_assets(...)
    filter_stages(self)
    H.install(self._tweak_data)
    local cards,level = classic_cards()
    self._op_u2_classic_active = cards and level or nil
    if not cards then return setup(self, ...) end

    -- The original per-stage list includes the four historical risk rows.
    -- Replace only the currently offered list, retaining the definitions
    -- required by native mission scripts, money calculation and networking.
    local original = self._tweak_data
    local limited = {}
    for id,row in pairs(original or {}) do
        if allowed(self,cards,id) then
            limited[id] = row
        elseif cards[id] and not missing_logged[id] then
            note("Card unavailable, not offered for purchase: " .. id)
            missing_logged[id] = true
        end
    end
    self._tweak_data = limited
    local ok,err = pcall(setup,self,...)
    self._tweak_data = original
    if not ok then error(err,0) end
    local authored,ready=0,0
    for id in pairs(cards) do
        authored=authored+1
        if limited[id] then ready=ready+1 end
    end
    note("CLASSIC_ASSETS "..level.." / cards ready "..ready.."/"..authored.." (skill and job locks unchanged)")
end

-- 250.1 initializes MissionAssetsManager before its WorldHolder preflight.
-- Correct a fallback discovered between initial setup and first texture
-- load/briefing, without clearing the native mission trigger registry.
local finalize = MissionAssetsManager.init_finalize
if finalize then
    function MissionAssetsManager:init_finalize(...)
        local cards,level = H.current()
        local wanted = cards and level or nil
        if H.cards[level] and self._op_u2_classic_active ~= wanted
            and (Network:is_server() or Global.game_settings.single_player) then
            self._global.assets = {}
            self:_setup_mission_assets()
            if wanted then
                note("Historical asset stage initialized before briefing")
            else
                note("Native world fallback: restored native briefing cards and planning")
            end
        end
        return finalize(self,...)
    end
end

-- Native direct purchase charges before checking the asset record and
-- server RPC indexes that record. Reject disabled/unavailable IDs at entry.
for _, name in ipairs({"unlock_asset", "server_unlock_asset", "sync_unlock_asset", "get_asset_can_unlock_by_id"}) do
    local original = MissionAssetsManager[name]
    MissionAssetsManager[name] = function(self, id, ...)
        if blocked(self,id,stage_id()) then return false end
        if H.definitions[id] and not (self._tweak_data and self._tweak_data[id]) then return false end
        local cards = classic_cards()
        if cards then
            if not cards[id] or not H.available(id,self._tweak_data and self._tweak_data[id]) then return false end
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
    H.install(self._tweak_data)
    local cards=classic_cards()
    if assets then
        for i = #assets, 1, -1 do
            local item=assets[i]
            if blocked(self,item.id,stage_id()) then table.remove(assets, i)
            elseif cards and not allowed(self,cards,item.id)
                or H.definitions[item.id] and not (self._tweak_data and self._tweak_data[item.id]) then
                -- Preserve index-based legacy relock RPC slots while
                -- excluding unrelated or unavailable cards from streaming.
                item.show,item.local_only,item.can_unlock,item.unlocked=false,false,false,false
            end
        end
    end
    return sync_load(self, data, ...)
end
