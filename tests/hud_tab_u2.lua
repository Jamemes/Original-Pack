-- Standalone U2 TAB regression through HUDManager's show/hide entrypoint.
-- Run from repository root: lua tests/hud_tab_u2.lua
function alive(x)return type(x)=="table" and not x.deleted end
function callback(obj,cls,name)return function(...)return cls[name](obj,...)end end
utf8={to_upper=string.upper}
math.round=function(x)return math.floor(x+.5)end
math.lerp=function(a,b,t)return a+(b-a)*t end
Color=setmetatable({white={},black={}},{__call=function()return {with_alpha=function(self)return self end}end})
TimerManager={game=function()return{multiplier=function()return 1 end}end}
local Panel={}
Panel.__index=Panel
local function panel(parent,data)
 data=data or{}
 local o=setmetatable({_parent=parent,_name=data.name,_x=data.x or 0,_y=data.y or 0,_w=data.w or parent and parent:w() or 1200,
 _h=data.h or parent and parent:h() or 800,_alpha=data.alpha or 1,_text=data.text or"",_visible=data.visible~=false,_children={},_props=data},Panel)
 if parent then table.insert(parent._children,o)end
 return o
end
function Panel:panel(data)return panel(self,data)end
Panel.bitmap=Panel.panel;Panel.rect=Panel.panel;Panel.text=Panel.panel;Panel.gradient=Panel.panel
function Panel:child(name)for _,c in ipairs(self._children)do if c._name==name then return c end end end
function Panel:children()return self._children end
function Panel:clear()self._children={}end
function Panel:parent()return self._parent end
for _,prop in ipairs({"x","y","w","h","alpha"})do
 Panel[prop]=function(self)return self["_"..prop]end
 Panel["set_"..prop]=function(self,v)self["_"..prop]=v end
end
function Panel:position()return self._x,self._y end
function Panel:set_position(x,y)self._x=x;self._y=y end
function Panel:size()return self._w,self._h end
function Panel:set_size(w,h)self._w=w;self._h=h end
function Panel:left()return self._x end
function Panel:right()return self._x+self._w end
function Panel:bottom()return self._y+self._h end
function Panel:center_y()return self._y+self._h/2 end
function Panel:center()return self._x+self._w/2,self:center_y()end
function Panel:leftbottom()return self:left(),self:bottom()end
function Panel:set_bottom(v)self._y=v-self._h end
function Panel:set_top(v)self._y=v end
function Panel:set_left(v)self._x=v end
function Panel:set_lefttop(x,y)self:set_position(x,y)end
function Panel:set_center(x,y)self._x=x-self._w/2;self._y=y-self._h/2 end
function Panel:set_center_y(y)self._y=y-self._h/2 end
function Panel:set_text(t)self._text=t end
function Panel:set_visible(v)self._visible=v end
function Panel:set_valign()end
function Panel:rotate()end
function Panel:grow(w,h)self._w=self._w+w;self._h=self._h+h end
function Panel:stop()end
function Panel:animate(fn,...)
 -- Only the slide animations are finite. The level-up pulse loops.
 if self._name=="potential_level_up_text" then return end
 local co=coroutine.create(fn)
 local ok,err=coroutine.resume(co,self,...);assert(ok,err)
 for i=1,20 do if coroutine.status(co)=="dead"then break end ok,err=coroutine.resume(co,.05);assert(ok,err)end
 assert(coroutine.status(co)=="dead")
end
local full=panel(nil,{w=1200,h=800})
local safe=panel(nil,{w=1200,h=800})
local player_ui=panel(nil,{w=1200,h=800})
for _,name in ipairs({"teammates_panel","objectives_panel","chat_panel"})do player_ui:panel({name=name})end
PlayerBase={PLAYER_INFO_HUD_PD2="player"}
local hud={STATS_SCREEN_FULLSCREEN="full",STATS_SCREEN_SAFERECT="safe"}
local scripts={full={panel=full},safe={panel=safe},player={panel=player_ui}}
function hud:script(id)return scripts[id]end
function hud:exists(id)return scripts[id]~=nil end
function hud:show(id)self._shown=id end
function hud:hide(id)self._hidden=id end
function hud:make_fine_text(p)p._w=#tostring(p._text)*8;p._h=24 end
function hud:add_updator(id,fn)self.upd=fn end
function hud:remove_updator(id)self.upd=nil end
-- Mirrors native 250.1 TAB-entry manager functions.
function hud:show_stats_screen()
 self._hud_statsscreen:show();self._showing_stats_screen=true
 self:add_updator("_hud_statsscreen",callback(self._hud_statsscreen,self._hud_statsscreen,"update"))
