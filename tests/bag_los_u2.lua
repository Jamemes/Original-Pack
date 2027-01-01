-- Compare original U2 and 250.1 targeting using the real Lua managers.
-- Simulate the engine vectors, units and obstruction ray masks only.
local old=assert(arg[1],"provide exact U2 Lua root")
local modern=assert(arg[2],"provide exact 250.1 Lua root")
local checks=0
local function eq(a,b,msg)
    checks=checks+1
    assert(a==b,(msg or "").." expected "..tostring(b).."; got "..tostring(a))
end
local function noop() end
function class(super)
    local c={};c.super=super;c.__index=c
    function c:new(...)local o=setmetatable({},c);if o.init then o:init(...)end;return o end
    return setmetatable(c,super)
end
local V={}
V.__index=V
function Vector3(x,y,z)return setmetatable({x=x or 0,y=y or 0,z=z or 0},V)end
function V:length()return math.sqrt(self.x*self.x+self.y*self.y+self.z*self.z)end
function V.__mul(a,b)return Vector3(a.x*b,a.y*b,a.z*b)end
function V.__sub(a,b)return Vector3(a.x-b.x,a.y-b.y,a.z-b.z)end
mvector3={
    distance=function(a,b)return (a-b):length()end,
    distance_sq=function(a,b)local c=a-b;return c.x*c.x+c.y*c.y+c.z*c.z end,
    set=function(a,b)a.x=b.x;a.y=b.y;a.z=b.z end,
    subtract=function(a,b)a.x=a.x-b.x;a.y=a.y-b.y;a.z=a.z-b.z end,
    normalize=function(a)local n=a:length();if n>0 then a.x=a.x/n;a.y=a.y/n;a.z=a.z/n end end,
    dot=function(a,b)return a.x*b.x+a.y*b.y+a.z*b.z end
}
function table.contains(t,v)for _,x in pairs(t or {})do if x==v then return true end end;return false end
function alive(u)return u and u._alive~=false end
function Idstring(s)return s end
SystemInfo={platform=function()return "WIN32"end}
local player_blocked,carrying,cooldown,can_carry=false,false,false,true
local blocked_ray=true
local raycalls=0
local state="standard"
local interaction_starts=0
local interaction_finishes=0
local localplayer={}
function localplayer:movement()return {
    m_head_pos=function()return Vector3()end,
    object_interaction_blocked=function()return player_blocked end,
    current_state_name=function()return state end
}end
function localplayer:camera()return {
    position=function()return Vector3()end,
    forward=function()return Vector3(1,0,0)end
}end
function localplayer:position()return Vector3()end
tweak_data={interaction={INTERACT_DISTANCE=200,MAX_INTERACT_DISTANCE=0,DEFAULT_INTERACTION_DOT=0.9}}
managers={
    player={player_unit=function()return localplayer end,
        is_carrying=function()return carrying end,
        carry_blocked_by_cooldown=function()return cooldown end,
        can_carry=function()return can_carry end,
        has_category_upgrade=function()return false end},
    slot={get_mask=function(_,mask)eq(mask,"interaction_obstruction");return 1 end}
}
World={raycast=function(_,mode,from,to,ray_type,ray_name,...)raycalls=raycalls+1;eq(ray_name,"bag body");return blocked_ray end}

-- Verify the old real targeting function itself, not an inferred copy. All
-- old interactions lacked line-of-sight checks. Restrict recreation to bags.
dofile(old.."/lib/managers/objectinteractionmanager.lua")
local LegacyManager=ObjectInteractionManager
eq(LegacyManager._raycheck_ok,nil,"U2 has no raycheck anywhere")
local legacy_sel=0
local old_unit={}
function old_unit:interaction()return {
    active=function()return true end,
    interact_position=function()return Vector3(150,0,0)end,
    interact_distance=function()return 200 end,
    interact_axis=function()end,
    selected=function()legacy_sel=legacy_sel+1;return true end,
    unselect=noop
}end
function old_unit:raycast()error("U2 must not raycast")end
local legacy=LegacyManager:new()
legacy:add_object(old_unit)
legacy:update(0,0.1)
eq(legacy:active_object(),old_unit,"real Update 2 selects obstructed bag without raycast")
eq(legacy_sel,1)

ObjectInteractionManager=nil
dofile(modern.."/lib/managers/objectinteractionmanager.lua")
dofile(modern.."/lib/units/interactions/interactionext.lua")
local function make_unit(opts)
    opts=opts or {}
    local u={pos=opts.pos or Vector3(150,0,0),_alive=true}
    local object={m_position=function(_,v)mvector3.set(v,u.pos)end,position=function()return u.pos end}
    local carry={carry_id=function()return opts.carry_id or "money" end,
        is_attached_to_zipline_unit=function()return opts.zipped end}
    function u:carry_data()return not opts.no_carry and carry or nil end
    function u:interaction()return self.ext end
    function u:vehicle_driving()return false end
    function u:position()return self.pos end
    function u:moving()return false end
    function u:raycast(_,from,to,ray_type,ray_name,...)
        raycalls=raycalls+1
        eq(ray_name,"bag body","native ray type")
        return blocked_ray
    end
    local cls=opts.class or CarryInteractionExt
    local i=setmetatable({_unit=u,_active=opts.active~=false,
        tweak_data=opts.id or "carry_drop",
        _tweak_data={interact_distance=opts.dist or 200,max_interact_distance=opts.min_dist or 0},
        _ray_objects={object},_interact_position=u.pos,_interact_axis=opts.axis},{__index=cls})
    -- CoreClass uses the class itself, not a fabricated __index wrapper.
    setmetatable(i,cls)
    -- Keep the genuine class's active/interact_position/distance/dot,
    -- can_select/selected and _interact_blocked methods. Stub the engine UI
    -- and eventual pickup side effects, which are not being changed.
    i.update_show_interact=function()end
    i.set_contour=noop
    i.unselect=function(self)self._is_selected=false end
    i.remove_interact=noop
    i.interact_start=function(self,p)
        if self:_interact_blocked(p) then return false end
        interaction_starts=interaction_starts+1
        return true,1
    end
    i.interact=function(self,p)interaction_finishes=interaction_finishes+1;return true end
    u.ext=i
    return u
