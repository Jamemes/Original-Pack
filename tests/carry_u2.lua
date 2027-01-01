-- Historical bag audit: optionally pass actual extracted U2 and 250.1 source directories.
local function eq(a,b)assert(a==b,tostring(a).." ~= "..tostring(b))end
local function near(a,b)assert(math.abs(a-b)<0.00001,tostring(a).." ~= "..tostring(b))end
math.clamp=function(v,a,b)return math.max(a,math.min(b,v))end
function class(base)local t={super=base};t.__index=t;return setmetatable(t,{__index=base})end
function deep_clone(v)if type(v)~="table" then return v end;local t={} for k,x in pairs(v)do t[k]=deep_clone(x)end return t end
Vector3=function(...)return {...}end
Idstring=tostring
local function instantiate(dir)
    CarryTweakData=nil
    dofile(dir.."/carrytweakdata.lua")
    local td={money_manager={bag_value_multiplier={},small_loot_value_multiplier={}},get_value=function()return 0 end}
    local obj=setmetatable({},CarryTweakData);obj:init(td);return obj
end
local expected={being={0.5,0.5,false,0.5},mega_heavy={0.25,0.25,false,0.125},heavy={0.5,0.5,false,0.5},
    medium={0.75,1,false,1},light={1,1,true,1},coke_light={1,1,true,1}}
local mapping={gold="heavy",money="medium",diamonds="light",painting="light",coke="coke_light",meth="coke_light",
    lance_bag="medium",weapon="heavy",weapons="heavy",person="being",special_person="being",circuit="heavy"}
for i=1,12 do mapping[string.format("engine_%02d",i)]="mega_heavy" end
local function fake(modern)
    local c={types={}}
    for k,v in pairs(expected)do c.types[k]={move_speed_modifier=v[1],jump_modifier=v[2],can_run=v[3],throw_distance_multiplier=v[4]}end
    for k,v in pairs(mapping)do c[k]={type=modern and k:match("^engine_") and "heavy" or v,visual_object="preserve:"..k}end
    c.post_u2={type="later"};c.types.later={move_speed_modifier=0.33,jump_modifier=0.3,can_run=true,throw_distance_multiplier=0.4}
    return c
end
local old=arg[1] and instantiate(arg[1]) or fake(false)
local modern=arg[2] and instantiate(arg[2]) or fake(true)
local old_count,changed=0,0
for k,v in pairs(old)do if type(v)=="table" and v.type then
    old_count=old_count+1;eq(mapping[k],v.type);assert(modern[k])
    if modern[k].type~=v.type then assert(k:match("^engine_"));changed=changed+1 end
end end
if arg[1] then eq(old_count,24) end
eq(changed,12)
local before=deep_clone(modern)
tweak_data={carry=modern}
dofile("hooks/armor/carry_types.lua")
for k,v in pairs(mapping)do
    eq(modern[k].type,old[k].type)
    -- Only type changes, no modern fields are lost.
    for key,val in pairs(before[k])do
        if key~="type" and type(val)~="table" then eq(modern[k][key],val)end
    end
end
for k,v in pairs(expected) do
    local t=modern.types[k];local ot=old.types[k]
    for _,prop in ipairs({"move_speed_modifier","jump_modifier","can_run","throw_distance_multiplier"})do eq(t[prop],ot[prop])end
end
for k,v in pairs(before)do if type(v)=="table" and v.type and not mapping[k] then eq(modern[k].type,v.type)end end
local skill=1
managers={player={upgrade_value=function(_,cat,key,default)if cat=="carry" and key=="movement_speed_multiplier" then return skill end return default end,
    has_category_upgrade=function()return true end}} -- prove later nullifier has no effect
local run_calls,jump_calls=0,0
PlayerStandard={_get_max_walk_speed=function(self) return self.base_speed end,
    _check_action_run=function()run_calls=run_calls+1 end,
    _perform_jump=function(_,v)jump_calls=jump_calls+1 end}
PlayerCarry={super=PlayerStandard}
mvector3={multiply=function(v,m)for i=1,#v do v[i]=v[i]*m end end}
dofile("hooks/armor/playercarry.lua")
local p=setmetatable({base_speed=350,_tweak_data_name=modern.engine_01.type},{__index=PlayerCarry})
near(p:_get_max_walk_speed(0),87.5)
p:_check_action_run();eq(run_calls,0)
local jump={100,200,300};p:_perform_jump(jump);eq(jump_calls,1);near(jump[1],25);near(jump[3],75)
skill=1.5;near(p:_get_max_walk_speed(0),131.25)
p.base_speed=350*0.76;near(p:_get_max_walk_speed(0),99.75)
p.base_speed=350*1.25*0.76;near(p:_get_max_walk_speed(0),124.6875)
for id,v in pairs(expected)do
    p._tweak_data_name=id;skill=1;p.base_speed=350
    near(p:_get_max_walk_speed(0),350*v[1])
    local prev=run_calls;p:_check_action_run();eq(run_calls,prev+(v[3] and 1 or 0))
    jump={100,200,300};p:_perform_jump(jump);near(jump[1],100*v[2])
end
print("PASS: 24 U2 bags, six types, 12 engines, no modern nullifier, Transporter, armor, jump/run, later bag preservation")
