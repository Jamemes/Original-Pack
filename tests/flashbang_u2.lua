-- Standalone regression of U2 flash timing, native update/dispatch and effect.
local function vector(x,y,z)
    return setmetatable({x=x or 0,y=y or 0,z=z or 0},{__add=function(a,b) return vector(a.x+b.x,a.y+b.y,a.z+b.z) end})
end
Vector3=vector
Idstring=function(x)return x end
alive=function(x)return x~=nil end
math.clamp=function(x,a,b)return math.max(a,math.min(x,b))end
callback=function()return function()end end
mvector3={lerp=function(dst,a,b,m)dst.x=a.x+(b.x-a.x)*m end}
local sounds, effects, alert, hits, hidden, network = {}, {}, 0, {}, {}, true
local src={set_position=function()end,post_event=function(_,ev) table.insert(sounds,ev)end}
SoundDevice={create_source=function()return src end}
World={effect_manager=function()return {spawn=function(_,p)table.insert(effects,p)end}end}
Network={is_server=function()return network end}
local user_color="default"
local ray=0.8
EnvironmentControllerManager={
    test_line_of_sight=function(_,p,a,b,c) assert(p.z==150 and a==200 and b==1000 and c==3000);return ray end,
    set_flashbang=function(self) self.native_flash=true end,
    set_post_composite=function(self)self:_handle_screenflash(0.7,0.1,0.2)end,
    _handle_screenflash=function(self,flash,hit,blur) self.screenflash={flash,hit,blur}end
}
local env=setmetatable({_current_flashbang=0,_current_flashbang_flash=0},{__index=EnvironmentControllerManager})
managers={environment_controller=env, user={get_setting=function(_,k)assert(k=="accessibility_screenflash_color");return user_color end},
    player={player_unit=function()return {character_damage=function()return {on_flashbanged=function(_, intensity,skip)table.insert(hits,{intensity,skip})end}end}end},
    groupai={state=function()return {propagate_alert=function(_,p)assert(p[1]=="aggression" and p[3]==10000);alert=alert+1 end,get_unit_type_filter=function()return 3 end}end}}
dofile("hooks/flashbang_u2/environmentcontrollermanager.lua")

GroupAITweakData={init=function(self)self.flash_grenade={timer=3};self.smoke_and_flash_grenade_timeout={15,20}end}
Hooks={PostHook=function(_,cls,name,id,fn)local old=cls[name];cls[name]=function(self,...)old(self,...);fn(self,...)end end}
dofile("hooks/flashbang_u2/groupaitweakdata.lua")
local tweak=setmetatable({},{__index=GroupAITweakData});tweak:init()
assert(tweak.flash_grenade.timer==0 and tweak.flash_grenade.range==1000 and tweak.flash_grenade_lifetime==7.5)
assert(tweak.smoke_and_flash_grenade_timeout[1]==10 and tweak.smoke_and_flash_grenade_timeout[2]==40)

local order={}
GroupAIStateBesiege={
    _chk_group_use_smoke_grenade=function()table.insert(order,"smoke");return true end,
    _chk_group_use_flash_grenade=function(self,group,task) table.insert(order,"flash");return self.can_flash end
}
dofile("hooks/flashbang_u2/groupaistatebesiege.lua")
local state=setmetatable({_tweak_data={_u2_legacy_waves=true},can_flash=true},{__index=GroupAIStateBesiege})
assert(state:_chk_group_use_smoke_grenade({}, {use_smoke=true}));assert(table.concat(order,",")=="flash")
order={};state.can_flash=false;state:_chk_group_use_smoke_grenade({}, {use_smoke=true});assert(table.concat(order,",")=="flash,smoke")
order={};state._tweak_data._u2_legacy_waves=false;state:_chk_group_use_smoke_grenade({}, {use_smoke=true});assert(table.concat(order,",")=="smoke")

QuickFlashGrenade={
    States={{"_state_launched",0.5},{"_state_bounced",0.5},{"_state_armed",0},{"_state_detonated"}},
    _state_launched=function()table.insert(sounds,"launch")end,
    _chk_dazzle_local_player=function(self,pos,range,ignore)assert(range==1000 and ignore[1]==self._unit);return self.affected,true,nil,250 end,
    _handle_hiding_and_destroying=function(self,destroy,delay)self._destroyed=true;table.insert(hidden,{destroy,delay})end,
}
local VALUE_FUNC, VALUE_TIME = 1, 2
function QuickFlashGrenade:update(unit, t, dt)
	if self._destroyed then
		return
	end

	if self._timer then
		self._timer = self._timer - dt

		if self._timer <= 0 then
			self._state = self._state + 1

			local state = QuickFlashGrenade.States[self._state]

			if state then
				self[state[VALUE_FUNC]](self)

				self._timer = state[VALUE_TIME]
			else
				self._timer = nil
			end
		end
	end

	if self._beep_t then
		self._beep_t = self._beep_t - dt

		if self._beep_t < 0 then
			self:_beep()
		end
	end

	if alive(self._light) then
		self._light_multiplier = math.clamp(self._light_multiplier - dt * self._beep_fade_speed, 0, 1)

		self._light:set_multiplier(self._light_multiplier)
		self._light:set_far_range(self._light_range * self._light_multiplier)
	end
end


dofile("hooks/flashbang_u2/quickflashgrenade.lua")
local unit={position=function()return vector()end,sound_source=function()return src end,damage=function()return {run_sequence_simple=function(_,seq)assert(seq=="detonate")end}end}
local grenade=setmetatable({_state=0,_timer=0,_shoot_position=vector(),_unit=unit,affected=true},{__index=QuickFlashGrenade})
grenade:update(unit,0,0)
assert(#sounds==1 and sounds[1]=="launch")
grenade:update(unit,0.5,0.5)
assert(#sounds==2 and sounds[2]=="grenade_gas_bounce" and #hits==0)
grenade:update(unit,1,0.5)
assert(#sounds==3 and sounds[3]=="flashbang_explosion" and #hits==1 and hits[1][1]==0.75 and hits[1][2])
assert(#hidden==1 and hidden[1][2]==7.5 and alert==1 and grenade._destroyed)
assert(env._flashbang_duration==1 and env._current_flashbang==0.8 and #effects==1)
env:u2_set_police_flashbang(vector());assert(env._current_flashbang==1.5 and env._current_flashbang_flash==1.5)
env:set_post_composite();assert(env._u2_police_flash_lut==0.7 and env.screenflash[1]==0)
user_color="custom";env:set_post_composite();assert(env._u2_police_flash_lut==nil and env.screenflash[1]==0.7)
env:set_flashbang(vector());assert(env.native_flash and not env._u2_police_flash_active)
network=false;grenade._destroyed=false;grenade.affected=false
grenade:_state_detonated();assert(#hits==1 and alert==1 and #hidden==2)
print("PASS U2 flash priority, native flight states, omitted armed countdown, old range/tinnitus/accumulation, accessibility and client handling")
