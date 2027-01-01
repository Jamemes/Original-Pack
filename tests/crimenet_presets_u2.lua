local path=arg and arg[0] or ""
ModPath=path:match("^(.*[/\\])tests[/\\]") or "./"
-- Exercise the game loader convention rather than standard Lua return values.
local standard_dofile=dofile
dofile=function(filename) standard_dofile(filename) end
_G.OriginalPackUpdate2DifficultyPolicy=nil
local diffs={"easy","normal","hard","overkill","overkill_145","easy_wish","overkill_290","sm_wish"}
tweak_data={index_to_difficulty=function(_,id)return diffs[id]end}
local function row(rank,name)return {job_id="bank",difficulty_id=rank,difficulty=name or diffs[rank],chance=1}end
local filter=7
local removed={}
managers={user={get_setting=function()return filter end,set_setting=function(_,k,v)filter=v end},menu_component={remove_crimenet_gui_job=function(_,id) removed[#removed+1]=id end}}
CrimeNetManager={
 _setup=function(self)assert(managers.user:get_setting("crimenet_filter_difficulty")==-1);self._presets=self._presets or {row(7),row(4),row(8)}end,
 update_difficulty_filter=function(self)self._presets[2]=row(6)end,
 get_jobs_by_player_stars=function()return {row(2),row(5),row(7),row(4,"sm_wish")}end,
 _get_jobs_by_jc=function()return {[10]={row(8)},[20]={row(3),row(7)}}end,
 activate_job=function(self)assert(self._presets[3].difficulty_id==5);self._active_jobs[3]={added=false};return true end,
 spawn_job=function(self,name,difficulty)return difficulty=="overkill_145" end,
 preset=function(self,id)return self._presets[id]end,
 update=function(self)assert(self._presets[1].difficulty_id<=5);return true end
}
CrimeNetGui={_create_job_gui=function(self,data,kind)return data.difficulty_id, data.difficulty end,add_server_job=function()return true end}
dofile(ModPath.."hooks/difficulties/crimenet.lua")
local c=setmetatable({_active=true,_active_jobs={[1]={added=true}},_presets={row(7),row(4),row(8)}},{__index=CrimeNetManager})
c:_setup();assert(filter==7 and c._presets[1].difficulty_id==5 and c._presets[3].difficulty_id==5)
assert(removed[1]==1 and not c._active_jobs[1].added and #c._presets==3)
c:update_difficulty_filter();assert(c._presets[2].difficulty_id==5)
assert(#c:get_jobs_by_player_stars()==2);local j=c:_get_jobs_by_jc();assert(not j[10] and #j[20]==1)
c._presets[3]=row(8);assert(c:activate_job())
assert(c:spawn_job("bank","overkill_290")==false);assert(c:spawn_job("bank","overkill_145"))
c._presets[1]=row(7);assert(c:preset(1).difficulty=="overkill_145");c._presets[1]=row(8);assert(c:update())
local rank,name=CrimeNetGui:_create_job_gui(row(7),"preset");assert(rank==5 and name=="overkill_145")
rank=CrimeNetGui:_create_job_gui(row(7),"special");assert(rank==7)
assert(not CrimeNetGui:add_server_job(row(7)) and CrimeNetGui:add_server_job(row(5)))
dofile(ModPath.."hooks/difficulties/policy.lua");local p=assert(_G.OriginalPackUpdate2DifficultyPolicy);table.insert(p.enabled_ranks,7)
rank=CrimeNetGui:_create_job_gui(row(7),"preset");assert(rank==7)
print("PASS cached, generated, forced, active, and rendered Crime.NET contracts; future Death Wish opt-in")
