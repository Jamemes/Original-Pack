-- Run from mod root: lua tests/lobby_settings.lua
local function eq(a,b) assert(a==b,tostring(a).." ~= "..tostring(b)) end
local n=0
local function test(name,f) f();n=n+1;print("PASS "..name) end
Hooks={events={}}
function Hooks:Add(k,id,f) self.events[k]=self.events[k] or {};self.events[k][id]=f end
class=function()return {} end
MenuCrimeNetContractInitiator={}
LobbyOptionInitiator={}
ModPath=""
local native_dofile=dofile
dofile=function(path)
 if path:match("^hooks/narrative/") or path:match("^hooks/difficulties/") then return end
 return native_dofile(path)
end
-- Native modern callback contracts, as implemented in MenuCallbackHandler;
-- test invokes these via the raw menu's actual callback names, never from
-- the legacy option's old string "on"/"off".
Global={game_settings={permission="friends_only",reputation_permission=20,drop_in_allowed=false,drop_in_option=0,team_ai=true,team_ai_option=2}}
Network={is_server=function()return true end}
local updates,joinable,refreshed=0,0,0
MenuManager={refresh_level_select=function()refreshed=refreshed+1 end}
managers={network={session=function()return {chk_server_joinable_state=function()joinable=joinable+1 end}end}}
MenuCallbackHandler={
 choice_drop_in=function(_,item)
  local v=item:value();Global.game_settings.drop_in_allowed=v~=0;Global.game_settings.drop_in_option=v;updates=updates+1;managers.network:session():chk_server_joinable_state()
 end,
 choice_crimenet_team_ai=function(_,item)local v=item:value();Global.game_settings.team_ai=v~=0;Global.game_settings.team_ai_option=v;updates=updates+1 end,
 choice_lobby_permission=function(_,item)Global.game_settings.permission=item:value();updates=updates+1 end,
 choice_lobby_reputation_permission=function(_,item)Global.game_settings.reputation_permission=item:value();updates=updates+1 end
}
local color={}
function color:with_alpha(a)return {a=a}end
tweak_data={screen_color_blue=color}
Color={white={white=true}}
local function widget()
 local w={_w=200,_h=30,_x=30}
 function w:w()return self._w end;function w:h()return self._h end
 function w:set_w(v)self._w=v end;function w:set_h(v)self._h=v end
 function w:set_left(v)self._x=v end;function w:set_align(v)self.align=v end
 function w:set_color(v)self.color=v end;function w:set_alpha(v)self.alpha=v end
 function w:stop()self.stopped=true end;function w:remove()self.removed=true end
 function w:center_y()return 100 end;function w:set_center_y(v)self.y=v end
 return w
end
MenuItemMultiChoice={}
for _,method in ipairs({"setup_gui","reload","highlight_row_item","fade_row_item"})do
 MenuItemMultiChoice[method]=function(self,a,b)
  local row=method=="reload" and a or b;row.called=method
  if method=="reload" then row.choice_text_clone={} end
  return true
 end
end
-- The live modern renderer tints a white tickbox with the row color.
-- Test through reload, highlight and fade rather than invoking only the patch.
CoreMenuItemToggle={ItemToggle={}}
local toggle_class=CoreMenuItemToggle.ItemToggle
function toggle_class:_set_toggle_item_image(row)
 row.gui_icon:set_color(self:enabled() and (row.color or Color.white) or row.disabled_color)
 row.gui_icon:set_alpha(self:enabled() and 1 or .75)
end
function toggle_class:reload(row,node)self:_set_toggle_item_image(row)end
function toggle_class:highlight_row_item(node,row)row.highlighted=true;self:_set_toggle_item_image(row)end
function toggle_class:fade_row_item(node,row)row.highlighted=nil;self:_set_toggle_item_image(row)end
MenuNodeGui={_align_marker=function(self,row)self._marker_data.marker:set_center_y(row.gui_panel:center_y())end}
dofile("menu.lua")
local raw_hook=assert(Hooks.events["CoreMenuData.LoadDataMenu"]["Update_2.CoreMenuData.LoadDataMenu"])
local function make_node()
 return {_meta="node",name="edit_game_settings",modifier="LobbyOptionInitiator",align_line_proportions=0.4,
  menu_components="ingame_contract",{_meta="item",name="lobby_drop_in_option"},{_meta="item",name="toggle_auto_kick"}}
