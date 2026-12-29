-- Run from the mod root using Lua / texlua.
local function eq(a,b) assert(a==b,tostring(a).." ~= "..tostring(b)) end
local function near(a,b) assert(math.abs(a-b)<1e-6,tostring(a).." ~= "..tostring(b)) end
local function deep(o)
	assert(type(o)=="table","deep_clone requires a table as Diesel's does")
	local result={}
	for k,v in pairs(o) do result[k]=type(v)=="table" and deep(v) or v end
	return result
end
deep_clone=deep
math.round=function(v) return math.floor(v+0.5) end
local function test(name,fn) fn();print("PASS "..name) end
Hooks={PostHook=function(self,class,method,id,post)
	local original=assert(class[method],method)
	class[method]=function(obj,...)
		local result=original(obj,...)
		post(obj,...)
		return result
	end
end}
ModPath="./"
local base_job=function(jc,contact,chain)
	return {jc=jc,contact=contact,chain=chain or {{level_id="day1"},{level_id="day2"}},payout={100,200},contract_cost={10,20},contract_visuals={min_mission_xp={1000,1000}},package="keep_asset",dlc="keep_dlc"}
end
NarrativeTweakData={
	init=function(self)
		self.jobs={
			framing_frame=base_job(40,"the_elephant"),
			firestarter=base_job(50,"hector"),
			alex=base_job(50,"hector"),
			watchdogs_wrapper=base_job(50,"hector",{{}}),
			watchdogs={chain={{level_id="watchdogs_1_d"},{level_id="watchdogs_2_n"}},package="day_pkg",wrapped_to_job="watchdogs_wrapper",variation=true},
			watchdogs_night={chain={{level_id="watchdogs_1_n"},{level_id="watchdogs_2_d"}},wrapped_to_job="watchdogs_wrapper",variation=true},
			welcome_to_the_jungle_wrapper_prof=base_job(70,"the_elephant",{{}}),
			welcome_to_the_jungle_prof={chain={{level_id="jungle_1"},{level_id="jungle_2"}},wrapped_to_job="welcome_to_the_jungle_wrapper_prof",variation=true},
			welcome_to_the_jungle_night_prof={chain={{level_id="jungle_night"},{level_id="jungle_2"}},wrapped_to_job="welcome_to_the_jungle_wrapper_prof",variation=true},
			ukrainian_job_prof=base_job(20,"vlad",{{level_id="ukr"}}),
			branchbank_prof=base_job(30,"bain",{{level_id="bank"}}),
			branchbank_gold_prof=base_job(30,"bain",{{level_id="bank_gold"}}),
			ranc=base_job(40,"mcshay",{{level_id="ranc"}})
		}
		self.jobs.watchdogs_wrapper.job_wrapper={"watchdogs","watchdogs_night"}
		self.jobs.welcome_to_the_jungle_wrapper_prof.job_wrapper={"welcome_to_the_jungle_prof","welcome_to_the_jungle_night_prof"}
		self._jobs_index={"framing_frame","watchdogs_wrapper","watchdogs","watchdogs_night","alex","firestarter","welcome_to_the_jungle_wrapper_prof","welcome_to_the_jungle_prof","welcome_to_the_jungle_night_prof","ukrainian_job_prof","branchbank_prof","branchbank_gold_prof","ranc"}
		self.old_index=deep(self._jobs_index)
	end,
	job_data=function(self,id)
		local job=self.jobs[id];return job and (self.jobs[job.wrapped_to_job] or job)
	end,
	job_chain=function(self,id)
		local job=self.jobs[id]
		if job and job.job_wrapper then return self.jobs[job.job_wrapper[1]].chain end
		return job and job.chain or {}
	end,
	is_job_locked=function() return false end
}
local level=0
managers={experience={current_level=function() return level end}}
dofile("hooks/narrative/progression.lua")
local n=setmetatable({},{__index=NarrativeTweakData})
n:init()
test("all eight historical visible Pro Jobs and wrapper children are professional",function()
	local expected={framing_frame_prof=60,watchdogs_prof=60,alex_prof=70,firestarter_prof=70,ukrainian_job_prof=30,branchbank_gold_prof=30,branchbank_prof=40,welcome_to_the_jungle_wrapper_prof=70}
	for id,jc in pairs(expected) do
		local job=n.jobs[id]; assert(job,id);eq(job.professional,true);eq(job.jc,jc);eq(job.region,"professional")
	end
	eq(n.jobs.welcome_to_the_jungle_prof.professional,true)
	eq(n.jobs.welcome_to_the_jungle_night_prof.professional,true)
end)
test("keep native indices and DLC, append exactly four distinct active jobs",function()
	for i,id in ipairs(n.old_index) do eq(n._jobs_index[i],id) end
	eq(#n._jobs_index,#n.old_index+4)
	eq(n.jobs.framing_frame.professional,nil);eq(n.jobs.framing_frame_prof.dlc,"keep_dlc")
	eq(n.jobs.framing_frame.payout[1],100);eq(n.jobs.framing_frame_prof.payout[1],150)
	eq(n.jobs.watchdogs_prof.contact,"hector");eq(n.jobs.watchdogs_prof.package,"day_pkg")
	eq(n.jobs.watchdogs_prof.variation,nil);eq(n.jobs.watchdogs_prof.job_wrapper,nil)
	eq(n.jobs.watchdogs_prof.wrapped_to_job,nil);eq(n.jobs.watchdogs_prof.chain[1].level_id,"watchdogs_1_d")
	eq(#n:u2_display_job_chain("welcome_to_the_jungle_wrapper_prof"),2)
end)
test("original Pro thresholds and later tiers respect level reset",function()
	level=0;eq(n:is_job_locked("ukrainian_job_prof"),false);eq(n:is_job_locked("framing_frame_prof"),true)
	level=10;eq(n:is_job_locked("framing_frame_prof"),false);eq(n:is_job_locked("alex_prof"),true)
	level=20;eq(n:is_job_locked("alex_prof"),false);eq(n:is_job_locked("ranc"),true)
	level=80;eq(n:is_job_locked("ranc"),false)
	level=0;eq(n:is_job_locked("ranc"),true)
end)
test("repeat initialization does not duplicate pro indexes",function()
	n:init()
	eq(#n._jobs_index,#n.old_index+4)
end)
local native_restart=0
MenuCallbackHandler={restart_game=function() native_restart=native_restart+1 end,restart_level=function() native_restart=native_restart+1 end}
local active_pro=true
managers.job={is_current_job_professional=function() return active_pro end}
dofile("hooks/narrative/restart_guard.lua")
test("restart callbacks block Pro Job and preserve normal behavior",function()
	MenuCallbackHandler:restart_game();MenuCallbackHandler:restart_level();eq(native_restart,0)
	active_pro=false;MenuCallbackHandler:restart_game();MenuCallbackHandler:restart_level();eq(native_restart,2)
end)
tweak_data={experience_manager={day_multiplier={1,1.1,1.2},pro_day_multiplier={1,1.5,2}}}
Application={production_build=function() return false end}
ExperienceManager={}
function ExperienceManager:get_xp_by_params(params)
	local parts={base=100,bonus_risk=200,bonus_failed=params.success==false and -297 or 0,in_custody=0,bonus_days=25}
	parts.total=parts.base+parts.bonus_risk+parts.bonus_failed
	return parts.total,parts
end
function ExperienceManager:get_contract_xp_by_stars(id,stars,risk,prof,days)
	local total=0
	for i=1,days do self:get_xp_by_params({current_stage=i,professional=prof,success=true});total=total+300 end
	return total,{100*days,200*days,0,0,0,0}
end
dofile("hooks/narrative/experience.lua")
test("professional day 1/2/3 uses original additive bonuses",function()
	for i,bonus in ipairs({0,150,300}) do
		local total,p=ExperienceManager:get_xp_by_params({current_stage=i,professional=true,success=true})
		eq(p.bonus_days,bonus);eq(total,300+bonus);eq(p.total,total)
	end
	local total,p=ExperienceManager:get_xp_by_params({current_stage=2,professional=true,success=false})
	eq(p.bonus_days,2);eq(total,5)
end)
test("regular day 2 retains original 10 percent day reward",function()
	local total,p=ExperienceManager:get_xp_by_params({current_stage=2,professional=false,success=true})
	eq(p.bonus_days,30);eq(total,330)
end)
test("multi-day contract preview includes day bonuses exactly once",function()
	local total,parts=ExperienceManager:get_contract_xp_by_stars("framing_frame_prof",6,1,true,3)
	eq(total,1350);eq(parts[1],450);eq(parts[2],900)
	local second=ExperienceManager:get_contract_xp_by_stars("alex_prof",7,1,true,1)
	eq(second,300)
end)
print("8 Pro Job integration checks passed")
