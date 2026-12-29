-- Run from the mod root: lua tests/modworkshop_menu.lua
local function eq(a,b) assert(a==b,tostring(a).." ~= "..tostring(b)) end
local count=0
local function test(name,f) f();count=count+1;print("PASS "..name) end
Hooks={events={}}
function Hooks:Add(k,id,f) self.events[k]=self.events[k] or {};self.events[k][id]=f end
function Hooks:Call(k,...) for _,f in pairs(self.events[k] or {})do f(...)end end
function Hooks:PostHook(cls,k,id,f)local old=cls[k];cls[k]=function(self,...)old(self,...);f(self,...)end end
class=function()return {} end
MenuCallbackHandler={}
MenuCrimeNetContractInitiator={}
LobbyOptionInitiator={}
ModPath=""
local native_dofile=dofile
dofile=function(path)
 if path:match("^hooks/narrative/") or path:match("^hooks/difficulties/") then return end
 return native_dofile(path)
end
dofile("menu.lua")
local raw_hook=assert(Hooks.events["CoreMenuData.LoadDataMenu"]["Update_2.CoreMenuData.LoadDataMenu"])
local function item(name,next_node,other)
 local row={_meta="item",name=name,next_node=next_node}
 for k,v in pairs(other or {})do row[k]=v end
 return row
end
local function node(name,rows,params)
 local out={_meta="node",name=name}
 for k,v in pairs(params or {})do out[k]=v end
 for i,v in ipairs(rows or {})do out[i]=v end
 return out
