local function round(v) return math.floor(v+0.5) end
math.round=round
math.lerp=function(a,b,x) return a+(b-a)*x end
math.pow=math.pow or function(a,b) return a^b end
MoneyTweakData={init=function() end}
Hooks={PostHook=function(_,cls,key,id,fn) local old=cls[key];cls[key]=function(self,...) old(self,...);fn(self,...) end end}
dofile("hooks/economy/moneytweakdata.lua")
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
local t={difficulty_multiplier={4,9,12,20,35,40,45},difficulty_multiplier_payout={1,2,5,10,11,13,14},bag_values={prototype=10000,money=1500},small_loot={new_loot=40}}
MoneyTweakData.init(t)
assert(t.offshore_rate==250000/5040000 and t.difficulty_multiplier[1]==0 and t.difficulty_multiplier[4]==8)
assert(t.bag_values.money==450 and t.bag_values.prototype==3000 and t.small_loot.money_bundle==1000)
assert(t.alive_humans_multiplier[4]==1.3)
MoneyManager={}
dofile("hooks/economy/moneymanager.lua")
local obj=setmetatable({},{__index=MoneyManager})
local level,job,risk,last,bags,small
tweak_data={money_manager=digest_copy(t),get_value=function(self,...)
 local v=self for i,k in ipairs({...}) do v=v[k]; if not v then return end end return read_number(v) end}
managers={money=obj,experience={current_level=function() return level end,level_to_stars=function() return math.max(1,math.ceil(level/10)) end},job={
 has_active_job=function() return true end,current_job_and_difficulty_stars=function() return job+risk end,current_job_stars=function() return job end,on_last_stage=function() return last end},
 loot={get_secured_bonus_bags_value=function() return bags end,get_real_total_small_loot_value=function() return small end}}
local function old_money(self,num_winners)
	local has_active_job = managers.job:has_active_job()
	local job_and_difficulty_stars = has_active_job and managers.job:current_job_and_difficulty_stars() or 1
	local job_stars = has_active_job and managers.job:current_job_stars() or 1
	local difficulty_stars = job_and_difficulty_stars - job_stars
	local player_stars = managers.experience:level_to_stars()
	local is_level_limited = job_and_difficulty_stars > player_stars
	local total_stars = math.min(job_and_difficulty_stars, player_stars)
	local total_difficulty_stars = math.max(0, total_stars - job_stars)
	local money_multiplier = managers.money:get_contract_difficulty_multiplier(total_difficulty_stars) or 0
	local small_loot_multiplier = managers.money:get_small_loot_difficulty_multiplier(total_difficulty_stars) or 0
	total_stars = math.min(job_stars, total_stars)
	local secured_bags = managers.loot:get_secured_bonus_bags_value()
	local real_small_value = math.round(managers.loot:get_real_total_small_loot_value())
	local stage_value = self:get_stage_payout_by_stars(total_stars) or 0
	local job_value = 0
	local bag_value = 0
	local crew_value = 0
	local small_value = real_small_value
	if managers.job:on_last_stage() then
		job_value = self:get_job_payout_by_stars(total_stars) or 0
		bag_value = secured_bags * tweak_data:get_value("money_manager", "bag_value_multiplier", total_stars)
	end
	stage_value = math.round(stage_value + stage_value * money_multiplier)
	job_value = math.round(job_value + job_value * money_multiplier)
	bag_value = math.round(bag_value + bag_value * money_multiplier)
	small_value = math.round(small_value + small_value * small_loot_multiplier)
	local total_payout = math.round(stage_value + job_value + bag_value + small_value)
	if is_level_limited then
		local player_pc_payout = total_payout
		local potential_pc_payout = 0
		local money_multiplier = managers.money:get_contract_difficulty_multiplier(difficulty_stars)
		local small_loot_multiplier = managers.money:get_small_loot_difficulty_multiplier(difficulty_stars)
		local new_stage_value = self:get_stage_payout_by_stars(job_stars) or 0
		local new_job_value = 0
		local new_bag_value = 0
		local new_small_value = real_small_value
		if managers.job:on_last_stage() then
			new_job_value = self:get_job_payout_by_stars(job_stars) or 0
			new_bag_value = secured_bags * tweak_data:get_value("money_manager", "bag_value_multiplier", job_stars)
		end
		potential_pc_payout = math.round(new_stage_value + new_job_value + new_bag_value)
		potential_pc_payout = math.round(potential_pc_payout + potential_pc_payout * money_multiplier)
		potential_pc_payout = potential_pc_payout + (new_small_value + new_small_value * small_loot_multiplier)
		local low_cap_multiplier = tweak_data:get_value("money_manager", "level_limit", "low_cap_multiplier")
		if managers.experience:current_level() <= tweak_data:get_value("money_manager", "level_limit", "low_cap_level") then
			player_pc_payout = player_pc_payout + player_pc_payout * low_cap_multiplier
			player_pc_payout = math.round(math.min(player_pc_payout, potential_pc_payout))
			stage_value = stage_value + stage_value * low_cap_multiplier
			stage_value = math.round(math.min(stage_value, new_stage_value))
			job_value = job_value + job_value * low_cap_multiplier
			job_value = math.round(math.min(job_value, new_job_value))
			bag_value = bag_value + bag_value * low_cap_multiplier
			bag_value = math.round(math.min(bag_value, new_bag_value))
			small_value = small_value + small_value * low_cap_multiplier
			small_value = math.round(math.min(small_value, new_small_value))
		else
			local diff_in_money = potential_pc_payout - player_pc_payout
			local diff_in_stars = job_and_difficulty_stars - player_stars
			local tweak_multiplier = tweak_data:get_value("money_manager", "level_limit", "pc_difference_multipliers", diff_in_stars) or 0
			player_pc_payout = player_pc_payout + diff_in_money * tweak_multiplier
			player_pc_payout = math.round(math.min(player_pc_payout, potential_pc_payout))
			new_stage_value = new_stage_value + new_stage_value * money_multiplier
			do
				local diff_in_money = new_stage_value - stage_value
				stage_value = stage_value + diff_in_money * tweak_multiplier
				stage_value = math.round(math.min(stage_value, new_stage_value))
			end
			new_job_value = new_job_value + new_job_value * money_multiplier
			do
				local diff_in_money = new_job_value - job_value
				job_value = job_value + diff_in_money * tweak_multiplier
				job_value = math.round(math.min(job_value, new_job_value))
			end
			new_bag_value = new_bag_value + new_bag_value * money_multiplier
			do
				local diff_in_money = new_bag_value - bag_value
				bag_value = bag_value + diff_in_money * tweak_multiplier
				bag_value = math.round(math.min(bag_value, new_bag_value))
			end
			new_small_value = new_small_value + new_small_value * small_loot_multiplier
			do
				local diff_in_money = new_small_value - small_value
				small_value = small_value + diff_in_money * tweak_multiplier
				small_value = math.round(math.min(small_value, new_small_value))
			end
			local collected_value = stage_value + job_value + bag_value + small_value
			if player_pc_payout ~= collected_value then
				local rounded_error_value = player_pc_payout - collected_value
				small_value = small_value - rounded_error_value
				-- historical UI rounding discrepancy ignored; compare awarded total
			end
		end
		total_payout = player_pc_payout
	end
	total_payout = math.round(total_payout)
	crew_value = total_payout
	total_payout = math.round(total_payout * (tweak_data:get_value("money_manager", "alive_humans_multiplier", num_winners) or 1))
	crew_value = math.round(total_payout - crew_value)
	total_payout = total_payout + tweak_data:get_value("money_manager", "flat_stage_completion")
	stage_value = stage_value + tweak_data:get_value("money_manager", "flat_stage_completion")
	if managers.job:on_last_stage() then
		total_payout = total_payout + tweak_data:get_value("money_manager", "flat_job_completion")
		job_value = job_value + tweak_data:get_value("money_manager", "flat_job_completion")
	end
	return stage_value, job_value, bag_value, small_value, crew_value, total_payout
