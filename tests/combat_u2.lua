ModPath = "./"
-- Run from the mod root (Lua / texlua).
local count=0
local function test(name,fn)fn();count=count+1;print("PASS "..name)end
local function deep(t)
 assert(type(t)=="table")
 local r={};for k,v in pairs(t) do r[k]=type(v)=="table" and deep(v) or v end;return r
end
deep_clone=deep
alive=function(o)return o~=nil end
Hooks={
 PreHook=function(self,c,m,id,fn)local native=c[m];c[m]=function(self,...)fn(self,...);return native(self,...) end end,
 PostHook=function(self,c,m,id,fn)local native=c[m];c[m]=function(self,...)local result=native(self,...);fn(self,...);return result end end
}
local function enemy()
 local native={FALLOFF={{r=1000},{r=2000},{r=3000},{r=4000},{r=5000}},autofire_rounds={2,5}}
 return {HEALTH_INIT=99,damage={hurt_severity={fire={modern=true}},modern_field=17},weapon={is_pistol=deep(native),is_rifle=deep(native),is_smg=deep(native),is_shotgun_pump=deep(native),is_shotgun_mag=deep(native),is_revolver=deep(native),is_sniper=deep(native)},modern_field=123}
end
local classic={"security","cop","fbi","swat","heavy_swat","fbi_swat","fbi_heavy_swat","shield","tank","taser","sniper","gangster","biker","biker_escape"}
local bosses={"triad_boss","deep_boss","snowman_boss","piggydozer","mobster_boss","biker_boss","chavez_boss","hector_boss","hector_boss_no_armor","drug_lord_boss","drug_lord_boss_stealth","auctioneer_boss","phalanx_vip"}
CharacterTweakData={init=function(self)
 for _,id in ipairs(classic) do self[id]=enemy() end
 self.medic=enemy()
 self.phalanx_minion=enemy();self.captain=enemy();self.tank_mini=enemy()
 for _,id in ipairs(bosses) do
  self[id]=enemy();self[id].HEALTH_INIT=500;self[id].player_health_scaling_mul=1.5;self[id].headshot_dmg_mul=2
 end
end}
local native_count=0
for _,method in ipairs({"_set_easy","_set_normal","_set_hard","_set_overkill","_set_overkill_145","_set_easy_wish","_set_overkill_290","_set_sm_wish"}) do
 CharacterTweakData[method]=function(self)assert(#self.cop.weapon.is_rifle.FALLOFF==5);self.cop.HEALTH_INIT=111; for _,id in ipairs(bosses) do self[id].HEALTH_INIT = 700; self[id].player_health_scaling_mul=1.25 end;native_count=native_count+1 end
end
assert(loadfile("hooks/combat/charactertweakdata.lua"))()
local chars=setmetatable({},{__index=CharacterTweakData})
chars:init()
test("classic enemy profiles apply at init but modern-only medic stays untouched",function()
 assert(chars.cop._u2_combat_legacy and chars.cop.HEALTH_INIT~=99)
 assert(chars.cop.weapon.is_rifle.FALLOFF.normalized)
 assert(chars.cop.damage.hurt_severity.fire.modern)
 assert(chars.cop.damage.modern_field==17 and chars.cop.modern_field==123)
 assert(chars.medic.HEALTH_INIT==99 and not chars.medic._u2_combat_legacy)
end)
test("all native difficulty setters receive restored native data then classic profiles",function()
 local health=chars.cop.HEALTH_INIT
 for _,method in ipairs({"_set_easy","_set_normal","_set_hard","_set_overkill","_set_overkill_145","_set_easy_wish","_set_overkill_290","_set_sm_wish"}) do
  chars[method](chars)
  assert(chars.cop.HEALTH_INIT==health and chars.medic.HEALTH_INIT==99)
 end
 assert(native_count==8)
end)
test("reinitializing the same character object refreshes the native snapshot",function()
 chars:init()
 assert(chars.cop._u2_combat_legacy and chars.medic.HEALTH_INIT==99)
 chars:_set_normal()
 assert(chars.cop._u2_combat_legacy and chars.cop.HEALTH_INIT~=111)
end)
WeaponTweakData={init=function(self)
 self.m4_npc={DAMAGE=99,CLIP_AMMO_MAX=10,NR_CLIPS_MAX=1,AMMO_MAX=10,auto={fire_rate=0.01},usage="is_rifle",asset="native"}
 self.medic_only_npc={DAMAGE=99}
end}
assert(loadfile("hooks/combat/weapontweakdata.lua"))()
local weapons=setmetatable({},{__index=WeaponTweakData})
weapons:init()
test("historical NPC weapon values applied to current definitions only",function()
 assert(weapons.m4_npc.DAMAGE==2 and weapons.m4_npc.CLIP_AMMO_MAX==20)
 assert(weapons.m4_npc.NR_CLIPS_MAX==5 and weapons.m4_npc.AMMO_MAX==100)
 assert(weapons.m4_npc.auto.fire_rate==0.2 and weapons.m4_npc.usage=="is_rifle" and weapons.m4_npc.asset=="native")
 assert(weapons.medic_only_npc.DAMAGE==99)
end)
CopActionShoot={
 init=function(self,desc,common)self._common_data=common;self.chosen=common.char_tweak.weapon.is_rifle;return true end,
 on_inventory_event=function(self,event)self.chosen=self._common_data.char_tweak.weapon.is_rifle;return "native" end
}
local weapon={base=function()return {_name_id="m4_npc",weapon_tweak_data=function()return {usage="is_rifle"}end}end}
local common={char_tweak=chars.cop,ext_inventory={equipped_unit=function()return weapon end}}
assert(loadfile("hooks/combat/copactionshoot.lua"))()
local action=setmetatable({},{__index=CopActionShoot})
test("equipped classic NPC weapon uses per-weapon original combat data locally",function()
 local orig=common.char_tweak
 assert(action:init({},common)==true)
 assert(common.char_tweak==orig and action.chosen.FALLOFF.normalized)
 assert(action.chosen.FALLOFF[1].r==orig._u2_weapon_rows.m4.FALLOFF[1].r)
 assert(action:on_inventory_event("equip")=="native" and common.char_tweak==orig)
end)
test("all mission/event bosses and Winters have half green tank HP, no player scaling",function()
 for _,id in ipairs(bosses) do
  assert(chars[id].HEALTH_INIT==chars.tank.HEALTH_INIT/2 and chars[id].HEALTH_INIT==62.5,id)
  assert(chars[id].player_health_scaling_mul==nil and chars[id].headshot_dmg_mul==2,id)
 end
 assert(chars.phalanx_minion.HEALTH_INIT==99 and chars.captain.HEALTH_INIT==99 and chars.tank_mini.HEALTH_INIT==99)
 chars:_set_overkill()
 for _,id in ipairs(bosses) do assert(chars[id].HEALTH_INIT==62.5 and chars[id].player_health_scaling_mul==nil,id) end
end)
print(count.." combat data regressions passed")
