-- Test the real menu chat creation/transition + wallet layout entrypoints.
-- Native methods below are from pinned 250.1; engine widgets are mocked.
local count=0
local function check(name,fn) fn(); count=count+1; print("PASS "..name) end
math.round=function(v)return math.floor(v+0.5)end
alive=function(o)return o~=nil and not o.destroyed end
callback=function(obj,_,name)return function(...)return obj[name](obj,...)end end
local function object(params,parent)
	params=params or {}
	local o={name=params.name,children={},_x=params.x or 0,_y=params.y or 0,_w=params.w or 24,_h=params.h or 24,_visible=params.visible~=false,_parent=parent,_text=params.text or ""}
	function o:panel(p) p=p or {}; local x=object(p,self);x._h=p.h or self._h;x._w=p.w or self._w;self.children[x.name or tostring(x)]=x;return x end
	function o:bitmap(p)local x=object(p,self);self.children[x.name]=x;return x end
	function o:text(p)local x=object(p,self);self.children[x.name]=x;return x end
	function o:child(n)return self.children[n]end
	function o:h()return self._h end
	function o:w()return self._w end
	function o:x()return self._x end
	function o:y()return self._y end
	function o:top()return self._y end
	function o:bottom()return self._y+self._h end
	function o:right()return self._x+self._w end
	function o:center_y()return self._y+self._h/2 end
	function o:leftbottom()return self._x,self._y+self._h end
	function o:world_left()return self._x+(self._parent and self._parent:world_left() or 0)end
	function o:world_top()return self._y+(self._parent and self._parent:world_top() or 0)end
	function o:world_bottom()return self:world_top()+self._h end
	function o:world_right()return self:world_left()+self._w end
	function o:set_leftbottom(x,y)self._x=x;self._y=y-self._h end
	function o:set_left(x)self._x=x end
	function o:set_bottom(y)self._y=y-self._h end
	function o:set_center_y(y)self._y=y-self._h/2 end
	function o:set_x(x)self._x=x end
	function o:set_y(y)self._y=y end
	function o:set_h(h)self._h=h end
	function o:set_w(w)self._w=w end
	function o:set_size(w,h)self._w=w;self._h=h end
	function o:set_position(x,y)self._x=x;self._y=y end
	function o:move(x,y)self._x=self._x+x;self._y=self._y+y end
	function o:set_layer(layer)self._layer=layer end
	function o:text_rect()return 0,0,#tostring(self._text)*8,20 end
	function o:set_text(t)self._text=t end
	function o:set_visible(v)self._visible=v end
	function o:show()self._visible=true end
	function o:hide()self._visible=false end
	function o:visible()return self._visible end
	function o:parent()return self._parent end
	function o:remove(x)self.children[x.name]=nil;x.destroyed=true end
	return o
end
Global={}
local points=2
local chat_root=object({w=1200,h=720,x=100,y=30})
local wallet_root=object({w=1200,h=720,x=100,y=30})
local ws={panel=function()return chat_root end}
local fullws={}
local layout_count=0
managers={
	money={total_string_no_currency=function()return "123456"end},
	experience={current_level=function()return 42 end},
	skilltree={points=function()return points end},
	chat={register_receiver=function()end,unregister_receiver=function()end},
	network={session=function()return true end},
	menu={is_pc_controller=function()return true end},
	gui_data={layout_workspace=function()layout_count=layout_count+1 end,
	layout_fullscreen_16_9_workspace=function()layout_count=layout_count+1 end}
}
tweak_data={menu={pd2_small_font_size=20,pd2_small_font="font"},screen_colors={text="white"},
	hud_icons={get_icon_data=function()return "texture",{0,0,16,16}end}}
BoxGuiObject={new=function()return {}end}
Color={white={}}
IS_PC=true
MenuCallbackHandler={is_multiplayer=function()return true end}
ChatManager={GAME=1}
ChatBase={}
ChatGui={}
function ChatGui:new(workspace)local o=setmetatable({}, {__index=self});o:init(workspace);return o end
WalletGuiObject={}
MenuComponentManager={init=function()end}
function ChatGui:set_leftbottom(left, bottom)
	self._panel:set_left(left)
	self._panel:set_bottom(self._panel:parent():h() - bottom)
end

function ChatGui:show()
	self._panel:show()
	self:set_enabled(true)
end

function ChatGui:set_enabled(enabled)
	if not enabled then
		self:_loose_focus()
	end

	self._enabled = enabled
