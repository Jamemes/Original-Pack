-- Restore U2 raw crew weapon damage, ammo and fire rates on modern crew assets.
local legacy={
 c45_crew={["DAMAGE"]=1,["CLIP_AMMO_MAX"]=10,["NR_CLIPS_MAX"]=5,["alert_size"]=2500,["suppression"]=1},
 beretta92_crew={["DAMAGE"]=1,["CLIP_AMMO_MAX"]=14,["NR_CLIPS_MAX"]=4,["alert_size"]=300,["suppression"]=0.3},
 glock_18_crew={["DAMAGE"]=1,["CLIP_AMMO_MAX"]=20,["NR_CLIPS_MAX"]=8,["alert_size"]=2500,["suppression"]=0.45},
 raging_bull_crew={["DAMAGE"]=4,["CLIP_AMMO_MAX"]=6,["NR_CLIPS_MAX"]=8,["alert_size"]=5000,["suppression"]=1.8},
 m4_crew={["DAMAGE"]=2,["CLIP_AMMO_MAX"]=20,["NR_CLIPS_MAX"]=5,["alert_size"]=5000,["suppression"]=1,["auto.fire_rate"]=0.2},
 ak47_crew={["DAMAGE"]=3,["CLIP_AMMO_MAX"]=20,["NR_CLIPS_MAX"]=5,["alert_size"]=5000,["suppression"]=1,["auto.fire_rate"]=0.2},
 m14_crew={["DAMAGE"]=4,["CLIP_AMMO_MAX"]=12,["NR_CLIPS_MAX"]=8,["alert_size"]=5000,["suppression"]=1,["auto.fire_rate"]=0.2},
 m14_sniper_crew={["DAMAGE"]=5.5,["CLIP_AMMO_MAX"]=6,["NR_CLIPS_MAX"]=8,["alert_size"]=5000,["suppression"]=1},
 r870_crew={["DAMAGE"]=6,["CLIP_AMMO_MAX"]=6,["NR_CLIPS_MAX"]=4,["alert_size"]=4500,["suppression"]=1.8},
 mossberg_crew={["DAMAGE"]=6,["CLIP_AMMO_MAX"]=4,["NR_CLIPS_MAX"]=6,["alert_size"]=3000,["suppression"]=2},
 mp5_crew={["DAMAGE"]=1,["CLIP_AMMO_MAX"]=30,["NR_CLIPS_MAX"]=5,["alert_size"]=2500,["suppression"]=1,["auto.fire_rate"]=0.1},
 mac11_crew={["DAMAGE"]=2,["CLIP_AMMO_MAX"]=32,["NR_CLIPS_MAX"]=5,["alert_size"]=1000,["suppression"]=1,["auto.fire_rate"]=0.1},
 g36_crew={["DAMAGE"]=2,["CLIP_AMMO_MAX"]=20,["NR_CLIPS_MAX"]=5,["alert_size"]=5000,["suppression"]=1,["auto.fire_rate"]=0.2},
 g17_crew={["DAMAGE"]=1,["CLIP_AMMO_MAX"]=10,["NR_CLIPS_MAX"]=5,["alert_size"]=2500,["suppression"]=1},
 mp9_crew={["DAMAGE"]=1,["CLIP_AMMO_MAX"]=32,["NR_CLIPS_MAX"]=5,["alert_size"]=1000,["suppression"]=1,["auto.fire_rate"]=0.1},
 olympic_crew={["DAMAGE"]=2,["CLIP_AMMO_MAX"]=32,["NR_CLIPS_MAX"]=5,["alert_size"]=1000,["suppression"]=1,["auto.fire_rate"]=0.1},
 m16_crew={["DAMAGE"]=3,["CLIP_AMMO_MAX"]=12,["NR_CLIPS_MAX"]=8,["alert_size"]=5000,["suppression"]=1,["auto.fire_rate"]=0.2},
 aug_crew={["DAMAGE"]=2,["CLIP_AMMO_MAX"]=20,["NR_CLIPS_MAX"]=5,["alert_size"]=5000,["suppression"]=1,["auto.fire_rate"]=0.2},
 ak74_crew={["DAMAGE"]=2,["CLIP_AMMO_MAX"]=20,["NR_CLIPS_MAX"]=5,["alert_size"]=5000,["suppression"]=1,["auto.fire_rate"]=0.2},
 ak5_crew={["DAMAGE"]=2,["CLIP_AMMO_MAX"]=20,["NR_CLIPS_MAX"]=5,["alert_size"]=5000,["suppression"]=1,["auto.fire_rate"]=0.2},
 p90_crew={["DAMAGE"]=1,["CLIP_AMMO_MAX"]=32,["NR_CLIPS_MAX"]=5,["alert_size"]=1000,["suppression"]=1,["auto.fire_rate"]=0.1},
 amcar_crew={["DAMAGE"]=2,["CLIP_AMMO_MAX"]=20,["NR_CLIPS_MAX"]=5,["alert_size"]=5000,["suppression"]=1,["auto.fire_rate"]=0.2},
 mac10_crew={["DAMAGE"]=2,["CLIP_AMMO_MAX"]=32,["NR_CLIPS_MAX"]=5,["alert_size"]=1000,["suppression"]=1,["auto.fire_rate"]=0.1},
 akmsu_crew={["DAMAGE"]=3,["CLIP_AMMO_MAX"]=32,["NR_CLIPS_MAX"]=5,["alert_size"]=1000,["suppression"]=1,["auto.fire_rate"]=0.1},
 akm_crew={["DAMAGE"]=3,["CLIP_AMMO_MAX"]=20,["NR_CLIPS_MAX"]=5,["alert_size"]=5000,["suppression"]=1,["auto.fire_rate"]=0.2},
 deagle_crew={["DAMAGE"]=4,["CLIP_AMMO_MAX"]=10,["NR_CLIPS_MAX"]=5,["alert_size"]=2500,["suppression"]=1},
 serbu_crew={["DAMAGE"]=5,["CLIP_AMMO_MAX"]=6,["NR_CLIPS_MAX"]=4,["alert_size"]=4500,["suppression"]=1.8},
 saiga_crew={["DAMAGE"]=5,["CLIP_AMMO_MAX"]=6,["NR_CLIPS_MAX"]=4,["alert_size"]=4500,["suppression"]=1.8},
 huntsman_crew={["DAMAGE"]=12,["CLIP_AMMO_MAX"]=2,["NR_CLIPS_MAX"]=4,["alert_size"]=4500,["suppression"]=1.8},
 saw_crew={["DAMAGE"]=1,["CLIP_AMMO_MAX"]=2,["NR_CLIPS_MAX"]=4,["alert_size"]=4500,["suppression"]=1.8},
}
local function apply(self)
 for id,values in pairs(legacy) do
  local row=self[id]
  if row then
   for k,v in pairs(values) do
    if k=="auto.fire_rate" then if row.auto then row.auto.fire_rate=v end else row[k]=v end
   end
   if row.AMMO_MAX then row.AMMO_MAX=row.CLIP_AMMO_MAX*row.NR_CLIPS_MAX end
  end
 end
end
Hooks:PostHook(WeaponTweakData,"init","U2CrewWeaponInit",apply)
for _,method in ipairs({"_set_easy","_set_normal","_set_hard","_set_overkill","_set_overkill_145","_set_easy_wish","_set_overkill_290","_set_sm_wish"}) do
 if WeaponTweakData[method] then Hooks:PostHook(WeaponTweakData,method,"U2CrewWeapon"..method,apply) end
end
