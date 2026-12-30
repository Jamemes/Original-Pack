-- Run from mod root: texlua tests/blackscreen_u2.lua
local host, spree, active, stars = true, false, true, 0
local original_io_open = io.open
local installed, db_present, fail_register = false, false, false
local registrations, retrieves = 0, 0
ModPath = "./"
Idstring = function(s) return s end
local custom_path = "guis/textures/pd2/originalpack_u2_blackscreen_risk"
local bundled_path = "./assets/"..custom_path..".texture"
-- Validate the actual included DDS, not just the registration mock.
local bundled = assert(original_io_open(bundled_path, "rb"))
local bytes = bundled:read("*a")
bundled:close()
assert(#bytes==4224 and bytes:sub(1,4)=="DDS ")
assert(bytes:sub(13,20)==string.char(64,0,0,0,64,0,0,0))
assert(bytes:sub(85,88)=="DXT5")
DB = {
 has = function(_, typ, id) assert(typ=="texture" and id==custom_path); return db_present end,
 create_entry = function(_, typ, id, file)
  assert(typ=="texture" and id==custom_path and file=="./assets/"..custom_path..".texture")
  registrations=registrations+1
  if fail_register then error("test DB failure") end
  db_present=true
 end
}
TextureCache = { retrieve=function(_, id, mode)
 assert(id==custom_path and mode=="NORMAL"); retrieves=retrieves+1; return true
end }
io.open = function(path, mode)
 if path=="./assets/"..custom_path..".texture" and mode=="rb" then
  if installed then return original_io_open(path, mode) end
  return nil
 end
 return original_io_open(path, mode)
end
math.round = function(v)return math.floor(v+0.5)end
utf8 = utf8 or {}; utf8.to_upper = string.upper
Network = {is_server=function()return host end}
tweak_data={screen_colors={risk="gold"},difficulty_name_id="DIFFICULTY",menu={pd2_large_font="font",pd2_small_large_size=24}}
managers={job={has_active_job=function()return active end,current_difficulty_stars=function()return stars end},
 crime_spree={is_active=function()return spree end},
 localization={text=function(_,key,data)return data.BTN_ACCEPT end,btn_macro=function(_,key)assert(key=="continue");return "old continue" end,to_upper_text=function(_,key)return key end}}
local M={}
M.__index=M
local function node(opts)
 opts=opts or {}
 return setmetatable({opts=opts,children={},X=opts.x or 0,Y=opts.y or 0,W=opts.w or 1200,H=opts.h or 600,visible=opts.visible},M)
end
function M:panel(opts)local n=node(opts);table.insert(self.children,n);return n end
function M:bitmap(opts) opts.w=64;opts.h=64;local n=self:panel(opts);n.kind="bitmap";return n end
function M:text(opts)local n=self:panel(opts);n.kind="text";return n end
function M:child(name)for _,n in ipairs(self.children)do if n.opts.name==name then return n end end end
function M:remove(n)for i,v in ipairs(self.children)do if v==n then table.remove(self.children,i);return end end end
function M:w()return self.W end
function M:h()return self.H end
function M:x()return self.X end
function M:y()return self.Y end
function M:right()return self.X+self.W end
function M:bottom()return self.Y+self.H end
function M:top()return self.Y end
function M:center_x()return self.X+self.W/2 end
function M:set_size(w,h)self.W,self.H=w,h end
function M:set_center(x,y)self.X,self.Y=x-self.W/2,y-self.H/2 end
function M:set_position(x,y)self.X,self.Y=x,y end
function M:set_bottom(y)self.Y=y-self.H end
function M:set_center_x(x)self.X=x-self.W/2 end
function M:move(x,y)self.X,self.Y=self.X+x,self.Y+y end
function M:set_visible(v)self.visible=v end
function M:set_text(v)self.opts.text=v end

local native_calls=0
HUDBlackScreen={
 init=function(self,hud)
  self._blackscreen_panel=hud.panel:panel({name="blackscreen_panel",layer=200})
  self._blackscreen_panel:text({name="skip_text",text="[ENTER]"})
  self._blackscreen_panel:text({name="loading_text",text="0%"})
 end,
 _set_job_data=function()native_calls=native_calls+1 end,
 _set_job_data_crime_spree=function()native_calls=native_calls+1 end,
 set_loading_text_status=function()native_calls=native_calls+1 end
}
-- Actual 250.1 HUDManager invokes this same dispatch.
function HUDBlackScreen:set_job_data()
 if managers.crime_spree:is_active() then self:_set_job_data_crime_spree() else self:_set_job_data() end
end
dofile("hooks/hud_u2/hudblackscreen.lua")
local hud=setmetatable({},{__index=HUDBlackScreen});hud:init({panel=node()})
local parent=hud._blackscreen_panel
assert(parent.opts.layer==200)
assert(parent:child("skip_text").opts.text=="OLD CONTINUE")
for n=0,3 do
 stars=n;hud:set_job_data()
 local panel=parent:child("job_panel");local risk=panel.children[1]
 assert(#risk.children==n)
 if n==0 then assert(#panel.children==1) else
  assert(#panel.children==2 and panel.children[2].kind=="text")
  assert(risk:w()==n*64 and risk:h()==64)
  assert(risk:center_x()==600 and risk:y()==268)
  for i,b in ipairs(risk.children) do
   assert(b.opts.texture=="guis/textures/pd2/risklevel_blackscreen" and b.opts.color=="gold" and b:x()==(i-1)*64)
  end
  assert(panel.children[2]:bottom()==risk:top() and panel.children[2]:center_x()==risk:center_x())
 end
end
-- No extract supplied: keep current native art and never try to register.
assert(registrations==0 and retrieves==0)
-- File supplied but DB registration fails: retain native art rather than a missing texture.
installed=true;fail_register=true;stars=3;hud:set_job_data()
assert(registrations==1 and retrieves==0)
assert(parent:child("job_panel").children[1].children[1].opts.texture=="guis/textures/pd2/risklevel_blackscreen")
-- Original extracted file available: custom DB entry only, once, and use for all skulls.
fail_register=false;stars=2;hud:set_job_data()
assert(registrations==2 and retrieves==1)
for _,b in ipairs(parent:child("job_panel").children[1].children) do assert(b.opts.texture==custom_path) end
stars=3;hud:set_job_data();assert(registrations==2 and retrieves==1)
for _,b in ipairs(parent:child("job_panel").children[1].children) do assert(b.opts.texture==custom_path) end
io.open=original_io_open
active=false;hud:set_job_data();assert(not parent:child("job_panel"))
hud:set_loading_text_status(0);assert(not parent:child("loading_text").visible and not parent:child("skip_text").visible)
hud:set_loading_text_status("wait_for_peers");assert(not parent:child("skip_text").visible)
hud:set_loading_text_status("allow_skip");assert(parent:child("skip_text").visible)
host=false;hud:set_loading_text_status("allow_skip");assert(not parent:child("skip_text").visible)
spree=true;hud:set_job_data();hud:set_loading_text_status(50);assert(native_calls==2)
IngameWaitingForPlayersState={_create_blackscreen_loading_icon=function(self)self.icon=true end}
dofile("hooks/hud_u2/ingamewaitingforplayers.lua")
local state=setmetatable({},{__index=IngameWaitingForPlayersState})
spree=false;state:_create_blackscreen_loading_icon();assert(not state.icon)
spree=true;state:_create_blackscreen_loading_icon();assert(state.icon)
print("PASS U2 pre-mission screen: optional original skull asset, native fallback, no Normal label, 1–3 classic gold skulls, correct layout, skip readiness, no modern loading icon/percentage, native special modes")