end

function ChatGui:set_channel_id(channel_id)
	managers.chat:unregister_receiver(self._channel_id, self)

	self._channel_id = channel_id

	managers.chat:register_receiver(self._channel_id, self)
end

function WalletGuiObject.move_wallet(mx, my)
	if not alive(Global.wallet_panel) then
		return
	end

	Global.wallet_panel:move(mx, my)
end

function WalletGuiObject.set_wallet_pos(mx, my)
	if not alive(Global.wallet_panel) then
		return
	end

	if mx then
		Global.wallet_panel:set_x(mx)
	end

	if my then
		Global.wallet_panel:set_y(my)
	end
end

function WalletGuiObject.remove_wallet()
	if not alive(Global.wallet_panel) or not alive(Global.wallet_panel:parent()) then
		Global.wallet_panel = nil

		return
	end

	Global.wallet_panel:parent():remove(Global.wallet_panel)

	Global.wallet_panel = nil
end

function WalletGuiObject.close_wallet(panel)
	if not alive(Global.wallet_panel) or not alive(Global.wallet_panel:parent()) then
		Global.wallet_panel = nil

		return
	end

	if panel ~= Global.wallet_panel:parent() then
		return
	end

	panel:remove(Global.wallet_panel)

	Global.wallet_panel = nil
end

function WalletGuiObject.make_fine_text(text)
	local x, y, w, h = text:text_rect()

	text:set_size(w, h)
	text:set_position(math.round(text:x()), math.round(text:y()))

	return w, h
end

function MenuComponentManager:_create_chat_gui()
	if IS_PC and MenuCallbackHandler:is_multiplayer() and managers.network:session() then
		self._preplanning_chat_gui_active = false
		self._lobby_chat_gui_active = false
		self._crimenet_chat_gui_active = false
		self._inventory_chat_gui_active = false

		if self._game_chat_gui then
			self:show_game_chat_gui()
		else
			self:add_game_chat()
		end

		self._game_chat_gui:set_params(self._saved_game_chat_params or "default")

		self._saved_game_chat_params = nil
	end
end

function MenuComponentManager:_create_lobby_chat_gui()
	if IS_PC and MenuCallbackHandler:is_multiplayer() and managers.network:session() then
		self._preplanning_chat_gui_active = false
		self._lobby_chat_gui_active = true
		self._crimenet_chat_gui_active = false
		self._inventory_chat_gui_active = false

		if self._game_chat_gui then
			self:show_game_chat_gui()
		else
			self:add_game_chat()
		end

		self._game_chat_gui:set_params(self._saved_game_chat_params or "lobby")

		self._saved_game_chat_params = nil
	end
end

function MenuComponentManager:_create_crimenet_chats_gui()
	if IS_PC and MenuCallbackHandler:is_multiplayer() and managers.network:session() then
		self._preplanning_chat_gui_active = false
		self._crimenet_chat_gui_active = true
		self._lobby_chat_gui_active = false
		self._inventory_chat_gui_active = false

		if self._game_chat_gui then
			self:show_game_chat_gui()
		else
			self:add_game_chat()
		end

		self._game_chat_gui:set_params(self._saved_game_chat_params or "crimenet")

		self._saved_game_chat_params = nil
	end
end

function MenuComponentManager:_create_preplanning_chats_gui()
	if IS_PC and MenuCallbackHandler:is_multiplayer() and managers.network:session() then
		self._preplanning_chat_gui_active = true
		self._crimenet_chat_gui_active = false
		self._lobby_chat_gui_active = false
		self._inventory_chat_gui_active = false

		if self._game_chat_gui then
			self:show_game_chat_gui()
		else
			self:add_game_chat()
		end

		self._game_chat_gui:set_params(self._saved_game_chat_params or "preplanning")

		self._saved_game_chat_params = nil
	end
end

function MenuComponentManager:_create_inventory_chats_gui(node)
	if IS_PC and MenuCallbackHandler:is_multiplayer() and managers.network:session() then
		self._preplanning_chat_gui_active = false
		self._crimenet_chat_gui_active = false
		self._lobby_chat_gui_active = false
		self._inventory_chat_gui_active = true

		if self._game_chat_gui then
			self:show_game_chat_gui()
		else
			self:add_game_chat()
		end

		local params_name = self._saved_game_chat_params or "inventory"

		if node and node:parameters().name == "blackmarket_customize_weapon_color" then
			params_name = self._saved_game_chat_params or "weapon_color_customize"
		end

		self._game_chat_gui:set_params(params_name)

		self._saved_game_chat_params = nil
	end
