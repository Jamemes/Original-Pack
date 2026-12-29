-- Standalone regression: run from repository root with Lua 5.1+.
-- Native game managers are represented by minimal interface-compatible mocks.
function deep_clone(t)
 if type(t) ~= "table" then return t end
 local out = {}
 for k, v in pairs(t) do out[k] = deep_clone(v) end
 return out
end

local hooks = {}
Hooks = {}
function Hooks:PostHook(cls, method, id, fn) hooks[id] = fn end

CharacterTweakData = {init = function() end}
WeaponTweakData = {init = function() end}
local methods = {"_set_easy","_set_normal","_set_hard","_set_overkill","_set_overkill_145","_set_easy_wish","_set_overkill_290","_set_sm_wish"}
for _, method in ipairs(methods) do
 CharacterTweakData[method] = function() end
 WeaponTweakData[method] = function() end
end

local selection = {
 {primary="modern",primary_slot=3,skill="crew_sturdy",ability="crew_inspire",mask="dallas"},
 {primary="modern",primary_slot=1,skill="crew_healthy",ability="crew_interact",mask="wolf"}
}
local market = {
 henchman_loadout = function(self, index, filtered)
  assert(filtered)
  return selection[index]
 end,
 -- The native serializer includes primary, ability and skill, not primary_slot.
 henchman_loadout_string_from_loadout = function(self, loadout)
  return tostring(loadout.primary).." "..tostring(loadout.ability).." "..tostring(loadout.skill)
 end
}
managers = {blackmarket = market}
CriminalsManager = {
 _reserve_loadout_for = function(self, char)
  local index
  for i, data in ipairs(self._characters) do
   if i == char or data.name == char then index = i; break end
  end
  assert(index)
  local slot = self._loadout_map[self._characters[index].name] or index
  self._loadout_map[self._characters[index].name] = slot
  return market:henchman_loadout(slot, true)
 end,
 get_loadout_for = function(self, char)
  return market:henchman_loadout(self._loadout_map[char] or 1, true)
 end
}
TeamAIDamage = {}
TeamAIBase = {set_loadout = function(self,loadout) self.loadout = loadout end}

for _, file in ipairs({"charactertweakdata","weapontweakdata","criminalsmanager","teamaidamage","teamaibase"}) do
 dofile("hooks/team_ai/"..file..".lua")
end

local names = {"russian","german","spanish","american","jowi"}
local c = {
 tweak_data={criminals={character_names=names}},
 presets={gang_member_damage={HEALTH_INIT=800,hurt_severity={fire={x=1}}}}
}
for _, name in ipairs(names) do
 c[name]={weapon={is_rifle={autofire_rounds={2,5},FALLOFF={{},{},{},{},{}}}},move_speed={new="keep"}}
end
hooks.U2CrewInit(c)
assert(c.russian.damage.HEALTH_INIT == 75)
assert(c.russian.damage.BLEED_OUT_HEALTH_INIT == 10)
assert(c.russian.damage.MIN_DAMAGE_INTERVAL == 0)
assert(c.russian.damage.hurt_severity.fire.x == 1)
assert(c.russian.weapon.is_rifle.FALLOFF[1].dmg_mul == .5)
assert(c.russian.weapon.is_rifle.FALLOFF[3].mode[4] == 1)
assert(c.russian.weapon.is_rifle.autofire_rounds[2] == 5)
assert(c.russian.weapon.weapons_of_choice.primary == "wpn_fps_ass_akm_npc")
assert(c.german.weapon.weapons_of_choice.primary == "wpn_fps_smg_mp5_npc")
assert(c.russian.move_speed.stand.run.cbt.fwd == 450)
assert(c.russian.move_speed.new == "keep")
assert(c.russian._u2_combat_legacy and c.russian._u2_weapon_rows == nil)
local regen = {{1.8,.2},{2,.2},{2,1},{2.5,1.4},{2.5,1.4},{2.5,1.4},{2.5,1.4},{2.5,1.4}}
for index, method in ipairs(methods) do
 c.presets.gang_member_damage.HEALTH_INIT = 800
 hooks["U2Crew"..method](c)
 assert(c.russian.damage.HEALTH_INIT == 75)
 assert(c.russian.damage.REGENERATE_TIME == regen[index][1])
 assert(c.russian.damage.REGENERATE_TIME_AWAY == regen[index][2])
end

local w = {m4_crew={AMMO_MAX=150,auto={fire_rate=.1}},akm_crew={auto={fire_rate=.1}}}
hooks.U2CrewWeaponInit(w)
assert(w.m4_crew.DAMAGE == 2 and w.m4_crew.AMMO_MAX == 100 and w.m4_crew.auto.fire_rate == .2)
hooks.U2CrewWeapon_set_sm_wish(w)
assert(w.akm_crew.DAMAGE == 3)

local cm=setmetatable({_characters={{name="german"},{name="russian"}},_loadout_map={}},{__index=CriminalsManager})
local german=cm:_reserve_loadout_for(1)
assert(german.primary == "wpn_fps_smg_mp5_npc")
assert(not german.primary_slot and not german.ability and not german.skill)
assert(selection[1].primary_slot == 3 and selection[1].skill == "crew_sturdy")
local russian=cm:_reserve_loadout_for("russian")
assert(russian.primary == "wpn_fps_ass_akm_npc" and russian.mask == "wolf")
assert(cm:get_loadout_for("russian").primary == "wpn_fps_ass_akm_npc")
assert(cm:get_loadout_string_for("russian") == "wpn_fps_ass_akm_npc nil nil")

local bot=setmetatable({},{__index=TeamAIBase})
bot:set_loadout(selection[1])
assert(not bot.loadout.ability and not bot.loadout.skill and selection[1].skill)
assert(TeamAIDamage:_do_crew_ai_flashbang() == nil)
print("PASS: U2 team AI initialization, difficulty, weapon, reservation, serialization and perk regression")
