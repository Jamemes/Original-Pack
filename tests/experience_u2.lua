-- Regression test against original Update 2 Lua commit 2090684dc27796d60f023a2ddd7d9ef0c1bb120b.
-- Run from the Original-Pack mod root: texlua tests/experience_u2.lua
-- Mock engine/tweak data only; the reference is the old ExperienceManager and MissionEndState math.
math.clamp=function(v,min,max) return math.max(min,math.min(max,v)) end
math.round=function(v) return math.floor(v+0.5) end
-- Simulate the engine's opaque scalar digest, preserving exact numbers.
local digest_values, digest_count = {}, 0
Application = Application or {}
function Application:digest_value(value, encode)
 if encode then
  digest_count = digest_count + 1
  local token = "encoded:" .. digest_count
  digest_values[token] = value
  return token
 end
 return assert(digest_values[value], "invalid digest token: " .. tostring(value))
end
local function digest_copy(t)
 if type(t) == "number" then return Application:digest_value(t, true) end
 if type(t) ~= "table" then return t end
 local out = {}
 for k,v in pairs(t) do out[k] = digest_copy(v) end
 return setmetatable(out, getmetatable(t))
end
local function read_number(v)
 return type(v) == "string" and Application:digest_value(v, false) or v
end
local js,risk,lvl,day,pro,active,last,crew,skill=1,0,0,1,false,true,false,1,1
ExperienceManager={}
MissionEndState={}
tweak_data={experience_manager={level_limit={}},narrative={job_data=function(self,id) return {jc=js*10,professional=pro} end,job_chain=function() return {{level_id="a"},{level_id="b"},{level_id="c"}} end}}
function tweak_data:get_value(...)
	local v=self
	for i=1,select("#",...) do
		v=v and v[select(i,...)]
	end
	return read_number(v)
end
managers={job={
	has_active_job=function() return active end,
	current_job_id=function() return active and "fixture" end,
	current_job_stars=function() return js end,
	current_job_and_difficulty_stars=function() return js+risk end,
	current_difficulty_stars=function() return risk end,
	current_stage=function() return day end,
	is_current_job_professional=function() return pro end,
	on_last_stage=function() return last end
},player={
	upgrade_value=function(self,cat,id,default) return skill==1 and 1 or id=="xp_multiplier" and 1.1 or 1.05 end,
	team_upgrade_value=function(self,cat,id,default) return skill==1 and 1 or 1.1 end
}}
Application.production_build=function() return true end
function ExperienceManager:current_level() return lvl end
local f=assert(io.open("lib/tweak_data/tweakdata.lua","rb"))
local source=f:read("*a")
f:close()
assert((loadstring or load)(source))
local marker=assert(source:find("-- Original Update 2 per-star stage/job experience",1,true))
assert((loadstring or load)(source:sub(marker)))()
-- Native TweakData digests after difficulty setup.
tweak_data.experience_manager=digest_copy(tweak_data.experience_manager)

function ExperienceManager:level_to_stars()
	local player_stars = math.max(math.ceil(self:current_level() / 10), 1)
	return player_stars
end


function ExperienceManager:get_job_xp_by_stars(stars)
	local amount = tweak_data:get_value("experience_manager", "job_completion", stars)
	return amount
end

function ExperienceManager:get_stage_xp_by_stars(stars)
	local amount = tweak_data:get_value("experience_manager", "stage_completion", stars)
	return amount
end

function ExperienceManager:get_contract_difficulty_multiplier(stars)
	local multiplier = tweak_data:get_value("experience_manager", "difficulty_multiplier", stars)
	return multiplier or 0
end

function ExperienceManager:get_current_stage_xp_by_stars(stars, diff_stars)
	local amount = self:get_stage_xp_by_stars(stars) + self:get_stage_xp_by_stars(stars) * self:get_contract_difficulty_multiplier(diff_stars)
	return amount
end

function ExperienceManager:get_current_job_xp_by_stars(stars, diff_stars)
	local amount = self:get_job_xp_by_stars(stars) + self:get_job_xp_by_stars(stars) * self:get_contract_difficulty_multiplier(diff_stars)
	return amount
end

function ExperienceManager:get_current_job_day_multiplier()
	if not managers.job:has_active_job() then
		return 1
	end
	local current_job_day = managers.job:current_stage()
	local is_current_job_professional = managers.job:is_current_job_professional()
	return is_current_job_professional and tweak_data:get_value("experience_manager", "pro_day_multiplier", current_job_day) or tweak_data:get_value("experience_manager", "day_multiplier", current_job_day)
