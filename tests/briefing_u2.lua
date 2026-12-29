-- Mock the actual old description methods and modern event callback.
local f=assert(io.open("lib/managers/menu/missionbriefinggui.lua","rb"));local s=f:read("*a");f:close()
local a=assert(s:find("local function u2_briefing_text",1,true))
local b=assert(s:find("function DescriptionItem:update",a,true))
DescriptionItem={}
alive=function(x) return x~=nil and not x.dead end
math.clamp=function(x,a,b) return math.min(math.max(x,a),b) end
local side_count=0
BoxGuiObject={new=function(_,p,c) return {create_sides=function(_,p,c) side_count=side_count+1 end} end}
assert(load(s:sub(a,b-1)))()
local t={value="initial",y=0,height=10}
function t:text()return self.value end
function t:set_text(v)self.value=v end
function t:text_rect()return 0,0,100,#self.value*3 end
function t:set_h(h)self.height=h end
function t:top()return self.y end
function t:set_top(y)self.y=y end
function t:bottom()return self.y+self.height end
local o=setmetatable({_panel={child=function()error("incorrect root panel")end},_scroll_panel={child=function(_,name)assert(name=="description_text");return t end,h=function()return 30 end}},{__index=DescriptionItem})
o:set_description_text("stealth briefing") assert(t.value=="stealth briefing" and o._scrolling and o._scroll_box and side_count==1)
o:add_description_text("new objective") assert(t.value=="stealth briefing\nnew objective")
t.y=-50;o:set_description_text("short") assert(t.y==0 and not o._scrolling)
o._scroll_panel.dead=true;o:add_description_text("ignored");o:set_description_text("ignored");assert(t.value=="short")
o._scroll_panel=nil;o:set_description_text("ignored")
o._scroll_panel={child=function()return nil end};o:add_description_text("ignored")
print("PASS briefing whisper update, append, scroll transitions and missing/destroyed panels")
