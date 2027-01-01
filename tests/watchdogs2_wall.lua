-- Read-only wall probe and real U2/250.1 placement verification.
-- Run from mod root: lua tests/watchdogs2_wall.lua /path/to/native_day_2.u2d
local fixture=assert(arg[1],"actual Watchdogs day 2 fixture required")
function Vector3(x,y,z) return {x=x,y=y,z=z} end
function Rotation(...) return {...} end
function Idstring(s)return s end
function alive(u)return u and not u.dead end
local stock=dofile
function dofile(path) stock(path) end -- SuperBLT discards returned values
OriginalPackU2Maps={}
dofile("hooks/maps_u2/decode.lua")
dofile("hooks/maps_u2/watchdogs_native.lua")
dofile("hooks/maps_u2/watchdogs2_wall.lua")
local m=OriginalPackU2Maps.watchdogs2_wall
local decode=OriginalPackU2Maps.decode
local path="narratives/h_watchdogs/stage_2"
local targets={100821,100822,100825}
local suffix={"4x2_indoor_door","4x1_indoor_wall","4x4_indoor_window"}
local positions={2550,2750,2850}
local function index(map)
    local out={}
    for _,r in ipairs(map["world/world.continent"].statics)do out[r.unit_data.unit_id]=r.unit_data end
    return out
end
local function equal(a,b)
    if type(a)~=type(b) then return false end
    if type(a)~="table" then return a==b end
    for k,v in pairs(a)do if not equal(v,b[k]) then return false end end
    for k in pairs(b)do if a[k]==nil then return false end end
    return true
end
for _,level in ipairs({"watchdogs_2","watchdogs_2_day"})do
    local old=decode("assets/maps_u2/h_watchdogs_stage_2.u2d",path)
    local new=decode(fixture,path)
    local a,b=index(old),index(new)
    for i,id in ipairs(targets)do
        local u=a[id]
        assert(u and equal(u,b[id]),id)
        assert(u.name=="units/payday2/architecture/ind/ind_ext_dock_bld/ind_ext_dock_bld_"..suffix[i])
        assert(u.position.x==positions[i] and u.position.y==550 and math.abs(u.position.z)<0.001)
        for _,g in pairs(old["world.world"].portal.unit_groups)do
            if type(g)=="table" and g.ids then assert(not g.ids[id]) end
        end
    end
    -- Confirm the scene immediately surrounding the screenshot.
    assert(a[100397].name:match("suburbia_circuitbreaker$") and a[100397].position.x==2825)
    assert(a[102718].name:match("construction_paintcan_group$") and a[102718].position.x==2832)
    assert(a[100649].name:match("occluder_watchdogs_02$") and equal(a[100649],b[100649]))
    DB={has=function()return true end}
    PackageManager=DB
    local defs={world=new["world/world.continent"],pc_only=new["pc_only/pc_only.continent"]}
    local alt=level=="watchdogs_2" and "night_only" or "day_only"
    defs[alt]=new[alt.."/"..alt..".continent"]
    local world={_definition=new["world.world"],_continent_definitions=defs}
    assert(OriginalPackU2Maps.watchdogs_native.adapt(world,old,level))
    local merged=index(old)
    for _,id in ipairs(targets)do assert(equal(merged[id],a[id]),id)end

    -- Probe API mocks are read-only. Missing and throwing getters produce
    -- n/a instead of killing map startup; each false visibility preserved.
    local calls,lines=0,{}
    local function boom()error("getter unsupported")end
    local model={name=function()return "wall_mesh"end,visibility=function()return false end,position=function()return Vector3(1,2,3)end}
    local u={name=function()return merged[100821].name end,position=function()return merged[100821].position end,
        visible=function()return false end,enabled=boom,key=function()return 71 end,occluded=function()return true end,
        get_objects_by_type=function(_,kind)assert(kind=="model");return {model}end}
    local broken={visible=boom,enabled=function()return true end,get_objects_by_type=boom}
    function world:get_unit(id)
        calls=calls+1
        if id==100821 then return u end
        if id==100825 then return broken end
    end
    managers={occlusion={skip_units=function()return {}end,is_occluded=function()return false end}}
    local function log(s) lines[#lines+1]=s end
    m.report(world,level,log)
    assert(calls==3)
    assert(lines[1]:find("visible=false enabled=n/a raw_occluded=true manager_occluded=false manager_skip=false",1,true))
    assert(lines[2]:find("name=wall_mesh visible=false position=1.00,2.00,3.00",1,true))
    assert(lines[3]:find("count=1",1,true))
    assert(lines[4]:find("100822",1,true) and lines[4]:find("unit=missing",1,true))
    assert(lines[5]:find("100825",1,true) and lines[5]:find("visible=n/a enabled=true",1,true))
    assert(lines[6]:find("count=n/a",1,true))
    m.report(world,"watchdogs_1",log)
    m.report(world,"branchbank",log)
    assert(calls==3 and #lines==6)
end
print("PASS Watchdogs day 2 exact wall identities, merge preservation, read-only diagnostic scope and failures")
