local M=""
local fixture=assert(arg[1],"provide decoded native bank fixture .u2d")
OriginalPackU2Maps={}
function Vector3(x,y,z) return {x=x,y=y,z=z} end
function Rotation(a,b,c,d) return {a,b,c,d} end
function Idstring(s)return s end
DB={has=function(self,t,p) return true end}
dofile(M.."hooks/maps_u2/decode.lua")
dofile(M.."hooks/maps_u2/firestarter3_native.lua")
dofile(M.."hooks/maps_u2/original_lighting.lua")
local D=OriginalPackU2Maps.decode
local B=OriginalPackU2Maps.firestarter3_native
local L=OriginalPackU2Maps.original_lighting
local ids={100417,100468,100896,101488,101819,102100,102339,102504,102523,102870,103021,103036,103058,103061,103062,103174,103188,103207,103277,103279,103307,103374,103403,103700,103703,104598}
OriginalPackU2LightRegistry={firestarter_3={dome_occlusion="test_dome"}}
OriginalPackU2LightCube={firestarter_3={dome_occlusion=false}}
for _,id in ipairs(ids) do OriginalPackU2LightRegistry.firestarter_3[tostring(id)]="original_test_"..id;OriginalPackU2LightCube.firestarter_3[tostring(id)]=true end
for _,level in ipairs({"firestarter_3","branchbank"}) do
 local old=D(M.."assets/maps_u2/h_firestarter_stage_3.u2d","narratives/h_firestarter/stage_3")
 local modern=D(fixture,"narratives/h_firestarter/stage_3")
 local snap=L.capture(old,level)
 local native={_continent_definitions={world=modern["world/world.continent"],pc_only=modern["pc_only/pc_only.continent"]},_definition=modern["world.world"]}
 local merged,portal,stats=B.prepare(native,old,{world=old["world/world.continent"],pc_only=old["pc_only/pc_only.continent"]},level)
 assert(merged,portal)
 local masks,oldmissing,helpers=0,0,0
 local unit={get_object=function() return {properties=function()return "omni"end,set_projection_texture=function()end} end}
 for _,layer in ipairs({"world","pc_only"})do
 for _,r in ipairs(merged[layer].statics) do
  local u=r.unit_data
  local handled,override=L.projection(snap,u,unit)
  if override then
   assert(handled)
   assert(override.projection_textures[override.projection_light]=="original_test_"..u.unit_id)
   masks=masks+1
  end
  if handled and not override and snap.records[u.unit_id].light then oldmissing=oldmissing+1 end
  if u.unit_id==104326 then assert(not handled and u.position.x==-3200 and u.position.y==2800 and u.position.z==-350);helpers=helpers+1 end
  if u.unit_id==105651 then assert(not handled and u.position.x==-2300);helpers=helpers+1 end
  assert(u.unit_id~=104496)
 end end
 assert(masks==26,masks)
 assert(oldmissing==4,oldmissing)
 assert(helpers==(level=="branchbank" and 1 or 2))
 local shape,dome=L.dome(snap);assert(shape.position.x==-11675 and dome=="test_dome")
 assert(stats.occluders==1)
 print(level,"PASS",masks,oldmissing,helpers,stats.same,stats.projections,"mismatches",snap.stats.mismatch)
end
