-- Regression for restored Update 2 sprint alert, using 250.1 entrypoint
-- bodies pinned at f5715bdb25303d18d08fe1d1a5e0f0d8b959fde6.
-- Run from repository root: texlua tests/sprint_alert_u2.lua
local function eq(a,b) assert(a==b,tostring(a).." ~= "..tostring(b)) end
function Vector3(x,y,z) return {x=x or 0,y=y or 0,z=z or 0} end
mvector3={}
function mvector3.copy(v)return Vector3(v.x,v.y,v.z)end
function mvector3.set(v,w)v.x,v.y,v.z=w.x,w.y,w.z end
function mvector3.set_z(v,z)v.z=z end
function mvector3.distance_sq(v,w)return (v.x-w.x)^2+(v.y-w.y)^2+(v.z-w.z)^2 end
function mvector3.distance(v,w)return math.sqrt(mvector3.distance_sq(v,w))end
function mvector3.length(v)return math.sqrt(mvector3.distance_sq(v,Vector3()))end
function math.clamp(x,a,b)return math.min(b,math.max(a,x))end
function math.lerp(a,b,t)return a+(b-a)*t end
function alive(v)return v~=nil end
function callback(...) return function()end end
function clone(t)local o={} for k,v in pairs(t)do o[k]=v end return o end
TimerManager={game=function()return{time=function()return 1 end}end}
AIAttentionObject={REACT_SURPRISED=3}
local hot,packet_count,alerts,client_packet=false,0,{},nil
local mvec3_dis_sq=mvector3.distance_sq
local groupai
managers={
 groupai={state=function()return groupai end},
 menu={is_pc_controller=function()return true end},
 navigation={check_access=function(_,listener,filter)return listener==filter end},
 slot={get_mask=function(_,name)eq(name,"AI_visibility");return name end},
 network={send_to_host=function(_,...) client_packet={...} end}
}
World={raycast=function(_,kind,from,to,mask,slots,ray_type,vision,report)
 eq(kind,"ray");eq(mask,"slot_mask");eq(slots,"AI_visibility");eq(ray_type,"ray_type");eq(vision,"ai_vision");eq(report,"report")
 return from.blocked and true or nil
end}
tweak_data={network={player_tick_rate=30}}
PlayerStandard={MOVEMENT_DEADZONE=.1,enter=function(self,sd,ed)
 self._state_data=sd;self._last_sent_pos=Vector3();self._last_sent_pos_t=0;self._moving=false
end}
function PlayerStandard:_update_network_position(t, dt, cur_pos, pos_new)
	local sync_dist_sq = math.floor(mvector3.distance_sq(self._last_sent_pos, cur_pos))

	if sync_dist_sq == 0 then
		self._last_sent_pos_t = t
	elseif not self._last_sent_pos_t or t - self._last_sent_pos_t > 1 / tweak_data.network.player_tick_rate then
		local move_speed = math.clamp(mvector3.length(self._stick_move), 0, 1)

		if move_speed < PlayerStandard.MOVEMENT_DEADZONE then
			move_speed = 1
		end

		if managers.menu:is_pc_controller() then
			move_speed = 1
		end

		self._ext_network:send("player_action_walk_nav_point", cur_pos, move_speed)

		self._last_sent_pos_t = t

		mvector3.set(self._last_sent_pos, cur_pos)
	end
end
GroupAIStateBase={enemy_weapons_hot=function()return hot end,get_unit_type_filter=function(_,n)eq(n,"civilians_enemies");return 77 end,
 analyse_giveaway=function()return "footstep" end,criminal_spotted=function(self,unit)self.spotted=unit end}
