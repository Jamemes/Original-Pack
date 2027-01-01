-- Run from mod root: texlua tests/no_cloakers_u2.lua
ModPath="./"
-- Diesel executes the file but does not propagate its return values.
local native_dofile = dofile
dofile = function(path) native_dofile(path) end
local ids={}
function Idstring(s)
 if type(s)=="table" then return s end
 if not ids[s] then ids[s]=setmetatable({name=s},{__index={key=function(self)return self.name end}}) end
 return ids[s]
end
local function clone(v)
 if type(v)~="table" or v.key then return v end
 local x={}
 for k,val in pairs(v)do x[k]=clone(val) end
 return x
end
deep_clone=clone
local spook="units/payday2/characters/ene_spook_1/ene_spook_1"
local swat="units/payday2/characters/ene_swat_1/ene_swat_1"
local murky="units/pd2_dlc_bph/characters/ene_murkywater_cloaker/ene_murkywater_cloaker"
local regular="units/pd2_dlc_bph/characters/ene_murkywater_light/ene_murkywater_light"
local fbi="units/payday2/characters/ene_fbi_3/ene_fbi_3"
dofile("hooks/no_cloakers/unit_map.lua")
local replace=OriginalPackU2NoCloakerReplace
assert(replace(spook)==swat and replace(Idstring(spook))==Idstring(swat))
assert(replace(murky)==regular and replace(fbi)==fbi)
local known={
 {"units/pd2_dlc_gitgud/characters/ene_zeal_cloaker/ene_zeal_cloaker",swat},
 {"units/pd2_dlc_mad/characters/ene_akan_fbi_spooc_asval_smg/ene_akan_fbi_spooc_asval_smg","units/pd2_dlc_mad/characters/ene_akan_cs_swat_ak47_ass/ene_akan_cs_swat_ak47_ass"},
 {"units/pd2_dlc_hvh/characters/ene_spook_hvh_1/ene_spook_hvh_1","units/pd2_dlc_hvh/characters/ene_swat_hvh_1/ene_swat_hvh_1"},
 {"units/pd2_dlc_bex/characters/ene_swat_cloaker_policia_federale/ene_swat_cloaker_policia_federale","units/pd2_dlc_bex/characters/ene_swat_policia_federale/ene_swat_policia_federale"}
}
for _,pair in ipairs(known)do assert(replace(pair[1])==pair[2] and replace(Idstring(pair[1]))==Idstring(pair[2]))end

local medic="units/payday2/characters/ene_medic_m4/ene_medic_m4"
local shotgun="units/payday2/characters/ene_medic_r870/ene_medic_r870"
assert(replace(medic)==swat and replace(Idstring(shotgun))==Idstring(swat))
GroupAITweakData={init=function(self)
 self.special_unit_spawn_limits={medic=3,tank=2}
 self.unit_categories={
   medic_M4={special_type="medic",unit_types={america={Idstring(medic)}}},
   CS_swat_MP5={unit_types={america={Idstring(swat)},murkywater={Idstring(regular)}},access={walk=true,acrobatic=true}},
   spooc={unit_types={america={Idstring(spook)},murkywater={Idstring(murky)}},special_type="spooc"},
   u2_FBI_suit_stealth_MP5={unit_types={america={Idstring(fbi)}}},
   custom={unit_types={america={Idstring(spook),Idstring(fbi)}}}
 }
 local scripted={spawn={{unit="spooc",amount_min=1,rank=2,tactics={"charge"}}},amount={1,1}}
 self.enemy_spawn_groups={cane={spawn={{unit="medic_R870",rank=2,amount_min=1}}},single_spooc=scripted,FBI_spoocs=scripted,u2_FBI_spoocs={spawn={{unit="u2_FBI_suit_stealth_MP5"}}}}
 self._tactics={swat_rifle={"ranged_fire"}}
end}
Hooks={PostHook=function(_,cls,key,id,fn)local native=cls[key];cls[key]=function(self,...)native(self,...);fn(self,...)end end}
-- Existing spawn overlay must run before the no-cloaker posthook.
Hooks:PostHook(GroupAITweakData, "init", "PriorU2SpawnOverlay", function(self)
 self.enemy_spawn_groups.custom_authored={spawn={{unit="spooc",amount_min=1}}}
end)
dofile("hooks/no_cloakers/groupaitweakdata.lua")
local ai=setmetatable({},{__index=GroupAITweakData});ai:init()
assert(not ai.unit_categories.spooc.special_type and ai.unit_categories.spooc.unit_types.america[1]==Idstring(swat))
assert(ai.unit_categories.custom.unit_types.america[1]==Idstring(swat) and ai.unit_categories.custom.unit_types.america[2]==Idstring(fbi))
local spawn=ai.enemy_spawn_groups.single_spooc.spawn[1]
assert(spawn.unit=="CS_swat_MP5" and spawn.amount_min==1 and spawn.rank==2 and spawn.tactics[1]=="ranged_fire")
assert(ai.enemy_spawn_groups.custom_authored.spawn[1].unit=="CS_swat_MP5")
assert(ai.enemy_spawn_groups.FBI_spoocs==ai.enemy_spawn_groups.single_spooc and ai.enemy_spawn_groups.u2_FBI_spoocs.spawn[1].unit=="u2_FBI_suit_stealth_MP5")
ai:init();assert(ai.enemy_spawn_groups.single_spooc.spawn[1].unit=="CS_swat_MP5")

