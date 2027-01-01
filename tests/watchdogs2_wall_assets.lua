-- Additive non-instanced wall entry and original target placements.
ModPath=""
Idstring=tostring
Vector3=function(x,y,z)return {x=x,y=y,z=z}end
Rotation=function(...)return {...}end
local sd=dofile;dofile=function(p)sd(p)end
local material="material_config:units/payday2/architecture/ind/ind"
local alias="units/payday2/architecture/ind/ind_ext_dock_bld/op_u2_ind_ext_dock_bld_4x1_indoor_wall"
local native="units/payday2/architecture/ind/ind_ext_dock_bld/ind_ext_dock_bld_4x1_indoor_wall"
local entries,db={},{}
local function mock(material_present,fail)
    db={};entries={}
    if material_present then db[material]=true end
    DB={has=function(_,k,n)return db[k..":"..n] end,create_entry=function(_,k,n,path)
        assert(n==alias,"only additive alias")
        local key=k..":"..n
        assert(not db[key])
        local f=assert(io.open(path,"rb"));local bytes=f:read("*a");f:close()
        if k=="object" then
            assert(not bytes:find("instance_struct",1,true))
            assert(bytes:find('materials="units/payday2/architecture/ind/ind"',1,true))
        elseif k=="unit" then
            assert(bytes:find('file="'..alias..'"',1,true))
            assert(db["model:"..alias] and db["object:"..alias] and db["cooked_physics:"..alias])
        elseif k=="cooked_physics" then assert(#bytes==0)
        elseif k=="model" then assert(bytes:sub(1,4)=="DODB") end
        entries[#entries+1]=key
        if fail==k then return false end
        db[key]=true;return true
    end}
    Setup={load_packages=function(_,x)return x end}
    sd("hooks/maps_u2/watchdogs2_wall_entry.lua")
    assert(Setup:load_packages("native")=="native")
end
mock(true)
assert(#entries==4 and OriginalPackU2WatchdogsWallReady)
Setup:load_packages();assert(#entries==4)
mock(true,"object");assert(not OriginalPackU2WatchdogsWallReady and not db["unit:"..alias])
mock(false);assert(#entries==0 and not OriginalPackU2WatchdogsWallReady)
db[material]=true;Setup:load_packages()
assert(#entries==4 and OriginalPackU2WatchdogsWallReady)
OriginalPackU2Maps={}
sd("hooks/maps_u2/decode.lua")
sd("hooks/maps_u2/watchdogs2_wall.lua")
local W=OriginalPackU2Maps.watchdogs2_wall
local function map()
    return OriginalPackU2Maps.decode("assets/maps_u2/h_watchdogs_stage_2.u2d","narratives/h_watchdogs/stage_2")
end
local function snapshot(m)
    local t={}
    for _,r in ipairs(m["world/world.continent"].statics)do
        local u=r.unit_data;t[u.unit_id]={u=u,name=u.name,p=u.position,r=u.rotation}
    end
    return t
end
local function verify(m,s,success)
    local changed=0
    for _,r in ipairs(m["world/world.continent"].statics)do
        local u=r.unit_data;local old=s[u.unit_id]
        assert(old.u==u and old.p==u.position and old.r==u.rotation)
        if u.name~=old.name then
            assert(old.name==native and u.name==alias)
            changed=changed+1
        end
        if u.unit_id==100822 then assert(u.name==(success and alias or native)) end
    end
    assert(changed==(success and 9 or 0))
end
local loaded=false
PackageManager={has=function(_,k,n)return loaded end}
managers={dyn_resource={load=function(_,k,n)assert(n==alias);loaded=true end}}
local world={_op_u2_resources={}}
for _,level in ipairs({"watchdogs_2","watchdogs_2_day","watchdogs_1","branchbank"})do
    local m=map();local old=snapshot(m)
    local success=level=="watchdogs_2" or level=="watchdogs_2_day"
    assert(W.apply(world,m,level)==success)
    verify(m,old,success)
end
assert(#world._op_u2_resources==1 and world._op_u2_resources[1]==alias)
local m=map();local old=snapshot(m)
loaded=false;managers.dyn_resource.load=function()return false end
assert(not W.apply(world,m,"watchdogs_2"));verify(m,old,false)
OriginalPackU2WatchdogsWallReady=false
assert(not W.apply(world,m,"watchdogs_2"));verify(m,old,false)
print("PASS 4 additive wall entries, non-instanced native material, 9 placements, exact breaker ID 100822, stage scope and failure guards")
