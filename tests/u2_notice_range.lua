-- Standalone regression against exact U2 calm detection limits.
-- Run from repository root: lua tests/u2_notice_range.lua
function alive(x)return type(x)=="table"end
function deep_clone(x)if type(x)~="table" then return x end local r={}for k,v in pairs(x)do r[k]=deep_clone(v)end return r end
function Vector3()return{x=0,z=0}end
math.clamp=function(x,a,b)return math.max(a,math.min(b,x))end
math.lerp=function(a,b,t)return a+(b-a)*t end
local angle=0
mvector3={direction=function(dst,a,b)return math.abs(b.x-a.x)end,
 angle=function()return angle end,distance=function(a,b)return math.abs(b.x-a.x)end,
 set=function(a,b)a.x=b.x;a.z=b.z end,set_z=function(a,z)a.z=z end,subtract=function()end,
 copy=function(a)return{x=a.x,z=a.z}end}
local hooks={}
Hooks={PostHook=function(_,class,method,id,fn)hooks[id]=fn end}
AttentionTweakData={}
PlayerMaskOff={}
PlayerClean={}
CopLogicBase={}
AIAttentionObject={REACT_SUSPICIOUS=2,REACT_SCARED=3,REACT_COMBAT=5}
dofile("hooks/detection/attentiontweakdata.lua")
dofile("lib/units/beings/player/states/playermaskoff.lua")
dofile("lib/units/beings/player/states/playerclean.lua")
dofile("hooks/detection/coplogicbase.lua")
local index={}
local ids={"pl_mask_off_friend_combatant","pl_mask_off_friend_non_combatant","pl_mask_off_foe_combatant","pl_mask_off_foe_non_combatant",
 "pl_mask_on_foe_combatant_whisper_mode_stand","pl_mask_on_foe_combatant_whisper_mode_crouch"}
local td={settings={},get_attention_index=function(self,id)return index[id]end}
for i,id in ipairs(ids)do index[id]=i;td.settings[id]={reaction="REACT_COMBAT",filter="combatant",relation="foe",max_range=2000}end
hooks.OriginalPack_Update2LegacyAttentionDescriptors(td)
local stand=td.settings.pl_mask_on_foe_combatant_whisper_mode_stand
local crouch=td.settings.pl_mask_on_foe_combatant_whisper_mode_crouch
assert(stand.max_range==nil and stand.uncover_range==550 and stand.notice_delay_mul==nil)
assert(crouch.max_range==1500 and crouch.uncover_range==350 and crouch.notice_delay_mul==2)
assert(td.settings.pl_mask_off_foe_combatant.filter=="all_enemy" and td.settings.pl_mask_off_foe_combatant.relation=="foe")
local maskoff={}
hooks["Update_2.PlayerMaskOff.init"](maskoff)
for _,id in ipairs(maskoff._mask_off_attention_settings)do assert(td:get_attention_index(id))end
local given
local clean={_unit={inventory=function()return{equipped_selection=function()return 1 end,available_selections=function()return{}end}end,
 network=function()return{send=function()end}end,camera=function()return{anim_data=function()return{}end}end,
 base=function()return{set_slot=function()end}end},
 _ext_movement={set_attention_settings=function(_,ids)given=ids end},_ext_network={send=function()end}}
managers={groupai={state=function()return{enemy_weapons_hot=function()return true end}end}}
PlayerClean._enter(clean)
for _,id in ipairs(given)do assert(td:get_attention_index(id))end

local world_blocked=false
World={raycast=function()if world_blocked then return {unit={key=function()return 999 end}} end end}
local observer={key=function()return 5 end,base=function()return{_tweak_table="security"}end,in_slot=function()return false end,
 movement=function()return {m_head_pos=function()return{x=0,z=0}end,nav_tracker=function()return{check_visibility=function()return true end}end,
 m_head_rot=function()return{z=function()return{}end}end}end}
local target={key=function()return 1 end,movement=function()return{}end,in_slot=function()return false end}
local pos={x=3400,z=0}
local setting
local objects={[1]={unit=target,handler={get_attention=function()return setting end,get_detection_m_pos=function()return pos end}}}
local group={get_AI_attention_objects_by_filter=function()return objects end,is_detection_persistent=function()return false end,
 whisper_mode=function()return true end,on_criminal_suspicion_progress=function()end}
managers.groupai.state=function()return group end
managers.slot={get_mask=function()return 12 end}
tweak_data={levels={get_default_team_ID=function()return"mobster1"end}}
function CopLogicBase._create_detected_attention_object_data(t,obs,key,att,settings)
 return {unit=att.unit,u_key=key,handler=att.handler,settings=settings,notice_progress=0,prev_notice_chk_t=t,next_verify_t=t+.1,m_pos=pos,verified_pos={x=0,z=0}}
end
function CopLogicBase._destroy_detected_attention_object_data(data,att)data.detected_attention_objects[att.u_key]=nil end
local messages={}
function log(s)messages[#messages+1]=s end
local old_profile={dis_max=4000,angle_max=60,delay={.2,2}}
local modern_objective={dis_max=100000,angle_max=180,delay={0,0}}
local function make_data()
 return {unit=observer,key=5,name="idle",t=0,cool=true,important=true,m_pos={x=0,z=0},detected_attention_objects={},
 objective={detection=modern_objective},char_tweak={_u2_combat_legacy=true,detection={ntl=old_profile}},
 internal_data={detection=modern_objective},logic={on_attention_obj_identified=function()end}}
end
local function configure(preset,id,mult)
 setting=deep_clone(preset);setting.id=id;setting.reaction=5;setting.detection={range_mul=mult,delay_mul=mult}
 -- PlayerMovement:_create_attention_setting_from_descriptor resolves the callback name.
 setting.notice_clbk=function()end
end
local stand_id="pl_mask_on_foe_combatant_whisper_mode_stand"
configure(stand,stand_id,1/1.15)
local function acquired(distance)
 pos.x=distance;local d=make_data();CopLogicBase._upd_attention_obj_detection(d);return d,d.detected_attention_objects[1]
end
local data,att=acquired(3400)
assert(att and att.notice_progress==0)
assert(#messages==0)
data.t=.2;CopLogicBase._upd_attention_obj_detection(data)
assert(att.notice_progress>0 and #messages==1 and messages[1]:find("effective_range=3478.3",1,true))
data.t=.3;CopLogicBase._upd_attention_obj_detection(data)
assert(#messages==1)
local _,out=acquired(3500);assert(not out) -- 4000/1.15=3478.26, not modern objective range
_,out=acquired(100000);assert(not out)
angle=61;_,out=acquired(1000);assert(not out);angle=0
world_blocked=true;_,out=acquired(1000);assert(not out);world_blocked=false
configure(crouch,"pl_mask_on_foe_combatant_whisper_mode_crouch",1/1.5)
_,out=acquired(999);assert(out)
_,out=acquired(1000);assert(not out)
configure(stand,stand_id,2)
_,out=acquired(7999);assert(out)
_,out=acquired(8000);assert(not out)
print("PASS: indexed casing presets, U2 calm range/visibility/LOS/FOV, no long-range objective override and notice log")
