-- Run from the Original Pack mod root (Lua 5.4 / texlua).
local function read(path)
	local f = assert(io.open(path, "rb"))
	local data = f:read("*a")
	f:close()
	return data
end
local group = read("hooks/hud_u2/groupaistatebase.lua")
local central = read("hooks/hud_u2/hudsuspicion.lua")

local function eq(a,b,msg) assert(a==b,tostring(a).." != "..tostring(b).." "..(msg or "")) end
local count=0
local function check(name,f) f(); count=count+1; print("PASS "..name) end
math.clamp=function(v,a,b)return math.max(a,math.min(b,v))end
math.lerp=function(a,b,t)return a+(b-a)*t end
math.UP={x=0,y=0,z=1}
alive=function(o)return o and not o.dead end
mvector3={copy=function(v)return{x=v.x,y=v.y,z=v.z}end,
	set=function(a,b)a.x,a.y,a.z=b.x,b.y,b.z end,
	multiply=function(a,v)a.x,a.y,a.z=a.x*v,a.y*v,a.z*v end,
	add=function(a,b)a.x,a.y,a.z=a.x+b.x,a.y+b.y,a.z+b.z end}
local events={}
local waypoints,queue={},{}
local hud={_hud={waypoints=waypoints,stored_waypoints=queue},add_waypoint=function(self,id,data)
	if self.queued then queue[id]=data else waypoints[id]=data end
end,change_waypoint_icon=function(self,id,icon) assert(waypoints[id],id);waypoints[id].icon=icon end,
	change_waypoint_arrow_color=function(self,id,color) assert(waypoints[id],id);waypoints[id].color=color end,
	remove_waypoint=function(self,id)waypoints[id]=nil;queue[id]=nil end}
