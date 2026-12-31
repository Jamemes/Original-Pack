ModPath=""
local function eq(a,b) assert(a==b,tostring(a).." ~= "..tostring(b)) end
local calls={}
local function record(name)
	return function(_,id) calls[#calls+1]=name..":"..id;return true end
end
MissionAssetsManager={
	_setup_mission_assets=function(self)
		self._global={assets={}}
		for id,asset in pairs(self._tweak_data) do
			for _,stage in ipairs(asset.stages) do
				if stage=="watchdogs_1" then table.insert(self._global.assets,{id=id});break end
			end
		end
	end,
	sync_load=function(self,data)
		self._global=data.MissionAssetsManager
		for _,asset in ipairs(self._global.assets) do assert(asset.id~="grenade_crate","stale texture request") end
	end
}
for _,name in ipairs({"unlock_asset","server_unlock_asset","sync_unlock_asset","get_asset_can_unlock_by_id"}) do
	MissionAssetsManager[name]=record(name)
end
dofile("hooks/mission_assets/missionassetsmanager.lua")
local grenade={stages={"watchdogs_1","rat","other"},name_id="menu_asset_grenade_crate"}
local assets={grenade_crate=grenade,ammo_bag={stages={"watchdogs_1"}},doctor_bag={stages={"watchdogs_1"}}}
local m=setmetatable({_tweak_data=assets},{__index=MissionAssetsManager})
m:_setup_mission_assets()
eq(#m._global.assets,2);eq(#grenade.stages,0);eq(assets.grenade_crate,grenade)
for _,name in ipairs({"unlock_asset","server_unlock_asset","sync_unlock_asset","get_asset_can_unlock_by_id"}) do
	eq(m[name](m,"grenade_crate"),false)
	assert(m[name](m,"ammo_bag"))
end
eq(#calls,4)
m:sync_load({MissionAssetsManager={assets={{id="grenade_crate"},{id="doctor_bag"},{id="grenade_crate"}}}})
eq(#m._global.assets,1);eq(m._global.assets[1].id,"doctor_bag")
-- Native setup sees filtered allowed_types at registration, in map extras,
-- and at unregistration; a grenade-only point registers no purchasable type.
ElementPrePlanning={init=function(self,types) self._values={allowed_types=types,enabled=true} end}
dofile("hooks/mission_assets/elementpreplanning.lua")
local original={"ammo_bag","grenade_crate","doctor_bag"}
local el=setmetatable({}, {__index=ElementPrePlanning})
el:init(original)
eq(#el._values.allowed_types,2);eq(el._values.allowed_types[1],"ammo_bag");eq(el._values.allowed_types[2],"doctor_bag")
eq(#original,3);eq(el._values.enabled,true)
el:init({"grenade_crate"});eq(#el._values.allowed_types,0)
el:init({"doctor_bag"});eq(el._values.allowed_types[1],"doctor_bag")
-- Host/client and stale rebuys should not spend or spawn the banned type.
PrePlanningManager={
	can_reserve_mission_element=record("can_reserve"),
	is_type_disabled=function() return false end,
	get_can_rebuy_assets=function(self) return #self._rebuy_assets.assets>0 end,
	reserve_rebuy_mission_elements=function(self)
		for _,a in ipairs(self._rebuy_assets.assets) do self:reserve_mission_element(a.type,a.id) end
	end,
	sync_load=function(self,data)
		self.synced=data.PrePlanningManager
	end
}
for _,name in ipairs({"reserve_mission_element","_server_reserve_mission_element","client_reserve_mission_element","execute"}) do
	PrePlanningManager[name]=record(name)
end
dofile("hooks/mission_assets/preplanningmanager.lua")
local pp=setmetatable({_rebuy_assets={assets={{type="grenade_crate",id=1},{type="doctor_bag",id=2}}}},{__index=PrePlanningManager})
calls={}
local allowed,reason=pp:can_reserve_mission_element("grenade_crate")
eq(allowed,false);eq(reason,3);eq(pp:is_type_disabled("grenade_crate"),true)
eq(pp:is_type_disabled("ammo_bag"),false)
for _,name in ipairs({"reserve_mission_element","_server_reserve_mission_element","client_reserve_mission_element","execute"}) do
	pp[name](pp,"grenade_crate",1);pp[name](pp,"ammo_bag",2)
end
eq(#calls,4)
assert(pp:get_can_rebuy_assets());eq(#pp._rebuy_assets.assets,1);pp:reserve_rebuy_mission_elements();eq(calls[5],"reserve_mission_element:doctor_bag")
pp._rebuy_assets.assets={{type="grenade_crate",id=3}};eq(pp:get_can_rebuy_assets(),false)
pp:sync_load({PrePlanningManager={reserved_mission_elements={[1]={pack={"grenade_crate",1}},[2]={pack={"ammo_bag",1}}}}})
eq(pp.synced.reserved_mission_elements[1],nil);eq(pp.synced.reserved_mission_elements[2].pack[1],"ammo_bag")
pp:sync_load({PrePlanningManager={finished_preplan={{name_id="vote",[1]={[1]="grenade_crate",[2]="doctor_bag"}}}}})
eq(pp.synced.finished_preplan[1][1][1],nil);eq(pp.synced.finished_preplan[1][1][2],"doctor_bag")
print("PASS: grenade purchase stages, native purchase entry points, shared locations, preplanning reservation, rebuy and synced markers")