end

function ExperienceManager:get_on_completion_xp()
	local has_active_job = managers.job:has_active_job()
	local job_and_difficulty_stars = has_active_job and managers.job:current_job_and_difficulty_stars() or 1
	local job_stars = has_active_job and managers.job:current_job_stars() or 1
	local difficulty_stars = job_and_difficulty_stars - job_stars
	local on_last_stage = managers.job:on_last_stage()
	local amount = self:get_current_stage_xp_by_stars(job_stars, difficulty_stars)
	if on_last_stage then
		amount = amount + self:get_current_job_xp_by_stars(job_stars, difficulty_stars)
	end
	return amount
end

function ExperienceManager:get_xp_dissected(success, num_winners)
	local has_active_job = managers.job:has_active_job()
	local job_and_difficulty_stars = has_active_job and managers.job:current_job_and_difficulty_stars() or 1
	local job_stars = has_active_job and managers.job:current_job_stars() or 1
	local difficulty_stars = job_and_difficulty_stars - job_stars
	local player_stars = managers.experience:level_to_stars()
	local days_multiplier = managers.experience:get_current_job_day_multiplier()
	local is_level_limited = job_and_difficulty_stars > player_stars
	local total_stars = math.min(job_and_difficulty_stars, player_stars)
	local total_difficulty_stars = math.max(0, total_stars - job_stars)
	local xp_multiplier = managers.experience:get_contract_difficulty_multiplier(total_difficulty_stars)
	total_stars = math.min(job_stars, total_stars)
	local contract_xp = 0
	local total_xp = 0
	local stage_xp_dissect = 0
	local job_xp_dissect = 0
	local level_limit_dissect = 0
	local risk_dissect = 0
	local failed_level_dissect = 0
	local alive_crew_dissect = 0
	local skill_dissect = 0
	local base_xp = 0
	local days_dissect = 0
	if success and has_active_job and managers.job:on_last_stage() then
		job_xp_dissect = managers.experience:get_job_xp_by_stars(job_stars)
		contract_xp = contract_xp + managers.experience:get_job_xp_by_stars(total_stars)
		level_limit_dissect = level_limit_dissect + job_xp_dissect
	end
	stage_xp_dissect = managers.experience:get_stage_xp_by_stars(job_stars)
	contract_xp = contract_xp + managers.experience:get_stage_xp_by_stars(total_stars)
	level_limit_dissect = level_limit_dissect + stage_xp_dissect
	base_xp = contract_xp
	contract_xp = contract_xp + math.round(contract_xp * xp_multiplier)
	risk_dissect = math.round(level_limit_dissect * managers.experience:get_contract_difficulty_multiplier(difficulty_stars))
	level_limit_dissect = math.round(level_limit_dissect + risk_dissect)
	if is_level_limited then
		if managers.experience:current_level() <= tweak_data:get_value("experience_manager", "level_limit", "low_cap_level") then
			contract_xp = contract_xp + contract_xp * tweak_data:get_value("experience_manager", "level_limit", "low_cap_multiplier")
			contract_xp = math.round(math.min(contract_xp, level_limit_dissect))
		else
			local diff_in_experience = level_limit_dissect - contract_xp
			local diff_in_stars = job_and_difficulty_stars - player_stars
			local tweak_multiplier = tweak_data:get_value("experience_manager", "level_limit", "pc_difference_multipliers", diff_in_stars) or 0
			contract_xp = contract_xp + diff_in_experience * tweak_multiplier
			contract_xp = math.round(math.min(contract_xp, level_limit_dissect))
		end
	end
	level_limit_dissect = contract_xp - level_limit_dissect
	if not success then
		failed_level_dissect = contract_xp
		contract_xp = math.round(contract_xp * (tweak_data:get_value("experience_manager", "stage_failed_multiplier") or 1))
		failed_level_dissect = contract_xp - failed_level_dissect
	end
	total_xp = contract_xp
	if success then
		local num_players_bonus = num_winners and tweak_data:get_value("experience_manager", "alive_humans_multiplier", num_winners) or 1
		alive_crew_dissect = math.round(contract_xp * num_players_bonus - contract_xp)
		total_xp = total_xp + alive_crew_dissect
	end
	local multiplier = managers.player:upgrade_value("player", "xp_multiplier", 1)
	multiplier = multiplier * managers.player:upgrade_value("player", "passive_xp_multiplier", 1)
	multiplier = multiplier * managers.player:team_upgrade_value("xp", "multiplier", 1)
	skill_dissect = math.round(contract_xp * multiplier - contract_xp)
	total_xp = total_xp + skill_dissect
	days_dissect = math.round(contract_xp * days_multiplier - contract_xp)
	total_xp = total_xp + days_dissect
	local dissection_table = {
		bonus_risk = math.round(risk_dissect),
		bonus_num_players = math.round(alive_crew_dissect),
		bonus_failed = math.round(failed_level_dissect),
		bonus_low_level = math.round(level_limit_dissect),
		bonus_skill = math.round(skill_dissect),
		bonus_days = math.round(days_dissect),
		stage_xp = math.round(stage_xp_dissect),
		job_xp = math.round(job_xp_dissect),
		base = math.round(base_xp),
		total = math.round(total_xp),
		last_stage = success and has_active_job and managers.job:on_last_stage()
	}
	if Application:production_build() then
		local rounding_error = dissection_table.total - (dissection_table.stage_xp + dissection_table.job_xp + dissection_table.bonus_risk + dissection_table.bonus_num_players + dissection_table.bonus_failed + dissection_table.bonus_low_level + dissection_table.bonus_skill + dissection_table.bonus_days)
		dissection_table.rounding_error = rounding_error
	else
		dissection_table.rounding_error = 0
	end
	return math.round(total_xp), dissection_table
