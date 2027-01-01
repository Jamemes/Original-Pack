-- Run from mod root with LuaJIT and a local 250.1 Lua checkout as argument.
local game = assert(arg[1],"Pass path to PAYDAY 2 Lua 250.1").."/"
local function nop() end
local function yes() return true end
local function no() return false end
local function record(...) return {...} end
local function source(f,a,b)
    local fd=assert(io.open(game..f,"r"))
    local t=fd:read("*a")
    fd:close()
    local i=assert(t:find(a,1,true))
    local j=assert(t:find(b,i+1,true))
    assert(loadstring(t:sub(i,j-1),"@"..f))()
end
function class(base)
    local c={super=base}
    c.__index=c
    function c:new(...)
        local obj=setmetatable({},self)
        obj:init(...)
        return obj
    end
    return setmetatable(c,{__index=base})
end
function table.index_of(t,v)
    for i,val in ipairs(t) do if v==val then return i end end
    return -1
end
function clone(t)
    local obj={}
    for k,v in pairs(t) do obj[k]=v end
    return obj
end
core={module=nop,import=nop}
CoreClass={type_name=type}
CoreDebug={cat_debug=nop}
CoreTable={clone=clone}
ModPath=""
Idstring=tostring
string.id=tostring
Color=record
local vec={__add=function(a,b) return Vector3(a.x+b.x,a.y+b.y,a.z+b.z) end}
function Vector3(x,y,z) return setmetatable({x=x,y=y,z=z},vec) end
Rotation=record
Network={is_server=yes,is_client=no}
Application={editor=no,check_termination=nop,error=error}
DB={has=yes}
PackageManager={has=yes}
local mass=0
MassUnitManager={can_spawn_unit=yes,delete_all_units=function() mass=0 end,
    spawn_unit=function(_,name,pos,r) assert(pos.z and #r==4) mass=mass+1 end}
Global={level_data={}}
local ai={set_stealth_hud_disabled=nop,set_whisper_mode=function(self,v) self.whisper=v end,
    analyse_giveaway=function(blame) return blame end,
    on_police_called=function(self,reason) self.called=reason end,
    whisper_mode=function(self) return self.whisper end,
    all_player_criminals=function(self) return self.players end}
managers={groupai={state=function() return ai end},network={session=function() return {send_to_peers_synched=nop} end},
          player={player_unit=nop}}
alive=function(u) return u~=nil end
WorldDefinition=class()
local W=WorldDefinition
local worldfile="core/lib/utils/dev/editor/coreworlddefinition.lua"
source(worldfile,"function WorldDefinition:world_dir","function WorldDefinition:_load_world_package")
source(worldfile,"function WorldDefinition:parse_continents","function WorldDefinition:_insert_instances")
source(worldfile,"function WorldDefinition:_continent_editor_only","function WorldDefinition:init_done")
W._load_continent_package=nop
W._load_continent_init_package=nop
W._serialize_to_script=function(_,kind) return kind=="continents" and {modern={}} or {modern=true} end
W._insert_instances=function(self) self.native=true end
W._project_assign_unit_data=nop
W.init_done=nop
W.unload_packages=nop
MissionManager=class()
local M=MissionManager
local missionfile="core/lib/managers/mission/coremissionmanager.lua"
source(missionfile,"function MissionManager:parse","function MissionManager:_serialize_to_script")
source(missionfile,"function MissionManager:_load_mission_file","function MissionManager:_add_script")
M._serialize_to_script=function() return "native" end
M.update=nop
M._activate_mission=function(self,script) assert(self.scripts[script or 'default']) end
M._add_script=function(self,data) self.scripts[data.name]=data end
M.get_element_by_id=function(self,id) return self.el[id] end
NavigationManager={}
source("lib/managers/navigationmanager.lua","function NavigationManager:_convert_nav_data_v5_to_v6","function NavigationManager:_load_nav_data")
local corepath=game.."core/lib/managers/mission/"
local mp=game.."lib/managers/mission/"
dofile(corepath.."coremissionscriptelement.lua")
CoreMissionScriptElement={MissionScriptElement=MissionScriptElement}
dofile(corepath.."coreelementrandom.lua")
dofile(corepath.."coreelementcounter.lua")
dofile(mp.."elementwhisperstate.lua")
dofile(mp.."elementaiglobalevent.lua")
dofile(mp.."elementaiattention.lua")
dofile("hooks/maps_u2/world.lua")
dofile("hooks/maps_u2/mission.lua")
dofile("hooks/maps_u2/attention.lua")
local rats_ids={alex_1=true,alex_2=true,alex_3=true}
local rats_fixture=arg[3]
local watchdogs_fixture=arg[4]
local bigoil_fixture=arg[5]
local stores_fixture=arg[6]
local function dedicated(id)
    return id:match("^escape_") or id=="nightclub" or id=="mallcrasher" or id=="jewelry_store" or id=="ukrainian_job"
end
local oil_ids={welcome_to_the_jungle_1=1,welcome_to_the_jungle_1_night=1,welcome_to_the_jungle_2=2}
local watchdogs_ids={watchdogs_1=1,watchdogs_1_night=1,watchdogs_2=2,watchdogs_2_day=2}
local function sample(id,path)
    Global.level_data.level_id=id
    local w=setmetatable({_world_dir="levels/"..path.."/",_definition={world_data={continents_file="continents"},environment={}},
        _continent_definitions={},_excluded_continents={}},W)
    managers.worlddefinition=w
    local fixture= (rats_ids[id] and rats_fixture) or (watchdogs_ids[id] and watchdogs_fixture) or (oil_ids[id] and bigoil_fixture) or (id=="four_stores" and stores_fixture)
    if fixture and path==OriginalPackU2Maps.paths[id] then
        local native_path=id=="four_stores" and fixture or fixture.."/native_day_"..(watchdogs_ids[id] or oil_ids[id] or id:sub(-1))..".u2d"
        local native=OriginalPackU2Maps.decode(native_path,path)
        w._definition=native["world.world"]
        w._continents=native["continents.continents"]
        for name,meta in pairs(w._continents) do
            if not meta.editor_only then w._continent_definitions[name]=native[name.."/"..name..".continent"] end
        end
        w:_insert_instances()
    else
        w:parse_continents()
    end
    return w
end
-- Isolate the class activation pass, because constructors consume and
-- mutate the serialized values. World and network services are stubs.
if arg[2]=='host' or arg[2]=='client' then
    function callback() return nop end
    CoreUnit={safe_spawn_unit=nop}
    CoreShapeManager={ShapeBoxMiddle={new=record},ShapeCylinderMiddle={new=record}}
    CoreCode={alive=alive}
    CoreClass.override_class=nop
    managers.player.preload=nop
    managers.player.add_listener=nop
    managers.player.add_special_equipment_listener=nop
    managers.hud={}
    managers.network.add_listener=nop
    managers.game_play_central={add_access_camera=nop}
    tweak_data={group_ai={enemy_spawn_groups={}}}
    table.delete=nop
    table.contains=function(t,v) return table.index_of(t,v)~=-1 end
    require=nop
    mrotation={yaw=function() return 0 end}
    mvector3={}
    CopActionAct={_act_redirects={enemy_spawn={},civilian_spawn={}}}
    managers.navigation={ACCESS_FLAGS_VERSION=1,convert_access_filter_to_number=function()return 1 end}
    managers.assets={add_trigger=nop}
    managers.loot={add_trigger=nop}
    managers.access_camera={add_camera=nop}
    managers.mission={add_runned_unit_sequence_trigger=nop,add_global_event_listener=nop,add_area_instigator_categories=nop}
    managers.worldcamera={add_sequence_done_callback=nop}
    managers.groupai.state=function()return ai end
    managers.worlddefinition={add_trigger_sequence=nop,get_unit_on_load=nop}
    W.add_trigger_sequence=nop
    W.get_unit_on_load=nop
    Global.game_settings={}
    managers.feedback={create=function()return {set_unit=nop,set_enabled=nop} end}
    tweak_data.carry={get_carry_ids_lookup_for_area_trigger=function()return {}end}
    table.list_copy=clone
    table.list_append=nop
    table.list_to_set=function()return {} end
    local function do_game(path)
     if path:find("coreelementarea.lua") then
        CoreElementArea=setmetatable({},{__index=_G})
        if setfenv then setfenv(assert(loadfile(game..path)),CoreElementArea)()
        else assert(loadfile(game..path,"t",CoreElementArea))() end
        return
     end
     dofile(game..path)
    end
    do_game("core/lib/managers/mission/coreelementactivatescript.lua")
    do_game("core/lib/managers/mission/coreelementarea.lua")
    do_game("core/lib/managers/mission/coreelementdebug.lua")
    do_game("core/lib/managers/mission/coreelementexecuteinothermission.lua")
    do_game("core/lib/managers/mission/coreelementglobaleventtrigger.lua")
    do_game("core/lib/managers/mission/coreelementlogicchance.lua")
    do_game("core/lib/managers/mission/coreelementoperator.lua")
    do_game("core/lib/managers/mission/coreelementoverlayeffect.lua")
    do_game("core/lib/managers/mission/coreelementplayeffect.lua")
    do_game("core/lib/managers/mission/coreelementplaysound.lua")
    do_game("core/lib/managers/mission/coreelementtimer.lua")
    do_game("core/lib/managers/mission/coreelementtoggle.lua")
    do_game("core/lib/managers/mission/coreelementunitsequence.lua")
    do_game("core/lib/managers/mission/coreelementunitsequencetrigger.lua")
    do_game("core/lib/managers/mission/coreelementworldcamera.lua")
    do_game("lib/managers/mission/elementaccesscamera.lua")
    do_game("lib/managers/mission/elementaiarea.lua")
    do_game("lib/managers/mission/elementaigraph.lua")
    do_game("lib/managers/mission/elementairemove.lua")
    do_game("lib/managers/mission/elementalerttrigger.lua")
    do_game("lib/managers/mission/elementareaminpoliceforce.lua")
    do_game("lib/managers/mission/elementareatrigger.lua")
    do_game("lib/managers/mission/elementassettrigger.lua")
    do_game("lib/managers/mission/elementawardachievment.lua")
    do_game("lib/managers/mission/elementblackscreenvariant.lua")
    do_game("lib/managers/mission/elementblurzone.lua")
    do_game("lib/managers/mission/elementcarry.lua")
    do_game("lib/managers/mission/elementdialogue.lua")
    do_game("lib/managers/mission/elementdifficulty.lua")
    do_game("lib/managers/mission/elementdisableshout.lua")
    do_game("lib/managers/mission/elementdisableunit.lua")
    do_game("lib/managers/mission/elementdropinstate.lua")
    do_game("lib/managers/mission/elementenableunit.lua")
    do_game("lib/managers/mission/elementenemydummytrigger.lua")
    do_game("lib/managers/mission/elementenemyprefered.lua")
    do_game("lib/managers/mission/elementequipment.lua")
    do_game("lib/managers/mission/elementfeedback.lua")
    do_game("lib/managers/mission/elementexplosion.lua")
    do_game("lib/managers/mission/elementexplosiondamage.lua")
    do_game("lib/managers/mission/elementfakeassaultstate.lua")
    do_game("lib/managers/mission/elementfilter.lua")
    do_game("lib/managers/mission/elementflashlight.lua")
    do_game("lib/managers/mission/elementfleepoint.lua")
    do_game("lib/managers/mission/elementinventorydummy.lua")
    do_game("lib/managers/mission/elementjobstagealternative.lua")
    do_game("lib/managers/mission/elementjobvalue.lua")
    do_game("lib/managers/mission/elementkillzone.lua")
    do_game("lib/managers/mission/elementlookattrigger.lua")
    do_game("lib/managers/mission/elementlootbag.lua")
    do_game("lib/managers/mission/elementlootsecuredtrigger.lua")
    do_game("lib/managers/mission/elementmandatorybags.lua")
    do_game("lib/managers/mission/elementmissionend.lua")
    do_game("lib/managers/mission/elementmissionfilter.lua")
    do_game("lib/managers/mission/elementnavobstacle.lua")
    do_game("lib/managers/mission/elementobjective.lua")
    do_game("lib/managers/mission/elementplayerspawner.lua")
    do_game("lib/managers/mission/elementplayerstate.lua")
    do_game("lib/managers/mission/elementpointofnoreturn.lua")
    do_game("lib/managers/mission/elementprofilefilter.lua")
    do_game("lib/managers/mission/elementsecuritycamera.lua")
    do_game("lib/managers/mission/elementsmokegrenade.lua")
    do_game("lib/managers/mission/elementspawncivilian.lua")
    do_game("lib/managers/mission/elementspawnciviliangroup.lua")
    do_game("lib/managers/mission/elementspawndeployable.lua")
    do_game("lib/managers/mission/elementspawnenemydummy.lua")
    do_game("lib/managers/mission/elementspawnenemygroup.lua")
    do_game("lib/managers/mission/elementspecialobjective.lua")
    do_game("lib/managers/mission/elementspecialobjectivegroup.lua")
    do_game("lib/managers/mission/elementspecialobjectivetrigger.lua")
    do_game("lib/managers/mission/elementteammatecomment.lua")
    do_game("lib/managers/mission/elementwaypoint.lua")

    if arg[2]=="client" then Network={is_server=no,is_client=yes} end
    local seen={}
    local num=0
    for id,path in pairs(OriginalPackU2Maps.paths) do
     if id~="firestarter_3" and id~="branchbank" and not seen[path] then
     seen[path]=true
     local w=sample(id,path)
     local map=w._op_u2_data
     if (rats_ids[id] and not rats_fixture) or (watchdogs_ids[id] and not watchdogs_fixture)
        or (oil_ids[id] and not bigoil_fixture) or (id=="four_stores" and not stores_fixture) or dedicated(id) then
         -- Exercise historical mission classes without claiming native merge succeeded.
         local file=path:sub(#"narratives/"+1):gsub("/","_")
         map=OriginalPackU2Maps.decode("assets/maps_u2/"..file..".u2d",path)
     end
     assert(map,id)
     for name,meta in pairs(map["continents.continents"]) do
      if not meta.editor_only then
       for key,script in pairs(map[map['mission.mission'][name].file..'.mission']) do
        local ms={add_save_state_cb=nop,add_updator=nop,add=nop,element=function(self,i)return self[i]end, is_debug=no}
        for _,el in ipairs(script.elements) do
          local cls=assert(_G[el.class],el.class)
          local ok,v=pcall(cls.new,cls,ms,el)
          assert(ok,id..' '..el.class..' '..el.id..' '..tostring(v))
          ms[el.id]=v
          num=num+1
        end
        for _,el in ipairs(script.elements) do
          local v=ms[el.id]
          local ok,err=pcall(v.on_script_activated,v)
          assert(ok,id..' '..el.class..' '..el.id..' '..tostring(err))
        end
       end
      end
     end
     end
    end
    assert(num==25042)
    print('Initialized + activated',arg[2],num)
    return
end
local function paintings(e)
    local results={}
    math.randomseed(112)
    local script={is_debug=no,element=function(self,id) return self[id] end}
    local random=ElementRandom:new(script,e[100553])
    local pick=ElementRandom:new(script,e[100515])
    for _,i in ipairs({100594,103451}) do
        script[i]=ElementCounter:new(script,e[i])
        script[i]:on_script_activated()
    end
    for i=100549,100552 do
        script[i]=ElementCounterOperator:new(script,e[i])
        script[i]._trigger_execute_on_executed=nop
    end
    local chosen
    for i=100595,100640 do
        local target=e[i].values.trigger_list[1]
        assert(target.notify_unit_sequence=="state_set_important")
        script[i]={is_debug=no,on_executed=function()
            assert(not chosen[target.notify_unit_id])
            chosen[target.notify_unit_id]=true
        end}
    end
    for i=1,256 do
        chosen={}
        random:on_executed()
        pick:on_executed()
        local count=0
        for _ in pairs(chosen) do count=count+1 end
        assert(count>=6 and count<=9 and count==script[103451]:counter_value())
        results[count]=true
    end
    for i=6,9 do assert(results[i]) end
end
local function apartments(m,e)
    -- Actual serialized U2 stage: the 250.1 engine treats newly spawned
    -- cops as non-cool until whisper is enabled. Its vanilla Rats script
    -- enables 102187 at startup, before the player-spawn area and gangs.
    local on=e[102187]
    local player_spawn=e[101133]
    assert(on.class=="ElementWhisperState" and on.values.execute_on_startup and on.values.state)
    assert(on.values.disable_hud==false)
    assert(#player_spawn.values.on_executed==2 and player_spawn.values.on_executed[1].id==101134
        and player_spawn.values.on_executed[2].id==104228)
    -- Execute the real 250.1 whisper element before the real gang spawn
    -- link, then verify the historical deal's OFF path remains untouched.
    ai.whisper=false
    ElementWhisperState:new({is_debug=no},on):on_executed()
    assert(ai.whisper)
    assert(e[102198].values.state==false and not e[102198].values.execute_on_startup)
    local has_alarm,has_off=false,false
    for _,link in ipairs(e[103680].values.on_executed) do
        if link.id==101171 then has_alarm=true end
        if link.id==102198 then has_off=true end
    end
    assert(has_alarm and has_off)
    -- No meth branch is an objective/dialogue switch, not a betrayal.
    assert(e[104094].values.on_executed[1].id==104050)
    assert(e[104050].values.on_executed[2].id==104089 and e[104089].values.on_executed[1].id==100364)
    assert(e[100364].values.dialogue=="pln_rats_stage2_08")
    assert(e[104050].values.on_executed[3].id==104092 and e[104092].values.on_executed[1].id==103942)
    assert(e[103942].values.objective=="h_alex_stage2_mission3alt")
    PlayerMovement={_create_attention_setting_from_descriptor=function(_,s,id)
        local d=clone(s) d.id=id return d end}
    local handler={_overrides={}}
    function handler:override_attention(id,s) self._overrides[id]=s end
    local move={attention_handler=function() return handler end}
    local unit={movement=function() return move end,position=function(self) return self.inside end}
    local elem=ElementAIAttention:new({},e[104059])
    local key=elem._values.preset
    assert(key=="pl_mask_on_foe_combatant_whisper_mode_stand")
    -- No authored area poll yet: the synchronous pre-detection entry
    -- point must already have installed the masked standing/crouch pair.
    ai.whisper=true
    ai.players={{unit=unit}}
    OriginalPackU2RatsUpdateAttention(ai)
    assert(handler._overrides[key].reaction=="REACT_CURIOUS")
    local crouch="pl_mask_on_foe_combatant_whisper_mode_crouch"
    assert(handler._overrides[crouch].reaction=="REACT_CURIOUS")
    elem:_apply_attention_on_unit(unit,handler)
    for id=103883,103886 do
        assert(e[id].class=="ElementAreaTrigger")
        e[id].is_inside=function(_,n) return id==n end
    end
    ai.whisper=true
    ai.players={{unit=unit}}
    for i=1,4 do
        unit.inside=103882+i
        m:update(i,0.1)
        assert(handler._overrides[key].reaction=="REACT_SUSPICIOUS")
        unit.inside=nil
        m:update(i+0.5,0.1)
        assert(handler._overrides[key].reaction=="REACT_CURIOUS")
    end
    -- An original restricted-area release must not be undone by the
    -- pre-detection guard or the later original friendly-area callback.
    local release=ElementAIAttention:new({},e[104066])
    release:_apply_attention_on_unit(unit,handler)
    OriginalPackU2RatsUpdateAttention(ai)
    assert(not handler._overrides[key] and not handler._overrides[crouch])
    elem:_apply_attention_on_unit(unit,handler)
    assert(not handler._overrides[key])
    -- A teammate/drop-in outside restrictions stays friendly, until the
    -- genuine authored global hostile area is enabled.
    local late_handler={_overrides={}}
    function late_handler:override_attention(id,s) self._overrides[id]=s end
    local late_move={attention_handler=function()return late_handler end}
    local late_unit={movement=function()return late_move end,position=function()return nil end}
    ai.players[2]={unit=late_unit}
    OriginalPackU2RatsUpdateAttention(ai)
    assert(late_handler._overrides[key].reaction=="REACT_CURIOUS")
    local hostile=false
    e[104058].enabled=function()return hostile end
    hostile=true
    OriginalPackU2RatsUpdateAttention(ai)
    assert(not late_handler._overrides[key] and not late_handler._overrides[crouch])
    ai.whisper=false
    m:update(10,0.1)
    assert(not handler._overrides[key])
end
local stages,total,links,brush,placed={},0,0,0,0
for id,path in pairs(OriginalPackU2Maps.paths) do
    if id~="firestarter_3" and id~="branchbank" and (not rats_ids[id] or rats_fixture) and (not watchdogs_ids[id] or watchdogs_fixture) and (not oil_ids[id] or bigoil_fixture) and (id~="four_stores" or stores_fixture) and not dedicated(id) then
    local w=sample(id,path)
    assert(w._op_u2_id==id,id)
    assert(not w._continent_definitions.modern)
    local map=w._op_u2_data
    local nav=NavigationManager:_convert_nav_data_v5_to_v6(w:_serialize_to_script("nav_data",w:world_dir().."nav_manager_data"))
    assert(nav.version==6 and #nav.segments>0 and #nav.visibility_groups>0)
    local m=setmetatable({scripts={},el={}},M)
    managers.mission=m
    assert(m:parse({file_path=w:world_dir().."mission",activate_mission=id=="branchbank" and "standalone" or "default"}))
    local e=m.el
    local units={}
    for _,def in pairs(w._continent_definitions) do
        for _,k in ipairs({"statics","dynamics","wires"}) do
            for _,row in ipairs(def[k] or {}) do
                local u=row.unit_data
                assert(not units[u.unit_id])
                assert(map.dependencies[u.name] and u.position.x and #u.rotation==4,id.." "..u.unit_id.." "..u.name)
                units[u.unit_id]=u
            end
        end
    end
    for _,s in pairs(m.scripts) do
        for _,el in ipairs(s.elements) do assert(not e[el.id]) e[el.id]=el end
    end
    w:_create_massunit({},Vector3(0,0,0))
    if not stages[path] then
        stages[path]=true
        brush=brush+mass
        for _ in pairs(units) do placed=placed+1 end
        for _,el in pairs(e) do
            total=total+1
            for _,link in ipairs(el.values.on_executed) do
                assert(e[link.id] and link.delay)
                links=links+1
            end
            if el.class=="ElementSpawnEnemyGroup" then
                assert(el.values.spawn_type==(el.values.random and "random" or "ordered"))
            end
        end
    end
    if id=="framing_frame_1" then paintings(e)
    elseif id=="framing_frame_2" then
        assert(e[102065].values.global_event=="police_called")
        assert(e[101687].values.on_executed[6].id==102989)
        assert(e[e[102065].values.on_executed[4].id].values.AI_event=="police_weapons_hot")
        ElementWhisperState:new({is_debug=no},e[102989]):on_executed()
        assert(ai.whisper)
        local civs=0
        for _,elem in pairs(e) do if elem.class=="ElementSpawnCivilian" then civs=civs+1 end end
        assert(civs==3)
    elseif id=="framing_frame_3" then
        assert(e[101583].values.event=="complete" and #e[101583].values.elements==3)
        for _,i in ipairs({100982,101006,102538}) do
            local a=e[i].values
            assert(a.instigator=="enemies" and not a.enabled)
            assert(e[a.on_executed[1].id].class=="ElementSpecialObjective")
        end
        local door={get_attention=yes,set_attention=nop}
        local other={get_attention=yes,set_attention=nop}
        w:_project_assign_unit_data({attention=function() return door end},units[100476])
        w:_project_assign_unit_data({attention=function() return other end},units[103959])
        assert(not door:get_attention() and other:get_attention())
        assert(not ai.called)
        local alarm=ElementAiGlobalEvent:new({is_debug=no},e[e[101583].values.on_executed[1].id])
        alarm:on_executed()
        assert(ai.called=="cop")
    elseif id=="alex_1" then
        assert(units[101474].name:match("str_vehicle_van_player$"))
        assert(units[101474].mesh_variation=="anim_door_rear_both_open")
        assert(math.abs(units[101474].position.x+1392.01)<0.01)
    elseif id=="alex_2" then apartments(m,e)
    elseif id=="welcome_to_the_jungle_1" then
        local n=0
        for _ in pairs(units) do n=n+1 end
        assert(n==2287 and mass==1860)
    elseif id=="four_stores" then
        assert(units[102097].position.x==650 and units[102097].position.y==-4184)
        assert(units[100537].position.x==527 and units[100537].position.y==-1853)
    end
    w:init_done()
    assert(not w._op_u2_data and w:get_cover_data())
    w:unload_packages()
    assert(not w._op_u2_id)
    end
end
-- Escapes and the four Vlad maps use their own exact-native fixture tests.
local et,el,ep,eb=22009-2709-6520,19658-2360-6010,59413-12484-11448,18874-5128-3177
if rats_fixture then et,el,ep,eb=et+3033,el+2975,ep+6436,eb+3519 end
if not watchdogs_fixture then et,el,ep,eb=et-1543,el-1432,ep-6432,eb-2283 end
if not bigoil_fixture then et,el,ep,eb=et-2708,el-2462,ep-5496,eb-2999 end
if not stores_fixture then et,el,ep,eb=et-1239,el-984,ep-2243,eb-502 end
assert(total==et and links==el and placed==ep and brush==eb,
    string.format("map totals got %d/%d/%d/%d expected %d/%d/%d/%d",total,links,placed,brush,et,el,ep,eb))
assert(sample("firestarter_3","narratives/h_firestarter/stage_3").native)
assert(sample("branchbank","narratives/h_firestarter/stage_3").native)
assert(sample("rat","narratives/h_alex_must_die/stage_1").native)
assert(sample("gallery","narratives/e_framing_frame/stage_1").native)
assert(sample("alex_1","narratives/e_framing_frame/stage_1").native)
MassUnitManager.can_spawn_unit=no
local van="units/payday2/vehicles/str_vehicle_van_player/str_vehicle_van_player"
local extra=0
PackageManager.has=function(_,kind,asset) return asset~=van or extra==1 end
managers.dyn_resource={
    load=function(_,kind,asset,pkg,async)
        assert(asset==van and not async and pkg=="packages/dyn_resources")
        extra=extra+1
    end,
    unload=function(_,kind,asset) assert(asset==van) extra=extra-1 end
}
if rats_fixture then
    local temporary=sample("alex_1","narratives/h_alex_must_die/stage_1")
    assert(temporary._op_u2_id=="alex_1" and extra==1)
    temporary:unload_packages()
    assert(extra==0)
end
PackageManager.has=no
DB.has=function(_,kind) return kind~="unit" end
assert(sample("alex_1","narratives/h_alex_must_die/stage_1").native)
assert(M:_serialize_to_script("mission","levels/narratives/h_alex_must_die/stage_1/mission")=="native")
print("PASS: generic maps; native bank, Rats, Watchdogs, Big Oil, escapes and Vlad fixtures tested separately",total,links,placed,brush)
