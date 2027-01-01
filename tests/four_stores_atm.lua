OriginalPackU2Maps = {}
function Vector3(x,y,z) return {x=x,y=y,z=z} end
function Rotation(...) return {...} end
Idstring = tostring
local path = "narratives/vlad/four_stores"
local editor = false
Application = {editor=function() return editor end}
WorldDefinition = {world_dir=function() return "levels/"..path.."/" end,
    make_unit=function(self,d,offset) assert(offset==123) return d end}
dofile("hooks/maps_u2/decode.lua")
dofile("hooks/maps_u2/four_stores.lua")
local stage=OriginalPackU2Maps.decode("assets/maps_u2/vlad_four_stores.u2d",path)
local count = 0
for _,row in pairs(stage["world/world.continent"].statics) do
    local d=row.unit_data
    if d.name:match("/gen_prop_bank_atm_standing$") then
        count=count+1
        local src = {name=d.name, unit_id=d.unit_id, position=Vector3(d.position.x+75,d.position.y,25), rotation=Rotation(45), trigger={}}
        WorldDefinition._op_u2_id="four_stores"
        assert(WorldDefinition:make_unit(src,123)==src)
        WorldDefinition._op_u2_id=nil
        local fixed=WorldDefinition:make_unit(src,123)
        local q=d.rotation
        assert(fixed.rotation[1]==(q[3]*q[4]>0 and 90 or -90) and src.rotation[1]==45)
        assert(fixed.position.x==d.position.x and fixed.position.y==d.position.y and math.abs(fixed.position.z-d.position.z)<0.001)
        assert(fixed.unit_id==src.unit_id and fixed.trigger==src.trigger)
        src.unit_id=999
        assert(WorldDefinition:make_unit(src,123).position.x==d.position.x)
        editor=true
        assert(WorldDefinition:make_unit(src,123)==src)
        editor=false
        local p=path
        path="other"
        assert(WorldDefinition:make_unit(src,123)==src)
        path=p
        src.position=Vector3(0,0,0)
        assert(WorldDefinition:make_unit(src,123)==src)
    end
end
assert(count==2)
print("PASS Four Stores ATM transforms and placement fallback")
