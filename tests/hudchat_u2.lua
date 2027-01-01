-- Native-style HUDChat entrypoints, with GUI objects mocked.
local function eq(a,b) assert(a==b,tostring(a).." ~= "..tostring(b)) end
local bad_probe=false
local function node(p)
 p=p or {}
 local o={children={},created={},xv=p.x or 0,yv=p.y or 0,wv=p.w or 12,hv=p.h or 10,visiblev=true,textv=p.text or "",fontv=p.font or "modern",sizev=p.font_size or 20,colors={}}
 function o:child(n)return self.children[n]end
 function o:add(n,v)v=v or node();self.children[n]=v;return v end
 function o:w()return self.wv end
 function o:h()return self.hv end
 function o:top()return self.yv end
 function o:left()return self.xv end
 function o:bottom()return self.yv+self.hv end
 function o:set_x(v)self.xv=v end
 function o:set_left(v)self.xv=v end
 function o:set_w(v)self.wv=v end
 function o:set_h(v)self.hv=v end
 function o:set_top(v)self.yv=v end
 function o:set_bottom(v)self.yv=v-self.hv end
 function o:set_size(w,h)self.wv=w;self.hv=h end
 function o:set_visible(v)self.visiblev=v end
 function o:visible()return self.visiblev end
 function o:text(params)
  if not params then return self.textv end
  local v=node(params)
  v.params=params
  self.created[#self.created+1]=v
  return v
 end
 function o:remove(v)
  for i,x in ipairs(self.created)do if x==v then table.remove(self.created,i);return end end
  error("probe not present")
 end
 function o:set_text(s)self.textv=s end
 function o:kern()return 0 end
 function o:set_kern(k)assert(k==0)end
 function o:selection()return 2,3 end
 function o:set_selection(a,b)assert(a==2 and b==3)end
 function o:set_font(v)self.fontv=v end
 function o:set_font_size(v)self.sizev=v end
 function o:number_of_lines()return self.lines or 1 end
 function o:text_rect()
  local scale=self.fontv=="fonts/font_small_mf" and 0.8 or 1
  if bad_probe and self.params and self.params.visible==false then return 0,0,0,0 end
  local _,chars=self.textv:gsub("[^\128-\191]","")
  return 0,0,chars*self.sizev/2*scale,self.sizev*self:number_of_lines()*scale
 end
 function o:set_range_color(a,b,c)self.colors[#self.colors+1]={a,b,c}end
 return o
end
alive=function(x)return x~=nil end
Idstring=function(x)return x end
utf8={len=function(t)local _,n=t:gsub("[^\128-\191]","");return n end}
Color={white="white",black={with_alpha=function(_,alpha)return {"black",alpha}end}}
tweak_data={menu={small_font="fonts/font_small_shadow_mf",small_font_noshadow="fonts/font_small_noshadow_mf",small_font_size=14,pd2_small_font="fonts/font_small_mf",pd2_small_font_size=20}}
HUDChat={}
function HUDChat:enter_text(o, s)
 local t=self._input_panel:child("input_text")
 assert(t.fontv==(s:find("[\208-\211][\128-\191]") and (_G._test_custom_font and "fonts/font_small_noshadow_mf" or "fonts/font_small_mf") or "fonts/font_small_noshadow_mf"))
 t.textv=s
 self:update_caret()
end
function HUDChat:update_caret()end
local received, layout_input, outlines=0,0,0
function HUDChat:_create_input_panel()
 self._input_panel=self._panel:add("input_panel",node({h=24,y=476}))
 self._input_panel:add("say",node({text=self.russian_label and "ЧАТ:" or "SAY:",font_size=20}))
 self._input_panel:add("input_text",node({font_size=20}))
end
function HUDChat:_layout_input_panel()layout_input=layout_input+1 end
function HUDChat:receive_message(name,message,color,icon)
 eq(icon,nil)
 received=received+1
 local line=node({text=message=="Ёж, съешь ещё" and "James: ______" or name..": "..message,font_size=20})
 if message=="two rows" or message=="Две строки" then line.lines=2 end
 table.insert(self._lines,{line,nil})
 self:_layout_output_panel()
 return "native_result"
end
function HUDChat:init()
 self._output_width=300;self._panel_width=500;self._lines={}
 self._panel=node({h=500,w=500})
 local output=self._panel:add("output_panel",node({x=20,w=300,h=10}))
 output:add("scroll_panel",node({h=10,w=300}))
 output:add("scroll_up_indicator_shade");output:add("scroll_down_indicator_shade")
 self._panel:add("scroll_up_indicator_arrow");self._panel:add("scroll_down_indicator_arrow");self._panel:add("scroll_bar")
 self._scroll_indicator_box_class={create_sides=function(_,p,s)outlines=outlines+1;eq(p,output);for _,x in ipairs(s.sides)do eq(x,0)end end}
 self:_create_input_panel()
 self:_layout_input_panel()
 self:_layout_output_panel()
end
-- The real BLT dispatch sets ModPath for each mod; another hook can
-- replace it before the first keyboard or receive callback.
ModPath="./"
dofile("hooks/hud_u2/hudchat.lua")
assert(OriginalPackU2ChatFont and OriginalPackU2ChatFont.font)
ModPath="mods/timespeed_renew/"
local h=setmetatable({},{__index=HUDChat});h:init()
local input=h._input_panel
eq(input:child("say").fontv,"fonts/font_small_shadow_mf")
eq(input:child("input_text").fontv,"fonts/font_small_noshadow_mf")
eq(input:child("say").sizev,14);eq(input:child("input_text").sizev,14)
eq(input:child("say"):w(),28)
eq(h:receive_message("James","old chat","peer","infamy"),"native_result")
local output=h._panel:child("output_panel");local scroll=output:child("scroll_panel")
eq(output.xv,0);eq(output:w(),300);eq(output:h(),21);eq(output:bottom(),input:top())
local line=h._lines[1][1];eq(line.fontv,"fonts/font_small_shadow_mf");eq(line.sizev,14);eq(line:bottom(),scroll:h())
eq(line.colors[1][2],6);eq(line.colors[1][3],"peer");eq(line.colors[2][3],"white")
h:receive_message("Peer","two rows","green")
eq(output:h(),63)
eq(h._lines[2][1]:h(),28);eq(h._lines[2][1]:bottom(),scroll:h())
eq(h._lines[1][1]:bottom(),scroll:h()-28)
for i=1,20 do h:receive_message("Peer","message","green") end
eq(output:h(),210);eq(scroll:bottom(),output:h())
for _,name in ipairs({"scroll_up_indicator_arrow","scroll_down_indicator_arrow","scroll_bar"}) do eq(h._panel:child(name):visible(),false) end
for _,name in ipairs({"scroll_up_indicator_shade","scroll_down_indicator_shade"}) do eq(output:child(name):visible(),false) end
eq(outlines,1);eq(received,22)
local old_receive=HUDChat.receive_message
dofile("hooks/hud_u2/hudchat.lua");eq(HUDChat.receive_message,old_receive)
-- Native scaled legacy font size rather than forced 14 on every language.
tweak_data.menu.small_font_size=12.6
local h2=setmetatable({},{__index=HUDChat});h2:init()
eq(h2._input_panel:child("input_text").sizev,12.6)
print("PASS U2 HUD chat: historical shadow/no-shadow fonts, scaled sizes, compact stacking, peer colors, no modern scroll decoration, preserved native receive path")

local function near(a,b)assert(math.abs(a-b)<0.000001,tostring(a).." != "..tostring(b)) end
h:enter_text(nil,"Ёжик и James")
eq(input:child("input_text").fontv,"fonts/font_small_mf")
near(input:child("input_text").sizev,15.75) -- 12.6 / mocked measured glyph scale 0.8
eq(#input.created,0)
input:child("input_text").textv=""
h:update_caret()
eq(input:child("input_text").fontv,"fonts/font_small_noshadow_mf")
h:enter_text(nil,"James")
eq(input:child("input_text").fontv,"fonts/font_small_noshadow_mf")

h:receive_message("Жамэс","OK","peer")
local mixed=h._lines[#h._lines][1]
eq(mixed.fontv,"fonts/font_small_mf");near(mixed.sizev,15.75)
eq(mixed:text(),"Жамэс: OK");eq(mixed.colors[1][2],6)
h:receive_message("James","Ёж, съешь ещё","peer")
local ru_line=h._lines[#h._lines][1]
eq(ru_line.fontv,"fonts/font_small_mf");eq(ru_line:text(),"James: Ёж, съешь ещё")
near(ru_line.sizev,mixed.sizev)
h:receive_message("James","Две строки","peer")
local wrapped=h._lines[#h._lines][1]
eq(wrapped:number_of_lines(),2);near(wrapped:h(),2*12.6)
eq(#scroll.created,0) -- measurements removed; no outline copies anywhere
eq(h._u2_line_outlines,nil)
h:receive_message("KF-Manor","original Latin","peer")
local latin=h._lines[#h._lines][1]
eq(latin.fontv,"fonts/font_small_shadow_mf");eq(latin.sizev,12.6)
eq(#scroll.created,0)

local ru=setmetatable({russian_label=true},{__index=HUDChat});ru:init()
local say=ru._input_panel:child("say")
eq(say.fontv,"fonts/font_small_mf");near(say.sizev,15.75)
eq(#ru._input_panel.created,0);eq(ru._u2_say_outline,nil)
eq(ru._input_panel:child("input_text").fontv,"fonts/font_small_noshadow_mf")
ru:receive_message("James","hello","peer")
eq(ru._lines[1][1].fontv,"fonts/font_small_shadow_mf")
ru:enter_text(nil,"Ёж")
eq(ru._input_panel:child("input_text").fontv,"fonts/font_small_mf")
print("PASS vanilla Cyrillic without an outline, mixed UTF-8, native wrapping/reflow and input selection")

-- Measure like-shaped capitals at the reference scale, asserting the
-- resulting glyph-bound height AND sample width match in the fixture.
tweak_data.menu.small_font_size=14
local full=setmetatable({},{__index=HUDChat});full:init()
full:receive_message("","ННООРРХХТТАА","peer")
local a=full._lines[1][1]
eq(a.fontv,"fonts/font_small_mf");near(a.sizev,17.5)
full:receive_message("","HHOOPPXXTTAA","peer")
local b=full._lines[2][1]
eq(b.fontv,"fonts/font_small_shadow_mf");eq(b.sizev,14)
local _,_,aw,ah=a:text_rect()
local _,_,bw,bh=b:text_rect()
near(aw,bw);near(ah,bh)
eq(#full._panel:child("output_panel"):child("scroll_panel").created,0)
-- Failed metric probes preserve the scaled vanilla nominal size.
bad_probe=true;tweak_data.menu.small_font_size=15.4
local failed=setmetatable({},{__index=HUDChat});failed:init()
failed:receive_message("Ёж","Привет","peer")
near(failed._lines[1][1].sizev,22)
eq(#failed._panel:child("output_panel"):child("scroll_panel").created,0)
print("PASS equivalent measured glyph boxes; invalid metric falls back to native scaled nominal size")



-- Test the safe replacement route after native load_temp_resource failed.
-- No native resource registration/loading can be invoked by the module.
DB={create_entry=function()error("unsafe DB registration")end}
PackageManager={package=function()error("unsafe package load")end}
local native_open=io.open
io.open=function(path,mode)
    local name=path:match("^assets/mod_overrides/Original%-Pack%-Cyrillic%-Test/fonts/font_small_(.+)$")
    if name then return native_open("assets/chat_fonts/op_u2_chat_"..name,mode) end
    return native_open(path,mode)
end
OriginalPackU2ChatFont=nil
ModPath="./"
dofile("hooks/hud_u2/chat_font_entry.lua")
ModPath="mods/timespeed_renew/"
_test_custom_font=true
bad_probe=false
tweak_data.menu.small_font_size=14
local custom=setmetatable({russian_label=true},{__index=HUDChat});custom:init()
eq(custom._input_panel:child("say").fontv,"fonts/font_small_shadow_mf")
eq(custom._input_panel:child("say").sizev,14)
custom:enter_text(nil,"Ёж James")
eq(custom._input_panel:child("input_text").fontv,"fonts/font_small_noshadow_mf")
eq(custom._input_panel:child("input_text").sizev,14)
custom:receive_message("Дед динамо","po mete","green")
local custom_line=custom._lines[1][1]
eq(custom_line.fontv,"fonts/font_small_shadow_mf");eq(custom_line.sizev,14)
eq(custom_line:text(),"Дед динамо: po mete")
eq(custom_line.colors[1][3],"green")
io.open=native_open
print("PASS safe standard font-override selection, same 14px Cyrillic and Latin; no native dynamic loading or lookup in another mod")
