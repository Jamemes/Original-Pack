-- Original mission graph + actual 250.1 mission startup, whisper element,
-- GroupAI whisper mode, and TeamAIMovement initialization/heat transition.
-- Run from mod root: texlua tests/framing_casing_u2.lua path/to/250.1
local game=assert(arg[1])
local function nop()end
local function eq(a,b)assert(a==b,tostring(a).." ~= "..tostring(b))end
function class(base)
    local c={super=base};c.__index=c
    function c:new(...) local o=setmetatable({},c);o:init(...);return o end
    return setmetatable(c,{__index=base})
end
function callback(o,_,n,...)local fixed={...};return function(...)local a={};for i,v in ipairs(fixed)do a[i]=v end;for _,v in ipairs({...})do a[#a+1]=v end;return o[n](o,(unpack or table.unpack)(a))end end
Vector3=function(x,y,z)return {x=x or 0,y=y or 0,z=z or 0}end
Rotation=function(...)return {...}end
Idstring=tostring;Color=Vector3
core={module=nop,import=nop};CoreClass={type_name=type}
alive=function(u)return u~=nil end
ModPath=""
local server=true
Network={is_server=function()return server end,is_client=function()return not server end}
local callbacks={}
TimerManager={game=function()return {time=function()return 0 end}end}
local ai={_whisper_mode=false,_is_server=true}
local listeners={}
function ai:add_listener(k,events,cb)listeners[k]=cb end
function ai:remove_listener(k)listeners[k]=nil end
function ai:_call_listeners(name,state)
    local snapshot={}for k,v in pairs(listeners)do snapshot[k]=v end
    for _,cb in pairs(snapshot)do cb(state)end
end
ai.set_ambience_flag=nop;ai._clear_criminal_suspicion_data=nop
ai._clbk_switch_enemies_to_not_cool=nop
managers={groupai={state=function()return ai end},player={player_unit=function()return nil end},
network={session=function()return {send_to_peers_synched=nop}end},
enemy={add_delayed_clbk=function(_,k,cb)callbacks[k]=cb end,remove_delayed_clbk=function(_,k)callbacks[k]=nil end}}
local function load_slice(file,start,stop)
    local f=assert(io.open(game.."/"..file,"rb"));local s=f:read("*a");f:close()
    local a=assert(s:find(start,1,true));local b=assert(s:find(stop,a+1,true))
    assert((loadstring or load)(s:sub(a,b-1)))()
end
GroupAIStateBase=ai
load_slice("lib/managers/group_ai_states/groupaistatebase.lua","function GroupAIStateBase:whisper_mode()","function GroupAIStateBase:whisper_mode_change_t()")
load_slice("lib/managers/group_ai_states/groupaistatebase.lua","function GroupAIStateBase:set_whisper_mode(","function GroupAIStateBase:set_blackscreen_variant(")
TeamAIMovement={}
load_slice("lib/units/player_team/teamaimovement.lua","function TeamAIMovement:_post_init()","function TeamAIMovement:set_character_anim_variables()")
load_slice("lib/units/player_team/teamaimovement.lua","function TeamAIMovement:set_cool(","function TeamAIMovement:zipline_unit(")
dofile(game.."/core/lib/managers/mission/coremissionscriptelement.lua")
CoreMissionScriptElement={MissionScriptElement=MissionScriptElement}
dofile(game.."/lib/managers/mission/elementwhisperstate.lua")
MissionScript={}
load_slice("core/lib/managers/mission/coremissionmanager.lua","function MissionScript:_on_script_activated(","function MissionScript:add_updator(")
OriginalPackU2Maps={}
dofile("hooks/maps_u2/decode.lua")
MissionManager={_serialize_to_script=function()return "vanilla"end}
dofile("hooks/maps_u2/mission.lua")
local function getdata()
    return OriginalPackU2Maps.decode("assets/maps_u2/e_framing_frame_stage_2.u2d","narratives/e_framing_frame/stage_2")
end
local world={_op_u2_id="framing_frame_2",_op_u2_data=getdata(),world_dir=function()return "levels/narratives/e_framing_frame/stage_2/" end}
managers.worlddefinition=world
local function byid(d)
    local r={};for _,e in ipairs(d.default.elements)do r[e.id]=e end;return r
end
local orig=byid(world._op_u2_data["world/world.mission"])
local fixed=byid(MissionManager:_serialize_to_script("mission",world:world_dir().."world/world"))
eq(orig[102989].values.execute_on_startup,false)
eq(fixed[102989].values.execute_on_startup,true)
eq(fixed[102989].values.trigger_times,1)
eq(fixed[101687].values.on_executed[6].id,102989)
eq(fixed[101446].values.state,false)
eq(fixed[100085].values.state,false)
eq(fixed[101764].values.trigger_on,"while_inside")
local function mockbot()
    local slot,visible,stance=nil,false,nil
    local inv={is_mask_unit_loaded=function()return true end,set_visibility_state=function(_,v)visible=v end}
    local brain={on_cool_state_changed=nop}
    local base={set_slot=function(_,_,v)slot=v end}
    local unit={key=function()return 77 end,inventory=function()return inv end,brain=function()return brain end,base=function()return base end}
    local bot=setmetatable({_cool=true,_unit=unit,_ext_network={send=nop},_nav_tracker={nav_segment=function()return 1 end},
        play_redirect=nop,set_stance_by_code=function(_,v)stance=v end},{__index=TeamAIMovement})
    bot:_post_init()
    return bot,function()return slot,visible,stance end
end
local function make_element(e)
    local script={add_save_state_cb=nop,is_debug=function()return false end}
    return ElementWhisperState:new(script,e)
end
local function startup(e)
    local element=make_element(e)
    MissionScript:_on_script_activated({element})
    return element
end
-- Original mission ordering: no startup whisper, native AI equips.
startup(orig[102989]);local bot,vis=mockbot()
eq(bot._cool,false);local slot,visible=vis();eq(slot,16);eq(visible,true)
-- Patched mission activates the true whisper element before native bot spawn.
ai._whisper_mode=false;listeners={};callbacks={}
local startup_element=startup(fixed[102989])
eq(ai:whisper_mode(),true);eq(ai._stealth_hud_disabled,false)
eq(startup_element:enabled(),false)
bot,vis=mockbot()
eq(bot._cool,true);slot,visible=vis();eq(slot,24);eq(visible,false)
assert(listeners.TeamAIMovement77)
-- Original OFF element still uncases bots through their own native listener.
-- Do not execute its unrelated downstream mission links in this unit test.
local off=make_element(fixed[101446]);off:on_executed()
eq(ai:whisper_mode(),false);assert(callbacks.switch_to_not_cool_clbk77)
callbacks.switch_to_not_cool_clbk77()
eq(bot._cool,false);slot,visible=vis();eq(slot,16);eq(visible,true)
-- The saved original spawn-area link cannot turn stealth on again after alarm.
startup_element:on_executed();eq(ai:whisper_mode(),false)
-- Native client startup and alarm state remain deterministic.
server=false;ai._is_server=false;ai._whisper_mode=false
world._op_u2_data=getdata()
local c=byid(MissionManager:_serialize_to_script("mission",world:world_dir().."world/world"))
local client_start=startup(c[102989]);eq(ai:whisper_mode(),true)
make_element(c[101446]):client_on_executed();eq(ai:whisper_mode(),false)
client_start:client_on_executed();eq(ai:whisper_mode(),false)
world._op_u2_data=nil
eq(MissionManager:_serialize_to_script("mission",world:world_dir().."world/world"),"vanilla")
print("PASS: original late whisper reproduces masked bot, startup preserves unmasked state, native transition to combat, no stealth reset, host/client/fallback")
