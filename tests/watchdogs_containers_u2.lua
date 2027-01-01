-- Additive DB registration + actual U2 placements with stage-only selection.
ModPath=""
Idstring=tostring
Vector3=function(x,y,z)return {x=x,y=y,z=z} end
Rotation=function(...)return {...} end
local sd=dofile
dofile=function(p)sd(p)end  -- SuperBLT discards returned values.
local calls={}
local db={}
local function dep()
    local prefix="unit:units/payday2/props/ind_prop_dock_box/ind_prop_dock_box_wall_open"
    for i=0,4 do db[prefix..(i==0 and "" or "_"..i)]=true end
end
local function fresh(fail,missing)
    db={};dep();if missing then db[missing]=nil end
    calls={}
    DB={has=function(_,k,n)return db[k..":"..n]~=nil end,
        create_entry=function(_,k,n,p)
            local key=k..":"..n
            assert(n:find("/op_u2_",1,true),"no global native overwrite")
            assert(not db[key],"not registered twice")
            if k=="unit" then
                assert(db["object:"..n] and db["model:"..n] and db["cooked_physics:"..n])
            end
            local f=assert(io.open(p,"rb"));local bytes=f:read("*a");f:close()
            if k=="cooked_physics" then assert(#bytes==0) end
            calls[#calls+1]=key
            if key==fail then return false end
            db[key]=true
            return true
        end}
    Setup={load_packages=function(_,x)return x end}
    sd("hooks/maps_u2/watchdogs_container_entry.lua")
    assert(Setup:load_packages("native")=="native")
end
fresh()
assert(OriginalPackU2WatchdogsContainerReady and #calls==22)
Setup:load_packages()
assert(#calls==22,"registration idempotent")
fresh("model:units/payday2/props/gen_prop_container/op_u2_gen_prop_container")
assert(not OriginalPackU2WatchdogsContainerReady)
fresh(nil,"unit:units/payday2/props/ind_prop_dock_box/ind_prop_dock_box_wall_open_2")
assert(#calls==0 and not OriginalPackU2WatchdogsContainerReady)
dep()
Setup:load_packages()
assert(#calls==22 and OriginalPackU2WatchdogsContainerReady,"retry after DB init")
OriginalPackU2Maps={}
sd("hooks/maps_u2/decode.lua")
sd("hooks/maps_u2/watchdogs_containers.lua")
local C=OriginalPackU2Maps.watchdogs_containers
local function stage()
    return OriginalPackU2Maps.decode("assets/maps_u2/h_watchdogs_stage_2.u2d","narratives/h_watchdogs/stage_2")
end
local function names(data)
    local result={}
    for _,r in ipairs(data["world/world.continent"].statics)do
        local u=r.unit_data;result[u.unit_id]={name=u.name,pos=u.position,rot=u.rotation,variation=u.mesh_variation,record=r,unit=u}
    end
    return result
end
local loadlog,loaded={},{}
PackageManager={has=function(_,k,n)return loaded[n]~=nil end}
managers={dyn_resource={load=function(_,k,n,package,async)
    assert(k=="unit" and package=="packages/dyn_resources" and async==false)
    loadlog[#loadlog+1]=n;loaded[n]=true
end,unload=function(_,k,n)loaded[n]=nil end}}
local w={_op_u2_resources={}}
local function assert_same(data,old,should_change)
    local n=0;local current=names(data)
    for id,u in pairs(old)do
        local v=assert(current[id])
        assert(v.record==u.record and v.unit==u.unit and v.pos==u.pos and v.rot==u.rot and v.variation==u.variation)
        if v.name~=u.name then
            assert(should_change and v.name==u.name:gsub("/([^/]+)$","/op_u2_%1"))
            assert(data.dependencies[v.name] and not data.dependencies[u.name])
            n=n+1
        end
    end
    assert(n==(should_change and 185 or 0),n)
end
for _,id in ipairs({"watchdogs_2","watchdogs_2_day","watchdogs_1","branchbank","born"})do
    local data=stage();local old=names(data)
    local allowed=id=="watchdogs_2" or id=="watchdogs_2_day"
    assert(C.apply(w,data,id)==allowed)
    assert_same(data,old,allowed)
end
assert(#loadlog==3 and #w._op_u2_resources==3)
local data=stage();local old=names(data)
OriginalPackU2WatchdogsContainerReady=false
assert(not C.apply(w,data,"watchdogs_2"))
assert_same(data,old,false)
OriginalPackU2WatchdogsContainerReady=true
-- If package loading fails, retain all original placements without a map fallback.
loaded={}
managers.dyn_resource.load=function() return false end
assert(not C.apply(w,data,"watchdogs_2"))
assert_same(data,old,false)
print("PASS 22 additive entries, 3 unit families, 185 U2 placements, original IDs/transforms/variations, day/night scope, fallback and retry")
