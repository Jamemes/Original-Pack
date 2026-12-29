ModPath = "./"
local function read(p)
	local f=assert(io.open(p,"rb"));local s=f:read("*a");f:close();return s
end
local function close(a,b)
	assert(type(a)=="number" and math.abs(a-b)<1e-9, tostring(a).." ~= "..tostring(b))
end
math.clamp = function(v,min,max) return math.min(math.max(v,min),max) end
math.lerp = function(a,b,t) return a+(b-a)*t end
tweak_data={weapon={first={stats={concealment=20}},second={stats={concealment=25}}},blackmarket={armors={level_2={upgrade_level=2}}}}
local bm_class={}
BlackMarketManager=bm_class
local bm=setmetatable({
	equipped_primary=function() return {weapon_id="first",factory_id="first",blueprint={"part"}} end,
	equipped_secondary=function() return {weapon_id="second",factory_id="second",blueprint={}} end,
	equipped_armor=function() return "level_2" end,
	get_concealment_of_peer=function(self,peer) return self:_get_concealment_from_peer(peer) end
},{__index=BlackMarketManager})
local upgrades={suspicion_multiplier=0.75,passive_suspicion_multiplier=0.75,camouflage_bonus=1.25}
managers={blackmarket=bm,weapon_factory={get_stats=function(self,id) return {concealment=id=="first" and 2 or 0} end},player={
	upgrade_value=function(self,category,id,default) return upgrades[id] or default end,
	upgrade_value_by_level=function(self,category,id,level) return upgrades[id] or 1 end
}}
local s=read("lib/managers/blackmarketmanager.lua")
local n=assert(s:find("-- Update 2 visibility: legacy source",1,true))
assert((loadstring or load)(s:sub(n)))()
local count=0
local function test(name,fn) fn();count=count+1;print("PASS "..name) end
test("U2 visibility uses primary and attachment, secondary and armor +3 only", function()
	close(bm:calculate_weapon_visibility("primaries"),8)
	close(bm:calculate_weapon_visibility("secondaries"),5)
	close(bm:calculate_armor_visibility("level_2"),3)
	close(bm:get_real_visibility_index_of_local_player(),19)
	local mul,index=bm:_get_concealment_from_local_player()
	close(mul,1/1.15);close(index,12)
end)
Hooks={PostHook=function(self,class,method,id,post)
	local before=assert(class[method],method)
	class[method]=function(obj,...)
		local result=before(obj,...)
		post(obj,...)
		return result
	end
end}
PlayerBase={}
assert(loadfile("hooks/visibility/playerbase.lua"))()
local function state(class)
	return setmetatable({_suspicion_settings={init_buildup_mul=1,init_range_mul=1,multipliers={}},_detection_settings={init_delay_mul=1,init_range_mul=1,multipliers={}}},{__index=class})
