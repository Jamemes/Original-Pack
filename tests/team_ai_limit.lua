-- Standalone U2 original roster, max-two-bots, callout and trade regression.
-- Run from repository root; use native 250.1 method signatures.
function alive(unit) return unit and unit.alive end
function deep_clone(t)
 if type(t)~="table" then return t end
 local out={} for k,v in pairs(t) do out[k]=deep_clone(v) end return out
end
local posthooks, hooks = {}, {}
Hooks = {}
function Hooks:PostHook(cls, method, id, fn) posthooks[id] = fn end
function Hooks:Add(event, id, fn) hooks[id] = fn end
CriminalsManager={MAX_NR_TEAM_AI=3,MAX_NR_CRIMINALS=4}
function CriminalsManager:_reserve_loadout_for() return {primary="modern"} end
function CriminalsManager:get_loadout_for() return {primary="modern"} end
function CriminalsManager:character_by_name(name) return self.characters[name] end
function CriminalsManager:is_character_as_AI_level_blocked(name) return self.blocked[name] end
function CriminalsManager:nr_AI_criminals()
 local n=0 for _,c in pairs(self.characters) do if c.taken and c.data.ai then n=n+1 end end return n
end
function CriminalsManager:nr_taken_criminals()
 local n=0 for _,c in pairs(self.characters) do if c.taken then n=n+1 end end return n
end
local cm=setmetatable({characters={},blocked={}},{__index=CriminalsManager})
local names={"russian","german","spanish","american","old_hoxton","jowi","sokol","jacket"}
local function reset()
 cm.characters={}; cm._characters={}; cm.blocked={}
 for _,name in ipairs(names) do
  local c={name=name,taken=false,data={},static_data={ssuffix=name=="american" and "l" or "a",voice="native"}}
  cm.characters[name]=c; cm._characters[#cm._characters+1]=c
 end
end
reset()
local preferred = {"jowi","old_hoxton","german","american","russian","spanish"}
local first_stage=true
managers={criminals=cm,blackmarket={preferred_henchmen=function() return preferred end},job={
 on_first_stage=function() return first_stage end, interupt_stage=function() return false end
}}
Global={}
GroupAIStateBase={}
local nspawn=0
function GroupAIStateBase:spawn_one_teamAI(is_drop_in,name,pos,rotation,start)
 assert(name and cm.characters[name])
 nspawn=nspawn+1
 local unit={alive=true,pos=pos}
 local c=cm.characters[name]
 c.taken=true;c.data.ai=true;c.unit=unit
 return unit
end
function GroupAIStateBase:fill_criminal_team_with_AI()
 while cm:nr_taken_criminals()<cm.MAX_NR_CRIMINALS and cm:nr_AI_criminals()<cm.MAX_NR_TEAM_AI do
  local name=cm:get_team_ai_character(cm:nr_AI_criminals()+1)
  if not self:spawn_one_teamAI(false,name) then break end
 end
end
TradeManager={}
function TradeManager:replace_player_with_ai(player,ai,penalty)
 self.native_calls=(self.native_calls or 0)+1
 return {id=ai,penalty=penalty}
end
function TradeManager:remove_from_trade(player) self.removed=player end
dofile("hooks/team_ai/criminalsmanager.lua")
dofile("hooks/team_ai/groupaistatebase.lua")
dofile("hooks/team_ai/trademanager.lua")
assert(CriminalsManager.MAX_NR_TEAM_AI==2)
assert(CriminalsManager.MAX_NR_CRIMINALS==4)
posthooks["Update2.OriginalHoxtonCallouts"](cm)
assert(cm.characters.american.static_data.ssuffix=="d")
assert(cm.characters.american.static_data.voice=="native")
assert(cm.characters.old_hoxton.static_data.ssuffix=="a")
assert("f21"..cm.characters.american.static_data.ssuffix.."_sin"=="f21d_sin")
local state=setmetatable({},{__index=GroupAIStateBase})
local function human(name)
 local c=cm.characters[name];c.taken=true;c.data.ai=false;c.unit={alive=true}
end
human("old_hoxton")
assert(cm:get_team_ai_character(1)=="german")
state:fill_criminal_team_with_AI()
assert(cm.characters.german.data.ai and cm.characters.american.data.ai)
assert(cm:nr_AI_criminals()==2 and cm:nr_taken_criminals()==3)
assert(not state:spawn_one_teamAI(false))
assert(not state:spawn_one_teamAI(true,"jowi"))
assert(not state:spawn_one_teamAI(false,"old_hoxton"))
assert(not state:spawn_one_teamAI(false,"german"))
human("jacket")
assert(cm:nr_taken_criminals()==4 and cm:nr_AI_criminals()==2)
cm.characters.jacket.taken=false
assert(not state:spawn_one_teamAI(true,"jacket"))
local trade=setmetatable({},{__index=TradeManager})
assert(not trade:replace_player_with_ai("jacket","jacket",8))
assert(trade.removed=="jacket" and not trade.native_calls)
cm.characters.german.unit=nil
assert(state:spawn_one_teamAI(false,"german",{x=1}))
assert(cm:nr_AI_criminals()==2)
assert(trade:replace_player_with_ai("german","german",7).penalty==7)
cm.characters.american.taken=false;cm.characters.american.data.ai=false
assert(not trade:replace_player_with_ai("jowi","jowi",10))
assert(not state:spawn_one_teamAI(true,"jowi"))
assert(state:spawn_one_teamAI(true,"american"))
assert(cm:nr_AI_criminals()==2)

-- Later human IDs in a saved roster never become AI on a new stage.
reset()
first_stage=false
Global.team_ai={"old_hoxton","spanish"}
cm.blocked.spanish=true
assert(cm:get_team_ai_character(1)=="german")
human("german")
assert(cm:get_team_ai_character(2)=="american")
assert(cm:_reserve_loadout_for("russian").primary=="wpn_fps_ass_akm_npc")
reset()
for _,name in ipairs({"russian","german","spanish","american"}) do human(name) end
assert(not cm:u2_free_ai_character())
assert(not state:spawn_one_teamAI(false))
assert(not state:spawn_one_teamAI(false,"jowi"))
assert(cm:nr_AI_criminals()==0)

-- The same locale hook as the real game reuses native Hoxton labels while
-- leaving the real modern old_hoxton key intact.
Idstring=function(x) return {key=function() return x end} end
local lang="english"
SystemInfo={language=function() return Idstring(lang) end}
dofile("hooks/visibility/localization.lua")
local localization={strings={menu_old_hoxton="Native localized"}}
function localization:text(id) return self.strings[id] end
function localization:add_localized_strings(strings)
 for k,v in pairs(strings) do self.strings[k]=v end
end
local loc=hooks["Update2.OriginalHoxtonName"]
loc(localization)
assert(localization.strings.menu_american=="Hoxton")
assert(localization.strings.bm_msk_hoxton=="Hoxton")
assert(localization.strings.menu_old_hoxton=="Native localized")
lang="russian";loc(localization)
assert(localization.strings.menu_american=="Хокстон")
lang="french";loc(localization)
assert(localization.strings.menu_american=="Native localized")
print("PASS: original four AI, stage continuation, blocked roster, custody, DLC humans, original callouts and localization")
