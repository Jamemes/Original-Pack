-- Standalone U2 max-two-bots regression; run from repository root.
-- Minimal native mocks retain the same cap/character checks as Update 250.1.
function alive(unit) return unit and unit.alive end
function deep_clone(t)
 if type(t)~="table" then return t end
 local out={} for k,v in pairs(t) do out[k]=deep_clone(v) end return out
end
CriminalsManager={MAX_NR_TEAM_AI=3,MAX_NR_CRIMINALS=4}
function CriminalsManager:_reserve_loadout_for() return {primary="modern"} end
function CriminalsManager:get_loadout_for() return {primary="modern"} end
function CriminalsManager:character_by_name(name) return self.characters[name] end
function CriminalsManager:nr_AI_criminals()
 local n=0 for _,c in pairs(self.characters) do if c.data.ai then n=n+1 end end return n
end
function CriminalsManager:nr_taken_criminals()
 local n=0 for _,c in pairs(self.characters) do if c.taken then n=n+1 end end return n
end
local cm=setmetatable({characters={}},{__index=CriminalsManager})
managers={criminals=cm}
GroupAIStateBase={}
local nspawn=0
function GroupAIStateBase:spawn_one_teamAI(is_drop_in,name,pos,rotation,start)
 name=name or "bot"..(nspawn+1)
 if not cm.characters[name] and cm:nr_AI_criminals()>=cm.MAX_NR_TEAM_AI then return end
 nspawn=nspawn+1
 local unit={alive=true,pos=pos}
 cm.characters[name]={taken=true,data={ai=true},unit=unit}
 return unit
end
function GroupAIStateBase:fill_criminal_team_with_AI()
 while cm:nr_taken_criminals()<cm.MAX_NR_CRIMINALS and cm:nr_AI_criminals()<cm.MAX_NR_TEAM_AI do
  if not self:spawn_one_teamAI(false) then break end
 end
end
TradeManager={}
function TradeManager:replace_player_with_ai(player,ai,penalty)
 self.native_calls=(self.native_calls or 0)+1
 return {id=ai,penalty=penalty}
end
function TradeManager:remove_from_trade(player)
 self.removed=player
end
dofile("hooks/team_ai/criminalsmanager.lua")
dofile("hooks/team_ai/groupaistatebase.lua")
dofile("hooks/team_ai/trademanager.lua")
assert(CriminalsManager.MAX_NR_TEAM_AI==2)
assert(CriminalsManager.MAX_NR_CRIMINALS==4)
local state=setmetatable({},{__index=GroupAIStateBase})
local function human(name)
 cm.characters[name]={taken=true,data={ai=false},unit={alive=true}}
end
human("host")
state:fill_criminal_team_with_AI()
assert(cm:nr_AI_criminals()==2 and cm:nr_taken_criminals()==3)
assert(not state:spawn_one_teamAI(false))
assert(not state:spawn_one_teamAI(true,"departed_peer"))
assert(not state:spawn_one_teamAI(false,"host"))
assert(not state:spawn_one_teamAI(false,"bot1"))

-- A second human can occupy the fourth slot with no AI displacement.
human("peer1")
assert(cm:nr_taken_criminals()==4 and cm:nr_AI_criminals()==2)
cm.characters.peer1=nil
assert(not state:spawn_one_teamAI(true,"peer1"))
local trade=setmetatable({},{__index=TradeManager})
assert(not trade:replace_player_with_ai("peer1","peer1",8))
assert(trade.removed=="peer1" and not trade.native_calls)

-- Named reserved AI in custody must return, even while the AI cap is reached.
cm.characters.bot1.unit=nil
assert(state:spawn_one_teamAI(false,"bot1",{x=1}))
assert(cm:nr_AI_criminals()==2)
assert(trade:replace_player_with_ai("peer2","bot1",7).penalty==7)

-- Below cap, the original server/client peer replacement and loadout run normally.
cm.characters.bot2=nil
assert(trade:replace_player_with_ai("peer3","peer3",10).id=="peer3")
assert(state:spawn_one_teamAI(true,"peer3"))
assert(cm:nr_AI_criminals()==2)
assert(cm:_reserve_loadout_for("russian").primary=="wpn_fps_ass_akm_npc")

-- Four humans still fill all four crew slots; no extra mission bot.
cm.characters={}
for _,name in ipairs({"host","p2","p3","p4"}) do human(name) end
state:fill_criminal_team_with_AI()
assert(cm:nr_AI_criminals()==0)
assert(not state:spawn_one_teamAI(false,"mission_bot"))
print("PASS: max two AI, solo fill, human slots, peer drop, custody respawn and loadout")
