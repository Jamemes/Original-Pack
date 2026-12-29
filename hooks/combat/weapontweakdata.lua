-- Update 2 NPC weapon balance; modern units, sounds and interfaces remain unchanged.
local legacy = {
 c45_npc = {["DAMAGE"]=1,["CLIP_AMMO_MAX"]=10,["NR_CLIPS_MAX"]=5,["alert_size"]=2500,["suppression"]=1},
 beretta92_npc = {["DAMAGE"]=1,["CLIP_AMMO_MAX"]=14,["NR_CLIPS_MAX"]=4,["alert_size"]=300,["suppression"]=0.3},
 glock_18_npc = {["DAMAGE"]=1,["CLIP_AMMO_MAX"]=20,["NR_CLIPS_MAX"]=8,["alert_size"]=2500,["suppression"]=0.45},
 raging_bull_npc = {["DAMAGE"]=4,["CLIP_AMMO_MAX"]=6,["NR_CLIPS_MAX"]=8,["alert_size"]=5000,["suppression"]=1.8},
 m4_npc = {["DAMAGE"]=2,["CLIP_AMMO_MAX"]=20,["NR_CLIPS_MAX"]=5,["alert_size"]=5000,["suppression"]=1,["auto.fire_rate"]=0.2},
 ak47_npc = {["DAMAGE"]=3,["CLIP_AMMO_MAX"]=20,["NR_CLIPS_MAX"]=5,["alert_size"]=5000,["suppression"]=1,["auto.fire_rate"]=0.2},
 m14_npc = {["DAMAGE"]=4,["CLIP_AMMO_MAX"]=12,["NR_CLIPS_MAX"]=8,["alert_size"]=5000,["suppression"]=1,["auto.fire_rate"]=0.2},
 m14_sniper_npc = {["DAMAGE"]=5.5,["CLIP_AMMO_MAX"]=6,["NR_CLIPS_MAX"]=8,["alert_size"]=5000,["suppression"]=1},
 r870_npc = {["DAMAGE"]=6,["CLIP_AMMO_MAX"]=6,["NR_CLIPS_MAX"]=4,["alert_size"]=4500,["suppression"]=1.8},
 mossberg_npc = {["DAMAGE"]=6,["CLIP_AMMO_MAX"]=4,["NR_CLIPS_MAX"]=6,["alert_size"]=3000,["suppression"]=2},
 mp5_npc = {["DAMAGE"]=1,["CLIP_AMMO_MAX"]=30,["NR_CLIPS_MAX"]=5,["alert_size"]=2500,["suppression"]=1,["auto.fire_rate"]=0.1},
 mac11_npc = {["DAMAGE"]=2,["CLIP_AMMO_MAX"]=32,["NR_CLIPS_MAX"]=5,["alert_size"]=1000,["suppression"]=1,["auto.fire_rate"]=0.1},
 g36_npc = {["DAMAGE"]=2,["CLIP_AMMO_MAX"]=20,["NR_CLIPS_MAX"]=5,["alert_size"]=5000,["suppression"]=1,["auto.fire_rate"]=0.2},
 g17_npc = {["DAMAGE"]=1,["CLIP_AMMO_MAX"]=10,["NR_CLIPS_MAX"]=5,["alert_size"]=2500,["suppression"]=1},
 mp9_npc = {["DAMAGE"]=1,["CLIP_AMMO_MAX"]=32,["NR_CLIPS_MAX"]=5,["alert_size"]=1000,["suppression"]=1,["auto.fire_rate"]=0.1},
 olympic_npc = {["DAMAGE"]=2,["CLIP_AMMO_MAX"]=32,["NR_CLIPS_MAX"]=5,["alert_size"]=1000,["suppression"]=1,["auto.fire_rate"]=0.1},
 m16_npc = {["DAMAGE"]=3,["CLIP_AMMO_MAX"]=12,["NR_CLIPS_MAX"]=8,["alert_size"]=5000,["suppression"]=1,["auto.fire_rate"]=0.2},
 aug_npc = {["DAMAGE"]=2,["CLIP_AMMO_MAX"]=20,["NR_CLIPS_MAX"]=5,["alert_size"]=5000,["suppression"]=1,["auto.fire_rate"]=0.2},
 ak74_npc = {["DAMAGE"]=2,["CLIP_AMMO_MAX"]=20,["NR_CLIPS_MAX"]=5,["alert_size"]=5000,["suppression"]=1,["auto.fire_rate"]=0.2},
 ak5_npc = {["DAMAGE"]=2,["CLIP_AMMO_MAX"]=20,["NR_CLIPS_MAX"]=5,["alert_size"]=5000,["suppression"]=1,["auto.fire_rate"]=0.2},
 p90_npc = {["DAMAGE"]=1,["CLIP_AMMO_MAX"]=32,["NR_CLIPS_MAX"]=5,["alert_size"]=1000,["suppression"]=1,["auto.fire_rate"]=0.1},
 amcar_npc = {["DAMAGE"]=2,["CLIP_AMMO_MAX"]=20,["NR_CLIPS_MAX"]=5,["alert_size"]=5000,["suppression"]=1,["auto.fire_rate"]=0.2},
 mac10_npc = {["DAMAGE"]=2,["CLIP_AMMO_MAX"]=32,["NR_CLIPS_MAX"]=5,["alert_size"]=1000,["suppression"]=1,["auto.fire_rate"]=0.1},
 akmsu_npc = {["DAMAGE"]=3,["CLIP_AMMO_MAX"]=32,["NR_CLIPS_MAX"]=5,["alert_size"]=1000,["suppression"]=1,["auto.fire_rate"]=0.1},
 akm_npc = {["DAMAGE"]=3,["CLIP_AMMO_MAX"]=20,["NR_CLIPS_MAX"]=5,["alert_size"]=5000,["suppression"]=1,["auto.fire_rate"]=0.2},
 deagle_npc = {["DAMAGE"]=4,["CLIP_AMMO_MAX"]=10,["NR_CLIPS_MAX"]=5,["alert_size"]=2500,["suppression"]=1},
 serbu_npc = {["DAMAGE"]=5,["CLIP_AMMO_MAX"]=6,["NR_CLIPS_MAX"]=4,["alert_size"]=4500,["suppression"]=1.8},
 saiga_npc = {["DAMAGE"]=5,["CLIP_AMMO_MAX"]=6,["NR_CLIPS_MAX"]=4,["alert_size"]=4500,["suppression"]=1.8},
 huntsman_npc = {["DAMAGE"]=12,["CLIP_AMMO_MAX"]=2,["NR_CLIPS_MAX"]=4,["alert_size"]=4500,["suppression"]=1.8},
 saw_npc = {["DAMAGE"]=1,["CLIP_AMMO_MAX"]=2,["NR_CLIPS_MAX"]=4,["alert_size"]=4500,["suppression"]=1.8},
}
local aliases = { m4_yellow_npc="m4_npc", ak47_ass_npc="ak47_npc" }
local function apply(self)
 for id, values in pairs(legacy) do
  local row = self[id]
  if row then
   for key,value in pairs(values) do
    if key=="auto.fire_rate" then if row.auto then row.auto.fire_rate=value end
    else row[key]=value end
   end
   if row.AMMO_MAX then row.AMMO_MAX=row.CLIP_AMMO_MAX*row.NR_CLIPS_MAX end
  end
 end
 for id, original in pairs(aliases) do
  local row=self[id]
  if row then
   for key,value in pairs(legacy[original]) do
    if key=="auto.fire_rate" then if row.auto then row.auto.fire_rate=value end
    else row[key]=value end
   end
   if row.AMMO_MAX then row.AMMO_MAX=row.CLIP_AMMO_MAX*row.NR_CLIPS_MAX end
  end
 end
end
Hooks:PostHook(WeaponTweakData,"init","U2CombatNPCWeapons",apply)
for _, method in ipairs({"_set_easy","_set_normal","_set_hard","_set_overkill","_set_overkill_145","_set_easy_wish","_set_overkill_290","_set_sm_wish"}) do
 if WeaponTweakData[method] then Hooks:PostHook(WeaponTweakData,method,"U2CombatNPCWeapons"..method,apply) end
end
