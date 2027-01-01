-- Run with LuaJIT from the mod directory. Pass the 250.1 Lua root.
local game=assert(arg[1],"250.1 Lua path").."/"
ModPath=""
BlackMarketTweakData={_add_desc_from_name_macro=function() end}
local v={}
function v.__div(a,b) return a end
function v.__mul(a,b) return a end
function v.__eq(a,b) return a.key==b.key end
Color=setmetatable({}, {__index=function(t,k) return t(k) end,__call=function(t,...)return setmetatable({key=table.concat({...},":")},v) end})
function table.get_key(t,v) for k,d in pairs(t) do if d==v then return k end end end
Idstring=tostring
Vector3=Color
Rotation=Color
tweak_data={free_dlc_list=function()return {}end, blackmarket=BlackMarketTweakData}
for _,cat in ipairs({"masks","colors","materials","textures"}) do
dofile(game.."lib/tweak_data/blackmarket/"..cat.."tweakdata.lua")
BlackMarketTweakData["_init_"..cat](BlackMarketTweakData,tweak_data)
end
DLCTweakData={}
package.preload["lib/tweak_data/GeneratedDLCTweakData"]=function()dofile(game.."lib/tweak_data/generateddlctweakdata.lua") end
managers={dlc={is_installing=function() return false end}}
dofile(game.."lib/tweak_data/dlctweakdata.lua")
tweak_data.weapon={}
DLCTweakData:init(tweak_data)
BlackMarketManager={}
for _,f in ipairs({"lib/managers/workshop/SkinEditor","lib/managers/workshop/ArmorSkinEditor","lib/utils/accelbyte/TelemetryConst"}) do package.loaded[f]=true end
dofile(game.."lib/managers/blackmarketmanager.lua")
dofile("lib/managers/blackmarketmanager.lua")
local b,td=BlackMarketManager,BlackMarketTweakData
local function no() return false end
local function yes() return true end
function table.contains(t,id) for _,v in pairs(t) do if v==id then return true end end end
local rights={}
local d=managers.dlc
d.is_content_achievement_locked=no
d.is_content_achievement_milestone_locked=no
d.global_value_to_dlc=function(_,gv) if gv=="paid" then return gv end end
d.is_global_value_unlocked=function(self,gv) return not self:global_value_to_dlc(gv) or self:is_dlc_unlocked(gv) end
d.is_dlc_unlocked=function(_,id) return rights[id] or (tweak_data.dlc[id] or {}).free or false end
tweak_data.dlc=DLCTweakData
tweak_data.lootdrop={global_values={normal={},infamous={}},type_weight_mod_funcs={},DEFAULT_WEIGHT=1}
tweak_data.get_value=function() return 0 end
tweak_data.dlc.test_bundle={content={loot_drops={{{type_items="masks",item_entry="bundle"}}}}}
td.masks.bundle={}
td.masks.high={infamous=true,dlc="paid"}
td.masks.testfree={dlc="free_test"}
td.masks.alternatives={dlcs={"A","B"}}
td.masks.testplain={}
td.masks.bad={unatainable=true}
td.masks.gv={global_value="paid"}
td.masks.full={dlc_list={"paid"},max_in_inventory=1}
td.materials.premium={dlc="paid"}
td.weapon_mods={addon={},stock={dlc="paid"}}
td.weapon_skins={paint={dlc="paid"}}
rights.free_test=true
local ci={masks={},primaries={}}
b._global={crafted_items=ci,weapons={amcar={unlocked=true}}}
Global={blackmarket_manager=b._global}
tweak_data.weapon={amcar={},factory={parts={addon={dlc="paid"},stock={}}}}
managers.blackmarket=b
managers.weapon_factory={get_weapon_id_by_factory_id=function()return "amcar" end,
    get_default_blueprint_by_factory_id=function()return {"stock"} end}
managers.event_jobs={get_challenge_from_reward=function()end}
managers.experience={current_level=function()return 100 end,next_level_data_points=function()return 1 end,
    next_level_data_current_points=function() return 0 end}
local granted=0
b.add_to_inventory=function()granted=granted+1 end
b.get_item_amount=function(_,_,_,id) return id=="full" and 1 or 0 end
b.outfit_string=function(self) return self:_outfit_string_mask() end
b._cleanup_blackmarket=yes
b._verify_dlc_items=yes
dofile("hooks/ownership_u2/blackmarket.lua")
local n=0
for id,mask in pairs(td.masks) do
    n=n+1
    if mask.dlc and not d:is_dlc_unlocked(mask.dlc) then assert(not b:u2_item_owned("masks",id,"normal"),id) end