managers={hud=hud,network={session=function()return true end,send_to_peers_synched=function(self,rpc,observer,code)eq(rpc,"suspicion_hud"); events[#events+1]=code end}}
tweak_data={hud={suspicion_color="blue",detected_color="red"}}
GroupAIStateBase={all_AI_criminals=function() return {} end,
	_clear_character_criminal_suspicion_data=function(self,key)local entry=self._suspicion_hud_data[key]; if entry then managers.hud:remove_waypoint(entry.icon_id); if entry.icon_id2 then managers.hud:remove_waypoint(entry.icon_id2) end; self._suspicion_hud_data[key]=nil end end}
assert((loadstring or load)(group))()
local function instance(server)
	return setmetatable({_is_server=server,_ai_enabled=true,_whisper_mode=true,_t=0,_suspicion_hud_data={}}, {__index=GroupAIStateBase})
end
local function unit(key,head)
	local u={_key=key,loc={x=1,y=2,z=3},key=function(s)return s._key end,brain=function(s)return s._brain end,character_damage=function(s)return s._damage end,position=function(s)return s.loc end,movement=function(s)return s._move end}
	if head then u._move={m_head_pos=function()return head end} end
	return u
end
local a,b,camera,guard=unit(1),unit(2),unit(9),unit(8,{x=1,y=2,z=20})
check("U2 suspicious camera waypoint and direction parameters",function()
	local x=instance(true);x:on_criminal_suspicion_progress(a,camera,0.35)
	local w=waypoints.susp9;eq(w.icon,"wp_suspicious");eq(w.color,"blue");eq(w.radius,100);eq(w.state,"sneak_present");eq(w.position.z,31);eq(w.blend_mode,"add");eq(events[#events],1)
	x:on_criminal_suspicion_progress(b,camera,0.2);x:on_criminal_suspicion_progress(a,camera,true)
	eq(w.icon,"wp_detected");eq(w.color,"red");eq(events[#events],2)
	x:on_criminal_suspicion_progress(a,camera,false);eq(w.icon,"wp_suspicious");eq(events[#events],1)
	x:on_criminal_suspicion_progress(b,camera,false);eq(waypoints.susp9,nil);eq(events[#events],0)
end)
check("five-second detected life and old loud transition",function()
	local x=instance(true);x:on_criminal_suspicion_progress(a,guard,true);eq(waypoints.susp8.position.z,48)
	x._whisper_mode=false;x:_clear_criminal_suspicion_data();eq(waypoints.susp8.icon,"wp_detected")
	x._t=5;x:_upd_criminal_suspicion_progress();assert(waypoints.susp8)
	x._t=5.1;x:_upd_criminal_suspicion_progress();eq(waypoints.susp8,nil);eq(events[#events],0)
end)
check("blue marker immediately clears on loud transition",function()
	local x=instance(true);x:on_criminal_suspicion_progress(a,camera,0.6);x._whisper_mode=false
	x:_clear_criminal_suspicion_data();eq(waypoints.susp9,nil)
end)
check("modern call edges map only to old red mark without hazard overlay",function()
	local x=instance(true);x:on_criminal_suspicion_progress(nil,camera,"calling");eq(waypoints.susp9.icon,"wp_detected");eq(waypoints.susp29,nil)
	x._t=4;x:on_criminal_suspicion_progress(nil,camera,"calling");x._t=5.1;x:_upd_criminal_suspicion_progress();eq(waypoints.susp9,nil)
end)
check("network incoming status uses old states and avoids echo",function()
	local x=instance(false);local before=#events
	x:on_criminal_suspicion_progress(nil,camera,1);eq(waypoints.susp9.icon,"wp_suspicious")
	x:on_criminal_suspicion_progress(nil,camera,true);eq(waypoints.susp9.icon,"wp_detected");x._whisper_mode=false;x:_clear_criminal_suspicion_data()
	eq(waypoints.susp9.icon,"wp_detected")
	x:on_criminal_suspicion_progress(nil,camera,false);eq(waypoints.susp9,nil);eq(#events,before)
end)
check("queued HUD waypoint transitions are safe",function()
	local x=instance(true);hud.queued=true
	x:on_criminal_suspicion_progress(a,camera,0.2);eq(queue.susp9.icon,"wp_suspicious")
	x:on_criminal_suspicion_progress(a,camera,true);eq(queue.susp9.icon,"wp_detected");eq(queue.susp9.color,"red")
	x:on_criminal_suspicion_progress(a,camera,false);eq(queue.susp9,nil);hud.queued=false
end)
check("dead observers and manually hidden HUD are cleaned safely",function()
	local x=instance(true);x:on_criminal_suspicion_progress(a,camera,true);x._stealth_hud_disabled=true;x:_clear_criminal_suspicion_data();eq(waypoints.susp9,nil)
	x._stealth_hud_disabled=false;x:on_criminal_suspicion_progress(a,camera,true);camera.dead=true;x:_upd_criminal_suspicion_progress();eq(waypoints.susp9,nil);camera.dead=false
end)
Color=function(...)return{...}end
wait=function(t) end
over=function(duration,fn)fn(1)end
local function node(children)
	local n={children=children or {},opacity=0,scale=1}
	n.child=function(s,key)return assert(s.children[key],key)end
	n.stop=function()end
	n.animate=function(s,fn,owner)
		if owner then local co=coroutine.create(fn);assert(coroutine.resume(co,s,owner));s.co=co;return{stop=function()end}end
		fn(s)
	end
	n.alpha=function(s)return s.opacity end;n.set_alpha=function(s,a)s.opacity=a end
	n.font_scale=function(s)return s.scale end;n.set_font_scale=function(s,f)s.scale=f end
	n.set_color=function(s,c)s.color=c end
	n.set_visible=function(s,v)s.visible=v end
	return n
end
HUDSuspicion={show=function(self)self:animate_eye();self._suspicion_panel:set_visible(true)end,
	hide=function(self)self._eye_animation=nil;self._suspicion_value=0;self._discovered=nil;self._back_to_stealth=nil;self._suspicion_panel:set_visible(false)end,
	discovered=function(self)self._discovered=true end,
	back_to_stealth=function(self)self._back_to_stealth=true;if not self._eye_animation then self:hide() end end}
assert((loadstring or load)(central))()
local function meter()
	local exclam,eye,bg=node(),node(),node()
	local misc=node({hud_stealth_exclam=exclam,hud_stealth_eye=eye,hud_stealthmeter_bg=bg})
	local panel=node({suspicion_left=node(),suspicion_right=node(),suspicion_detected=node(),misc_panel=misc})
	return setmetatable({_suspicion_panel=panel,_sound_source={post_event=function()end}}, {__index=HUDSuspicion})
end
local function tick(m,n,dt)
	for i=1,n do local co=m._suspicion_panel.co;if co and coroutine.status(co)~="dead" then local ok,err=coroutine.resume(co,dt);assert(ok,err)end end
end
check("partial suspicion does not expire from newer idle timer",function()
	local m=meter();m:feed_value(0.4);tick(m,80,0.1);eq(m._suspicion_value,0.4);eq(m._suspicion_panel.visible,true)
	m:back_to_stealth();tick(m,25,0.1);eq(m._suspicion_panel.visible,false)
end)
check("central discovered animation persists for original four seconds",function()
	local m=meter();m:feed_value(1);m:discovered();tick(m,38,0.1);assert(m._suspicion_panel.visible);tick(m,6,0.1);eq(m._suspicion_panel.visible,false)
end)
print(count.." HUD regression checks passed")
