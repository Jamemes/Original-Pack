-- Mock the native idle gate and native player suspicion gate from 250.1.
local count=0
local function test(name,fn) fn();count=count+1;print("PASS "..name) end
Vector3=function() return {} end
mvector3={}
alive=function(unit) return unit~=nil end
AIAttentionObject={REACT_SUSPICIOUS=2,REACT_COMBAT=5}
Global={game_settings={level_id="alex_2"}}
local server,whisper,disabled=true,true,false
Network={is_server=function() return server end}
local state={whisper_mode=function()return whisper end,stealth_hud_disabled=function()return disabled end}
managers={groupai={state=function()return state end},hud={set_suspicion=function(self,v)self.value=v end}}
tweak_data={levels={get_default_team_ID=function(self,id)return id end}}
local calls,native=0,0
CopLogicBase={}
CopLogicIdle={_upd_curious_reaction=function(data)
 native=native+1
 if data.action then data.action(data) end
 if data.cool and data.attention_obj.reaction==2 then return CopLogicBase._upd_suspicion(data,data.internal_data,data.attention_obj) end
end}
PlayerMovement={on_suspicion=function(self,obs,status)self.native_status=status end}
HuskPlayerMovement={}
assert(loadfile("hooks/detection/coplogicbase.lua"))()
assert(loadfile("hooks/combat/coplogicidle.lua"))()
assert(loadfile("hooks/visibility/playermovement.lua"))()
assert(loadfile("hooks/visibility/huskplayermovement.lua"))()
CopLogicBase._upd_suspicion=function(data,my_data,att) calls=calls+1;assert(data.internal_data==my_data and data.attention_obj==att);return "suspicious" end
local player={}
local function fresh()
 Global.game_settings.level_id="alex_2";server=true;whisper=true;disabled=false;calls=0;native=0
 return {cool=false,team={id="gangster"},internal_data={},attention_obj={unit=player,is_local_player=true,verified=true,reaction=2,settings={id="pl_mask_off_foe_combatant"}}}
end
test("Rats 2 non-cool gangster suspicion executes once after native idle",function()
 local data=fresh();assert(CopLogicIdle._upd_curious_reaction(data)=="suspicious");assert(calls==1 and native==1)
end)
test("native cool gangster suspicion is not duplicated",function()
 local data=fresh();data.cool=true;assert(CopLogicIdle._upd_curious_reaction(data)=="suspicious");assert(calls==1 and native==1)
end)
test("other maps, cops, masked, forced, nonplayers, clients, loud remain native",function()
 local changes={function(d)Global.game_settings.level_id="alex_1" end,function(d)d.team.id="law1" end,
 function(d)d.attention_obj.settings.id="pl_mask_on_foe_combatant" end,function(d)d.attention_obj.forced=true end,
 function(d)d.attention_obj.is_local_player=false end,function(d)server=false end,function(d)whisper=false end}
 for _,change in ipairs(changes) do local d=fresh();change(d);CopLogicIdle._upd_curious_reaction(d);assert(calls==0 and native==1) end
end)
test("native state transition does not access stale data",function()
 local data=fresh();data.action=function(d)d.internal_data={} end
 CopLogicIdle._upd_curious_reaction(data);assert(calls==0 and native==1)
end)
local function hud(d,class)
 local obs={brain=function()return {_logic_data=d}end,key=function()return 17 end,name=function()return "gangster"end}
 local mv=setmetatable({_unit=player,_calc_suspicion_ratio_and_sync=function(self,observer,status)self.synced=status;self._suspicion_ratio=status end},{__index=class})
 return mv,obs
end
test("player HUD numeric progress and detection use native sync",function()
 local d=fresh();local mv,obs=hud(d,PlayerMovement)
 mv:on_suspicion(obs,0.4);assert(mv._suspicion[17]==0.4 and mv.synced==0.4 and managers.hud.value==0.4)
 mv:on_suspicion(obs,true);assert(mv._suspicion==nil and mv.synced==true and managers.hud.value==true)
 mv:on_suspicion(obs,false);assert(mv.native_status==false)
end)
test("HUD unchanged in other map, disabled stealth HUD, unverifiable or mismatched target",function()
 local changes={function(d)Global.game_settings.level_id="alex_1" end,function(d)disabled=true end,
 function(d)d.attention_obj.verified=false end,function(d)d.attention_obj.unit={} end,function(d)server=false end}
 for _,change in ipairs(changes)do local d=fresh();change(d);local mv,obs=hud(d,PlayerMovement);mv:on_suspicion(obs,0.3);assert(mv.native_status==0.3 and not mv.synced)end
end)
test("remote player casing uses the same native peer sync",function()
 local d=fresh();d.attention_obj.is_local_player=false;d.attention_obj.is_husk_player=true
 local mv,obs=hud(d,HuskPlayerMovement);mv._feed_suspicion_to_hud=function()end
 mv:on_suspicion(obs,0.5);assert(mv.synced==0.5 and mv._suspicion[17]==0.5)
end)
print(count.." Rats day 2 suspicion checks passed")
