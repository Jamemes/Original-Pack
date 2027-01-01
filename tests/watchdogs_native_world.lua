-- Exercise Watchdogs 250.1 WorldDefinition:create("all") with instrumented engine services.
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
MassUnitManager={delete_all_units=noop,load=function(_,path)assert(path:match("stage_[123]/massunit$"));counts.native_brush=(counts.native_brush or 0)+1 end,can_spawn_unit=function(_,name)return data.brush[name]~=nil end,
    spawn_unit=function(_,name,p,r)counts.brush=counts.brush+1 return spawn(name,p,r)end}
local wire="units/wire/wire_01"
DB={has=yes,is_bundled=yes}
PackageManager={has=function(_,kind,name)return (name~=wire and not name:find("/op_u2_",1,true)) or loaded[name] end,loaded=function(_,name)return loaded[name]end,
    package_exists=yes,load=function(_,name)loaded[name]=true end,unload=function(_,name)loaded[name]=nil end,
    unit_data=function()return {network_sync=function()return "none" end} end}
Wind=stub()
LightIntensityDB=stub()
managers={dyn_resource={load=function(_,_,name)loaded[name]=true end,
    unload=function(_,_,name)assert(loaded[name])loaded[name]=nil end},
    portal=stub({add_effect=function(_,effect) counts.effects[#counts.effects+1]=effect end,add_unit_group=function(_,name)
        counts.groups=counts.groups+1
        counts.portal_groups=counts.portal_groups or {}
        return stub({set_ids=function(_,ids)counts.portal_groups[name]=ids end})
    end}),
    groupai=stub(),ai_data=stub(),sequence=stub(),
    sound_environment=stub({add_area=function()counts.sounds=counts.sounds+1 end}),
    environment_controller=stub({set_dome_occ_params=function(_,corner,size,path)assert(path:match("dome_occlusion$")) counts.dome=true end}),
    viewport=stub({set_default_environment=function(_,name)counts.env=name end}),
    navigation={set_load_data=function(_,nav)assert(nav==data["nav_manager_data.nav_data"])end},
    worldcamera={load=function(_,cam)assert(cam)end}}
local function count(t)local n=0 for _ in pairs(t) do n=n+1 end return n end


local fixture=assert(arg[2],"Pass actual 250.1 Watchdogs fixture directory")
local expected={3134,3298}
local expected_elements={773,770}
local expected_wires={83,67}
local expected_brush={1487,796}
local expected_match={3049,3184}
local expected_groups={0,3}
local base_has=PackageManager.has
local missing={}
local logs={}
log=function(msg)logs[#logs+1]=msg end
local function logged(term)
    for _,m in ipairs(logs) do if m:find(term,1,true) then return true end end
    return false
end
PackageManager.has=function(self,kind,name)
    if missing[name] then return false end
    return base_has(self,kind,name)
end
DB.has=function(self,kind,name) return not missing[name] end
local function setup(day,alternate)
    local path="narratives/h_watchdogs/stage_"..day
    local level=day==1 and (alternate and "watchdogs_1_night" or "watchdogs_1")
        or (alternate and "watchdogs_2_day" or "watchdogs_2")
    local modern=OriginalPackU2Maps.decode(fixture.."/native_day_"..day..".u2d",path)
    Global={level_data={level_id=level},game_settings={level_id=level}}
    tweak_data={levels={[level]={env_params=alternate and {environment="alternate_environment"} or nil}}}
    local native_world=modern["world.world"]
    local native_continents=modern["continents.continents"]
    PackageManager.script_data=function(_,kind,file)
        return assert(modern[file:sub(#("levels/"..path.."/")+1).."."..kind],file)
    end
    managers.worldcamera.load=function(_,cam) assert(cam==modern["world_cameras.world_cameras"]) end
    local defs,excluded={},{}
    local night=(day==2 and not alternate) or (day==1 and alternate)
    local off=night and "day_only" or "night_only"
    for name,meta in pairs(native_continents) do
        if not meta.editor_only and name~=off then defs[name]=modern[name.."/"..name..".continent"]
        else excluded[name]=true end
    end
    counts,loaded={light=0,brush=0,groups=0,wires=0,sounds=0,effects={}},{}
    logs={};data={brush={}}
    local w=setmetatable({_world_dir="levels/"..path.."/",_definition=native_world,
        _continents=native_continents,_continent_definitions=defs,_excluded_continents=excluded,
        _ignore_spawn_list={},_massunit_replace_names={},_replace_names={},_all_units={},_trigger_units={},
        _synced_unit_interactions={},_use_unit_callbacks={},_termination_counter=0,_continent_packages={}},W)
    managers.worlddefinition=w
    return w,modern,level
end
OriginalPackU2WatchdogsContainerReady=true
OriginalPackU2WatchdogsWallReady=true
for _,role in ipairs({"host","client"}) do
    Network={is_server=function() return role=="host" end}
    for day=1,2 do
        for _,alternate in ipairs({false,true}) do
            missing={}
            local w,modern,level=setup(day,alternate)
            local native_env=modern["world.world"].environment
            local native_portal=modern["world.world"].portal
            w:_insert_instances()
            data=assert(w._op_u2_data,table.concat(logs,"\n"))
            assert(w._op_u2_id==level)
            assert(w._definition.environment==native_env)
            assert(w._definition.portal~=native_portal)
            assert(not w._continent_definitions.day_only and not w._continent_definitions.night_only
                and not w._continent_definitions.collision)
            if day==2 then
                for k,v in pairs(w._definition.portal.unit_groups) do
                    if k~="_meta" then assert(v.shapes==native_portal.unit_groups[k].shapes) end
                end
            end
            local s=w._op_watchdogs_native_stats
            assert(s.same>=expected_match[day],s.same)
            assert(logged("WATCHDOGS_NATIVE") and logged("ACTIVE "..level))
            local byid={}
            local refs=0
            for k,m in pairs(data) do
                if k:match("/[^/]+%.mission$") and not k:match("^editor_only/") then
                    for _,script in pairs(m) do
                        for _,e in ipairs(script.elements or {}) do assert(not byid[e.id]);byid[e.id]=e end
                    end
                end
            end
            assert(count(byid)==expected_elements[day],count(byid))
            for _,e in pairs(byid) do
                for _,link in ipairs(e.values.on_executed or {}) do assert(byid[link.id],link.id);refs=refs+1 end
            end
            if day==1 then
                assert(byid[100733].editor_name=="spawnCoke" and #byid[100733].values.on_executed==9)
                assert(byid[101455].values.amount==9 and not byid[103033] and not byid[103032])
            else
                assert(not byid[104004] and not byid[104015] and not byid[104001])
            end
            local mm=MissionManager;MissionManager={_serialize_to_script=function()return "native" end}
            stock_dofile("hooks/maps_u2/mission.lua")
            assert(MissionManager:_serialize_to_script("mission",w:world_dir().."mission")==data["mission.mission"])
            assert(MissionManager:_serialize_to_script("mission",w:world_dir().."world/world")==data["world/world.mission"])
            MissionManager=mm
            assert(w:create("all",Vector3()))
            assert(count(w._all_units)==expected[day]+expected_wires[day],count(w._all_units))
            assert(counts.wires==expected_wires[day] and not counts.native_brush and counts.brush==expected_brush[day])
            assert(counts.groups==expected_groups[day])
            local expect_env=day==1 and "environments/pd2_env_mid_day/pd2_env_mid_day" or "environments/pd2_env_night/pd2_env_night"
            assert(counts.env==expect_env,tostring(counts.env))
            local n_alias=0
            for _,layer in pairs(w._continent_definitions) do
                for _,r in ipairs(layer.statics) do
                    local u=r.unit_data
                    if u.name:find("/op_u2_",1,true) then n_alias=n_alias+1 end
                    local instance=assert(w:get_unit(u.unit_id),u.unit_id)
                    assert(instance.name_==u.name and instance.pos==u.position and instance.rot==u.rotation)
                end
            end
            assert(n_alias==(day==2 and 194 or 0),n_alias)
            if day==2 then assert(logged("WATCHDOGS_WALL_RESTORE")) end
            if day==2 then assert(logged("WATCHDOGS_CONTAINERS")) end
            assert(w:get_cover_data()==data["cover_data.cover_data"])
            w:init_done()
            assert(logged("WATCHDOGS_STATIC_AUDIT editor-filtered 0 / delayed 0 / network-filtered 0 / unexplained 0"))
            w:unload_packages()
            assert(not next(loaded) and not w._op_watchdogs_native_stats)
            print("PASS Watchdogs",day,role,alternate and "variant" or "original",expected[day],count(byid),refs,s.same,s.aliases,counts.brush)
        end
    end
end
-- Test exact fallback names when stock U2 assets are absent from the current DB.
Network={is_server=yes}
local old_pole="units/world/props/desert/des_prop_str_electric_pole/des_prop_str_electric_pole"
local new_pole="units/payday2/props/ind_prop_alley_electric_pole/ind_prop_alley_electric_pole"
local old_wall="units/payday2/architecture/ind/ind_ext_dock_bld/ind_ext_dock_bld_4x2_indoor_wall"
local old_civ="units/characters/civilians/casual_male_2/casual_male_2"
local old_cone="units/payday2/props/ind_prop_light_cones/ind_prop_light_cones_docks"
local old_shield="units/characters/enemies/shield/shield"
local new_shield="units/payday2/characters/ene_shield_2/ene_shield_2"
missing={[old_pole]=true,[old_wall]=true,[old_civ]=true,[old_shield]=true}
local w=setup(1);w:_insert_instances();data=assert(w._op_u2_data,table.concat(logs,"\n"))
assert(w._op_watchdogs_native_stats.renamed==17 and w._op_watchdogs_native_stats.civ==1
    and w._op_watchdogs_native_stats.shields==2)
for _,e in ipairs(data["world/world.mission"].default.elements) do
    if e.id==101279 or e.id==101280 then assert(e.values.enemy==new_shield) end
end
assert(not data.dependencies[old_shield] and data.dependencies[new_shield])
for _,r in ipairs(w._continent_definitions.world.statics) do
    assert(r.unit_data.name~=old_pole and r.unit_data.name~=old_wall)
end
w:unload_packages()
missing={[old_pole]=true,[old_cone]=true}
w=setup(2);w:_insert_instances();data=assert(w._op_u2_data,table.concat(logs,"\n"))
assert(w._op_watchdogs_native_stats.renamed==19)
w:unload_packages()
missing={}
w=setup(1);local original=w._continent_definitions
table.remove(original.world.statics)
w:_insert_instances()
assert(not w._op_u2_data and w._continent_definitions==original and logged("fingerprint mismatch"))
print("PASS Watchdogs confirmed asset renames and fail-closed native fingerprint")
