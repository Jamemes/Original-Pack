-- Run with LuaJIT from the mod root. Pass the directory containing Update 2 lib/.
local root = assert(arg[1]) .. "/lib/"
function class()
    local c = {}
    function c:new(...)
        local o = setmetatable({}, {__index=self})
        o:init(...)
        return o
    end
    return c
end
function deep_clone(t)
    if type(t) ~= "table" then return t end
    local v = {}
    for k,x in pairs(t) do v[k] = deep_clone(x) end
    return v
end
require = function() end
Idstring = function(s) return s end
SystemInfo = {platform=function() return "WIN32" end}
Vector3 = function(...) return {...} end
Rotation = Vector3
math.round = function(v) return math.floor(v+0.5) end
math.lerp = function(a,b,t) return a*(1-t)+b*t end
math.clamp = function(n,a,b) return math.min(math.max(n,a),b) end
dofile(root.."tweak_data/weaponfactorytweakdata.lua")
dofile(root.."tweak_data/weapontweakdata.lua")
local u2 = WeaponTweakData:new()
local source = assert(io.open("lib/tweak_data/update2_weapon_stats.lua")):read("*a")
local weapons,lookup,parts,categories,factory_ids = assert(loadstring(source:sub(1,source:find("local function copy_table",1,true)-1).." return legacy_weapons,legacy_lookups,legacy_parts,legacy_categories,legacy_factory_ids"))()
local function compare(a,b,key)
 if type(a)=="table" and type(b)=="table" then
  for k,v in pairs(a) do compare(v,b[k],key.."."..k) end
 elseif type(a)=="number" and type(b)=="number" and math.abs(a-b)<1e-8 then return
 elseif a~=b then error(key.." "..tostring(a).." vs "..tostring(b)) end
end
for id,data in pairs(weapons) do
 compare(data,u2[id],id)
 compare(categories[id],u2[id].category,id)
