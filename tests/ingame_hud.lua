-- Run from mod root: lua tests/ingame_hud.lua
local function eq(a,b) assert(a==b,tostring(a).." ~= "..tostring(b)) end
local count=0
local function test(name,f) f();count=count+1;print("PASS "..name) end
local function gui(x,y,w,h)
 local o={_x=x or 0,_y=y or 0,_w=w or 0,_h=h or 0,_visible=true,_children={},_text=" Player",_color={r=1,a=1}}
 function o:child(k)return self._children[k] end
 function o:add(k,v)self._children[k]=v;return v end
 function o:w()return self._w end
 function o:h()return self._h end
 function o:x()return self._x end
 function o:y()return self._y end
 function o:top()return self._y end
 function o:bottom()return self._y+self._h end
 function o:right()return self._x+self._w end
 function o:set_w(v)self._w=v end
 function o:set_h(v)self._h=v end
 function o:set_x(v)self._x=v end
 function o:set_bottom(v)self._y=v-self._h end
 function o:set_right(v)self._x=v-self._w end
 function o:set_center_y(v)self._y=v-self._h/2 end
 function o:set_position(x,y)self._x=x;self._y=y end
 function o:set_size(w,h)self._w=w;self._h=h end
 function o:set_shape(x,y,w,h)self:set_position(x,y);self:set_size(w,h) end
 function o:set_visible(v)self._visible=v end
 function o:visible()return self._visible end
 function o:set_image(...)self._image={...} end
 function o:text()return self._text end
 function o:set_text(v)self._text=v end
 function o:stop()self.stopped=true end
 function o:color()return self._color end
 function o:set_color(v)self._color=v end
 return o
end
alive=function(o)return o~=nil end
local function rgb(a,r,g,b)
 local c={a=a,r=r,g=g,b=b}
 function c:with_alpha(alpha)return rgb(alpha,self.r,self.g,self.b)end
 return c
