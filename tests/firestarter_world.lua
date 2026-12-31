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
-- The native legacy WorldHolder builds the culling octree only after
-- the world layer creation. Mock the same engine method and verify it
-- runs only on the reconstructed third day, after the architecture exists.
World={culling_octree=function()
    return {build_tree=function()
        local world=assert(managers.worlddefinition)
        assert(world._op_u2_id=="firestarter_3")
        assert(world:get_unit(100552) and world:get_unit(100186))
        assert(counts.brush==966)
        counts.octree=(counts.octree or 0)+1
    end}
end}

local object=stub({name=function()return "a" end,properties=function()return "omni" end,
    set_projection_texture=function(_,texture) assert(texture) counts.light=counts.light+1 end})
local ext={has_sequence=yes}
local visible_changes=0
local function new_model()
    return {skip=false,set_skip_occlusion=function(self,v)self.skip=v end}
end
stock_dofile(game.."lib/managers/occlusionmanager.lua")
local occlusion=setmetatable({},{__index=_OcclusionManager})
occlusion:init()
local unit=stub({unit_data=function(self)return self.data end,set_editor_id=function(self,id)self.id_=id end,
    damage=function()return ext end,get_object=function()return object end,
    key=function(self)return self.id_ or tostring(self)end,
    visible=function(self)return self.shown~=false end,
    occluded=function(self)return true end,
    set_visible=function(self,value)visible_changes=visible_changes+1;self.shown=value end,
    get_objects_by_type=function(self,kind)self.model=rawget(self,"model") or new_model();return {self.model} end,
    wire_data=function()return {}end,orientation_object=function()return object end,
    id=function()return -1 end})
local function spawn(name,pos,rot)
    assert(type(name)=="string" and pos.z and #rot==4)
    return setmetatable({data={},name_=name,pos=pos,rot=rot},{__index=unit})
end
CoreUnit={safe_spawn_unit=spawn}
CoreMath={wire_set_midpoint=function()counts.wires=counts.wires+1 end}
MassUnitManager={delete_all_units=noop,can_spawn_unit=function(_,name)return data.brush[name]~=nil end,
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
    occlusion=occlusion,
    groupai=stub(),ai_data=stub(),sequence=stub(),
    sound_environment=stub({add_area=function()counts.sounds=counts.sounds+1 end}),
    environment_controller=stub({set_dome_occ_params=function(_,corner,size,path)assert(path:match("dome_occlusion$")) counts.dome=true end}),
    viewport=stub({set_default_environment=function(_,name)counts.env=name end}),
    navigation={set_load_data=function(_,nav)assert(nav==data["nav_manager_data.nav_data"])end},
    worldcamera={load=function(_,cam)assert(cam==data["world_cameras.world_cameras"])end}}
local function count(t)local n=0 for _ in pairs(t) do n=n+1 end return n end
for _,role in ipairs({"host","client"}) do
    Network={is_server=function()return role=="host"end}
    for day=1,3 do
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
        assert(loaded[path..({"env/env","background/background","pc_only/pc_only"})[day]])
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
        assert(counts.brush==({1144,63,966})[day] and counts.wires==(day==1 and 16 or 0))
        assert(counts.groups==({1,5,8})[day] and counts.sounds==({10,11,18})[day])
        assert(counts.light==projected and counts.dome)
        assert(world:sky_rotation_modifier()==({57,94,222})[day] and counts.env==map.environment.environment_values.environment)
        local cover=world:get_cover_data()
        assert((counts.octree or 0)==(day==3 and 1 or 0))
        if day==3 then
            local cfg=assert(world._op_u2_bank_visibility)
            assert(cfg.protected==1445 and cfg.removed>0)
            assert(data["world.world"].portal.unit_groups.escape_long.ids[103600])
            assert(not counts.portal_groups.escape_long[103600])
            assert(counts.portal_groups.back_hall[102526])
            local facade=assert(world:get_unit(103600))
            assert(facade.model.skip)
            for _,id in ipairs({100000,100001,100552,102698,103318}) do
                local street=assert(world:get_unit(id))
                assert(cfg.ids[id]:match("/architecture/str/"))
                assert(street.model.skip and not occlusion:is_occluded(street))
                assert(occlusion:skip_units()[street:key()]==1)
                -- Simulate the native post-world activation resetting the flag.
                street.model.skip=false
            end
            -- A real mission hide stays hidden. No set_visible(true) or
            -- script/slot changes are made by the rendering compatibility.
            facade:set_visible(false)
            local changes=visible_changes
            world:init_done()
            assert(not facade:visible() and changes==visible_changes)
            for _,id in ipairs({100000,100001,100552,102698,103318}) do
                local street=assert(world:get_unit(id))
                assert(street.model.skip and occlusion:skip_units()[street:key()]==1)
            end
        else
            assert(not world._op_u2_bank_visibility)
            assert(not next(occlusion:skip_units()))
            world:init_done()
        end
        assert(world:get_cover_data()==cover)
        world:unload_packages()
        assert(not world._op_u2_bank_octree_rebuilt)
        assert(not next(occlusion:skip_units()))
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
-- Day 3 potted vegetation participates in a navigation-obstacle and
-- disable-unit mission sequence. It must never be removed as decor.
local linked="units/payday2/vegetation/com_veg_plant_green/com_veg_plant_green_potted"
missing={[linked]=true}
w=select_day(3)
assert(not w._op_u2_data and w._op_u2_firestarter_fallback=="firestarter_3")
assert(logged("REQUIRED missing "..linked))
w:init_done();w:unload_packages()
PackageManager.has,DB.has=oldhas,olddb
print("PASS: reported missing bush keeps 4117 original statics and 1333 mission elements; multi-decor/multi-required paths and referenced plants protected")