end

function MenuComponentManager:add_game_chat()
	if IS_PC then
		self._game_chat_gui = ChatGui:new(self._ws)

		if self._game_chat_params then
			self._game_chat_gui:set_params(self._game_chat_params)

			self._game_chat_params = nil
		end
	end
end

function MenuComponentManager:pre_set_game_chat_leftbottom(from_left, from_bottom)
	if self._game_chat_gui then
		self._game_chat_gui:set_leftbottom(from_left, from_bottom)
	else
		self._game_chat_params = self._game_chat_params or {}
		self._game_chat_params.left = from_left
		self._game_chat_params.bottom = from_bottom
	end
end

function MenuComponentManager:show_game_chat_gui()
	if self._game_chat_gui then
		self._game_chat_gui:show()
	end
end

function MenuComponentManager:resolution_changed()
	managers.gui_data:layout_workspace(self._ws)
	managers.gui_data:layout_fullscreen_16_9_workspace(self._fullscreen_ws)

	if self._tcst then
		managers.gui_data:layout_fullscreen_16_9_workspace(self._tcst)
	end
end

function MenuComponentManager:set_active_components(components, node)
	if not alive(self._ws) or not alive(self._fullscreen_ws) then
		return
	end

	local to_close = {}

	for component, callbacks in pairs(self._active_components) do
		if callbacks.close then
			to_close[component] = true
		end
	end

	table.insert(components, "socialhub_notification")

	for _, component in ipairs(components) do
		if self._active_components[component] then
			to_close[component] = nil

			self._active_components[component].create(node)
		end
	end

	for component, _ in pairs(to_close) do
		self._active_components[component]:close()
	end

	if not managers.menu:is_pc_controller() then
		self:_setup_controller_input()
	end
end

dofile("lib/managers/chatmanager.lua")
dofile("lib/managers/menu/walletguiobject.lua")
dofile("lib/managers/menu/menucomponentmanager.lua")
-- These input/text layout routines are orthogonal to positioning.
function ChatGui:_create_input_panel()end
function ChatGui:_layout_input_panel()end
function ChatGui:_layout_output_panel()end
local component=setmetatable({_ws=ws,_fullscreen_ws=fullws,_active_components={}}, {__index=MenuComponentManager})
managers.menu_component=component
local function chat()return component._game_chat_gui end
local function bottom()return chat_root:world_bottom()-chat()._panel:world_bottom()end
local function clear()
	local skill=Global.wallet_panel:child("wallet_skillpoint_icon")
	assert(chat()._panel:world_bottom()<=skill:world_top()-4)
