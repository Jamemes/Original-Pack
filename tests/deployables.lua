assert(loadfile("lib/managers/playermanager.lua"))
assert(loadfile("lib/managers/menu/blackmarketgui.lua"))
local function read(p)
	local f=assert(io.open(p,"rb")); local s=f:read("*a"); f:close(); return s
end
local allowed={"ammo_bag","doctor_bag","ecm_jammer","sentry_gun","trip_mine"}
local later={"armor_kit","bodybags_bag","first_aid_kit","sentry_gun_silent","grenade_crate","spy_camera"}
tweak_data={blackmarket={deployables={}},upgrades={definitions={}}}
local catalogue=tweak_data.blackmarket.deployables
for _,set in ipairs({allowed,later}) do
	for _,id in ipairs(set) do
		catalogue[id]={name_id=id}
		tweak_data.upgrades.definitions[id]={slot=1}
	end
end
tweak_data.upgrades.definitions.cable_tie={}
table.contains=function(t,v) for _,x in pairs(t) do if x==v then return true end end return false end
local native_calls={acquire=0,add=0,internal=0,equip=0}
local verified=false
PlayerManager={
	on_killshot=function() end, update_deployable_equipment_amount_to_peers=function() end,
	aquire_equipment=function(self,upgrade,id) self._global.equipment[id]=upgrade; native_calls.acquire=native_calls.acquire+1 end,
	has_aquired_equipment=function(self,id) return self._global.equipment[id] end,
	equipment_slots=function(self) return self._global.kit.equipment_slots end,
	equipment_in_slot=function(self,slot) return self._global.kit.equipment_slots[slot] end,
	set_equipment_in_slot=function(self,id,slot) self._global.kit.equipment_slots[slot or 1]=id end,
	add_equipment=function(self,params) native_calls.add=native_calls.add+1 end,
	_add_equipment=function(self,params) native_calls.internal=native_calls.internal+1 end,
	_verify_equipment_kit=function(self) assert(self._global.kit.equipment_slots[1]=="ammo_bag"); verified=true end,
	_verify_loaded_data=function(self) self:_verify_equipment_kit(true) end
}
assert(loadfile("lib/managers/playermanager.lua"))()
local p=setmetatable({_global={equipment={ammo_bag={slot=1},doctor_bag={slot=1},first_aid_kit={slot=1},cable_tie={}},kit={equipment_slots={[1]="first_aid_kit",[3]="ammo_bag",[4]="doctor_bag"}}}}, {__index=PlayerManager})
local expected={ammo_bag=true,doctor_bag=true,ecm_jammer=true,sentry_gun=true,trip_mine=true}
local testcount=0
local function test(name,fn) fn();testcount=testcount+1; print("PASS "..name) end
test("available equipment filters modern unlocks",function()
	local items=p:availible_equipment(1);assert(#items==2 and items[1]=="ammo_bag" and items[2]=="doctor_bag")
	assert(not p:has_aquired_equipment("first_aid_kit"));assert(p:has_aquired_equipment("cable_tie"))
end)
test("load sanitizes unsupported equipment and preserves specials, fixes holes",function()
	p:_verify_loaded_data();assert(verified);assert(not p._global.equipment.first_aid_kit and p._global.equipment.cable_tie)
	assert(#p._global.kit.equipment_slots==2 and p._global.kit.equipment_slots[2]=="doctor_bag") 
end)
test("later acquisition blocked, five original granted, special cable tie preserved",function()
	for _,id in ipairs(later) do p:aquire_equipment({slot=1},id); assert(not p._global.equipment[id]) end
	for _,id in ipairs(allowed) do p:aquire_equipment({slot=1},id); assert(p._global.equipment[id]) end
	p:aquire_equipment({},"cable_tie"); assert(p._global.equipment.cable_tie)
	assert(#p:availible_equipment(1)==5)
end)
test("later selection rejected without erasing original",function()
	for _,id in ipairs(later) do
		assert(p:set_equipment_in_slot(id,1)==false);assert(p:equipment_in_slot(1)=="ammo_bag")
	end
	assert(p:set_equipment_in_slot("ecm_jammer",1)==nil);assert(p:equipment_in_slot(1)=="ecm_jammer")
end)
test("runtime grants reject later deployables but keep mission specials",function()
	for _,id in ipairs(later) do p:add_equipment({equipment=id});p:_add_equipment({equipment=id}) end
	assert(native_calls.add==0 and native_calls.internal==0)
	p:add_equipment({equipment="crowbar"});p:_add_equipment({equipment="doctor_bag"})
	assert(native_calls.add==1 and native_calls.internal==1)
end)
test("read equipment slots does not mutate raw table",function()
	p._global.kit.equipment_slots[4]="spy_camera"
	local result=p:equipment_slots()
	assert(result[4]==nil and p._global.kit.equipment_slots[4]=="spy_camera")
end)
BlackMarketGui={}
BlackMarketManager={get_sorted_deployables=function(self,hide_locked)
	local r={};for id,d in pairs(catalogue) do r[#r+1]={id,d} end;table.sort(r,function(a,b) return a[1]<b[1] end);return r
end}
local bm_source=read("lib/managers/blackmarketmanager.lua")
local allowed_start=assert(bm_source:find("local UPDATE_2_DEPLOYABLES = {",1,true))
local allowed_end=assert(bm_source:find("local _u2_get_weapon_category",allowed_start,true))
local filter_start=assert(bm_source:find("local _u2_get_sorted_deployables",allowed_end,true))
local filter_end=assert(bm_source:find("-- Throwable weapons",filter_start,true))
assert((loadstring or load)(bm_source:sub(allowed_start,allowed_end-1).."\n"..bm_source:sub(filter_start,filter_end-1)))()
managers={player=p,blackmarket=setmetatable({
	get_deployable_icon=function(self,id) return id end,
	equip_deployable=function(self,data) assert(type(data)=="table" and data.name=="doctor_bag" and data.target_slot==1); native_calls.equip=native_calls.equip+1 end
},{__index=BlackMarketManager}),localization={text=function(self,id) return id end}}
local s=read("lib/managers/menu/blackmarketgui.lua")
local begin=assert(s:find("function BlackMarketGui:populate_deployables",1,true))
local ending=assert(s:find("function BlackMarketGui:populate_masks",begin,true))
local equipbegin=assert(s:find("function BlackMarketGui:lo_equip_deployable_callback",1,true))
local equipend=assert(s:find("function BlackMarketGui:destroy()",equipbegin,true))
assert((loadstring or load)(s:sub(begin,ending-1).."\n"..s:sub(equipbegin,equipend-1)))()
local gui=setmetatable({reload=function() end},{__index=BlackMarketGui})
test("actual inventory population has exactly five original items and four empty cells",function()
	local data={[10]={name="stale"},[11]={name="stale"},meta=true}
	gui:populate_deployables(data)
	for i=1,5 do assert(expected[data[i].name]) end
	for i=6,9 do assert(data[i].name=="empty") end; assert(not data[10] and not data[11] and data.meta)
end)
test("actual equip callback calls modern table signature",function()
	gui:lo_equip_deployable_callback({name="doctor_bag"})
	assert(native_calls.equip==1)
end)
print(testcount.." deployable checks passed")
