ModPath=""
Idstring=tostring
local registered={}
local logs={}
log=function(s)logs[#logs+1]=s end
Setup={load_packages=function()return "native"end}
local missing="units/payday2/architecture/com_int_nightclub/com_int_nightclub"
DB={has=function(_,kind,path)
    if path==missing then return false end
    if path:find("/op_u2_",1,true) then return registered[kind..":"..path]~=nil end
    return true
end,create_entry=function(_,kind,path,file)
    assert(not registered[kind..":"..path])
    local f=assert(io.open(file,"rb"));f:close()
    if kind=="unit" then
        assert(registered["model:"..path] and registered["object:"..path] and registered["cooked_physics:"..path])
    elseif kind=="object" and path:find("van_mallcrasher",1,true) then
        assert(registered["sequence_manager:"..path] and registered["material_config:"..path])
    end
    registered[kind..":"..path]=file
    return true
end}
local dofile_native=dofile
dofile=function(p)dofile_native(p)end
dofile("hooks/maps_u2/vlad_geometry_entry.lua")
assert(not OriginalPackU2VladGeometryReady.com_int_nightclub_wall_2m_door_glow_trim)
assert(OriginalPackU2VladGeometryReady.str_vehicle_van_mallcrasher_anim_1)
assert(OriginalPackU2VladGeometryReady.lcm_int_room_8x8m_c)
missing=nil
assert(Setup:load_packages()=="native")
local n=0
for name,spec in pairs(OriginalPackU2VladGeometryManifest)do
    assert(OriginalPackU2VladGeometryReady[name],name)
    for _,r in ipairs(spec.entries)do assert(DB:has(r[1],r[2]));n=n+1 end
end
assert(n==46,n)
print("PASS: 10 original geometry families / 46 native entries / independent dependency handling")
