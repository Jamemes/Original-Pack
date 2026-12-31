ModPath="./"
-- Diesel executes the file but does not propagate its return values.
local native_dofile = dofile
dofile = function(path) native_dofile(path) end
local ids={}
function Idstring(s)
 if type(s)=="table" then return s end
 if not ids[s] then ids[s]=setmetatable({name=s},{__index={key=function(self)return self.name end}}) end
 return ids[s]
end
function clone(v)
 if type(v)~="table" or v.key then return v end
 local x={}
 for k,val in pairs(v)do x[k]=clone(val) end
 return x
end
deep_clone=clone
local game=assert(arg[1],"250.1 Lua path").."/"
GroupAITweakData={}
Vector3=function(...)return {...}end
function table.list_to_set(list)local t={} for _,id in ipairs(list)do t[id]=true end return t end
Hooks={PostHook=function(_,cls,key,id,fn)local original=cls[key];cls[key]=function(self,...) original(self,...);fn(self,...)end end}
Global={game_settings={level_id="cane"}}
local difficulty={normal=2,hard=3,overkill=4,overkill_145=5}
local tweak={levels={cane={ai_group_type="america",is_christmas_heist=true}},difficulty_to_index=function(_,id)return difficulty[id] end}
dofile(game.."lib/tweak_data/groupaitweakdata.lua")
dofile("hooks/flashbang_u2/init_groupaitweakdata.lua")
local ai=setmetatable({},{__index=GroupAITweakData})
local function check(node)
    if type(node)~="table" then return end
    if node.unit then assert(not node.unit:find("medic"),node.unit) end
    for _,v in pairs(node) do check(v) end
end
for _,name in ipairs({"normal","hard","overkill","overkill_145","hard"}) do
    Global.game_settings.difficulty=name
    ai:init(tweak)
    assert(ai.special_unit_spawn_limits.medic==0)
    for k,cat in pairs(ai.unit_categories) do
        assert(cat.special_type~="medic",k)
        for _,list in pairs(cat.unit_types or {}) do
            for _,id in ipairs(list) do assert(not id:key():find("medic"),id:key()) end
        end
    end
    for _,group in pairs(ai.enemy_spawn_groups) do check(group.spawn) end
end
print("PASS Santa's Workshop native AI pools and authored squad templates, all four U2 difficulties and restart")