end


function MissionEndState:_get_xp_dissected(success, num_winners)
	local total_xp, dissection_table = managers.experience:get_xp_dissected(success, num_winners)
	if managers.job:has_active_job() then
		local job_stars = managers.job:current_job_stars()
		local job_and_difficulty_stars = managers.job:current_job_and_difficulty_stars()
		local difficulty_stars = job_and_difficulty_stars - job_stars
		local xp_multiplier = managers.experience:get_contract_difficulty_multiplier(difficulty_stars)
		local xp_stage_stars = dissection_table.stage_xp
		local xp_job_stars = dissection_table.job_xp
		local xp_risk_stars = dissection_table.bonus_risk
		local xp_total_diff_pre = xp_stage_stars + xp_job_stars + xp_risk_stars + dissection_table.bonus_low_level
		local plvl = managers.experience:current_level()
		local player_stars = math.max(math.ceil(plvl / 10), 1)
		local experience_manager = tweak_data.experience_manager.level_limit
		if player_stars <= job_and_difficulty_stars + tweak_data:get_value("experience_manager", "level_limit", "low_cap_level") then
			local diff_stars = math.clamp(job_and_difficulty_stars - player_stars, 1, #experience_manager.pc_difference_multipliers)
			local level_limit_mul = tweak_data:get_value("experience_manager", "level_limit", "pc_difference_multipliers", diff_stars)
			local plr_difficulty_stars = math.max(difficulty_stars - diff_stars, 0)
			local plr_xp_multiplier = managers.experience:get_contract_difficulty_multiplier(plr_difficulty_stars) or 0
			local white_player_stars = player_stars - plr_difficulty_stars
			local xp_plr_stage_stars = managers.experience:get_stage_xp_by_stars(white_player_stars)
			xp_plr_stage_stars = xp_plr_stage_stars + xp_plr_stage_stars * plr_xp_multiplier
			local xp_stage = xp_stage_stars + xp_stage_stars * xp_multiplier
			local diff_stage = xp_stage - xp_plr_stage_stars
			local new_xp_stage = xp_plr_stage_stars + diff_stage * level_limit_mul
			xp_stage_stars = xp_stage_stars * (new_xp_stage / xp_stage)
			if success and managers.job:on_last_stage() then
				local xp_plr_job_stars = managers.experience:get_job_xp_by_stars(white_player_stars)
				xp_plr_job_stars = xp_plr_job_stars + xp_plr_job_stars * plr_xp_multiplier
				local xp_job = xp_job_stars + xp_job_stars * xp_multiplier
				local diff_job = xp_job - xp_plr_job_stars
				local new_xp_job = xp_plr_job_stars + diff_job * level_limit_mul
				xp_job_stars = xp_job_stars * (new_xp_job / xp_job)
			end
			xp_risk_stars = (xp_stage_stars + xp_job_stars) * xp_multiplier
		end
		dissection_table.stage_xp = math.round(xp_stage_stars)
		dissection_table.job_xp = math.round(xp_job_stars)
		dissection_table.bonus_risk = math.round(xp_risk_stars)
		local xp_total_diff_post = dissection_table.stage_xp + dissection_table.job_xp + dissection_table.bonus_risk
		local diff_in_xp = xp_total_diff_post - xp_total_diff_pre
		total_xp = total_xp + diff_in_xp
		dissection_table.total = dissection_table.total + diff_in_xp
	end
	return total_xp, dissection_table
end


local Old=ExperienceManager
local orig=setmetatable({}, {__index=Old})
ExperienceManager={current_level=function()return lvl end}
dofile("hooks/narrative/experience.lua")

local new=setmetatable({_global={mission_xp_current=90000,mission_xp_total=50000}}, {__index=ExperienceManager})
local checks=0
for j=1,7 do for d=0,3 do for _,level in ipairs({0,1,9,10,11,19,20,21,30,40,70,100}) do
 for stage=1,7 do for _,profession in ipairs({false,true}) do for _,final in ipairs({false,true}) do
 for _,success in ipairs({false,true}) do for humans=1,4 do for skills=1,2 do
		js,risk,lvl,day,pro,last,crew,skill=j,d,level,stage,profession,final,humans,skills
		managers.experience=orig
		local expected=MissionEndState:_get_xp_dissected(success,humans)
		managers.experience=new
		local actual,parts=new:get_xp_dissected(success, humans, false)
		assert(expected==actual, string.format("XP mismatch jc=%d risk=%d level=%d day=%d pro=%s final=%s success=%s crew=%d skills=%d original=%s new=%s",j,d,lvl,day,tostring(pro),tostring(last),tostring(success),crew,skill,tostring(expected),tostring(actual)))
		assert(parts.stage_xp+parts.job_xp+parts.bonus_risk+parts.bonus_low_level+parts.bonus_failed+parts.bonus_num_players+parts.bonus_skill+parts.bonus_days+parts.rounding_error==actual)
		checks=checks+1
 end end end end end end end end end
print("PASS "..checks.." exact legacy mission-end award cases and HUD sums")
managers.experience=new
new:mission_xp_award(999999999)
assert(new:mission_xp()==0 and not new._global.mission_xp_current and not new._global.mission_xp_total)
for i=1,10 do new:mission_xp_award(900000) end
assert(new:mission_xp()==0)
new._global.mission_xp_current=1000
new:mission_xp_process(true,false)
assert(new:mission_xp()==0 and not new._global.mission_xp_current)
print("PASS objective XP discarded and stale mission pools cleared")
active=true;js=7;risk=3;lvl=100;day=3;last=true;pro=true;skill=1
local total1,parts1=new:get_xp_by_params({job_id="fixture",job_stars=7,difficulty_stars=3,current_stage=3,on_last_stage=true,success=true,professional=true,mission_xp=100000,num_winners=1})
local total2,parts2=new:get_xp_by_params({job_id="fixture",job_stars=7,difficulty_stars=3,current_stage=3,on_last_stage=true,success=true,professional=true,mission_xp=0,num_winners=1})
assert(total1==total2 and parts1.bonus_mission_xp==0 and parts2.bonus_pro_job==0)
assert(total1==(550+4000)*9*2)
assert(new:get_stage_xp_by_stars(10)==550 and new:get_job_xp_by_stars(10)==4000 and new:get_contract_difficulty_multiplier(6)==8)
local modern=new:get_xp_by_params({job_id="fixture",job_stars=10,difficulty_stars=6,current_stage=11,on_last_stage=true,success=true,professional=true,num_winners=4,player_level=0})
assert(type(modern)=="number" and modern>=0)
local base,rr=new:u2_contract_preview_xp("fixture",{professional=true},7,3,3)
assert(base==10475 and rr==83800)
local v, breakdown=new:get_contract_xp_by_stars("fixture",7,3,true,3,{mission_xp=900000})
assert(v==base+rr and breakdown[1]==base and breakdown[2]==rr)
local v2=new:get_contract_xp_by_stars("fixture",7,3,true,3,{mission_xp=0})
assert(v==v2)
print("PASS modern extension cap, no flat Pro/double objective XP, legacy preview parity")