end
local function rows(node)
 local r={}
 for _,row in ipairs(node)do if row._meta=="item" then r[#r+1]=row.name end end
 return table.concat(r,",")
end
local function find(node,name)for _,row in ipairs(node)do if row.name==name and row._meta=="item" then return row end end end
local pause={make_node()};local lobby={make_node()}
test("actual pause hook restores legacy three options and tickbox, no modern OFF selector",function()
 raw_hook("pause_menu",pause)
 eq(rows(pause[1]),"lobby_permission,lobby_reputation_permission,toggle_drop_in,back")
 eq(pause[1].align_line_proportions,0.65);eq(pause[1].menu_components,"ingame_contract")
 local drop=find(pause[1],"toggle_drop_in")
 eq(drop.type,"CoreMenuItemToggle.ItemToggle");eq(drop[1].value,1);eq(drop[2].value,0)
 eq(drop[1].icon,"guis/textures/menu_tickbox");eq(drop[1].x,24);eq(drop[2].x,0)
 eq(find(pause[1],"lobby_drop_in_option"),nil)
 local rep=find(pause[1],"lobby_reputation_permission");eq(#rep,11);eq(rep[11].value,100)
end)
test("lobby retains original four-row settings and same permissions",function()
 raw_hook("start_menu",lobby)
 eq(rows(lobby[1]),"lobby_permission,lobby_reputation_permission,toggle_drop_in,toggle_ai,back")
 eq(find(lobby[1],"lobby_permission")[2].value,"friends_only")
 eq(find(lobby[1],"toggle_ai")[1].value,1);eq(lobby[1].modifier,"LobbyOptionInitiator GlobalSuccessRateInitiator")
end)
local function parsed(raw)
 local items={}
 for _,r in ipairs(raw)do if r._meta=="item" then
  items[r.name]={set_value=function(self,v)self.v=v end,value=function(self)return self.v end,raw=r}
 end end
 return {item=function(_,name)return items[name]end}
end
test("initializer binds numeric tickbox values without changing current game settings",function()
 local node=parsed(pause[1]);LobbyOptionInitiator:modify_node(node)
 eq(node:item("toggle_drop_in"):value(),0)
 eq(node:item("lobby_permission"):value(),"friends_only");eq(node:item("lobby_reputation_permission"):value(),20)
 local lobby_node=parsed(lobby[1]);LobbyOptionInitiator:modify_node(lobby_node)
 eq(lobby_node:item("toggle_ai"):value(),1);eq(Global.game_settings.team_ai_option,2)
 eq(Global.game_settings.drop_in_allowed,false)
 local drop=node:item("toggle_drop_in")
 for _,v in ipairs({1,0})do
  drop:set_value(v);MenuCallbackHandler[drop.raw.callback](MenuCallbackHandler,drop)
  eq(Global.game_settings.drop_in_option,v);eq(Global.game_settings.drop_in_allowed,v==1)
 end
 eq(updates,2);eq(joinable,2)
 local ai=lobby_node:item("toggle_ai");ai:set_value(0);MenuCallbackHandler[ai.raw.callback](MenuCallbackHandler,ai)
 eq(Global.game_settings.team_ai,false);eq(Global.game_settings.team_ai_option,0)
 local perm=node:item("lobby_permission");perm:set_value("private");MenuCallbackHandler[perm.raw.callback](MenuCallbackHandler,perm)
 local rep=node:item("lobby_reputation_permission");rep:set_value(30);MenuCallbackHandler[rep.raw.callback](MenuCallbackHandler,rep)
 eq(Global.game_settings.permission,"private");eq(Global.game_settings.reputation_permission,30)
end)
test("historical selected-value centering/blue arrow opacity only changes tagged rows",function()
 local function make_item(tag)
  return setmetatable({parameters=function()return {u2_lobby_option=tag}end,enabled=function()return true end,
   left_arrow_visible=function()return false end,right_arrow_visible=function()return true end},{__index=MenuItemMultiChoice})
 end
 local function row()
  return {choice_text=widget(),choice_panel=widget(),arrow_left=widget(),arrow_right=widget(),gui_panel=widget()}
 end
 local node={row_item_hightlight_color=color}
 local tagged=make_item(true);local r=row()
 tagged:reload(r,node)
 eq(r.choice_text.align,"center");eq(r.choice_text:w(),r.choice_panel:w());eq(r.choice_text_clone,nil)
 eq(r.arrow_left.color.a,0.5);eq(r.arrow_right.color,color);eq(r.arrow_left.alpha,1)
 local plain=make_item(false);local p=row();plain:reload(p,node);eq(p.choice_text.align,nil);assert(p.choice_text_clone)
 r.item=tagged
 local gui={_marker_data={marker=widget()}};MenuNodeGui._align_marker(gui,r);eq(gui._marker_data.marker.y,98)
end)
test("both lobby tickboxes follow blue normal/highlight states; disabled and other toggles remain native",function()
 local function make_toggle(raw,enabled)
  return setmetatable({parameters=function()return raw end,enabled=function()return enabled end},{__index=toggle_class})
 end
 for _,name in ipairs({"toggle_drop_in","toggle_ai"})do
  local tr={gui_icon=widget(),color=Color.white,disabled_color="disabled"}
  local raw=find(lobby[1],name)
  local toggle=make_toggle(raw,true)
  toggle:reload(tr,{})
  eq(tr.gui_icon.color,color);eq(tr.gui_icon.alpha,.5)
  toggle:highlight_row_item({},tr)
  eq(tr.gui_icon.color,color);eq(tr.gui_icon.alpha,1)
  toggle:reload(tr,{})
  eq(tr.gui_icon.color,color);eq(tr.gui_icon.alpha,1)
  toggle:fade_row_item({},tr)
  eq(tr.gui_icon.color,color);eq(tr.gui_icon.alpha,.5)
  make_toggle(raw,false):reload(tr,{})
  eq(tr.gui_icon.color,"disabled");eq(tr.gui_icon.alpha,.75)
  make_toggle({},true):reload(tr,{})
  eq(tr.gui_icon.color,Color.white);eq(tr.gui_icon.alpha,1)
 end
end)
print(n.." U2 Lobby Settings regression checks passed")
