-- Run from repository root: lua tests/armor_u2.lua
local path = arg and arg[0] or ""
ModPath = path:match("^(.*[/\\])tests[/\\]") or "./"
local function eq(a,b) assert(a==b,tostring(a).." ~= "..tostring(b)) end
local function near(a,b) assert(math.abs(a-b)<0.00001,tostring(a).." ~= "..tostring(b)) end
math.clamp=function(v,a,b) return math.max(a,math.min(b,v)) end
local skills={run_speed_multiplier=1.25,walk_speed_multiplier=1.25,crouch_speed_multiplier=1.25,passive_dodge_chance=0.15,run_dodge_chance=0.25,
	passive_armor_multiplier=1.25,armor_multiplier=1.5,armor_regen_timer_multiplier=0.85,stamina_multiplier=2,movement_speed_multiplier=1.5}
local team={regen_time_multiplier=0.75,passive_regen_time_multiplier=0.9,multiplier=1.5,passive_multiplier=1.3}
local armor_level=7
PlayerManager={upgrade_value=function(_,cat,k,default) return skills[k] or default end,team_upgrade_value=function(_,cat,k,default) return team[k] or default end,
	body_armor_value=function(_,cat,level,default) return tweak_data.upgrades.values.player.body_armor[cat][level or armor_level] or default end}
PlayerStandard={}
PlayerCarry={super=PlayerStandard}
managers={player=setmetatable({}, {__index=PlayerManager})}
Idstring=function(s) return s end
SystemInfo={platform=function() return "WIN32" end}
tweak_data={upgrades={values={player={body_armor={}},team={armor={},stamina={}},carry={}}},player={movement_state={standard={movement={speed={}}},stamina={}},damage={}},carry={types={heavy={move_speed_modifier=0.5}}}}
for _,file in ipairs({"tweak_values","playermanager","playerstandard","playercarry"}) do dofile(ModPath .. "hooks/armor/" .. file .. ".lua") end
local sent=0
local player=setmetatable({_state_data={},_tweak_data=tweak_data.player.movement_state.standard,
	_ext_movement={morale_boost=function() return {move_speed_bonus=1.2} end},
	_ext_network={send=function(_,msg,v) eq(msg,"action_change_speed");sent=sent+1 end},
	on_ladder=function() return false end}, {__index=PlayerStandard})
local pm=managers.player
near(player:_get_max_walk_speed(0),350*1.25*0.76*1.2)
local already=sent; player:_get_max_walk_speed(0); eq(sent,already)
player._running=true;near(player:_get_max_walk_speed(0),575*1.25*0.76*1.2)
player._state_data.ducking=true;near(player:_get_max_walk_speed(0),225*1.25)
player._state_data.in_steelsight=true;near(player:_get_max_walk_speed(0),185)
player._state_data={in_air=true};near(player:_get_max_walk_speed(0),185)
player._state_data={};player._running=false;armor_level=1;near(player:_get_max_walk_speed(0),350*1.25*1.2)
for level,penalty in ipairs({1,.96,.92,.88,.84,.8,.76}) do
	armor_level=level; near(pm:body_armor_movement_penalty(),penalty);eq(pm:body_armor_value("dodge"),0)
end
near(pm:skill_dodge_chance(true),1-(1-.15)*(1-.25))
near(pm:skill_dodge_chance(false,true,true),.15)
local rolls={}
math.rand=function() return table.remove(rolls,1) end
rolls={0.10,0.99};assert(pm:u2_roll_dodge(true));eq(#rolls,1)
rolls={0.20,0.20};assert(pm:u2_roll_dodge(true));eq(#rolls,0)
rolls={0.20,0.20};assert(not pm:u2_roll_dodge(false));eq(#rolls,1)
rolls={0.20,0.30};assert(not pm:u2_roll_dodge(true));eq(#rolls,0)
near(pm:body_armor_skill_multiplier(),1.25*1.5)
near(pm:body_armor_regen_multiplier(),.85*.75*.9)
near(pm:stamina_multiplier(),2*1.5*1.3)
eq(tweak_data.player.movement_state.stamina.STAMINA_INIT,20)
near(tweak_data.player.damage.REGENERATE_TIME,2.7)
near(tweak_data.player.damage.MIN_DAMAGE_INTERVAL,0.35)
player._tweak_data_name="heavy"
near(PlayerCarry._get_max_walk_speed(player,0),350*1.25*.76*1.2*.75)
print("PASS: old armor tiers, movement states, network speed deduplication, independent dodge rolls, skill multipliers, stamina, regeneration and carry speed")
