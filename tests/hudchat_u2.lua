-- Native-style HUDChat entrypoints, with GUI objects mocked.
local function eq(a,b) assert(a==b,tostring(a).." ~= "..tostring(b)) end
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
  return 0,0,#self.textv*self.sizev/2*scale,self.sizev*self:number_of_lines()*scale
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
 assert(t.fontv==(s:find("[\208-\211][\128-\191]") and "fonts/font_small_mf" or "fonts/font_small_noshadow_mf"))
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
dofile("hooks/hud_u2/hudchat.lua")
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

h:enter_text(nil,"Ёжик и James")
eq(input:child("input_text").fontv,"fonts/font_small_mf")
assert(math.abs(input:child("input_text").sizev-17.1)<1e-6)
input:child("input_text").textv=""
h:update_caret()
eq(input:child("input_text").fontv,"fonts/font_small_noshadow_mf")
h:enter_text(nil,"James")
eq(input:child("input_text").fontv,"fonts/font_small_noshadow_mf")
local function near(a,b)assert(math.abs(a-b)<0.000001,tostring(a).." != "..tostring(b)) end
local function check_outline(line,outline)
 eq(#outline,4)
 for _,entry in ipairs(outline)do
  local sh,dx,dy=(table.unpack or unpack)(entry)
  eq(sh.fontv,line.fontv);near(sh.sizev,line.sizev);eq(sh:text(),line:text())
  eq(sh.params.color[1],"black");eq(sh.params.color[2],0.75)
  near(sh:left(),line:left()+dx);near(sh:top(),line:top()+dy)
  eq(sh:w(),line:w());eq(sh:h(),line:h())
 end
end
h:receive_message("Жамэс","OK","peer")
local mixed=h._lines[#h._lines][1]
eq(mixed.fontv,"fonts/font_small_mf");near(mixed.sizev,17.1)
eq(mixed:text(),"Жамэс: OK");eq(mixed.colors[1][2],6)
check_outline(mixed,h._u2_line_outlines[mixed])
h:receive_message("James","Ёж, съешь ещё","peer")
local ru_line=h._lines[#h._lines][1]
eq(ru_line.fontv,"fonts/font_small_mf");eq(ru_line:text(),"James: Ёж, съешь ещё")
check_outline(ru_line,h._u2_line_outlines[ru_line])
-- Both lines must follow relayout; the original Latin-only line stays native.
h:receive_message("James","Две строки","peer")
local wrapped=h._lines[#h._lines][1]
check_outline(wrapped,h._u2_line_outlines[wrapped])
eq(wrapped:number_of_lines(),2)
for _,entry in ipairs(h._u2_line_outlines[wrapped])do
 eq(entry[1].params.wrap,true);eq(entry[1].params.word_wrap,true);eq(entry[1].params.layer,-1)
end
check_outline(mixed,h._u2_line_outlines[mixed]);check_outline(ru_line,h._u2_line_outlines[ru_line])
eq(h._u2_line_outlines[line],nil)
h:receive_message("KF-Manor","original Latin","peer")
local latin=h._lines[#h._lines][1]
eq(latin.fontv,"fonts/font_small_shadow_mf");eq(latin.sizev,12.6);eq(h._u2_line_outlines[latin],nil)
eq(#scroll.created,12) -- no retained probes or extra shadows on English
local ru=setmetatable({russian_label=true},{__index=HUDChat}); ru:init()
local say=ru._input_panel:child("say")
eq(say.fontv,"fonts/font_small_mf");near(say.sizev,17.1)
eq(ru._input_panel:child("input_text").fontv,"fonts/font_small_noshadow_mf")
check_outline(say,ru._u2_say_outline)
ru:receive_message("James","hello","peer")
eq(ru._lines[1][1].fontv,"fonts/font_small_shadow_mf")
ru:enter_text(nil,"Ёж")
eq(ru._input_panel:child("input_text").fontv,"fonts/font_small_mf")
print("PASS native Cyrillic font at comparable scaled size, mixed UTF-8, four soft black outline offsets, wrapping/reflow, native English style and input selection")

-- Reference-scale Cyrillic remains close to vanilla 20, not legacy 14.
tweak_data.menu.small_font_size=14
local full=setmetatable({},{__index=HUDChat});full:init()
full:receive_message("Жамэс","Привет","peer")
eq(full._lines[1][1].fontv,"fonts/font_small_mf")
near(full._lines[1][1].sizev,19)
full:receive_message("James","hello","peer")
eq(full._lines[2][1].fontv,"fonts/font_small_shadow_mf")
eq(full._lines[2][1].sizev,14)
print("PASS default scale: native Cyrillic 19 vs classic Latin 14")