function GroupAIStateBase:propagate_alert(alert_data)
	local alert_type = alert_data[1]
	local alert_epicenter = alert_data[2]
	local alert_radius = alert_data[3]
	local alert_filter = alert_data[4]
	local alert_aggressor_unit = alert_data[5]
	local alert_head_pos = alert_data[6]

	if not self._is_server then
		alert_head_pos = alert_head_pos or Vector3()

		managers.network:send_to_host("propagate_alert", alert_type, alert_epicenter, alert_radius, alert_filter, alert_aggressor_unit, alert_head_pos)

		return
	end

	local listeners_by_type = self._alert_listeners[alert_type]

	if not listeners_by_type then
		return
	end

	local proximity_chk_func

	if alert_epicenter then
		local alert_rad_sq = alert_radius * alert_radius

		function proximity_chk_func(listener_pos)
			return mvec3_dis_sq(alert_epicenter, listener_pos) < alert_rad_sq
		end
	else
		function proximity_chk_func()
			return true
		end
	end

	local clbks
	local nav_manager = managers.navigation
	local access_func = nav_manager.check_access

	for filter_str, listeners_by_type_and_filter in pairs(listeners_by_type) do
		local key, test_listener = next(listeners_by_type_and_filter, nil)

		if access_func(nav_manager, test_listener.filter, alert_filter, nil) then
			for id, listener in pairs(listeners_by_type_and_filter) do
				if proximity_chk_func(listener.m_pos) then
					clbks = clbks or {}

					table.insert(clbks, listener.clbk)
				end
			end
		end
	end

	if clbks then
		for _, clbk in ipairs(clbks) do
			clbk(alert_data)
		end
	end
end
CopLogicBase={
 _chk_alert_obstructed=function(_,a)
  if a[1]=="footstep" then error("250.1 static footstep branch references unavailable data") end
  return "native"
 end,
 is_alert_aggressive=function(t)return t=="footstep" end,
 identify_attention_obj_instant=function(data,key)data.identified=key;return {reaction=3,criminal_record=true},true end,
 add_delayed_clbk=function(my_data)my_data.queued=true end
}
CopLogicIdle={}
CivilianLogicIdle={}
function CopLogicIdle.on_alert(data, alert_data)
	local alert_type = alert_data[1]
	local alert_unit = alert_data[5]

	if CopLogicBase._chk_alert_obstructed(data.unit:movement():m_head_pos(), alert_data) then
		return
	end

	local was_cool = data.cool

	if CopLogicBase.is_alert_aggressive(alert_type) then
		data.unit:movement():set_cool(false, managers.groupai:state().analyse_giveaway(data.unit:base()._tweak_table, alert_data[5], alert_data))
	end

	if alert_unit and alive(alert_unit) and alert_unit:in_slot(data.enemy_slotmask) then
		local att_obj_data, is_new = CopLogicBase.identify_attention_obj_instant(data, alert_unit:key())

		if not att_obj_data then
			return
		end

		if alert_type == "bullet" or alert_type == "aggression" or alert_type == "explosion" then
			att_obj_data.alert_t = TimerManager:game():time()
		end

		local action_data

		if is_new and (not data.char_tweak.allowed_poses or data.char_tweak.allowed_poses.stand) and att_obj_data.reaction >= AIAttentionObject.REACT_SURPRISED and data.unit:anim_data().idle and not data.unit:movement():chk_action_forbidden("walk") then
			action_data = {
				body_part = 1,
				type = "act",
				variant = "surprised"
			}

			data.unit:brain():action_request(action_data)
		end

		if not action_data and alert_type == "bullet" and data.logic.should_duck_on_alert(data, alert_data) then
			action_data = CopLogicAttack._chk_request_action_crouch(data)
		end

		if att_obj_data.criminal_record then
			managers.groupai:state():criminal_spotted(alert_unit)

			if alert_type == "bullet" or alert_type == "aggression" or alert_type == "explosion" then
				managers.groupai:state():report_aggression(alert_unit)
			end
		end
	elseif was_cool and (alert_type == "footstep" or alert_type == "bullet" or alert_type == "aggression" or alert_type == "explosion" or alert_type == "vo_cbt" or alert_type == "vo_intimidate" or alert_type == "vo_distress") then
		local attention_obj = alert_unit and alert_unit:brain() and alert_unit:brain()._logic_data.attention_obj

		if attention_obj then
			local att_obj_data, is_new = CopLogicBase.identify_attention_obj_instant(data, attention_obj.u_key)
		end
	end
