-- Run from repository root with Lua.
math.clamp=function(x,a,b)return math.max(a,math.min(b,x))end
local V={}
V.__index=V
function V:normalized()return self end
function V:to_polar_with_reference()return {spin=self.spin or 0,pitch=self.pitch or 0} end
V.__unm=function(x)return x end
V.__sub=function(a,b)return b end
Vector3=function(x,y,z)return setmetatable({x=x,y=y,z=z},V)end
math.dot=function(a,b)return b.dot or 0 end
Idstring=function(x)return x end
alive=function(v)return v~=nil end
Color=setmetatable({white={1,1,1}},{__call=function(_,...)return {...}end})
callback=function(self,target,name)return function(...)return self[name](self,...)end end

local values={}
EnvironmentControllerManager={
 set_screenflash_color_hit_flash=function(self)self._hit_some=0;self._hit_left=0 end,
 set_flashbang=function(self)self.native_scripted_flash=true end,
 _handle_screenflash=function(self,f,h,b)self.native={f,h,b}end,
 set_post_composite=function(self,t,dt)
  local mod=1-(1-(self._hit_some or 0))^3
  self:_handle_screenflash(.2,mod,.1)
  self._lut_modifier_material:set_variable("LUT_settings_b",Vector3(0,0,0))
 end
}
local cls=EnvironmentControllerManager
-- Execute the actual combined dispatcher, rather than mocking its police
-- wrapper, including Diesel's void-return dofile behavior.
local env=setmetatable({_u2_police_flash_active=true,_current_flashbang=1,_current_flashbang_flash=1,_hit_some=0,_hit_amount=.3,_last_life=true,_health_effect_value=.25,_lut_modifier_material={set_variable=function(self,id,value)values[id]=value end}},{__index=cls})

local function panel()
 local p={children={}}
 function p:w()return 300 end
 function p:h()return 300 end
 function p:set_center()end
 function p:panel(d)local q=panel();self.children[d.name]=q;return q end
 function p:child(n)return self.children[n]end
 function p:bitmap(d)local q={data=d}
  function q:set_right()end function q:set_left()end function q:set_top()end function q:set_y()end function q:set_center_x()end
  function q:texture_width()return 64 end
  function q:stop()end
  function q:animate(f)self.animation=coroutine.create(f);assert(coroutine.resume(self.animation,self))end
  function q:set_alpha(a)self.alpha=a end
  function q:set_color(c)self.color=c end
  self.children[d.name]=q;return q
 end
 return p
end
HUDHitDirection={init=function(self,hud)self._hit_direction_panel=hud.panel end,on_hit_direction=function(self,o)self.native=o end}
PlayerDamage={_hit_direction=function(self)self.native=true end}
ModPath=""
local standard_dofile=dofile
dofile=function(path)standard_dofile(path)end
dofile("hooks/hit_u2/init_environmentcontrollermanager.lua")
dofile("hooks/hit_u2/hudhitdirection.lua")
dofile("lib/units/beings/player/playerdamage.lua")
local hit=setmetatable({}, {__index=HUDHitDirection});hit:init({panel=panel()})
local color_setting="default"
managers={user={get_setting=function()return color_setting end},environment_controller=env,hud={on_hit_direction=function(self,d)hit:on_hit_direction(d);self.indicator=d end}}
local camera={forward=function()return setmetatable({to_polar_with_reference=function(self,r)return{spin=r.spin or 0,pitch=r.pitch or 0}end},V)end}
local player=setmetatable({_unit={camera=function()return camera end}},{__index=PlayerDamage})
local function event(dot,spin,pitch,dir,indicator)
 managers.hud.indicator=nil
 local before=env["_hit_"..dir] or 0
 player:_hit_direction(nil,setmetatable({dot=dot,spin=spin,pitch=pitch},V))
 assert(env["_hit_"..dir]==math.min(before+.3,1))
 assert(managers.hud.indicator==indicator)
end
event(-1,0,0,"front",nil)
event(1,0,0,"back","right")
event(0,-90,0,"left","left")
event(0,90,0,"right","right")
event(0,0,-90,"up","up")
event(0,0,90,"down","down")
assert(env._hit_some==1)
env:set_screenflash_color_hit_flash("off");assert(env._hit_some==1 and env._hit_left==.3)
env:set_post_composite(0,.01);assert(values.LUT_settings_b.x==.5 and math.abs(values.LUT_settings_b.y-.45)<.00001 and env.native[1]==0 and env.native[2]==0 and env.native[3]==.1)
color_setting="custom"
env:set_post_composite(0,.01);assert(math.abs(values.LUT_settings_b.y-.25)<.00001 and env.native[1]==.2)
color_setting="default"
env:set_flashbang();assert(env.native_scripted_flash and not env._u2_police_flash_active)
env:set_post_composite(0,.01);assert(math.abs(values.LUT_settings_b.y-.25)<.00001 and env.native[1]==.2)
local sprite=hit._u2_hit_panel:child("down");assert(sprite.alpha==1)
assert(coroutine.resume(sprite.animation,.4));assert(math.abs(sprite.alpha-(1/3))<.00001 and sprite.color[2]==0)
assert(coroutine.resume(sprite.animation,.3));assert(sprite.alpha==0)
hit:on_hit_direction(Vector3(0,0,-1),1,0);assert(sprite.alpha==1)
print("PASS: 6 directions, hit cap, disabled overlay, legacy LUT + police flash, .6s white-red HUD fade")
