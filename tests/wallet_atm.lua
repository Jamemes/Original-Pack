-- Mock actual legacy wallet and modern interaction entry points.
local count=0
local function test(name,fn) fn();count=count+1;print("PASS "..name) end
math.round=function(v) return math.floor(v+0.5) end
alive=function(o) return o~=nil and not o.destroyed end
local function object(params,parent)
	params=params or {}
	local o={name=params.name,children={},_x=0,_y=0,_w=params.w or 16,_h=params.h or 16,_visible=true,_parent=parent}
	function o:panel(p) local x=object(p,self);x._h=self._h;x._w=self._w;self.children[x.name]=x;return x end
	function o:bitmap(p) local x=object(p,self);self.children[x.name]=x;return x end
	function o:text(p) local x=object(p,self);x._text=p.text;self.children[x.name]=x;return x end
	function o:child(n) return self.children[n] end
	function o:h() return self._h end
	function o:w() return self._w end
	function o:y() return self._y end
	function o:top() return self._y end
	function o:right() return self._x+self._w end
	function o:center_y() return self._y+self._h/2 end
	function o:leftbottom() return self._x,self._y+self._h end
	function o:set_leftbottom(x,y) self._x=x;self._y=y-self._h end
	function o:set_left(x) self._x=x end
	function o:set_center_y(y) self._y=y-self._h/2 end
	function o:set_y(y) self._y=y end
	function o:set_h(h) self._h=h end
	function o:set_w(w) self._w=w end
	function o:set_text(t) self._text=t end
	function o:set_visible(v) self._visible=v end
	function o:visible() return self._visible end
	function o:parent() return self._parent end
	function o:remove(x) self.children[x.name]=nil;x.destroyed=true end
	return o
