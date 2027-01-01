ModPath=""
local function nop() end
function Vector3(x,y,z) return {x=x,y=y,z=z} end
function Rotation(...) return {...} end
Idstring=tostring
OriginalPackU2Maps={}
dofile("hooks/maps_u2/decode.lua")
dofile("hooks/maps_u2/framing2_compat.lua")
local oldwall="units/payday2/architecture/ind/ind_ext_dock_bld/ind_ext_dock_bld_4x2_indoor_wall"
local oldpole="units/world/props/desert/des_prop_str_electric_pole/des_prop_str_electric_pole"
local oldstairs="units/payday2/architecture/sub/sub_int_platform_stairs_04/sub_int_platform_stairs_04"
local newpole="units/payday2/props/ind_prop_alley_electric_pole/ind_prop_alley_electric_pole"
local absent={[oldwall]=true,[oldpole]=true,[oldstairs]=true}
DB={has=function(_,kind,name) return not absent[name] end}
PackageManager={has=function() return false end}
local function loadmap() return OriginalPackU2Maps.decode("assets/maps_u2/e_framing_frame_stage_2.u2d","narratives/e_framing_frame/stage_2") end
local function counts(d)
    local c={}
    for _,r in ipairs(d["world/world.continent"].statics) do local n=r.unit_data.name;c[n]=(c[n] or 0)+1 end
    return c
end
local adapt=OriginalPackU2Maps.framing2_compat.adapt
local d=loadmap()
adapt(d)
local c=counts(d)
assert(not c[oldwall] and not c[oldpole] and not c[oldstairs])
assert(c[oldwall.." "]==2)
-- Other modern pole references could already exist; require all 27.
assert(c[newpole]>=27)
assert(not d.dependencies[oldwall] and not d.dependencies[oldpole] and not d.dependencies[oldstairs])
assert(d.dependencies[oldwall.." "] and d.dependencies[newpole])
local d2=loadmap();absent[oldstairs]=nil
adapt(d2);assert(counts(d2)[oldstairs]==4 and d2.dependencies[oldstairs])
local d3=loadmap();absent[oldstairs]=true
d3["nav_manager_data.nav_data"].room_borders_x_neg[1]=-700
adapt(d3);assert(counts(d3)[oldstairs]==4 and d3.dependencies[oldstairs])
local d4=loadmap()
d4["world/world.mission"].test_reference={elements={{values={test=102526}}}}
adapt(d4);assert(counts(d4)[oldstairs]==4 and d4.dependencies[oldstairs])
local d5=loadmap();absent[oldwall.." "]=true
adapt(d5);assert(counts(d5)[oldwall]==2 and d5.dependencies[oldwall])
print("PASS Framing Frame 2 exact wall/pole aliases, only four remote stairs optional; native-present, mission-reference and nav guards")
