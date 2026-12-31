-- From the mod root: luajit tests/firestarter_reference.lua U2/lua 250.1
ModPath=""
local old,modern = assert(arg[1]).."/lib/", assert(arg[2]).."/lib/"
function class(base) return {super=base} end
function table.contains(list,id) for _,v in ipairs(list) do if v==id then return true end end return false end
function deep_clone(t)
    if type(t)~="table" then return t end
    local a={} for k,v in pairs(t) do a[k]=deep_clone(v) end return a
end
function Vector3(...)return {...}end
Rotation=Vector3
Idstring=tostring
math.lerp=function(a,b,t)return a+(b-a)*t end
dofile(old.."tweak_data/moneytweakdata.lua")
local costs=MoneyTweakData._create_value_table(2500,15000,10,true,1)
dofile(modern.."tweak_data/moneytweakdata.lua")
local current=MoneyTweakData._create_value_table(2500,15000,10,true,1)
for i,v in ipairs(costs) do assert(current[i]==v) end
tweak_data={get_value=function(_,group,key,tier)
    if group=="money_manager" and key=="mission_asset_cost_small" then return costs[tier] end
    return 1
end}
local function load_assets(root)
    AssetsTweakData={}
    dofile(root.."tweak_data/assetstweakdata.lua")
    local a=setmetatable({},{__index=AssetsTweakData})
    a:init(tweak_data)
    return a
end
local reference=load_assets(old)
tweak_data.assets=load_assets(modern)
dofile(modern.."tweak_data/preplanningtweakdata.lua")
tweak_data.preplanning=PrePlanningTweakData
PrePlanningTweakData:_create_locations(tweak_data)
local locations=tweak_data.preplanning.locations

local bank = assert(locations.branchbank)
local gallery = assert(locations.gallery)
assert(locations.firestarter_3)
tweak_data.levels={firestarter_1={},firestarter_2={},firestarter_3={},branchbank={ghost_bonus=0.05}}
dofile("hooks/mission_assets/firestarter.lua")
assert(locations.firestarter_3 and locations.branchbank==bank and locations.gallery==gallery)
assert(tweak_data.levels.branchbank.ghost_bonus==0.05)
local function equal(a,b,path)
    if type(a)~="table" then assert(a==b,path.." "..tostring(a).." vs "..tostring(b)) return end
    for k,v in pairs(a) do equal(v,b[k],path.."."..tostring(k)) end
    for k in pairs(b) do assert(a[k]~=nil,path.."."..tostring(k)) end