end
local p=state(PlayerBase)
test("local old equipment + both skills + camouflage and no HUD offset",function()
	p:update_concealment()
	close(p._suspicion_settings.buildup_mul,1.15*0.75*0.75)
	close(p._suspicion_settings.range_mul,1)
	close(p._detection_settings.delay_mul,1.25/1.15)
	close(p._detection_settings.range_mul,1.25/1.15)
	close(p._suspicion_settings.hud_offset,0)
end)
test("interaction detection penalty applies and resets",function()
	PlayerStandard={_start_action_interact=function(self) self._interact_expire_t=1 end,_interupt_action_interact=function(self) self._interact_expire_t=nil end,_end_action_interact=function(self) self._interact_expire_t=nil end}
	assert(loadfile("hooks/visibility/interaction.lua"))()
	local ps=setmetatable({_unit={base=function() return p end}},{__index=PlayerStandard})
	ps:_start_action_interact()
	close(p._detection_settings.range_mul,0.5*1.25/1.15)
	ps:_end_action_interact()
	close(p._detection_settings.range_mul,1.25/1.15)
end)
HuskPlayerBase=setmetatable({
	set_upgrade_value=function(self,cat,up,level)
		self._upgrades[cat]=self._upgrades[cat] or {}
		self._upgrades[cat][up]=managers.player:upgrade_value_by_level(cat,up,level)
		if up=="suspicion_multiplier" then self:set_suspicion_multiplier(up,self._upgrades[cat][up]) end
	end,
	upgrade_value=function(self,cat,up) return self._upgrades[cat] and self._upgrades[cat][up] end,
	load=function(self,data) self._concealment_modifier=nil end
},{__index=PlayerBase})
assert(loadfile("hooks/visibility/huskplayerbase.lua"))()
local h=state(HuskPlayerBase); h._upgrades={};h._upgrade_levels={}
test("remote load receives correct visibility without modern concealment perk",function()
	h:load({concealment_modifier=1/1.15})
	close(h._suspicion_settings.buildup_mul,1.15)
	close(h._detection_settings.range_mul,1/1.15)
	h:set_upgrade_value("player","suspicion_multiplier",1)
	h:set_upgrade_value("player","passive_suspicion_multiplier",1)
	h:set_upgrade_value("player","camouflage_bonus",1)
	close(h._suspicion_settings.buildup_mul,1.15*0.75*0.75)
	close(h._detection_settings.range_mul,1.25/1.15)
	assert(h._concealment_modifier==nil)
end)
test("no cosmetic, melee or modern risk modifiers in formula",function()
	local data={primaries=bm:equipped_primary(),secondaries=bm:equipped_secondary(),armors="level_2",melee_weapons="future_melee"}
	data.primaries.cosmetics={id="future",quality="mint"}
	close(bm:get_real_visibility_index_from_custom_data(data),19)
	close(bm:visibility_modifiers(),0)
end)
test("mission-start local visibility uses applied equipment and not a stale peer outfit",function()
	local stale={blackmarket_outfit=function()return {primary={weapon_id="first",factory_id="first",blueprint={}},secondary={weapon_id="second",factory_id="second",blueprint={}},armor="level_2"}end}
	-- Change the supposed peer's data to an incomplete initial network kit.
	stale.blackmarket_outfit=function()return {primary={},secondary={},armor="level_2"}end
	managers.network={session=function()return {local_peer=function()return stale end}end}
	p:update_concealment()
	close(p._suspicion_settings.multipliers.equipment,1.15)
	close(p._detection_settings.multipliers.equipment,1/1.15)
	managers.network=nil
end)
test("remote load uses the synchronized equipment multiplier over stale peer outfit",function()
	local stale={blackmarket_outfit=function()return {primary={},secondary={},armor="level_2"}end}
	managers.network={session=function()return {peer_by_unit=function()return stale end}end}
	h:load({concealment_modifier=1/1.5})
	close(h._suspicion_settings.multipliers.equipment,1.5)
	close(h._detection_settings.multipliers.equipment,1/1.5)
	-- Subsequent verified peer outfit updates go through the native path.
	stale.blackmarket_outfit=function()return {primary=bm:equipped_primary(),secondary=bm:equipped_secondary(),armor="level_2"}end
	h:update_concealment()
	close(h._detection_settings.multipliers.equipment,1/1.15)
	managers.network=nil
end)
test("every reachable original visibility index preserves original range and delay direction",function()
	local original={.5,.5,.75,.75,.75,.75,.75,.75,.75,1.15,1.15,1.15,1.15,1.15,1.15,1.15,1.15,1.15,1.15,1.15,1.35,1.35,1.35,1.35,1.35,1.35,1.35,1.35,1.5,1.5}
	tweak_data.blackmarket.armors.level_1={upgrade_level=1}
	local a,b=tweak_data.weapon.first.stats.concealment,tweak_data.weapon.second.stats.concealment
	tweak_data.weapon.second.stats.concealment=30
	for i=3,30 do
		tweak_data.weapon.first.stats.concealment=30-(i-3)-2
		local con,index=bm:_get_concealment(bm:equipped_primary(),bm:equipped_secondary(),"level_1")
		close(con,1/original[i]);close(index,31-i)
		p:set_detection_multiplier("equipment",con)
		close(p._detection_settings.multipliers.equipment,1/original[i])
	end
	tweak_data.weapon.first.stats.concealment=a;tweak_data.weapon.second.stats.concealment=b
end)
print(count.." integrated visibility checks passed")
