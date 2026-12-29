-- Run from mod root: texlua tests/carddrop_visuals_u2.lua
unpack=unpack or table.unpack
math.round=function(n)return math.floor(n+0.5)end
alive=function(v)return v~=nil end
callback=function(obj,_,method)return function(...)return obj[method](obj,...)end end
local function peer_id_str(id)return "peer"..tostring(id)end
local native_flips, labels = 0, 0
local Node={};Node.__index=Node
local function node(p)
 p=p or {}
 return setmetatable({children={},p=p,xv=p.x or 0,yv=p.y or 0,wv=p.w or 100,hv=p.h or 110,rotationv=p.rotation or 2,visiblev=p.visible~=false,textv=p.text or ""},Node)
end
function Node:child(n)return self.children[n]end
function Node:bitmap(p)local n=node(p);self.children[p.name or tostring(n)]=n;return n end
Node.panel=Node.bitmap;Node.text=Node.bitmap
function Node:right()return self.xv+self.wv end
function Node:set_top(v)self.yv=v end
function Node:set_size(w,h)self.wv=w;self.hv=h end
function Node:center()return self.xv+self.wv/2,self.yv+self.hv/2 end
function Node:set_center(x,y)self.xv=x-self.wv/2;self.yv=y-self.hv/2 end
function Node:set_color()end
BoxGuiObject={new=function()return {set_color=function()end} end}
function Node:show()self.visiblev=true end
function Node:hide()self.visiblev=false end
function Node:visible()return self.visiblev end
function Node:set_visible(v)self.visiblev=v end
function Node:stop()end
function Node:set_alpha(v)end
function Node:set_text(v)self.textv=v end
function Node:clear_range_color(first,last)assert(first==1 and last==utf8.len(self.textv));self.cleared_colors=true end
function Node:text_rect()return 0,0,100,20 end
function Node:h()return self.hv end
function Node:w()return self.wv end
function Node:bottom()return self.yv+self.hv end
function Node:set_h(v)self.hv=v end
function Node:set_y(v)self.yv=v end
function Node:set_center_y(v)self.centery=v end
function Node:set_right(v)self.rightv=v end
function Node:rotation()return self.rotationv end
function Node:shape()return 0,0,70,100 end
function Node:set_rotation(n)self.rotationv=n end
function Node:set_shape(...)end
function Node:set_texture_rect(...)self.rect={...}end
function Node:set_image(n)self.p.texture=n end
function Node:animate(clbk,t)self.anim=t end