end
function hud:hide_stats_screen()
 self._showing_stats_screen=false
 self._hud_statsscreen:hide()
 self:remove_updator("_hud_statsscreen")
end
local level=42
local secured=2
local bonus=4
local payout=10000
local modern=false
local size={width=1200,height=800,w=1200,h=800}
local job_chain={{},{}}
managers={hud=hud,gui_data={corner_safe_to_full=function(self,x,y)return x+30,y+30 end,
 full_scaled_size=function()return size end,scaled_size=function()return size end,corner_scaled_size=function()return size end},
 localization={text=function(self,id,macros)return id..(macros and (macros.MONEY or tostring(macros.DAY or macros.XP)) or"")end,to_upper_text=function(self,id,macros)return string.upper(id)end},
 experience={cash_string=function(self,v)return tostring(v)end,next_level_data=function()return{points=1000,current_points=500}end,
 get_xp_dissected=function()return 300 end,current_level=function()return level end,level_cap=function()return 100 end},
 job={current_job_data=function()return{}end,current_job_stars=function()return 3 end,current_job_and_difficulty_stars=function()return 5 end,
 current_job_chain_data=function()return job_chain end,current_stage=function()return 2 end,current_stage_data=function()return{briefing_id="brief"}end,
 current_level_data=function()return{name_id="bank"}end,current_job_id=function()return"wrapped_job"end},
 loot={get_mandatory_bags_data=function()return{amount=3}end,get_secured_mandatory_bags_amount=function()return secured end,
 get_secured_bonus_bags_amount=function()return bonus end,get_real_total_small_loot_value=function()return 300 end},
 money={get_secured_bonus_bags_money=function()return 2000 end,get_potential_payout_from_current_stage=function()return payout end},
 objectives={get_active_objectives=function()return{{text="objective",description="description"}}end},
 skirmish={is_skirmish=function()return modern end},crime_spree={is_active=function()return false end}}
tweak_data={hud_stats={objectives_title_size=28,objectives_font="font",loot_title_size=28,loot_size=24,objective_desc_font="font",day_description_size=22,potential_xp_color={}},
 menu={pd2_medium_font="font",pd2_small_font="font",pd2_small_font_size=20},hud={medium_font="font",active_objective_title_font_size=24},
 hud_icons={get_icon_data=function()return"bag",{0,0,20,17}end},screen_colors={text={},risk={}}}
Global={mission_manager={}}
HUDStatsScreen={init=function(self)self.native=true end,show=function(self)self.native_show=true end}
function HUDStatsScreen:new()local o=setmetatable({},{__index=self});o:init();return o end
dofile("hooks/hud_u2/hudstatsscreen.lua")
hud._hud_statsscreen=HUDStatsScreen:new()
local left,right=full:child("left_panel"),full:child("right_panel")
assert(left:w()==400 and right:w()==400 and not full:child("bottom_panel"))
assert(left:child("rect_bg") and right:child("rect_bg") and not right:child("ext_inventory_panel"))
local profile=right:child("profile_wrapper_panel")
assert(profile and not full:child("bottom_panel"))
hud:show_stats_screen()
assert(hud._showing_stats_screen and left:x()==0 and right:x()==800)
assert(player_ui:child("objectives_panel"):alpha()==0 and player_ui:child("teammates_panel"):alpha()==.5)
assert(profile:child("level_text")._text=="42" and profile:child("gain_xp_text"))
assert(right:child("day_wrapper_panel"):child("day_title")._text=="BANK")
assert(right:child("day_wrapper_panel"):child("day_payout")._text:find("10000",1,true))
local loot=left:child("loot_wrapper_panel")
assert(not loot:child("mission_bags_payout") and #loot:child("mission_bags_panel"):children()==3)
assert(#loot:child("bonus_bags_panel"):children()==4)
bonus=10;hud._hud_statsscreen:loot_value_updated()
assert(loot:child("bonus_bags_panel"):child("bag_amount")._text==" x10")
managers.loot.get_mandatory_bags_data=function()return {amount=30} end
hud._hud_statsscreen:loot_value_updated()
assert(#loot:child("mission_bags_panel"):children()==4)
hud.upd()
hud._hud_statsscreen:on_ext_inventory_changed()
hud:hide_stats_screen()
assert(not hud._showing_stats_screen and not hud.upd)
assert(left:x()==-400 and right:x()==1200 and player_ui:child("objectives_panel"):alpha()==1)
level=100;managers.experience.next_level_data=function()return nil end
hud:show_stats_screen()
assert(profile:child("at_max_level_text"))
hud:hide_stats_screen()
modern=true;local special=HUDStatsScreen:new();special:show();assert(special.native and special.native_show)
print("PASS: U2 TAB actual init/show/hide, panels, loot/XP/day, wrapped job, callbacks and special mode fallback")
