-- Uses pinned U2 and 250.1 native TweakData/MissionAssetsManager.
-- Run: texlua tests/classic_assets_u2.lua <250.1-root> <U2-root>
local game,old=assert(arg[1]),assert(arg[2])
ModPath="./"
loadstring=loadstring or load
local n=0
local function ck(v,msg)n=n+1;assert(v,msg)end
local function equal(a,b,path)
    if type(a)~="table" then ck(a==b,path.." got "..tostring(b)..", expected "..tostring(a));return end
    ck(type(b)=="table",path.." not table")
    for k,v in pairs(a)do equal(v,b[k],path.."."..tostring(k))end
    for k in pairs(b)do ck(a[k]~=nil,path.." extra "..tostring(k))end
end
function class(base)
    local c={};c.__index=c;c.super=base
    function c:new(...)local o=setmetatable({},c);if o.init then o:init(...)end;return o end
    return setmetatable(c,{__index=base})
end
function table.contains(t,v)for _,x in pairs(t or {})do if x==v then return true end end return false end
function table.size(t)local n=0;for _ in pairs(t)do n=n+1 end;return n end
function callback(o,_,f)return function(...)return o[f](o,...)end end
local ids={}
Idstring=function(s) if not ids[s] then ids[s]={key=function()return s end} end;return ids[s] end
Vector3=function(...)return {...}end;Rotation=Vector3
local function noop()end
local host=true
local level,risk="branchbank",0
local job_value=false
local has_upgrade=true
local cost=0
local requested={}
local peer={id=function()return 1 end}
local session={local_peer=function()return peer end,send_to_peers_synched=noop,send_to_host=noop}
Network={is_server=function()return host end}
Global={game_settings={single_player=false}}
Application={error=function(_,...)error(table.concat({...}," "))end,debug=noop}
game_state_machine={current_state_name=function()return "ingame_waiting_for_players" end,current_state=function()return {}end}
DB={has=function()return true end}
managers={
 job={current_level_id=function()return level end,current_difficulty_stars=function()return risk end},
 player={has_category_upgrade=function()return has_upgrade end},
 mission={get_job_value=function()return job_value end,get_saved_job_value=function()return job_value end,
  set_job_value=noop,set_saved_job_value=noop},
 dlc={is_dlc_unlocked=function()return true end},
 achievment={exists=function()return true end,get_info=function()return {awarded=true}end},
 money={on_buy_mission_asset=function(_,id)local c=tweak_data.assets[id].money_lock;cost=cost+c;return c end,can_afford_mission_asset=function()return true end},
 network={session=function()return session end},
 platform={presence=function()return "Lobby"end},
 menu_component={request_texture=function(_,path)requested[#requested+1]=path;return #requested end,unretrieve_texture=noop,unlock_asset_mission_briefing_gui=noop}
}
tweak_data={get_value=function(_,a,b,c) return 1000+(type(c)=="number" and c or 1) end}
dofile(old.."/lib/tweak_data/assetstweakdata.lua")
local historic=AssetsTweakData:new(tweak_data)
-- Compare the actual original mission asset manager's runtime states, rather
-- than relying solely on our own reconstruction/test of the row fields.
dofile(old.."/lib/managers/missionassetsmanager.lua")
local HistoricManager=MissionAssetsManager
MissionAssetsManager=nil
AssetsTweakData=nil
dofile(game.."/lib/tweak_data/assetstweakdata.lua")
tweak_data.assets=AssetsTweakData:new(tweak_data)
local current_textures={}
for _,row in pairs(tweak_data.assets) do if type(row)=="table" and row.texture then current_textures[row.texture]=true end end
dofile("hooks/mission_assets/framing_texture_manifest.lua")
local supplied_textures={}
for _,entry in ipairs(OriginalPackU2FramingTextureManifest)do supplied_textures[entry[1]]=true end
local ordinary=tweak_data.assets.sniper_spot_rats1
local born=tweak_data.assets.framing_frame_2_sniper
dofile(game.."/lib/managers/missionassetsmanager.lua")
dofile("hooks/mission_assets/missionassetsmanager.lua")
local H=OriginalPackU2ClassicAssets
local function visible(m)local s={};for _,id in ipairs(m:get_all_asset_ids(true))do s[id]=true end;return s end
local function card(id,show,unlocked)return {id=id,show=show,unlocked=unlocked,can_unlock=true}end
local function clone(row)
    if type(row)~="table" then return row end
    local out={};for k,v in pairs(row)do out[k]=clone(v)end;return out
end
deep_clone=clone
dofile(old.."/lib/tweak_data/narrativetweakdata.lua")
local narrative=NarrativeTweakData:new()
local historical_levels={}
local contracts=0
for _,id in ipairs(narrative._jobs_index) do
 contracts=contracts+1
 for _,stage in ipairs(narrative.jobs[id].chain) do
  historical_levels[stage.level_id]=true
  ck(H.cards[stage.level_id]~=nil,id.." lacks asset stage "..stage.level_id)
 end
end
ck(contracts==18,"18 actually released original contract/job variants")
local historic_levels_source=assert(io.open(old.."/lib/tweak_data/levelstweakdata.lua")):read("*a")
local escape_index=assert(historic_levels_source:match("self%.escape_levels = %b{}"))
local escapes=0
for id in escape_index:gmatch('"([^"]+)"') do
 escapes=escapes+1
 historical_levels[id]=true
 ck(H.cards[id]~=nil and next(H.cards[id])==nil,"original escape has no purchase assets: "..id)
end
ck(escapes==6,"five escape worlds including both overpass variants")
local count=0
for id,row in pairs(H.definitions)do count=count+1;local r=historic[id];ck(r~=nil,id);for k,v in pairs(row)do if k~="money_lock" then equal(v,r[k],id.."."..k)else ck(tweak_data:get_value("money_manager","mission_asset_cost_small",v)==r[k],id.." cost")end end end
ck(count==59,"exact playable U2 count")
for id,row in pairs(H.definitions)do
 ck(current_textures[row.texture] or supplied_textures[row.texture],id.." has neither native nor supplied original texture path")
end
local aliases={watchdogs_1_night="watchdogs_1",watchdogs_2_day="watchdogs_2",welcome_to_the_jungle_1_night="welcome_to_the_jungle_1"}
local function lock_states(m)
 local result={}
 for _,row in ipairs(m._global.assets or {})do
  result[row.id]={unlocked=not not row.unlocked,show=not not row.show,
   can_unlock=not not row.can_unlock,no_mystery=not not row.no_mystery}
 end
 return result
end
local stages=0
for stage,cards in pairs(H.cards)do
 stage=tostring(stage);level=stage;stages=stages+1
 ck(historical_levels[aliases[stage] or stage],stage.." not in the released U2 jobs or escapes")
 for _,j in ipairs({false,true})do
  job_value=j
  for _,upgrade in ipairs({false,true})do
   has_upgrade=upgrade
   for r=0,3 do
   risk=r
   local native_data=tweak_data.assets
   tweak_data.assets=historic
   level=aliases[stage] or stage
   local old_manager=HistoricManager:new()
   tweak_data.assets=native_data
   level=stage
   local m=MissionAssetsManager:new()
   local expected_state=lock_states(old_manager)
   equal(expected_state,lock_states(m),stage.." original manager lock states")
   for _,record in ipairs(old_manager._global.assets)do
    ck(not not m:get_asset_can_unlock_by_id(record.id)==not not record.can_unlock,stage.."/"..record.id.." purchase lock")
   end
   -- Network setup uses the same historical definitions, so ensure the real
   -- native snapshot/texture loader keeps all visible and locked cards.
   host=false
   local client=MissionAssetsManager:new()
   local snapshot={};m:sync_save(snapshot)
   requested={}
   client:sync_load(clone(snapshot))
   equal(expected_state,lock_states(client),stage.." client lock states")
   host=true
   local shown=visible(m)
   local want={}
   for id,row in pairs(historic)do if row.risk_lock==r or type(row.stages)=="table" and table.contains(row.stages,aliases[stage] or stage) then
    if not row.job_lock or j or row.visible_if_locked then want[id]=true end
    local actual=tweak_data.assets[id]
    local expected={};for k,v in pairs(row)do expected[k]=v end
    if aliases[stage] and type(row.stages)=="table" then expected.stages={stage} end
    equal(expected,actual,stage.."/"..id)
   end end
   equal(want,shown,stage.." visible risk "..r)
   ck(not shown.gage_assignment and not shown.grenade_crate,"always excluded")
   end
  end
 end
end
has_upgrade=true
ck(stages==28,"19 original stages + 3 native variants + 6 original escapes")
-- Original trigger compatibility matches actual bundled historical maps:
OriginalPackU2Maps={}
dofile("hooks/maps_u2/worlds.lua");dofile("hooks/maps_u2/decode.lua")
local triggers,trigger_edges=0,0
for alias,original in pairs(aliases)do
 ck(OriginalPackU2Maps.paths[alias]==OriginalPackU2Maps.paths[original],alias.." historical world alias")
end
ck(OriginalPackU2Maps.paths.escape_overpass_night==OriginalPackU2Maps.paths.escape_overpass,"night overpass uses same historical mission")
for stage,cards in pairs(H.cards)do
 if not aliases[stage] then
  local path=OriginalPackU2Maps.paths[stage]
  local map=OriginalPackU2Maps.decode("assets/maps_u2/"..path:gsub("^narratives/",""):gsub("/","_")..".u2d",path)
  local active,element_ids,edges={},{},{}
  for k,v in pairs(map)do if k:match("%.mission$")then
   for _,script in pairs(v)do if type(script)=="table" then for _,e in ipairs(script.elements or {})do
    element_ids[e.id]=true
    if e.class=="ElementAssetTrigger" and cards[e.values.id] then
     ck(#e.values.on_executed>0 and e.values.enabled==true,stage.." missing/disabled trigger "..e.values.id)
     active[e.values.id]=true;triggers=triggers+1
     for _,link in ipairs(e.values.on_executed)do edges[#edges+1]=link.id;trigger_edges=trigger_edges+1 end
    end
   end end end
  end end
  for _,id in ipairs(edges)do ck(element_ids[id],stage.." missing asset edge target "..tostring(id))end
  -- The two Insider Info cards are paid informational cards without a
  -- world trigger in original U2. Every other paid card must have a real
  -- original ElementAssetTrigger and link to an existing mission element.
  for id in pairs(cards)do
   local def=H.definitions[id]
   if def and def.money_lock and id~="branchbank_insiderinfo" and id~="firestarter_3_insiderinfo" then
    ck(active[id],stage.." paid card lacks original trigger "..id)
   end
  end
  if stage=="branchbank" then
   for _,id in ipairs({"branchbank_ammo","branchbank_health","branchbank_cam"})do ck(active[id],id.." actual trigger")end
  end
 end
end
-- Test every native level index, including later heists and aliases.
local src=assert(io.open(game.."/lib/tweak_data/levelstweakdata.lua")):read("*a")
local idx=assert(src:match("self%._level_index = %b{}"))
local levels=0
for name in idx:gmatch('"([^"]+)"')do
 level=name;levels=levels+1
 local m=MissionAssetsManager:new();ck(not visible(m).gage_assignment,level.." courier")
end
ck(levels>100,"native levels index read")
-- Gage Vantage retrofit must also be blocked on earlier native fallback
-- and released Election Day; standalone Cook Off and Biker Heist intact.
local banned={jewelry_store="sniper_spot_jewelery",ukrainian_job="sniper_spot_jewelery",
 election_day_1="sniper_spot_election1",election_day_2="sniper_spot_election2",
 alex_1="sniper_spot_rats1",alex_3="sniper_spot_rats3",firestarter_1="sniper_spot_firestarter1"}
for stage,id in pairs(banned)do
 level=stage;OriginalPackU2ClassicFallback=stage
 local m=MissionAssetsManager:new()
 ck(not visible(m)[id],stage.." old vantage")
 local before=cost
 for _,name in ipairs({"unlock_asset","server_unlock_asset","sync_unlock_asset","get_asset_can_unlock_by_id"})do
  ck(m[name](m,id)==false,stage.." "..name);ck(m[name](m,"gage_assignment")==false,"gage "..name)
 end
 ck(cost==before,"no banned purchase charge")
 host=false;m=MissionAssetsManager:new();requested={}
 m:sync_load({MissionAssetsManager={assets={card(id,true,true),card("gage_assignment",true,true),card("risk_pd",true,true)}}})
 ck(#m._global.assets==1 and #requested==1,"no stale textures or cards")
 host=true
end
OriginalPackU2ClassicFallback=nil
for id in escape_index:gmatch('"([^"]+)"')do
 level=id
 local escaped=MissionAssetsManager:new()
 ck(visible(escaped).risk_pd or visible(escaped).risk_swat or visible(escaped).risk_fbi or visible(escaped).risk_death_squad,"old escape risk card "..id)
 ck(H.current()~=nil,"escape explicitly historical "..id)
 OriginalPackU2ClassicFallback=id
 escaped:init_finalize()
 ck(H.current()==nil and escaped._op_u2_classic_active==nil,"native fallback retained for "..id)
 OriginalPackU2ClassicFallback=nil
end
-- The tutorial Safe House was not a released contract, but its original
-- manager also had no visible assets. Native excludes all risk cards there.
level="safehouse"
local native_data=tweak_data.assets
tweak_data.assets=historic
local historical_safehouse=HistoricManager:new()
tweak_data.assets=native_data
equal(visible(historical_safehouse),visible(MissionAssetsManager:new()),"safehouse tutorial remains empty")
level="rat"
local m=MissionAssetsManager:new()
ck(visible(m).sniper_spot_rats1,"later Cook Off still offers vantage")
ck(tweak_data.assets.sniper_spot_rats1==ordinary,"same native definition retained")
level="framing_frame_2";m=MissionAssetsManager:new()
ck(visible(m).framing_frame_2_sniper,"historical hired sniper remains")
level="born";m=MissionAssetsManager:new()
ck(tweak_data.assets.framing_frame_2_sniper==born,"shared native row restored for Biker Heist")
ck(visible(m).sniper_spot_born,"later Biker Heist sniper perch")
-- Real bank preflight fallback rebuilding removes old-only cards, preserves
-- registered triggers and native map without a phantom historical purchase.
level="branchbank";m=MissionAssetsManager:new()
ck(visible(m).branchbank_ammo,"initial historical bank card")
m:add_trigger(100849,"asset","branchbank_ammo",noop)
OriginalPackU2ClassicFallback=level;m:init_finalize()
ck(not visible(m).branchbank_ammo,"fallback removes old-only card")
ck(m._triggers.asset[100849]~=nil,"trigger registry retained")
OriginalPackU2ClassicFallback=nil
m=MissionAssetsManager:new()
local before=cost;local seen=0
m:add_trigger(100849,"asset","branchbank_ammo",function()seen=seen+1 end)
m:unlock_asset("branchbank_ammo");m:unlock_asset("branchbank_ammo")
m:check_triggers("asset");m:check_triggers("asset")
ck(cost-before==historic.branchbank_ammo.money_lock and seen==1,"bank purchase triggers once")
-- Preplanning version of Vantage Point is excluded only from old heists.
ElementPrePlanning={init=function(self,types)self._values={allowed_types=types}end}
dofile("hooks/mission_assets/elementpreplanning.lua")
local pt=setmetatable({},{__index=ElementPrePlanning})
level="election_day_2"
pt:init({"sniper_spot","sniper","ammo_bag"})
equal({"sniper","ammo_bag"},pt._values.allowed_types,"old shared preplan points")
level="born"
pt:init({"sniper_spot","sniper","ammo_bag"})
equal({"sniper_spot","sniper","ammo_bag"},pt._values.allowed_types,"later shared preplan points")
local called=0
local function reserve()called=called+1;return true end
PrePlanningManager={can_reserve_mission_element=reserve,is_type_disabled=function()return false end,
    get_can_rebuy_assets=function(self)return #self._rebuy_assets.assets>0 end,
    reserve_rebuy_mission_elements=noop,sync_load=function(self,d)self.synced=d.PrePlanningManager end}
for _,name in ipairs({"reserve_mission_element","_server_reserve_mission_element","client_reserve_mission_element","execute"})do
 PrePlanningManager[name]=reserve
end
dofile("hooks/mission_assets/preplanningmanager.lua")
local pp=setmetatable({_rebuy_assets={assets={{type="sniper_spot",id=1},{type="sniper",id=2}}}},{__index=PrePlanningManager})
level="election_day_2"
ck(pp:can_reserve_mission_element("sniper_spot")==false and pp:is_type_disabled("sniper_spot"),"old preplanning veto")
for _,name in ipairs({"reserve_mission_element","_server_reserve_mission_element","client_reserve_mission_element","execute"})do
 local c=called;pp[name](pp,"sniper_spot");ck(c==called,"old reservation excluded "..name)
end
ck(pp:get_can_rebuy_assets() and #pp._rebuy_assets.assets==1,"old vantage stripped from rebuy")
pp:sync_load({PrePlanningManager={reserved_mission_elements={[1]={pack={"sniper_spot",1}},[2]={pack={"sniper",2}}}}})
ck(pp.synced.reserved_mission_elements[1]==nil and pp.synced.reserved_mission_elements[2]~=nil,"filtered old reservation only")
level="born"
ck(pp:can_reserve_mission_element("sniper_spot") and not pp:is_type_disabled("sniper_spot"),"later sniper spot kept")
print("PASS: "..n.." checks / "..stages.." historical stages / "..levels.." native levels / "..triggers.." verified historical asset triggers / "..trigger_edges.." valid target edges")
