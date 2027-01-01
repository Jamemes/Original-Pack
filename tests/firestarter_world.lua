-- Exercise 250.1 WorldDefinition:create("all") with instrumented engine services.
local game=assert(arg[1]).."/"
local function noop() end
local function yes() return true end
local function no() return false end
function class(base) local t={super=base} t.__index=t return setmetatable(t,{__index=base}) end
core={module=noop,import=noop}
CoreClass={override_class=noop}
Application={editor=no,check_termination=noop,cleanup_thread_garbage=noop,error=function(_,msg)error(msg)end}
Idstring=tostring
string.key=tostring
string.id=tostring
ModPath=""
function alive(v)return v~=nil end
local vector={__add=function(a,b)return Vector3(a.x+b.x,a.y+b.y,a.z+b.z)end}
function Vector3(x,y,z)return setmetatable({x=x or 0,y=y or 0,z=z or 0},vector)end
function Rotation(...)return {...} end
dofile(game.."core/lib/utils/dev/editor/coreworlddefinition.lua")
CoreWorldDefinition={WorldDefinition=WorldDefinition}
WorldDefinition=nil
dofile(game.."lib/utils/dev/editor/worlddefinition.lua")
MissionManager={_op_u2_mission=true}
-- Native SuperBLT discards dofile returns. Exercise that exact loader,
-- not desktop Lua's returning implementation.
local stock_dofile=dofile
dofile=function(path) stock_dofile(path) end
dofile("hooks/maps_u2/world.lua")
local W=WorldDefinition
-- Any non-Firestarter level still executes the regular lifecycle.
PackageManager={loaded=function() return false end}
local unrelated=setmetatable({_continent_packages={},_continent_definitions={}},W)
unrelated:init_done();unrelated:unload_packages()
print("PASS: unrelated native world lifecycle under SuperBLT dofile")

local function stub(t)return setmetatable(t or {},{__index=function()return noop end})end
local data,counts,loaded,requested
local object=stub({name=function()return "a" end,properties=function()return "omni" end,
    set_projection_texture=function(_,texture) assert(texture) counts.light=counts.light+1 end})
local ext={has_sequence=yes}
local unit=stub({unit_data=function(self)return self.data end,set_editor_id=function(self,id)self.id_=id end,
    damage=function()return ext end,get_object=function()return object end,
    key=function(self)return self.id_ or tostring(self)end,
    wire_data=function()return {}end,orientation_object=function()return object end,
    id=function()return -1 end})