local fakes={"masks","weapon_mods","cash","xp","materials","textures","weapon_bonus"}
local rects={downcard_overkill_deck={0,0,128,180},upcard_cosmetic={768,180,128,180},upcard_mask={128,0,128,180},upcard_weapon={256,0,128,180},upcard_cash={384,0,128,180},upcard_xp={0,180,128,180},upcard_material={128,180,128,180},upcard_pattern={384,180,128,180},upcard_weapon_bonus={640,0,128,180},upcard_random={640,180,128,180}}
local native_atlas="guis/textures/pd2/lootscreen/loot_cards"
local classic_atlas="guis/textures/pd2/lootscreen/originalpack_u2_card_back"
local asset="assets/"..classic_atlas..".texture"
ModPath=""
Idstring=function(s)return s end
local created,retrieved=0,0
local logs={}
function log(msg) logs[#logs+1]=msg end
local native_entry="native_game_asset"
local fail_registration=true
DB={entries={[native_atlas]=native_entry}}
function DB:has(ty,id)assert(ty=="texture");return self.entries[id]~=nil end
function DB:create_entry(ty,id,path)
 assert(ty=="texture" and id==classic_atlas and path==asset)
 if fail_registration then error("test unavailable asset") end
 local f=assert(io.open(path,"rb"));local data=f:read("*a");f:close()
 assert(#data==262272 and data:sub(1,4)=="DDS " and data:sub(85,88)=="DXT5")
 self.entries[id]=path;created=created+1
end
TextureCache={retrieve=function(self,id,kind)assert(id==classic_atlas and kind=="NORMAL");retrieved=retrieved+1 end}
tweak_data={menu={pd2_massive_font="font",pd2_large_font="font",pd2_medium_font="font",pd2_small_font="font",
 pd2_massive_font_size=40,pd2_large_font_size=32,pd2_medium_font_size=24,pd2_small_font_size=16},
 chat_colors={{},{},{},{}},screen_colors={text={},button_stage_3={},item_stage_2={}},hud_icons={get_icon_data=function(_,id)return "guis/textures/pd2/lootscreen/loot_cards",rects[id]end},
 lootdrop={global_values={infamous={color={}}},card_fakes=fakes,type_to_card_fallback="upcard_random",type_to_card={weapon_skins="upcard_cosmetic",armor_skins="upcard_cosmetic",masks="upcard_mask",materials="upcard_material",textures="upcard_pattern",weapon_mods="upcard_weapon",weapon_bonus="upcard_weapon_bonus",cash="upcard_cash",xp="upcard_xp"}}}
managers={
 localization={to_upper_text=function(_,key,data)return key end},
 weapon_factory={get_type_from_part_id=function()return "nonbonus"end},
 network={account={username=function()return "Local" end}},
 experience={current_level=function()return 30 end}
}
HUDLootScreen={
 init=function(self)
   self._downcard_icon_path,self._downcard_texture_rect=tweak_data.hud_icons:get_icon_data("downcard_overkill_deck")
   self._peers_panel=node({w=1050,h=440});self._peer_data={}
   for i=1,4 do self:create_peer(self._peers_panel,i) end
 end,
 get_local_peer_id=function()return 1 end,
 make_fine_text=function()end,
 make_cards=function(self,peer)labels=labels+1 end,
 flipcard=function(self,p,t,clbk,id,effects)assert(not effects);native_flips=native_flips+1;return "native" end,
 show_item=function(self,id)self._peer_data[id].ready=true;self._peers_panel:child("peer"..id):child("card_info"):child("main_text"):set_text("Actual item name")end
}
-- Exact native 250.1 card creation entrypoint (pinned f5715bdb).
function HUDLootScreen:create_peer(peers_panel, peer_id)
	local massive_font = tweak_data.menu.pd2_massive_font
	local large_font = tweak_data.menu.pd2_large_font
	local medium_font = tweak_data.menu.pd2_medium_font
	local small_font = tweak_data.menu.pd2_small_font
	local massive_font_size = tweak_data.menu.pd2_massive_font_size
	local large_font_size = tweak_data.menu.pd2_large_font_size
	local medium_font_size = tweak_data.menu.pd2_medium_font_size
	local small_font_size = tweak_data.menu.pd2_small_font_size
	local color = tweak_data.chat_colors[peer_id] or tweak_data.chat_colors[#tweak_data.chat_colors]
	local is_local_peer = peer_id == self:get_local_peer_id()

	self._peer_data[peer_id] = {}
	self._peer_data[peer_id].selected = 2
	self._peer_data[peer_id].wait_t = false
	self._peer_data[peer_id].ready = false
	self._peer_data[peer_id].active = false
	self._peer_data[peer_id].wait_for_lootdrop = true
	self._peer_data[peer_id].wait_for_choice = true

	local panel = peers_panel:panel({
		h = 110,
		x = 0,
		name = peer_id_str(peer_id),
		y = (peer_id - 1) * 110,
		w = peers_panel:w()
	})
	local peer_info_panel = panel:panel({
		name = "peer_info",
		w = 255,
		y = -10,
		h = panel:h() + 20
	})
	local peer_name = peer_info_panel:text({
		blend_mode = "add",
		name = "peer_name",
		text = " ",
		w = 1,
		font = medium_font,
		font_size = medium_font_size - 1,
		h = medium_font_size,
		color = color
	})
	local peer_infamy = peer_info_panel:bitmap({
		h = 16,
		name = "peer_infamy",
		visible = false,
		w = 16,
		y = 4,
		color = color
	})

	self:make_fine_text(peer_name)
	peer_name:set_right(peer_info_panel:w())
	peer_name:set_center_y(peer_info_panel:h() * 0.5)

	local max_quality = peer_info_panel:text({
		blend_mode = "add",
		name = "max_quality",
		text = " ",
		visible = false,
		w = 1,
		font = small_font,
		font_size = small_font_size - 1,
		h = medium_font_size,
		color = tweak_data.screen_colors.text
	})

	self:make_fine_text(max_quality)
	max_quality:set_right(peer_info_panel:w())
	max_quality:set_top(peer_name:bottom())

	local card_info_panel = panel:panel({
		name = "card_info",
		w = 300
	})

	card_info_panel:set_right(panel:w())

	local main_text = card_info_panel:text({
		blend_mode = "add",
		name = "main_text",
		rotation = 360,
		word_wrap = true,
		wrap = true,
		font = medium_font,
		font_size = medium_font_size,
		text = managers.localization:to_upper_text(is_local_peer and "menu_l_choose_card_local" or "menu_l_choose_card_peer")
	})
	local quality_text = card_info_panel:text({
		blend_mode = "add",
		name = "quality_text",
		text = " ",
		visible = false,
		font = small_font,
		font_size = small_font_size
	})
	local global_value_text = card_info_panel:text({
		blend_mode = "add",
		name = "global_value_text",
		rotation = 360,
		font = small_font,
		font_size = small_font_size,
		text = managers.localization:to_upper_text("menu_l_global_value_infamous"),
		color = tweak_data.lootdrop.global_values.infamous.color
	})

	global_value_text:hide()

	local _, _, _, hh = main_text:text_rect()

	main_text:set_h(hh + 2)
	self:make_fine_text(quality_text)
	self:make_fine_text(global_value_text)
	main_text:set_y(0)
	quality_text:set_y(main_text:bottom())
	global_value_text:set_y(main_text:bottom())
	card_info_panel:set_h(main_text:bottom())
	card_info_panel:set_center_y(panel:h() * 0.5)

	local total_cards_w = panel:w() - peer_info_panel:w() - card_info_panel:w() - 10
	local card_w = math.round((total_cards_w - 10) / 3)

	for i = 1, 3 do
		local card_panel = panel:panel({
			halign = "scale",
			valign = "scale",
			y = 10,
			name = "card" .. i,
			x = peer_info_panel:right() + (i - 1) * card_w + 10,
			w = card_w - 2.5,
			h = panel:h() - 10
		})
		local downcard = card_panel:bitmap({
			blend_mode = "add",
			halign = "scale",
			layer = 1,
			name = "downcard",
			valign = "scale",
			texture = self._downcard_icon_path,
			texture_rect = self._downcard_texture_rect,
			w = math.round(0.7111111111111111 * card_panel:h()),
			h = card_panel:h(),
			rotation = math.random(4) - 2
		})

		if downcard:rotation() == 0 then
			downcard:set_rotation(1)
		end

		if not is_local_peer then
			downcard:set_size(math.round(0.7111111111111111 * card_panel:h() * 0.85), math.round(card_panel:h() * 0.85))
		end

		downcard:set_center(card_panel:w() * 0.5, card_panel:h() * 0.5)

		local bg = card_panel:bitmap({
			halign = "scale",
			name = "bg",
			valign = "scale",
			texture = self._downcard_icon_path,
			texture_rect = self._downcard_texture_rect,
			color = tweak_data.screen_colors.button_stage_3
		})

		bg:set_rotation(downcard:rotation())
		bg:set_shape(downcard:shape())

		local inside_card_check = panel:panel({
			h = 100,
			w = 100,
			name = "inside_check_card" .. tostring(i)
		})

		inside_card_check:set_center(card_panel:center())
		card_panel:hide()
	end

	local box = BoxGuiObject:new(panel:panel({
		y = 5,
		x = peer_info_panel:right() + 5,
		w = total_cards_w,
		h = panel:h() - 10
	}), {
		sides = {
			1,
			1,
			1,
			1
		}
	})

	if not is_local_peer then
		box:set_color(tweak_data.screen_colors.item_stage_2)
	end

	card_info_panel:hide()
	peer_info_panel:hide()
	panel:set_alpha(0)
end


-- Native 250.1 reveal source, including wait-for-lootdrop and delayed player
-- choices. This is the actual logic the classic visual overlay wraps.
function HUDLootScreen:begin_choose_card(peer_id, card_id)
	local peer_data = self._peer_data[peer_id]

	if not peer_data.active then
		peer_data.delayed_card_id = card_id

		return
	end

	local panel = self._peers_panel:child(peer_id_str(peer_id))

	panel:stop()
	panel:set_alpha(1)

	local wait_for_lootdrop = peer_data.wait_for_lootdrop

	peer_data.wait_t = not wait_for_lootdrop and 5

	local card_info_panel = panel:child("card_info")
	local main_text = card_info_panel:child("main_text")

	main_text:set_text(managers.localization:to_upper_text(wait_for_lootdrop and "menu_l_choose_card_waiting" or "menu_l_choose_card_chosen", {
		time = 5
	}))

	local _, _, _, hh = main_text:text_rect()

	main_text:set_h(hh + 2)

	local lootdrop_data = peer_data.lootdrops
	local item_category = lootdrop_data[3]
	local item_id = lootdrop_data[4]
	local item_pc = lootdrop_data[6]
	local left_pc = lootdrop_data[7]
	local right_pc = lootdrop_data[8]

	if item_category == "weapon_mods" and managers.weapon_factory:get_type_from_part_id(item_id) == "bonus" then
		item_category = "weapon_bonus"
	end

	local cards = {}
	local card_one = card_id

	cards[card_one] = wait_for_lootdrop and 3 or item_pc

	local card_two = math.max((#cards + 1) % 4, 1)

	cards[card_two] = left_pc

	local card_three = math.max((#cards + 1) % 4, 1)

	cards[card_three] = right_pc
	peer_data.chosen_card_id = wait_for_lootdrop and card_id

	local possible_fakes = tweak_data.lootdrop.card_fakes

	for i, pc in ipairs(cards) do
		local my_card = i == card_id
		local card_panel = panel:child("card" .. i)
		local downcard = card_panel:child("downcard")
		local card_idx = my_card and item_category or possible_fakes[pc]
		local card_id = tweak_data.lootdrop.type_to_card[card_idx]
		local texture, rect, coords = tweak_data.hud_icons:get_icon_data(card_id or tweak_data.lootdrop.type_to_card_fallback)
		local upcard = card_panel:bitmap({
			blend_mode = "add",
			halign = "scale",
			layer = 1,
			name = "upcard",
			valign = "scale",
			texture = texture,
			w = math.round(0.7111111111111111 * card_panel:h()),
			h = card_panel:h()
		})

		upcard:set_rotation(downcard:rotation())
		upcard:set_shape(downcard:shape())

		if coords then
			local tl = Vector3(coords[1][1], coords[1][2], 0)
			local tr = Vector3(coords[2][1], coords[2][2], 0)
			local bl = Vector3(coords[3][1], coords[3][2], 0)
			local br = Vector3(coords[4][1], coords[4][2], 0)

			upcard:set_texture_coordinates(tl, tr, bl, br)
		else
			upcard:set_texture_rect(unpack(rect))
		end

		upcard:hide()
	end

	panel:child("card" .. card_two):animate(callback(self, self, "flipcard"), 5)
	panel:child("card" .. card_three):animate(callback(self, self, "flipcard"), 5)

	peer_data.wait_for_choice = nil
end

function HUDLootScreen:begin_flip_card(peer_id)
	local peer_data = self._peer_data[peer_id]

	peer_data.wait_t = 5

	local lootdrop_data = peer_data.lootdrops
	local item_category = lootdrop_data[3]
	local item_id = lootdrop_data[4]
	local item_pc = lootdrop_data[6]

	if item_category == "weapon_mods" and managers.weapon_factory:get_type_from_part_id(item_id) == "bonus" then
		item_category = "weapon_bonus"
	end

	local card_id = tweak_data.lootdrop.type_to_card[item_category or table.random(tweak_data.lootdrop.card_fakes)]
	local texture, rect, coords = tweak_data.hud_icons:get_icon_data(card_id or tweak_data.lootdrop.type_to_card_fallback)
	local panel = self._peers_panel:child(peer_id_str(peer_id))
	local card_info_panel = panel:child("card_info")
	local main_text = card_info_panel:child("main_text")

	main_text:set_text(managers.localization:to_upper_text("menu_l_choose_card_chosen", {
		time = 5
	}))

	local _, _, _, hh = main_text:text_rect()

	main_text:set_h(hh + 2)

	local card_panel = panel:child("card" .. peer_data.chosen_card_id)
	local upcard = card_panel:child("upcard")

	if alive(upcard) then
		upcard:set_image(texture)

		if coords then
			local tl = Vector3(coords[1][1], coords[1][2], 0)
			local tr = Vector3(coords[2][1], coords[2][2], 0)
			local bl = Vector3(coords[3][1], coords[3][2], 0)
			local br = Vector3(coords[4][1], coords[4][2], 0)

			upcard:set_texture_coordinates(tl, tr, bl, br)
		else
			upcard:set_texture_rect(unpack(rect))
		end
	end

	peer_data.chosen_card_id = nil
end


dofile("hooks/hud_u2/hudlootscreen.lua")
local unavailable=setmetatable({},{__index=HUDLootScreen});unavailable:init()
assert(unavailable._peers_panel:child("peer1"):child("card1"):child("downcard").p.texture==native_atlas)
assert(created==0 and retrieved==0 and DB.entries[native_atlas]==native_entry)
assert(#logs==1 and logs[1]:find("unavailable",1,true))
fail_registration=false
local hud=setmetatable({},{__index=HUDLootScreen});hud:init()
assert(created==1 and retrieved==1 and DB.entries[native_atlas]==native_entry)
assert(#logs==2 and logs[2]:find("texture loaded",1,true))
for i=1,4 do
 for j=1,3 do
  local row=hud._peers_panel:child("peer"..i):child("card"..j)
  for _,part in ipairs({"downcard","bg"}) do
   local obj=row:child(part)
   assert(obj.p.texture==classic_atlas and obj.p.texture_rect[1]==0 and obj.p.texture_rect[3]==128 and obj.p.texture_rect[4]==180)
  end
 end
end
local p=hud._peers_panel:child("peer1")
assert(p:child("peer_info"):child("peer_name").textv=="Local (30)")
assert(not p:child("peer_info"):child("peer_infamy").visiblev)
local function rect(i)return p:child("card"..i):child("upcard").rect end
for _,cat in ipairs({"materials","colors","textures","masks","weapon_mods","cash","xp"})do
 local loot={[3]=cat,[4]="actual",[6]=1,[7]=4,[8]=5}
 hud._peer_data[1]={active=true,wait_for_choice=true,lootdrops=loot}
 hud:begin_choose_card(1,2)
 assert(hud._peer_data[1].lootdrops==loot and loot[3]==cat and loot[4]=="actual")
 local expected=cat=="weapon_mods" and 256 or cat=="cash" and 384 or cat=="xp" and 0 or 128
 assert(rect(2)[1]==expected)
 assert(rect(1)[2]==0 and rect(3)[2]==0)
end
for _,cat in ipairs({"weapon_skins","armor_skins"}) do
 local loot={[3]=cat,[4]="skin",[6]=1,[7]=4,[8]=5}
 hud._peer_data[1]={active=true,wait_for_choice=true,lootdrops=loot}
 hud:begin_choose_card(1,2)
 local up=p:child("card2"):child("upcard")
 assert(up.p.texture==native_atlas and up.rect[1]==768 and up.rect[2]==180 and up.rect[3]==128 and up.rect[4]==180)
 assert(p:child("card2"):child("downcard").p.texture==classic_atlas)
 local pending={[7]=5,[8]=6}
 hud._peer_data[1]={active=true,wait_for_choice=true,wait_for_lootdrop=true,lootdrops=pending}
 hud:begin_choose_card(1,1)
 pending[3]=cat;pending[4]="skin";pending[6]=1;hud._peer_data[1].wait_for_lootdrop=nil
 hud:begin_flip_card(1)
 up=p:child("card1"):child("upcard")
 assert(up.p.texture==native_atlas and up.rect[1]==768 and up.rect[2]==180)
end
local loot={[7]=5,[8]=6}
hud._peer_data[1]={active=true,wait_for_choice=true,wait_for_lootdrop=true,lootdrops=loot}
hud:begin_choose_card(1,1)
assert(hud._peer_data[1].chosen_card_id==1 and hud._peer_data[1].wait_t==false)
loot[3]="materials";loot[4]="actual";loot[6]=5
hud._peer_data[1].wait_for_lootdrop=nil;hud:begin_flip_card(1)
assert(hud._peer_data[1].chosen_card_id==nil and hud._peer_data[1].wait_t==5 and rect(1)[1]==128 and rect(1)[2]==0)
assert(hud:flipcard({},5,nil,1,{flip_card="modern"})=="native" and native_flips==1)
hud:show_item(1);local info=p:child("card_info")
assert(info:child("main_text").textv=="Actual item name")
assert(info:child("global_value_text").yv==info:child("quality_text"):bottom())
local remote={id=function()return 2 end,name=function()return "Peer"end,level=function()return 55 end}
hud:make_cards(remote)
assert(hud._peers_panel:child("peer2"):child("peer_info"):child("peer_name").textv=="Peer (55)")
print("PASS U2 cardback: vendor DDS on downcard/glow only for all peers; native skin faces and async reveal preserved; missing asset fallback; original card visual regression")
