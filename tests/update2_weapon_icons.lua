-- Run from Original-Pack root.
local function assert_flip(bitmap)
    local r=assert(bitmap.rect,"firearm not mirrored")
    assert(r[1]==128 and r[2]==0 and r[3]==-128 and r[4]==64)
end
function alive(v)return v~=nil end
function class(base)local c={};c.__index=c;c.super=base;return setmetatable(c,{__index=base})end
math.round=function(x)return math.floor(x+.5)end
table.size=function(t)local n=0 for _ in pairs(t) do n=n+1 end return n end
utf8.to_upper=string.upper
local function bitmap(texture)
 local b={texture=texture}
 function b:texture_width()return 128 end
 function b:texture_height()return 64 end
 function b:set_texture_rect(...)self.rect={...}end
 return b
end

BlackMarketGuiSlotItem={texture_loaded_clbk=function(self)self._loading_texture=nil;self._bitmap=bitmap(self._data.bitmap_texture);return "ready" end}
dofile("hooks/hud_u2/weapon_icons.lua")
for _,path in ipairs({"guis/textures/pd2/blackmarket/icons/weapons/new_m4","guis/dlcs/test/textures/pd2/blackmarket/icons/weapons/glock_17","guis/textures/pd2/blackmarket/icons/mods/barrel","guis/textures/pd2/blackmarket/icons/masks/chains","guis/textures/pd2/blackmarket/icons/armors/level_1"}) do
 local slot=setmetatable({_data={bitmap_texture=path}},{__index=BlackMarketGuiSlotItem})
 assert(slot:texture_loaded_clbk()=="ready")
 if path:find("/blackmarket/icons/weapons/",1,true) then assert_flip(slot._bitmap) else assert(not slot._bitmap.rect) end
 slot:texture_loaded_clbk()
 if path:find("/blackmarket/icons/weapons/",1,true) then assert_flip(slot._bitmap) end
end

local function object(data)
 local b=bitmap(data and data.texture)
 b._w,b._h=200,200
 function b:w()return self._w end function b:h()return self._h end
 function b:x()return 0 end function b:y()return 0 end
 function b:bottom()return 0 end function b:right()return 0 end
 function b:center()return 0,0 end function b:shape()return 0,0,100,100 end
 function b:set_w(w)self._w=w end
 return setmetatable(b,{__index=function()return function()end end})
end
local function panel()
 local p=object();p.items={};p.bitmaps={}
 function p:clear()self.items={};self.bitmaps={}end
 function p:child(n)return self.items[n]end
 function p:bitmap(d)local b=object(d);self.bitmaps[#self.bitmaps+1]=b;if d.name then self.items[d.name]=b end return b end
 function p:rect(d)local b=object(d);self.items[d.name]=b;return b end
 function p:panel()return panel()end
 function p:text(d)return object(d)end
 return p
end
tweak_data={menu={pd2_small_font_size=12,pd2_small_font="font"},screen_colors={},chat_colors={}}
managers={menu={is_pc_controller=function()return true end},weapon_factory={get_weapon_id_by_factory_id=function(_,f)return f end},blackmarket={get_perks_from_weapon_blueprint=function()return {silencer=true}end}}
CriminalsManager={convert_old_to_new_character_workname=function(n)return n end}
BoxGuiObject={new=function()return {} end}
ModPath = "./"
dofile("lib/managers/menu/missionbriefinggui.lua")
local p=panel()
local assets=setmetatable({_panel=p,_my_menu_component_data={},post_init=function()end},{__index=AssetsItem})
assets:create_assets({{"guis/textures/pd2/blackmarket/icons/weapons/new_m4","primary",true},{"guis/textures/pd2/blackmarket/icons/armors/level_1","armor",true}},2)
assert_flip(assets._assets_list[1]);assert(not rawget(assets._assets_list[2],"rect"))
local t=panel()
local team=setmetatable({_player_slots={{panel=t}}},{__index=TeamLoadoutItem})
team:set_slot_outfit(1,"dallas",{primary={factory_id="new_m4"},secondary={factory_id="glock_17"},armor="level_1",deployable="doctor_bag"})
local firearms=0
for _,image in ipairs(t.bitmaps) do
 if image.texture:find("/blackmarket/icons/weapons/",1,true) then assert_flip(image);firearms=firearms+1 else assert(not rawget(image,"rect")) end
end
assert(firearms==2)
print("PASS: inventory weapon/DLC icons, shop refresh, briefing loadout/team firearm icons; attachments, masks, armor and equipment untouched")
