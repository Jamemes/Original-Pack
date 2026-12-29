-- Update 2 crew presets: preserve modern class keys and mission interfaces.
local function triple(f,s,b) return {fwd=f,strafe=s,bwd=b} end
local fast = {
 stand={walk={ntl=triple(150,120,110),hos=triple(270,215,185),cbt=triple(270,215,185)},run={hos=triple(525,315,280),cbt=triple(450,285,280)}},
 crouch={walk={hos=triple(235,180,170),cbt=triple(235,180,170)},run={hos=triple(330,280,255),cbt=triple(312,270,255)}}
}
fast.stand.run.ntl=fast.stand.run.hos
fast.crouch.walk.ntl=fast.crouch.walk.hos
fast.crouch.run.ntl=fast.crouch.run.hos
fast.panic=fast.stand
local function merge(dst,src)
 for k,v in pairs(src) do
  if type(v)=="table" and type(dst[k])=="table" then merge(dst[k],v)
  else dst[k]=type(v)=="table" and deep_clone(v) or v end
 end
 return dst
end
local function fall(r,acc,dmg,recoil,mode)
 local total=0 for _,v in ipairs(mode) do total=total+v end
 local sum=0 for i,v in ipairs(mode) do sum=sum+v; mode[i]=sum/total end
 return {r=r,acc=acc,dmg_mul=dmg,recoil=recoil,mode=mode}
end
local function rows(a,dis,spread,miss,reload,melee,range,falloff)
 falloff.normalized=true
 return {aim_delay=a,focus_delay=1,focus_dis=dis,spread=spread,miss_dis=miss,RELOAD_SPEED=reload,melee_speed=melee,melee_dmg=3,range=range,FALLOFF=falloff}
end
local pistol=rows({0,1},2000,25,20,1.5,3,{close=1000,optimal=2000,far=5000},{
 fall(300,{.7,.9},1.5,{.25,.45},{1,0,0,0}),fall(2000,{.1,.6},1,{.25,2},{1,0,0,0}),fall(10000,{0,.15},1,{2,3},{1,0,0,0})})
local rifle=rows({0,1},3000,25,10,1,2,{close=1500,optimal=2500,far=6000},{
 fall(300,{.7,.9},.5,{.25,.45},{.1,.3,4,7}),fall(2000,{.1,.6},.5,{.25,2},{2,2,5,8}),fall(10000,{0,.15},.5,{2,3},{2,1,1,.01})})
local shotgun=rows({0,.02},2000,15,10,2,2,{close=1000,optimal=2000,far=5000},{
 fall(300,{.7,.9},1.5,{2,2},{1,0,0,0}),fall(1000,{.1,.6},1,{2,2},{1,0,0,0}),fall(4000,{0,.15},.1,{2,4},{1,0,0,0})})
local mapping={is_pistol=pistol,is_revolver=pistol,is_rifle=rifle,is_smg=rifle,is_shotgun_pump=shotgun,is_shotgun_mag=shotgun,is_lmg=rifle,is_sniper=rifle}
local hurts={health_reference="current",zones={{health_limit=.4,none=.3,light=.6,moderate=.1},{health_limit=.7,none=.1,light=.7,moderate=.2},{none=.1,light=.5,moderate=.3,heavy=.1}}}
local factories={russian="wpn_fps_ass_akm_npc",american="wpn_fps_ass_akm_npc",german="wpn_fps_smg_mp5_npc",spanish="wpn_fps_ass_m4_npc"}
local function apply(self,regen,away)
 local p=self.presets
 if not p or not p.gang_member_damage then return end
 local d=p.gang_member_damage
 d.HEALTH_INIT=75
 d.BLEED_OUT_HEALTH_INIT=10
 d.MIN_DAMAGE_INTERVAL=0
 d.REGENERATE_TIME=regen
 d.REGENERATE_TIME_AWAY=away
 d.DOWNED_TIME=30
 d.TASED_TIME=10
 d.ARRESTED_TIME=60
 d.INCAPACITATED_TIME=30
 d.hurt_severity=d.hurt_severity or {}
 for _,kind in ipairs({"bullet","explosion","melee"}) do d.hurt_severity[kind]=deep_clone(hurts) end
 for _,name in pairs(self.tweak_data.criminals.character_names) do
  local c=self[name]
  if c and c.weapon then
   c.damage=d
   c.weapon=deep_clone(c.weapon)
   for class,row in pairs(mapping) do
    if c.weapon[class] then
     for k,v in pairs(row) do c.weapon[class][k]=type(v)=="table" and deep_clone(v) or v end
    end
   end
   c.weapon.weapons_of_choice=deep_clone(c.weapon.weapons_of_choice or {})
   c.weapon.weapons_of_choice.primary=factories[name] or "wpn_fps_ass_m4_npc"
   c.move_speed=merge(deep_clone(c.move_speed or {}),fast)
   c.crouch_move=false
   c._u2_combat_legacy=true
   c.detection=deep_clone(c.detection or {})
   for _,state in ipairs({"idle","combat","recon","guard"}) do
    c.detection[state]=c.detection[state] or {}
    merge(c.detection[state],{dis_max=10000,angle_max=120,delay={0,0},use_uncover_range=true})
   end
  end
 end
end
Hooks:PostHook(CharacterTweakData,"init","U2CrewInit",function(self) apply(self,2,.2) end)
local difficulty={_set_easy={1.8,.2},_set_normal={2,.2},_set_hard={2,1},_set_overkill={2.5,1.4},_set_overkill_145={2.5,1.4},_set_easy_wish={2.5,1.4},_set_overkill_290={2.5,1.4},_set_sm_wish={2.5,1.4}}
for method,values in pairs(difficulty) do
 if CharacterTweakData[method] then
  local regen,away=values[1],values[2]
  Hooks:PostHook(CharacterTweakData,method,"U2Crew"..method,function(self) apply(self,regen,away) end)
 end
end