end
Color=setmetatable({white=rgb(1,1,1,1)},{__call=function(_,a,r,g,b)return rgb(a,r,g,b)end})
tweak_data={chat_colors={rgb(1,1,0,0),rgb(1,0,0,1)}}
utf8={to_upper=string.upper,len=string.len}
math.clamp=function(x,a,b)return math.max(a,math.min(b,x))end
managers={hud={make_fine_text=function(_,o)o:set_w(#o:text()*10)end}}
HUDTeammate={}
function HUDTeammate:init(i)
 self._main_player=i==4
 self._alt_ammo=true
 local panel=gui(0,0,204,self._main_player and 100 or 84);self._panel=panel
 local player=panel:add("player",gui());self._player_panel=player
 panel:add("name",gui(20,10,100,20));panel:add("name_bg",gui(20,9,104,24))
 panel:add("callsign",gui()):set_visible(false);panel:add("callsign_bg",gui()):set_visible(false)
 player:add("revive_panel",gui());self._grenades_panel=player:add("grenades_panel",gui())
 self._wait_panel=gui();self._wait_panel:add("throw",gui());self._wait_panel:add("deploy",gui())
 local health=player:add("radial_health_panel",gui());self._radial_health_panel=health
 health:add("radial_health",gui());health:add("radial_shield",gui())
 self._health_data={current=0,total=0};self._armor_data={current=0,total=0}
 local weapons=player:add("weapons_panel",gui(56,16,80,68))
 for _,name in ipairs({"primary","secondary"})do
  local w=weapons:add(name.."_weapon_panel",gui(0,0,80,32))
  w:add("ammo_clip",gui());w:add("ammo_total",gui())
  w:add("weapon_selection",gui()):add("weapon_selection",gui())
 end
 self:_create_primary_weapon_firemode();self:_create_secondary_weapon_firemode()
 for _,entry in ipairs({{"deployable_equipment_panel","equipment"},{"cable_ties_panel","cable_ties"}})do
  local ep=player:add(entry[1],gui(0,0,48,21))
  ep:add("bg",gui());ep:add(entry[2],gui());ep:add("amount",gui())
 end
end
function HUDTeammate:_create_primary_weapon_firemode()error("modern firemode should not run")end
function HUDTeammate:_create_secondary_weapon_firemode()error("modern firemode should not run")end
function HUDTeammate:set_weapon_firemode()error("modern firemode should not run")end
function HUDTeammate:set_state(state)self.native_state=state;self._player_panel:child("revive_panel"):set_visible(true)end
function HUDTeammate:set_name(name)self._panel:child("name"):set_text(" "..name)end
for _,method in ipairs({"set_grenades","set_grenades_amount","set_grenade_cooldown"}) do
 HUDTeammate[method]=function(self,data) self.native_grenades=data;self._grenades_panel:set_visible(true);return "native" end
end
function HUDTeammate:set_waiting(waiting) self._wait_panel:child("throw"):set_visible(waiting);self._wait_panel:child("deploy"):set_visible(waiting);return "native_waiting" end
function HUDTeammate:_damage_taken()self.flashes=(self.flashes or 0)+1 end
function HUDTeammate:update_delayed_damage()self.delayed=(self.delayed or 0)+1 end
assert(loadfile("hooks/hud_u2/hudteammate.lua"))()
local function make(i)local m=setmetatable({},{__index=HUDTeammate});m:init(i);return m end
test("local panel has old equipment and ammo geometry and no revive/grenade display",function()
 local m=make(4);local p=m._player_panel
 eq(p:child("revive_panel"):visible(),false);eq(p:child("grenades_panel"):visible(),false)
 local w=p:child("weapons_panel");local d=p:child("deployable_equipment_panel");local c=p:child("cable_ties_panel")
 eq(d:h(),32);eq(c:h(),32);eq(d:x(),w:right()+4);eq(c:bottom(),w:bottom())
 local pri=w:child("primary_weapon_panel");eq(pri:child("ammo_clip"):w(),37.5)
 eq(pri:child("weapon_selection"):child("weapon_selection")._image[2],67)
 eq(m._panel:child("name"):bottom(),30);eq(m._panel:child("callsign"):visible(),true)
end)
test("remote equipment is horizontal and names are uppercase",function()
 local m=make(1);local p=m._player_panel;local d=p:child("deployable_equipment_panel");local c=p:child("cable_ties_panel")
 eq(d:h(),24);eq(c:h(),24);eq(c:x(),d:right());eq(c:bottom(),d:bottom())
 m:set_name("teammate");eq(m._panel:child("name"):text()," TEAMMATE")
 eq(m._panel:child("name_bg"):h(),m._panel:child("name"):h())
end)
test("state and firemode updates cannot restore omitted widgets",function()
 local m=make(4);m:set_state("player");eq(m.native_state,"player")
 eq(m._player_panel:child("revive_panel"):visible(),false)
 m:_create_primary_weapon_firemode();m:_create_secondary_weapon_firemode();m:set_weapon_firemode(1,"single")
 m:set_alt_ammo(true);eq(m._alt_ammo,false)
end)
test("health and armor redraw immediately and flash on reductions, zero armor safe",function()
 local m=make(4);m:set_health({current=5,total=10});eq(m._health_data.current,5)
 m:set_armor({current=7,total=10});eq(m._radial_health_panel:child("radial_shield"):color().r,0.7)
 local flashes=m.flashes;m:set_armor({current=1,total=10});eq(m.flashes,flashes+1)
 m:set_health({current=10,total=10});eq(m._radial_health_panel:child("radial_health"):color().r,1)
 m:set_armor({current=0,total=0});eq(m._radial_health_panel:child("radial_shield"):color().r,0)
end)
test("equipment counters hide at zero and display unpadded classic values",function()
 local m=make(4);local c=m._player_panel:child("cable_ties_panel")
 eq(c:child("amount"):visible(),false)
 m:set_cable_ties_amount(3);eq(c:child("amount"):text(),"3");eq(c:child("cable_ties"):visible(),true)
 m:set_cable_ties_amount(0);eq(c:child("cable_ties"):visible(),false)
 local d=m._player_panel:child("deployable_equipment_panel")
 m:set_deployable_equipment_amount(1,{amount=2});eq(d:child("amount"):text(),"2")
 m:set_deployable_equipment_amount(1,{amount=0});eq(d:child("equipment"):visible(),false)
end)
test("callsign preserves assigned peer color and alpha but nickname stays white",function()
 local m=make(1);local name=m._panel:child("name");local dot=m._panel:child("callsign")
 name:set_color(rgb(.65,0,1,0));dot:set_color(rgb(.4,1,1,1))
 m:set_callsign(1);eq(dot:color().r,1);eq(dot:color().g,0);eq(dot:color().a,.4)
 eq(name:color().r,1);eq(name:color().g,1);eq(name:color().b,1);eq(name:color().a,.65)
 m:set_callsign(99);eq(dot:color().b,1);eq(name:color().r,1)
end)
HUDManager={}
function HUDManager:show_player_gear(id)
 local t=self._teammate_panels[id]
 t._player_panel:child("weapons_panel"):set_visible(true)
 t._player_panel:child("deployable_equipment_panel"):set_visible(true)
 t._player_panel:child("cable_ties_panel"):set_visible(true)
 t._grenades_panel:set_visible(true)
 return "native_gear"
end
function HUDManager:_add_name_label(data)
 local panel=gui()
 local text=panel:add("text",gui())
 local peer=data.unit:base().is_husk_player and data.unit:network():peer()
 local level=peer and peer:level()
 text:set_text(data.name..(level and " (I-"..level..")" or ""))
 function text:clear_range_color(a,b)self.cleared={a,b}end
 function panel:remove(obj) for k,v in pairs(self._children)do if obj==v then self._children[k]=nil;return end end end
 panel:add("bag",gui());panel:add("action",gui());panel:add("cheater",gui())
 if peer then panel:add("infamy",gui()) end
 local id=#self._hud.name_labels+1
 self._hud.name_labels[id]={id=id,panel=panel,text=text,interact={}}
 return id
end
function HUDManager:align_teammate_name_label(panel,interact)self.aligned=panel end
ModPath="./"
dofile("hooks/hud_u2/hudmanagerpd2.lua")
test("native gear restoration, grenade updates and drop-in waiting never re-show throwables",function()
 local hud=setmetatable({_teammate_panels={make(1),make(2),make(3),make(4)}},{__index=HUDManager})
 for i,m in ipairs(hud._teammate_panels)do
  eq(hud:show_player_gear(i),"native_gear")
  eq(m._grenades_panel:visible(),false)
  eq(m._player_panel:child("weapons_panel"):visible(),true)
  eq(m._player_panel:child("deployable_equipment_panel"):visible(),true)
  for _,k in ipairs({"set_grenades","set_grenades_amount","set_grenade_cooldown"})do
   local payload={amount=2}
   eq(m[k](m,payload),"native");eq(m.native_grenades,payload);eq(m._grenades_panel:visible(),false)
  end
  eq(m:set_waiting(true),"native_waiting");eq(m._wait_panel:child("throw"):visible(),false);eq(m._wait_panel:child("deploy"):visible(),true)
 end
end)
test("U2 world-space human label uses square brackets, no infamy badge; AI unchanged",function()
 local hud=setmetatable({_hud={name_labels={}}},{__index=HUDManager})
 local peer={level=function()return 42 end}
 local remote={base=function()return {is_husk_player=true}end,network=function()return {peer=function()return peer end}end}
 local data={name="James",unit=remote,name_color_ranges={{start=1,stop=5}}}
 eq(hud:_add_name_label(data),1)
 local l=hud._hud.name_labels[1]
 eq(l.text:text(),"JAMES [42]");eq(data.name,"James [42]")
 eq(l.text.cleared[2],10);eq(l.panel:child("infamy"),nil);eq(hud.aligned,l.panel)
 assert(l.panel:child("bag") and l.panel:child("action") and l.panel:child("cheater"))
 local ai={base=function()return {is_husk_player=false}end}
 eq(hud:_add_name_label({name="Wolf",unit=ai}),2);eq(hud._hud.name_labels[2].text:text(),"Wolf")
end)
print(count.." Update 2 in-game HUD regression checks passed")
