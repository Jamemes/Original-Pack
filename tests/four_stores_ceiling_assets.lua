-- Native registration, exact four historical placement replacements and
-- original nonempty PhysX mesh data. No vanilla path is overwritten.
ModPath=""
Idstring=tostring
Vector3=function(x,y,z)return {x=x,y=y,z=z}end
Rotation=function(...)return {...}end
local sd=dofile;dofile=function(p)sd(p)end
local material="material_config:units/payday2/architecture/lcm_int_stores/lcm_int_stores"
local entries,db={},{}
local function mock(material_present,fail)
    db={};entries={}
    if material_present then db[material]=true end
    DB={has=function(_,k,n)return db[k..":"..n] end,create_entry=function(_,k,n,path)
        assert(n:find("/op_u2_lcm_store_",1,true),"only additive aliases")
        local key=k..":"..n
        assert(not db[key])
        local f=assert(io.open(path,"rb"));local bytes=f:read("*a");f:close()
        if k=="object" then
            assert(bytes:find('materials="units/payday2/architecture/lcm_int_stores/lcm_int_stores"',1,true))
        elseif k=="unit" then
            assert(bytes:find('file="'..n..'"',1,true))
            assert(bytes:find('type="lcm"',1,true))
            assert(db["model:"..n] and db["object:"..n] and db["cooked_physics:"..n])
        elseif k=="cooked_physics" then
            assert(#bytes>1000 and bytes:sub(16,27)=="NXS\1MESH\9\0\0\0")
        elseif k=="model" then assert(bytes:sub(1,4)=="DODB") end
        entries[#entries+1]=key
        if fail==k then return false end
        db[key]=true;return true
    end}
    Setup={load_packages=function(_,x)return x end}
    sd("hooks/maps_u2/four_stores_ceiling_entry.lua")
    assert(Setup:load_packages("native")=="native")
end
mock(true)
assert(#entries==16 and OriginalPackU2FourStoresCeilingReady)
Setup:load_packages();assert(#entries==16)
mock(true,"cooked_physics");assert(not OriginalPackU2FourStoresCeilingReady)
mock(false);assert(#entries==0 and not OriginalPackU2FourStoresCeilingReady)
db[material]=true;Setup:load_packages()
assert(#entries==16 and OriginalPackU2FourStoresCeilingReady)
OriginalPackU2Maps={}
sd("hooks/maps_u2/decode.lua")
sd("hooks/maps_u2/four_stores_ceiling.lua")
local M=OriginalPackU2Maps.four_stores_ceiling
local function stage()return OriginalPackU2Maps.decode("assets/maps_u2/vlad_four_stores.u2d","narratives/vlad/four_stores")end
local function snapshot(m)
    local t={}
    for _,r in ipairs(m["world/world.continent"].statics)do
        local u=r.unit_data;t[u.unit_id]={u=u,name=u.name,p=u.position,r=u.rotation}
    end
    return t
end
local expected={[100156]=2,[100034]=3,[100225]=4,[100074]=5}
local function verify(m,s,success)
    local changed=0
    for _,r in ipairs(m["world/world.continent"].statics)do
        local u=r.unit_data;local old=s[u.unit_id]
        assert(old.u==u and old.p==u.position and old.r==u.rotation)
        if u.name~=old.name then
            assert(expected[u.unit_id] and u.name==old.name:gsub("/lcm_store_","/op_u2_lcm_store_"))
            assert(m.dependencies[u.name] and not m.dependencies[old.name])
            changed=changed+1
        end
    end
    assert(changed==(success and 4 or 0))
end
local loaded={}
PackageManager={has=function(_,k,n)return loaded[n] end}
managers={dyn_resource={load=function(_,k,n)loaded[n]=true end}}
local w={_op_u2_resources={}}
for _,level in ipairs({"four_stores","branchbank","nightclub"})do
    local m=stage();local old=snapshot(m)
    local success=level=="four_stores"
    assert(M.apply(w,m,level)==success)
    verify(m,old,success)
end
assert(#w._op_u2_resources==4)
local m=stage();local old=snapshot(m)
loaded={};managers.dyn_resource.load=function()return false end
assert(not M.apply(w,m,"four_stores"));verify(m,old,false)
OriginalPackU2FourStoresCeilingReady=false
assert(not M.apply(w,m,"four_stores"));verify(m,old,false)
print("PASS 16 additive entries, 4 exact source interior IDs, native material, original cooked meshes, stage selection and fallback")