end
local function find_node(m,name)for _,n in ipairs(m)do if n.name==name then return n end end end
local function find_row(n,name)for i,row in ipairs(n)do if row.name==name and row._meta=="item" then return i,row end end end
local function parse_order(n)
 -- CoreMenuNode:add_item inserts subsequent entries before last Back item.
 local rows={}
 for _,row in ipairs(n)do if row._meta=="item" then
  local i=#rows+1;if rows[#rows] and rows[#rows].back then i=#rows end
  table.insert(rows,i,row)
 end end
 local names={};for _,row in ipairs(rows)do names[#names+1]=row.name end
 return table.concat(names,",")
end
test("move exact native Update 249 item, leave real destination and filters unchanged",function()
 local native=item("mods_from_workshop","actual_modworkshop_node",{text_id="native_loc",help_id="native_help",glow_visible_callback="got_any_mod_update"})
 local destination=node("actual_modworkshop_node",{item("back")},{menu_components="modworkshop_menu",no_item_parent=true})
 local filters=node("modworkshop_filters",{item("back")},{gui_class="ModWorkshopFiltersGui"})
 local m={node("main",{item("crimenet"),native}),node("options",{item("clear_progress")}),destination,filters}
 raw_hook("start_menu",m)
 local opts=find_node(m,"options");local _,restored=find_row(opts,"mods_from_workshop")
 eq(restored,native);eq(restored.glow_visible_callback,"got_any_mod_update")
 eq(find_node(m,"actual_modworkshop_node"),destination);eq(find_node(m,"modworkshop_filters"),filters)
 eq(destination.back_callback,"u2_close_modworkshop_menu");eq(filters.back_callback,nil)
 eq(find_row(find_node(m,"main"),"mods_from_workshop"),nil)
 eq(parse_order(opts),"controls,video,sound,option_default,clear_progress,blt_divider,mods_from_workshop,blt_mods_new,blt_options,blt_keybinds,back")
 assert(not find_node(m,"main").menu_components:find("blt_notifications",1,true))
end)
test("only if native destination exists, fallback adds real browser link",function()
 local destination=node("native_browser",{},{menu_components="modworkshop_menu"})
 local m={node("main",{item("crimenet")}),node("options",{}),destination}
 raw_hook("start_menu",m)
 local opts=find_node(m,"options");local _,restored=find_row(opts,"modworkshop_menu")
 eq(restored.next_node,"native_browser");eq(restored.text_id,"menu_mws_title")
 local older={node("main",{item("crimenet")}),node("options",{})}
 raw_hook("start_menu",older)
 eq(find_row(find_node(older,"options"),"modworkshop_menu"),nil)
 local pause={node("options",{}),destination}
 raw_hook("pause_menu",pause)
 eq(find_row(find_node(pause,"options"),"modworkshop_menu"),nil)
end)
-- Native 250.1 and BLT initialization contracts. The BLT PostHook is
-- installed BEFORE this mod; the former wholesale init replacement lost it.
MenuComponentManager={}
local calls={native=0,blt_init=0,blt_open=0,blt_close=0,mws_open=0,mws_close=0,old_skill=0}
function callback(obj,_,method,...)local bound={...};return function(...)local args={};for _,v in ipairs(bound)do args[#args+1]=v end;for _,v in ipairs({...})do args[#args+1]=v end;return obj[method](obj,(table.unpack or unpack)(args))end end
function MenuComponentManager:init()
 calls.native=calls.native+1
 self._active_components={
  skilltree={create=callback(self,self,"_create_skilltree_gui"),close=callback(self,self,"close_skilltree_gui")},
  skilltree_new={create=callback(self,self,"_create_skilltree_new_gui"),close=callback(self,self,"close_skilltree_new_gui")}}
 self._active_components.crimenet_sidebar={create=function()error("modern sidebar must not open")end}
 self._active_components.modworkshop_menu={create=function()calls.mws_open=calls.mws_open+1 end,close=function()calls.mws_close=calls.mws_close+1 end}
 self._active_components.other_native={}
end
SkillTreeGui={}
function SkillTreeGui:new(ws,full,node)
 calls.old_skill=calls.old_skill+1
 return {node=node,enable=function(self) self.enabled=true end,close=function(self) self.closed=true end}
end
function MenuComponentManager:_create_skilltree_gui(n)self:create_skilltree_gui(n)end
function MenuComponentManager:_create_skilltree_new_gui(n)self:create_skilltree_new_gui(n)end
function MenuComponentManager:close_skilltree_gui()
 if self._skilltree_gui and not self._new_skilltree_gui_active then
  self._skilltree_gui:close();self._skilltree_gui=nil;self._old_skilltree_gui_active=nil
 end
end
function MenuComponentManager:close_skilltree_new_gui()
 if self._skilltree_gui and not self._old_skilltree_gui_active then
  self._skilltree_gui:close();self._skilltree_gui=nil;self._new_skilltree_gui_active=nil
 end
end
function MenuComponentManager:enable_skilltree_gui() self._skilltree_gui:enable() end
function MenuComponentManager:_generated_close(id)
 if self._generated and self._generated[id] then
  self._generated[id]:close();self._generated[id]=nil;self:unregister_component(id)
 end
end
function MenuComponentManager:set_active_components(components,n)
 local keep={}
 for _,id in ipairs(components)do local c=self._active_components[id];keep[id]=true;if c and c.create then c.create(n)end end
 for id,c in pairs(self._active_components)do if not keep[id] and c.close then c.close()end end
end
function MenuComponentManager:register_component(id,component)self._registered=self._registered or {};self._registered[id]=component end
function MenuComponentManager:unregister_component(id)self._registered[id]=nil end
Hooks:PostHook(MenuComponentManager,"init","BLT.MenuComponentManager.init",function(self)
 Hooks:Call("MenuComponentManagerInitialize",self)
end)
Hooks:Add("MenuComponentManagerInitialize","blt_mods.MenuComponentManagerInitialize",function(component)
 calls.blt_init=calls.blt_init+1
 function MenuComponentManager:create_blt_mods_gui(n)
  if not n then return end
  self._blt_mods=self._blt_mods or {close=function()calls.blt_close=calls.blt_close+1 end}
  calls.blt_open=calls.blt_open+1
  self:register_component("blt_mods_gui",self._blt_mods)
 end
 function MenuComponentManager:close_blt_mods_gui()
  if self._blt_mods then self._blt_mods:close();self._blt_mods=nil;self:unregister_component("blt_mods_gui")end
 end
 component._active_components.blt_mods={create=callback(component,component,"create_blt_mods_gui"),close=callback(component,component,"close_blt_mods_gui")}
end)
dofile("lib/managers/menu/menucomponentmanager.lua")
test("original init and existing BLT init hook both survive U2 component setup",function()
 local c=setmetatable({},{__index=MenuComponentManager});c:init()
 eq(calls.native,1);eq(calls.blt_init,1)
 assert(c._active_components.modworkshop_menu and c._active_components.blt_mods and c._active_components.other_native)
 c:set_active_components({"skilltree"},{})
 eq(calls.old_skill,1)
 assert(c._skilltree_gui and c._skilltree_gui.enabled and not c._skilltree_gui.closed)
 assert(c._old_skilltree_gui_active and not c._new_skilltree_gui_active)
 local old=c._skilltree_gui
 c:set_active_components({"skilltree_new"},{})
 assert(old.closed and c._skilltree_gui and c._skilltree_gui.enabled)
 assert(not c._old_skilltree_gui_active and c._new_skilltree_gui_active)
 local new=c._skilltree_gui
 c:set_active_components({"blt_mods"},{})
 assert(new.closed and not c._skilltree_gui)
 assert(not c._active_components.crimenet_sidebar)
 eq(calls.blt_open,1);assert(c._registered.blt_mods_gui)
 -- The actual BLT menu node's back callback calls this method.
 c:close_blt_mods_gui();eq(calls.blt_close,1);eq(c._registered.blt_mods_gui,nil)
 c:set_active_components({"modworkshop_menu"},{})
 eq(calls.mws_open,1)
 c:set_active_components({},{})
 assert(calls.mws_close>0)
end)
test("ModWorkshop closes before Options navigation even when options has no components",function()
 local browser=node("browser",{},{menu_components="modworkshop_menu",back_callback="native_back"})
 local filters=node("filters",{},{menu_components="modworkshop_menu",back_callback="filter_back"})
 local m={node("main",{item("mws","browser")}),node("options",{}),browser,filters}
 raw_hook("start_menu",m)
 eq(browser.back_callback,"native_back u2_close_modworkshop_menu")
 eq(filters.back_callback,"filter_back")
 local c=setmetatable({},{__index=MenuComponentManager});c:init()
 local closed=0
 c._generated={modworkshop_menu={close=function()closed=closed+1 end}}
 c:register_component("modworkshop_menu",c._generated.modworkshop_menu)
 managers={menu_component=c}
 -- A return from Options may skip set_active_components altogether.
 MenuCallbackHandler:u2_close_modworkshop_menu()
 eq(closed,1);eq(c._generated.modworkshop_menu,nil);eq(c._registered.modworkshop_menu,nil)
 MenuCallbackHandler:u2_close_modworkshop_menu();eq(closed,1)
end)
print(count.." native ModWorkshop, skilltree and SuperBLT lifecycle regressions passed")