end
function CivilianLogicIdle.on_alert(data, alert_data)
	if data.is_tied and data.unit:anim_data().stand then
		if TimerManager:game():time() - data.internal_data.state_enter_t > 3 then
			data.unit:brain():on_hostage_move_interaction(nil, "stay")
		end

		return
	end

	local my_listen_pos = data.unit:movement():m_head_pos()
	local groupai_state = managers.groupai:state()

	if CopLogicBase._chk_alert_obstructed(my_listen_pos, alert_data) then
		return
	end

	local my_data = data.internal_data
	local alert_epicenter = alert_data[2]

	if CopLogicBase.is_alert_aggressive(alert_data[1]) and not data.unit:base().unintimidateable then
		if not data.unit:movement():cool() then
			local aggressor = alert_data[5]

			if aggressor and aggressor:base() then
				local is_intimidation

				if aggressor:base().is_local_player then
					if managers.player:has_category_upgrade("player", "civ_calming_alerts") then
						is_intimidation = true
					end
				elseif aggressor:base().is_husk_player and aggressor:base():upgrade_value("player", "civ_calming_alerts") then
					is_intimidation = true
				end

				if is_intimidation then
					if not data.brain:interaction_voice() then
						data.unit:brain():on_intimidated(1, aggressor)
					end

					return
				end
			end
		end

		data.unit:movement():set_cool(false, groupai_state.analyse_giveaway(data.unit:base()._tweak_table, alert_data[5], alert_data))
		data.unit:movement():set_stance(data.is_tied and "cbt" or "hos")
	end

	if alert_data[5] then
		local att_obj_data, is_new = CopLogicBase.identify_attention_obj_instant(data, alert_data[5]:key())
	end

	if my_data == data.internal_data and not data.char_tweak.ignores_aggression then
		local my_dis = alert_epicenter and mvector3.distance(my_listen_pos, alert_epicenter) or 3000
		local alert_delay = math.lerp(1, 4, math.min(1, my_dis / 2000)) * math.random()

		if not my_data.delayed_alert_id then
			my_data.delayed_alert_id = "alert" .. tostring(data.key)

			CopLogicBase.add_delayed_clbk(my_data, my_data.delayed_alert_id, callback(CivilianLogicIdle, CivilianLogicIdle, "_delayed_alert_clbk", {
				data = data,
				alert_data = clone(alert_data)
			}), TimerManager:game():time() + alert_delay)
		end
	end
end
-- Load actual wired mod files; the other existing hook is not under test.
local real_dofile=dofile
ModPath=""
dofile=function(p)
 if p=="hooks/visibility/interaction.lua" then return end
 real_dofile(p)
end
dofile("hooks/armor/init_playerstandard.lua")
dofile("hooks/detection/coplogicbase.lua")
dofile=real_dofile
local player_unit={key=function()return 123 end,in_slot=function()return true end}
local function actor(kind,pos,filter)
 local data={key=kind,cool=true,enemy_slotmask=1,char_tweak={},internal_data={}}
 local movement={m_head_pos=function()return pos end,
  set_cool=function(_,value,giveaway)eq(giveaway,"footstep");data.cool=value end,
  cool=function()return data.cool end,set_stance=function(_,v)data.stance=v end,chk_action_forbidden=function()return false end}
 data.unit={movement=function()return movement end,base=function()return{_tweak_table=kind}end,
  anim_data=function()return{idle=true}end,brain=function()return{action_request=function(_,a)data.action=a end}end}
 local logic=kind=="civ" and CivilianLogicIdle or CopLogicIdle
 local listener={m_pos=pos,filter=filter or 77,clbk=function(a)logic.on_alert(data,a)end}
 return data,listener