end
check("original U2 70-unit position with no wallet",function()
	component:_create_lobby_chat_gui();assert(bottom()==70 and chat()._panel:x()==0)
end)
check("late three-row wallet creation lifts existing lobby chat above top row",function()
	WalletGuiObject.set_wallet(wallet_root)
	clear();assert(bottom()==82)
end)
check("all native menu chat presets keep the classic wallet-safe anchor",function()
	local methods={"_create_chat_gui","_create_lobby_chat_gui","_create_crimenet_chats_gui","_create_preplanning_chats_gui","_create_inventory_chats_gui"}
	for _,m in ipairs(methods)do component[m](component);assert(bottom()==82);clear()end
	local node={parameters=function()return {name="blackmarket_customize_weapon_color"}end}
	component:_create_inventory_chats_gui(node);assert(bottom()==82);clear()
end)
check("wallet visibility is live, including zero skillpoints and full hide",function()
	WalletGuiObject.set_objects_visible({"wallet_skillpoint_text","wallet_skillpoint_icon"},false)
	assert(bottom()==70)
	WalletGuiObject.set_objects_visible({"wallet_skillpoint_text","wallet_skillpoint_icon"},true)
	assert(bottom()==82)
	WalletGuiObject.hide_wallet();assert(bottom()==70)
	WalletGuiObject.set_objects_visible({"wallet_skillpoint_text","wallet_skillpoint_icon","wallet_money_text","wallet_money_icon","wallet_level_text","wallet_level_icon"},true)
	assert(bottom()==82)
end)
check("explicit pre-set and larger offsets survive named presets and do not accumulate",function()
	component:pre_set_game_chat_leftbottom(6,100)
	component:_create_lobby_chat_gui();assert(chat()._panel:x()==6 and bottom()==100)
	component:pre_set_game_chat_leftbottom(0,70)
	for i=1,5 do WalletGuiObject.refresh();assert(bottom()==82)end
	component:pre_set_game_chat_leftbottom(400,70);assert(bottom()==70)
	component:pre_set_game_chat_leftbottom(0,70);assert(bottom()==82)
end)
check("wallet movement, component visibility transition and native resolution relayout",function()
	WalletGuiObject.move_wallet(10,-10);assert(bottom()==92)
	WalletGuiObject.set_wallet_pos(0,0);assert(bottom()==82)
	wallet_root:hide()
	component:set_active_components({},nil);assert(bottom()==70)
	wallet_root:show()
	component:set_active_components({},nil);assert(bottom()==82)
	chat_root._h=800;wallet_root._h=800
	-- Native wallet creation reanchors rows to the resized safe panel.
	WalletGuiObject.set_wallet(wallet_root)
	component:resolution_changed()
	assert(layout_count==2 and bottom()==82);clear()
end)
check("wallet removal/close returns chat to baseline and creation order is safe",function()
	WalletGuiObject.close_wallet(wallet_root);assert(bottom()==70 and not Global.wallet_panel)
	component._game_chat_gui=nil
	WalletGuiObject.set_wallet(wallet_root)
	component:_create_lobby_chat_gui();assert(bottom()==82);clear()
	WalletGuiObject.remove_wallet();assert(bottom()==70 and not Global.wallet_panel)
	component._game_chat_gui=nil
	component:pre_set_game_chat_leftbottom(4,95)
	component:_create_lobby_chat_gui()
	assert(bottom()==95 and chat()._panel:x()==4)
end)
check("a self-parenting or cyclic Diesel GUI root never hangs lobby creation",function()
	-- The engine may return the root itself from parent() instead of nil.
	-- The mock keeps its geometry separate from this binding behavior.
	component:pre_set_game_chat_leftbottom(0,70)
	local native_parent=wallet_root.parent
	local calls=0
	function wallet_root:parent()
		calls=calls+1;assert(calls<=100,"unbounded wallet parent traversal")
		return self
	end
	WalletGuiObject.set_wallet(wallet_root)
	component:_create_lobby_chat_gui()
	assert(bottom()==82 and calls<=100);clear()

	-- Some binding wrappers return another object (even a fresh wrapper
	-- every time) for the same root. Bound all traversal independently of
	-- Lua identity or cycle detection.
	local alternate=object()
	function alternate:parent() return wallet_root end
	function wallet_root:parent()
		calls=calls+1;assert(calls<=100,"unbounded wallet parent traversal")
		return alternate
	end
	calls=0
	component:_create_lobby_chat_gui()
	assert(bottom()==82 and calls<=100);clear()
	local depth=0
	local function fresh_root()
		depth=depth+1;assert(depth<=100,"unbounded wallet parent traversal")
		return {visible=function()return true end,parent=fresh_root}
	end
	wallet_root.parent=fresh_root
	component:_create_lobby_chat_gui()
	assert(bottom()==82 and depth<=100);clear()
	wallet_root.parent=native_parent
end)
check("re-requiring hooks does not recurse through the old position wrapper",function()
	local native_set=ChatGui._u2_native_set_leftbottom
	local native_show=ChatGui._u2_native_show
	local move=WalletGuiObject.move_wallet
	local activate=MenuComponentManager.set_active_components
	for _=1,3 do
		dofile("lib/managers/chatmanager.lua")
		dofile("lib/managers/menu/walletguiobject.lua")
		dofile("lib/managers/menu/menucomponentmanager.lua")
	end
	function ChatGui:_create_input_panel()end
	function ChatGui:_layout_input_panel()end
	function ChatGui:_layout_output_panel()end
	assert(ChatGui._u2_native_set_leftbottom==native_set and ChatGui._u2_native_show==native_show)
	assert(WalletGuiObject.move_wallet==move and MenuComponentManager.set_active_components==activate)
	component._game_chat_gui=nil
	component:_create_lobby_chat_gui()
	assert(bottom()==82);clear()
	WalletGuiObject.refresh()
	component:set_active_components({},nil)
	assert(bottom()==82);clear()
end)
print(count.." U2 menu chat/wallet geometry checks passed")
