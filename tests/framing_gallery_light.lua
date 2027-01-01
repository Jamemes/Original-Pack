-- Full original projection registry, real native projection entry point, and
-- all source maps. Run from mod root: texlua tests/framing_gallery_light.lua path/to/modern
local game=assert(arg[1])
local function nop() end
local function eq(a,b) assert(a==b,tostring(a).." ~= "..tostring(b)) end
local function copy(t)local o={}for k,v in pairs(t)do o[k]=v end return o end
loadstring=loadstring or load
ModPath=""
Idstring=tostring
local db={}
DB={has=function(_,kind,path) return db[kind..":"..path]~=nil end,
    create_entry=function(_,kind,path,file)
        assert(kind=="texture" and path:match("^originalpack_u2/"))
        db[kind..":"..path]=file
        return true
    end}
local messages={}
log=function(s)messages[#messages+1]=s;if s:find("READY",1,true)then print(s)end end
Setup={load_packages=function()return "native"end}
dofile("hooks/maps_u2/gallery_light_entry.lua")
eq(Setup:load_packages(),"native")
local registry=OriginalPackU2LightRegistry
local specs={
    framing_frame_1={"e_framing_frame_stage_1",35},framing_frame_2={"e_framing_frame_stage_2",17},framing_frame_3={"e_framing_frame_stage_3",42},
    firestarter_1={"h_firestarter_stage_1",43},firestarter_2={"h_firestarter_stage_2",54},firestarter_3={"h_firestarter_stage_3",27},
    alex_1={"h_alex_must_die_stage_1",12},alex_2={"h_alex_must_die_stage_2",70},alex_3={"h_alex_must_die_stage_3",13},
    watchdogs_1={"h_watchdogs_stage_1",9},watchdogs_2={"h_watchdogs_stage_2",20},
    welcome_to_the_jungle_1={"e_welcome_to_the_jungle_stage_1",12},welcome_to_the_jungle_2={"e_welcome_to_the_jungle_stage_2",53},
    four_stores={"vlad_four_stores",31},
    escape_cafe={"escapes_escape_cafe",8},escape_garage={"escapes_escape_garage",71},
    escape_overpass={"escapes_escape_overpass",27},escape_park={"escapes_escape_park",13},escape_street={"escapes_escape_street",7},
    nightclub={"vlad_nightclub",64},mallcrasher={"vlad_mallcrasher",37},jewelry_store={"vlad_jewelry_store",13},ukrainian_job={"vlad_ukrainian_job",15}
}
local total=0
for stage,spec in pairs(specs)do
    local n=0
    for id,path in pairs(registry[stage])do
        assert(DB:has("texture",path))
        eq(path,"originalpack_u2/"..stage.."/cube_lights/"..id);n=n+1
    end
    eq(n,spec[2]);total=total+n
end
eq(total,693)
assert(registry.framing_frame_1["102965"]~=registry.framing_frame_3["102965"])
Application={editor=function()return false end,error=function(...)error(table.concat({...}," "))end}
function Vector3(x,y,z)return {x=x,y=y,z=z}end
function Rotation(...)return {...}end
WorldDefinition={_insert_instances=nop,_project_assign_unit_data=nop,init_done=nop,unload_packages=nop}
function WorldDefinition:world_dir()return self.path end
local native_environment_input
WorldDefinition._create_environment=function(_,data)native_environment_input=data;return "native-env"end
local dome_result
managers={environment_controller={set_dome_occ_params=function(_,corner,size,tex)dome_result={corner,size,tex}end}}
local f=assert(io.open(game.."/core/lib/utils/dev/editor/coreworlddefinition.lua","rb"))
local source=f:read("*a");f:close()
local a=assert(source:find("function WorldDefinition:_setup_projection_light(",1,true))
local b=assert(source:find("function WorldDefinition:setup_projection_light(",a+1,true))
assert(loadstring(source:sub(a,b-1)))()
WorldDefinition._setup_variations=function(_,u,d)return d.mesh_variation end
dofile("hooks/maps_u2/world.lua")
local W=WorldDefinition
local lighting=OriginalPackU2Maps.original_lighting
local function getmap(stage)
    return OriginalPackU2Maps.decode("assets/maps_u2/"..specs[stage][1]..".u2d",OriginalPackU2Maps.paths[stage])
end
local state={};local calls={};local missing_object=false;local property="omni"
local light={properties=function()return property end,set_projection_texture=function(_,tex,omni,apply)calls[#calls+1]={tex,omni,apply}end}
local unit={get_object=function()return not missing_object and light or nil end,unit_data=function()return state end}
local function loadworld(stage,alias)
    local data=getmap(stage)
    return setmetatable({_op_u2_id=alias or stage,_op_u2_data=data,
        _op_u2_lighting=lighting.capture(data,alias or stage),
        path="levels/"..data.path.."/"},{__index=W}),data
end
local baked,missing,spots=0,0,0
for stage in pairs(specs) do
    local w,data=loadworld(stage)
    local s=w._op_u2_lighting
    assert(s and s.stage==stage)
    for id,r in pairs(s.records)do
        if r.light then
            state.unit_id=id
            property=r.light=="ls_spot" and "spot" or "omni"
            -- Simulate native merge stripping the original field or
            -- assigning an unrelated modern mask. Restore using source.
            local d={unit_id=id,name=r.name,position=r.position,rotation=r.rotation}
            db["texture:"..w.path.."cube_lights/"..id]="wrong-modern-mask"
            local expected=r.explicit or registry[stage][tostring(id)]
            if r.explicit then db["texture:"..r.explicit]="shared-gobo" end
            local n=#calls
            w:_setup_projection_light(unit,d)
            if expected then
                eq(#calls,n+1);eq(calls[#calls][1],expected)
                assert(d.projection_light==nil and d.projection_textures==nil)
                if r.explicit then spots=spots+1 else baked=baked+1 end
            else eq(#calls,n);missing=missing+1 end
        end
    end
    local native_shape={position=Vector3(1,2,3),depth=1,width=1,height=1}
    local env={dome_occ_shapes={native_shape},environment_values={environment="native-sky"},effects={"preserved"}}
    eq(w:_create_environment(env),"native-env")
    eq(env.dome_occ_shapes[1],native_shape)
    if registry[stage].dome_occlusion then
        eq(native_environment_input.dome_occ_shapes,nil)
        eq(dome_result[1],s.dome.position);eq(dome_result[3],registry[stage].dome_occlusion)
    else eq(native_environment_input.dome_occ_shapes,env.dome_occ_shapes) end
    eq(native_environment_input.environment_values,env.environment_values)
    eq(native_environment_input.effects,env.effects)
end
eq(baked,671);eq(missing,43)
-- Bank aliases retain identical original projections but never override the
-- native renderer's occluder/recording helper or mismatching transforms.
local w,data=loadworld("firestarter_3","branchbank")
eq(w._op_u2_lighting.stage,"firestarter_3")
local id,r
for i,record in pairs(w._op_u2_lighting.records)do
    if record.light and not record.explicit and registry.firestarter_3[tostring(i)] then id,r=i,record;break end
end
assert(id and r)
state.unit_id=id
property=r.light=="ls_spot" and "spot" or "omni"
local d={unit_id=id,name=r.name,position=r.position,rotation=r.rotation,projection_light="lo_omni",
    projection_textures={lo_omni="modern-special"},lights={untouched=true},disable_shadows=true}
db["texture:modern-special"]="native"
local n=#calls
w:_setup_projection_light(unit,d);eq(calls[#calls][1],registry.firestarter_3[tostring(id)]);eq(#calls,n+1)
eq(d.projection_textures.lo_omni,"modern-special");eq(d.lights.untouched,true);eq(d.disable_shadows,true)
local relocated=copy(d);relocated.position=Vector3(r.position.x+100,r.position.y,r.position.z)
w:_setup_projection_light(unit,relocated);eq(calls[#calls][1],"modern-special")
-- Changed native model and native-only helpers keep their own behavior.
local renamed=copy(d);renamed.name="new_native_model"
w:_setup_projection_light(unit,renamed);eq(calls[#calls][1],"modern-special")
local helper={unit_id=105651,name="units/world/props/gym/stn_prop_camera/stn_int_take_camera",projection_light="lo_omni",projection_textures={lo_omni="modern-special"}}
w:_setup_projection_light(unit,helper);eq(calls[#calls][1],"modern-special")
-- A model with a changed light kind cannot receive the original texture.
local previous=property;property=property=="omni" and "spot" or "omni"
n=#calls;w:_setup_projection_light(unit,d);eq(#calls,n);property=previous
-- Missing native light object is safe; never apply an alias to a new model.
missing_object=true;n=#calls;w:_setup_projection_light(unit,d);eq(#calls,n);missing_object=false
-- New projection on an otherwise unchanged U2 unit is not historical.
local noid,no
for i,record in pairs(w._op_u2_lighting.records)do if not record.light then noid,no=i,record;break end end
n=#calls
w:_setup_projection_light(unit,{unit_id=noid,name=no.name,position=no.position,rotation=no.rotation,
projection_light="lo_omni",projection_textures={lo_omni="modern-special"}})
eq(#calls,n)
-- Retain scope for delayed original units after WorldDefinition:init_done.
w._op_u2_data=nil
w:_setup_projection_light(unit,d);eq(calls[#calls][1],registry.firestarter_3[tostring(id)])
-- No effect on actual native fallback or non-ported levels.
w._op_u2_lighting=nil;w._op_u2_id=nil
w:_setup_projection_light(unit,d);eq(calls[#calls][1],"modern-special")
local env={dome_occ_shapes={{position=Vector3(0,0,0),width=1,height=2,depth=3}}}
dome_result=nil;w:_create_environment(env);eq(native_environment_input,env);eq(dome_result,nil)
for alias,stage in pairs({watchdogs_1_night="watchdogs_1",watchdogs_2_day="watchdogs_2",welcome_to_the_jungle_1_night="welcome_to_the_jungle_1"})do
    local a=loadworld(stage,alias);eq(a._op_u2_lighting.stage,stage)
end
-- Ignore known stale open variation only on the same historical units.
local fw=loadworld("framing_frame_1")
local wall="units/payday2/architecture/com_int_gallery/com_int_gallery_wall_painting_4m"
local noseq={damage=function()return nil end}
local oldflag={name=wall,mesh_variation="open",unit_id=100420}
eq(fw:_setup_variations(noseq,oldflag),nil);eq(oldflag.mesh_variation,nil)
assert(messages[#messages]:find("FRAMING_GEOMETRY",1,true))
local seq={damage=function()return {has_sequence=function()return true end}end}
eq(fw:_setup_variations(seq,{name=wall,mesh_variation="open",unit_id=100420}),"open")
print("PASS 693 exact registrations, 671 authored baked projections, "..spots.." shared spots, 43 missing original masks, all 22 available domes, level aliases, native merge safety, fallback and delayed units")
