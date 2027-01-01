-- Reconstruct only the contracts playable in Update 2. Restore exact authored
-- rows for the current historical stage; a later contract sharing a native
-- asset ID gets its own original 250.1 row back on the next setup.
if OriginalPackU2ClassicAssets then return end
dofile(ModPath .. "hooks/mission_assets/classic_data.lua")
local H = {definitions=OriginalPackU2ClassicAssetData, cards={}, risk={risk_pd=0,risk_swat=1,risk_fbi=2,risk_death_squad=3}}
OriginalPackU2ClassicAssets = H
-- Historical levels with no contract-specific purchase cards. Escapes are
-- actual selectable days in the U2 chain, so explicitly whitelist only the
-- four original risk rows (their exact port/fallback IDs are in worlds.lua).
for _,id in ipairs({"jewelry_store","alex_2",
        "escape_cafe","escape_park","escape_street","escape_overpass",
        "escape_overpass_night","escape_garage"}) do H.cards[id]={} end
for id,row in pairs(H.definitions) do
    for _,stage in ipairs(row.stages) do
        H.cards[stage]=H.cards[stage] or {}
        H.cards[stage][id]=true
    end
end
for alias,original in pairs({watchdogs_1_night="watchdogs_1",watchdogs_2_day="watchdogs_2",
        welcome_to_the_jungle_1_night="welcome_to_the_jungle_1"}) do
    H.cards[alias]=H.cards[original]
end
function H.level()
    local job = managers and managers.job
    local level = job and job.current_level_id and job:current_level_id()
    local spree = managers and managers.crime_spree
    if spree and spree.is_active and spree:is_active() then
        local mission = spree:get_mission(spree:current_mission())
        level = mission and mission.level and mission.level.level_id
    end
    return level
end
-- Heists released before the 8 May 2014 sniper DLC. The additional
-- contracts in this set were released after U2 but before that cutoff.
local before_sniper={family=true,roberts=true,arm_fac=true,arm_par=true,
    arm_hcm=true,arm_cro=true,arm_und=true,arm_for=true,
    election_day_1=true,election_day_2=true,election_day_3=true,
    election_day_3_skip1=true,election_day_3_skip2=true}
function H.before_sniper(level)
    level=level or H.level()
    return H.cards[level]~=nil or before_sniper[level]==true
end
function H.current()
    local id=H.level()
    if not H.cards[id] then return nil,id end
    local world=managers and managers.worlddefinition
    if OriginalPackU2ClassicFallback==id or OriginalPackU2FramingFallback==id
        or world and (world._op_u2_classic_fallback==id or world._op_u2_firestarter_fallback==id
        or world._op_u2_framing_fallback==id) then return nil,id end
    return H.cards[id],id
end
local native=setmetatable({}, {__mode="k"})
local function clone(row)
    if type(row)~="table" then return row end
    local result={}
    for k,v in pairs(row) do result[k]=clone(v) end
    return result
end
function H.install(data)
    if type(data)~="table" then return end
    for id,row in pairs(native[data] or {}) do data[id]=row or nil end
    local cards,level=H.current()
    local backup={}
    native[data]=backup
    if not cards or not tweak_data or not tweak_data.get_value then return end
    local function set(id,row)
        backup[id]=data[id] or false
        data[id]=row
    end
    for id in pairs(cards) do
        local row=clone(H.definitions[id])
        if row.money_lock then
            row.money_lock=tweak_data:get_value("money_manager","mission_asset_cost_small",row.money_lock)
        end
        if row.stages[1]~=level then row.stages={level} end
        set(id,row)
    end
    for id,risk in pairs(H.risk) do
        set(id,{name_id="menu_asset_risklevel_"..risk,
            texture="guis/textures/pd2/mission_briefing/assets/assets_risklevel_"..risk,
            stages="all",risk_lock=risk})
    end
    local F=OriginalPackU2FramingAssets
    if F then F.install_localization() end
    local loc=managers and managers.localization
    if loc and loc.exists and loc.add_localized_strings then
        local ru=SystemInfo and SystemInfo.language and Idstring
            and SystemInfo:language():key()==Idstring("russian"):key()
        local strings={
            menu_asset_branchbank_ammo={"Ammo bag","Сумка с боеприпасами"},
            menu_asset_branchbank_ammo_desc={"An ammo bag is placed near the bank.","Сумка с боеприпасами будет размещена рядом с банком."}
        }
        local missing={}
        for id,value in pairs(strings) do if not loc:exists(id) then missing[id]=ru and value[2] or value[1] end end
        if next(missing) then loc:add_localized_strings(missing) end
    end
end
function H.available(id,row)
    if not row then return false end
    if not H.definitions[id] then return true end
    -- Native assets retain their own DB entries; newly restored cards must
    -- have their exact texture registered, not a blank/misleading placeholder.
    return row.texture and (not DB or not DB.has or not Idstring or DB:has(Idstring("texture"),Idstring(row.texture)))
end