end
Global={}
local cash, level, points="250",10,2
managers={money={total_string_no_currency=function() return cash end},experience={current_level=function() return level end},skilltree={points=function() return points end}}
tweak_data={menu={pd2_small_font_size=20,pd2_small_font="font"},screen_colors={text="white"}}
WalletGuiObject={
	remove_wallet=function() if alive(Global.wallet_panel) then Global.wallet_panel:parent():remove(Global.wallet_panel) end;Global.wallet_panel=nil end,
	make_fine_text=function(o) o:set_w(#tostring(o._text)*8);return o:w(),o:h() end
}
assert(loadfile("lib/managers/menu/walletguiobject.lua"))()
local p=object({h=100,w=500})
test("actual old wallet creates only money, level, skillpoint rows",function()
	WalletGuiObject.set_wallet(p)
	local w=Global.wallet_panel
	assert(w and w:child("wallet_money_text") and w:child("wallet_level_icon") and w:child("wallet_skillpoint_text"))
	assert(not w:child("wallet_coins_icon") and not w:child("wallet_coins_text"))
end)
test("modern HUDStageEndScreen immediate hide_wallet no longer indexes missing coins",function()
	WalletGuiObject.hide_wallet()
	local w=Global.wallet_panel
	for _,n in ipairs({"wallet_money_icon","wallet_money_text","wallet_level_icon","wallet_level_text","wallet_skillpoint_icon","wallet_skillpoint_text"}) do assert(not w:child(n):visible()) end
	assert(w:child("bg_blur"):h()==0 and w:child("bg_blur"):w()==0)
end)
test("endscreen coin-specific visibility and blur ignore missing children",function()
	WalletGuiObject.set_objects_visible({"wallet_coins_icon","wallet_coins_text"},true)
	WalletGuiObject.set_object_visible("wallet_coins_text",true)
	WalletGuiObject.refresh_blur()
	assert(Global.wallet_panel:child("bg_blur"):w()==0)
	WalletGuiObject.set_objects_visible({"wallet_money_text","wallet_money_icon"},true)
	assert(Global.wallet_panel:child("wallet_money_text"):visible())
	assert(Global.wallet_panel:child("bg_blur"):w()>0)
end)
test("refresh updates amounts without reopening hidden rows",function()
	local w=Global.wallet_panel;cash="12345678";points=4;level=42
	WalletGuiObject.refresh()
	assert(w:child("wallet_money_text")._text==cash)
	assert(w:child("wallet_level_text")._text=="42" and not w:child("wallet_level_text"):visible())
	assert(w:child("wallet_skillpoint_text")._text=="4" and not w:child("wallet_skillpoint_text"):visible())
end)
test("already removed wallet and missing optional objects are safe",function()
	WalletGuiObject.remove_wallet()
	WalletGuiObject.hide_wallet();WalletGuiObject.refresh();WalletGuiObject.refresh_blur();WalletGuiObject.set_objects_visible({"wallet_money_icon"},true)
	assert(not Global.wallet_panel)
end)
local selected,used,synced,consumed=0,0,0,0
-- Model the actual 250.1 BaseInteractionExt material/activation contract:
-- native can_select is independent of active state; set_active writes
-- contour_opacity from the current active state and handles registration.
Idstring=function(value) return value end
BaseInteractionExt={
	init=function(self,unit)
		self._unit=unit
		self:set_tweak_data(self.tweak_data)
		self:set_active(true)
	end,
	can_select=function(self) selected=selected+1;return "native select" end,
	can_interact=function(self) used=used+1;return true end,
	set_active=function(self,active,sync)
		self.registered = active
		self._active = active
		self.last_synced = sync and active
		self:set_contour("standard_color")
	end,
	set_tweak_data=function(self,id)
		self.tweak_data = id
		self._tweak_data = {id=id}
	end,
	set_contour=function(self,color,opacity)
		self.color=color
		self.opacity=opacity or self._active and 1 or 0
	end,
	remove_interact=function(self) self.prompt_removed=true end,
	update_show_interact=function(self) self.prompt_shown=true end
}
UseInteractionExt=setmetatable({sync_interacted=function(self) synced=synced+1;return "native sync" end,interact=function(self) if self:can_interact() then consumed=consumed+1;return true end end},{__index=BaseInteractionExt})
assert(loadfile("hooks/interactions/disable_atm_ecm.lua"))()
test("ECM ATM path blocked in selection, activation and synchronization before consumption",function()
	local atm=setmetatable({tweak_data="requires_ecm_jammer_atm"},{__index=UseInteractionExt})
	assert(atm:can_select()==false and atm:can_interact()==false)
	assert(atm:interact()==nil and atm:sync_interacted()==nil)
	assert(selected==0 and used==0 and synced==0 and consumed==0)
end)
test("ECM security doors, saw and normal ATM interactions remain native",function()
	for _,id in ipairs({"requires_ecm_jammer","requires_ecm_jammer_double","atm_interaction","saw","bank_open_interaction"}) do
		local item=setmetatable({tweak_data=id},{__index=UseInteractionExt})
		assert(item:can_select()=="native select" and item:can_interact()==true and item:interact()==true and item:sync_interacted()=="native sync")
	end
	assert(consumed==5 and synced==5)
end)
test("ATM ECM interaction cannot register or illuminate its world icon at mission activation",function()
	local atm=setmetatable({tweak_data="requires_ecm_jammer_atm"},{__index=UseInteractionExt})
	atm:set_active(true,true)
	assert(atm._active==false and atm.registered==false and atm.last_synced==false and atm.opacity==0)
	atm:set_contour("selected_color",1)
	assert(atm.color=="standard_color" and atm.opacity==0)
	atm:update_show_interact()
	assert(not atm.prompt_shown)
end)
test("active interaction changed to ECM is removed and hidden, then normal ATM can reactivate",function()
	local atm=setmetatable({tweak_data="atm_interaction"},{__index=UseInteractionExt})
	atm:set_active(true,true)
	assert(atm.registered and atm.opacity==1)
	atm:set_tweak_data("requires_ecm_jammer_atm")
	assert(not atm.registered and not atm._active and atm.opacity==0 and atm.prompt_removed)
	atm:set_active(true) -- drop-in/network or mission reactivation
	assert(not atm._active and atm.opacity==0)
	atm:set_tweak_data("atm_interaction")
	atm:set_active(true)
	atm:set_contour("selected_color",0.5)
	atm:update_show_interact()
	assert(atm._active and atm.registered and atm.opacity==0.5 and atm.color=="selected_color" and atm.prompt_shown)
end)
test("ECM security doors and saw retain native contours and HUD",function()
	for _,id in ipairs({"requires_ecm_jammer", "requires_ecm_jammer_double", "saw", "bank_open_interaction"}) do
		local item=setmetatable({tweak_data=id},{__index=UseInteractionExt})
		item:set_active(true,true)
		item:set_contour("selected_color",0.75)
		item:update_show_interact()
		assert(item._active and item.last_synced and item.opacity==0.75 and item.color=="selected_color" and item.prompt_shown)
	end
end)
-- In the Diesel asset name list the central ECM icon lives in a separate
-- gen_prop_bank_atm_jammer unit. Its g_icon and g_icon_lod1 are independent
-- geometry, while the parent's g_icon_saw meshes remain visible.
local ATM_PATH="units/payday2/props/gen_prop_bank_atm_standing/"
local function model(path, names)
	local unit={objects={}}
	for _,name in ipairs(names) do
		unit.objects[name]={visible=true,set_visibility=function(self,visible) self.visible=visible end}
	end
	function unit:name() return path end
	function unit:get_object(name) return self.objects[name] end
	return unit
end
test("actual ECM child model icon and low LOD hidden, saw and device geometry retained",function()
	local atm=model(ATM_PATH.."gen_prop_bank_atm_standing", {"g_icon_saw","g_icon_saw_lod1","g_body"})
	local jammer=model(ATM_PATH.."gen_prop_bank_atm_jammer", {"g_icon","g_icon_lod1","g_ecm"})
	local normal=setmetatable({tweak_data="atm_interaction"},{__index=UseInteractionExt})
	normal:init(atm)
	local child=setmetatable({tweak_data="requires_ecm_jammer_atm"},{__index=UseInteractionExt})
	child:init(jammer)
	assert(not child._active and not jammer.objects.g_icon.visible and not jammer.objects.g_icon_lod1.visible)
	assert(jammer.objects.g_ecm.visible and normal._active)
	for _,o in pairs(atm.objects) do assert(o.visible) end
	-- An animation or game sequence can reset visibility before updating the
	-- corresponding interaction; all subsequent interaction paths re-hide it.
	jammer.objects.g_icon.visible=true
	child:set_active(true)
	assert(not jammer.objects.g_icon.visible)
	jammer.objects.g_icon_lod1.visible=true
	child:set_tweak_data("requires_ecm_jammer_atm")
	assert(not jammer.objects.g_icon_lod1.visible)
	jammer.objects.g_icon.visible=true
	child:set_contour("selected_color",1)
	assert(not jammer.objects.g_icon.visible)
end)
test("mesh hide is restricted to exact asset name; foreign g_icon objects untouched",function()
	local foreign=model("units/test/mock_door", {"g_icon","g_icon_lod1"})
	local item=setmetatable({tweak_data="requires_ecm_jammer"},{__index=UseInteractionExt})
	item:init(foreign)
	assert(foreign.objects.g_icon.visible and foreign.objects.g_icon_lod1.visible)
	local missing_lod=model(ATM_PATH.."gen_prop_bank_atm_jammer", {"g_icon"})
	local child=setmetatable({tweak_data="requires_ecm_jammer_atm"},{__index=UseInteractionExt})
	child:init(missing_lod)
	assert(not missing_lod.objects.g_icon.visible)
end)
print(count.." wallet/ATM regressions passed")
