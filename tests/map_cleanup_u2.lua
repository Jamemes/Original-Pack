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

-- Native activation runs before native disable so the unit has normal
-- registration, parent and destruction callbacks. No player kill credit.
local native,disabled=0,0
SentryGunBase={
    activate_as_module=function(self,team,id) self.id=id;native=native+1;self._unit.initialized=true end,
    post_init=function(self) self._unit.post_initialized=true end,
    get_name_id=function(self) return self.id end
}
dofile("hooks/map_cleanup/sentrygunbase.lua")
local function turret(name)
    local u={name=function()return Idstring(name or "other")end,set_visible=function(self,v)self.visible=v end}
    local base=setmetatable({_unit=u},{__index=SentryGunBase})
    u.base=function()return base end
    u.character_damage=function(self)
        return {dead=function()return self.dead end,disable=function(_,attacker,variant)
            assert(self.initialized and attacker==self and variant=="explosion");self.dead=true;disabled=disabled+1
        end}
    end
    return base,u
end
for _, id in ipairs({"swat_van_turret_module","ceiling_turret_module","crate_turret_module"}) do
    local b,u=turret("units/payday2/vehicles/gen_vehicle_turret/gen_vehicle_turret")
    b:post_init();assert(u.post_initialized and u.visible==false)
    b:activate_as_module("combatant",id);assert(u.dead and u.visible==false)
    b:activate_as_module("combatant",id)
end
assert(native==3 and disabled==3)
local b,u=turret();b:activate_as_module("combatant","aa_turret_module");assert(not u.dead and u.visible==nil)
b,u=turret();b:activate_as_module("player","swat_van_turret_module");assert(not u.dead)
assert(native==5 and disabled==3)
SentryGunDamage={load=function(self,data)self.loaded=true;self._dead=data.dead end,dead=function(self)return self._dead end}
dofile("hooks/map_cleanup/sentrygundamage.lua")
b,u=turret();b.id="swat_van_turret_module"
local dmg=setmetatable({_unit=u},{__index=SentryGunDamage})
dmg:load({dead=true});assert(dmg.loaded and u.visible==false)
b,u=turret();b.id="aa_turret_module"
dmg=setmetatable({_unit=u},{__index=SentryGunDamage});dmg:load({dead=true});assert(u.visible==nil)
print("PASS: 30 excluded collectible IDs, ordinary assets, static/dynamic/sequence spawn, Gage host/client, native automatic turret disable, AA/player sentries untouched")
