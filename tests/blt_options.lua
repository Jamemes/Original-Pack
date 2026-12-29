-- Run from mod root: lua tests/blt_options.lua
local function eq(a,b) assert(a==b,tostring(a).." ~= "..tostring(b)) end
local function item(p)
 return {p=p,parameters=function(self)return self.p end,binds=0}
end
local node_class={}
node_class.__index=node_class
function node_class:items()return self._items end
function node_class:create_item(raw)return item(raw)end
function node_class:insert_item(i,index)i.binds=i.binds+1;table.insert(self._items,index,i)end
local function node(...)
 local rows={}
 for _,p in ipairs({...})do rows[#rows+1]=item(type(p)=="string" and {name=p} or p)end
 return setmetatable({_items=rows},node_class)
end
local function order(n)
 local names={}
 for _,i in ipairs(n:items())do names[#names+1]=i:parameters().name end
 return table.concat(names,",")
end
local function find(n,name)
 for _,i in ipairs(n:items())do if i:parameters().name==name then return i end end
end
local mods={name="blt_mods_new",text_id="blt_options_menu_blt_mods",next_node="blt_mods"}
local options={name="blt_options",text_id="blt_options_menu_lua_mod_options",next_node="blt_options"}
local keys={name="blt_keybinds",text_id="blt_options_menu_keybinds",next_node="blt_keybinds",visible_callback="blt_show_keybinds_item"}
local divider={name="blt_divider",type="MenuItemDivider"}
local back={name="back",back=true}
local start={main=node("crimenet",mods,"options","quit"), options=node("controls","video","sound","option_default","clear_progress","custom_setting",back), blt_mods={},blt_options={},blt_keybinds={}}
local pause={options=node("controls","video","sound",divider,options,keys,back,divider,options,keys),blt_options={},blt_keybinds={}}
local registered={menu_main={data={_nodes=start}},menu_pause={logic={_data={_nodes=pause}}}}
MenuManager={}
function MenuManager:init()self._registered_menus=registered end
function MenuManager:open_menu()self.opened=true end
Hooks={}
function Hooks:PostHook(c,k,id,f)local old=c[k];c[k]=function(self,...)old(self,...);f(self,...)end end
function Hooks:PreHook(c,k,id,f)local old=c[k];c[k]=function(self,...)f(self,...);return old(self,...)end end
assert(loadfile("hooks/menu/blt_options.lua"))()
local m=setmetatable({},{__index=MenuManager})
local custom=find(start.options,"custom_setting")
local pause_first=find(pause.options,"blt_options")
m:init()
eq(order(start.options),"controls,video,sound,option_default,clear_progress,blt_divider,blt_mods_new,blt_options,blt_keybinds,custom_setting,back")
eq(order(pause.options),"controls,video,sound,blt_divider,blt_options,blt_keybinds,back")
eq(order(start.main),"crimenet,options,quit")
eq(find(start.options,"custom_setting"),custom);eq(custom.binds,0)
eq(find(pause.options,"blt_options"),pause_first);eq(pause_first.binds,0)
eq(find(start.options,"blt_mods_new"):parameters().next_node,"blt_mods")
eq(find(start.options,"blt_options"):parameters().next_node,"blt_options")
eq(find(start.options,"blt_keybinds"):parameters().visible_callback,"blt_show_keybinds_item")
eq(find(start.options,"blt_divider"):parameters().type,"MenuItemDivider")
-- Simulate late BLT CoreMenuData / custom menu insertion after our init.
local existing=find(start.options,"blt_options")
table.insert(start.options:items(),1,item(options))
table.insert(start.options:items(),item(mods))
table.insert(start.options:items(),item(keys))
table.insert(start.options:items(),item(divider))
table.insert(start.options:items(),item({name="another_mod"}))
m:open_menu("menu_main")
eq(order(start.options),"controls,video,sound,option_default,clear_progress,blt_divider,blt_mods_new,blt_options,blt_keybinds,custom_setting,back,another_mod")
eq(custom.binds,0);m:open_menu("menu_main")
eq(order(start.options),"controls,video,sound,option_default,clear_progress,blt_divider,blt_mods_new,blt_options,blt_keybinds,custom_setting,back,another_mod")
-- Missing loader destination must not leave a dead menu item.
local missing={main=node("options","quit"),options=node("controls","clear_progress",mods,options,divider,keys,back)}
m._registered_menus={menu_main={data={_nodes=missing}}};m:open_menu("menu_main")
eq(order(missing.options),"controls,clear_progress,back")
eq(order(missing.main),"options,quit")
print("U2 BLT option placement, deduplication, late hooks, callbacks and missing loader: PASS")
