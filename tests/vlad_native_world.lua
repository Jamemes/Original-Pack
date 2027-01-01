-- Exercise historical Vlad maps using actual 250.1 WorldDefinition:create("all") with instrumented engine services.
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
    editable_gui=function()return stub()end,wire_data=function()return {}end,orientation_object=function()return object end,
    id=function()return -1 end})
local function spawn(name,pos,rot)
    assert(type(name)=="string" and pos.z and #rot==4)
    return setmetatable({data={},name_=name,pos=pos,rot=rot},{__index=unit})
end
CoreUnit={safe_spawn_unit=spawn}
CoreMath={wire_set_midpoint=function()counts.wires=counts.wires+1 end}
MassUnitManager={delete_all_units=noop,load=function(_,path)assert(path:match("vlad/[%w_]+/massunit$"));counts.native_brush=(counts.native_brush or 0)+1 end,can_spawn_unit=function(_,name)return data.brush[name]~=nil end,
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
    viewport=stub({preload_environment=function(_,name)
        assert(name~="environments/pd2_env_morning/pd2_env_morning","legacy environment not loaded by 250.1 stage")
        counts.preloaded=name
    end,set_default_environment=function(_,name)counts.env=name end}),
    navigation={set_load_data=function(_,nav)assert(nav==data["nav_manager_data.nav_data"])end},
    worldcamera={load=function(_,cam)assert(cam)end}}
local function count(t)local n=0 for _ in pairs(t) do n=n+1 end return n end



local fixtures=assert(arg[2])
local specs={
    nightclub={3607,1615,1733,268,0},
    mallcrasher={2679,1808,1566,0,0},
    ukrainian_job={2554,1533,1317,1455,36}
}
local f=io.open(fixtures.."/jewelry_store_native.u2d","rb")
if f then f:close();specs.jewelry_store={2608,1564,1394,1454,36}end
local expected_aliases={nightclub=3,mallcrasher=3,ukrainian_job=13,jewelry_store=13}
OriginalPackU2VladGeometryReady={}
for name in pairs(OriginalPackU2VladGeometryManifest)do OriginalPackU2VladGeometryReady[name]=true end
local missing={}
local base_has=PackageManager.has
PackageManager.has=function(self,kind,name) if missing[name] then return false end return base_has(self,kind,name) end
DB.has=function(_,kind,name)return not missing[name] end
local logs={}
log=function(s)logs[#logs+1]=s end
local function logged(term)for _,m in ipairs(logs)do if m:find(term,1,true)then return true end end end
local function mission_index(m)
    local t={}
    for k,tab in pairs(m)do
        if k:match("/[^/]+%.mission$") and not k:match("^editor_only/") then
            for _,script in pairs(tab)do
                for _,e in ipairs(script.elements or {})do assert(not t[e.id]);t[e.id]=e end
            end
        end
    end
    return t
end
local function setup(level)
    local path="narratives/vlad/"..level
    local modern=OriginalPackU2Maps.decode(fixtures.."/"..level.."_native.u2d",path)
    Global={level_data={level_id=level},game_settings={level_id=level}}
    tweak_data={levels={[level]={}}}
    local native_world=modern["world.world"]
    local native_continents=modern["continents.continents"]
    PackageManager.script_data=function(_,kind,file)
        return assert(modern[file:sub(#("levels/"..path.."/")+1).."."..kind],file)
    end
    managers.worldcamera.load=function(_,cam) assert(cam==modern["world_cameras.world_cameras"]) end
    local defs,excluded={},{}
    for name,meta in pairs(native_continents)do
        if not meta.editor_only then defs[name]=modern[name.."/"..name..".continent"]
        else excluded[name]=true end
    end
    counts,loaded={light=0,brush=0,groups=0,wires=0,sounds=0,effects={}},{}
    logs={};data={brush={}}
    local w=setmetatable({_world_dir="levels/"..path.."/",_definition=native_world,
        _continents=native_continents,_continent_definitions=defs,_excluded_continents=excluded,
        _ignore_spawn_list={},_massunit_replace_names={},_replace_names={},_all_units={},_trigger_units={},
        _synced_unit_interactions={},_use_unit_callbacks={},_termination_counter=0,_continent_packages={}},W)
    managers.worlddefinition=w
    return w,modern
end
for level,spec in pairs(specs) do
    local path="narratives/vlad/"..level
    local old=OriginalPackU2Maps.decode("assets/maps_u2/vlad_"..level..".u2d",path)
    local byold={}
    for layer,meta in pairs(old["continents.continents"]) do
        if not meta.editor_only then for _,r in ipairs(old[layer.."/"..layer..".continent"].statics)do byold[r.unit_data.unit_id]=r.unit_data end end
    end
    local old_m=mission_index(old)
    assert(count(byold)==spec[1] and count(old_m)==spec[2])
    for _,role in ipairs({"host","client"})do
        Network={is_server=function()return role=="host" end}
        missing={["units/characters/enemies/gangster1/gangster1"]=true,["units/characters/enemies/gangster4/gangster4"]=true,["units/characters/enemies/cop3/cop3"]=true}
        local w,modern=setup(level)
        local portal=modern["world.world"].portal.portals
        w:_insert_instances()
        data=assert(w._op_u2_data,table.concat(logs,"\n"))
        assert(w._op_u2_id==level and w._definition.portal.portals==portal)
        assert(logged("ACTIVE "..level))
        local m=mission_index(data);assert(count(m)==spec[2])
        local links=0
        for id,e in pairs(m)do
            assert(old_m[id].class==e.class)
            local o=old_m[id].values.on_executed or {}
            assert(#o==#(e.values.on_executed or {}))
            for i,link in ipairs(e.values.on_executed or {})do
                assert(m[link.id] and link.id==o[i].id and link.delay==o[i].delay);links=links+1
            end
        end
        assert(links==spec[3],level..": "..links)
        if level=="ukrainian_job" or level=="jewelry_store" then
            for _,id in ipairs({103825,103826,103838,103831})do assert(m[id].values.enabled==false) end
            if level=="jewelry_store" then for _,id in ipairs({102835,102837})do assert(m[id].values.enemy=="units/payday2/characters/ene_cop_3/ene_cop_3") end end
        end
        local ids={};local aliases=0
        for _,cont in pairs(w._continent_definitions)do
            for _,r in ipairs(cont.statics or {})do
                local u=r.unit_data;local orig=assert(byold[u.unit_id],u.unit_id)
                assert(u.position.x==orig.position.x and u.position.y==orig.position.y and u.position.z==orig.position.z)
                if u.name~=orig.name then
                    local matched=false
                    for _,entry in pairs(OriginalPackU2VladGeometryManifest)do
                        if entry.original==orig.name and entry.alias==u.name then matched=true end
                    end
                    assert(matched,u.name);aliases=aliases+1
                end
                ids[u.unit_id]=true
            end
        end
        assert(count(ids)==spec[1] and aliases==expected_aliases[level],level.." alias count "..aliases)
        assert(w:get_cover_data()==data["cover_data.cover_data"])
        assert(w:create("all",Vector3()))
        assert(counts.brush==spec[4] and counts.wires==spec[5] and not counts.native_brush,level.." brush/wires "..counts.brush.."/"..counts.wires)
        w:init_done()
        assert(logged("CLASSIC_STATIC_AUDIT"))
        w:unload_packages()
        assert(not next(loaded))
        print("PASS",level,role,spec[1],spec[2],links,spec[4])
    end
end
Network={is_server=yes}
missing={}
OriginalPackU2VladGeometryReady.com_int_nightclub_wall_2m_door_glow_trim=false
local w=setup("nightclub");w:_insert_instances()
assert(not w._op_u2_data and logged("FALLBACK nightclub") and logged("com_int_nightclub_wall_2m_door_glow_trim"))
print("PASS: missing historical geometry triggers native fallback")
