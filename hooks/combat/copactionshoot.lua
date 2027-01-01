-- NPC actions still use modern class IDs. Select the original per-weapon
-- accuracy/recoil/damage/range table locally for classic archetypes.
local usage = {
 c45_npc="c45",beretta92_npc="beretta92",raging_bull_npc="raging_bull",glock_18_npc="glock18",
 m4_npc="m4",m4_yellow_npc="m4",m14_npc="m4",m14_sniper_npc="m4",g36_npc="m4",m16_npc="m4",aug_npc="m4",ak5_npc="m4",amcar_npc="m4",akmsu_npc="m4",akm_npc="m4",
 ak47_npc="ak47",ak47_ass_npc="ak47",ak74_npc="ak47",r870_npc="r870",serbu_npc="r870",saiga_npc="r870",huntsman_npc="r870",mossberg_npc="mossberg",
 mp5_npc="mp5",mac11_npc="mp5",mp9_npc="mp5",olympic_npc="mp5",p90_npc="mp5",mac10_npc="mp5",saw_npc="mp5"
}
local function shallow(t)
 local r={} for k,v in pairs(t) do r[k]=v end return r
end
local function with_usage(common, fn, ...)
 local char=common and common.char_tweak
 local weapon=char and common.ext_inventory:equipped_unit()
 if not char or not char._u2_weapon_rows or not alive(weapon) then return fn(...) end
 local base=weapon:base()
 if char._op_u13_saiga and base._name_id=="saiga_npc" then return fn(...) end
 local class=base:weapon_tweak_data().usage
 local id=usage[base._name_id]
 if base._name_id=="mp9_npc" and char._u2_weapon_rows.mp9 then id="mp9" end
 local old=id and char._u2_weapon_rows[id]
 local native=char.weapon and char.weapon[class]
 if not old or not native then return fn(...) end
 local row=deep_clone(native)
 for k,v in pairs(old) do row[k]=type(v)=="table" and deep_clone(v) or v end
 row.FALLOFF.normalized=true
 local tmp=shallow(char)
 tmp.weapon=shallow(char.weapon)
 tmp.weapon[class]=row
 common.char_tweak=tmp
 local ok,result=pcall(fn,...)
 common.char_tweak=char
 if not ok then error(result,0) end
 return result
end
local old_init=CopActionShoot.init
function CopActionShoot:init(desc,common)
 return with_usage(common,old_init,self,desc,common)
end
local old_inventory=CopActionShoot.on_inventory_event
function CopActionShoot:on_inventory_event(event)
 if event=="shield_equip" or event=="shield_unequip" then return old_inventory(self,event) end
 return with_usage(self._common_data,old_inventory,self,event)
end
