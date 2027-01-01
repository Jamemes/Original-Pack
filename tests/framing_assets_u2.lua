-- Real 250.1 MissionAssetsManager / PrePlanningManager / ElementAssetTrigger
-- against exact U2 AssetsTweakData and actual bundled three mission graphs.
local game=assert(arg[1],"provide 250.1 source root")
local old=assert(arg[2],"provide U2 source root")
ModPath="./"
local count=0
local function check(ok,msg) count=count+1;assert(ok,msg) end
local function eq(a,b,msg) check(a==b,(msg or "").." expected "..tostring(b).."; got "..tostring(a)) end
function class(base)
    local c={};c.__index=c;c.super=base
    function c:new(...) local o=setmetatable({},c);if o.init then o:init(...) end;return o end
    return setmetatable(c,{__index=base})
end
local ids={}
function Idstring(s)
    local i=ids[s]
    if not i then i={key=function()return s end,s=function()return s end};ids[s]=i end
    return i
end
Vector3=function(...)return {...}end
Rotation=Vector3
function table.contains(t,v) for _,x in pairs(t or {})do if x==v then return true end end return false end
function table.size(t)local n=0;for _ in pairs(t)do n=n+1 end;return n end
function callback(o,_,f)return function(...)return o[f](o,...)end end
local function noop()end
local level="framing_frame_1"
local host=true
Network={is_server=function()return host end}
Global={game_settings={single_player=false}}
local upgrades=false
local afford=true
local spent=0
local native_syncs=0
local missing={}
local localizations={}
local requests={}
local executions={}
local errors={}
local peer={id=function()return 1 end}
local session={local_peer=function()return peer end,send_to_peers_synched=function()native_syncs=native_syncs+1 end,
    send_to_host=function()native_syncs=native_syncs+1 end}
