-- Exact IDs from 250.1 and the public asset-name index; engine stubs model
-- both normal map creation and the two dynamically-spawned unit paths.
ModPath = ""
local real_dofile = dofile
dofile = function(path) real_dofile(path) end
function Idstring(s)
    if type(s) == "table" then return s end
    return {key = function() return s end}
end
function alive(unit) return unit ~= nil and not unit.removed end
local editor = false
Application = {editor = function() return editor end}
local excluded = {}
for _, name in ipairs({"bullet", "computer", "cultist", "marine"}) do
    excluded[#excluded+1] = "units/pd2_dlc_eng/props/eng_prop_" .. name .. "/eng_prop_" .. name
end
for i=1,8 do excluded[#excluded+1] = "units/pd2_dlc_pda8/pickups/pda8_interactable_items/pda8_interactable_item_" .. string.format("%02d",i) end
excluded[#excluded+1] = "units/pd2_dlc_pda8/pickups/pda8_interactable_items/pda8_interactable_items"
for _, kind in ipairs({"gen_interactable_case","gen_interactable_key_case"}) do
    for _, color in ipairs({"", "_blue","_green","_purple","_red","_yellow"}) do
        excluded[#excluded+1] = "units/pd2_dlc_tng/equipment/gen_interactable_key_case/" .. kind .. color
    end
end
for _, name in ipairs({"green","yellow","red","blue","purple"}) do
    excluded[#excluded+1] = "units/pd2_dlc_gage_jobs/pickups/gen_pku_gage_" .. name .. "/gen_pku_gage_" .. name
end
local retained = {
    "units/payday2/pickups/gen_pku_keycard/gen_pku_keycard",
    "units/payday2/pickups/gen_pku_crowbar/gen_pku_crowbar",
    "units/pd2_dlc_tng/props/gen_prop_arbiter/gen_prop_gre_arbiter",
    "units/pd2_dlc_eng/masks/eng_03/msk_eng_03",
    "units/payday2/vehicles/str_vehicle_swat_van/str_vehicle_swat_van",
    "units/payday2/equipment/gen_equipment_sentry/gen_equipment_sentry"
}
local spawned=0
WorldDefinition={make_unit=function(self,data) spawned=spawned+1; return data end}
dofile("hooks/map_cleanup/worlddefinition.lua")
for _, name in ipairs(excluded) do
    assert(OriginalPackU2ExcludedCollectible(name))
    assert(OriginalPackU2ExcludedCollectible(Idstring(name)))
    assert(WorldDefinition:make_unit({name=name}) == nil)
    assert(WorldDefinition:make_unit({name=Idstring(name)}) == nil)
end
assert(spawned==0)
for _, name in ipairs(retained) do
    local data={name=name,unit_id=27}
    assert(not OriginalPackU2ExcludedCollectible(name))
    assert(WorldDefinition:make_unit(data)==data)
end
editor=true; assert(WorldDefinition:make_unit({name=excluded[1]})); editor=false

-- Generic spawn uses the native "none" branch, preserving linked execution.
CoreElementSpawnUnit={ElementSpawnUnit={init=function(self, data) self._values=data end}}
dofile("hooks/no_cloakers/missionmanager.lua")
for _, name in ipairs(excluded) do
    local elem=setmetatable({}, {__index=CoreElementSpawnUnit.ElementSpawnUnit})
    elem:init({unit_name=Idstring(name),unit_spawn_amount=2,on_executed={10}})
    assert(elem._values.unit_name=="none" and elem._values.unit_spawn_amount==2 and elem._values.on_executed[1]==10)
end
local normal=setmetatable({}, {__index=CoreElementSpawnUnit.ElementSpawnUnit})
normal:init({unit_name=Idstring(retained[1])});assert(normal._values.unit_name:key()==retained[1])
-- Native sequence evaluates its name at the first line; don't evaluate twice.
local evaluated=0
local cls = {run_parsed_func=function(self,env,func) return func(env) end,
    activate_callback=function(self,env) self.result=self:run_parsed_func(env,self._name); return self.result end}
core={import=function(_,name) assert(name=="CoreSequenceManager"); return {SpawnUnitElement=cls} end}
dofile("hooks/map_cleanup/sequencemanager.lua")
for _, name in ipairs(excluded) do
    local f=function() evaluated=evaluated+1;return Idstring(name) end
    local seq=setmetatable({_name=f},{__index=cls})
    assert(seq:activate_callback({})==nil and seq._name==f and not seq.result)
end
for _, name in ipairs(retained) do
    local f=function() evaluated=evaluated+1;return Idstring(name) end
    local seq=setmetatable({_name=f},{__index=cls})
    assert(seq:activate_callback({}):key()==name and seq._name==f)
end
assert(evaluated==#excluded+#retained)

local server=true
Network={is_server=function() return server end}
Global={game_settings={single_player=false}}
GageAssignmentTweakData={}
GageAssignmentManager={on_unit_spawned=function(self,unit)
    assert(GageAssignmentTweakData:get_num_assignment_units()==0)
    unit:set_slot(0);return false
end}
dofile("hooks/map_cleanup/gageassignmenttweakdata.lua")
dofile("hooks/map_cleanup/gageassignmentmanager.lua")
assert(GageAssignmentTweakData:get_num_assignment_units()==0 and #GageAssignmentTweakData:fetch_new_assignments()==0)
assert(not GageAssignmentManager:queue_spawn() and not GageAssignmentManager:do_spawn() and not GageAssignmentManager:can_progress())
assert(not GageAssignmentManager:on_unit_interact() and GageAssignmentManager:get_current_experience_multiplier()==1)
local pickup={set_slot=function(self,s)self.slot=s end,set_visible=function(self,s)self.visible=s end,set_enabled=function(self,s)self.enabled=s end,interaction=function(self)return {set_active=function(_,s)self.active=s end}end}
assert(GageAssignmentManager:on_unit_spawned(pickup)==false and pickup.slot==0)
server=false;pickup.slot=nil
assert(GageAssignmentManager:on_unit_spawned(pickup)==false and pickup.visible==false and pickup.enabled==false and pickup.active==false and pickup.slot==nil)


local native=0
SentryGunBase={activate_as_module=function(self) native=native+1 end,post_init=function() end}
dofile("hooks/map_cleanup/sentrygunbase.lua")
local turret="units/payday2/vehicles/gen_vehicle_turret/gen_vehicle_turret"
Global.level_data={level_id="firestarter_3"}
assert(OriginalPackU2NoTurrets())
assert(WorldDefinition:make_unit({name=turret})==nil)
assert(WorldDefinition:make_unit({name=retained[5]}))
local seq=setmetatable({_name=function() return Idstring(turret) end},{__index=cls})
assert(seq:activate_callback({})==nil)
for _, id in ipairs({"swat_van_turret_module","ceiling_turret_module","crate_turret_module"}) do
    SentryGunBase:activate_as_module("combatant",id)
end
assert(native==0)
SentryGunBase:activate_as_module("combatant","aa_turret_module")
SentryGunBase:activate_as_module("player","swat_van_turret_module")
assert(native==2)
Global.level_data.level_id="shoutout_raid"
assert(not OriginalPackU2NoTurrets())
assert(WorldDefinition:make_unit({name=turret}))
assert(seq:activate_callback({}):key()==turret)
SentryGunBase:activate_as_module("combatant","swat_van_turret_module")
assert(native==3)
Global.level_data.level_id="branchbank"
local fixture={world={elements={
    {class="ElementLogicChance",id=105649,editor_name="turret_van_chance",values={chance=60}},
    {class="ElementLogicChance",id=105999,editor_name="gold_chance",values={chance=80}},
    {class="ElementLogicChanceTrigger",id=105650,values={elements={105649},outcome="success"}},
    {class="ElementLogicChanceOperator",id=105652,values={elements={105649,105999},chance=100}},
    {class="ElementUnitSequence",id=105214,values={enabled=true,trigger_list={{notify_unit_sequence="turret_spawn",notify_unit_id=105081}}}},
    {class="ElementUnitSequence",id=105215,values={enabled=true,trigger_list={{notify_unit_sequence="turret_activate"},{notify_unit_sequence="door_open"}}}},
    {class="ElementSpawnUnit",id=105216,values={unit_name=turret}}
}}}
MissionManager={_serialize_to_script=function()return fixture end}
dofile("hooks/map_cleanup/turret_mission.lua")
local filtered=MissionManager:_serialize_to_script("mission","bank").world.elements
assert(filtered[1].values.chance==0 and filtered[2].values.chance==80)
assert(filtered[3].values.outcome=="success")
assert(#filtered[4].values.elements==1 and filtered[4].values.elements[1]==105999)
assert(filtered[5].values.enabled==false and #filtered[5].values.trigger_list==0)
assert(filtered[6].values.enabled==true and #filtered[6].values.trigger_list==1)
assert(filtered[7].values.unit_name=="none")
assert(fixture.world.elements[1].values.chance==60)
Global.level_data.level_id="shoutout_raid"
assert(MissionManager:_serialize_to_script("mission","meltdown")==fixture)
Global.level_data.level_id="kenaz"
assert(MissionManager:_serialize_to_script("mission","casino")==fixture)

WeaponTweakData={}
local function native_set(self)
    for _, key in ipairs({"swat_van_turret_module","ceiling_turret_module","crate_turret_module","aa_turret_module","sentry_gun"}) do
        self[key]={HEALTH_INIT=25000,SHIELD_HEALTH_INIT=500,BAG_DMG_MUL=100,SHIELD_DMG_MUL=1}
    end
end
WeaponTweakData.init=native_set
WeaponTweakData._set_normal=native_set
WeaponTweakData._set_overkill_145=native_set
Hooks={PostHook=function(_,class,method,id,fn)
    local orig=class[method]
    class[method]=function(self,...) orig(self,...); fn(self,...) end
end}
dofile("hooks/map_cleanup/turret_balance.lua")
WeaponTweakData:init()
assert(WeaponTweakData.swat_van_turret_module.HEALTH_INIT==700)
WeaponTweakData:_set_overkill_145()
assert(WeaponTweakData.swat_van_turret_module.HEALTH_INIT==1600)
assert(WeaponTweakData.swat_van_turret_module.SHIELD_HEALTH_INIT==55)
assert(WeaponTweakData.swat_van_turret_module.BAG_DMG_MUL==100)
assert(WeaponTweakData.aa_turret_module.HEALTH_INIT==25000)
assert(WeaponTweakData.sentry_gun.HEALTH_INIT==25000)
WeaponTweakData:_set_normal()
assert(WeaponTweakData.swat_van_turret_module.HEALTH_INIT==700)
print("PASS: collectibles, old turret pre-spawn/chance and module activation gates, native later-contract behavior, durability and AA/player preservation")
