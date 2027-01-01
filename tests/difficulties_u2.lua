
-- Run from the mod directory: lua tests/difficulties_u2.lua
local path = arg and arg[0] or ""
ModPath = path:match("^(.*[/\\])tests[/\\]") or "./"
-- Load the multi-choice hook first, as during a cold game menu boot.
local files = {"multichoice", "policy", "menu", "hosting", "crimenet", "matchmaking", "matchmakingsteam", "matchmakingepic"}
-- Diesel/BLT can execute dofile without forwarding the chunk return values.
local standard_dofile = dofile
dofile = function(filename) standard_dofile(filename) end
_G.OriginalPackUpdate2DifficultyPolicy = nil
for _, file in ipairs(files) do
	assert(loadfile(ModPath .. "hooks/difficulties/" .. file .. ".lua"))
end
local diffs={"easy","normal","hard","overkill","overkill_145","easy_wish","overkill_290","sm_wish"}
tweak_data={index_to_difficulty=function(self,id) return diffs[id] end}
Global={game_settings={difficulty="overkill_290"}}
local filter=7
local forwarded={}
managers={user={get_setting=function() return filter end,set_setting=function(_,k,v) filter=v end},menu={post_event=function() end},network={matchmake={add_lobby_filter=function(_,k,v) forwarded[k]=v end}}}
local function option(v) return {value=function() return v end, parameters=function() return {value=v} end} end
MenuItemMultiChoice={_show_options=function(self) self._options=self._all_options end}
local function item(name,values,cb)
	local opts={}
	for i,v in ipairs(values) do opts[i]=option(v) end
	return setmetatable({parameters=function() return {name=name,callback=cb} end,_all_options=opts}, {__index=MenuItemMultiChoice})
end
local called=0
MenuCallbackHandler={choice_lobby_difficulty=function() called=called+1 end, change_contract_difficulty=function() called=called+1 end, buy_crimenet_contract=function() called=called+1 end,start_job=function(_,d) forwarded.job=d end, start_single_player_job=function(_,d) forwarded.single=d end,get_matchmake_attributes=function() return Global.game_settings.difficulty end}
local function callback_item(d) return {parameters=function() return {gui_node={node={parameters=function() return {menu_component_data=d} end}}} end} end
MenuCrimeNetContractInitiator={modify_node=function(_,node,data) return node end}
local function job(id) return {difficulty_id=id,difficulty=diffs[id]} end
CrimeNetManager={get_jobs_by_player_stars=function() return {job(1),job(2),job(5),job(7)} end,_get_jobs_by_jc=function() return {[1]={job(7)},[2]={job(5),job(8)}} end,_setup=function() assert(managers.user:get_setting("crimenet_filter_difficulty")==-1) end,update_difficulty_filter=function() end}
CrimeNetGui={add_server_job=function() called=called+1 end,update_server_job=function() called=called+1 end}
NetworkMatchMaking={add_lobby_filter=function(_,k,v) forwarded[k]=v end,load_user_filters=function() end}
NetworkMatchMakingSTEAM={is_server_ok=function() return true end}
NetworkMatchMakingEPIC={is_server_ok=function() return true end}
for _, file in ipairs(files) do dofile(ModPath .. "hooks/difficulties/" .. file .. ".lua") end
local policy = assert(_G.OriginalPackUpdate2DifficultyPolicy)
assert(dofile(ModPath .. "hooks/difficulties/policy.lua") == nil)
assert(policy == _G.OriginalPackUpdate2DifficultyPolicy)
assert(#policy.enabled_ranks == 4 and policy.allowed(5) and not policy.allowed(7))
local x=item("difficulty_filter",{-1,1,2,3,4,5,6,7,8});x:_show_options();assert(#x._options==1 and x._options[1]:value()==-1)
x=item("difficulty",{1,2,3,4,5,6,7,8},"change_contract_difficulty");x:_show_options();assert(#x._options==4 and x._options[1]:value()==2 and x._options[4]:value()==5)
x=item("unrelated",{1,2,3,4,5,6,7,8});x:_show_options();assert(#x._options==8)
assert(MenuCallbackHandler:choice_lobby_difficulty(option("overkill_290"))==false); MenuCallbackHandler:choice_lobby_difficulty(option("overkill"));assert(called==1)
MenuCallbackHandler:buy_crimenet_contract(callback_item(job(7))); assert(called==1)
MenuCallbackHandler:buy_crimenet_contract(callback_item(job(5))); assert(called==2)
MenuCallbackHandler:start_job(job(7)); assert(forwarded.job.difficulty_id==5 and forwarded.job.difficulty=="overkill_145")
MenuCallbackHandler:start_single_player_job(job(1));assert(forwarded.single.difficulty_id==2)
assert(MenuCallbackHandler:get_matchmake_attributes()=="overkill_145")
assert(#CrimeNetManager:get_jobs_by_player_stars()==2)
local rows=CrimeNetManager:_get_jobs_by_jc(); assert(rows[1]==nil and #rows[2]==1)
CrimeNetManager:_setup();assert(filter==7)
CrimeNetGui:add_server_job(job(7)); assert(called==2); CrimeNetGui:add_server_job(job(2));assert(called==3)
assert(not NetworkMatchMakingSTEAM:is_server_ok(nil,nil,{numbers={0,7}},true)); assert(NetworkMatchMakingSTEAM:is_server_ok(nil,nil,{numbers={0,5}},true))
assert(not NetworkMatchMakingEPIC:is_server_ok(nil,nil,{numbers={0,1}},true));assert(NetworkMatchMakingEPIC:is_server_ok(nil,nil,{numbers={0,2}},true))
NetworkMatchMaking:add_lobby_filter("difficulty",7);assert(forwarded.difficulty==-1)
-- Future Death Wish bonus must not implicitly unlock the missing rank 6.
table.insert(policy.enabled_ranks,7)
assert(policy.allowed(7) and not policy.allowed(6))
assert(policy.selection(6)==5 and policy.selection(7)==7 and policy.selection(8)==7)
x=item("difficulty_filter",{-1,1,2,3,4,5,6,7,8});x:_show_options()
assert(#x._options==1 and x._options[1]:value()==-1)
assert(NetworkMatchMakingSTEAM:is_server_ok(nil,nil,{numbers={0,7}},true))
table.remove(policy.enabled_ranks)
x:_show_options()
assert(#x._options==1 and not policy.allowed(7))
print("PASS: cold menu boot with void dofile, shared policy, UI options, contract buy guards, hosting fallback, presets, filters, server UI, Steam/Epic invite guard and Death Wish gap")
