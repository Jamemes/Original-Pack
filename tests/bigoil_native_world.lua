-- Exercise Big Oil 250.1 WorldDefinition:create("all") with instrumented engine services.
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
PackageManager={has=function(_,kind,name)return name~=wire or loaded[name] end,loaded=function(_,name)return loaded[name]end,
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
    viewport=stub({preload_environment=function(_,name)
        assert(name~="environments/pd2_env_morning/pd2_env_morning","legacy environment not loaded by 250.1 stage")
        counts.preloaded=name
    end,set_default_environment=function(_,name)counts.env=name end}),
    navigation={set_load_data=function(_,nav)assert(nav==data["nav_manager_data.nav_data"])end},
    worldcamera={load=function(_,cam)assert(cam)end}}
local function count(t)local n=0 for _ in pairs(t) do n=n+1 end return n end



local fixture=assert(arg[2],"Pass actual 250.1 Big Oil fixture directory")
local expected={2287,3209}
local expected_elements={1242,1466}
local expected_wires={41,0}
local expected_brush={1860,1139}
local expected_match={106,2983}
local expected_groups={2,0}
local base_has=PackageManager.has
local missing={}
local logs={}
log=function(msg)logs[#logs+1]=msg end
local function logged(term)
    for _,m in ipairs(logs) do if m:find(term,1,true) then return true end end
    return false
end
PackageManager.has=function(self,kind,name) if missing[name] then return false end return base_has(self,kind,name) end
DB.has=function(self,kind,name) return not missing[name] end
local function setup(day,alternate)
    local path="narratives/e_welcome_to_the_jungle/stage_"..day
    local level="welcome_to_the_jungle_"..day..(alternate and "_night" or "")
    local modern=OriginalPackU2Maps.decode(fixture.."/native_day_"..day..".u2d",path)
    Global={level_data={level_id=level},game_settings={level_id=level}}
    tweak_data={levels={[level]={env_params=alternate and {environment="alternate_environment"} or nil}}}
    local native_world=modern["world.world"]
    local native_continents=modern["continents.continents"]
    PackageManager.script_data=function(_,kind,file)
        return assert(modern[file:sub(#("levels/"..path.."/")+1).. "."..kind],file)
    end
    managers.worldcamera.load=function(_,cam) assert(cam==modern["world_cameras.world_cameras"]) end
    local defs,excluded={},{}
    local off=alternate and "day_only" or "night_only"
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
for _,role in ipairs({"host","client"}) do
    Network={is_server=function()return role=="host" end}
    for day=1,2 do
        for _,alternate in ipairs(day==1 and {false,true} or {false}) do
            missing={}
            local w,modern,level=setup(day,alternate)
            local native_portal=modern["world.world"].portal
            local native_env=modern["world.world"].environment
            w:_insert_instances()
            data=assert(w._op_u2_data,table.concat(logs,"\n"))
            assert(w._op_u2_id==level and w._definition.portal~=native_portal)
            assert(w._definition.environment~=native_env and #w._definition.environment.effects==0)
            assert(not w._continent_definitions.day_only and not w._continent_definitions.night_only)
            if day==1 then
                for k,v in pairs(w._definition.portal.unit_groups) do
                    if k~="_meta" then assert(v.shapes==native_portal.unit_groups[k].shapes) end
                end
                assert(w._definition.portal.unit_groups.floor01.ids[101373])
                assert(not next(w._definition.environment.dome_occ_shapes))
            else
                assert(w._definition.environment.dome_occ_shapes==native_env.dome_occ_shapes)
            end
            local s=w._op_classic_native_stats
            assert(s.same>=expected_match[day] and logged("CLASSIC_NATIVE") and logged("ACTIVE "..level))
            assert(day~=2 or s.renumbered>=187)
            local byid={}
            local refs=0
            for k,m in pairs(data) do
                if k:match("/[^/]+%.mission$") and not k:match("^editor_only/") then
                    for _,e in pairs(m) do for _,el in ipairs(e.elements or {}) do assert(not byid[el.id]);byid[el.id]=el end end
                end
            end
            assert(count(byid)==expected_elements[day],count(byid))
            for _,e in pairs(byid) do
                for _,link in ipairs(e.values.on_executed or {}) do assert(byid[link.id]);refs=refs+1 end
            end
            if day==1 then
                assert(byid[101011].class=="ElementRandom" and byid[101011].editor_name=="randSafes")
                assert(s.pickup_events==2 and logged("BIG_OIL_PICKUP_EVENTS"))
                assert(byid[101007].values.global_event=="pku_folder")
                assert(byid[102058].values.global_event=="pku_weapons")
                assert(byid[100556].editor_name=="esc" and byid[102047].editor_name=="thatsTheAddress" and byid[101669].editor_name=="removeWP")
                assert(byid[101007].values.on_executed[1].id==100556 and byid[101007].values.on_executed[2].id==102047 and byid[101007].values.on_executed[3].id==101669)
                assert(byid[102058].values.on_executed[1].id==100515 and byid[102058].values.on_executed[2].id==103252)
                -- Actual modern listener registration, including the client RPC
                -- path. Native superclass execution receives original links.
                local callbacks,executed,rpc={},{},{}
                Network.is_client=function()return role=="client" end
                function callback(self,obj,method)return function(...)return obj[method](obj,...)end end
                local previous=CoreMissionScriptElement
                CoreMissionScriptElement={MissionScriptElement={
                    init=function(self,e)self._id=e.id;self._values=e.values end,
                    on_executed=function(self,who)for _,l in ipairs(self._values.on_executed)do executed[#executed+1]=l.id end end
                }}
                ElementGlobalEventTrigger=nil
                stock_dofile(game.."core/lib/managers/mission/coreelementglobaleventtrigger.lua")
                local old_mission,old_network=managers.mission,managers.network
                managers.mission={add_global_event_listener=function(_,id,events,cb) callbacks[events[1]]=cb end}
                managers.network={session=function()return {send_to_host=function(_,method,id,who)rpc[#rpc+1]=id end}end}
                for _,id in ipairs({101007,102058}) do
                    local trigger=setmetatable({},ElementGlobalEventTrigger)
                    trigger:init(byid[id]);trigger:on_script_activated()
                end
                assert(not callbacks.special_event_c and not callbacks.special_event_e)
                assert(callbacks.pku_folder and callbacks.pku_weapons)
                callbacks.pku_folder({});callbacks.pku_weapons({})
                if role=="host" then
                    assert(table.concat(executed,",")=="100556,102047,101669,100515,103252")
                else assert(table.concat(rpc,",")=="101007,102058") end
                managers.mission,managers.network=old_mission,old_network
                CoreMissionScriptElement=previous
            else assert(byid[100082].values.global_event=="special_event_b") end
            local mm=MissionManager;MissionManager={_serialize_to_script=function()return "native" end}
            stock_dofile("hooks/maps_u2/mission.lua")
            assert(MissionManager:_serialize_to_script("mission",w:world_dir().."mission")==data["mission.mission"])
            assert(MissionManager:_serialize_to_script("mission",w:world_dir().."world/world")==data["world/world.mission"])
            MissionManager=mm
            assert(w:create("all",Vector3()))
            assert(count(w._all_units)==expected[day]+expected_wires[day],count(w._all_units))
            assert(counts.wires==expected_wires[day] and counts.brush==expected_brush[day] and not counts.native_brush)
            assert(counts.groups==expected_groups[day])
            local sky=day==1 and "environments/pd2_env_morning_02/pd2_env_morning_02" or "environments/pd2_env_villa_vivaldi/pd2_env_villa_vivaldi"
            assert(counts.env==sky and counts.preloaded==sky,tostring(counts.env))
            if day==1 then assert(w._definition.environment.environment_values.sky_rot==174 and logged("CLASSIC_ENV")) end
            for _,layer in pairs(w._continent_definitions) do
                for _,r in ipairs(layer.statics) do
                    local u=r.unit_data;local instance=assert(w:get_unit(u.unit_id),u.unit_id)
                    assert(instance.name_==u.name and instance.pos==u.position and instance.rot==u.rotation)
                end
            end
            assert(w:get_cover_data()==data["cover_data.cover_data"])
            w:init_done()
            assert(logged("CLASSIC_STATIC_AUDIT editor-filtered 0 / delayed 0 / network-filtered 0 / unexplained 0"))
            w:unload_packages()
            assert(not next(loaded) and not w._op_classic_native_stats)
            print("PASS Big Oil",day,role,alternate and "variant" or "original",expected[day],count(byid),refs,s.same,s.renumbered,counts.brush)
        end
    end
end
Network={is_server=yes}
local table_small="units/payday2/props/res_prop_livingroom_table_coffee/res_prop_livingroom_table_small"
local native_table="units/payday2/props/res_prop_livingroom_table_small/res_prop_livingroom_table_small"
local penpaper="units/world/props/diamond_heist/apartment/apartment_room/penpaper/penpaper"
missing={[table_small]=true,[penpaper]=true}
local w=setup(2);w:_insert_instances();data=assert(w._op_u2_data,table.concat(logs,"\n"))
assert(w._op_classic_native_stats.renamed==4 and logged("optional original unavailable"))
local n=0
for _,r in ipairs(w._continent_definitions.world.statics) do
    if r.unit_data.unit_id==101622 or r.unit_data.unit_id==101623 or r.unit_data.unit_id==100026 or r.unit_data.unit_id==100757 then
        assert(r.unit_data.name==native_table);n=n+1
    end
    assert(r.unit_data.name~=penpaper)
end
assert(n==4)
w:unload_packages()
missing={}
w=setup(1);local original=w._continent_definitions
table.remove(original.world.statics)
w:_insert_instances()
assert(not w._op_u2_data and w._continent_definitions==original and logged("fingerprint mismatch"))
print("PASS Big Oil confirmed table rename, optional penpaper and fail-closed fingerprint")
-- When the complete original DDS override is installed, restore the source
-- baked projection settings and exact historical dome dimensions.
local open=io.open
io.open=function(path,mode)
    if path:find("Original-Pack-U2-BigOil-Lighting",1,true) then
        return {read=function()return "DDS " end,close=function()end}
    end
    return open(path,mode)
end
w=setup(1);w:_insert_instances();data=assert(w._op_u2_data,table.concat(logs,"\n"))
assert(w._op_classic_native_stats.original_lighting)
assert(w._definition.environment.dome_occ_shapes[1].height==3200)
local wanted={[100022]=true,[100325]=true,[100355]=true,[100505]=true,[100596]=true,[100606]=true,[100896]=true,[100904]=true,[101574]=true,[102284]=true,[102722]=true}
local found=0
for _,r in ipairs(w._continent_definitions.world.statics) do
    local u=r.unit_data
    if wanted[u.unit_id] then assert(u.projection_light=="lo_omni");found=found+1 end
end
assert(found==11 and w._op_classic_native_stats.projection_skipped==0)
w:unload_packages();io.open=open
print("PASS Big Oil complete original projection set and exact U2 dome")

-- This missing resource remains referenced even by the vanilla 250.1
-- script, but only through five disconnected hostage roots.
local robe="units/payday2/characters/civ_male_italian_robe_1/civ_male_italian_robe_1"
missing={[robe]=true}
w=setup(2);w:_insert_instances()
data=assert(w._op_u2_data,table.concat(logs,"\n"))
assert(logged("BIG_OIL_DORMANT_HOSTAGES") and w._op_classic_native_stats.unused_robe==5)
local ids={}
for _,e in ipairs(data["world/world.mission"].default.elements) do ids[e.id]=e end
for _,id in ipairs({100701,100783,100784,100785,100786,100651,100773,100774,100775,100776}) do assert(ids[id].values.enabled==false) end
assert(ids[103253].values.enabled==false and ids[100082].values.global_event=="special_event_b")
w:unload_packages();missing={}
print("PASS Big Oil 2 unused robe-only missing resource no longer invalidates historical map")
