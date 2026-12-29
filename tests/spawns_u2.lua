-- Run from the Original Pack mod root (Lua/texlua).
local function read(path)
 local f=assert(io.open(path,"rb"));local s=f:read("*a");f:close();return s
end
local tweak_code=read("hooks/spawns_u2/groupaitweakdata.lua")
local runtime_code=read("hooks/spawns_u2/groupaistatebesiege.lua")

local function eq(a,b,msg) assert(a==b,tostring(a).." ~= "..tostring(b).." "..(msg or "")) end
local count=0
local function test(name,f) f();count=count+1;print("PASS "..name) end
local function clone(v)
 if type(v)~="table" then return v end
 local r={};for k,x in pairs(v)do r[k]=clone(x)end;return r
end
deep_clone=clone
Global={game_settings={difficulty="normal",level_id="test"}}
IS_CONSOLE=false
Idstring=function(s)return s end
DB={has=function()return true end}
math.clamp=function(x,a,b)return math.max(a,math.min(b,x))end
math.lerp=function(a,b,t)return a+(b-a)*t end
mvector3={distance_sq=function()return 0 end}
alive=function(x)return x~=nil end
Hooks={PostHook=function(self,cls,method,id,f)local before=cls[method];cls[method]=function(obj,...)before(obj,...);f(obj,...)end end}
local categories={"CS_cop_C45_R870","CS_swat_MP5","CS_heavy_M4","CS_cop_stealth_MP5","CS_swat_R870","CS_shield","CS_heavy_M4_w","CS_tazer","FBI_tank","FBI_suit_C45_M4","FBI_suit_M4_MP5","FBI_swat_M4","FBI_heavy_G36","FBI_suit_stealth_MP5","FBI_swat_R870","FBI_shield","FBI_heavy_G36_w"}
GroupAITweakData={init=function(self)
 self.enemy_spawn_groups={tac_swat_rifle_flank={amount={99,99}},tac_shield_wall={amount={99,99}},tac_bull_rush={amount={99,99}},tac_tazer_charge={amount={99,99}},scripted_custom={amount={99,99}},marshal_squad={amount={99,99}},Phalanx={amount={99,99}}}
 self.unit_categories={};for _,id in ipairs(categories)do self.unit_categories[id]={unit_types={america={"native"},russia={"russian"},federales={"federal"}},access={walk=true,acrobatic=true}}end
 self.special_unit_spawn_limits={tank=3,medic=3,taser=2,shield=8}
 local function modern()
  return {assault={groups={tac_swat_rifle_flank={1,1,1},scripted_custom={1,1,1}},force={99,99,99}},reenforce={groups={scripted_custom={1,1,1}}},recon={groups={tac_swat_rifle_flank={1,1,1}}},regroup={}}
 end
 self.besiege=modern();self.street=modern();self.safehouse=modern()
end}
assert((loadstring or load)(tweak_code))()
local index=2; local td={levels={test={}},difficulty_to_index=function()return index end}
local function make(i,level)index=i;td.levels.test=level or {};local a=setmetatable({},{__index=GroupAITweakData});a:init(td);return a end
local ai=make(2)
test("U2 PC normal force, pool, timings and group weights",function()
 local a=ai.besiege.assault
 eq(a.force[2],5);eq(a.force[3],7);eq(a.force_pool[2],20);eq(a.force_pool[3],50);eq(a.delay[1],80);eq(a.sustain_duration_min[2],80);eq(a.sustain_duration_max[3],120);eq(a.build_duration,35);eq(a.fade_duration,5);eq(a.groups.u2_CS_swats[2],1)
 eq(a.groups.u2_CS_shields[3],0.1);eq(ai.besiege.recon.groups.u2_CS_stealth_a[1],1)
end)
test("U2 historical hard, overkill and 145+ weights/curves",function()
 local a=make(3).besiege.assault;eq(a.groups.u2_CS_tazers[3],0.2);eq(a.delay[3],20);eq(a.force_balance_mul[1],1.5)
 a=make(4).besiege.assault;eq(a.groups.u2_FBI_swats[3],0.25);eq(a.force_pool_balance_mul[1],1.6)
 a=make(5).besiege.assault;eq(a.groups.u2_FBI_tanks[3],0.1);eq(a.force_pool_balance_mul[4],2.6);eq(make(8).besiege.assault.delay[3],15)
end)
test("difficulty and mode reinitialization refreshes legacy waves on the same object",function()
 local a=make(2);local original=a._u2_wave_groups
 index=5;a:init(td)
 assert(a._u2_wave_groups~=original)
 eq(a.besiege.assault.groups.u2_FBI_tanks[3],0.1)
 td.levels.test={group_ai_state="skirmish"};a:init(td)
 eq(a._u2_wave_groups,nil);eq(a._u2_special_limits,nil);eq(a.besiege.assault.force[1],99)
 td.levels.test={};index=2;a:init(td)
 eq(a.besiege.assault.groups.u2_CS_swats[2],1)
end)
test("exact U2 template sizes/special unit selection, no later types",function()
 eq(ai.enemy_spawn_groups.u2_CS_swats.amount[1],3);eq(ai.enemy_spawn_groups.u2_CS_swats.amount[2],4)
 eq(ai.enemy_spawn_groups.u2_CS_tazers.spawn[1].amount_min,2);eq(ai.enemy_spawn_groups.u2_CS_tanks.amount[1],1)
 eq(ai.enemy_spawn_groups.u2_FBI_tanks.amount[2],2)
 for id,entry in pairs(ai.enemy_spawn_groups)do if id:sub(1,3)=="u2_" then
  for _,u in ipairs(entry.spawn)do assert(ai.unit_categories[u.unit],u.unit);assert(not u.unit:find("medic") and not u.unit:find("spooc"),u.unit) end
 end end
end)
test("original role pools verified, modern faction assets and custom group definitions preserved",function()
 eq(ai.unit_categories.u2_CS_cop_C45_R870.unit_types.america[2],"units/payday2/characters/ene_cop_2/ene_cop_2")
 eq(ai.unit_categories.u2_FBI_tank.unit_types.russia[1],"russian")
 eq(ai.unit_categories.CS_cop_C45_R870.unit_types.america[1],"native")
 eq(ai.enemy_spawn_groups.marshal_squad.amount[1],99);eq(ai.safehouse.assault.force[1],99);eq(ai.street.assault.force[2],5)
 eq(make(2,{group_ai_state="skirmish"})._u2_wave_groups,nil)
end)
local spawned,phalanx,timed,original_called
GroupAIStateBesiege={}
local function native_choose(self,best,group,types,allowed,weight)
 original_called=true;local total=0
 for _,id in ipairs(types or {})do if allowed[id] then
  local v=allowed[id][2]*weight
  best[#best+1]={group=group,group_type=id,wght=v};total=total+v
 end end
 return total
end
GroupAIStateBesiege._choose_best_groups=native_choose
GroupAIStateBesiege._choose_best_group=function(self,best,total)
 local g=best[1];if g then self._spawn_group_timers[g.group.mission_element:id()]=100;return g.group,g.group_type end
end
GroupAIStateBesiege.force_spawn_group=function(self,g,types)
 local b={};self:_choose_best_groups(b,g,types,self._tweak_data.assault.groups,1);return b[1] and b[1].group_type
end
GroupAIStateBesiege.get_force_spawn_group=GroupAIStateBesiege.force_spawn_group
GroupAIStateBesiege._get_balancing_multiplier=function(self,values)return values[4]end
GroupAIStateBesiege._spawn_in_group=function(self,g,id,obj,task)
 spawned=self._groupai_tweak_data.special_unit_spawn_limits.tank;g.spawn_pts[1].delay_t=100;return true
end
GroupAIStateBesiege._upd_assault_task=function()error("unexpected native assault")end
GroupAIStateBesiege._create_objective_from_group_objective=function(g)
 return {type="defend_area",area=g.area,nav_seg=g.nav_seg or g.area.pos_nav_seg,grp_objective=g}
end
GroupAIStateBesiege.clone_objective=function(g)
 local copy={};for k,v in pairs(g)do copy[k]=v end;return copy
end
-- Model the native 250.1 objective-selection contract, including its
-- unguarded element lookup. Test invokes the same queued-dispatch entry point.
GroupAIStateBesiege._perform_group_spawning=function(self,task)
 local unit=task.spawn_group.spawn_pts[1].mission_element:produce({})
 local objective
 if task.objective then objective=self.clone_objective(task.objective)
 else objective=task.group.objective.element:get_random_SO(unit) end
 self._test_native_objective=objective
end
GroupAIStateBesiege._upd_group_spawning=function(self,use_last)
 local task=self._spawning_groups[use_last and #self._spawning_groups or 1]
 if task then self:_perform_group_spawning(task,nil,use_last) end
end
GroupAIStateBesiege._check_spawn_phalanx=function()phalanx=true end
GroupAIStateBesiege._check_spawn_timed_groups=function()timed=true end
assert((loadstring or load)(runtime_code))()
ai=make(2)
local function mgr(a)
 return setmetatable({_groupai_tweak_data=a,_tweak_data=a.besiege,_spawn_group_timers={},_get_difficulty_dependent_value=function(self,v)return v[2] end,
  all_player_criminals=function()return {{},{status="dead"}} end},{__index=GroupAIStateBesiege})
end
local g={mission_element={id=function()return 1 end},spawn_pts={{delay_t=7}},interval=2}
test("ambient selection maps multiple modern regular tags once to U2 groups",function()
 local m=mgr(ai);local b={};local w=m:_choose_best_groups(b,g,{"tac_swat_rifle","tac_swat_shotgun_flank"},ai.besiege.assault.groups,1)
 eq(w,1);eq(#b,1);eq(b[1].group_type,"u2_CS_swats");local _,kind=m:_choose_best_group(b,w);eq(kind,"u2_CS_swats");eq(m._spawn_group_timers[1],nil)
end)
test("explicit native scripted and custom spawn points retain current group",function()
 local m=mgr(ai);eq(m:force_spawn_group(g,{"tac_swat_rifle_flank"}),"tac_swat_rifle_flank")
 eq(m._u2_forced_spawn,nil);local b={};eq(m:_choose_best_groups(b,g,{"scripted_custom"},ai.besiege.assault.groups,1),1);eq(b[1].group_type,"scripted_custom")
end)
test("special ambient selection honors original pool and map eligibility",function()
 local hard=make(5);local m=mgr(hard);local b={};eq(m:_choose_best_groups(b,g,{"tac_bull_rush"},hard.besiege.assault.groups,1),0.1);eq(#b,1);eq(b[1].group_type,"u2_FBI_tanks")
end)
test("special limits apply only during U2 spawned groups; native restored",function()
 local m=mgr(ai);m:_spawn_in_group(g,"u2_CS_swats",{},{});eq(spawned,2);eq(ai.special_unit_spawn_limits.tank,3);eq(g.spawn_pts[1].delay_t,7)
 m:_spawn_in_group(g,"tac_swat_rifle_flank",{},{});eq(spawned,3)
end)
test("U2 wave human-only player scaling, modern timed groups and captain suppressed only in legacy modes",function()
 local m=mgr(ai);eq(m:_get_balancing_multiplier(ai.besiege.assault.force_balance_mul),1)
 m:_check_spawn_phalanx();m:_check_spawn_timed_groups();eq(phalanx,nil);eq(timed,nil)
 m._tweak_data=ai.safehouse;m:_check_spawn_phalanx();m:_check_spawn_timed_groups();eq(phalanx,true);eq(timed,true)
end)
test("old fade thresholds and modern mission end event",function()
 local m=mgr(ai);m._task_data={assault={active=true,phase="fade",phase_end_t=5,force=0,force_spawned=0,target_areas={{pos={}}}}}
 m._t=1;m._drama_data={amount=0};m._groups={};m._player_criminals={};m._assign_recon_groups_to_retire=function()end
 local retreat,end_event,regroup=false,false,false
 m._count_police_force=function()return 8 end;m._police_announce_retreat=function()retreat=true end;m._count_criminals_engaged_force=function(_,n)eq(n,4);return 3 end
 m.is_area_safe_assault=function()return false end;m.detonate_queued_smoke_grenades=function()end;m._assign_enemy_groups_to_assault=function()end
 m._task_data.assault.use_smoke_timer=100;m._begin_regroup_task=function()regroup=true end
 tweak_data={drama={assault_fade_end=0.5,low=0}}
 managers={mission={call_global_event=function(_,k)eq(k,"end_assault");end_event=true end}}
 m:_upd_assault_task();eq(retreat,false)
 m._count_police_force=function()return 6 end;m:_upd_assault_task();eq(retreat,true)
 m._t=5.1;m:_upd_assault_task();eq(m._task_data.assault.active,nil);eq(end_event,true);eq(regroup,true)
end)
test("missing optional category and unknown faction cannot crash an ambient spawn",function()
 local m=mgr(ai);m._t=1;m._groups={};m._spawning_groups={}
 tweak_data={levels={get_ai_group_type=function()return "unknown" end}}
 local spawned_name
 managers={modifiers={modify_value=function(_,_,name)spawned_name=name;return name end}}
 local group={id=42,size=0,objective={type="assault_area",area={pos_nav_seg=1}}};m._groups[group.id]=group
 local mission_element={enabled=function()return true end,produce=function()return nil end}
 local task={spawn_group_type="u2_CS_swats",spawn_group={spawn_pts={{accessibility="any",mission_element=mission_element,delay_t=0}}},group=group,
 units_remaining={missing_category={amount=1,spawn_entry={}},u2_CS_swat_MP5={amount=1,spawn_entry={}}}}
 m._spawning_groups[1]=task
 GroupAIStateBesiege._MAX_SIMULTANEOUS_SPAWNS=3
 m:_perform_group_spawning(task,false,false)
 eq(task.units_remaining.missing_category.amount,0);eq(task.units_remaining.u2_CS_swat_MP5.amount,0)
 eq(spawned_name,"units/payday2/characters/ene_swat_1/ene_swat_1")
end)
local function queued(id,group_type,objective)
 local m=mgr(ai);m._t=2;m._groups={};m._spawning_groups={}
 local group={id=id,size=0,objective=objective};m._groups[id]=group
 local brain={set_spawn_entry=function()end,is_available_for_assignment=function()return true end,
  set_objective=function(_,o)m._test_assigned=o end}
 local unit={key=function()return 7 end,brain=function()return brain end,set_slot=function()m._test_removed=true end}
 m._test_unit=unit;m._police={[7]={}}
 m.set_enemy_assigned=function(_,area,key)eq(key,7)end
 m._add_group_member=function(_,g)g.size=g.size+1 end
 local element={enabled=function()return true end,produce=function()return unit end}
 local task={objective=false,spawn_group_type=group_type,spawn_group={spawn_pts={{accessibility="any",mission_element=element,delay_t=0,interval=1}}},
  group=group,units_remaining={u2_CS_swat_MP5={amount=1,spawn_entry={}}}}
 m._spawning_groups[1]=task
 tweak_data={levels={get_ai_group_type=function()return "america" end}}
 managers={modifiers={modify_value=function(_,_,name)return name end}}
 return m,task
end
test("native queued SO reassigned to retire gets current area objective",function()
 local old={element={get_random_SO=function()error("stale SO used")end}}
 local m,task=queued(43,"scripted_custom",old)
 local retire={type="retire",area={pos_nav_seg=31}};task.group.objective=retire
 m:_upd_group_spawning()
 local assigned=m._test_assigned or m._test_native_objective
 eq(assigned.grp_objective,retire);eq(assigned.nav_seg,31)
end)
test("legacy queued SO reassigned to assault spawns unit with current objective",function()
 local m,task=queued(44,"u2_CS_swats",{element={get_random_SO=function()error("stale SO used")end}})
 local assault={type="assault_area",area={pos_nav_seg=12}};task.group.objective=assault
 m:_upd_group_spawning()
 eq(m._test_assigned.grp_objective,assault);eq(task.group.has_spawned,true);eq(#m._spawning_groups,0)
end)
test("mission-authored SO objective remains per-unit for native and U2",function()
 for _,kind in ipairs({"scripted_custom","u2_CS_swats"})do
  local calls=0
  local objective={type="act",area={pos_nav_seg=9}}
  local group_objective={element={get_random_SO=function(_,unit)assert(unit);calls=calls+1;return objective end}}
  local m,task=queued(45,kind,group_objective)
  m:_upd_group_spawning()
  eq(calls,1);eq(task.objective,false)
  eq(m._test_native_objective or m._test_assigned,objective)
 end
end)
test("unrecoverable objective cancels only the selected queue item",function()
 local m,task=queued(46,"scripted_custom",{})
 local other={};table.insert(m._spawning_groups,1,other)
 m:_upd_group_spawning(true)
 eq(#m._spawning_groups,1);eq(m._spawning_groups[1],other)
 eq(task.group.has_spawned,true);eq(m._groups[46],nil);eq(m._test_native_objective,nil)
end)
test("produce changes valid SO to normal objective before per-unit lookup (both pools)",function()
 for _,kind in ipairs({"scripted_custom","u2_CS_swats"})do
  local m,task=queued(47,kind,{element={get_random_SO=function()error("old SO")end}})
  local new_objective={type="assault_area",area={pos_nav_seg=33}}
  task.spawn_group.spawn_pts[1].mission_element.produce=function()
   task.group.objective=new_objective
   return m._test_unit
  end
  m:_upd_group_spawning()
  eq(m._test_assigned.grp_objective,new_objective);eq(m._test_assigned.nav_seg,33)
  eq(task.group.has_spawned,true);eq(#m._spawning_groups,0)
 end
end)
test("SO selection itself reassigns group without using stale SO",function()
 for _,kind in ipairs({"scripted_custom","u2_CS_swats"})do
  local m,task=queued(48,kind,{element={}})
  local new_objective={type="retire",area={pos_nav_seg=44}}
  task.group.objective.element.get_random_SO=function()
   task.group.objective=new_objective
   return {type="act",area={pos_nav_seg=1}}
  end
  m:_upd_group_spawning()
  eq(m._test_assigned.grp_objective,new_objective);eq(m._test_assigned.nav_seg,44)
 end
end)
test("callback clears objective; produced orphan removed and other task stays queued",function()
 local m,task=queued(49,"scripted_custom",{element={get_random_SO=function()error("old SO")end}})
 local other={}
 task.spawn_group.spawn_pts[1].mission_element.produce=function()
  task.group.objective=nil
  table.insert(m._spawning_groups,1,other)
  return m._test_unit
 end
 m:_upd_group_spawning()
 eq(m._test_removed,true);eq(m._test_assigned,nil)
 eq(#m._spawning_groups,1);eq(m._spawning_groups[1],other)
end)
test("modern spawn scheduling keeps native two-pass per-type ceiling",function()
 local m,task=queued(50,"scripted_custom",{type="assault_area",area={pos_nav_seg=1}})
 local calls=0;task.spawn_group.spawn_pts[1].interval=0
 task.units_remaining={CS_swat_MP5={amount=3,spawn_entry={}}};ai.unit_categories.CS_swat_MP5.access.acrobatic=false
 task.spawn_group.spawn_pts[1].mission_element.produce=function()calls=calls+1;return m._test_unit end
 -- two independently accessible points allow two native attempts in this tick
 local point=task.spawn_group.spawn_pts[1]
 local second={accessibility="any",mission_element=point.mission_element,delay_t=0,interval=0}
 local third={accessibility="any",mission_element=point.mission_element,delay_t=0,interval=0}
 table.insert(task.spawn_group.spawn_pts,second);table.insert(task.spawn_group.spawn_pts,third)
 m:_upd_group_spawning()
 eq(calls,2);eq(task.units_remaining.CS_swat_MP5.amount,1);eq(#m._spawning_groups,1)
end)
test("vent/hatch point is skipped before produce, next eligible point completes actual group queue",function()
 ModPath="./"
 local idstrings={}
function Idstring(s)
 if type(s)=="table" then return s end
 if not idstrings[s] then idstrings[s]={key=function()return s end} end
 return idstrings[s]
end
 CopActionAct={_act_redirects={enemy_spawn={"e_sp_clk_up_manhole"}}}
 ElementSpawnEnemyDummy={
  init=function()end, value=function()end, enabled=function(self)return self._values.enabled end,
  produce=function()error("blocked spawn reached native produce")end,on_executed=function()end
 }
 dofile("hooks/no_cloakers/elementspawnenemydummy.lua")
 local bad=setmetatable({_values={enabled=true,spawn_action=1}},{__index=ElementSpawnEnemyDummy})
 for _,kind in ipairs({"scripted_custom","u2_CS_swats"})do
  local m,task=queued(51,kind,{type="assault_area",area={pos_nav_seg=1}})
  table.insert(task.spawn_group.spawn_pts,1,{accessibility="any",mission_element=bad,delay_t=0,interval=1})
  m:_upd_group_spawning()
  assert(m._test_assigned)
  eq(task.group.has_spawned,true);eq(#m._spawning_groups,0)
 end
 local m,task=queued(52,"u2_CS_swats",{type="assault_area",area={pos_nav_seg=1}})
 task.spawn_group.spawn_pts[1].mission_element=bad
 m:_upd_group_spawning()
 eq(m._test_assigned,nil);eq(task.group.has_spawned,true);eq(m._groups[52],nil);eq(#m._spawning_groups,0)
end)
print(count.." U2 spawn and wave regression checks passed")
