-- Run from mod root: texlua tests/carddrop_visuals_u2.lua
unpack=unpack or table.unpack
math.round=function(n)return math.floor(n+0.5)end
alive=function(v)return v~=nil end
callback=function(obj,_,method)return function(...)return obj[method](obj,...)end end
local function peer_id_str(id)return "peer"..tostring(id)end
local native_flips, labels = 0, 0
local Node={};Node.__index=Node
local function node(p)
 return setmetatable({children={},p=p or {},xv=0,yv=0,wv=100,hv=110,rotationv=2,visiblev=true},Node)
end
function Node:child(n)return self.children[n]end
function Node:bitmap(p)local n=node(p);self.children[p.name]=n;return n end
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

local function new_peer()
 local p=node()
 local info=node();p.children.card_info=info
 info.children.main_text=node()
 info.children.quality_text=node();info.children.quality_text.hv=15;info.children.quality_text.yv=22
 info.children.global_value_text=node();info.children.global_value_text.hv=10
 local peer=node();p.children.peer_info=peer
 peer.children.peer_name=node();peer.children.peer_infamy=node()
 for i=1,3 do
  local cp=node()
  p.children["card"..i]=cp
  cp.children.downcard=node()
 end
 return p
end
local fakes={"masks","weapon_mods","cash","xp","materials","textures","weapon_bonus"}
local rects={upcard_mask={128,0,128,180},upcard_weapon={256,0,128,180},upcard_cash={384,0,128,180},upcard_xp={0,180,128,180},upcard_material={128,180,128,180},upcard_pattern={384,180,128,180},upcard_weapon_bonus={640,0,128,180},upcard_random={640,180,128,180}}
tweak_data={hud_icons={get_icon_data=function(_,id)return "guis/textures/pd2/lootscreen/loot_cards",rects[id]end},
 lootdrop={card_fakes=fakes,type_to_card_fallback="upcard_random",type_to_card={masks="upcard_mask",materials="upcard_material",textures="upcard_pattern",weapon_mods="upcard_weapon",weapon_bonus="upcard_weapon_bonus",cash="upcard_cash",xp="upcard_xp"}}}
managers={
 localization={to_upper_text=function(_,key,data)return key end},
 weapon_factory={get_type_from_part_id=function()return "nonbonus"end},
 network={account={username=function()return "Local" end}},
 experience={current_level=function()return 30 end}
}
HUDLootScreen={
 init=function(self)
   self._peers_panel=node();self._peers_panel.children.peer1=new_peer();self._peer_data={}
 end,
 get_local_peer_id=function()return 1 end,
 make_fine_text=function()end,
 make_cards=function(self,peer)self._peers_panel.children["peer"..peer:id()]=new_peer();labels=labels+1 end,
 flipcard=function(self,p,t,clbk,id,effects)assert(not effects);native_flips=native_flips+1;return "native" end,
 show_item=function(self,id)self._peer_data[id].ready=true;self._peers_panel:child("peer"..id):child("card_info"):child("main_text"):set_text("Actual item name")end
}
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
local hud=setmetatable({},{__index=HUDLootScreen});hud:init()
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
print("PASS U2 card visuals: classic three face mapping with native asynchronous reveal, exact item data, plain peer labels, layout and flip callbacks")