end
compare(lookup,u2.stats,"lookup")
for id,p in pairs(parts) do compare(p,u2.factory.parts[id].stats or {},id);compare(u2.factory.parts[id].stats or {},p,id) end
IS_PC = true
Vector3=function()return 0 end
clone=deep_clone
mvector3 = {copy=deep_clone,add=function()end,subtract=function()end,multiply=function()end, set=function()end}
mrotation = {copy=deep_clone}
local modern = assert(arg[2]) .. "/lib/tweak_data/"
WeaponFactoryTweakData,WeaponTweakData = nil,nil
function table.contains(list,v)for _,x in ipairs(list) do if x==v then return true end end return false end
function table.list_append(dst,src)for _,x in ipairs(src)do dst[#dst+1]=x end return dst end
function table.size(list)local n=0 for _ in pairs(list)do n=n+1 end return n end
function table.shallow_copy(t)return deep_clone(t) end
function table.map_append(dst,src)for k,x in pairs(src)do dst[k]=x end return dst end
function table.list_add(...) local a={} for _,src in ipairs({...})do table.list_append(a,src)end return a end
function table.index_of(t,v)for i,x in ipairs(t)do if v==x then return i end end return -1 end
function table.get_vector_index(t,v) for i,x in ipairs(t)do if v==x then return i end end end
function table.map_keys(t)local a={} for k in pairs(t)do a[#a+1]=k end return a end
dofile(modern.."weaponfactorytweakdata.lua")
dofile(modern.."weaponfallofftweakdata.lua")
dofile(modern.."weapontweakdata.lua")
tweak_data = {_init_wip_weapon_factory=function() end, free_dlc_list=function()return {} end}
local current = setmetatable({}, {__index=WeaponTweakData})
tweak_data.weapon=current
current:_create_table_structure()
current:_init_data_player_weapons(tweak_data)
local apply = assert(loadstring(source:sub(1,source:find('Hooks:PostHook',1,true)-1)..' return apply_legacy_weapon_balance'))()
apply(current)
for id,data in pairs(weapons)do
 compare(data,current[id],id)
 compare(u2[id].upgrade_blocks or {},current[id].upgrade_blocks or {},id..".blocks")
end
compare(lookup,current.stats,"modern lookup")
local missing, total_parts=0,0
for id,values in pairs(parts) do
 total_parts=total_parts+1
 local part=current.factory.parts[id]
 if part then
  local adj=deep_clone(values); adj.alert_size=values.suppression
  compare(adj,part.stats or {},id)
  compare(part.stats or {},adj,id)
 else print("missing",id);missing=missing+1 end
end
print(total_parts,missing)
for id, weapon in pairs(weapons)do
 local row=current[id]
 for k,n in pairs(row.stats) do if not current.stats[k] or n>#current.stats[k] or n<1 then error("out-of-bounds stat "..id.."."..k) end end
 for k in pairs(row.stats)do if not weapon.stats[k] and k~='alert_size' and k~='total_ammo_mod' and k~='reload' then error('extra stat '..id..'.'..k) end end
end
dofile(root.."units/weapons/raycastweaponbase.lua")
dofile(root.."units/weapons/newraycastweaponbase.lua")
local ref = setmetatable(NewRaycastWeaponBase, {__index=RaycastWeaponBase})
NewRaycastWeaponBase = nil
dofile(arg[2].."/lib/units/weapons/newraycastweaponbase.lua")
assert(total_parts==266 and missing==1 and not current.factory.parts.wpn_upg_saiga_m_20rnd)
local function noop()end
local function empty()return {} end
local function no()return false end
alive=no
Hooks={PostHook=function(_,c,n,_,fn)
 local orig=c[n]
 c[n]=function(self,...)orig(self,...);fn(self,...)end
end}
local native_calls=0
NewRaycastWeaponBase.add_ammo=function()native_calls=native_calls+1;return false,0 end
dofile("lib/units/weapons/update2_raycast_stats.lua")
local skilled, silenced, delta_stats, suppressed
local player={
 upgrade_value=function(_,cat,key,default)
  if skilled then
   if key=="pick_up_ammo_multiplier" then return 1.75 end
   if key=="clip_ammo_increase" then return cat=="weapon" and 3 or 0 end
   if key=="clip_amount_increase" then return 1 end
   if key=="extra_ammo_multiplier" then return cat=="player" and 1.25 or 1.1 end
   if key:match("multiplier$") then return 1.08 end
  end
  return default or 0
 end,
 player_unit=function()return {character_damage=function()return {is_suppressed=function()return suppressed end}end}end,
 team_upgrade_value=function()return 0.95 end,has_team_category_upgrade=function()return skilled end,
 temporary_upgrade_value=function()return skilled and 1.05 or 1 end,has_category_upgrade=no
}
managers={player=player,job={is_current_job_competitive=no},blackmarket={modify_damage_falloff=noop, fire_rate_multiplier=function()return 9 end},
 weapon_factory={has_perk=function(_,perk)return perk=="silencer" and silenced end,get_perks=empty,get_ammo_data_from_weapon=empty,
 get_custom_stats_from_weapon=empty,get_stats=function()return delta_stats end,get_parts_from_weapon_by_type_or_perk=empty}}
tweak_data.upgrades={weapon_movement_penalty={}}
local function gun(class,id,db)
 return setmetatable({_name_id=id, _muzzle_effect_table={}, _trail_effect_table={},_blueprint={},
  _weapon_tweak_data_id=function()return id end, weapon_tweak_data=function()return db[id] end,
  categories=function()return db[id].categories end, _check_sound_switch=noop, _check_reticle_obj=noop,
  _chk_has_range_distance_scope=no, _chk_has_unit_health_display=no, upgrade_blocked=RaycastWeaponBase.upgrade_blocked,
  set_ammo_max_per_clip=function(o,x)o.clip=x end,set_ammo_remaining_in_clip=function(o,x)o.inclip=x end,
  set_ammo_total=function(o,x)o.total=x end,get_ammo_total=function(o)return o.total end,
  set_ammo_max=function(o,x)o.limit=x end,get_ammo_max=function(o)return o.limit end}, {__index=class})
end
local ids={}
for id in pairs(weapons)do ids[#ids+1]=id end
table.sort(ids)
assert(#ids==26)
local rolls, samples=0,0
local csv={"weapon,category,clip,total,pickup_min,pickup_max,pickup_min_skill,pickup_max_skill,fire_interval,damage,spread,recoil,suppression,rays"}
for _,id in ipairs(ids)do
 local row=u2[id]
 local min,max=unpack(row.AMMO_PICKUP)
 local stats=row.stats
 csv[#csv+1]=table.concat({id,row.category,row.CLIP_AMMO_MAX,row.AMMO_MAX,min,max,min*1.75,max*1.75,(row.auto or row.single).fire_rate,
 u2.stats.damage[stats.damage],u2.stats.spread[stats.spread],u2.stats.recoil[stats.recoil],u2.stats.suppression[stats.suppression],row.rays or 1},",")
 for pass=1,4 do
  skilled,silenced,suppressed=pass>1,pass>2,pass==4
  local a,b=gun(ref,id,u2),gun(NewRaycastWeaponBase,id,current)
  a.fire_mode=function()return row.auto and "auto" or "single" end
  delta_stats=pass>2 and {damage=2,spread=1,recoil=-1,suppression=1,extra_ammo=1} or {}
  tweak_data.weapon=u2
  a:_update_stats_values()
  delta_stats.alert_size=delta_stats.suppression
  tweak_data.weapon=current
  b:_update_stats_values()
  for _,field in ipairs({"_damage","_spread","_spread_moving","_recoil","_alert_size","_suppression","_zoom","_extra_ammo","clip","inclip","limit","total"})do
   compare(a[field],b[field],id.."."..field)
  end
  for _,name in ipairs({"damage_multiplier","recoil_multiplier","enter_steelsight_speed_multiplier","reload_speed_multiplier","fire_rate_multiplier"})do
   compare(a[name](a),b[name](b),id.."."..name)
  end
  for _,moving in ipairs({true,false})do for _,ads in ipairs({true,false})do for _,duck in ipairs({true,false})do
   local state={_moving=moving,_state_data={ducking=duck},in_steelsight=function()return ads end}
   local user={movement=function() return {_current_state=state}end}
   local x,y=b:_get_spread(user)
   tweak_data.weapon=u2
   compare(a:_get_spread(user),x,id..".spread")
   compare(x,y,id..".axes")
   tweak_data.weapon=current
  end end end
  samples=samples+1
  for _,start in ipairs({0,a.limit-1,a.limit})do
   for i=0,100 do
    a.total,b.total=start,start
    local n=0
    math.random=function()n=n+1;return i/101 end
    local ok=a:add_ammo()
    local result,added=b:add_ammo()
    assert(ok==result and b.total==a.total and added==a.total-start and n==(start==a.limit and 0 or 2),id)
    rolls=rolls+1
   end
  end
 end
end
print("Matched",samples,"weapon setups and",rolls,"U2 pickup cases")
if arg[3] then local f=assert(io.open(arg[3],"w"));f:write(table.concat(csv,"\n"),"\n");f:close()end
local function sum(f,db)
 local t={}
 for _,part in ipairs(f.default_blueprint) do
  local p=db.factory.parts[part]
  local override=(f.override or {})[part]
  for k,v in pairs(override and override.stats or p.stats or {})do t[k]=(t[k] or 0)+v end
 end
 return t
end
assert(#factory_ids==26)
for _,f in ipairs(factory_ids)do
 local t,v=sum(u2.factory[f],u2),sum(current.factory[f],current)
 for k in pairs(lookup)do compare(t[k] or 0,v[k] or 0,f.."."..k) end
end
local a,b=gun(NewRaycastWeaponBase,"new_m4",current),gun(NewRaycastWeaponBase,"saw",current)
a.total,b.total,a.limit,b.limit=1,1,150,100
local calls,consumed,sent,sounds=0,0,0,0
math.random=function()calls=calls+1;return 0.5 end
local function entry(w)return {unit={base=function()return w end}} end
local inventory={available_selections=function()return {entry(a),entry(b)}end}
local user={inventory=function()return inventory end,character_damage=function()return {dead=no}end,
 sound=function()return {play=function()sounds=sounds+1 end}end}
Network={is_client=function()return true end}
managers.network={session=function()return {send_to_host=function(_,name)assert(name=="sync_pickup");sent=sent+1 end}end}
AmmoClip={}
dofile("lib/units/pickups/ammoclip.lua")
local function box()return setmetatable({_ammo_box=true,consume=function()consumed=consumed+1 end},{__index=AmmoClip})end
local clip=box()
assert(clip:_pickup(user) and not clip:_pickup(user))
assert(a.total>1 and b.total==1 and calls==2 and consumed==1 and sent==1 and sounds==1)
a.total,b.total=a.limit,b.limit
assert(not box():_pickup(user) and calls==2 and sent==1)
a:add_ammo(1,4);a:add_ammo(0.25)
assert(native_calls==2)
print("PASS stock blueprints, U2 box loop, sync, full reserves and special grants")
