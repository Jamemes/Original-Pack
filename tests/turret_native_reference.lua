-- Optional actual modern bank mission fixture, created from user-supplied
-- resources using tools/u2_maps/bank_native_fixture.py (not distributed).
local path=assert(arg[1])
Idstring=tostring
string.key=tostring
Rotation=function(...)return {...}end
Vector3=Rotation
ModPath=""
Application={editor=function()return false end}
Global={level_data={level_id="firestarter_3"}}
OriginalPackU2Maps={}
dofile("hooks/maps_u2/decode.lua")
local modern=OriginalPackU2Maps.decode(path,"narratives/h_firestarter/stage_3")
local mission=modern["world/world.mission"]
MissionManager={_serialize_to_script=function()return mission end}
dofile("hooks/map_cleanup/turret_mission.lua")
local function find(data,id)
 for _,script in pairs(data) do
  for _,e in ipairs(script.elements or {}) do if e.id==id then return e end end
 end
end
assert(find(mission,105649).values.chance==60)
local p=MissionManager:_serialize_to_script("mission","levels/narratives/h_firestarter/stage_3/world/world")
assert(p~=mission and find(p,105649).values.chance==0 and find(mission,105649).values.chance==60)
for _,script in pairs(p) do
 for _,e in ipairs(script.elements or {}) do
  if e.class=="ElementUnitSequence" then
   for _,t in ipairs(e.values.trigger_list or {}) do
    assert(t.notify_unit_sequence~="turret_spawn" and t.notify_unit_sequence~="turret_activate")
   end
  end
 end
end
Global.level_data.level_id="shoutout_raid"
assert(MissionManager:_serialize_to_script("mission","levels/example")==mission)
print("PASS real bank turret spawn chance 60 -> 0, original mission unchanged, Meltdown native passthrough")