end
assert(n>=683)
assert(not b:u2_item_owned("masks","bundle"))
rights.test_bundle=true
assert(b:u2_item_owned("masks","bundle"))
assert(not b:u2_item_owned("masks","alternatives"))
rights.B=true
assert(b:u2_item_owned("masks","alternatives"))
assert(not b:u2_item_owned("masks","testplain","paid"))
local nun=td.masks.nun_town
rights[nun.dlc]=true
for _,name in ipairs(nun.dlc_list) do
    assert(not b:u2_item_owned("masks","nun_town","normal"))
    rights[name]=true
end
assert(b:u2_item_owned("masks","nun_town","normal"))
LootDropManager={_global={pc_items={[10]={masks={"bad","high","testfree","full","gv"}}}}}
dofile(game.."lib/managers/lootdropmanager.lua")
dofile("lib/managers/lootdropmanager.lua")
local cards,maxed=LootDropManager:droppable_items(10,true)
assert(#cards.masks==1 and cards.masks[1].entry=="testfree" and not maxed.masks)
b:add_to_inventory("infamous","masks","high")
assert(not b:on_buy_mask_to_inventory("high","normal",3) and granted==0)
rights.paid=true
cards,maxed=LootDropManager:droppable_items(10,true)
assert(#cards.masks==3 and #maxed.masks==1)
b:add_to_inventory("infamous","masks","high")
assert(granted==1)
rights.paid=nil
b:on_buy_mask("character_locked","normal",1)
local masks=ci.masks
assert(b:crafted_mask_unlocked(1))
local bp=b:get_default_mask_blueprint()
bp.color_a,bp.color_b,bp.color=nil,nil,{id="nothing",global_value="normal"}
masks[2]={mask_id="high",global_value="normal",blueprint=bp,equipped=true}
masks[1].equipped=false
assert(not b:equip_mask(2))
assert(b:outfit_string():find("character_locked") and masks[1].equipped and not masks[2].equipped)
masks[2].mask_id="testplain"
assert(b:crafted_mask_unlocked(2) and bp.color_a and bp.color_b)
b:_cleanup_blackmarket()
assert(not bp.color and bp.color_a and bp.color_b)
bp.color_b={id="premium",global_value="normal"}
assert(not b:crafted_mask_unlocked(2))
local valid=0
for id,entry in pairs(td.colors) do
    for _,key in ipairs(entry.color_ids) do
        local old=td.mask_colors[key]
        assert(td.materials[old and old.convert_to_material or key],id)
        valid=valid+1
    end
end
local w=ci.primaries
w[1]={weapon_id="amcar",factory_id="amcar",blueprint={"stock"}}
w[2]={weapon_id="amcar",factory_id="amcar",blueprint={"stock","addon"},global_values={addon="normal"},equipped=true}
assert(b:weapon_unlocked_by_crafted("primaries",1))
assert(not b:equip_weapon("primaries",2))
assert(not b:buy_and_modify_weapon("primaries",1,"normal","addon"))
assert(not b:_set_weapon_cosmetics("primaries",1,{id="paint"}))
b:_verify_dlc_items()
assert(w[1].equipped and not w[2].equipped and w[2].blueprint[2]=="addon")
rights.paid=true
assert(b:weapon_unlocked_by_crafted("primaries",2))
print("PASS 250.1 DLC masks, colour conversion ("..valid.." channels), native card pools, unowned parts, skin and active loadout fallback")

rights.paid=nil
w[1].blueprint={"stock","addon"}
b._get_free_weapon_slot=function() return nil end
b.forced_weapon=no
managers.weapon_factory.get_factory_id_by_weapon_id=function()return "amcar" end
deep_clone=function(t) return {t[1]} end
b:_verify_dlc_items()
b:_verfify_equipped_category("primaries")
local stock=b:equipped_primary()
assert(stock.weapon_id=="amcar" and #stock.blueprint==1 and stock.blueprint[1]=="stock")
assert(w[1].blueprint[2]=="addon" and w[2].blueprint[2]=="addon")
rights.paid=true
b:_verify_dlc_items()
assert(b:equipped_primary()==w[1])
print("PASS full inventory and entitlement restoration")

local callbacks={}
Hooks={PreHook=function(_,class,key,name,callback)callbacks[key]=callback end}
NetworkPeer={}
VoteManager={REASON={invalid_mask=9}}
local logs={}
log=function(str) logs[#logs+1]=str end
dofile("hooks/ownership_u2/diagnostics.lua")
assert(callbacks._verify_cheated_outfit({},"masks","high",9)==nil)
assert(callbacks.mark_cheater({},9,true)==nil)
assert(logs[1]:find("invalid_mask masks high") and logs[2]:find("reason=invalid_mask"))
print("PASS read-only reason logging")
