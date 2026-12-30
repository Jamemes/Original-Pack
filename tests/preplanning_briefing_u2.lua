-- Real classic briefing handlers and planning-tab methods, with engine UI mocked.
ModPath="./"
local function eq(a,b) assert(a==b,tostring(a).." ~= "..tostring(b)) end
local function noop() end
function class(base)
	local c={};c.__index=c;c.super=base
	function c:new(...) local o=setmetatable({}, c);o:init(...);return o end
	return setmetatable(c,{__index=base})
end
function alive(o) return o and not o.dead end
Idstring=function(s) return s end
local function widget(p,parent)
	p=p or {}
	local o={children={},_w=p.w or parent and parent._w or 500,_h=p.h or parent and parent._h or 300,_x=p.x or 0,_y=p.y or 0,_text=p.text or "",_parent=parent,_visible=p.visible~=false}
	function o:panel(a) local v=widget(a,self);self.children[a and a.name or tostring(v)]=v;return v end
	o.text=o.panel;o.bitmap=o.panel
	function o:child(name) return self.children[name] end
	function o:w() return self._w end
	function o:h() return self._h end
	function o:top() return self._y end
	function o:bottom() return self._y+self._h end
	function o:right() return self._x+self._w end
	function o:left() return self._x end
	function o:shape() return self._x,self._y,self._w,self._h end
	function o:set_shape(x,y,w,h) self._x,self._y,self._w,self._h=x,y,w,h end
	function o:set_x(x) self._x=x end
	function o:set_top(y) self._y=y end
	function o:set_h(h) self._h=h end
	function o:set_size(w,h) self._w,self._h=w,h end
	function o:grow(w,h) self._w,self._h=self._w+w,self._h+h end
	function o:set_center(x,y) self._x,self._y=x-self._w/2,y-self._h/2 end
	function o:inside(x,y) return self._x<=x and x<=self:right() and self._y<=y and y<=self:bottom() end
	function o:text_rect() return 0,0,#self._text*6,20 end
	function o:set_text(t) self._text=t end
	function o:set_color(c) self._color=c end
	function o:set_font_size(s) self._font_size=s end
	o.set_font=noop;o.set_blend_mode=noop
	function o:show() self._visible=true end
	function o:hide() self._visible=false end
	function o:parent() return self._parent end
	function o:remove(v) v.dead=true end
	return o
end
MissionBriefingTabItem={}
function MissionBriefingTabItem:show() self._panel:show() end
function MissionBriefingTabItem:deselect() self._selected=false;self._panel:hide() end
local requests,released,opens,unready=0,0,0,0
local pending={}
local planning,skirmish,pc=true,false,true
local immediately=false
managers={
	preplanning={has_current_level_preplanning=function() return planning end,
		current_location_data=function() return {{texture="map1"},{texture="map1"},{texture="map2"}} end},
	skirmish={is_skirmish=function() return skirmish end},
	localization={to_upper_text=function(_,s) return string.upper(s) end,get_default_macro=function() return "[A]" end},
	menu={is_pc_controller=function() return pc end,open_node=function(_,node) eq(node,"preplanning");opens=opens+1 end},
	menu_component={
		request_texture=function(_,texture,cb)
			requests=requests+1;pending[texture]=cb;if immediately then cb() end;return requests
		end,
		unretrieve_texture=function(_,texture,index) assert(index);released=released+1 end,
		post_event=noop
	}
}
tweak_data={menu={pd2_medium_font_size=24,pd2_medium_font="font",pd2_small_font_size=20,pd2_small_font_id="font"},
	screen_colors={button_stage_1=1,button_stage_2=2,button_stage_3=3,text=4},preplanning={gui={type_icons_path="icons",category_icons_path="categories",custom_icons_path="custom"}}}
game_state_machine={current_state=function() return {} end}
dofile("lib/managers/menu/missionbriefinggui.lua")
local briefing=setmetatable({_enabled=true,_ready=true,_panel=widget(),_fullscreen_panel=widget(),
	_node={},on_ready_pressed=function(self,ready) eq(ready,false);self._ready=false;unready=unready+1 end}, {__index=MissionBriefingGui})
local available=U2PreplanningItem:is_available()
eq(available,true)
planning=false;eq(U2PreplanningItem:is_available(),false);planning=true
skirmish=true;eq(U2PreplanningItem:is_available(),false);skirmish=false
local item=U2PreplanningItem:new(briefing._panel,1,briefing)
briefing._u2_preplanning_item=item;briefing._items={item};briefing._selected_item=1
item._selected=true;item._panel:show()
eq(requests,5)
eq(briefing:confirm_pressed(),true);eq(opens,0);eq(unready,0)
local x,y=item._button._x+1,item._button._y+1
eq(briefing:mouse_pressed("0",x,y),1);eq(opens,0);eq(briefing._ready,true)
for _,cb in pairs(pending) do cb() end
assert(item._ready);eq(item._button._text,"MENU_PREPLANNING_ENTER")
eq(briefing:confirm_pressed(),true);eq(opens,1);eq(unready,1)
x,y=item._button._x+1,item._button._y+1
eq(briefing:mouse_pressed("0",x,y),1);eq(opens,2)
eq(briefing:special_btn_pressed("menu_toggle_pp_breakdown"),true);eq(opens,3)
briefing._enabled=false;eq(briefing:confirm_pressed(),false);eq(opens,3)
briefing._enabled=true;planning=false;eq(item:open(),false);planning=true
item:release_textures();eq(released,5);item:release_textures();eq(released,5)
for _,cb in pairs(pending) do cb() end
eq(item:open(),false)
-- Already-cached textures can call back before request_texture returns.
pc=false;immediately=true
local controller=U2PreplanningItem:new(widget(),1,briefing)
assert(controller._ready);assert(controller._button._text:find("[A]",1,true))
controller:release_textures();eq(released,10)
print("PASS: planning availability, texture dedup and synchronous/asynchronous callbacks, real briefing mouse/confirm/controller input, unready and cleanup")
