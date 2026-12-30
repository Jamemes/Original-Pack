-- Exercise the installed PlayerDamage:damage_bullet override, not just a
-- separate probability helper. Deterministic samples avoid flaky RNG tests.
local function eq(a,b) assert(a==b,tostring(a).." ~= "..tostring(b)) end
local function near(a,b) assert(math.abs(a-b)<1e-8,tostring(a).." ~= "..tostring(b)) end
local function noop() end
local function identity(_,_,v) return v end
local now, rolls, roll_count = 0, {}, 0
local passive, sprint = 0.15, 0.25
local function set_rolls(...)
	rolls={...}
	roll_count=0
end
math.rand=function()
	roll_count=roll_count+1
	local r=table.remove(rolls,1)
	assert(r~=nil,"unexpected dodge roll")
	return r
end
math.clamp=function(v,a,b) return math.max(a,math.min(b,v)) end
Application={digest_value=function(_,v,encode)
	if encode then return {value=v} end
	return v.value
end}
local function time_value(o)
	return type(o._next_allowed_dmg_t)=="table" and o._next_allowed_dmg_t.value or o._next_allowed_dmg_t
end
local timer={time=function() return now end}
PlayerManager={
	upgrade_value=function(_,cat,key,default)
		if cat=="player" and key=="passive_dodge_chance" then return passive end
		if cat=="player" and key=="run_dodge_chance" then return sprint end
		return default
	end,
	player_timer=function() return timer end,
	damage_reduction_skill_multiplier=function() return 1 end,
	damage_absorption=function() return 0 end,
	body_armor_value=function() return 1 end,
	check_damage_carry=noop,
	modify_value=identity,
	send_message=noop
}
PlayerDamage={_hit_direction=noop}
dofile("hooks/armor/playermanager.lua")
dofile("lib/units/beings/player/playerdamage.lua")
Vector3=function() return 1 end
mvector3={copy=function(x) return x end}
Message={OnPlayerDamage=1}
local movement={m_pos=function() return 0 end,m_head_pos=function() return 0 end,
	running=function(self) return self.is_running end,
	current_state=function() return {} end}
local unit={movement=function() return movement end,
	sound=function() return {play=noop} end,
	camera=function() return {play_shaker=noop} end}
local attacker={movement=function() return movement end,
	position=function() return 0 end,
	base=function() return {_tweak_table="cop"} end}
managers={
	player=setmetatable({}, {__index=PlayerManager}),
	mutators={modify_value=identity},
	modifiers={modify_value=identity},
	rumble={play=noop},
	achievment={set_script_data=noop}
}
tweak_data={gui={armor_damage_shake_base=1}}
local function new_player(armor)
	return setmetatable({
		_unit=unit,_mission_damage_blockers={},_dmg_interval=.35,
		_next_allowed_dmg_t=Application:digest_value(-100,true),_last_received_dmg=0,
		armor=armor,health=20,suppressed=true,listener_calls=0,
		_chk_can_take_dmg=function(self) return not self.blocked end,
		incapacitated=function() return false end,is_friendly_fire=function() return false end,
		copr_update_attack_data=noop,mutator_update_attack_data=noop,_check_chico_heal=noop,
		_send_damage_drama=noop,_hit_direction=noop,chk_queue_taunt_line=noop,
		_call_listeners=function(self) self.listener_calls=self.listener_calls+1 end,
		get_real_armor=function(self) return self.armor end,
		is_suppressed=function(self) return self.suppressed end,
		_calc_armor_damage=function(self,attack)
			local lost=math.min(self.armor,attack.damage)
			self.armor=self.armor-lost
			return lost
		end,
		_calc_health_damage=function(self,attack)
			local lost=math.min(self.health,attack.damage)
			self.health=self.health-lost
			return lost
		end,
		_bleed_out_damage=function(self,attack)
			self.bleedout_calls=(self.bleedout_calls or 0)+1
			self._last_received_dmg=attack.damage
			self._next_allowed_dmg_t=Application:digest_value(now+self._dmg_interval,true)
		end
	}, {__index=PlayerDamage})
end
local function shoot(p,damage,ignore_suppression,armor_piercing)
	p:damage_bullet({attacker_unit=attacker,damage=damage,col_ray={ray=1},
		ignore_suppression=ignore_suppression,armor_piercing=armor_piercing})
	eq(#rolls,0)
end
-- Every input gets the independent U2 roll before cooldown filtering.
local p=new_player(10)
set_rolls(.9);shoot(p,4);eq(p.armor,6);near(time_value(p),.35);eq(p._last_received_dmg,4)
now=.05;set_rolls(.10);shoot(p,4);eq(p.armor,6);eq(p.listener_calls,2);near(time_value(p),.35);eq(p._last_received_dmg,4)
now=.1;set_rolls(.9);shoot(p,4);eq(p.armor,6);near(time_value(p),.35)
-- Interval not refreshed by previously rolled dodge; at the exact deadline,
-- the same damage is eligible. Strict comparison: a slightly stronger hit
-- within an interval is not rejected merely by a modern +0.01 tolerance.
now=.35;set_rolls(.9);shoot(p,4);eq(p.armor,2);near(time_value(p),.7)
now=.4;set_rolls(.9);shoot(p,4.005);eq(p.armor,0);eq(p._last_received_dmg,2);eq(p.health,20)
-- Raw incoming 4.005 only removed 2 armor. Even a weaker bullet is eligible
-- if it exceeds that actual loss, rather than the raw previous amount.
now=.41;set_rolls(.9);shoot(p,3);eq(p.health,17);eq(p._last_received_dmg,3);near(time_value(p),.76)
-- Suppression rejection must not create or refresh an interval.
now=1;p.suppressed=false;set_rolls(.9);shoot(p,5);eq(p.health,17);near(time_value(p),.76);eq(p._last_received_dmg,3)
now=1.01;p.suppressed=true;set_rolls(.9);shoot(p,5);eq(p.health,12);near(time_value(p),1.36)
-- Preserve explicit native suppression bypass and AP compatibility.
now=2;p=new_player(2);p.suppressed=false;set_rolls(.9);shoot(p,5,true,true)
eq(p.armor,0);eq(p.health,17);eq(p._last_received_dmg,5)
-- Both sprint rolls, short-circuit on passive success; no additive roll.
now=3;p=new_player(10);movement.is_running=true
set_rolls(.10);shoot(p,4);eq(roll_count,1);eq(p.armor,10);near(time_value(p),-100)
set_rolls(.20,.24);shoot(p,4);eq(roll_count,2);eq(p.armor,10);near(time_value(p),-100)
set_rolls(.20,.26);shoot(p,4);eq(roll_count,2);eq(p.armor,6)
-- Bleedout keeps its own interval bookkeeping. Disabled damage stays disabled.
now=4;movement.is_running=false;p=new_player(0);p._bleed_out=true
set_rolls(.9);shoot(p,2);eq(p.bleedout_calls,1);near(time_value(p),4.35)
p.blocked=true;set_rolls();shoot(p,2);eq(roll_count,0);eq(p.bleedout_calls,1)
-- Numeric timestamp supports legacy and decoded data; invulnerability unchanged.
now=5;p=new_player(0);p._next_allowed_dmg_t=6;p._last_received_dmg=4
assert(p:_chk_dmg_too_soon(4));assert(not p:_chk_dmg_too_soon(4.005))
p._invulnerable=true;set_rolls(.9);shoot(p,5);eq(p.health,20);near(time_value(p),6)
print("PASS: U2 bullet entry point, independent rolls, actual damage interval, armor break, suppression, bleedout and modern safety gates")
