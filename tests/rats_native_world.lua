-- Exercise Rats 250.1 WorldDefinition:create("all") with instrumented engine services.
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
    viewport=stub({set_default_environment=function(_,name)counts.env=name end}),
    navigation={set_load_data=function(_,nav)assert(nav==data["nav_manager_data.nav_data"])end},
    worldcamera={load=function(_,cam)assert(cam)end}}
local function count(t)local n=0 for _ in pairs(t) do n=n+1 end return n end

local fixture=assert(arg[2],"Pass actual 250.1 fixture directory")
local expected={2246,3442,748}
local expected_elements={981,1276,776}
local expected_wires={42,20,0}
local expected_brush={2036,1184,299}
local expected_match={2105,3411,636}
local expected_groups={0,5,0}
local base_has,base_db=PackageManager.has,DB.has
local missing={}
local logs={}
log=function(msg) logs[#logs+1]=msg end
local function logged(term)
    for _,m in ipairs(logs) do if m:find(term,1,true) then return true end end
    return false
end
PackageManager.has=function(self,kind,name)
    if missing[name] then return false end
    return base_has(self,kind,name)
end
DB.has=function(self,kind,name) return not missing[name] end
local function setup(day)
    local path="narratives/h_alex_must_die/stage_"..day
    local level="alex_"..day
    local modern=OriginalPackU2Maps.decode(fixture.."/native_day_"..day..".u2d",path)
    Global={level_data={level_id=level},game_settings={level_id=level}}
    tweak_data={levels={[level]={}}}
    local native_world=modern["world.world"]
    local native_continents=modern["continents.continents"]
    PackageManager.script_data=function(_,kind,file)
        return assert(modern[file:sub(#("levels/"..path.."/")+1).."."..kind],file)
    end
    managers.worldcamera.load=function(_,cam) assert(cam==modern["world_cameras.world_cameras"]) end
    local defs={}
    for name,meta in pairs(native_continents) do
        if not meta.editor_only then defs[name]=modern[name.."/"..name..".continent"] end
    end
    counts,loaded={light=0,brush=0,groups=0,wires=0,sounds=0,effects={}},{}
    logs={}
    data={brush={}}
    local w=setmetatable({_world_dir="levels/"..path.."/",_definition=native_world,
        _continents=native_continents,_continent_definitions=defs,
        _ignore_spawn_list={},_replace_names={},_all_units={},_trigger_units={},
        _synced_unit_interactions={},_use_unit_callbacks={},_termination_counter=0,_continent_packages={}},W)
    managers.worlddefinition=w
    return w,modern
end
for _,role in ipairs({"host","client"}) do
    Network={is_server=function() return role=="host" end}
    for day=1,3 do
        missing={}
        local w,modern=setup(day)
        local native_env=modern["world.world"].environment
        local old_portal=modern["world.world"].portal
        w:_insert_instances()
        data=assert(w._op_u2_data,table.concat(logs,"\n"))
        assert(w._op_u2_id=="alex_"..day)
        if day==3 then
            local env=w._definition.environment
            assert(env~=native_env and #env.effects==3 and #native_env.effects==4)
            for k,v in pairs(native_env) do
                if k~="effects" then assert(env[k]==v,k) end
            end
            for i=1,3 do assert(env.effects[i]==native_env.effects[i]) end
            assert(native_env.effects[4].name_id=="effect_004")
            assert(w._op_rats_native_stats.tower_smoke==1 and logged("RATS_TOWER_SMOKE removed 1"))
        else
            assert(w._definition.environment==native_env)
        end
        assert(w._definition.portal~=old_portal)
        if day==2 then
            assert(w._definition.portal.unit_groups.corr_04.shapes==old_portal.unit_groups.corr_04.shapes)
            assert(w._definition.portal.unit_groups.far_apartment.shapes==old_portal.unit_groups.far_apartment.shapes)
        end
        local s=w._op_rats_native_stats
        assert(s.same>=expected_match[day],s.same)
        assert(s.bulbs==(day==1 and 10 or 0))
        if day==1 then
            assert(s.spot_textures==10 and s.projections==1)
            local found={}
            for _,layer in pairs(w._continent_definitions) do
                for _,r in ipairs(layer.statics) do
                    local u=r.unit_data
                    if u.unit_id==100405 or u.unit_id==101009 or u.unit_id==101467 then
                        assert(u.projection_light=="ls_spot" and u.projection_textures.ls_spot:match("^units/lights/spot_light_projection_textures/"))
                        found[u.unit_id]=true
                    end
                end
            end
            assert(count(found)==3)
        end
        assert(logged("RATS_NATIVE") and logged("ACTIVE alex_"..day))
        local element_count,byid=0,{}
        for k,m in pairs(data) do
            if k:match("/[^/]+%.mission$") then
                for _,script in pairs(m) do
                    for _,e in ipairs(script.elements or {}) do
                        -- Original editor-only mission tables for days 2,3
                        -- are not active in the native mission index.
                        if not (data["continents.continents"].editor_only.editor_only and k:match("^editor_only/")) then
                            assert(not byid[e.id])
                            byid[e.id]=e
                            element_count=element_count+1
                        end
                    end
                end
            end
        end
        assert(element_count==expected_elements[day],element_count)
        for _,e in pairs(byid) do
            for _,link in ipairs(e.values.on_executed or {}) do assert(byid[link.id],link.id) end
        end
        assert(w:create("all",Vector3()))
        if day==3 then
            -- Native WorldDefinition:_create_environment calls portal:add_effect
            -- for each retained effect, exactly the three U2 effects.
            assert(#counts.effects==3)
            for i,fx in ipairs(counts.effects) do
                assert(fx.effect==native_env.effects[i].name and fx.position==native_env.effects[i].position)
                assert(fx.effect~="effects/particles/environment/scene_apartm_mid_chimney")
            end
        end
        assert(count(w._all_units)==expected[day]+expected_wires[day],count(w._all_units))
        assert(counts.wires==expected_wires[day] and not counts.native_brush and counts.brush==expected_brush[day])
        assert(counts.groups==expected_groups[day])
        for name,layer in pairs(w._continent_definitions) do
            for _,r in ipairs(layer.statics) do
                local u=r.unit_data
                local instance=assert(w:get_unit(u.unit_id),u.unit_id)
                assert(instance.name_==u.name and instance.pos==u.position and instance.rot==u.rotation)
            end
        end
        if day==1 then
            local van=assert(w:get_unit(101474))
            assert(van.name_=="units/payday2/vehicles/str_vehicle_van_player/str_vehicle_van_player")
            assert(math.abs(van.pos.x+1392.010)<0.05 and math.abs(van.pos.y+2549.560)<0.05)
            assert(not w:get_unit(101980))
            for _,i in ipairs({300012,300065,300268,300077,300181,300047,300105,300120,300104,300112}) do
                assert(w:get_unit(i).name_=="units/world/props/apartment/hanging_lightbulb/hanging_lightbulb2")
            end
            assert(byid[101051].values.trigger_list[1].notify_unit_id==300105)
            assert(byid[101622].values.sequence_list[1].unit_id==300105)
        end
        assert(w:get_cover_data()==data["cover_data.cover_data"])
        local mm=MissionManager
        MissionManager={_serialize_to_script=function()return "native" end}
        stock_dofile("hooks/maps_u2/mission.lua")
        assert(MissionManager:_serialize_to_script("mission",w:world_dir().."mission")==data["mission.mission"])
        local authored=data["world/world.mission"]
        local serialized=MissionManager:_serialize_to_script("mission",w:world_dir().."world/world")
        if day==1 then
            -- Test the exact mission data passed to the vanilla dialogue gate.
            CoreMissionScriptElement={MissionScriptElement=class()}
            stock_dofile(game.."lib/managers/mission/elementdialogue.lua")
            local previous_user=managers.user
            local muted=true
            managers.user={get_setting=function(_,k)assert(k=="mute_heist_vo");return muted end}
            assert(serialized~=authored)
            local changed,muted_optional=0,0
            for i,e in ipairs(serialized.default.elements) do
                local old=authored.default.elements[i]
                assert(e.id==old.id)
                if e.id>=100315 and e.id<=100320 then
                    assert(e~=old and e.class=="ElementDialogue")
                    assert(e.values.dialogue==old.values.dialogue)
                    assert(e.values.can_not_be_muted==true and not old.values.can_not_be_muted)
                    local instance=setmetatable({_values=e.values},ElementDialogue)
                    muted=true
                    assert(instance:_can_play())
                    muted=false
                    assert(instance:_can_play())
                    changed=changed+1
                else
                    assert(e==old)
                    if e.class=="ElementDialogue" and type(e.values.dialogue)=="string" and e.values.dialogue:lower():match("^pln_") and not e.values.can_not_be_muted then
                        muted=true
                        local instance=setmetatable({_values=e.values},ElementDialogue)
                        assert(not instance:_can_play())
                        muted=false
                        assert(instance:_can_play())
                        muted_optional=muted_optional+1
                    end
                end
            end
            assert(changed==6 and muted_optional>0)
            managers.user=previous_user
            print("PASS Rats essential cooking VO with contractor mute on/off; optional lines remain muted",changed,muted_optional)
        elseif day==2 then
            -- On the actual native-world mission path, only the U2
            -- whisper startup timing is adapted; the original resource
            -- graph and all other records remain shared and unmodified.
            assert(serialized~=authored)
            local changed=0
            for i,e in ipairs(serialized.default.elements) do
                local old=authored.default.elements[i]
                assert(e.id==old.id)
                if e.id==102187 then
                    assert(e.values.execute_on_startup and e.values.state and not old.values.execute_on_startup)
                    changed=changed+1
                elseif e.id==101133 then
                    assert(#old.values.on_executed==3 and #e.values.on_executed==2)
                    assert(e.values.on_executed[2].id==104228)
                    changed=changed+1
                else
                    assert(e==old)
                end
            end
            assert(changed==2)
        else
            assert(serialized==authored)
        end
        MissionManager=mm
        -- All mocked static units spawned; the audit must not report
        -- any unexplained omissions during actual native init_done.
        w:init_done()
        assert(logged("RATS_STATIC_AUDIT editor-filtered 0 / delayed 0 / network-filtered 0 / unexplained 0"))
        w:unload_packages()
        assert(not next(loaded) and not w._op_rats_native_stats)
        print("PASS actual Rats stage "..day,role,expected[day],expected_elements[day],s.same,s.changed,s.bulbs)
    end
end
-- If an original structural resource is genuinely missing, do not commit
-- the attempted partial world. All original renderer/native data survive.
local w,modern=setup(1)
missing={["units/payday2/vehicles/str_vehicle_van_player/str_vehicle_van_player"]=true}
local old_portal=w._definition.portal
w:_insert_instances()
assert(not w._op_u2_data and w._definition.portal==old_portal and logged("REQUIRED missing"))
w:unload_packages()
-- The historical van is used elsewhere in 250.1 but may not be in
-- the original day-one package. Load from DB once, release on unload.
missing={}
local old_has=PackageManager.has
local van_name="units/payday2/vehicles/str_vehicle_van_player/str_vehicle_van_player"
PackageManager.has=function(self,kind,name)
    if name==van_name then return loaded[name] or false end
    return old_has(self,kind,name)
end
w=setup(1);w:_insert_instances()
assert(w._op_u2_id=="alex_1" and loaded[van_name])
w:unload_packages()
assert(not loaded[van_name])
PackageManager.has=old_has
-- Exact missing original light resources may use validated native names.
w=setup(1)
missing={["units/world/props/desert/des_prop_str_electric_pole/des_prop_str_streetlight_single"]=true}
w:_insert_instances()
assert(w._op_u2_id=="alex_1" and w._op_rats_native_stats.renamed>0)
w:unload_packages()
-- Exact 0.1.57 failure from the user: legacy sniper and isolated can
-- missing at once. The historical map remains active with real native
-- sniper unit data, and the unreferenced decoration is the only skip.
w=setup(1)
local sniper_old="units/characters/enemies/sniper/sniper"
local sniper_new="units/payday2/characters/ene_sniper_1/ene_sniper_1"
local can="units/world/architecture/secret_stash/props/secret_stash_can_1"
missing={[sniper_old]=true,[can]=true}
w:_insert_instances()
data=assert(w._op_u2_data,table.concat(logs,"\n"))
assert(w._op_u2_id=="alex_1" and w._op_rats_native_stats.snipers==2)
assert(logged("optional original unavailable "..can) and not logged("FALLBACK"))
assert(not data.dependencies[sniper_old] and data.dependencies[sniper_new])
local found=0
for _,e in ipairs(data["world/world.mission"].default.elements) do
    if e.id==100891 or e.id==100892 then
        assert(e.values.enemy==sniper_new and e.values.spawn_action:find("spawn_jump_outoff_heli",1,true))
        found=found+1
    end
end
assert(found==2)
assert(w:create("all",Vector3()))
assert(not w:get_unit(300005) and count(w._all_units)==2245+42)
assert(w:get_unit(101474) and counts.brush==2036)
w:init_done();w:unload_packages()
print("PASS reported missing sniper and ornamental can: historical map active, 2245 statics, 981 mission elements")
-- Reproduce missing stage-one baked spot texture and verify the
-- actual native projection call receives a reusable round pattern.
w=setup(1)
missing={}
w:_insert_instances()
data=assert(w._op_u2_data)
local old_db=DB.has
local missing_path=w:world_dir().."cube_lights/100962"
DB.has=function(self,kind,name)
    if kind=="texture" and name==missing_path then return false end
    return old_db(self,kind,name)
end
assert(w:create("all",Vector3()))
local s962=assert(w:get_unit(100962):unit_data().projection_textures)
assert(s962.ls_spot=="units/lights/spot_light_projection_textures/spotprojection_07_round_df")
assert(logged("Rats missing spot texture "..missing_path))
DB.has=old_db
w:init_done();w:unload_packages()
-- Native mismatch refuses to replace the original world.
missing={}
w=setup(3)
table.remove(w._continent_definitions.world.statics)
w:_insert_instances()
assert(not w._op_u2_id and logged("layout fingerprint mismatch"))
w:unload_packages()
print("PASS Rats missing-resource, replacement and layout-fingerprint paths")

-- Audit native exclusions separately from unexplained omissions on a real
-- day-three fixture. The native ignored-unit list and delayed table are
-- populated before init_done; simulated omissions must sum exactly.
missing={}
Network={is_server=no}
w=setup(3);w:_insert_instances();data=assert(w._op_u2_data)
assert(w:create("all",Vector3()))
local samples,types={},{}
for _,r in ipairs(w._continent_definitions.world.statics) do
    local u=r.unit_data
    if not types[u.name] and #samples<4 then types[u.name]=true;samples[#samples+1]=u end
end
assert(#samples==4)
for _,u in ipairs(samples) do w._all_units[u.unit_id]=nil end
w._ignore_spawn_list[samples[1].name]=true
w._delayed_units={[samples[2].unit_id]={samples[2]}}
local original_unit_data=PackageManager.unit_data
PackageManager.unit_data=function(self,name)
    if name==samples[3].name then return {network_sync=function()return "server" end} end
    return original_unit_data(self,name)
end
w:init_done()
assert(logged("RATS_STATIC_AUDIT editor-filtered 1 / delayed 1 / network-filtered 1 / unexplained 1 / total 748"))
assert(logged("RATS_STATIC_UNEXPLAINED "..samples[4].unit_id.." "..samples[4].name))
PackageManager.unit_data=original_unit_data
w:unload_packages()
print("PASS Rats static audit distinguishes editor, delayed, network, and unexplained omissions")
