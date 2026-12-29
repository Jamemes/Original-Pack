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
 local args={...}
 -- Level-up text callback updates its label and visual skill count.
 if self._name=="level_text" and args[1]==1 and type(args[2])=="string" then fn(self,...) end
end
-- Stage-end mock panel extensions.
function Panel:top()return self:y()end
function Panel:set_right(v)self._x=v-self._w end
function Panel:set_leftbottom(x,y)self._x=x;self:set_bottom(y)end
function Panel:set_center_x(x)self._x=x-self._w/2 end
function Panel:world_x()return self:x()+(self._parent and self._parent:world_x() or 0)end
function Panel:world_left()return self:world_x()end
function Panel:world_y()return self:y()+(self._parent and self._parent:world_y() or 0)end
function Panel:world_top()return self:world_y()end
function Panel:world_right()return self:world_x()+self:w()end
function Panel:world_center_y()return self:world_y()+self:h()/2 end
function Panel:set_world_x(x)self._x=x-(self._parent and self._parent:world_x() or 0)end
Panel.set_world_left=Panel.set_world_x
function Panel:set_world_top(y)self._y=y-(self._parent and self._parent:world_y() or 0)end
function Panel:set_world_right(x)self:set_world_x(x-self:w())end
function Panel:set_world_center_y(y)self:set_world_top(y-self:h()/2)end
function Panel:set_world_righttop(x,y)self:set_world_right(x);self:set_world_top(y)end
function Panel:move(x,y)self._x=self._x+x;self._y=self._y+y end
function Panel:text_rect()return self:x(),self:y(),math.max(1,#tostring(self._text)*7),math.max(1,self._props.font_size or 20)end
function Panel:shape()return self:x(),self:y(),self:w(),self:h()end
function Panel:set_shape(x,y,w,h)self:set_position(x,y);self:set_size(w,h)end
function Panel:layer()return self._props.layer or 0 end
function Panel:set_layer()end
function Panel:set_color(c)self._color=c end
function Panel:color()return self._color end
function Panel:set_font_size(s)self._props.font_size=s end
function Panel:font_size()return self._props.font_size or 20 end
function Panel:show()self._visible=true end
function Panel:hide()self._visible=false end
function Panel:remove(o)for i,c in ipairs(self._children)do if c==o then table.remove(self._children,i);break end end o.deleted=true end
function Panel:video(d)return self:panel(d)end
function Panel:gui(d)return self:panel({})end
function Panel:has_script()return false end
function Panel:texture_width()return 64 end
function Panel:texture_height()return 64 end
function Panel:animate(fn,...)local args={...};if self._name=="level_text" and args[1]==1 and type(args[2])=="string" then fn(self,...) end end
function wait()end
function over(t,fn)fn(1)end
function Idstring(x)return x end
math.step=function(a,b,d)if a<b then return math.min(a+d,b)else return math.max(a-d,b)end end
math.clamp=function(x,a,b)return math.max(a,math.min(b,x))end
Application={debug=function()end,error=function()end}
SystemInfo={platform=function()return"WIN32"end}
Global={game_settings={single_player=true}}
MenuBackdropGUI={animate_bg_text=function()end}
function MenuBackdropGUI:new(workspace)
 local root=workspace:panel()
 return {create_black_borders=function()end,get_new_background_layer=function()return root:panel({})end,
 get_new_foreground_layer=function()return root:panel({})end,set_panel_to_saferect=function()end,
 animate_bg_text=function()end,set_pattern=function()end,_set_black_borders=function()end,
 hide=function()end,show=function()end,close=function()end}
end
BoxGuiObject={new=function()return{}end}
local wallet={}
WalletGuiObject={set_wallet=function()end,refresh=function()end,set_object_visible=function(name,v)wallet[name]=v end}
HUDPackageUnlockedItem={new=function(self,o,i,item,screen)assert(item.unlocks);return{close=function()end}end}
local modern=false
local special=false
local events={}
local summary=0
local function noop()end
managers={
 job={has_active_job=function()return false end,current_level_id=function()return"bank"end,current_job_stars=function()return 3 end,
 current_job_and_difficulty_stars=function()return 4 end,stage_success=function()return true end},
 localization={to_upper_text=function(self,id) return id end,text=function(self,id,macros)return id..(macros and (macros.bag_cash or macros.cash or macros.crew_cash or macros.loose_cash or "") or "") end,btn_macro=function()return"ENTER"end,get_default_macro=function()return""end},
 money={get_payouts=function()return{stage_payout=100,job_payout=200,bag_payout=300,vehicle_payout=40,small_loot_payout=50,crew_payout=60}end,
 heist_spending=function()return 150 end,heist_offshore=function()return 600 end,add_decimal_marks_to_string=function(self,v)return tostring(v)end},
 hud={make_fine_text=function(self,o)local _,_,w,h=o:text_rect();o:set_size(w,h)end},
 experience={cash_string=function(self,v)return tostring(v)end,level_cap=function()return 100 end},
 loot={get_secured_bonus_bags_amount=function(self,vehicle)return vehicle and 1 or 4 end,get_secured_mandatory_bags_amount=function(self,vehicle)return vehicle and 0 or 2 end},
 skilltree={points=function()return 4 end},menu_component={post_event=function(self,e)events[#events+1]=e end,show_endscreen_cash_summary=function()summary=summary+1 end},
 gui_data={get_base_res=function()return 1280,720 end,safe_to_full_16_9=function(self,x,y)return x,y end},
 skirmish={is_skirmish=function()return special end},crime_spree={is_active=function()return false end},menu={is_pc_controller=function()return true end}}
game_state_machine={current_state=function()return{_criminals_completed=2,is_success=function()return true end}end}
TimerManager={game=function()return{time=function()return 0 end}end}
tweak_data={menu={pd2_massive_font="massive",pd2_large_font="large",pd2_medium_font="medium",pd2_small_font="small",
 pd2_massive_font_size=72,pd2_large_font_size=32,pd2_medium_font_size=24,pd2_small_font_size=16},
 screen_colors={text={},button_stage_3={},button_stage_2={},resource={},friend_color={},pro_color={},risk={},important_1={},item_stage_1={}},
 levels={bank={name_id="bank"}},upgrades={level_tree={}}}
local root=panel(nil,{w=1280,h=720})
local ws={panel=function()return root end}
HUDStageEndScreen={init=function(self)self.native=true end,show=function(self)self.native_show=true end}
function HUDStageEndScreen:new(...)local o=setmetatable({},{__index=self});o:init(...);return o end
StageEndScreenGui={init=function(self)self.native=true end,select_tab=function(self,i)self._selected_item=i end,chk_reduce_to_small_font=noop,
 feed_statistics=function(self,data)self._data=data end}
StatsTabItem={}
function StatsTabItem:new(parent,tab,label,index)
 local o={_panel=parent:panel({name=label}),_tab_text=tab:text({text=label,w=100,h=24,x=(index-1)*100}),_label=label}
 function o:set_stats(stats)self.stats=stats end
 function o:select()self.selected=true end
 function o:tab_text_shape()return self._tab_text:shape()end
 return o
end
dofile("hooks/hud_u2/hudstageendscreen.lua")
dofile("hooks/hud_u2/stageendscreengui.lua")
local screen=HUDStageEndScreen:new({},ws)
assert(screen._u2_classic_stageend and not screen._coins_forepanel and not screen._prestige_lp_circle)
assert(#screen.stages==10 and screen.stages[1]=="create_money_counter")
local completed=0
local data={gained=200,start_t={level=10,current=100,total=500,xp=1000},end_t={level=10,current=300,total=500,xp=1200},
 bonuses={stage_xp=100,job_xp=0,bonus_risk=200,bonus_low_level=-100,rounding_error=0,last_stage=false}}
screen:send_xp_data(data,function(v)assert(v);completed=completed+1 end)
local clock=0
screen:update(clock,.1)
assert(screen._money.income[3][2]==340 and screen._money.balance[1][2]==600 and screen._money.balance[2][2]==150)
for i=1,1000 do clock=clock+.25;screen:update(clock,.25);if completed>0 then break end end
assert(completed==1 and summary==1)
assert(screen._lp_xp_curr._text=="1200" and screen._lp_xp_gain._text=="200" and screen._lp_xp_nl._text=="200")
assert(wallet.wallet_money_icon and wallet.wallet_level_icon and wallet.wallet_skillpoint_icon)
for i=1,4 do clock=clock+.25;screen:update(clock,.25)end
assert(completed==1)
-- Native data must remain untouched; only display state is animated.
assert(data.gained==200 and data.bonuses.bonus_low_level==-100)
-- A crossing level animates its ring/skill display, but never grants XP.
local up=HUDStageEndScreen:new({},ws)
local crossed=0
local crossing={gained=200,start_t={level=10,current=450,total=500,xp=1000},end_t={level=11,current=150,total=600,xp=1200},
 [1]={level=11,current=450,total=500},bonuses={stage_xp=200,rounding_error=0,last_stage=false}}
up:send_xp_data(crossing,function()crossed=crossed+1 end)
for i=1,1000 do clock=clock+.25;up:update(clock,.25);if crossed>0 then break end end
assert(crossed==1 and up._lp_text._text=="11" and up._lp_xp_gain._text=="200" and up._num_skill_points_gained==1)
-- A level-cap/zero award still reaches the continue callback.
local zero=HUDStageEndScreen:new({},ws)
local zero_done=0
zero:send_xp_data({gained=0,start_t={level=100,current=0,total=1,xp=1000},end_t={level=100,current=0,total=1,xp=1000},bonuses={}},function()zero_done=zero_done+1 end)
for i=1,1000 do clock=clock+.25;zero:update(clock,.25);if zero_done>0 then break end end
assert(zero_done==1)
local gui=setmetatable({},{__index=StageEndScreenGui})
gui:init(ws,ws,nil)
assert(#gui._items==3 and gui._items[1].stats[1]=="stage_cash_summary" and gui._selected_item==1)
local stats={stage_cash_summary="modern vehicles",total_kills=12}
gui:feed_statistics(stats)
assert(stats.stage_cash_summary=="modern vehicles")
assert(gui._data.stage_cash_summary:find("victory_stage_cash_summary_name_bags340",1,true))
assert(gui._data.stage_cash_summary:find("##150##",1,true) and gui._data.total_kills==12)
special=true
local fallback=HUDStageEndScreen:new({},ws)
assert(fallback.native and not fallback._u2_classic_stageend)
local fallback_gui=setmetatable({},{__index=StageEndScreenGui});fallback_gui:init(ws,ws,nil);assert(fallback_gui.native)
print("PASS: U2 stage-end init, payout sequence, awarded XP display, one continue callback, wallet and classic three tabs")
