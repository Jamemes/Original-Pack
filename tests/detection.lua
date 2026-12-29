-- Standalone mocked regression checks for the U2 detection hooks.
local function near(a,b) assert(math.abs(a-b)<1e-7,tostring(a).." ~= "..tostring(b)) end
local count=0
local function test(name,func) func();count=count+1; print("PASS "..name) end
local function clone(x) if type(x)~="table" then return x end; local out={};for k,v in pairs(x) do out[k]=clone(v) end;return out end
deep_clone=clone
math.clamp=function(x,a,b) return math.min(math.max(x,a),b) end
math.lerp=function(a,b,t) return a+(b-a)*t end
function Vector3(x,y,z) return {x=x or 0,y=y or 0,z=z or 0} end
local function distance(a,b) return ((a.x-b.x)^2+(a.y-b.y)^2+(a.z-b.z)^2)^0.5 end
mvector3={
 direction=function(out,a,b) local d=distance(a,b);out.x=(b.x-a.x)/math.max(d,1e-10);out.y=(b.y-a.y)/math.max(d,1e-10);out.z=(b.z-a.z)/math.max(d,1e-10);return d end,
 angle=function(a,b) return math.deg(math.acos(math.clamp(a.x*b.x+a.y*b.y+a.z*b.z,-1,1))) end,
 dot=function(a,b) return a.x*b.x+a.y*b.y+a.z*b.z end,
 distance=distance,
 set=function(out,v) out.x,out.y,out.z=v.x,v.y,v.z end,
 set_z=function(out,z) out.z=z end,
 subtract=function(out,v) out.x,out.y,out.z=out.x-v.x,out.y-v.y,out.z-v.z end,
 copy=clone
}
alive=function(x) return x~=nil end
AIAttentionObject={REACT_SUSPICIOUS=2,REACT_SCARED=3,REACT_ARREST=4,REACT_COMBAT=5}
local notifications={}
local group={
 get_AI_attention_objects_by_filter=function() return {} end,
 is_detection_persistent=function() return false end,
 on_criminal_suspicion_progress=function(self,target,observer,value) notifications[#notifications+1]=value end,
 criminal_spotted=function() notifications.spotted=true end
}
managers={groupai={state=function() return group end},slot={get_mask=function() return 1 end}}
tweak_data={levels={get_default_team_ID=function(self,kind) return kind=="gangster" and "mobster1" or "law1" end}}
World={raycast=function() return nil end}
local observer_move={m_head_pos=function() return Vector3() end, m_head_rot=function() return {z=function() return Vector3(1) end} end,nav_tracker=function() return {check_visibility=function() return true end} end}
local observer={movement=function() return observer_move end,in_slot=function() return false end,raycast=function() return nil end}
local suspicion_settings={range_mul=1,buildup_mul=1}
local target_move={
 on_suspicion=function(self,u,progress) self.last=progress end,
 on_uncovered=function(self,u) self.uncovered=true end
}
local target={base=function() return {suspicion_settings=function() return suspicion_settings end} end,movement=function() return target_move end}
SecurityCamera={}
CopLogicBase={
 _destroy_detected_attention_object_data=function() error("unexpected destruction") end,
 upd_suspicion_decay=function(data) data.native_decay=true end,
 is_obstructed=function() return false end
}
AttentionTweakData={init=function(self)
 self.indexes={"pl_civilian","pl_mask_on_foe_combatant_whisper_mode_stand"}
 self.settings={pl_mask_on_foe_combatant_whisper_mode_stand={max_range=2000,uncover_range=200,notice_delay_mul=2,filter="combatant",relation="foe"},pl_mask_on_foe_combatant_whisper_mode_crouch={max_range=1200,uncover_range=200,filter="combatant",relation="foe"},pl_mask_off_foe_combatant={filter="combatant",relation="foe"},pl_civilian={max_range=1},civ_enemy_cbt={filter="all",notice_delay_mul=1}}
 end}
Hooks={PostHook=function(self,cls,method,id,cb) local orig=cls[method]; cls[method]=function(o,...) orig(o,...); cb(o,...) end end}
dofile("hooks/detection/securitycamera.lua")
dofile("hooks/detection/coplogicbase.lua")
dofile("hooks/detection/attentiontweakdata.lua")
local function camera() return setmetatable({_tmp_vec1=Vector3(),_range=1000,_cone_angle=60,_detection_delay={2,3},_detected_attention_objects={},_pos=Vector3(),_look_fwd=Vector3(1),_unit=observer,_suspicion_range=600,_sound_the_alarm=function(self) self.alarm=true end},{__index=SecurityCamera}) end
test("camera uses original cone and unscaled range",function()
 local c=camera();local angle,ratio=c:_detection_angle_and_dis_chk(c._pos,c._look_fwd,nil,{notice_requires_FOV=true,detection={range_mul=.1}},Vector3(600))
 near(angle,0);near(ratio,.6);assert(c:_detection_angle_and_dis_chk(c._pos,c._look_fwd,nil,{notice_requires_FOV=false},Vector3(1100))==nil)
end)
test("camera notice interpolation is old distance/angle formula and ignores target detection delay",function()
 local c=camera();c._detection_angle_and_dis_chk=function() return 15,.5 end
 local info={next_verify_t=0,prev_notice_chk_t=0,notice_progress=0,identified=false,settings={verification_interval=.1,notice_delay_mul=.5,detection={delay_mul=4},reaction=2},handler={get_detection_m_pos=function() return Vector3(500) end},unit=target}
 c._detected_attention_objects[1]=info;c:_upd_detect_attention_objects(.2)
 near(info.notice_progress,.2/((2+(3-2)*(.75*.5+.25*15/60))*.5))
end)
test("camera old suspicion buildup and occlusion pause",function()
 local c=camera();local info={identified=true,verified=true,reaction=2,dis=500,unit=target,settings={}}
 c._detected_attention_objects[1]=info;c:_upd_suspicion(0);near(info.uncover_progress,0)
 c:_upd_suspicion(1);near(info.uncover_progress,.15*(1-500/600))
 info.verified=false;c:_upd_suspicion(2);near(info.uncover_progress,.15*(1-500/600));near(info.last_suspicion_t,2)
 info.verified=true;c:_upd_suspicion(3);near(info.uncover_progress,.30*(1-500/600))
end)
local function cop(team)
 local d={t=0,cool=true,unit=observer,team={id=team},key=77,SO_access_str="law",m_pos=Vector3(),internal_data={detection={dis_max=1000,angle_max=60,delay={2,3}}},detected_attention_objects={},char_tweak={}}
 d.logic={on_attention_obj_identified=function() error("not expected") end}
 return d
end
test("NPC original notice multiplier covers whole distance curve",function()
 local d=cop("law1");d.t=.2
 local a={next_verify_t=0,prev_notice_chk_t=0,notice_progress=0,settings={max_range=1000,notice_requires_FOV=true,notice_delay_mul=.5,detection={range_mul=1,delay_mul=.5},verification_interval=.1,reaction=2},handler={get_detection_m_pos=function() return Vector3(500) end},unit=target}
 d.detected_attention_objects[1]=a
 CopLogicBase._upd_attention_obj_detection(d,nil,nil)
 near(a.notice_progress,.2/((2+(3-2)*.75*.5)*.5*.5))
end)
local function suspect(d,dis,key)
 return {verified=true,dis=dis,u_key=key or 1,unit=target,settings={id="pl_mask_off_foe_combatant",suspicion_duration=4,suspicion_range=500,uncover_range=150,max_range=600}}
end
test("law and gangster mask-off uncover thresholds differ as in U2",function()
 local law=cop("law1");local gang=cop("mobster1");local l=suspect(law,100);local g=suspect(gang,100)
 notifications={};CopLogicBase._upd_suspicion(law,law.internal_data,l);assert(notifications.spotted)
 notifications={};CopLogicBase._upd_suspicion(gang,gang.internal_data,g);assert(not notifications.spotted);near(g.uncover_progress,0)
 gang.t=1;CopLogicBase._upd_suspicion(gang,gang.internal_data,g);near(g.uncover_progress,(1-(100-90)/(500-90))/5.5)
end)
test("NPC original cap and hidden target pause",function()
 local d=cop("law1");local a=suspect(d,300);a.settings.max_range=200;suspicion_settings.range_mul=2
 CopLogicBase._upd_suspicion(d,d.internal_data,a);assert(a.uncover_progress==nil)
 suspicion_settings.range_mul=1;a.settings.max_range=600;d.t=1;CopLogicBase._upd_suspicion(d,d.internal_data,a);d.t=2;CopLogicBase._upd_suspicion(d,d.internal_data,a)
 local prior=a.uncover_progress;a.verified=false;d.t=3;CopLogicBase._upd_suspicion(d,d.internal_data,a);near(a.uncover_progress,prior)
 CopLogicBase.upd_suspicion_decay(d);assert(not d.native_decay);d.cool=false;CopLogicBase.upd_suspicion_decay(d);assert(d.native_decay)
end)
test("active modern attention IDs retain team filters and use historical fields",function()
 local a={};AttentionTweakData.init(a)
 local stand=a.settings.pl_mask_on_foe_combatant_whisper_mode_stand
 assert(stand.filter=="combatant" and stand.relation=="foe" and stand.max_range==nil)
 near(stand.uncover_range,550);near(stand.verification_interval,1);near(stand.notice_interval,.1)
 local crouch=a.settings.pl_mask_on_foe_combatant_whisper_mode_crouch
 near(crouch.max_range,1500);near(crouch.uncover_range,350)
 near(a.settings.pl_mask_off_foe_combatant.suspicion_duration,4)
 near(a.settings.civ_enemy_cbt.notice_delay_mul,.6);assert(#a.indexes==2 and a.settings.pl_civilian.max_range==1)
end)
print(count.." NPC/camera detection checks passed")
