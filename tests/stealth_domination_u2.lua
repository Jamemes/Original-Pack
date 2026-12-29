-- Standalone regression: run from repository root with Lua 5.1+.
local whisper=true
local pager_count=0
local custody_count=0
local loud_start=0
local loud_command=0
local completion_count=0
local requests={}
local flags={}
local delay_tie=false
local brain={}
function brain:action_request(action)
 requests[#requests+1]=action.variant
 if action.variant=="hands_up" then flags.hands_up=true; flags.hands_back=nil
 elseif action.variant=="hands_back" then flags.hands_up=nil; flags.hands_back=true
 elseif action.variant=="tied" and not delay_tie then
  flags.hands_up=nil; flags.hands_back=nil; flags.hands_tied=true
 end
 return true
end
function brain:begin_alarm_pager() pager_count=pager_count+1 end
local unit={}
function unit:brain() return brain end
function unit:anim_data() return flags end
function unit:unit_data() return {has_alarm_pager=true} end
local state={}
function state:whisper_mode() return whisper end
managers={groupai={state=function() return state end}}
TimerManager={game=function() return {time=function() return 20 end} end}
CopLogicIntimidated={}
function CopLogicIntimidated._start_action_hands_up(data) loud_start=loud_start+1 end
function CopLogicIntimidated.on_intimidated(data,amount,aggressor) loud_command=loud_command+1 end
function CopLogicIntimidated.action_complete_clbk(data,action) completion_count=completion_count+1 end
function CopLogicIntimidated._chk_begin_alarm_pager(data)
 if whisper and data.unit:unit_data().has_alarm_pager then brain:begin_alarm_pager() end
end
function CopLogicIntimidated._do_tied(data,aggressor)
 data.internal_data.tied=true
 data.internal_data.aggressor=aggressor
 custody_count=custody_count+1
 CopLogicIntimidated._chk_begin_alarm_pager(data)
end
-- This is the native corpse pager entry point and must remain independent.
CopLogicInactive={_set_interaction=function(data) brain:begin_alarm_pager() end}

dofile("hooks/stealth_u2/coplogicintimidated.lua")
local function new_data()
 flags={}
 requests={}
 return {brain=brain,unit=unit,internal_data={},char_tweak={surrender_break_time={20,30}}}
end
local data=new_data()
local player={}
CopLogicIntimidated._start_action_hands_up(data)
assert(requests[1]=="hands_up" and not data.internal_data.tied)
CopLogicIntimidated.on_intimidated(data,1,player)
assert(requests[2]=="hands_back" and not data.internal_data.tied)
assert(data.internal_data.surrender_break_t>=40 and data.internal_data.surrender_break_t<=50)
CopLogicIntimidated.on_intimidated(data,1,player)
assert(requests[3]=="tied" and data.internal_data.tied)
assert(data.internal_data.aggressor==player and custody_count==1 and pager_count==0)
CopLogicIntimidated.on_intimidated(data,1,player)
assert(#requests==3 and custody_count==1)
CopLogicInactive._set_interaction(data)
assert(pager_count==1)

-- On a delayed animation graph, finalize once at action completion.
data=new_data()
delay_tie=true
CopLogicIntimidated.on_intimidated(data,1,player)
CopLogicIntimidated.on_intimidated(data,1,player)
CopLogicIntimidated.on_intimidated(data,1,player)
assert(requests[1]=="hands_up" and requests[2]=="hands_back" and requests[3]=="tied")
assert(data.internal_data._u2_tie_pending and not data.internal_data.tied)
flags.hands_tied=true
CopLogicIntimidated.action_complete_clbk(data,{})
assert(data.internal_data.tied and custody_count==2 and pager_count==1)
CopLogicIntimidated.action_complete_clbk(data,{})
assert(custody_count==2 and completion_count==2)
whisper=false
data=new_data()
CopLogicIntimidated._start_action_hands_up(data)
CopLogicIntimidated.on_intimidated(data,1,player)
assert(loud_start==1 and loud_command==1)
print("PASS: U2 hands-up, kneel, cuffs; no surrender pager; corpse pager and loud path preserved")
