-- Native-style HUDChat entrypoints, with GUI objects mocked.
local function eq(a,b) assert(a==b,tostring(a).." ~= "..tostring(b)) end
local function node(p)
 p=p or {}
 local o={children={},xv=p.x or 0,yv=p.y or 0,wv=p.w or 12,hv=p.h or 10,visiblev=true,textv=p.text or "",fontv=p.font or "modern",sizev=p.font_size or 20,colors={}}
 function o:child(n)return self.children[n]end
 function o:add(n,v)v=v or node();self.children[n]=v;return v end
 function o:w()return self.wv end
 function o:h()return self.hv end
 function o:top()return self.yv end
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
 function o:text()return self.textv end
 function o:set_font(v)self.fontv=v end
 function o:set_font_size(v)self.sizev=v end
 function o:number_of_lines()return self.lines or 1 end
 function o:text_rect()return 0,0,#self.textv*self.sizev/2,self.sizev*self:number_of_lines() end
 function o:set_range_color(a,b,c)self.colors[#self.colors+1]={a,b,c}end
 return o
end
alive=function(x)return x~=nil end
Idstring=function(x)return x end
utf8={len=string.len}
Color={white="white"}
tweak_data={menu={small_font="fonts/font_small_shadow_mf",small_font_noshadow="fonts/font_small_noshadow_mf",small_font_size=14,pd2_small_font="fonts/font_small_mf",pd2_small_font_size=20}}
HUDChat={}
local received, layout_input, outlines=0,0,0
function HUDChat:_create_input_panel()
 self._input_panel=self._panel:add("input_panel",node({h=24,y=476}))
 self._input_panel:add("say",node({text="SAY:",font_size=20}))
 self._input_panel:add("input_text",node({font_size=20}))
end
function HUDChat:_layout_input_panel()layout_input=layout_input+1 end
function HUDChat:receive_message(name,message,color,icon)
 eq(icon,nil)
 received=received+1
 local line=node({text=name..": "..message,font_size=20})
 if message=="two rows" then line.lines=2 end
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