local function spawn(name,pos,rot)
    assert(type(name)=="string" and pos.z and #rot==4)
    return setmetatable({data={},name_=name,pos=pos,rot=rot},{__index=unit})
end
CoreUnit={safe_spawn_unit=spawn}
CoreMath={wire_set_midpoint=function()counts.wires=counts.wires+1 end}
MassUnitManager={delete_all_units=noop,load=function(_,path)assert(path:match("stage_3/massunit$"));counts.native_brush=(counts.native_brush or 0)+1 end,can_spawn_unit=function(_,name)return data.brush[name]~=nil end,
    spawn_unit=function(_,name,p,r)counts.brush=counts.brush+1 return spawn(name,p,r)end}
local wire="units/wire/wire_01"
DB={has=yes,is_bundled=yes}
PackageManager={has=function(_,kind,name)return name~=wire or loaded[name] end,loaded=function(_,name)return loaded[name]end,
    package_exists=yes,load=function(_,name)loaded[name]=true end,unload=function(_,name)loaded[name]=nil end,
    unit_data=function()return {network_sync=function()return "none" end} end}
Wind=stub()
LightIntensityDB=stub()
managers={dyn_resource={load=function(_,_,name)assert(name==wire) loaded[name]=true end,
    unload=function(_,_,name)assert(loaded[name])loaded[name]=nil end},
    portal=stub({add_unit_group=function(_,name)
        counts.groups=counts.groups+1
        counts.portal_groups=counts.portal_groups or {}
        return stub({set_ids=function(_,ids)counts.portal_groups[name]=ids end})
    end}),
    groupai=stub(),ai_data=stub(),sequence=stub(),
    sound_environment=stub({add_area=function()counts.sounds=counts.sounds+1 end}),
    environment_controller=stub({set_dome_occ_params=function(_,corner,size,path)assert(path:match("dome_occlusion$")) counts.dome=true end}),
    viewport=stub({set_default_environment=function(_,name)counts.env=name end}),
    navigation={set_load_data=function(_,nav)assert(nav==data["nav_manager_data.nav_data"])end},
    worldcamera={load=function(_,cam)assert(cam==data["world_cameras.world_cameras"])end}}
local function count(t)local n=0 for _ in pairs(t) do n=n+1 end return n end
for _,role in ipairs({"host","client"}) do
    Network={is_server=function()return role=="host"end}
    for day=1,2 do
        local id="firestarter_"..day
        Global={level_data={level_id=id}}
        local path="levels/"..OriginalPackU2Maps.paths[id].."/"
        local world=setmetatable({_world_dir=path,_definition={environment={}},_continent_definitions={world={}},
            _ignore_spawn_list={},_replace_names={},_all_units={},_trigger_units={},_synced_unit_interactions={},
            _use_unit_callbacks={},_termination_counter=0,_continent_packages={}},W)
        managers.worlddefinition=world
        counts,loaded={light=0,brush=0,groups=0,wires=0,sounds=0},{}
        data={brush={}}
        world:_insert_instances()
        data=assert(world._op_u2_data)
        assert(loaded[path..({"env/env","background/background"})[day]])
        local map=data["world.world"]
        local expected,projected=0,0
        for name,meta in pairs(data["continents.continents"]) do
            if not meta.editor_only then
                for _,r in ipairs(data[name.."/"..name..".continent"].statics) do
                    local u=r.unit_data
                    if u.projection_light and (u.projection_textures or OriginalPackU2Maps.firestarter_light_ids[id][u.unit_id]) then projected=projected+1 end
                    expected=expected+1
                end
            end
        end
        assert(world:create("all",Vector3()))
        local got=0
        for _,layer in pairs(world._continent_definitions) do
            for _,r in ipairs(layer.statics) do
                local u=r.unit_data
                local inst=assert(world:get_unit(u.unit_id))
                assert(inst.pos==u.position and inst.rot==u.rotation and inst.name_==u.name)
                got=got+1
            end
        end
        assert(got==expected and count(world._all_units)==expected+counts.wires)
        assert(counts.brush==({1144,63})[day] and counts.wires==(day==1 and 16 or 0))
        assert(counts.groups==({1,5})[day] and counts.sounds==({10,11})[day])
        assert(counts.light==projected and counts.dome)
        assert(world:sky_rotation_modifier()==({57,94})[day] and counts.env==map.environment.environment_values.environment)
        local cover=world:get_cover_data()
        world:init_done()
        assert(world:get_cover_data()==cover)
        world:unload_packages()
        assert(not next(loaded))
        print("PASS",role,id,got,"statics",counts.wires,"wires",counts.brush,"brush",counts.light,"projectors",#cover.positions,"covers")
    end
end

-- Reproduce the hard "missing unit" paths. A missing first-day isolated
-- sky/backdrop won't discard the whole world; missing gameplay geometry
-- must select the native path before spawning any authored placements.
local oldhas, olddb = PackageManager.has, DB.has
local missing={}
PackageManager.has=function(self,kind,name) if missing[name] then return false end return oldhas(self,kind,name) end
DB.has=function(self,kind,name) return not missing[name] end
local logs={}
log=function(msg) logs[#logs+1]=msg end
local function logged(term)
    for _,message in ipairs(logs) do if message:find(term,1,true) then return true end end
    return false
end
local function select_day(day)
    Global={level_data={level_id="firestarter_"..day}}
    counts,loaded={light=0,brush=0,groups=0,wires=0,sounds=0},{}
    data={brush={}}
    logs={}
    local w=setmetatable({_world_dir="levels/narratives/h_firestarter/stage_"..day.."/",_definition={environment={}},
        _continent_definitions={world={}},_ignore_spawn_list={},_replace_names={},_all_units={},_trigger_units={},
        _synced_unit_interactions={},_use_unit_callbacks={},_termination_counter=0,_continent_packages={}},W)
    managers.worlddefinition=w
    w:_insert_instances()
    return w
end
local planet="units/test/jocke/oneplanetorulethemall"
missing={[planet]=true}
local w=select_day(1)
assert(w._op_u2_id=="firestarter_1" and #w._continent_definitions.env.statics==2)
w:init_done();w:unload_packages()
-- Exact user log: the single unavailable bush is static unit ID 100132.
-- Other 3039 world statics, all 3 env objects, other layers, mission and
-- 16 wires must still be selected and constructed by the native entry.
local bush="units/world/vegetation/bush/bushthickleaves/bush_thickleaves_02"
missing={[bush]=true}
w=select_day(1)
assert(w._op_u2_id=="firestarter_1" and #w._continent_definitions.world.statics==3039)
assert(logged("optional original unavailable "..bush) and logged("ACTIVE firestarter_1") and not logged("FALLBACK"))
data=assert(w._op_u2_data)
assert(#data["world/world.mission"].default.elements==1333)
assert(w:create("all",Vector3()))
assert(not w:get_unit(100132) and count(w._all_units)==4117+16)
assert(counts.wires==16 and counts.brush==1144 and #w:get_cover_data().positions==467)
w:init_done();w:unload_packages()
-- Reproduce every unavailable resource reported by the user in 0.1.45
-- simultaneously. The two old removed ceiling fixture unit IDs are
-- unreferenced decorative statics, with no serialized lights. All other
-- original locations and mission elements must still be created.
local lamp="units/payday2/props/air_prop_terminal_lamp_ceiling/air_prop_terminal_lamp_ceiling"
missing={[bush]=true,
    ["units/world/vegetation/bush/bushthickleaves/bush_thickleaves_03"]=true,
    ["units/world/vegetation/bush/bushthickleaves/bush_thickleaves_04"]=true,
    ["units/world/vegetation/bush/bushthickleaves/bush_thickleaves_05"]=true,
    [lamp]=true}
w=select_day(1)
assert(w._op_u2_id=="firestarter_1" and #w._continent_definitions.world.statics==3034)
assert(#w._continent_definitions.env.statics==3)
assert(logged("optional original unavailable "..lamp) and logged("ACTIVE firestarter_1") and not logged("FALLBACK"))
data=assert(w._op_u2_data)
assert(#data["world/world.mission"].default.elements==1333)
assert(w:create("all",Vector3()))
assert(not w:get_unit(100637) and not w:get_unit(101633))
assert(count(w._all_units)==4112+16)
assert(counts.wires==16 and counts.brush==1144 and #w:get_cover_data().positions==467)
w:init_done();assert(logged("WORLD_READY firestarter_1"));w:unload_packages()
print("PASS: all 5 unavailable resource types from 0.1.45 log retain 4112 original statics, all 1333 mission elements and scenery")

-- Concurrent missing other bush and baked nav helper cannot reset the
-- whole world either; preserve the authentic records for available units.
missing={[bush]=true,["units/world/vegetation/bush/bushthickleaves/bush_thickleaves_03"]=true,
    ["units/dev_tools/level_tools/ai_coverpoint"]=true}
w=select_day(1)
assert(w._op_u2_id=="firestarter_1" and not logged("FALLBACK"))
assert(#w._continent_definitions.world.statics==3037 and #w._continent_definitions.editor_only.statics==609)
assert(logged("unavailable optional resource types 3"))
w:init_done();w:unload_packages()
-- Collect every missing critical dependency in a single normal result
-- instead of a FATAL assert and nil error under SuperBLT's pcall.
local weapon="units/payday2/equipment/gen_interactable_weapon_case_2x1/gen_interactable_weapon_case_2x1"
local wall="units/payday2/architecture/ind/ind_cinderblock_wall_4m_a"
missing={[weapon]=true,[wall]=true}
w=select_day(1)
assert(not w._op_u2_data and w._op_u2_firestarter_fallback=="firestarter_1")
assert(logged("REQUIRED missing "..weapon) and logged("REQUIRED missing "..wall))
assert(logged("FALLBACK firestarter_1 / missing required resources (2)"))
w:init_done();w:unload_packages()
-- Day 3 with an unexpected native world must stay native before any
-- historical placement or renderer field is committed.
local linked="units/payday2/vegetation/com_veg_plant_green/com_veg_plant_green_potted"
missing={[linked]=true}
w=select_day(3)
assert(not w._op_u2_data and not w._op_u2_id and w._op_u2_firestarter_fallback=="firestarter_3")
assert(logged("REQUIRED missing "..linked))
w:init_done();w:unload_packages()
missing={}
w=select_day(3)
assert(not w._op_u2_id and logged("native bank continents unavailable"))
w:init_done();w:unload_packages()
-- An optional fixture is built offline from the user-supplied current
-- stage_3 files, without including modern game data in the mod.
if arg[2] then
    for _,level in ipairs({"firestarter_3","branchbank"}) do
    for _,role in ipairs({"host","client"}) do
        Network={is_server=function()return role=="host"end}
        local modern=OriginalPackU2Maps.decode(arg[2],"narratives/h_firestarter/stage_3")
        PackageManager.script_data=function(_,kind,path)
            local filename=path:sub(#"levels/narratives/h_firestarter/stage_3/"+1).."."..kind
            return assert(modern[filename],filename)
        end
        managers.worldcamera.load=function(_,cam) assert(cam==modern["world_cameras.world_cameras"]) end
        local native_world=modern["world.world"]
        local native_env,native_portal=native_world.environment,native_world.portal
        local native_continents=modern["continents.continents"]
        Global={level_data={level_id=level},game_settings={level_id=level}}
        tweak_data={levels={[level]={}}}
        counts,loaded={light=0,brush=0,groups=0,wires=0,sounds=0},{}
        logs={}
        local world=setmetatable({_world_dir="levels/narratives/h_firestarter/stage_3/",_definition=native_world,
            _continents=native_continents,_continent_definitions={world=modern["world/world.continent"],pc_only=modern["pc_only/pc_only.continent"]},
            _ignore_spawn_list={},_replace_names={},_all_units={},_trigger_units={},_synced_unit_interactions={},
            _use_unit_callbacks={},_termination_counter=0,_continent_packages={}},W)
        managers.worlddefinition=world
        data={brush={}}
        world:_insert_instances()
        data=assert(world._op_u2_data)
        assert(world._op_u2_id==level and world._definition==native_world)
        assert(world._definition.environment==native_env and world._continents==native_continents)
        assert(world._definition.portal~=native_portal and world._definition.portal.unit_groups.back_hall.shapes==native_portal.unit_groups.back_hall.shapes)
        assert(world._op_bank_native_stats.same>=3200 and world._op_bank_native_stats.occluders==1)
        local camera_extra=level=="firestarter_3" and 1 or 0
        assert(#world._continent_definitions.world.statics==3106+camera_extra and #world._continent_definitions.pc_only.statics==412)
        assert(world._op_bank_native_stats.recording_helper==camera_extra)
        local script=level=="branchbank" and "standalone" or "default"
        local found=false
        for path,mission in pairs(data) do
            if path:match("%.mission$") and type(mission)=="table" and mission[script] and mission[script].elements then
                found=found or #mission[script].elements>0
            end
        end
        assert(found,script)
        assert(world:create("all",Vector3()))
        assert(not world:get_unit(104496))
        local occ=assert(world:get_unit(104326))
        assert(occ.pos.x==-3200 and occ.pos.y==2800 and occ.pos.z==-350 and occ.name_=="units/payday2/mockup/occluder_branchbank")
        assert(count(world._all_units)==3518+camera_extra and counts.native_brush==1 and counts.brush==0 and counts.groups==8)
        if camera_extra==1 then
            local helper=assert(world:get_unit(105651))
            assert(helper.name_=="units/world/props/gym/stn_prop_camera/stn_int_take_camera")
            assert(helper.pos.z==100)
            local elements={}
            for _,e in ipairs(data["world/world.mission"].default.elements) do elements[e.id]=e end
            assert(elements[102144].values.on_executed[1].id==102146 and elements[102144].values.on_executed[1].delay==90)
            local t=elements[102146].values.trigger_list
            assert(#t==2 and t[1].notify_unit_id==100785 and t[2].notify_unit_id==105651
                and t[2].notify_unit_sequence=="interaction_enable")
            local l=elements[102149].values.sequence_list
            assert(#l==1 and l[1].unit_id==105651 and l[1].sequence=="interact")
            assert(elements[102149].values.on_executed[1].id==102073 and elements[102149].values.on_executed[4].id==101320)
        else
            assert(not world:get_unit(105651))
        end
        assert(world:get_cover_data()==data["cover_data.cover_data"])
        assert(logged("BANK_NATIVE native occluder 104326"))
        local old_mm=MissionManager
        MissionManager={_serialize_to_script=function(_,kind,path) return modern["mission.mission"] end}
        stock_dofile("hooks/maps_u2/mission.lua")
        assert(MissionManager:_serialize_to_script("mission",world:world_dir().."mission")==data["mission.mission"])
        assert(MissionManager:_serialize_to_script("mission",world:world_dir().."world/world")==data["world/world.mission"])
        MissionManager=old_mm
        print("BANK_NATIVE",world._op_bank_native_stats.same,world._op_bank_native_stats.changed,world._op_bank_native_stats.projections)
        world:init_done();world:unload_packages()
        assert(not world._op_bank_native_stats and not next(loaded))
        print("PASS actual 250.1 bank fixture",level,role,3518+camera_extra,"placements, current occluder, recording compatibility and native massunit")
    end
    end
end
PackageManager.has,DB.has=oldhas,olddb
print("PASS: reported missing bush keeps 4117 original statics and 1333 mission elements; multi-decor/multi-required paths and referenced plants protected")