Application={error=function(_,...) errors[#errors+1]=table.concat({...}," ") end,debug=noop}
game_state_machine={current_state_name=function()return "ingame_waiting_for_players"end,current_state=function()return{}end}
DB={has=function(_,ext,name)return not missing[name:key()]end}
managers={
    job={current_level_id=function()return level end,current_difficulty_stars=function()return 3 end},
    player={has_category_upgrade=function(_,cat,name)return upgrades and cat=="player" and name=="additional_assets"end},
    mission={get_job_value=function()return 0 end,get_saved_job_value=function()return 0 end},
    network={session=function()return session end},
    money={on_buy_mission_asset=function(_,id) local v=tweak_data.assets[id].money_lock;spent=spent+v;return v end,
        can_afford_mission_asset=function()return afford end},
    localization={exists=function(_,id)return id=="menu_asset_framing_frame_truck" end,
        text=function(_,id)return id=="menu_asset_framing_frame_truck" and "NATIVE ROOF ACCESS" or ("ERROR: "..id)end,
        add_localized_strings=function(_,values)for k,v in pairs(values)do localizations[k]=v end end},
    menu_component={request_texture=function(_,name,cb) requests[#requests+1]={name,cb};return #requests end,
        unretrieve_texture=noop,create_asset_mission_briefing_gui=noop,unlock_asset_mission_briefing_gui=noop},
    platform={presence=function()return "Lobby"end},
}
tweak_data={preplanning={locations={framing_frame_1={},framing_frame_3={},gallery={},branchbank={},firestarter_1={}}}}
function tweak_data:get_value(a,b,c) return 1000+(type(c)=="number" and c or 1) end
dofile(old.."/lib/tweak_data/assetstweakdata.lua")
local historical=AssetsTweakData:new(tweak_data)
AssetsTweakData=nil
dofile(game.."/lib/tweak_data/assetstweakdata.lua")
tweak_data.assets=AssetsTweakData:new(tweak_data)
local native_day2=tweak_data.assets.framing_frame_2_sniper
check(tweak_data.assets.framing_frame_1_cam==nil,"native missing old cards (regression fixture)")
dofile(game.."/lib/managers/missionassetsmanager.lua")
dofile("hooks/mission_assets/missionassetsmanager.lua")
dofile(game.."/lib/managers/preplanningmanager.lua")
dofile("hooks/mission_assets/preplanningmanager.lua")
local pp=PrePlanningManager:new()
managers.preplanning=pp
local function visible(m)
    local out={}
    for _,id in ipairs(m:get_all_asset_ids(true))do out[id]=true end
    return out
end
local function compare(a,b,key)
    for k,v in pairs(a)do
        if type(v)=="table" then
            check(type(b[k])=="table",key.."."..k.." table")
            compare(v,b[k],key.."."..k)
        else eq(b[k],v,key.."."..k) end
    end
    for k in pairs(b)do check(a[k]~=nil,key.." unexpected "..k)end
end
local expected={
    [1]={framing_frame_1_blueprint=true,framing_frame_1_ammo=true,framing_frame_1_health=true,
        framing_frame_1_cam=true,framing_frame_1_keycard=true,framing_frame_1_art=true,framing_frame_1_truck=true},
    [2]={framing_frame_2_sniper=true},
    [3]={framing_frame_3_ammo=true,framing_frame_3_health=true,framing_frame_3_vent=true}
}
local triggers={
    [1]={framing_frame_1_truck={101486,103228},framing_frame_1_art={103415,103416},
        framing_frame_1_ammo={103420,103423},framing_frame_1_health={103421,103424},
        framing_frame_1_cam={103485,103484},framing_frame_1_keycard={103793,103794}},
    [2]={framing_frame_2_sniper={104335,104367}},
    [3]={framing_frame_3_vent={104873,104876},framing_frame_3_ammo={105006,105012},
        framing_frame_3_health={105010,105011}}
}
OriginalPackU2Maps={}
dofile("hooks/maps_u2/decode.lua")
core={import=noop}
CoreMissionScriptElement={MissionScriptElement=class()}
function CoreMissionScriptElement.MissionScriptElement:init(e)self._id=e.id;self._values=e.values end
function CoreMissionScriptElement.MissionScriptElement:on_executed(instigator)
    executions[self._id]=(executions[self._id] or 0)+1
    local day=tonumber(level:match("_(%d)$"))
    local next_id=triggers[day][self._values.id][2]
    eq(self._values.on_executed[1].id,next_id,"native downstream mission link")
end
dofile(game.."/lib/managers/mission/elementassettrigger.lua")
local function make_day(day)
    level="framing_frame_"..day
    local m=MissionAssetsManager:new()
    managers.assets=m
    local map=OriginalPackU2Maps.decode("assets/maps_u2/e_framing_frame_stage_"..day..".u2d","narratives/e_framing_frame/stage_"..day)
    for path,missions in pairs(map)do
        if path~="mission.mission" and path:match("%.mission$") then
            for _,script in pairs(missions)do
                for _,el in ipairs(script.elements or {})do
                    if el.class=="ElementAssetTrigger" and triggers[day][el.values.id] then
                        eq(el.id,triggers[day][el.values.id][1],"original trigger")
                        ElementAssetTrigger:new(el):on_script_activated()
                    end
                end
            end
        end
    end
    return m
end
for day=1,3 do
    local m=make_day(day)
    local vis=visible(m)
    local n=0
    for id in pairs(expected[day])do
        check(vis[id],"original asset visible "..id)
        n=n+1
        if day~=2 then compare(historical[id],tweak_data.assets[id],id) end
    end
    eq(table.size(vis),n+1,"original assets + active risk card")
    check(vis.risk_death_squad,"active U2 risk")
    check(not pp:has_current_level_preplanning(),"planning disabled on historical stage")
    eq(pp:is_type_disabled("ammo_bag"),true,"native planning type suppressed")
    local can,reason=pp:can_reserve_mission_element("ammo_bag")
    eq(can,false);eq(reason,3)
    eq(pp:execute_reserved_mission_elements(),false,"native plan not executed")
    eq(m:unlock_asset("safe_escape"),false,"later assets rejected")
    local before=spent
    if day==1 then
        eq(m:get_asset_unlocked_by_id("framing_frame_1_blueprint"),true,"free blueprint")
        eq(m:unlock_asset("framing_frame_1_blueprint"),false)
        eq(m:get_asset_can_unlock_by_id("framing_frame_1_keycard"),false,"keycard skill lock")
        eq(m:unlock_asset("framing_frame_1_keycard"),false)
        eq(spent,before,"no charge for invalid purchase")
        upgrades=true
        eq(m:get_asset_can_unlock_by_id("framing_frame_1_keycard"),true)
        afford=false
        eq(m:unlock_asset("framing_frame_1_keycard"),false)
        eq(spent,before)
        afford=true
    end
    local expected_spend=0
    for id,row in pairs(triggers[day])do
        check(m._triggers.asset[row[1]] and m._triggers.asset[row[1]].id==id,"registered actual mission trigger "..id)
        expected_spend=expected_spend+tweak_data.assets[id].money_lock
        m:unlock_asset(id,true)
        eq(m:get_asset_unlocked_by_id(id),true,"native purchase "..id)
        eq(m:unlock_asset(id),false,"duplicate purchase rejected "..id)
        eq(executions[row[1]],nil,"not executed before mission start")
    end
    eq(spent-before,expected_spend,"exact legacy costs")
    m:check_triggers("asset")
    m:check_triggers("asset")
    for id,row in pairs(triggers[day])do
        eq(executions[row[1]],1,"actual trigger runs once "..id)
        eq(m:get_asset_triggered_by_id(id),true)
    end
    requests={}
    m:init_finalize()
    local seen={}
    eq(#requests,n+1,"unique textures requested")
    for _,request in ipairs(requests)do
        check(not seen[request[1]],"texture not shared across cards")
        seen[request[1]]=true
        request[2](Idstring(request[1]))
    end
    for id in pairs(expected[day])do
        check(m:get_asset_texture(id)~=nil,"actual native card texture resolved")
    end
end
eq(tweak_data.assets.framing_frame_2_sniper,native_day2,"native shared Born definition untouched")
check(table.contains(native_day2.stages,"born"),"Born sniper retained")
check(localizations.menu_asset_framing_frame_art~=nil,"missing labels supplied")
eq(localizations.menu_asset_framing_frame_truck,nil,"existing native string retained")

-- Standalone gallery and Biker stay native; bank now uses U2 assets.
for _,id in ipairs({"gallery","branchbank","born"})do
    level=id
    local m=MissionAssetsManager:new()
    local vis=visible(m)
    for old_id in pairs(OriginalPackU2FramingAssets.definitions)do
        check(not vis[old_id],"no Framing assets leaked to "..id)
    end
    if id=="born" then check(vis.framing_frame_2_sniper,"native biker sniper preserved")
    elseif id=="branchbank" then check(not pp:has_current_level_preplanning() and vis.branchbank_ammo,"old bank has authored assets, not preplanning")
    else check(pp:has_current_level_preplanning(),"native planning retained for "..id)end
end

-- Initial assets are created before WorldHolder. Failed map conversion must
-- replace the classic cards with native ones before any texture request.
local fallback=make_day(1)
eq(fallback._op_u2_classic_active,"framing_frame_1")
OriginalPackU2FramingFallback="framing_frame_1"
requests={}
fallback:init_finalize()
eq(fallback._op_u2_classic_active,nil,"native fallback recorded")
check(pp:has_current_level_preplanning(),"native planning restored after fallback")
local vis=visible(fallback)
for id in pairs(expected[1])do check(not vis[id],"fallback hides old cards "..id)end
eq(fallback:unlock_asset("framing_frame_1_cam"),false)
local native_point={value=function()return{"ammo_bag"}end}
pp:register_element(native_point)
eq(pp._mission_elements_by_type.ammo_bag[1],native_point,"native planning elements register after fallback")
OriginalPackU2FramingFallback=nil

-- If texture registration failed, never offer a card with no DB resource.
local missing_path=OriginalPackU2ClassicAssets.definitions.framing_frame_1_truck.texture
missing[missing_path]=true
local absent=MissionAssetsManager:new()
check(not visible(absent).framing_frame_1_truck,"unavailable card hidden")
eq(absent:unlock_asset("framing_frame_1_truck"),false)
missing[missing_path]=nil

-- Client sync uses the old card definitions and hides stale native rows.
host=false
local client=MissionAssetsManager:new()
local snap={MissionAssetsManager={assets={{id="framing_frame_1_cam",show=true,can_unlock=true,unlocked=false},
    {id="safe_escape",show=true,unlocked=true},{id="grenade_crate",show=true}}}}
requests={}
client:sync_load(snap)
eq(#client._global.assets,2,"grenade removed, unrelated slots stable")
eq(client._global.assets[2].show,false,"stale native card hidden")
eq(#requests,1,"only historical client texture requested")
eq(requests[1][1],tweak_data.assets.framing_frame_1_cam.texture)
check(#errors==0,"no native asset errors: "..table.concat(errors,";"))
print("PASS: "..count.." Framing Frame legacy asset checks against actual U2 + 250.1 Lua and all historical mission asset triggers")