end
local function manager(unit)
    local m=ObjectInteractionManager:new()
    m:add_unit(unit)
    return m
end
local bag=make_unit()
local m=manager(bag)
raycalls=0
m:update(0,0.1)
eq(m:active_unit(),nil,"unmodified 250.1 rejects bag behind wall")
eq(raycalls,1,"unmodified 250.1 issued LOS ray")

-- Install the same hook file registered in mod.txt, once.
dofile("hooks/interactions/classic_bag_los.lua")
local hooked=ObjectInteractionManager._raycheck_ok
dofile("hooks/interactions/classic_bag_los.lua")
eq(ObjectInteractionManager._raycheck_ok,hooked,"idempotent hook")
raycalls=0
m:update(0,0.1)
eq(m:active_unit(),bag,"classic dropped bag is selectable behind wall")
eq(raycalls,0,"only dropped bag obstructed ray bypassed")
local ok,timer,unit=m:interact(localplayer)
eq(ok,true);eq(timer,1);eq(unit,bag);eq(interaction_starts,1,"native pickup start path preserved")
m:end_action_interact(localplayer)
eq(interaction_finishes,1,"native pickup finish path preserved")

local painting=make_unit({id="painting_carry_drop",carry_id="painting"})
local pm=manager(painting);raycalls=0;pm:update(0,0.1)
eq(pm:active_unit(),painting,"dropped painting can be collected behind wall")
eq(raycalls,0)
local subclass=class(CarryInteractionExt)
local sub=make_unit({class=subclass});local sm=manager(sub);sm:update(0,0.1)
eq(sm:active_unit(),sub,"valid carry subclass compatible")

-- Preserve all native LOS restrictions for other interactions, even if
-- they use the CarryInteractionExt class or have a CarryData-like extension.
for _,opts in ipairs({
    {id="hold_take_painting"},{id="money_wrap"},{id="safe_carry_drop"},
    {id="carry_drop",class=UseInteractionExt},
    {id="camera_access",class=AccessCameraInteractionExt},
    {id="ammo_bag",class=AmmoBagInteractionExt},
    {id="loot_bank",class=LootBankInteractionExt}
})do
    local u=make_unit(opts);local a=manager(u);raycalls=0;a:update(0,0.1)
    eq(a:active_unit(),nil,opts.id.." remains obstructed")
    eq(raycalls,1,opts.id.." native ray")
end
local no_carry=make_unit({no_carry=true})
eq(m:_raycheck_ok(no_carry,Vector3()),false,"malformed carry without CarryData not exempt")
local no_id=make_unit({carry_id=""})
eq(m:_raycheck_ok(no_id,Vector3()),false,"unassigned carry type not exempt")
local locator={position=function()return Vector3(150,0,0)end}
eq(m:_raycheck_ok(bag,Vector3(),locator),false,"modern locator path not exempt")
IS_VR=true
eq(m:_raycheck_ok(bag,Vector3()),false,"VR native ray retained")
IS_VR=false

-- Native targeting restrictions still enforced before the LOS check.
local function unavailable(opts, label)
    local u=make_unit(opts);local o=manager(u);raycalls=0;o:update(0,0.1)
    eq(o:active_unit(),nil,label)
    eq(raycalls,0,label.." filtered before LOS")
end
unavailable({pos=Vector3(201,0,0)},"outside interaction distance")
unavailable({pos=Vector3(150,90,0)},"outside aimed dot cone")
unavailable({axis=Vector3(1,0,0)},"wrong interaction side")
unavailable({active=false},"disabled interaction")
unavailable({pos=Vector3(5,0,0),min_dist=10},"inside minimum distance")
unavailable({zipped=true},"zipline attached")
carrying=true;unavailable({},"already carrying");carrying=false
cooldown=true;unavailable({},"pickup cooldown");cooldown=false
player_blocked=true;unavailable({},"player interaction blocked");player_blocked=false
state="mask_off";unavailable({},"native civilian state restriction");state="standard"
local limited=make_unit({})
local lm=manager(limited);lm:update(0,0.1);can_carry=false
eq(lm:active_unit(),limited,"native select can show blocked carry hint")
eq(lm:interact(localplayer),false,"native can_carry rejects pickup")
eq(interaction_starts,1,"no extra interaction starts")
can_carry=true
blocked_ray=false
local free=make_unit({id="money_wrap",class=UseInteractionExt});local fm=manager(free);fm:update(0,0.1)
eq(fm:active_unit(),free,"nonbag visible path unchanged")
print("PASS: "..checks.." U2-vs-250.1 bag target, native selection/limits, interaction entry and wall/VR isolation checks")