assert(ai.special_unit_spawn_limits.medic==0 and ai.special_unit_spawn_limits.tank==2)
assert(ai.unit_categories.medic_M4.special_type==nil and ai.enemy_spawn_groups.cane.spawn[1].unit=="CS_swat_MP5")
local spawned
ElementSpawnEnemyDummy={
 init=function(self,enemy)self._enemy_name=Idstring(enemy) end,
 value=function(self,key)return self.dynamic and self.dynamic[key] end,
 produce=function(self,params) spawned=params and params.name or self:value("enemy") or self._enemy_name;self.returned_params=params;return spawned end
}
dofile("hooks/no_cloakers/elementspawnenemydummy.lua")
local elem=setmetatable({},{__index=ElementSpawnEnemyDummy});elem:init(spook)
assert(elem:produce()==Idstring(swat))
elem.dynamic={enemy=Idstring(murky)}
assert(elem:produce()==Idstring(regular))
local params={name=Idstring(spook),objective={id=9},team="law1"}
assert(elem:produce(params)==Idstring(swat) and params.name==Idstring(spook) and elem.returned_params.objective==params.objective and elem.returned_params.team==params.team)
local unaffected={name=Idstring(fbi)}
elem:produce(unaffected);assert(elem.returned_params==unaffected)

CoreElementSpawnUnit={ElementSpawnUnit={init=function(self,data)self._values=clone(data)end}}
dofile("hooks/no_cloakers/missionmanager.lua")
local generic=setmetatable({},{__index=CoreElementSpawnUnit.ElementSpawnUnit})
generic:init({unit_name=Idstring(spook),counter_id=77})
assert(generic._values.unit_name==Idstring(swat) and generic._values.counter_id==77)
generic:init({unit_name="none"});assert(generic._values.unit_name=="none")

local editor=false
Application={editor=function()return editor end}
WorldDefinition={make_unit=function(self,data,offset)self.received=data;return data.name end}
dofile("hooks/no_cloakers/worlddefinition.lua")
local world=setmetatable({},{__index=WorldDefinition})
local data={name=spook,unit_id=100,mesh_variation="old",material_variation="old",triggers={}}
assert(world:make_unit(data,{})==swat and world.received.unit_id==100 and world.received.triggers==data.triggers and not world.received.mesh_variation and data.name==spook)
editor=true;assert(world:make_unit(data,{})==spook)
print("PASS U2 cloaker filtering: all six native faction assets, scripted/forced/recurring groups, parametric/fixed/dynamic enemy spawn, generic mission element and placed world units")

elem.dynamic=nil
elem:init(medic)
assert(elem:produce()==Idstring(swat))
assert(elem:produce({name=Idstring(shotgun)})==Idstring(swat))
print("PASS scripted medic, category, and fixed spawn replacement")