end


local n=0
for lv=0,100,5 do level=lv
 for j=1,7 do job=j
 for r=0,3 do risk=r
 for _,b in ipairs({0,150,450,900,1234}) do bags=b
 for _,s in ipairs({0,1234,10000}) do small=s
 for _,l in ipairs({false,true}) do last=l
 for crew=1,4 do
 local os,oj,ob,osm,oc,ot=old_money(obj,crew)
 local a,b,c,d,e,f,g,reward=obj:get_money_by_params({job_stars=job,difficulty_stars=risk,bonus_bags_value=bags,mandatory_bags_value=0,small_value=small,vehicle_value=0,num_winners=crew,on_last_stage=last})
 assert(g==ot,("payout mismatch: %d %d level=%d job=%d risk=%d bags=%d small=%d crew=%d"):format(g,ot,level,job,risk,bags,small,crew))
 assert(a+b+c+d+e+f+reward.stage_risk+reward.job_risk+reward.bag_risk+reward.vehicle_risk+reward.small_risk==g)
 n=n+1
 end end end end end end
end
print("Passed "..n.." U2 payout comparisons with opaque digested values")

assert(obj:get_cost_of_premium_contract("late_job",5)==0)
assert(obj:can_afford_buy_premium_contract("late_job",5))
obj:on_buy_premium_contract("late_job",5)
assert(obj:get_job_payout_by_stars(10)==t.job_completion[7])
assert(obj:get_job_bag_value()==t.bag_value_multiplier[math.min(job+risk,#t.bag_value_multiplier)])
-- Difficulty initialization can also leave raw numbers until the next digest.
tweak_data.money_manager=t
assert(obj:get_job_payout_by_stars(10)==t.job_completion[7])
assert(obj:get_contract_difficulty_multiplier(3)==8)
local cleared,paid,interrupt=0,0,false
managers.crime_spree={is_active=function() return false end}
managers.job.interupt_stage=function() return interrupt end
managers.loot.clear_postponed_small_loot=function() cleared=cleared+1 end
obj.get_real_job_money_values=function() return 100,200,300,40,50,60,750,{stage_risk=0,job_risk=0,bag_risk=0,vehicle_risk=0,small_risk=0},{},0 end
for _,k in ipairs({"stage","job","bag","vehicle","small_loot","crew"}) do obj["_set_"..k.."_payout"]=function() end end
obj._add_to_total=function(self,total) paid=paid+total end
Telemetry={set_mission_payout=function() end}
TelemetryConst={economy_origin={mission_complete_reward="test"}}
obj:on_mission_completed(1)
interrupt=true
obj:on_mission_completed(1)
assert(cleared==2 and paid==750)
print("Passed award path, escape, broker and extended contract tests")
