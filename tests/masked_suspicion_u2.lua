-- Regression: no question-mark before actual notice progress on a masked start.
-- Run from repository root: lua tests/masked_suspicion_u2.lua
function alive(unit)return type(unit)=="table" and not unit.deleted end
math.UP={z=1}
math.clamp=function(x,min,max)return math.max(min,math.min(max,x))end
mvector3={
 copy=function(v)return {z=v.z}end,
 set=function(dst,src)dst.z=src.z end,
 multiply=function(dst,x)dst.z=dst.z*x end,
 add=function(dst,src)dst.z=dst.z+src.z end
}
local markers={}
local hud_value=nil
local hud={
 add_waypoint=function(self,id,data)markers[id]=data end,
 change_waypoint_icon=function(self,id,icon)markers[id].icon=icon end,
 change_waypoint_arrow_color=function(self,id,color)markers[id].color=color end,
 set_suspicion=function(self,v)hud_value=v end
}
managers={hud=hud}
tweak_data={hud={detected_color="red",suspicion_color="blue"}}
GroupAIStateBase={}
function GroupAIStateBase:all_AI_criminals()return{}end
function GroupAIStateBase:_clear_character_criminal_suspicion_data(key)
 local entry=self._suspicion_hud_data[key]
 if entry then markers[entry.icon_id]=nil end
 self._suspicion_hud_data[key]=nil
end
HUDSuspicion={}
local show_count=0
function HUDSuspicion:show()show_count=show_count+1;self._eye_animation=true end
PlayerMovement={}
dofile("hooks/hud_u2/groupaistatebase.lua")
dofile("hooks/hud_u2/hudsuspicion.lua")
dofile("hooks/visibility/playermovement.lua")
local function entity(id,state)
 return {key=function()return id end,brain=function()return nil end,character_damage=function()return nil end,
 movement=function()return {m_head_pos=function()return{z=100}end,current_state_name=function()return state end}end}
end
local masked=entity(1,"standard")
local casing=entity(2,"mask_off")
local observer=entity(3,"idle")
local second=entity(4,"idle")
local state=setmetatable({_is_server=true,_ai_enabled=true,_whisper_mode=true,_suspicion_hud_data={},_t=0},{__index=GroupAIStateBase})
-- The engine initializes notice_progress=0 before elapsed observation.
state:on_criminal_suspicion_progress(masked,observer,0)
assert(not next(markers) and not next(state._suspicion_hud_data))
local player=setmetatable({_suspicion_ratio=0},{__index=PlayerMovement})
player:_feed_suspicion_to_hud()
assert(hud_value==false)
local eye=setmetatable({},{__index=HUDSuspicion})
eye:feed_value(0)
assert(show_count==0 and not eye._eye_animation)
-- Do not suppress positive notice merely because the player is masked.
state:on_criminal_suspicion_progress(masked,observer,.2)
assert(markers.susp3.icon=="wp_suspicious")
eye:feed_value(.2)
assert(show_count==1 and eye._suspicion_value==.2)
player._suspicion_ratio=.2
player:_feed_suspicion_to_hud()
assert(hud_value==.2)
state:on_criminal_suspicion_progress(casing,observer,.1)
state:on_criminal_suspicion_progress(masked,observer,0)
assert(markers.susp3.icon=="wp_suspicious") -- the other player's suspicion still remains
state:on_criminal_suspicion_progress(casing,observer,0)
assert(not markers.susp3)
-- Confirmed discovery must remain red and persist into loud transition.
state:on_criminal_suspicion_progress(masked,observer,true)
assert(markers.susp3.icon=="wp_detected")
state._whisper_mode=false
state:_clear_criminal_suspicion_data()
assert(markers.susp3.icon=="wp_detected")
player._suspicion_ratio=true
player:_feed_suspicion_to_hud()
assert(hud_value==true)
-- Client sync must not create a marker for a zero/clear sample.
local client=setmetatable({_is_server=false,_ai_enabled=true,_whisper_mode=true,_suspicion_hud_data={}}, {__index=GroupAIStateBase})
client:sync_suspicion_hud(second,0)
assert(not markers.susp4)
client:sync_suspicion_hud(second,1)
assert(markers.susp4.icon=="wp_suspicious")
client:sync_suspicion_hud(second,true)
assert(markers.susp4.icon=="wp_detected")
client:sync_suspicion_hud(second,false)
assert(not markers.susp4)

-- Exercise the actual CopLogicBase detection entrypoint, not just the HUD.
function Vector3()return{}end
math.lerp=function(a,b,t)return a+(b-a)*t end
mvector3.direction=function()return 100 end
mvector3.distance=function()return 100 end
mvector3.set_z=function(v,z)v.z=z end
mvector3.subtract=function()end
CopLogicBase={}
AIAttentionObject={REACT_SCARED=3,REACT_COMBAT=5}
dofile("hooks/detection/coplogicbase.lua")
local report_state=setmetatable({_is_server=true,_ai_enabled=true,_whisper_mode=true,_suspicion_hud_data={},_t=0},{__index=GroupAIStateBase})
function report_state:get_AI_attention_objects_by_filter()return{}end
function report_state:is_detection_persistent()return false end
managers.groupai={state=function()return report_state end}
managers.slot={get_mask=function()return 12 end}
World={raycast=function()return nil end}
local watch=entity(5,"idle")
watch.in_slot=function()return false end
watch.movement=function()return {m_head_pos=function()return{z=100}end,nav_tracker=function()return {check_visibility=function()return true end}end}end
local notice,identified
local target={unit=masked,handler={get_detection_m_pos=function()return{z=100}end},notice_progress=0,
 prev_notice_chk_t=0,next_verify_t=.1,m_pos={z=100},verified_pos={z=100},
 settings={reaction=5,max_range=1000,notice_requires_FOV=false,verification_interval=.1,release_delay=1,
 notice_clbk=function(_,v)notice=v end}}
local data={unit=watch,key=5,t=0,cool=true,important=true,m_pos={z=100},detected_attention_objects={[1]=target},
 internal_data={detection={dis_max=1000,angle_max=120,delay={1,1}}},
 logic={on_attention_obj_identified=function()identified=true end}}
CopLogicBase._upd_attention_obj_detection(data)
assert(not markers.susp5 and notice==0 and target.notice_progress==0)
data.t=.2
CopLogicBase._upd_attention_obj_detection(data)
assert(markers.susp5.icon=="wp_suspicious" and notice>.19)
data.cool=false;data.t=.4
CopLogicBase._upd_attention_obj_detection(data)
assert(not markers.susp5 and notice>.39 and not identified)
data.t=1.4
CopLogicBase._upd_attention_obj_detection(data)
assert(identified and target.identified and notice==true)
print("PASS: masked mission startup zero ignored; actual NPC accumulator/identification, positive masked/casing and true alarm preserved")