end
local function reset()
 hot=false;packet_count=0;alerts={};client_packet=nil
 groupai=setmetatable({_is_server=true,_alert_listeners={footstep={filter77={},filter99={}}}},{__index=GroupAIStateBase})
 local native=groupai.propagate_alert
 groupai.propagate_alert=function(self,a)alerts[#alerts+1]=a;return native(self,a)end
end
local function register(kind,pos,filter)
 local d,l=actor(kind,pos,filter)
 groupai._alert_listeners.footstep[filter==99 and "filter99" or "filter77"][kind]=l
 return d
end
local function make_player(maskoff)
 -- PlayerMaskOff inherits this movement entrypoint; no separate alert loop.
 local cls=maskoff and setmetatable({},{__index=PlayerStandard}) or PlayerStandard
 local p=setmetatable({_unit=player_unit,_ext_network={send=function(_,rpc)eq(rpc,"player_action_walk_nav_point");packet_count=packet_count+1 end},
  _running=true,_move_dir=Vector3(1),_stick_move=Vector3(1)},{__index=cls})
 p:enter({ducking=false},nil);p._moving=true
 return p
end
local function frame(p,t,x,newpos)
 local position=Vector3(x)
 p:_update_network_position(t,.05,position,newpos==false and nil or position)
end
local function sprint(p)
 for i=1,6 do frame(p,i*.05,i*25)end
 eq(#alerts,0) -- old strictly greater than 150, despite six modern RPCs.
 frame(p,.35,151)
end
reset()
local guard=register("guard",Vector3(151,0,150))
local civilian=register("civ",Vector3(151,100,150))
local wall=Vector3(151,40,150);wall.blocked=true
local blocked=register("guard_wall",wall)
local far=register("guard_far",Vector3(601,0,150))
local other=register("guard_other",Vector3(151,0,150),99)
local p=make_player(false)
sprint(p)
eq(#alerts,1);eq(packet_count,7)
eq(alerts[1][1],"footstep");eq(alerts[1][2].x,151);eq(alerts[1][2].z,150)
eq(alerts[1][3],450);eq(alerts[1][4],77);eq(alerts[1][5],player_unit)
eq(guard.cool,false);eq(guard.identified,123);eq(guard.action.variant,"surprised");eq(groupai.spotted,player_unit)
eq(civilian.cool,false);eq(civilian.identified,123);eq(civilian.stance,"hos");eq(civilian.internal_data.queued,true)
eq(blocked.cool,true);eq(far.cool,true);eq(other.cool,true)
eq(CopLogicBase._chk_alert_obstructed(Vector3(),{"bullet"}),"native")
eq(CopLogicBase._chk_alert_obstructed(Vector3(),{"footstep"}),false)
print("PASS: legacy sprint cadence, radius, immediate civilian/guard recognition, wall and range filtering, native movement packets")
-- Native propagation expects a nonempty listener bucket for every tested filter.
local function empty_listeners()
 register("guard",Vector3(151,0,150))
 register("guard_other",Vector3(151,0,150),99)
end
reset();empty_listeners();p=make_player(true);p._move_dir=Vector3(.5)
sprint(p);eq(alerts[1][3],225)
print("PASS: inherited mask-off movement and analog-input radius")
for _,mode in ipairs({"walk","crouch","hot","no_input"})do
 reset();empty_listeners();p=make_player(false)
 if mode=="walk" then p._running=false elseif mode=="crouch" then p._state_data.ducking=true elseif mode=="hot" then hot=true else p._move_dir=nil end
 sprint(p);eq(#alerts,0);eq(packet_count,7)
end
reset();empty_listeners();p=make_player(false);frame(p,.1,10);frame(p,1.6,25);eq(#alerts,0);frame(p,1.61,26);eq(#alerts,1)
-- Stop branch uses >20 with no pos_new, regardless of elapsed time.
reset();empty_listeners();p=make_player(false);frame(p,.1,10)
p:_update_network_position(.2,.05,Vector3(21),nil);eq(#alerts,1)
-- Walking still advances the classic anchor; changing to sprint does not
-- accumulate stale walking distance.
reset();empty_listeners();p=make_player(false);p._running=false;frame(p,.1,151);p._running=true;frame(p,.2,180);eq(#alerts,0);frame(p,.3,302);eq(#alerts,1)
-- On state enter, stale anchor must not emit a phantom sprint alert.
p:enter({ducking=false});p._moving=true;frame(p,.1,10);eq(#alerts,1)
print("PASS: crouch/walk/loud/no-input gates, low-distance time threshold, state reentry")
reset();empty_listeners();p=make_player(false);groupai._is_server=false
sprint(p)
eq(client_packet[1],"propagate_alert");eq(client_packet[2],"footstep")
eq(client_packet[3].x,151);eq(client_packet[3].z,150);eq(client_packet[4],450);eq(client_packet[5],77);eq(client_packet[6],player_unit)
eq(mvector3.length(client_packet[7]),0)
print("PASS: modern client-to-host propagation retained")
