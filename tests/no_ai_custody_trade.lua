-- Execute actual pinned 250.1 GroupAIStateBase and TradeManager entrypoints.
-- From repository root: texlua tests/no_ai_custody_trade.lua PATH_TO_2501_LUA
local game=assert(arg[1],"250.1 Lua source path").."/"
local function noop()end
function alive(unit)return unit and unit.alive end
function class()local c={} c.__index=c return c end
Vector3=function()return {}end
mvector3={}
math.UP=1
function callback(self,object,method,...)
 local args={...}
 return function()return object[method](object,table.unpack(args))end
end
Network={is_server=function()return true end}
Application={editor=function()return false end,time=function()return 100 end}
Global={game_settings={single_player=false}}
game_state_machine={current_state=function()return {}end}
setup={has_queued_exec=function()return false end}
dofile(game.."lib/managers/group_ai_states/groupaistatebase.lua")
dofile(game.."lib/managers/trademanager.lua")
local state=setmetatable({_is_server=true,_player_criminals={},_ai_criminals={},_hostage_headcount=1,_converted_police={},_whisper_mode=false},GroupAIStateBase)
local callbacks,events={},{}
local trade=setmetatable({_criminals_to_respawn={{id="russian",respawn_penalty=0}},_hostage_remind_t=999,_trade_counter_tick=1,_pause_t=0,_trade_countdown=false,_hostage_trade_index=0},TradeManager)
managers={
 groupai={state=function()return state end},
 trade=trade,
 platform={presence=function()return "Playing" end},
 criminal={},
 criminals={character_data_by_name=function()return nil end},
 hud={},
 player={_is_all_in_custody=function()return false end},
 enemy={add_delayed_clbk=function(_,id,fn,t)assert(id);callbacks[id]={fn=fn,t=t}end,remove_delayed_clbk=function(_,id)callbacks[id]=nil end},
 network={session=function()return {send_to_peers_synched=function(_,event,...)events[#events+1]=event end}end}
}
tweak_data={player={damage={automatic_assault_ai_trade_time=10,automatic_assault_ai_trade_time_max=20}}}
state._ai_criminals.ai={status="ok",unit={alive=true}}
-- Confirm baseline would permit AI release and suppress the old failure.
assert(state:is_ai_trade_possible())
assert(not state:check_gameover_conditions())
local possible,instant=trade:get_possible_criminals()
assert(#possible==1 and possible[1]=="ai" and instant)
dofile("hooks/team_ai/groupaistatebase.lua")
dofile("hooks/team_ai/trademanager.lua")
assert(not state:is_ai_trade_possible())
assert(state:check_gameover_conditions() and callbacks._gameover_clbk.t==110)
assert(not trade:is_trade_allowed())
possible,instant=trade:get_possible_criminals()
assert(#possible==0 and not instant)
trade:update(1,1)
assert(not trade._auto_assault_ai_trade_criminal_name and not callbacks.TradeManager)
print("PASS native gameover starts with all players in custody, even with live bots and hostages")
-- No candidate during a previously scheduled manual trade. Use native
-- cancel_trade, including trade-index invalidation and peer cancel.
local cancelled=0
trade._send_cancel_trade=function()cancelled=cancelled+1 end
trade._hostage_trade_clbk="TradeManager"
trade:clbk_begin_hostage_trade()
assert(cancelled==1 and not trade._hostage_trade_clbk and not trade._trading_hostage)
trade._hostage_trade_clbk="TradeManager"
trade:clbk_begin_hostage_trade_dialog(1)
assert(cancelled==2 and not trade._hostage_trade_clbk)
print("PASS delayed normal trade cannot turn into a bot instant release")
-- A surviving player permits the unmodified manual negotiation and
-- native game-over logic, even with bots and hostages.
local human={alive=true,position=function()return {}end,rotation=function()return {}end}
state._player_criminals.player={status="ok",unit=human}
state._criminals={player={unit=human}}
trade._trade_countdown=true
assert(not state:is_ai_trade_possible())
assert(not state:check_gameover_conditions() and not callbacks._gameover_clbk)
assert(trade:is_trade_allowed())
possible,instant=trade:get_possible_criminals()
assert(#possible==1 and possible[1]=="player" and not instant)
trade:update(2,1)
assert(callbacks.TradeManager)
-- Exercise native clbk path; instrument only terminal effect.
local began=0
trade._send_begin_trade=function()end
trade.get_best_hostage=function()return {unit={}}end
trade.begin_hostage_trade=function(_,pos,rot,hostage,instant_trade)assert(hostage and not instant_trade);began=began+1 end
trade:clbk_begin_hostage_trade()
assert(began==1)
print("PASS manual human hostage release and ordinary countdown remain available")
-- Downed (not dead) human remains a native eligible candidate; dead
-- record is not, and game-over with no actual player remains native.
state._player_criminals.player.status="disabled"
assert(trade:is_trade_allowed())
state._player_criminals.player.status="dead"
assert(not trade:is_trade_allowed())
trade:clbk_begin_hostage_trade()
assert(began==1 and cancelled==3)
print("PASS disabled human and dead-human race preserve native candidate semantics")
-- The HUD must never advertise the removed rescue even when a stale peer
-- packet supplied its countdown. Ordinary player trading stays native.
Network.is_server=function()return false end
trade._trade_countdown=false
trade._auto_assault_ai_trade_t=5
trade._auto_assault_ai_trade_criminal_name="russian"
managers.criminals.local_character_name=function()return "russian" end
assert(not trade:get_auto_assault_ai_trade_time() and not trade:update_auto_assault_ai_trade(1,true))
Network.is_server=function()return true end
state._player_criminals.player.status="ok"
Global.game_settings.single_player=true
trade._criminals_to_respawn={{id="german",ai=true,respawn_penalty=0}}
trade._trade_countdown=true
trade._hostage_trade_clbk=nil
assert(trade:is_trade_allowed())
trade:update(3,1)
assert(callbacks.TradeManager)
print("PASS stale client AI-rescue HUD hidden; living human can still trade a bot in custody")
