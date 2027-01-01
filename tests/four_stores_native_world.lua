-- Exercise Four Stores 250.1 WorldDefinition:create("all") with instrumented engine services.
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
MassUnitManager={delete_all_units=noop,load=function(_,path)assert(path:match("four_stores/massunit$"));counts.native_brush=(counts.native_brush or 0)+1 end,can_spawn_unit=function(_,name)return data.brush[name]~=nil end,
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



local fixture=assert(arg[2],"Provide actual 250.1 Four Stores fixture")
local path="narratives/vlad/four_stores"
local level="four_stores"
local base_has=PackageManager.has
local missing={}
local logs={}
log=function(s) logs[#logs+1]=s end
local function logged(term)
    for _,m in ipairs(logs) do if m:find(term,1,true) then return true end end
    return false
end
PackageManager.has=function(self,kind,name) if missing[name] then return false end return base_has(self,kind,name) end
DB.has=function(self,kind,name) return not missing[name] end
local function setup()
    local modern=OriginalPackU2Maps.decode(fixture,path)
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
local old=OriginalPackU2Maps.decode("assets/maps_u2/vlad_four_stores.u2d",path)
local byold={};for _,r in ipairs(old["world/world.continent"].statics)do byold[r.unit_data.unit_id]=r.unit_data end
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
local old_m=mission_index(old)
local proto={
    ["units/characters/enemies/tank/tank"]=true,
    ["units/characters/enemies/shield/shield"]=true,
    ["units/characters/enemies/taser/taser"]=true
}
OriginalPackU2FourStoresCeilingReady=true
local ceiling_ids={[100156]=2,[100034]=3,[100225]=4,[100074]=5}
for _,role in ipairs({"host","client"})do
    Network={is_server=function()return role=="host" end}
    for _,case in ipairs({"native assets","retired enemy types"})do
        missing=case=="native assets" and {} or proto
        local w,modern=setup()
        local native_portal=modern["world.world"].portal
        local native_env=modern["world.world"].environment.environment_values.environment
        local native_m=mission_index(modern)
        assert(native_m[102082].values.global_event=="pku_money")
        w:_insert_instances()
        data=assert(w._op_u2_data,table.concat(logs,"\n"))
        assert(w._op_u2_id==level and w._definition.portal.portals==native_portal.portals)
        assert(w._definition.environment.environment_values.environment==native_env)
        assert(w._op_classic_native_stats.pickup_events==1)
        assert(w._op_classic_native_stats.special_aliases==(case=="native assets" and 0 or 5))
        assert(logged("FOUR_STORES_PICKUP_EVENT") and logged("ACTIVE four_stores") and logged("FOUR_STORES_CEILINGS"))
        local m=mission_index(data)
        assert(count(m)==1239)
        local links=0
        for id,e in pairs(m)do
            assert(old_m[id].class==e.class)
            local o=old_m[id].values.on_executed or {}
            assert(#o==#(e.values.on_executed or {}))
            for i,link in ipairs(e.values.on_executed or {})do
                assert(m[link.id] and link.id==o[i].id and link.delay==o[i].delay);links=links+1
            end
        end
        assert(links==984)
        assert(m[102082].values.global_event=="pku_money" and m[102082].values.enabled==false)
        if case=="retired enemy types" then
            assert(m[102000].values.enemy=="units/payday2/characters/ene_shield_2/ene_shield_2")
            assert(m[102001].values.enemy=="units/payday2/characters/ene_tazer_1/ene_tazer_1")
            for _,id in ipairs({101996,101999,102002})do
                assert(m[id].values.enemy=="units/payday2/characters/ene_bulldozer_1/ene_bulldozer_1")
            end
            for name in pairs(proto)do assert(not data.dependencies[name])end
        end
        local mm=MissionManager;MissionManager={_serialize_to_script=function()return "native"end}
        stock_dofile("hooks/maps_u2/mission.lua")
        assert(MissionManager:_serialize_to_script("mission",w:world_dir().."world/world")==data["world/world.mission"])
        MissionManager=mm
        assert(w:create("all",Vector3()))
        assert(count(w._all_units)==2251,count(w._all_units))
        assert(counts.wires==8 and counts.brush==502 and not counts.native_brush)
        assert(counts.env=="environments/pd2_env_mid_day/pd2_env_mid_day")
        assert(#w._continent_definitions.world.statics==2243)
        local ids={}
        for _,r in ipairs(w._continent_definitions.world.statics)do
            local u=r.unit_data;local orig=assert(byold[u.unit_id])
            local wanted=ceiling_ids[u.unit_id] and orig.name:gsub("/lcm_store_","/op_u2_lcm_store_") or orig.name
            assert(u.name==wanted and u.position.x==orig.position.x and u.position.y==orig.position.y and u.position.z==orig.position.z)
            ids[u.unit_id]=true
            local instance=assert(w:get_unit(u.unit_id),u.unit_id)
            assert(instance.name_==u.name and instance.pos==u.position)
        end
        assert(ids[100453] and ids[100454] and ids[100455] and ids[100477] and ids[103328] and ids[103330])
        assert(not ids[103504] and not ids[103508] and not ids[103671])
        assert(w:get_cover_data()==data["cover_data.cover_data"])
        w:init_done()
        assert(logged("CLASSIC_STATIC_AUDIT editor-filtered 0 / delayed 0 / network-filtered 0 / unexplained 0"))
        w:unload_packages()
        assert(not next(loaded) and not w._op_classic_native_stats)
        print("PASS Four Stores",role,case,2243,1239,984,502)
    end
end
-- Unavailable core geometry or unexpected modern layout must fail closed.
Network={is_server=yes}
missing={["units/world/props/street/plywood_fence/plywood_fence_small"]=true}
local w=setup();w:_insert_instances()
assert(not w._op_u2_data and logged("FALLBACK four_stores") and logged("plywood_fence_small"))
missing={}
w=setup();table.remove(w._continent_definitions.world.statics)
w:_insert_instances();assert(not w._op_u2_data and logged("fingerprint mismatch"))
print("PASS Four Stores missing essential resource and fingerprint fallback")
