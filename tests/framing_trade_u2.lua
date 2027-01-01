-- Exercise the actual modern area trigger, toggle and carry elements against
-- the original U2 mission script, with a simulated world/physics boundary.
-- Run from mod root: texlua tests/framing_trade_u2.lua ../path/to/modern
local game=assert(arg[1])
unpack=unpack or table.unpack
local function nop() end
function class(base)
    local c={super=base};c.__index=c
    function c:new(...) local o=setmetatable({},c);o:init(...);return o end
    return setmetatable(c,{__index=base})
end
function table.contains(t,v) for _,x in ipairs(t) do if x==v then return true end end return false end
function table.delete(t,v) for i,x in ipairs(t) do if x==v then table.remove(t,i);return end end end
local function clone(t)local c={} for k,v in pairs(t) do c[k]=v end return c end
function callback(o,_,name,...)
    local fixed={...};return function(...) local a=clone(fixed);for _,v in ipairs({...}) do a[#a+1]=v end;return o[name](o,unpack(a)) end
end
function Vector3(x,y,z) return {x=x or 0,y=y or 0,z=z or 0} end
function Rotation(...) return {...} end
Idstring=tostring;Color=Vector3
core={module=nop,import=nop}
CoreClass={type_name=function(u) return type(u)=="table" and u._unit and "Unit" or type(u) end,override_class=nop}
CoreTable={clone=clone}
CoreShapeManager={ShapeBoxMiddle={new=function(_,p)
    return {is_inside=function(_,v) return math.abs(v.x-p.position.x)<p.width/2 and math.abs(v.y-p.position.y)<p.depth/2 and math.abs(v.z-p.position.z)<p.height/2 end}
end}}
local server=true
Network={is_server=function()return server end,is_client=function()return not server end}
Application={editor=function()return false end}
alive=function(u)return u~=nil and not u.dead end
local bags={}
World={find_units_quick=function()
    local out={} for _,u in ipairs(bags) do if alive(u) then out[#out+1]=u end end return out
end}
tweak_data={carry={get_carry_ids_lookup_for_area_trigger=function() return {painting=true,money=true} end}}
local world={_op_u2_id="framing_frame_2",world_dir=function()return "levels/narratives/e_framing_frame/stage_2/" end}
managers={worlddefinition=world,player={player_unit=function()return nil end},network={session=function()return {send_to_peers_synched=nop} end}}
local corepath=game.."/core/lib/managers/mission/"
local mp=game.."/lib/managers/mission/"
dofile(corepath.."coremissionscriptelement.lua")
CoreMissionScriptElement={MissionScriptElement=MissionScriptElement}
local env=setmetatable({},{__index=_G})
local chunk
if setfenv then chunk=assert(loadfile(corepath.."coreelementarea.lua"));setfenv(chunk,env)
else chunk=assert(loadfile(corepath.."coreelementarea.lua","t",env)) end
chunk()
CoreElementArea=env
ElementAreaTrigger=nil
dofile(mp.."elementareatrigger.lua")
dofile(mp.."elementcarry.lua")
dofile(corepath.."coreelementtoggle.lua")
local actual_project=ElementAreaTrigger.project_instigators
dofile("hooks/maps_u2/firestarter_area.lua")
OriginalPackU2Maps={}
dofile("hooks/maps_u2/decode.lua")
MissionManager={_serialize_to_script=function()return "vanilla"end}
dofile("hooks/maps_u2/mission.lua")
local function data()
    return OriginalPackU2Maps.decode("assets/maps_u2/e_framing_frame_stage_2.u2d","narratives/e_framing_frame/stage_2")
end
local function byid(script)
    local elements={}
    for _,e in ipairs(script.default.elements) do elements[e.id]=e end
    return elements
end
local function newbag(id,x,y,z)
    local b={_unit=true,dead=false,kind=id}
    b.carry_data=function()return {carry_id=function()return id end}end
    b.movement=function()return nil end
    b.m_position=function(_,v)v.x,v.y,v.z=x or 100,y or -1520,z or 424 end
    b.id=function()return 1 end
    b.set_slot=function(self,slot)assert(slot==0);self.dead=true end
    return b
end
local function drive(e,expect)
    local delayed={};local calls=0
    local script={elements={}}
    function script:element(id) return self.elements[id] end
    function script:add(cb,times,repeats)
        if repeats==1 then delayed[#delayed+1]=cb end
        return cb
    end
    function script:remove()end
    function script:debug_output()end
    function script:is_debug()return false end
    function script:add_save_state_cb()end
    local trigger=ElementAreaTrigger:new(script,e[101764])
    script.elements[101764]=trigger
    script.elements[102907]=ElementToggle:new(script,e[102907])
    script.elements[101770]=ElementCarry:new(script,e[101770])
    script.elements[101765]={on_executed=function()calls=calls+1 end,is_debug=function()return false end}
    script.elements[101783]={on_executed=nop,is_debug=function()return false end}
    script.elements[102226]={on_executed=nop,is_debug=function()return false end}
    bags={newbag("painting"),newbag("painting"),newbag("painting"),newbag("money"),newbag("painting",2000)}
    trigger:set_enabled(true)
    for _=1,6 do
        trigger:update_area()
        local q=delayed;delayed={}
        for _,cb in ipairs(q) do cb() end
    end
    assert(calls==expect, "traded "..calls.." expected "..expect)
    assert(not bags[4].dead and not bags[5].dead,"money/outside zone should survive")
    return bags
end
-- Original data really reproduces the double-entry bug: second/third
-- instigators cached after one-shot disable, never traded after rearm.
world._op_u2_data=data()
local original=world._op_u2_data["world/world.mission"]
local old=byid(original)
local oldbags=drive(old,1)
assert(oldbags[1].dead and not oldbags[2].dead and not oldbags[3].dead)
world._op_u2_data=data()
local fixed=MissionManager:_serialize_to_script("mission",world:world_dir().."world/world")
local e=byid(fixed)
assert(e[101764].values.trigger_on=="while_inside" and e[101764].values.interval==0.1)
assert(e[101764].values.trigger_times==1 and e[101764].values.height==129.8000030517578)
assert(e[101764].values.on_executed[1].id==102907 and e[101764].values.on_executed[1].delay==0.5)
assert(e[101770].values.operation=="remove" and e[101770].values.type_filter=="painting")
assert(world._op_u2_data["world/world.mission"].default~=fixed.default)
local newbags=drive(e,3)
assert(newbags[1].dead and newbags[2].dead and newbags[3].dead)
world._op_u2_id="framing_frame_3"
assert(MissionManager:_serialize_to_script("mission",world:world_dir().."world/world")==world._op_u2_data["world/world.mission"])
world._op_u2_data=nil
assert(MissionManager:_serialize_to_script("mission",world:world_dir().."world/world")=="vanilla")
print("PASS: original simultaneous-bag softlock reproduced; native rearm trades all distinct paintings once, preserves money/outside zone, other world and fallback unchanged")
