-- Run from mod root: lua tests/crimenet_sidebar.lua
local function eq(a,b) assert(a==b,tostring(a).." ~= "..tostring(b)) end
local n=0
local function test(name,f) f();n=n+1;print("PASS "..name) end
local calls={cn_open=0,cn_close=0,sidebar_create=0,sidebar_close=0,filters=0,contract=0,blt=0,mws=0,skills=0}
function callback(obj,_,method,...) local args={...};return function(...)local a={};for _,v in ipairs(args)do a[#a+1]=v end;for _,v in ipairs({...})do a[#a+1]=v end;return obj[method](obj,(table.unpack or unpack)(a))end end
MenuComponentManager={}
function MenuComponentManager:init()
 self._active_components={
  crimenet={create=function(node)calls.cn_open=calls.cn_open+1;self.crimenet_node=node end,close=function()calls.cn_close=calls.cn_close+1 end},
  crimenet_sidebar={create=callback(self,self,"create_crimenet_sidebar_gui"),close=callback(self,self,"close_crimenet_sidebar_gui")},
  crimenet_filters={create=function()calls.filters=calls.filters+1 end},
  crimenet_contract={create=function()calls.contract=calls.contract+1 end},
  modworkshop_menu={create=function()calls.mws=calls.mws+1 end},
  blt_mods={create=function()calls.blt=calls.blt+1 end},
  skilltree={create=callback(self,self,"_create_skilltree_gui"),close=callback(self,self,"close_skilltree_gui")}
 }
 self._alive_components={}
end
function MenuComponentManager:create_crimenet_sidebar_gui() calls.sidebar_create=calls.sidebar_create+1;self._crimenet_sidebar_gui={} end
function MenuComponentManager:close_crimenet_sidebar_gui() if self._crimenet_sidebar_gui then calls.sidebar_close=calls.sidebar_close+1;self._crimenet_sidebar_gui=nil end end
function MenuComponentManager:crimenet_sidebar_gui()return self._crimenet_sidebar_gui end
function MenuComponentManager:_create_skilltree_gui()calls.skills=calls.skills+1 end
function MenuComponentManager:close_skilltree_gui()end
function MenuComponentManager:close_skilltree_new_gui()end
-- Native 250.1 component dispatch semantics: requests for an unregistered
-- ID are skipped; already registered, unrequested components are closed.
function MenuComponentManager:set_active_components(components,node)
 local to_close={}
 for key,c in pairs(self._active_components)do if c.close then to_close[key]=true end end
 table.insert(components,"socialhub_notification")
 for _,key in ipairs(components)do local c=self._active_components[key];if c then to_close[key]=nil;c.create(node)end end
 for key in pairs(to_close)do self._active_components[key]:close()end
end
dofile("lib/managers/menu/menucomponentmanager.lua")
local manager=setmetatable({},{__index=MenuComponentManager})
test("normal initialization keeps native and BLT registrations except Crime.NET sidebar",function()
 manager:init()
 eq(manager._active_components.crimenet_sidebar,nil)
 assert(manager._active_components.crimenet and manager._active_components.crimenet_contract and manager._active_components.crimenet_filters)
 assert(manager._active_components.modworkshop_menu and manager._active_components.blt_mods)
end)
test("actual modern online and offline Crime.NET requests skip the sidebar",function()
 for _,mode in ipairs({"crimenet","crimenet_offline"})do
  local node={name=mode}
  manager:set_active_components({"crimenet","crimenet_sidebar"},node)
  eq(manager.crimenet_node,node);eq(manager:crimenet_sidebar_gui(),nil)
 end
 eq(calls.cn_open,2);eq(calls.sidebar_create,0)
end)
test("contract and filter navigation still works; unrelated mod menus still open",function()
 manager:set_active_components({"crimenet","crimenet_contract","crimenet_sidebar"},{})
 manager:set_active_components({"crimenet","crimenet_filters","crimenet_sidebar"},{})
 eq(calls.filters,1);eq(calls.contract,1);eq(calls.sidebar_create,0)
 manager:set_active_components({"blt_mods"},{})
 manager:set_active_components({"modworkshop_menu"},{})
 eq(calls.blt,1);eq(calls.mws,1)
end)
test("reinitialization clears stale sidebar without changing classic skilltree",function()
 manager._crimenet_sidebar_gui={}
 manager:init()
 eq(calls.sidebar_close,1);eq(manager:crimenet_sidebar_gui(),nil)
 manager:set_active_components({"skilltree"},{})
 eq(calls.skills,1)
end)
print(n.." Crime.NET sidebar regression checks passed")