end
local stage
local server,skill,risk,spent=true,false,0,0
Network={is_server=function()return server end}
Global={game_settings={}}
game_state_machine={current_state_name=function()return "ingame_waiting_for_players" end,current_state=function()return {}end}
local peer={id=function()return 1 end}
local session={local_peer=function()return peer end,send_to_peers_synched=function()end}
managers={
    job={current_level_id=function()return stage end, current_difficulty_stars=function()return risk end},
    player={has_category_upgrade=function(_,c,k)assert(c=="player" and k=="additional_assets");return skill end},
    network={session=function()return session end},
    money={on_buy_mission_asset=function(_,id)spent=spent+1 return tweak_data.assets[id].money_lock end,can_afford_mission_asset=function()return true end},
    menu_component={unlock_asset_mission_briefing_gui=function()end}
}
dofile(modern.."managers/missionassetsmanager.lua")
dofile(modern.."managers/preplanningmanager.lua")
dofile("hooks/mission_assets/missionassetsmanager.lua")
dofile("hooks/mission_assets/preplanningmanager.lua")
local a=setmetatable({},{__index=MissionAssetsManager})
local pp=setmetatable({},{__index=PrePlanningManager})
managers.assets,managers.preplanning=a,pp
OriginalPackU2Maps={}
dofile("hooks/maps_u2/decode.lua")
dofile("hooks/maps_u2/worlds.lua")
local triggerCount=0
for day=1,3 do
    stage="firestarter_"..day
    assert(not pp:has_current_level_preplanning() and not pp:can_reserve_mission_element("ammo_bag"))
    assert(not pp:can_vote_on_plan("test") and not pp:get_can_rebuy_assets())
    local expected={}
    for id,row in pairs(reference) do
        if type(row.stages)=="table" and table.contains(row.stages,stage) then
            equal(row,assert(tweak_data.assets[id]),id)
            expected[id]=row
        end
    end
    for n=0,3 do
        risk=n
        a:init()
        local ids=a:get_all_asset_ids(true)
        assert(#ids==(day==2 and 2 or 3),table.concat(ids,","))
        for id in pairs(expected) do assert(table.contains(ids,id),id) end
        assert(table.contains(ids,({"risk_pd","risk_swat","risk_fbi","risk_death_squad"})[n+1]))
    end
    local map=OriginalPackU2Maps.decode("assets/maps_u2/h_firestarter_stage_"..day..".u2d",OriginalPackU2Maps.paths[stage])
    local fired={}
    for _,el in pairs(map["world/world.mission"].default.elements) do
        if el.class=="ElementAssetTrigger" and expected[el.values.id] then
            assert(#el.values.on_executed>0)
            a:add_trigger(el.id,"asset",el.values.id,function()
                triggerCount=triggerCount+1
                fired[el.values.id]=(fired[el.values.id] or 0)+1
            end)
        end
    end
    spent=0
    managers.worlddefinition={_op_u2_world=true,_op_u2_id=stage}
    for _,id in ipairs({"bodybags_bag","spotter","sniper_spot_firestarter1","grenade_crate","gage_assignment","branchbank_ammo","firestarter_2_ammo"}) do
        assert(not a:unlock_asset(id) and not a:server_unlock_asset(id))
    end
    assert(spent==0)
    for id,row in pairs(expected) do
        assert(not a:get_asset_unlocked_by_id(id)==not not row.money_lock)
        a:unlock_asset(id)
        a:unlock_asset(id)
    end
    assert(spent==(day==1 and 2 or 1))
    a:check_triggers("asset")
    a:check_triggers("asset")
    for id in pairs(expected) do
        if day~=3 then assert(fired[id]==1,id) end
    end
    local data={}
    a:sync_save(data)
    server=false
    local client=setmetatable({create_asset_textures=function()end},{__index=MissionAssetsManager})
    client:init()
    local items=data.MissionAssetsManager.assets
    items[#items+1]={id="spotter",show=true,can_unlock=true}
    client:sync_load(data)
    assert(#client:get_all_asset_ids(true)==(day==2 and 2 or 3))
    assert(not client:get_asset_can_unlock_by_id("spotter"))
    for id in pairs(expected) do assert(client:get_asset_unlocked_by_id(id)) end
    server=true
end
assert(triggerCount==3)
stage="firestarter_3"
managers.worlddefinition={_op_u2_firestarter_fallback=stage}
assert(not OriginalPackU2Firestarter.current())
assert(pp:has_current_level_preplanning() and pp:current_location_data()==locations.firestarter_3)
stage="branchbank"
assert(pp:has_current_level_preplanning() and pp:current_location_data()==bank)

local source=assert(io.open(old.."tweak_data/tweakdata.lua"))
local text=source:read("*a")
source:close()
local historic={}
assert(loadstring("local self=...\n"..assert(text:match("(self.interaction = {}.-)self.gui = "))))(historic)
dofile(modern.."tweak_data/interactiontweakdata.lua")
tweak_data.safehouse={heisters={}}
clone=deep_clone
local m=setmetatable({},{__index=InteractionTweakData})
m:init(tweak_data)
tweak_data.interaction=m
local original={}
for id,row in pairs(m) do original[id]=row end
managers.localization={exists=function()return true end}
local cache={other=true}
ElementAreaTrigger={carry_list=cache}
dofile("hooks/maps_u2/firestarter_interactions.lua")
local F=OriginalPackU2Maps.firestarter_interactions
local w={}
F.activate(w)
local checked=0
for id in pairs(w._op_fire_interactions) do
    equal(historic.interaction[id],m[id],id)
    checked=checked+1
end
for _,id in ipairs({"take_weapons","weapon_case","cut_fence","hold_take_server","hold_use_computer",
    "circuit_breaker","hold_take_gas_can","burning_money","stn_int_place_camera","stn_int_take_camera",
    "hold_pickup_lance","lance","drill","key","open_slash_close_sec_box","gasoline","security_station"}) do
    equal(historic.interaction[id],m[id],id)
    checked=checked+1
end
local area=assert(io.open(old.."managers/mission/elementareatrigger.lua"))
local whitelist={}
for id in area:read("*a"):gmatch('carry_id == "([^"]+)"') do whitelist[id]=true end
area:close()
function ElementAreaTrigger:project_instigators() return self.carry_list or ElementAreaTrigger.carry_list end
dofile("hooks/maps_u2/firestarter_area.lua")
local element=setmetatable({_values={instigator="loot"}},{__index=ElementAreaTrigger})
managers.worlddefinition={_op_u2_id="firestarter_1"}
equal(whitelist,element:project_instigators(),"loot")
managers.worlddefinition={_op_u2_id="branchbank"}
assert(element:project_instigators()==cache)
F.restore(w)
assert(ElementAreaTrigger.carry_list==cache)
for id,row in pairs(original) do assert(m[id]==row,id) end
print("PASS all days, 5 cards, 12 difficulty cases, 3 triggers, native day 3 fallback planning, standalone bank,",checked,"interaction rows, loot filter and unload")

-- Use the native checks on the actual stored day transition and bank routes.
core={import=function()end}
CoreMissionScriptElement={MissionScriptElement={}}
dofile(modern.."managers/mission/elementmissionfilter.lua")
dofile(modern.."managers/mission/elementjobvalue.lua")
local map2=OriginalPackU2Maps.decode("assets/maps_u2/h_firestarter_stage_2.u2d",OriginalPackU2Maps.paths.firestarter_2)
local map3=OriginalPackU2Maps.decode("assets/maps_u2/h_firestarter_stage_3.u2d",OriginalPackU2Maps.paths.firestarter_3)
local value,escapes=nil,{}
for _,x in ipairs(map2["world/world.mission"].default.elements) do
    if x.class=="ElementJobValue" and x.values.key=="stealthFailed" then value=x.values.value end
    if x.class=="ElementJobStageAlternative" then escapes[x.values.interupt]=true end
end
assert(value==1 and escapes.escape_cafe and escapes.escape_park)
local filters,active,job=0,0,0
managers.mission={check_mission_filter=function(_,idx)return idx==5 end}
for _,x in ipairs(map3["world/world.mission"].default.elements) do
    local obj={_values=x.values}
    if x.class=="ElementMissionFilter" then
        filters=filters+1
        if ElementMissionFilter._check_mission_filters(obj) then active=active+1 end
    elseif x.class=="ElementJobValueFilter" and x.values.key=="stealthFailed" then
        job=job+1
        assert(not ElementJobValueFilter._check_value(obj,value))
        assert(not not ElementJobValueFilter._check_value(obj,nil)==(x.values.check_type=="not_has_key"))
    end
end
assert(filters==64 and active==32 and job==3)
print("PASS day 2 escape flags, standalone bank job checks and mission filter 5",active,filters)
